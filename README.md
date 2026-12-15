# Digital Signal Processing Seminar 2026

<p align="center">
  <img src="assets/dsp-seminar-hero.svg" alt="Digital Signal Processing Seminar 2026: five MATLAB and Jupyter studies" width="100%">
</p>

<p align="center">
  <a href="https://github.com/lhlizdabezt/Digital-Signal-Processing-Seminar-2026/actions/workflows/validate.yml"><img alt="Repository validation" src="https://github.com/lhlizdabezt/Digital-Signal-Processing-Seminar-2026/actions/workflows/validate.yml/badge.svg"></a>
</p>

A six-person team at the University of Science, VNU-HCM, used MATLAB and Jupyter to study speech commands, musical notes, equalization, audio filters, and ECG interference. Each study links its code to a report and the available outputs. The [verification notes](#verification) distinguish recorded results from the live microphone experiment.

## Project overview

| Study | Engineering question | Method | Evidence |
|---|---|---|---|
| Speech command recognition | Can two recorded commands be distinguished after controlled noise injection? | Mean removal, energy normalization, and normalized cross-correlation | [MATLAB source](01_Speech_Command_Recognition/Topic01_Speech_Command_Recognition.m) and [report](01_Speech_Command_Recognition/Topic01_Report.pdf) |
| Music-note synthesis and analysis | Does the generated B note produce the expected dominant spectral component? | Equal-tempered synthesis, FFT, one-sided magnitude spectrum, and WAV export | [MATLAB source](02_Music_Note_Generation_and_Analysis/Topic02_Music_Note_Generation_and_Analysis.m), [plot](02_Music_Note_Generation_and_Analysis/outputs/topic02_b_note_analysis.png), and [report](02_Music_Note_Generation_and_Analysis/Topic02_Report.pdf) |
| Linear equalizer | How does truncation length affect a causal inverse-series equalizer? | Convolution, finite inverse sequence, attenuation/noise study, and pilot-based estimation | [MATLAB source](03_Linear_Equalizer/Topic03_Linear_Equalizer.m), [result figures](03_Linear_Equalizer/outputs), and [report](03_Linear_Equalizer/Topic03_Report.pdf) |
| Audio low-pass filtering | How do first-order FIR and IIR filters change a noisy stereo recording? | Manual coefficient derivation, software comparison, frequency response, and WAV output | [MATLAB source](04_Audio_Low_Pass_Filter/Topic04_Audio_Low_Pass_Filter.m), [audio extractor](04_Audio_Low_Pass_Filter/extract_aup3_audio.py), and [report](04_Audio_Low_Pass_Filter/Topic04_Report.pdf) |
| ECG notch filtering | How does Butterworth prototype order affect suppression of injected 50 Hz interference? | Manual low-pass-to-bandstop transformation, bilinear mapping, and FFT-based comparison | [MATLAB source](05_ECG_Notch_Filter/Topic05_ECG_Notch_Filter.m), [Jupyter notebook](05_ECG_Notch_Filter/Topic05_ECG_Notch_Filter.ipynb), [figures](05_ECG_Notch_Filter/outputs), and [report](05_ECG_Notch_Filter/Topic05_Report.pdf) |

<p align="center">
  <img src="assets/dsp-seminar-motion.gif" alt="Rotating preview of five generated seminar plots" width="92%">
</p>

## Selected results

| Truncated inverse equalizer | Butterworth notch response |
|---|---|
| ![Stem plots comparing truncated equalizer lengths 2, 3, and 5](03_Linear_Equalizer/outputs/topic03_equalizer_lengths.png) | ![Designed digital notch responses for four Butterworth prototype orders](05_ECG_Notch_Filter/outputs/topic05_frequency_response.png) |
| Section 3 compares the leading recovered samples and the residual tail for each length. | Section 5 compares notch responses at 50 Hz and reports waveform error against the supplied ECG record. |

## Repository map

```text
.
|-- 00_Master_Report/
|-- 01_Speech_Command_Recognition/
|-- 02_Music_Note_Generation_and_Analysis/
|-- 03_Linear_Equalizer/
|-- 04_Audio_Low_Pass_Filter/
|-- 05_ECG_Notch_Filter/
|-- assets/
|-- coursework/
|-- docs/
|-- seminar/
`-- scripts/
```

Each topic directory keeps the implementation beside its report and generated evidence. The consolidated [master report](00_Master_Report/Final_Seminar_2026_Master_Report.pdf) provides the full seminar narrative.

### Seminar presentation

The eight-slide English public edition covers the five studies, credits all six team members, and links each result to its implementation and report. The ECG comparison uses the validated order sweep from the executed notebook. Download the [editable PowerPoint](seminar/Digital-Signal-Processing-Seminar.pptx) or [slide PDF](seminar/Digital-Signal-Processing-Seminar.pdf).

[![Seminar slide comparing ECG waveform error and pole magnitude for four Butterworth prototypes](assets/ecg-order-selection-slide.png)](seminar/Digital-Signal-Processing-Seminar.pdf)

The [finite-inverse equalization worked example](seminar/Finite-Inverse-Equalization.pdf) expands the Topic 3 presentation. It derives all samples for the three tested lengths and explains the residual tail and white-noise gain. The [editable Typst source](seminar/Finite-Inverse-Equalization.typ) compiles from the repository root with `typst compile --root . seminar/Finite-Inverse-Equalization.typ`.

### Coursework reports

The [Group 3 workbook](coursework/Group-3-Discrete-Time-Systems.pdf) covers the first three assignments in one English edition. Its [Word file](coursework/Group-3-Discrete-Time-Systems.docx) contains editable equations, 16 figures, and a worked check on the output indices of a convolution. To reproduce that check, start with the first nonzero input and impulse-response samples on page 16. Their indices add to −3. The example on page 19 shows why the output at index 2 vanishes.

![Three delays and three weighted inputs feeding two adders](coursework/hw2_assets/q3b_block.svg)

In Homework 2, Problem 3(b), the filter takes samples at delays 0, 1, and 3. The second delay passes the sample to the third stage without adding it to the output.

The first two reports below document Luong Hai Long’s individual work. The sampling report retains its submitted Vietnamese text. The six-member group completed the transform and filter-design reports.

| Report | Topics | Editable source |
| --- | --- | --- |
| [Sampling and Aliasing](coursework/Sampling-and-Aliasing.pdf) | Nyquist rate, signed alias frequency, and ideal reconstruction | [Typst](coursework/Sampling-and-Aliasing.typ) |
| [Discrete-Time Signals and Systems](coursework/Discrete-Time-Signals-and-Systems.pdf) | Shifted impulses, difference equations, block diagrams, linearity, time invariance, and causality | [Typst](coursework/Discrete-Time-Signals-and-Systems.typ) and [diagrams](coursework/hw2_assets) |
| [Impulse Response, Convolution, and Stability](coursework/homework-03/Impulse-Response-Convolution-and-Stability.pdf) | Group 3 solutions to four problems on impulse responses, sequence shifts, convolution and stability | [Typst](coursework/homework-03/Impulse-Response-Convolution-and-Stability.typ) and [Python checks](coursework/homework-03/check_examples.py) |
| [Discrete-Time Fourier and z-Transforms](coursework/Discrete-Time-Fourier-and-z-Transforms.pdf) | DTFT, DFT, radix-2 FFT, circular convolution, regions of convergence, and causal stability | [Word with editable equations](coursework/Discrete-Time-Fourier-and-z-Transforms.docx) and [figure script](coursework/build_transform_figures.py) |
| [FIR and IIR Filter Design](coursework/FIR-and-IIR-Filter-Design.pdf) | Windowed FIR coefficients, Butterworth prototypes, bilinear transformation, prewarping, and pole stability | [Word with editable equations](coursework/FIR-and-IIR-Filter-Design.docx) and [response checks](coursework/build_filter_figure.py) |

To check Homework 3, run `python coursework/homework-03/check_examples.py` from the repository root. The [reproduction notes](coursework/homework-03) explain the sequence origins and test cases. Use `typst compile` with the source paths in the table to rebuild the Typst reports. Open the group reports in Microsoft Word to edit their equations. The PDFs preserve the report layout.

| Linear and circular convolution | Pole-zero analysis |
|---|---|
| ![Stem plots comparing linear and circular convolution for three cases](coursework/transform_figures/week5_linear_circular_convolution.png) | ![Four pole-zero plots with the unit circle and stability verdicts](coursework/transform_figures/week6_pole_zero_plots.png) |
| Zero-padding to seven samples makes the circular result match linear convolution in the third case. | The pole locations show which of the four causal systems satisfy the unit-circle criterion for stability. |

![Magnitude responses of four Butterworth IIR filters over 0 to 45 Hz](coursework/filter_figures/iir-prewarped-responses.png)

At a 90 Hz sample rate, the low-pass and high-pass designs cross the gray half-power line at 15 Hz. The band-pass and band-stop designs cross it at 10 Hz and 30 Hz. The script also checks the six-decimal coefficients and verifies that each pole lies inside the unit circle.

Regenerate the coursework figures with Python, NumPy, and Matplotlib.

```bash
python -m pip install numpy matplotlib
python coursework/build_transform_figures.py
python coursework/build_filter_figure.py
```

## Run the studies

### Requirements

- MATLAB with Signal Processing Toolbox for the MATLAB studies.
- Python 3.10 or later with NumPy for the Audacity extraction utility.
- JupyterLab or Jupyter Notebook for the ECG notebook.
- A microphone for the live speech-command experiment.

### MATLAB workflow

1. Clone the repository.
2. Open one numbered topic directory in MATLAB.
3. Run its `TopicXX_*.m` file.
4. Compare the generated files in `outputs/` with the checked-in evidence.
5. Compare the model assumptions, parameter values and results with the matching PDF.

Example:

```matlab
cd 03_Linear_Equalizer
run Topic03_Linear_Equalizer.m
```

### ECG notebook

```bash
jupyter notebook 05_ECG_Notch_Filter/Topic05_ECG_Notch_Filter.ipynb
```

The notebook reads `05_ECG_Notch_Filter/data/100m.mat` and reproduces the order-comparison figures.

### Audio extraction utility

The included repository already contains `Music.wav`. If you have the original Audacity project, reconstruct the WAV without modifying the AUP3 database:

```bash
python 04_Audio_Low_Pass_Filter/extract_aup3_audio.py path/to/Nhac.aup3 04_Audio_Low_Pass_Filter/Music.wav
```

## Verification

The repository check validates required artifacts, notebook JSON, WAV readability, PNG signatures and dimensions, file-size limits, and common credential-file hazards. Run it locally with:

```bash
python scripts/verify_repository.py
```

The recorded checks cover the following cases.

- Topics 2 through 5 were regenerated from the supplied inputs during submission review.
- Topic 1 is an interactive microphone experiment and must be repeated on the user's machine.
- A December 2026 run in MATLAB R2025b completed Topics 3–5 from the checked-in scripts and inputs. The run reproduced the leading pilot-equalized samples, the first-order audio coefficient comparison, and the ECG prototype order comparison.
- GitHub Actions checks the repository files and Homework 3 calculations. MATLAB output requires a separate run.

See [docs/VERIFICATION.md](docs/VERIFICATION.md) for the detailed checklist and known limits.

## Academic scope and team

This work was prepared for the 2026 Digital Signal Processing seminar, class `24DTV_DKD1`, under Dr. Dang Le Khoa and MSc. Nguyen Thai Cong Nghia.

Seminar team:

- Luong Hai Long
- Tran Tan Dat
- Nguyen Duc Tin
- Nguyen Thanh Phong
- Dang Khoi Nguyen
- Huynh Phuong Anh

The repository preserves team authorship and does not represent the work as a solo project. See [ACADEMIC_INTEGRITY.md](ACADEMIC_INTEGRITY.md) before reusing any material.

Student identifiers are replaced with `Withheld` in the public DOCX and PDF reports. Names and team attribution are retained so that authorship remains clear without publishing institutional identifiers.

## FAQ

### Is this a reusable DSP package?

No. It is a structured academic portfolio containing five bounded studies and their evidence.

### Why are both DOCX and PDF reports included?

PDF files provide stable review artifacts. DOCX files preserve the editable course submission source.

### Why do the reports show `Withheld` for student IDs?

The public release protects institutional identifiers while preserving the team names and technical record. The submitted course copies remain unchanged outside this repository.

### Why is Topic 1 not fully automated?

Its assigned workflow requires three live recordings. The code performs deterministic scoring and noise-energy checks after recording.

### Why are there no external citations in the reports?

The seminar handout and course lectures defined the allowed terminology, equations, and methods. The reports intentionally stay within that teaching scope.

### Can I submit this work for another course?

No. Use it to study methods, repository organization, and verification practice. Do not present the team's work as your own.

## Contact

Luong Hai Long  
Electronics and Telecommunications Engineering, VNUHCM - University of Science  
[LinkedIn](https://www.linkedin.com/in/lhlizdabezt) | [GitHub](https://github.com/lhlizdabezt) | [Email](mailto:luonghailong.work@gmail.com)
