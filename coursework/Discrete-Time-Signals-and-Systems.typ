#let student = (
  name: "Luong Hai Long",
  id: "Withheld",
  university_top: "VIET NAM NATIONAL UNIVERSITY HO CHI MINH CITY",
  university_name: "UNIVERSITY OF SCIENCE",
  faculty: "FACULTY OF ELECTRONICS AND TELECOMMUNICATIONS",
  course: "DIGITAL SIGNAL PROCESSING",
  homework: "HOMEWORK #2",
  class_name: "22DTV_CLC1",
  city_time: "Ho Chi Minh City, May 2026",
)

#set document(title: student.homework, author: student.name)
#set page(
  paper: "a4",
  margin: (top: 2cm, bottom: 2cm, left: 2.5cm, right: 2cm),
)
#set text(
  font: "Times New Roman",
  size: 12.5pt,
  lang: "en",
  top-edge: 0.8em,
  bottom-edge: -0.2em,
)
#set par(
  justify: true,
  leading: 0.82em,
  first-line-indent: (amount: 1.05cm, all: true),
)
#set heading(numbering: none)
#set math.equation(numbering: none)
#show math.equation: set block(breakable: true)
#set figure(numbering: "1")
#set figure.caption(separator: [: ])

#let page_footer = context align(right)[#counter(page).display()]

#let noindent(body) = [
  #set par(first-line-indent: 0pt)
  #body
]

#let cellhead(body) = [
  #set par(first-line-indent: 0pt, justify: false)
  #text(weight: "bold")[#body]
]

#let cell(body) = [
  #set par(first-line-indent: 0pt, justify: true)
  #body
]

#let callout(
  title,
  body,
  fill-color: luma(247),
  stroke-color: luma(155),
  breakable: true,
) = block(
  width: 100%,
  inset: 8pt,
  fill: fill-color,
  stroke: 0.55pt + stroke-color,
  radius: 4pt,
  breakable: breakable,
  [
    #set par(first-line-indent: 0pt, justify: true)
    #text(weight: "bold")[#title]
    #v(0.05cm)
    #body
  ],
)

#let final_answer(body) = callout(
  [Final answer.],
  body,
  fill-color: rgb("#f5fbf7"),
  stroke-color: rgb("#3d7b53"),
  breakable: false,
)

#let statement(body) = callout([Problem statement.], body)

#let sample_table(..rows) = table(
  columns: (3.0cm, 3.0cm),
  inset: 5pt,
  stroke: 0.45pt + luma(175),
  [#cellhead[$n$]], [#cellhead[$x[n]$]],
  ..rows.pos(),
)

#show heading.where(level: 1): it => [
  #pagebreak(weak: true)
  #v(0.08cm)
  #align(center)[#text(15.5pt, weight: "bold")[#it.body]]
  #v(0.10cm)
  #align(center)[#rect(width: 6.2cm, height: 0.65pt, fill: black)]
  #v(0.20cm)
]

#show heading.where(level: 2): it => block(width: 100%, breakable: true, [
  #set par(first-line-indent: 0pt, justify: false)
  #v(0.10cm)
  #text(13.2pt, weight: "bold")[#it.body]
  #v(0.05cm)
])

#let cover_page() = [
  #set page(numbering: none, footer: none)
  #rect(
    stroke: 4.2pt,
    inset: 7pt,
    width: 100%,
    height: 100%,
    [
      #rect(
        stroke: 1.1pt,
        inset: 13pt,
        width: 100%,
        height: 100%,
        [
          #align(center)[
            #stack(
              dir: ttb,
              spacing: 0.13cm,
              text(12pt, weight: "bold")[#student.university_top],
              text(12pt, weight: "bold")[#student.university_name],
              text(12pt, weight: "bold")[#student.faculty],
            )
          ]

          #v(1.0cm)
          #align(center)[#text(13pt, weight: "bold")[#student.course]]
          #v(0.13cm)
          #align(center)[#text(13pt, weight: "bold")[#student.homework]]
          #v(0.25cm)
          #align(center)[#rect(width: 4.2cm, height: 0.7pt, fill: black)]

          #v(1.0cm)
          #align(center)[#pad(left: 0.55cm, right: 0.55cm)[
            #text(17pt, weight: "bold")[DISCRETE-TIME SIGNALS AND SYSTEMS]
          ]]
          #v(0.14cm)
          #align(center)[#text(
            12pt,
            style: "italic",
          )[Worked solution with sequence sketches, block diagrams, and system classification]]
          #v(0.22cm)
          #align(center)[#rect(width: 10.8cm, height: 0.7pt, fill: black)]

          #v(1.05cm)
          #grid(
            columns: (4.2cm, 0.28cm, 1fr),
            row-gutter: 0.18cm,
            [Student], [:], [#student.name],
            [Student ID], [:], [#student.id],
            [Class], [:], [#student.class_name],
            [Course], [:], [#student.course],
          )

          #v(1fr)
          #align(center)[#text(12pt, weight: "bold")[#student.city_time]]
        ],
      )
    ],
  )
  #pagebreak()
]

#cover_page()

#set page(numbering: "1", footer: page_footer)
#counter(page).update(1)

= REFERENCE BASIS AND REQUIREMENT COVERAGE

#noindent[
  This solution follows the notation and definitions used in the course lectures. The unit sample sequence satisfies $delta[n] = 1$ at $n = 0$ and $delta[n] = 0$ otherwise. Therefore, $delta[n-k]$ is nonzero only at $n = k$, while $delta[n+k] = delta[n-(-k)]$ is nonzero at $n = -k$.
]

$
  x[n] = sum_(k=-infinity)^infinity x[k] delta[n-k]
$

#noindent[
  For block diagrams, each $z^(-1)$ block is one unit delay. For classification problems, the checks are:
]

#table(
  columns: (3.2cm, 1fr),
  inset: 5pt,
  stroke: 0.45pt + luma(175),
  [#cellhead[Property]], [#cellhead[Criterion used in the solution]],
  [Linearity],
  [#cell[For arbitrary constants $a$ and $b$, the output to $a x_1[n] + b x_2[n]$ must equal $a y_1[n] + b y_2[n]$.]],

  [Time invariance],
  [#cell[If $x[n] -> y[n]$, then the shifted input $x[n-n_0]$ must produce $y[n-n_0]$ for every integer shift $n_0$.]],

  [Causality],
  [#cell[$y[n]$ may depend only on present and past input values, and on already available past output values in recursive systems.]],
)

#v(0.15cm)

#callout([Requirement coverage.], [
  #set par(first-line-indent: 0pt, justify: false, leading: 0.70em)
  #grid(
    columns: (0.8cm, 1fr),
    row-gutter: 0.08cm,
    [1.], [Sequence sketches from shifted impulses.],
    [2.], [Delta expressions from the two given sketches.],
    [3.], [Direct-form block diagrams for the three difference equations.],
    [4.], [Linearity classification by homogeneity and superposition.],
    [5.], [Time-invariance tests with an arbitrary shift $n_0$.],
    [6.], [Causality classification from present, past, and future dependence.],
  )
])

= PROBLEM 1 - SEQUENCE SKETCHES

== Problem 1(a)

#statement[
  Sketch $x[n] = 3 delta[n+2] - 0.5 delta[n] + 5 delta[n-1] - 4 delta[n-5]$.
]

Because $delta[n-k]$ is active at $n = k$, each shifted impulse contributes one sample:

$
   3 delta[n+2] & = 3 delta[n-(-2)] " gives " x[-2] = 3, \
  -0.5 delta[n] & = -0.5 delta[n-0] " gives " x[0] = -0.5, \
   5 delta[n-1] & = 5 delta[n-1] " gives " x[1] = 5, \
  -4 delta[n-5] & = -4 delta[n-5] " gives " x[5] = -4.
$

#align(center)[
  #sample_table(
    [$-2$],
    [$3$],
    [$0$],
    [$-0.5$],
    [$1$],
    [$5$],
    [$5$],
    [$-4$],
  )
]

#figure(
  image("hw2_assets/q1a_stem.svg", width: 100%),
  caption: [Stem sketch for Problem 1(a).],
)

#final_answer[
  $x[-2] = 3$, $x[0] = -0.5$, $x[1] = 5$, $x[5] = -4$, and $x[n] = 0$ for all other integer $n$.
]

== Problem 1(b)

#statement[
  Sketch $x[n] = delta[n+1] - 2 delta[n-1] + 5 delta[n-4]$.
]

The nonzero positions are:

$
     delta[n+1] & = delta[n-(-1)] " gives " x[-1] = 1, \
  -2 delta[n-1] & " gives " x[1] = -2, \
   5 delta[n-4] & " gives " x[4] = 5.
$

#align(center)[
  #sample_table(
    [$-1$],
    [$1$],
    [$1$],
    [$-2$],
    [$4$],
    [$5$],
  )
]

#figure(
  image("hw2_assets/q1b_stem.svg", width: 100%),
  caption: [Stem sketch for Problem 1(b).],
)

#final_answer[
  $x[-1] = 1$, $x[1] = -2$, $x[4] = 5$, and $x[n] = 0$ for all other integer $n$.
]

== Problem 1(c)

#statement[
  Sketch $x[n] = 2 delta[n+3] - 0.5 delta[n+1] - 5 delta[n-2] - 4 delta[n-5]$.
]

The impulse locations are obtained term by term:

$
     2 delta[n+3] & = 2 delta[n-(-3)] " gives " x[-3] = 2, \
  -0.5 delta[n+1] & = -0.5 delta[n-(-1)] " gives " x[-1] = -0.5, \
    -5 delta[n-2] & " gives " x[2] = -5, \
    -4 delta[n-5] & " gives " x[5] = -4.
$

#align(center)[
  #sample_table(
    [$-3$],
    [$2$],
    [$-1$],
    [$-0.5$],
    [$2$],
    [$-5$],
    [$5$],
    [$-4$],
  )
]

#figure(
  image("hw2_assets/q1c_stem.svg", width: 100%),
  caption: [Stem sketch for Problem 1(c).],
)

#final_answer[
  $x[-3] = 2$, $x[-1] = -0.5$, $x[2] = -5$, $x[5] = -4$, and $x[n] = 0$ for all other integer $n$.
]

= PROBLEM 2 - DELTA EXPRESSIONS

== Problem 2(a)

#statement[
  Write an expression for the first sketched digital signal using the unit sample sequence and shifted unit sample sequences.
]

Reading the plotted stems gives:

$
  x[1] = 1, "   " x[2] = -1, "   " x[4] = 1, "   " x[5] = -1.
$

#figure(
  image("hw2_assets/q2a_stem.svg", width: 100%),
  caption: [Clean reconstruction of the first given sketch.],
)

Using $x[n] = sum_k x[k] delta[n-k]$:

$
  x[n]
  &= 1 dot delta[n-1] + (-1) dot delta[n-2] + 1 dot delta[n-4] + (-1) dot delta[n-5] \
  &= delta[n-1] - delta[n-2] + delta[n-4] - delta[n-5].
$

#final_answer[
  $x[n] = delta[n-1] - delta[n-2] + delta[n-4] - delta[n-5]$.
]

== Problem 2(b)

#statement[
  Write an expression for the second sketched digital signal using the unit sample sequence and shifted unit sample sequences.
]

The nonzero samples read from the sketch are:

$
  x[0] = 3, "   " x[1] = 1, "   " x[2] = 2, "   " x[3] = 1, "   " x[5] = 1.
$

#figure(
  image("hw2_assets/q2b_stem.svg", width: 100%),
  caption: [Clean reconstruction of the second given sketch.],
)

Therefore:

$
  x[n]
  &= 3 delta[n] + 1 dot delta[n-1] + 2 delta[n-2] + 1 dot delta[n-3] + 1 dot delta[n-5] \
  &= 3 delta[n] + delta[n-1] + 2 delta[n-2] + delta[n-3] + delta[n-5].
$

#final_answer[
  $x[n] = 3 delta[n] + delta[n-1] + 2 delta[n-2] + delta[n-3] + delta[n-5]$.
]

= PROBLEM 3 - BLOCK DIAGRAMS

#noindent[
  The systems are drawn under the rest condition stated in the assignment: $x[n] = 0$ and $y[n] = 0$ for $n < 0$. Each $z^(-1)$ block is a one-sample delay.
]

== Problem 3(a)

#statement[
  Sketch the block diagram for $y[n] - y[n-1] = 0.5 x[n] - 2 x[n-1]$.
]

First solve for the present output:

$
  y[n] - y[n-1] & = 0.5 x[n] - 2 x[n-1] \
           y[n] & = y[n-1] + 0.5 x[n] - 2 x[n-1].
$

This is a recursive system because the current output uses the delayed output $y[n-1]$.

#figure(
  image("hw2_assets/q3a_block.svg", width: 100%),
  caption: [Direct-form block diagram for Problem 3(a).],
)

#final_answer[
  Use three adder inputs: $0.5x[n]$, $-2x[n-1]$, and $y[n-1]$. The $x[n-1]$ and $y[n-1]$ terms are generated by one $z^(-1)$ delay each.
]

== Problem 3(b)

#statement[
  Sketch the block diagram for $y[n] = x[n] - 0.7x[n-1] - 0.2x[n-3]$.
]

This system is nonrecursive because it contains only present and delayed input samples. The input is split into three taps:

$
  y[n] = 1 dot x[n] + (-0.7) x[n-1] + (-0.2) x[n-3].
$

#figure(
  image("hw2_assets/q3b_block.svg", width: 100%),
  caption: [Tapped-delay block diagram for Problem 3(b).],
)

#final_answer[
  Use a tapped delay line with gains $1$, $-0.7$, and $-0.2$ applied to $x[n]$, $x[n-1]$, and $x[n-3]$, respectively, then sum the three branches.
]

== Problem 3(c)

#statement[
  Sketch the block diagram for $y[n] = 0.5 y[n-1] + 2x[n]$.
]

The present output is the sum of a scaled present input and a scaled delayed output:

$
  y[n] = 2 x[n] + 0.5 y[n-1].
$

#figure(
  image("hw2_assets/q3c_block.svg", width: 100%),
  caption: [Recursive block diagram for Problem 3(c).],
)

= PROBLEM 4 - LINEARITY

== Problem 4(a)

#statement[
  Determine whether $y[n] = 5x[n] + 2x^2[n]$ is a linear system.
]

Check homogeneity with an arbitrary scalar $alpha$:

$
  T{alpha x[n]} & = 5 alpha x[n] + 2 (alpha x[n])^2 \
                & = 5 alpha x[n] + 2 alpha^2 x^2[n], \
  alpha T{x[n]} & = alpha (5x[n] + 2x^2[n]) \
                & = 5 alpha x[n] + 2 alpha x^2[n].
$

Since $2 alpha^2 x^2[n] != 2 alpha x^2[n]$ in general, homogeneity fails.

#final_answer[
  The system is nonlinear.
]

== Problem 4(b)

#statement[
  Determine whether $y[n] = x[n-1] + 4x[n]$ is a linear system.
]

Let $x[n] = a x_1[n] + b x_2[n]$. Then:

$
  y[n] & = (a x_1[n-1] + b x_2[n-1]) + 4(a x_1[n] + b x_2[n]) \
       & = a(x_1[n-1] + 4x_1[n]) + b(x_2[n-1] + 4x_2[n]) \
       & = a y_1[n] + b y_2[n].
$

The superposition property holds for arbitrary $a$, $b$, $x_1[n]$, and $x_2[n]$.

#final_answer[
  The system is linear.
]

== Problem 4(c)

#statement[
  Determine whether $y[n] = 4x^3[n-1] - 2x[n]$ is a linear system.
]

Check homogeneity:

$
  T{alpha x[n]} & = 4(alpha x[n-1])^3 - 2 alpha x[n] \
                & = 4 alpha^3 x^3[n-1] - 2 alpha x[n], \
  alpha T{x[n]} & = alpha(4x^3[n-1] - 2x[n]) \
                & = 4 alpha x^3[n-1] - 2 alpha x[n].
$

Since $4 alpha^3 x^3[n-1] != 4 alpha x^3[n-1]$ in general, homogeneity fails.

#final_answer[
  The system is nonlinear.
]

#final_answer[
  Among the three systems in Problem 4, only $y[n] = x[n-1] + 4x[n]$ is linear.
]

= PROBLEM 5 - TIME INVARIANCE

#noindent[
  Let $n_0$ be an arbitrary integer shift and define the shifted input $x_s[n] = x[n-n_0]$. A system is time-invariant only if $T{x_s[n]} = y[n-n_0]$ for every $x[n]$ and every $n_0$.
]

== Problem 5(a)

#statement[
  Test $y[n] = -5x[n-10]$.
]

For the shifted input:

$
  T{x_s[n]} & = -5 x_s[n-10] \
            & = -5 x[(n-10)-n_0] \
            & = -5 x[n-n_0-10].
$

The shifted original output is:

$
  y[n-n_0] = -5 x[(n-n_0)-10] = -5x[n-n_0-10].
$

Both expressions are identical.

#final_answer[
  The system $y[n] = -5x[n-10]$ is time-invariant.
]

== Problem 5(b)

#statement[
  Test $y[n] = x[-n]$.
]

For the shifted input:

$
  T{x_s[n]} = x_s[-n] = x[-n-n_0].
$

The shifted original output is:

$
  y[n-n_0] = x[-(n-n_0)] = x[-n+n_0].
$

Since $x[-n-n_0] != x[-n+n_0]$ in general, the required equality fails.

#final_answer[
  The system $y[n] = x[-n]$ is time-varying.
]

== Problem 5(c)

#statement[
  Test $y[n] = 4x[n^2]$.
]

For the shifted input:

$
  T{x_s[n]} = 4x_s[n^2] = 4x[n^2-n_0].
$

The shifted original output is:

$
  y[n-n_0] = 4x[(n-n_0)^2].
$

In general:

$
  n^2 - n_0 != (n-n_0)^2 = n^2 - 2 n n_0 + n_0^2.
$

Thus the shifted-input response is not the delayed version of the original response.

#final_answer[
  The system $y[n] = 4x[n^2]$ is time-varying.
]

#final_answer[
  Among the three systems in Problem 5, only $y[n] = -5x[n-10]$ is time-invariant.
]

= PROBLEM 6 - CAUSALITY

== Problem 6(a)

#statement[
  Determine whether $y[n] = 0.5x[n] + 100x[n-2] - 20x[n-10]$ is causal.
]

The output at time $n$ depends on $x[n]$, $x[n-2]$, and $x[n-10]$. These are the present input and past input samples only.

#final_answer[
  The system is causal.
]

== Problem 6(b)

#statement[
  Determine whether $y[n] = x[n+4] + 0.5x[n] - 2x[n-2]$ is causal.
]

The term $x[n+4]$ is a future input sample because it occurs four samples after the current time $n$.

#final_answer[
  The system is noncausal.
]

== Problem 6(c)

#statement[
  Determine whether $y[n] = -0.4y[n-1] + x[n+2]$ is causal.
]

The term $y[n-1]$ is a past output and is available in a recursive realization under rest conditions. However, $x[n+2]$ is a future input sample. A system that depends on future input values cannot be causal.

#noindent[
  Therefore, system (c) is noncausal. Overall, only system (a) is causal; systems (b) and (c) are noncausal because they depend on future input samples.
]

= REFERENCES

#noindent[
  [1] Dang Le Khoa, "Lecture 2 - Discrete Time Signals and Systems," Faculty of Electronics and Telecommunications, University of Science, VNU-HCM, 2026. Used for unit sample sequences, time shifting, block diagram elements, and classifications of discrete-time systems.
]

#noindent[
  [2] Dang Le Khoa, "Lecture 3 - Analysis and Implementation of Time Domain Systems," Faculty of Electronics and Telecommunications, University of Science, VNU-HCM, 2026. Used for signal resolution into shifted impulses and difference-equation implementation.
]
