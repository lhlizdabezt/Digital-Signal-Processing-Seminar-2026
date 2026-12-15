# Verification Record

## Scope

The repository contains the clean submission artifacts for five seminar topics. Verification covers repository integrity, report-to-source traceability, basic media validity, and the stated execution boundary.

## Evidence matrix

| Topic | Source | Input | Generated evidence | Report |
|---|---|---|---|---|
| Speech command recognition | MATLAB | Three live recordings | Console scores and runtime plots | DOCX and PDF |
| Music-note synthesis | MATLAB | Defined equal-tempered note sequence | WAV and waveform/spectrum PNG files | DOCX and PDF |
| Linear equalizer | MATLAB | Fixed channel, pilot sequence, and seeded noise | Three comparison PNG files | DOCX and PDF |
| Audio low-pass filtering | MATLAB and Python | Included stereo WAV | Noisy/filtered WAV files and two PNG files | DOCX and PDF |
| ECG notch filtering | MATLAB and Jupyter | Included `100m.mat` record | Three PNG files and executed notebook output | DOCX and PDF |

## Automated repository checks

`scripts/verify_repository.py` performs the following deterministic checks with the Python standard library:

1. Confirm every required source, report, input, and evidence file exists.
2. Reject files at or above GitHub's 100 MiB per-file limit.
3. Parse the Jupyter notebook as JSON and require at least one code cell.
4. Open each WAV file and require a positive channel count, sample rate, sample width, and frame count.
5. Validate PNG signatures and positive image dimensions.
6. Detect common credential and private-key filenames.

The workflow checks the files on pushes to the main branch and on pull requests. It also runs [the Homework 3 verification script](../coursework/homework-03/check_examples.py). The script uses rational arithmetic to check 32 samples per recurrence, six sequence transformations, four convolution examples and five stability classifications.

## Public-release privacy review

Before publication, the six DOCX files were inspected at the OOXML level and the six exported PDFs were checked through text extraction. Institutional student identifiers were absent from all public source, DOCX, and PDF artifacts. The edited report pages were then rendered and visually reviewed to confirm that `Withheld` fits within the original tables without clipping or overflow.

## Technical review boundary

- The five reports were aligned to the supplied seminar handout and course lectures.
- Topics 2 through 5 were independently regenerated during submission preparation.
- Topic 1 requires microphone input and therefore remains an interactive experiment.
- Initial submission preparation used static and independent numerical checks. A December 2026 MATLAB R2025b run separately exercised the checked-in scripts for Topics 3–5.
- The automated repository check is not a replacement for native MATLAB execution.

| Native run | Observed output |
|---|---|
| Topic 3 | The pilot-based equalizer recovered the leading sequence `[5, 6, 7]` and retained a residual tail. |
| Topic 4 | At 44.1 kHz, the maximum difference between manually derived and toolbox first-order IIR coefficients was `5.551e-17`. |
| Topic 5 | On the supplied ECG segment with injected 50 Hz interference, prototype order 1 had the lowest post-transient waveform RMSE among the four tested orders. |

## Reproduction checklist

- [ ] Confirm the active MATLAB directory is the selected topic directory.
- [ ] Confirm the required input file is present.
- [ ] Run the topic script from a clean MATLAB session.
- [ ] Compare parameters and assumptions with the corresponding report.
- [ ] Compare the newly generated evidence with `outputs/`.
- [ ] Record MATLAB version and toolbox availability when reporting a discrepancy.

## Known limits

- Speech recognition uses speaker-specific template matching and does not establish speaker-independent accuracy.
- Zero-padding refines the displayed FFT grid but does not add spectral information.
- The linear equalizer is a finite truncation of an unstable exact causal inverse.
- The audio filters are first-order teaching examples, not mastering-grade filters.
- The ECG record is used for a signal-processing exercise only. It is not a clinical validation dataset in this repository.
