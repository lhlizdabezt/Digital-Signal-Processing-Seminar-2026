#set document(title: "Impulse Response, Convolution, and Stability", author: "Group 3, Digital Signal Processing")
#let blue = rgb("#173f52")
#let green = rgb("#126860")
#let rule = rgb("#abc0c6")
#set page(
  paper: "a4", margin: (top: 21mm, bottom: 21mm, x: 20mm),
  header: text(9pt, fill: blue, weight: "bold")[DIGITAL SIGNAL PROCESSING #h(1fr) HOMEWORK 3],
  footer: text(9pt, fill: blue)[Group 3  /  University of Science, VNU-HCM #h(1fr) #context counter(page).display("1 / 1", both: true)],
)
#set text(font: "Libertinus Serif", size: 11.5pt, lang: "en", region: "US")
#set par(leading: 0.66em, spacing: 0.93em)
#set heading(numbering: none)
#show heading.where(level: 1): set text(16pt, fill: blue)
#show heading.where(level: 2): set text(13pt, fill: green)
#set table(
  inset: (x: 6pt, y: 5.5pt), stroke: (x: none, y: 0.45pt + rule),
  fill: (x, y) => if y == 0 { rgb("#e5f0ef") },
)
#let head(body) = text(weight: "bold", fill: blue, body)

#text(20pt, fill: blue, weight: "bold")[Impulse Response, Convolution, and Stability]

#text(10pt, fill: green)[Group 3  /  24DTV\_DKD1  /  June 2026  /  Edited English edition]

All systems start at rest. Write $delta[n]$ for the unit impulse and $u[n]$ for the unit step, with $u[0] = 1$. A sample outside a listed finite range is zero. In the tables, *bold* marks the sample at index zero.

= 1. Response to a unit impulse

For a linear time-invariant (LTI) system, the output for $x[n] = delta[n]$ is the impulse response $h[n]$. Substitution gives the first samples directly. The recurrence then determines the rest.

#table(
  columns: (auto, 1fr, 0.92fr), align: (center, left, left),
  table.header(head[Case], head[Difference equation], head[Impulse response]),
  [(a)], [$y[n] = 0.5 x[n] - 0.5 x[n-2]$], [$0.5 delta[n] - 0.5 delta[n-2]$],
  [(b)], [$y[n] = 0.75 y[n-1] + x[n]$], [$(0.75)^n u[n]$],
  [(c)], [$y[n] = -0.8 y[n-1] + x[n-1]$], [$(-0.8)^(n-1) u[n-1]$],
  [(d)], [$y[n] = 0.5 y[n-1] + 0.5 x[n]$], [$(0.5)^(n+1) u[n]$],
)

*Check the delay in (c).* The forcing term is $delta[n-1]$. At $n = 0$ the response is zero. The first three nonzero samples are $h[1] = 1$, $h[2] = -0.8$, and $h[3] = 0.64$. The sign alternates, and the magnitude falls by a factor of 0.8 each step.

= 2. Reversal and shifting

Both sequences below run from $k = -1$ through $k = 5$. To compute $h[c-k]$, read the samples in reverse and assign the first sample to $k = c-5$. The final row for each sequence extends to $k = 0$ so the time origin remains visible.

#table(
  columns: (auto, 0.85fr, 0.9fr, 2fr), align: (center, left, left, left),
  table.header(head[Case], head[Sequence], head[Index range], head[Samples in increasing index order]),
  [(a)], [$h[k]$], [$-1$ to $5$], [$0, bold(2), 2, 2, 3, 3, 0$],
  [], [$h[-k]$], [$-5$ to $1$], [$0, 3, 3, 2, 2, bold(2), 0$],
  [], [$h[2-k]$], [$-3$ to $3$], [$0, 3, 3, bold(2), 2, 2, 0$],
  [], [$h[-k-3]$], [$-8$ to $0$], [$0, 3, 3, 2, 2, 2, 0, 0, bold(0)$],
  [(b)], [$h[k]$], [$-1$ to $5$], [$0, bold(-1), -1, 2, 2, -2, 0$],
  [], [$h[-k]$], [$-5$ to $1$], [$0, -2, 2, 2, -1, bold(-1), 0$],
  [], [$h[2-k]$], [$-3$ to $3$], [$0, -2, 2, bold(2), -1, -1, 0$],
  [], [$h[-k-3]$], [$-8$ to $0$], [$0, -2, 2, 2, -1, -1, 0, 0, bold(0)$],
)

For example, $h[2-k]$ at $k = 0$ reads the original sample $h[2]$, which equals 2 in both cases.

#pagebreak()
= 3. Linear convolution

For an LTI system with input $x[n]$ and impulse response $h[n]$, the output is

$ y[n] = sum_(k=-infinity)^infinity x[k] h[n-k]. $

== Finite sequences

The first output index is the sum of the first nonzero input indices. The table omits exterior zeros but retains any internal zero.

#table(
  columns: (auto, 1.15fr, 1fr, 1.35fr), align: (center, left, left, left),
  table.header(head[Case], head[$h[n]$], head[$x[n]$], head[$y[n]$]),
  [(a)], [$bold(2), 2, 2, 1, 1$], [$bold(2), 1, 1$], [$bold(4), 6, 8, 6, 5, 2, 1$],
  [(b)], [$bold(1), 2, 2$], [$1, bold(2), 3, 4, 5$], [$1, bold(4), 9, 14, 19, 18, 10$],
  [(c)], [$-1, bold(-2), -2, 1$], [$2, 1, bold(2), 1$], [$-2, -5, -8, bold(-5), -5, 0, 1$],
)

In (c), $x[n]$ starts at $n=-2$ and $h[n]$ at $n=-1$, so $y[n]$ starts at $n=-3$. At the origin,

$ y[0] = 2(1) + 1(-2) + 2(-2) + 1(-1) = -5. $

== A causal exponential and a step

In (d), let $x[n]=a^n u[n]$, $abs(a)<1$, and $h[n]=u[n]$. For $n<0$ the two factors in the sum never overlap. For $n>=0$, the terms run from $k=0$ to $k=n$, so

$ y[n] = (sum_(k=0)^n a^k) u[n] = (1-a^(n+1))/(1-a) u[n]. $

= 4. Bounded-input, bounded-output stability

An LTI system is BIBO stable precisely when $sum_(n=-infinity)^infinity abs(h[n]) < infinity$. The first case has three nonzero taps. For each remaining case, the absolute sum is geometric and converges only when the magnitude of the ratio is below one.

#table(
  columns: (auto, 1.7fr, 1fr, 0.65fr), align: (center, left, left, left),
  table.header(head[Case], head[Impulse response], head[Absolute sum], head[Result]),
  [(a)], [$0.5 delta[n] + 100 delta[n-2] - 20 delta[n-10]$], [$120.5$], [Stable],
  [(b)], [$(0.75)^n u[n]$], [$1/(1-0.75)=4$], [Stable],
  [(c)], [$2^n u[n]$], [Diverges], [Unstable],
  [(d)], [$(-1.5)^n u[n]$], [Diverges], [Unstable],
  [(e)], [$(-0.5)^n u[n]$], [$1/(1-0.5)=2$], [Stable],
)

#text(9.7pt)[*Course reference.* D. L. Khoa, “Lecture 3 — Analysis and Implementation of Time Domain Systems,” Faculty of Electronics and Telecommunications, University of Science, VNU-HCM, 2026. Adapted from the original Group 3 worked solutions prepared in June 2026.]
