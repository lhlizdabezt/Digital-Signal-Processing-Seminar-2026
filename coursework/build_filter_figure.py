"""Reproduce the FIR/IIR report's coefficient and response checks."""

from pathlib import Path

import matplotlib
import numpy as np

matplotlib.use("Agg")
import matplotlib.pyplot as plt


OUTPUT = Path(__file__).with_name("filter_figures") / "iir-prewarped-responses.png"
FIR_SAMPLE_RATE = 8000
IIR_SAMPLE_RATE = 90
CUTOFF_DB = 20 * np.log10(1 / np.sqrt(2))


def check_fir():
    """Compare rounded coefficients against windowed ideal responses."""
    def lowpass(cutoff_hz, samples):
        normalized_cutoff = 2 * cutoff_hz / FIR_SAMPLE_RATE
        return normalized_cutoff * np.sinc(normalized_cutoff * samples)

    short_index = np.arange(-1, 2)
    long_index = np.arange(-2, 3)
    bandpass = lowpass(2400, long_index) - lowpass(2000, long_index)
    bandstop = (long_index == 0) - (lowpass(3600, long_index) - lowpass(3000, long_index))
    cases = [
        (lowpass(800, short_index), [0.187098, 0.200000, 0.187098]),
        (np.hamming(3) * ((short_index == 0) - lowpass(1000, short_index)),
         [-0.018006, 0.750000, -0.018006]),
        (np.hanning(5) * bandpass, [0, -0.007790, 0.100000, -0.007790, 0]),
        (np.blackman(5) * bandstop, [0, 0.043083, 0.850000, 0.043083, 0]),
    ]
    for calculated, published in cases:
        np.testing.assert_allclose(calculated, published, atol=0.5e-6, rtol=0)


def check_iir():
    """Derive the four prewarped Butterworth responses from the analog prototype."""
    k = 2 * IIR_SAMPLE_RATE
    lower, cutoff, upper = k * np.tan(np.pi * np.array([10, 15, 30]) / IIR_SAMPLE_RATE)
    bandwidth = upper - lower
    center_squared = lower * upper

    first_order_a = np.array([k + cutoff, cutoff - k])
    second_order_a = np.array([
        k**2 + bandwidth * k + center_squared,
        2 * (center_squared - k**2),
        k**2 - bandwidth * k + center_squared,
    ])

    cases = [
        ("Low-pass", [cutoff, cutoff], first_order_a, [15],
         [0.366025, 0.366025], [1, -0.267949]),
        ("High-pass", [k, -k], first_order_a, [15],
         [0.633975, -0.633975], [1, -0.267949]),
        ("Band-pass", [bandwidth * k, 0, -bandwidth * k], second_order_a, [10, 30],
         [0.456256, 0, -0.456256], [1, -0.246514, 0.087489]),
        ("Band-stop", [k**2 + center_squared, 2 * (center_squared - k**2), k**2 + center_squared],
         second_order_a, [10, 30], [0.543744, -0.246514, 0.543744], [1, -0.246514, 0.087489]),
    ]

    for name, numerator, denominator, edges, published_b, published_a in cases:
        b = numerator / denominator[0]
        a = denominator / denominator[0]
        np.testing.assert_allclose(b, published_b, atol=0.5e-6, rtol=0)
        np.testing.assert_allclose(a, published_a, atol=0.5e-6, rtol=0)
        np.testing.assert_allclose(response(b, a, edges), 1 / np.sqrt(2), atol=1e-13, rtol=0)
        pole_radius = np.max(np.abs(np.roots(a)))
        if pole_radius >= 1:
            raise ValueError(f"{name} is unstable with pole radius {pole_radius}")
        print(f"{name}: {len(edges)} prewarped edge check(s) passed; largest pole radius {pole_radius:.6f}")
        yield name, b, a


def response(b, a, frequency_hz):
    delay = np.exp(-2j * np.pi * np.asarray(frequency_hz) / IIR_SAMPLE_RATE)
    polynomial = np.polynomial.polynomial.polyval
    return np.abs(polynomial(delay, b) / polynomial(delay, a))


def main():
    check_fir()
    print("Four FIR coefficient checks passed.")
    designs = list(check_iir())

    frequencies = np.linspace(0, IIR_SAMPLE_RATE / 2, 3001)
    fig, ax = plt.subplots(figsize=(8.4, 4.75), layout="constrained")
    colors = ("#005b8f", "#a33b17", "#21604b", "#703c8c")
    styles = ("-", "--", "-.", ":")
    for (label, b, a), color, style in zip(designs, colors, styles, strict=True):
        magnitude_db = 20 * np.log10(np.maximum(response(b, a, frequencies), 1e-4))
        ax.plot(frequencies, magnitude_db, label=label, color=color, linestyle=style, linewidth=2)

    ax.axhline(CUTOFF_DB, color="#616772", linewidth=1, alpha=0.72)
    ax.set(
        title="Prewarped Butterworth IIR Responses at 90 Hz",
        xlabel="Frequency (Hz)",
        ylabel="Magnitude (dB)",
        xlim=(0, 45),
        ylim=(-50, 1),
        xticks=[0, 5, 10, 15, 20, 25, 30, 35, 40, 45],
    )
    ax.grid(alpha=0.23)
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.18), ncols=4, frameon=False)
    OUTPUT.parent.mkdir(exist_ok=True)
    fig.savefig(OUTPUT, dpi=175)
    plt.close(fig)


if __name__ == "__main__":
    main()
