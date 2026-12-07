#set document(
  title: "Finite-Inverse Equalization",
  author: "Digital Signal Processing Seminar Team, Group 3",
)
#set page(paper: "a4", margin: (x: 21mm, y: 17mm), numbering: "1")
#set text(font: "New Computer Modern", size: 11pt, lang: "en", region: "US")
#set par(leading: 0.66em)
#set heading(numbering: none)
#show heading.where(level: 1): set text(size: 15pt)

#align(center)[
  #text(size: 23pt, weight: "bold")[Finite-Inverse Equalization] \
  #v(2pt)
  Digital Signal Processing Seminar, Topic 3 \
  Luong Hai Long, Tran Tan Dat, Nguyen Duc Tin, Nguyen Thanh Phong, \
  Dang Khoi Nguyen, and Huynh Phuong Anh \
  University of Science, Vietnam National University Ho Chi Minh City
]

This worked example revisits the channel equalizer from the team's July 2026 seminar presentation. It derives the complete finite sequences and explains what the recovered prefix tells us about the equalizer.

= Channel and inverse

The transmitted sequence is $x = [1, 2, 3]$ and the channel impulse response is $h = [1, 3]$. Both start at index zero. Linear convolution gives $y = [1, 5, 9, 9]$. The causal inverse series of $H(z) = 1 + 3z^(-1)$ begins with $1, -3, 9, -27, 81$. Its length-$L$ truncation is

$ G_(L)(z) = sum_(k=0)^(L-1) (-3)^k z^(-k). $

Multiplying the channel by this finite geometric sum gives

$ H(z) G_(L)(z) = 1 - (-3)^L z^(-L), $
$ hat(x)_(L) [n] = x[n] - (-3)^L x[n-L]. $

The second term is a delayed, scaled replica. When $L$ is at least the length of the transmitted sequence, the replica begins after the final transmitted sample. The first three samples then match exactly in this noiseless example.

= Complete outputs

#figure(
  table(
    columns: (0.3fr, 0.95fr, 1.55fr),
    inset: 7pt,
    align: (center, left, left),
    table.header([$L$], [Inverse taps], [Output sequence]),
    [2], [`[1, -3]`], [`[1, 2, -6, -18, -27]`],
    [3], [`[1, -3, 9]`], [`[1, 2, 3, 27, 54, 81]`],
    [5], [`[1, -3, 9, -27, 81]`], [`[1, 2, 3, 0, 0, 243, 486, 729]`],
  ),
  kind: table,
  caption: [Finite equalizer output at every sample in the linear convolution.],
)

For $L = 2$, the replica overlaps the third input sample. For $L = 3$, the replica follows the three recovered samples immediately. For $L = 5$, two zero samples separate the recovered prefix from the replica.

#pagebreak()

= Residual tail and noise

#figure(
  image("../03_Linear_Equalizer/outputs/topic03_equalizer_lengths.png", width: 88%),
  caption: [Checked-in output for the three lengths. Each panel has its own amplitude scale.],
)

Each truncated equalizer is finite impulse response and is bounded-input, bounded-output stable. The exact causal inverse has a pole at $z = -3$ and region of convergence $abs(z) > 3$, which excludes the unit circle. Increasing $L$ moves the deterministic tail later while increasing its amplitude.

For additive zero-mean white noise of variance $sigma^2$ at the equalizer input, the steady-state output noise variance is $sigma^2 sum_(k=0)^(L-1) 9^k = sigma^2 (9^L - 1) / 8$. The variance gains for $L = 2, 3, 5$ are 10, 91, and 7,381. This calculation assumes the complete tap history is present and the input noise samples are uncorrelated.

= Reproduce the values

From the repository root, open MATLAB and run `03_Linear_Equalizer/Topic03_Linear_Equalizer.m`. The first section generates the three stem plots and prints full output vectors. Check the table directly with `conv(conv([1 2 3], [1 3]), (-3).^(0:L-1))` for each listed value of `L`.

Source code and the full seminar report are available in the #link("https://github.com/lhlizdabezt/Digital-Signal-Processing-Seminar-2026/tree/main/03_Linear_Equalizer")[Topic 3 repository folder].
