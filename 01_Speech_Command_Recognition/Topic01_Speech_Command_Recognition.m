%% TOPIC 1: SPEECH COMMAND RECOGNITION USING CROSS-CORRELATION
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

fs = 44100;
nBits = 16;
nChannels = 1;
recordDuration = 2;
noiseEnergyRatio = 1/10;

scriptDirectory = fileparts(mfilename('fullpath'));
outputDirectory = fullfile(scriptDirectory, 'outputs');
if ~isfolder(outputDirectory)
    mkdir(outputDirectory);
end

fprintf('Record the OPEN reference command.\n');
openTemplate = recordSample(fs, nBits, nChannels, recordDuration);

fprintf('Record the CLOSE reference command.\n');
closeTemplate = recordSample(fs, nBits, nChannels, recordDuration);

fprintf('Record one command to classify.\n');
testSample = recordSample(fs, nBits, nChannels, recordDuration);

[testLabel, testOpenScore, testCloseScore] = classifyCommand( ...
    testSample, openTemplate, closeTemplate);

[noisyOpen, openEnergy, openNoiseEnergy] = addGaussianNoise( ...
    openTemplate, noiseEnergyRatio);
[noisyClose, closeEnergy, closeNoiseEnergy] = addGaussianNoise( ...
    closeTemplate, noiseEnergyRatio);

[noisyOpenLabel, noisyOpenOpenScore, noisyOpenCloseScore] = ...
    classifyCommand(noisyOpen, openTemplate, closeTemplate);
[noisyCloseLabel, noisyCloseOpenScore, noisyCloseCloseScore] = ...
    classifyCommand(noisyClose, openTemplate, closeTemplate);

fprintf('\nRecognition result\n');
fprintf('Test command: %s (OPEN score %.6f, CLOSE score %.6f)\n', ...
    testLabel, testOpenScore, testCloseScore);
fprintf('OPEN energy: %.6f; added-noise energy: %.6f; ratio: %.6f\n', ...
    openEnergy, openNoiseEnergy, openNoiseEnergy/openEnergy);
fprintf('Noisy OPEN: %s (OPEN score %.6f, CLOSE score %.6f)\n', ...
    noisyOpenLabel, noisyOpenOpenScore, noisyOpenCloseScore);
fprintf('CLOSE energy: %.6f; added-noise energy: %.6f; ratio: %.6f\n', ...
    closeEnergy, closeNoiseEnergy, closeNoiseEnergy/closeEnergy);
fprintf('Noisy CLOSE: %s (OPEN score %.6f, CLOSE score %.6f)\n', ...
    noisyCloseLabel, noisyCloseOpenScore, noisyCloseCloseScore);

assert(strcmp(noisyOpenLabel, 'OPEN'), ...
    'The noisy OPEN reference was not classified as OPEN.');
assert(strcmp(noisyCloseLabel, 'CLOSE'), ...
    'The noisy CLOSE reference was not classified as CLOSE.');

figure('Name', 'Recorded speech commands', 'Color', 'w');
subplot(3,1,1);
plotSignal(openTemplate, fs, 'OPEN reference');
subplot(3,1,2);
plotSignal(closeTemplate, fs, 'CLOSE reference');
subplot(3,1,3);
plotSignal(testSample, fs, ['Test command classified as ', testLabel]);
saveas(gcf, fullfile(outputDirectory, 'topic01_recorded_commands.png'));

figure('Name', 'Gaussian-noise verification', 'Color', 'w');
subplot(2,1,1);
plotSignal(noisyOpen, fs, 'OPEN with noise energy equal to one tenth of signal energy');
subplot(2,1,2);
plotSignal(noisyClose, fs, 'CLOSE with noise energy equal to one tenth of signal energy');
saveas(gcf, fullfile(outputDirectory, 'topic01_noisy_commands.png'));

fprintf('\nReal-time accuracy recommendations\n');
fprintf('1. Detect and remove leading and trailing silence before comparison.\n');
fprintf('2. Normalize every command before cross-correlation.\n');
fprintf('3. Store several reference recordings for each command and speaker.\n');
fprintf('4. Reject uncertain inputs when the two correlation scores are too close.\n');

function sample = recordSample(fs, nBits, nChannels, duration)
    recorder = audiorecorder(fs, nBits, nChannels);
    fprintf('Recording starts now and lasts %.1f seconds.\n', duration);
    recordblocking(recorder, duration);
    sample = getaudiodata(recorder, 'double');
    sample = sample(:);
end

function [label, openScore, closeScore] = classifyCommand( ...
        sample, openTemplate, closeTemplate)
    openScore = normalizedCorrelationScore(sample, openTemplate);
    closeScore = normalizedCorrelationScore(sample, closeTemplate);
    if openScore > closeScore
        label = 'OPEN';
    else
        label = 'CLOSE';
    end
end

function score = normalizedCorrelationScore(x, y)
    x = x(:) - mean(x);
    y = y(:) - mean(y);
    xNorm = norm(x);
    yNorm = norm(y);
    if xNorm <= eps || yNorm <= eps
        error('A recorded command contains no usable signal energy.');
    end
    correlation = xcorr(x/xNorm, y/yNorm);
    score = max(correlation);
end

function [noisySignal, signalEnergy, noiseEnergy] = ...
        addGaussianNoise(signal, energyRatio)
    signal = signal(:);
    signalEnergy = sum(signal.^2);
    if signalEnergy <= eps
        error('Cannot scale noise for a zero-energy signal.');
    end
    noise = randn(size(signal));
    noise = noise - mean(noise);
    targetNoiseEnergy = energyRatio * signalEnergy;
    noise = noise * sqrt(targetNoiseEnergy/sum(noise.^2));
    noisySignal = signal + noise;
    noiseEnergy = sum(noise.^2);
end

function plotSignal(signal, fs, plotTitle)
    time = (0:numel(signal)-1)'/fs;
    plot(time, signal, 'LineWidth', 0.8);
    grid on;
    xlabel('Time (s)');
    ylabel('Amplitude');
    title(plotTitle);
end
