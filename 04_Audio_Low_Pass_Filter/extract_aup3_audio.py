"""Extract the audible stereo clip from the supplied Audacity AUP3 project.

Digital Signal Processing - Final Seminar 2026
Lecturers: Dr. DANG LE KHOA; MSc. NGUYEN THAI CONG NGHIA
Seminar Team - Class 24DTV_DKD1
Team members: Lương Hải Long, Trần Tấn Đạt, Nguyễn Đức Tín,
Nguyễn Thanh Phong, Đặng Khôi Nguyên, and Huỳnh Phương Anh.

The script reads the local AUP3 database without modifying it, reconstructs
the ordered float32 sample blocks for both channels, applies the clip trims,
and writes a 16-bit PCM WAV file that MATLAB can read directly.
"""

from __future__ import annotations

import argparse
import sqlite3
import struct
import wave
from pathlib import Path
from typing import Any

import numpy as np


def parse_dictionary(blob: bytes) -> dict[int, str]:
    if blob[:2] != b"\x00\x02":
        raise ValueError("Unsupported AUP3 binary-XML dictionary header.")
    position = 2
    dictionary: dict[int, str] = {}
    while position < len(blob):
        if blob[position] != 0x0F:
            raise ValueError(f"Unexpected dictionary opcode at byte {position}.")
        position += 1
        identifier, byte_count = struct.unpack_from("<HH", blob, position)
        position += 4
        dictionary[identifier] = blob[position : position + byte_count].decode(
            "utf-16le"
        )
        position += byte_count
    return dictionary


def parse_document(blob: bytes, dictionary: dict[int, str]) -> dict[str, Any]:
    position = 0
    stack: list[dict[str, Any]] = []
    roots: list[dict[str, Any]] = []

    while position < len(blob):
        opcode_offset = position
        opcode = blob[position]
        position += 1

        if opcode == 0x0C:
            byte_count = struct.unpack_from("<I", blob, position)[0]
            position += 4 + byte_count
            continue

        if opcode in (0x01, 0x02):
            identifier = struct.unpack_from("<H", blob, position)[0]
            position += 2
            tag = dictionary[identifier]
            if opcode == 0x01:
                node = {"tag": tag, "attrs": {}, "children": []}
                if stack:
                    stack[-1]["children"].append(node)
                else:
                    roots.append(node)
                stack.append(node)
            else:
                if not stack or stack[-1]["tag"] != tag:
                    raise ValueError(f"Unbalanced AUP3 tag at byte {opcode_offset}.")
                stack.pop()
            continue

        if not stack:
            raise ValueError(f"Attribute outside an element at byte {opcode_offset}.")
        identifier = struct.unpack_from("<H", blob, position)[0]
        position += 2
        key = dictionary[identifier]

        if opcode == 0x03:
            byte_count = struct.unpack_from("<I", blob, position)[0]
            position += 4
            value: Any = blob[position : position + byte_count].decode("utf-16le")
            position += byte_count
        elif opcode in (0x04, 0x06):
            value = struct.unpack_from("<i", blob, position)[0]
            position += 4
        elif opcode == 0x05:
            value = bool(blob[position])
            position += 1
        elif opcode == 0x07:
            value = struct.unpack_from("<q", blob, position)[0]
            position += 8
        elif opcode == 0x08:
            value = struct.unpack_from("<I", blob, position)[0]
            position += 4
        elif opcode == 0x09:
            value = struct.unpack_from("<f", blob, position)[0]
            position += 4
        elif opcode == 0x0A:
            value = struct.unpack_from("<d", blob, position)[0]
            position += 8
            position += 4  # stored decimal precision
        else:
            raise ValueError(
                f"Unsupported AUP3 document opcode 0x{opcode:02x} "
                f"at byte {opcode_offset}."
            )
        stack[-1]["attrs"][key] = value

    if stack or len(roots) != 1:
        raise ValueError("The AUP3 binary-XML document is incomplete.")
    return roots[0]


def children(node: dict[str, Any], tag: str) -> list[dict[str, Any]]:
    return [child for child in node["children"] if child["tag"] == tag]


def reconstruct_track(
    connection: sqlite3.Connection, track: dict[str, Any]
) -> tuple[np.ndarray, int, float]:
    clips = children(track, "waveclip")
    if len(clips) != 1:
        raise ValueError("Expected exactly one wave clip in each supplied track.")
    clip = clips[0]
    sequences = children(clip, "sequence")
    if len(sequences) != 1:
        raise ValueError("Expected exactly one sequence in each supplied clip.")
    sequence = sequences[0]
    block_nodes = children(sequence, "waveblock")
    block_nodes.sort(key=lambda node: int(node["attrs"]["start"]))

    blocks: list[np.ndarray] = []
    for block_node in block_nodes:
        block_id = int(block_node["attrs"]["blockid"])
        row = connection.execute(
            "SELECT sampleformat, samples FROM sampleblocks WHERE blockid = ?",
            (block_id,),
        ).fetchone()
        if row is None:
            raise ValueError(f"Missing sample block {block_id}.")
        sample_format, sample_blob = row
        if int(sample_format) != 262159:
            raise ValueError(f"Unsupported sample format {sample_format}.")
        blocks.append(np.frombuffer(sample_blob, dtype="<f4").astype(np.float64))

    sample_count = int(sequence["attrs"]["numsamples"])
    samples = np.concatenate(blocks)[:sample_count]
    rate = int(track["attrs"]["rate"])

    trim_left = float(clip["attrs"].get("trimLeft", 0.0))
    trim_right = float(clip["attrs"].get("trimRight", 0.0))
    left_samples = max(0, round(trim_left * rate))
    right_samples = max(0, round(trim_right * rate))
    stop = sample_count - right_samples if right_samples else sample_count
    if stop <= left_samples:
        raise ValueError("The clip trims remove all audio samples.")
    visible = samples[left_samples:stop]

    timeline_start = float(clip["attrs"].get("offset", 0.0)) + trim_left
    timeline_samples = round(timeline_start * rate)
    if timeline_samples > 0:
        visible = np.concatenate([np.zeros(timeline_samples), visible])
    elif timeline_samples < 0:
        visible = visible[min(-timeline_samples, visible.size) :]

    return visible, rate, timeline_start


def extract_aup3(input_path: Path, output_path: Path) -> dict[str, Any]:
    connection = sqlite3.connect(
        f"file:{input_path.as_posix()}?mode=ro", uri=True
    )
    try:
        row = connection.execute("SELECT dict, doc FROM project WHERE id = 1").fetchone()
        if row is None:
            raise ValueError("The AUP3 project record is missing.")
        dictionary = parse_dictionary(row[0])
        project = parse_document(row[1], dictionary)
        tracks = children(project, "wavetrack")
        if len(tracks) < 1:
            raise ValueError("No waveform tracks were found in the AUP3 project.")

        channel_data = [reconstruct_track(connection, track) for track in tracks]
        rates = {entry[1] for entry in channel_data}
        if len(rates) != 1:
            raise ValueError("The supplied tracks do not share one sample rate.")
        rate = rates.pop()
        length = min(entry[0].size for entry in channel_data)
        audio = np.column_stack([entry[0][:length] for entry in channel_data])
    finally:
        connection.close()

    output_path.parent.mkdir(parents=True, exist_ok=True)
    pcm = np.round(np.clip(audio, -1.0, 1.0) * 32767.0).astype("<i2")
    with wave.open(str(output_path), "wb") as wav_file:
        wav_file.setnchannels(pcm.shape[1])
        wav_file.setsampwidth(2)
        wav_file.setframerate(rate)
        wav_file.writeframes(pcm.tobytes())

    return {
        "input": str(input_path),
        "output": str(output_path),
        "sample_rate_hz": rate,
        "channels": int(audio.shape[1]),
        "samples_per_channel": int(audio.shape[0]),
        "duration_seconds": float(audio.shape[0] / rate),
        "peak_absolute_amplitude": float(np.max(np.abs(audio))),
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, help="Source AUP3 project")
    parser.add_argument("output", type=Path, help="Destination WAV file")
    arguments = parser.parse_args()
    result = extract_aup3(arguments.input.resolve(), arguments.output.resolve())
    for key, value in result.items():
        print(f"{key}: {value}")


if __name__ == "__main__":
    main()
