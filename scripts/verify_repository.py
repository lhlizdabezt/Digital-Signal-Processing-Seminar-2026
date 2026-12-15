"""Validate the public DSP seminar repository without external packages."""

from __future__ import annotations

import json
import re
import struct
import sys
import wave
import zipfile
from xml.etree import ElementTree
from pathlib import Path
from urllib.parse import unquote


ROOT = Path(__file__).resolve().parents[1]
GITHUB_FILE_LIMIT = 100 * 1024 * 1024

REQUIRED_FILES = (
    "coursework/Group-3-Discrete-Time-Systems.docx",
    "coursework/Group-3-Discrete-Time-Systems.pdf",
    "coursework/Discrete-Time-Signals-and-Systems.typ",
    "coursework/Discrete-Time-Signals-and-Systems.pdf",
    "coursework/hw2_assets/q3a_block.svg",
    "coursework/hw2_assets/q3b_block.svg",
    "coursework/hw2_assets/q3c_block.svg",
    "coursework/homework-03/check_examples.py",
    "coursework/homework-03/Impulse-Response-Convolution-and-Stability.pdf",
    "coursework/homework-03/Impulse-Response-Convolution-and-Stability.typ",
    "coursework/homework-03/README.md",
    "00_Master_Report/Final_Seminar_2026_Master_Report.docx",
    "00_Master_Report/Final_Seminar_2026_Master_Report.pdf",
    "coursework/Discrete-Time-Fourier-and-z-Transforms.docx",
    "coursework/FIR-and-IIR-Filter-Design.docx",
    "coursework/FIR-and-IIR-Filter-Design.pdf",
    "coursework/build_filter_figure.py",
    "coursework/filter_figures/iir-prewarped-responses.png",
    "coursework/Discrete-Time-Fourier-and-z-Transforms.pdf",
    "coursework/build_transform_figures.py",
    "coursework/transform_figures/week4_frequency_domain_checks.png",
    "coursework/transform_figures/week5_linear_circular_convolution.png",
    "coursework/transform_figures/week5_dit_fft_checks.png",
    "coursework/transform_figures/week6_pole_zero_plots.png",
    "01_Speech_Command_Recognition/Topic01_Speech_Command_Recognition.m",
    "01_Speech_Command_Recognition/Topic01_Report.docx",
    "01_Speech_Command_Recognition/Topic01_Report.pdf",
    "02_Music_Note_Generation_and_Analysis/Topic02_Music_Note_Generation_and_Analysis.m",
    "02_Music_Note_Generation_and_Analysis/Topic02_Report.docx",
    "02_Music_Note_Generation_and_Analysis/Topic02_Report.pdf",
    "03_Linear_Equalizer/Topic03_Linear_Equalizer.m",
    "03_Linear_Equalizer/Topic03_Report.docx",
    "03_Linear_Equalizer/Topic03_Report.pdf",
    "04_Audio_Low_Pass_Filter/extract_aup3_audio.py",
    "04_Audio_Low_Pass_Filter/Music.wav",
    "04_Audio_Low_Pass_Filter/Topic04_Audio_Low_Pass_Filter.m",
    "04_Audio_Low_Pass_Filter/Topic04_Report.docx",
    "04_Audio_Low_Pass_Filter/Topic04_Report.pdf",
    "05_ECG_Notch_Filter/Topic05_ECG_Notch_Filter.ipynb",
    "05_ECG_Notch_Filter/Topic05_ECG_Notch_Filter.m",
    "05_ECG_Notch_Filter/Topic05_Report.docx",
    "05_ECG_Notch_Filter/Topic05_Report.pdf",
    "05_ECG_Notch_Filter/data/100m.mat",
)

FORBIDDEN_NAMES = {
    ".env",
    "id_rsa",
    "id_ed25519",
    "credentials.json",
    "secrets.json",
}


def check_required_files(errors: list[str]) -> None:
    for relative_path in REQUIRED_FILES:
        path = ROOT / relative_path
        if not path.is_file() or path.stat().st_size == 0:
            errors.append(f"Missing or empty required file: {relative_path}")


def check_file_hygiene(errors: list[str]) -> None:
    for path in ROOT.rglob("*"):
        if not path.is_file() or ".git" in path.parts:
            continue
        relative_path = path.relative_to(ROOT).as_posix()
        if path.stat().st_size >= GITHUB_FILE_LIMIT:
            errors.append(f"File reaches GitHub's 100 MiB limit: {relative_path}")
        if path.name.lower() in FORBIDDEN_NAMES:
            errors.append(f"Potential credential file found: {relative_path}")
        if path.suffix.lower() in {".pem", ".key", ".p12", ".pfx"}:
            errors.append(f"Potential private-key material found: {relative_path}")


def check_notebook(errors: list[str]) -> None:
    path = ROOT / "05_ECG_Notch_Filter/Topic05_ECG_Notch_Filter.ipynb"
    try:
        notebook = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        errors.append(f"Notebook is not valid UTF-8 JSON: {exc}")
        return
    cells = notebook.get("cells", [])
    if not any(cell.get("cell_type") == "code" for cell in cells):
        errors.append("Notebook contains no code cell.")


def check_wav_files(errors: list[str]) -> None:
    for path in ROOT.rglob("*.wav"):
        try:
            with wave.open(str(path), "rb") as audio:
                values = (
                    audio.getnchannels(),
                    audio.getframerate(),
                    audio.getsampwidth(),
                    audio.getnframes(),
                )
        except (OSError, EOFError, wave.Error) as exc:
            errors.append(f"Unreadable WAV {path.relative_to(ROOT)}: {exc}")
            continue
        if any(value <= 0 for value in values):
            errors.append(f"Invalid WAV metadata in {path.relative_to(ROOT)}: {values}")


def png_dimensions(path: Path) -> tuple[int, int]:
    with path.open("rb") as stream:
        header = stream.read(24)
    if len(header) != 24 or header[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("invalid PNG signature")
    return struct.unpack(">II", header[16:24])


def check_png_files(errors: list[str]) -> None:
    for path in ROOT.rglob("*.png"):
        try:
            width, height = png_dimensions(path)
        except (OSError, ValueError, struct.error) as exc:
            errors.append(f"Unreadable PNG {path.relative_to(ROOT)}: {exc}")
            continue
        if width <= 0 or height <= 0:
            errors.append(f"Invalid PNG dimensions in {path.relative_to(ROOT)}")


def check_readme_links(errors: list[str]) -> None:
    pattern = re.compile(r"(?<!!)\[[^\]]+\]\(([^)]+)\)")
    for markdown_path in ROOT.rglob("*.md"):
        text = markdown_path.read_text(encoding="utf-8")
        for raw_target in pattern.findall(text):
            target = raw_target.split("#", 1)[0].strip()
            if not target or target.startswith(("http://", "https://", "mailto:")):
                continue
            resolved = markdown_path.parent / unquote(target)
            if not resolved.exists():
                relative_markdown = markdown_path.relative_to(ROOT)
                errors.append(f"Broken relative link in {relative_markdown}: {raw_target}")


def check_readme_assets(errors: list[str]) -> None:
    for path in ROOT.rglob("*.svg"):
        try:
            data = path.read_text(encoding="utf-8")
        except (OSError, UnicodeError) as exc:
            errors.append(f"Unreadable SVG {path.relative_to(ROOT)}: {exc}")
            continue
        if any(ord(character) > 127 for character in data):
            errors.append(f"SVG is not ASCII-safe: {path.relative_to(ROOT)}")

    for path in ROOT.rglob("*.gif"):
        try:
            header = path.read_bytes()[:10]
        except OSError as exc:
            errors.append(f"Unreadable GIF {path.relative_to(ROOT)}: {exc}")
            continue
        if len(header) != 10 or header[:6] not in {b"GIF87a", b"GIF89a"}:
            errors.append(f"Invalid GIF signature: {path.relative_to(ROOT)}")
            continue
        width, height = struct.unpack("<HH", header[6:10])
        if width <= 0 or height <= 0:
            errors.append(f"Invalid GIF dimensions in {path.relative_to(ROOT)}")


def check_workbook(errors: list[str]) -> None:
    """Verify the public edition retains editable math and self-contained figures."""
    path = ROOT / "coursework/Group-3-Discrete-Time-Systems.docx"
    math = "{http://schemas.openxmlformats.org/officeDocument/2006/math}"
    drawing = "{http://schemas.openxmlformats.org/drawingml/2006/main}"
    try:
        with zipfile.ZipFile(path) as archive:
            doc = ElementTree.fromstring(archive.read("word/document.xml"))
            if len(list(doc.iter(math + "oMath"))) != 351:
                errors.append("Unexpected editable math count in the Group 3 workbook.")
            if len(list(doc.iter(drawing + "blip"))) != 16:
                errors.append("Expected 16 illustrations in the Group 3 workbook.")
            if archive.testzip() is not None:
                errors.append("The workbook has a damaged ZIP entry.")
            for name in archive.namelist():
                if name.endswith(".rels"):
                    for link in ElementTree.fromstring(archive.read(name)):
                        if link.get("TargetMode") == "External":
                            errors.append(f"External link in workbook part {name}.")
                        if link.get("Type", "").endswith("/image"):
                            if "word/" + link.get("Target", "") not in archive.namelist():
                                errors.append("Missing embedded workbook figure.")
    except (KeyError, OSError, zipfile.BadZipFile, ElementTree.ParseError) as exc:
        errors.append(f"Cannot read the Group 3 workbook: {exc}")


def main() -> int:
    errors: list[str] = []
    check_required_files(errors)
    check_workbook(errors)
    check_file_hygiene(errors)
    check_notebook(errors)
    check_wav_files(errors)
    check_png_files(errors)
    check_readme_links(errors)
    check_readme_assets(errors)

    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        print(f"Repository validation failed with {len(errors)} error(s).", file=sys.stderr)
        return 1

    files = sum(1 for path in ROOT.rglob("*") if path.is_file() and ".git" not in path.parts)
    print(f"Repository validation passed: {files} files checked.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
