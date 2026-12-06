from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np


ROOT = Path(__file__).resolve().parent
OUT = ROOT / "transform_figures"
OUT.mkdir(parents=True, exist_ok=True)

BLUE = "#0B4F8A"
RED = "#9B1C1C"
INK = "#1F2937"
GRAY = "#6B7280"


def stem(ax, n, values, title, color=BLUE):
    markerline, stemlines, _ = ax.stem(n, values, basefmt=" ")
    plt.setp(markerline, markersize=4.5, markerfacecolor=color, markeredgecolor=color)
    plt.setp(stemlines, linewidth=1.4, color=color)
    ax.axhline(0, color=INK, linewidth=0.65)
    ax.set_xticks(n)
    ax.set_title(title, fontsize=9, pad=5)
    ax.set_xlabel("n", fontsize=8)
    ax.grid(True, axis="y", alpha=0.22)
    ax.tick_params(labelsize=7)


def save(fig, name):
    path = OUT / name
    fig.savefig(path, dpi=220, bbox_inches="tight", facecolor="white")
    plt.close(fig)
    return path


def make_week4_figure():
    omega = np.linspace(-np.pi, np.pi, 2001)
    n = np.arange(-4, 5)
    x = np.array([1, 2, 3, 4, 0, 4, 3, 2, 1], dtype=float)
    X = np.exp(-1j * np.outer(omega, n)) @ x
    h_b = 1 / (1 - 0.8 * np.exp(-1j * omega))
    h_c = (1 + 0.5 * np.exp(-1j * omega)) / (1 - 0.5 * np.exp(-1j * omega))

    fig, ax = plt.subplots(2, 2, figsize=(10.2, 6.2))
    stem(ax[0, 0], n, x, "Week 4, Exercise 1(a): x[n]")
    ax[0, 0].set_ylabel("Amplitude", fontsize=8)
    ax[0, 1].plot(omega, np.abs(X), color=BLUE, linewidth=1.6)
    ax[0, 1].set_title(r"Week 4, Exercise 1(a): $|X(\omega)|$", fontsize=9)
    ax[0, 1].set_xlabel(r"$\omega$ (rad/sample)", fontsize=8)
    ax[0, 1].set_ylabel("Magnitude", fontsize=8)
    ax[0, 1].grid(True, alpha=0.22)
    xr = np.real_if_close(X).real
    phase = np.where(xr >= 0, 0.0, np.pi)
    phase[np.abs(xr) < 1e-8] = np.nan
    ax[1, 0].plot(omega, phase, color=RED, linewidth=1.3)
    ax[1, 0].set_title(r"Week 4, Exercise 1(a): $\angle X(\omega)$", fontsize=9)
    ax[1, 0].set_xlabel(r"$\omega$ (rad/sample)", fontsize=8)
    ax[1, 0].set_ylabel("Phase (rad)", fontsize=8)
    ax[1, 0].set_yticks([0, np.pi])
    ax[1, 0].set_yticklabels(["0", r"$\pi$"], fontsize=8)
    ax[1, 0].grid(True, alpha=0.22)
    ax[1, 1].plot(omega, np.abs(h_b), color=BLUE, linewidth=1.6, label=r"$|H_b(\omega)|$")
    ax[1, 1].plot(omega, np.abs(h_c), color=RED, linewidth=1.6, label=r"$|H_c(\omega)|$")
    ax[1, 1].set_title("Week 4, Exercise 3: magnitude responses", fontsize=9)
    ax[1, 1].set_xlabel(r"$\omega$ (rad/sample)", fontsize=8)
    ax[1, 1].set_ylabel("Magnitude", fontsize=8)
    ax[1, 1].grid(True, alpha=0.22)
    ax[1, 1].legend(fontsize=8, frameon=False)
    fig.tight_layout()
    return save(fig, "week4_frequency_domain_checks.png")


def make_convolution_figure():
    cases = [
        ("(a) N = 3", [1, 1, 1], [1, 1, 1], [1, 2, 3, 2, 1], [3, 3, 3]),
        ("(b) N = 4", [0, 1, 2, 3], [1, 2, 3, 4], [0, 1, 4, 10, 16, 17, 12], [16, 18, 16, 10]),
        ("(c) N = 7, zero-padded", [0, 1, 2, 3, 0, 0, 0], [1, 2, 3, 4, 0, 0, 0], [0, 1, 4, 10, 16, 17, 12], [0, 1, 4, 10, 16, 17, 12]),
    ]
    fig, axes = plt.subplots(3, 3, figsize=(10.3, 8.5))
    for row, (label, x, h, y_lin, y_cir) in enumerate(cases):
        stem(axes[row, 0], np.arange(len(x)), x, f"{label}: x[n]")
        markerline, stemlines, _ = axes[row, 1].stem(np.arange(len(h)), h, basefmt=" ")
        plt.setp(markerline, markersize=4.5, markerfacecolor=RED, markeredgecolor=RED)
        plt.setp(stemlines, linewidth=1.4, color=RED)
        axes[row, 1].axhline(0, color=INK, linewidth=0.65)
        axes[row, 1].set_xticks(np.arange(len(h)))
        axes[row, 1].set_title(f"{label}: h[n]", fontsize=9, pad=5)
        axes[row, 1].set_xlabel("n", fontsize=8)
        axes[row, 1].grid(True, axis="y", alpha=0.22)
        axes[row, 1].tick_params(labelsize=7)
        nlin = np.arange(len(y_lin))
        ncir = np.arange(len(y_cir))
        axes[row, 2].stem(nlin, y_lin, linefmt=BLUE, markerfmt="o", basefmt=" ", label="linear")
        axes[row, 2].stem(ncir, y_cir, linefmt=RED, markerfmt="s", basefmt=" ", label="circular")
        axes[row, 2].axhline(0, color=INK, linewidth=0.65)
        axes[row, 2].set_xticks(nlin)
        axes[row, 2].set_title(f"{label}: outputs", fontsize=9, pad=5)
        axes[row, 2].set_xlabel("n", fontsize=8)
        axes[row, 2].grid(True, axis="y", alpha=0.22)
        axes[row, 2].tick_params(labelsize=7)
        if row == 0:
            axes[row, 2].legend(fontsize=7, frameon=False, loc="upper left")
    fig.suptitle("Week 5, Exercise 3: Linear and Circular Convolution", fontsize=13, fontweight="bold", y=1.01)
    fig.tight_layout()
    return save(fig, "week5_linear_circular_convolution.png")


def make_fft_figure():
    fig, axes = plt.subplots(1, 2, figsize=(10.2, 4.1))
    ax = axes[0]
    stages = [0.08, 0.48, 0.88]
    labels = [["x[0]", "x[2]", "x[1]", "x[3]"], ["E[0]", "E[1]", "O[0]", "O[1]"], ["X[0]", "X[2]", "X[1]", "X[3]"]]
    ys = np.linspace(0.85, 0.15, 4)
    for s, x0 in enumerate(stages):
        for y, text in zip(ys, labels[s]):
            ax.text(x0, y, text, ha="center", va="center", fontsize=9,
                    bbox=dict(boxstyle="round,pad=0.25", facecolor="#F3F4F6", edgecolor="#9CA3AF"))
    for src in range(4):
        target_a = src // 2 * 2
        target_b = target_a + 1
        ax.plot([stages[0] + 0.045, stages[1] - 0.045], [ys[src], ys[target_a]], color=BLUE, linewidth=1.1)
        ax.plot([stages[0] + 0.045, stages[1] - 0.045], [ys[src], ys[target_b]], color=BLUE, linewidth=1.1)
    for pair in [(0, 2), (1, 3)]:
        ax.plot([stages[1] + 0.045, stages[2] - 0.045], [ys[pair[0]], ys[pair[0]]], color=RED, linewidth=1.2)
        ax.plot([stages[1] + 0.045, stages[2] - 0.045], [ys[pair[1]], ys[pair[1]]], color=RED, linewidth=1.2)
    ax.text(0.48, 0.97, "Radix-2 DIT decomposition", ha="center", fontsize=10, fontweight="bold")
    ax.text(0.70, 0.88, r"$W_4^0$", fontsize=8, color=RED)
    ax.text(0.70, 0.33, r"$W_4^1$", fontsize=8, color=RED)
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)
    ax.axis("off")
    ax = axes[1]
    inputs = [np.array([1, 1, -1, 0]), np.array([4, -3, 2, 1]), np.array([0.8, 0.6, 0, 0])]
    titles = ["(a)", "(b)", "(c), zero-padded"]
    width = 0.22
    ind = np.arange(4)
    for i, (x, title) in enumerate(zip(inputs, titles)):
        mag = np.abs(np.fft.fft(x))
        ax.bar(ind + (i - 1) * width, mag, width, label=title)
    ax.set_xticks(ind)
    ax.set_xlabel("k", fontsize=8)
    ax.set_ylabel(r"$|X[k]|$", fontsize=8)
    ax.set_title("Week 5, Exercise 1: 4-point DFT checks", fontsize=10)
    ax.grid(True, axis="y", alpha=0.22)
    ax.legend(fontsize=8, frameon=False)
    fig.tight_layout()
    return save(fig, "week5_dit_fft_checks.png")


def make_pole_zero_figure():
    systems = [
        ("(a)", [0.5j, -0.5j], [0.5, -1.5 + 0.5j, -1.5 - 0.5j], "Unstable"),
        ("(b)", [0.5], [-0.25, -0.5 + 0.5j, -0.5 - 0.5j], "Stable"),
        ("(c)", [-1, -1], [-2, -3], "Unstable"),
        ("(d)", [-2 + 1j, -2 - 1j], [0, -1 + np.sqrt(5)*1j, -1 - np.sqrt(5)*1j], "Unstable"),
    ]
    theta = np.linspace(0, 2 * np.pi, 500)
    fig, axes = plt.subplots(2, 2, figsize=(8.6, 8.1))
    for ax, (title, zeros, poles, verdict) in zip(axes.flat, systems):
        zeros = np.asarray(zeros, dtype=complex)
        poles = np.asarray(poles, dtype=complex)
        ax.plot(np.cos(theta), np.sin(theta), "--", color=GRAY, linewidth=1.0, label="unit circle")
        ax.scatter(zeros.real, zeros.imag, marker="o", s=76, facecolors="none", edgecolors=BLUE, linewidths=1.8, label="zeros")
        ax.scatter(poles.real, poles.imag, marker="x", s=78, color=RED, linewidths=2.0, label="poles")
        ax.axhline(0, color=INK, linewidth=0.65)
        ax.axvline(0, color=INK, linewidth=0.65)
        ax.set_aspect("equal", adjustable="box")
        radius = max(1.25, np.max(np.abs(np.r_[zeros.real, zeros.imag, poles.real, poles.imag])) + 0.45)
        ax.set_xlim(-radius, radius)
        ax.set_ylim(-radius, radius)
        ax.grid(True, alpha=0.22)
        ax.set_title(f"{title} {verdict}", fontsize=10)
        ax.set_xlabel("Re{z}", fontsize=8)
        ax.set_ylabel("Im{z}", fontsize=8)
        ax.tick_params(labelsize=7)
    axes.flat[0].legend(fontsize=8, frameon=False, loc="upper right")
    fig.suptitle("Week 6, Exercise 5: Pole-Zero Plots", fontsize=13, fontweight="bold")
    fig.tight_layout()
    return save(fig, "week6_pole_zero_plots.png")


def main():
    paths = [
        make_week4_figure(),
        make_convolution_figure(),
        make_fft_figure(),
        make_pole_zero_figure(),
    ]
    for path in paths:
        print(path)


if __name__ == "__main__":
    main()
