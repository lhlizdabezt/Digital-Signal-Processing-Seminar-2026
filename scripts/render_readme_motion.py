"""Build the self-hosted README motion preview from checked-in evidence."""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "assets/dsp-seminar-motion.gif"
SIZE = (1200, 630)
BACKGROUND = "#07131f"
SURFACE = "#102438"
TEXT = "#eef6fb"
MUTED = "#a8bdca"
ACCENT = "#39b9a5"

SLIDES = (
    (
        "Music-note synthesis",
        "Waveform and FFT evidence for an equal-tempered B note",
        ROOT / "02_Music_Note_Generation_and_Analysis/outputs/topic02_b_note_analysis.png",
    ),
    (
        "Linear equalization",
        "Truncated inverse-series responses across three filter lengths",
        ROOT / "03_Linear_Equalizer/outputs/topic03_equalizer_lengths.png",
    ),
    (
        "Pilot-based estimation",
        "Channel estimate and equalized output from the known pilot sequence",
        ROOT / "03_Linear_Equalizer/outputs/topic03_pilot_equalization.png",
    ),
    (
        "Audio low-pass filtering",
        "First-order response comparison with noisy and filtered WAV evidence",
        ROOT / "04_Audio_Low_Pass_Filter/outputs/topic04_audio_spectra.png",
    ),
    (
        "ECG notch filtering",
        "Manual Butterworth order comparison for injected 50 Hz interference",
        ROOT / "05_ECG_Notch_Filter/outputs/topic05_order_comparison.png",
    ),
)


def font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    candidates = (
        Path("C:/Windows/Fonts/seguisb.ttf") if bold else Path("C:/Windows/Fonts/segoeui.ttf"),
        Path("C:/Windows/Fonts/arialbd.ttf") if bold else Path("C:/Windows/Fonts/arial.ttf"),
    )
    for candidate in candidates:
        if candidate.exists():
            return ImageFont.truetype(str(candidate), size=size)
    return ImageFont.load_default()


def fit_image(source: Image.Image, box: tuple[int, int]) -> Image.Image:
    image = source.convert("RGB")
    image.thumbnail(box, Image.Resampling.LANCZOS)
    canvas = Image.new("RGB", box, "#f7fafc")
    offset = ((box[0] - image.width) // 2, (box[1] - image.height) // 2)
    canvas.paste(image, offset)
    return canvas


def make_slide(title: str, subtitle: str, source_path: Path, index: int) -> Image.Image:
    frame = Image.new("RGB", SIZE, BACKGROUND)
    draw = ImageDraw.Draw(frame)
    draw.rounded_rectangle((54, 44, 1146, 586), radius=28, fill=SURFACE)
    draw.rectangle((54, 44, 67, 586), fill=ACCENT)
    draw.text((102, 82), "DIGITAL SIGNAL PROCESSING SEMINAR 2026", font=font(21, True), fill=ACCENT)
    draw.text((102, 126), title, font=font(42, True), fill=TEXT)
    draw.text((102, 184), subtitle, font=font(22), fill=MUTED)
    draw.text((1030, 84), f"{index + 1}/5", font=font(20, True), fill=MUTED)

    plot = fit_image(Image.open(source_path), (1010, 320))
    frame.paste(plot, (102, 232))
    return frame


def fade_sequence(slide: Image.Image) -> list[Image.Image]:
    blank = Image.new("RGB", SIZE, BACKGROUND)
    frames = [slide.copy() for _ in range(8)]
    frames.extend(Image.blend(slide, blank, step / 5) for step in range(1, 5))
    frames.append(blank)
    return frames


def main() -> None:
    slides = [make_slide(*slide, index) for index, slide in enumerate(SLIDES)]
    frames: list[Image.Image] = []
    for slide in slides:
        frames.extend(fade_sequence(slide))
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    frames[0].save(
        OUTPUT,
        save_all=True,
        append_images=frames[1:],
        duration=120,
        loop=0,
        optimize=True,
        disposal=2,
    )
    print(f"Wrote {OUTPUT} with {len(frames)} frames at {SIZE[0]}x{SIZE[1]}.")


if __name__ == "__main__":
    main()
