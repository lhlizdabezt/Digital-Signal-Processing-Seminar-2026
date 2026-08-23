%% TOPIC 4: LOW-PASS FILTERING OF AUDIO SIGNALS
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
rng(2026, 'twister');

scriptDirectory = fileparts(mfilename('fullpath'));
outputDirectory = fullfile(scriptDirectory, 'outputs');
if ~isfolder(outputDirectory)
    mkdir(outputDirectory);
end

inputFile = fullfile(scriptDirectory, 'Music.wav');
if ~isfile(inputFile)
    error('Missing Music.wav. Run extract_aup3_audio.py first.');
end

[audioData, sampleRate] = audioread(inputFile);
if size(audioData,2) == 1
    audioData = [audioData audioData];
end

noise = 0.03*randn(size(audioData));
audioDataNoisy = audioData + noise;

%% Requirement 1: first-order manual and software coefficient comparison
normalizedCutoff = 0.1;
digitalCutoff = normalizedCutoff*pi;
designT = 1;

% A symmetric two-tap FIR has equal coefficients. Unit gain at zero
% frequency requires their sum to be one, hence b = [0.5 0.5].
firManualB = [0.5 0.5];
firManualA = 1;

% Lecture 8: prewarp the digital cutoff, then apply the bilinear mapping
% to the first-order analog low-pass prototype H(s)=Omega_c/(s+Omega_c).
analogCutoff = (2/designT)*tan(digitalCutoff/2);
iirManualB = analogCutoff/(2/designT + analogCutoff)*[1 1];
iirManualA = [1, (analogCutoff - 2/designT)/(analogCutoff + 2/designT)];

[firSoftwareB, firSoftwareA] = fir1(1, normalizedCutoff);
[iirSoftwareB, iirSoftwareA] = butter(1, normalizedCutoff);

fprintf('First-order coefficient comparison\n');
fprintf('Manual FIR b: [%s]\n', num2str(firManualB, ' %.12f'));
fprintf('Software FIR b: [%s]\n', num2str(firSoftwareB, ' %.12f'));
fprintf('Maximum FIR coefficient difference: %.3e\n', ...
    max(abs(firManualB-firSoftwareB)));
fprintf('Manual IIR b: [%s], a: [%s]\n', ...
    num2str(iirManualB, ' %.12f'), num2str(iirManualA, ' %.12f'));
fprintf('Software IIR b: [%s], a: [%s]\n', ...
    num2str(iirSoftwareB, ' %.12f'), num2str(iirSoftwareA, ' %.12f'));
fprintf('Maximum IIR coefficient difference: %.3e\n', ...
    max([abs(iirManualB-iirSoftwareB), abs(iirManualA-iirSoftwareA)]));

%% Requirement 2: compare first-order FIR and IIR responses
[firResponse, responseFrequency] = freqz(firSoftwareB, firSoftwareA, ...
    2048, sampleRate);
[iirResponse, ~] = freqz(iirSoftwareB, iirSoftwareA, ...
    2048, sampleRate);

figure('Name', 'First-order FIR and IIR comparison', 'Color', 'w');
plot(responseFrequency, 20*log10(max(abs(firResponse), 1e-12)), ...
    '--', 'LineWidth', 1.2);
hold on;
plot(responseFrequency, 20*log10(max(abs(iirResponse), 1e-12)), ...
    'LineWidth', 1.2);
grid on;
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
title('First-order low-pass frequency-response comparison');
legend('FIR order 1', 'IIR order 1', 'Location', 'southwest');
saveas(gcf, fullfile(outputDirectory, 'topic04_first_order_responses.png'));

%% Requirement 3: apply the supplied order-10 IIR design and plot spectra
filterOrder = 10;
cutoffFrequency = normalizedCutoff;
[b10, a10] = butter(filterOrder, cutoffFrequency);
audioDataFiltered = filter(b10, a10, audioDataNoisy);

[frequencyAxis, originalMagnitude] = oneSidedSpectrum( ...
    audioData(:,1), sampleRate, 44100);
[~, noisyMagnitude] = oneSidedSpectrum( ...
    audioDataNoisy(:,1), sampleRate, 44100);
[~, filteredMagnitude] = oneSidedSpectrum( ...
    audioDataFiltered(:,1), sampleRate, 44100);

figure('Name', 'Audio spectra before and after filtering', 'Color', 'w');
subplot(3,1,1);
plot(frequencyAxis, originalMagnitude, 'LineWidth', 0.9);
grid on; title('Original audio spectrum'); ylabel('Normalized magnitude');
subplot(3,1,2);
plot(frequencyAxis, noisyMagnitude, 'LineWidth', 0.9);
grid on; title('Spectrum after adding Gaussian noise'); ylabel('Normalized magnitude');
subplot(3,1,3);
plot(frequencyAxis, filteredMagnitude, 'LineWidth', 0.9);
grid on; title('Spectrum after order-10 IIR low-pass filtering');
xlabel('Frequency (Hz)'); ylabel('Normalized magnitude');
saveas(gcf, fullfile(outputDirectory, 'topic04_audio_spectra.png'));

writeAudioSafely(fullfile(outputDirectory, 'topic04_noisy_audio.wav'), ...
    audioDataNoisy, sampleRate);
writeAudioSafely(fullfile(outputDirectory, 'topic04_filtered_audio.wav'), ...
    audioDataFiltered, sampleRate);

fprintf('Input sample rate: %d Hz\n', sampleRate);
fprintf('Input duration: %.6f s\n', size(audioData,1)/sampleRate);
fprintf(['The order-10 IIR response suppresses high-frequency content, ' ...
    'but a low-pass filter cannot remove white noise that overlaps the retained audio band.\n']);

function [frequency, magnitude] = oneSidedSpectrum(signal, fs, nfft)
    signal = signal(:);
    spectrum = fft(signal, nfft);
    count = floor(nfft/2) + 1;
    magnitude = abs(spectrum(1:count));
    if max(magnitude) > 0
        magnitude = magnitude/max(magnitude);
    end
    frequency = (0:count-1)'*fs/nfft;
end

function writeAudioSafely(path, signal, fs)
    peak = max(abs(signal(:)));
    if peak > 0.999
        signal = 0.999*signal/peak;
    end
    audiowrite(path, signal, fs);
end
