%% TOPIC 2: MUSIC NOTE GENERATION AND FFT ANALYSIS
% Digital Signal Processing - Final Seminar 2026
% Lecturers: Dr. DANG LE KHOA; MSc. NGUYEN THAI CONG NGHIA
% Seminar Team - Class 24DTV_DKD1
% Lương Hải Long
% Trần Tấn Đạt
% Nguyễn Đức Tín
% Nguyễn Thanh Phong
% Đặng Khôi Nguyên
% Huỳnh Phương Anh

clear; close all; clc;

Fs = 44100;
durationSamples = round(0.3*Fs);
notecreate = @(index, count) sin(2*pi*(1:count)/Fs * ...
    (440*2.^((index-1)/12)));
notename = {'A','A#','B','C','C#','D','D#','E','F','F#','G','G#', ...
    'A8','A8#','B8','C8','C8#','D8','D8#','E8','F8','F8#','G8','G8#'};

scriptDirectory = fileparts(mfilename('fullpath'));
outputDirectory = fullfile(scriptDirectory, 'outputs');
if ~isfolder(outputDirectory)
    mkdir(outputDirectory);
end

%% Requirement 1: create the B note and plot its amplitude spectrum
bIndex = find(strcmp(notename, 'B'), 1);
bNote = notecreate(bIndex, durationSamples).';
bFrequency = 440*2.^((bIndex-1)/12);

NFFT = Fs;
bSpectrum = fft(bNote, NFFT);
bMagnitude = abs(bSpectrum(1:NFFT/2+1));
frequencyAxis = (0:NFFT/2)'*Fs/NFFT;
[~, dominantIndex] = max(bMagnitude);
dominantFrequency = frequencyAxis(dominantIndex);
timeB = (0:numel(bNote)-1)'/Fs;

figure('Name', 'B note analysis', 'Color', 'w');
subplot(2,1,1);
plot(timeB, bNote, 'LineWidth', 0.9);
xlim([0 0.03]);
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('B note waveform: first 30 ms');
subplot(2,1,2);
plot(frequencyAxis, bMagnitude/max(bMagnitude), 'LineWidth', 1.1);
xlim([0 1200]);
grid on;
xlabel('Frequency (Hz)');
ylabel('Normalized magnitude');
title(sprintf('B note amplitude spectrum; dominant FFT bin %.2f Hz', ...
    dominantFrequency));
saveas(gcf, fullfile(outputDirectory, 'topic02_b_note_analysis.png'));
audiowrite(fullfile(outputDirectory, 'topic02_b_note.wav'), bNote, Fs);

%% Requirement 2: plot and explain one musical phrase
% This is the exact example phrase supplied in the seminar instruction.
phraseNotes = {'C8','E','E','E','C8','C8','C8'};
gap = zeros(75,1);
phraseSignal = [];
phraseIndices = zeros(size(phraseNotes));

for k = 1:numel(phraseNotes)
    phraseIndices(k) = find(strcmp(notename, phraseNotes{k}), 1);
    oneNote = notecreate(phraseIndices(k), durationSamples).';
    phraseSignal = [phraseSignal; oneNote; gap]; %#ok<AGROW>
end

phraseTime = (0:numel(phraseSignal)-1)'/Fs;
noteStartTimes = (0:numel(phraseNotes)-1)*(durationSamples+numel(gap))/Fs;
firstTransition = noteStartTimes(2);
figure('Name', 'Lecture example phrase', 'Color', 'w');
subplot(2,1,1);
plot(phraseTime, phraseSignal, 'LineWidth', 0.55);
hold on;
for boundaryTime = noteStartTimes(2:end)
    xline(boundaryTime, '--', 'Color', [0.45 0.45 0.45]);
end
hold off;
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('Full phrase sample waveform: C8-E-E-E-C8-C8-C8');
subplot(2,1,2);
plot(phraseTime, phraseSignal, 'LineWidth', 0.75);
grid on;
xlim([firstTransition-0.006 firstTransition+0.014]);
xlabel('Time (s)');
ylabel('Amplitude');
title('Sample waveform around the first C8-to-E transition and gap');
saveas(gcf, fullfile(outputDirectory, 'topic02_phrase_waveform.png'));
audiowrite(fullfile(outputDirectory, 'topic02_lecture_phrase.wav'), ...
    phraseSignal, Fs);

fprintf('B note frequency from the supplied note mapping: %.6f Hz\n', bFrequency);
fprintf('Dominant bin of the zero-padded 44,100-point FFT: %.6f Hz\n', ...
    dominantFrequency);
fprintf(['Zero padding provides a denser frequency grid but does not add ' ...
    'spectral information.\n']);
fprintf('Phrase labels: %s\n', strjoin(phraseNotes, '-'));
fprintf(['The waveform contains seven note regions. The E regions repeat ' ...
    'at positions 2 to 4, and the C8 regions appear at positions 1 and 5 to 7. ' ...
    'The short zero-valued intervals separate adjacent notes.\n']);

soundsc(phraseSignal, Fs);
