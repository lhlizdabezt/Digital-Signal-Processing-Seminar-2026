"""Check the four worked examples in the Group 3 DSP report using exact arithmetic."""

from fractions import Fraction as Q


def check(actual, expected):
    if actual != expected:
        raise ValueError(f"Expected {expected}, got {actual}")


def impulse_responses():
    # Each recurrence has the form y[n] = a y[n-1] + sum(b[k] x[n-k]).
    cases = [
        (0, {0: Q(1, 2), 2: Q(-1, 2)}, lambda n: Q((n == 0) - (n == 2), 2)),
        (Q(3, 4), {0: 1}, lambda n: Q(3, 4) ** n),
        (Q(-4, 5), {1: 1}, lambda n: Q(-4, 5) ** (n - 1) if n else 0),
        (Q(1, 2), {0: Q(1, 2)}, lambda n: Q(1, 2) ** (n + 1)),
    ]
    for coefficient, taps, expected in cases:
        previous = 0
        for n in range(32):
            previous = coefficient * previous + taps.get(n, 0)
            check(previous, expected(n))


def reverse_and_shift():
    cases = [
        ([0, 2, 2, 2, 3, 3, 0], [0, 3, 3, 2, 2, 2, 0]),
        ([0, -1, -1, 2, 2, -2, 0], [0, -2, 2, 2, -1, -1, 0]),
    ]
    for values, reversed_values in cases:
        sequence = dict(enumerate(values, start=-1))
        for c, first, last in ((0, -5, 1), (2, -3, 3), (-3, -8, 0)):
            samples = [sequence.get(c - k, 0) for k in range(first, last + 1)]
            check(samples, reversed_values + ([0, 0] if c == -3 else []))
            check(samples[-first], sequence.get(c, 0))


def convolution():
    # Each tuple contains x, h and the expected y, with their starting indices.
    cases = [
        ((0, [2, 1, 1]), (0, [2, 2, 2, 1, 1]), (0, [4, 6, 8, 6, 5, 2, 1])),
        ((-1, [1, 2, 3, 4, 5]), (0, [1, 2, 2]), (-1, [1, 4, 9, 14, 19, 18, 10])),
        ((-2, [2, 1, 2, 1]), (-1, [-1, -2, -2, 1]), (-3, [-2, -5, -8, -5, -5, 0, 1])),
    ]
    for (x0, x), (h0, h), (y0, expected) in cases:
        y = {}
        for i, xi in enumerate(x, start=x0):
            for j, hj in enumerate(h, start=h0):
                y[i + j] = y.get(i + j, 0) + xi * hj
        check(y, dict(enumerate(expected, start=y0)))
    for a in (Q(-4, 5), Q(0), Q(1, 2), Q(3, 4)):
        for n in range(32):
            check(sum(a ** k for k in range(n + 1)), (1 - a ** (n + 1)) / (1 - a))


def stability():
    check(sum(abs(tap) for tap in (Q(1, 2), 100, -20)), Q(241, 2))
    for ratio, expected in [(Q(3, 4), 4), (Q(2), None), (Q(-3, 2), None), (Q(-1, 2), 2)]:
        absolute_sum = 1 / (1 - abs(ratio)) if abs(ratio) < 1 else None
        check(absolute_sum, expected)


if __name__ == "__main__":
    impulse_responses()
    reverse_and_shift()
    convolution()
    stability()
    print("Impulse responses, sequence indices, convolutions and stability checks passed.")
