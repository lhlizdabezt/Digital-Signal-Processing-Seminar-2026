%% TOPIC 5: MANUAL BANDSTOP FILTER FOR A 50 HZ ECG INTERFERENCE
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

scriptDirectory = fileparts(mfilename('fullpath'));
outputDirectory = fullfile(scriptDirectory, 'outputs');
if ~isfolder(outputDirectory)
    mkdir(outputDirectory);
end

dataFile = fullfile(scriptDirectory, 'data', '100m.mat');
if ~isfile(dataFile)
    error('Missing data/100m.mat.');
end

loadedData = load(dataFile);
ecgOriginal = double(loadedData.val(:));
fs = 360;
T = 1/fs;
sampleCount = min(numel(ecgOriginal), 10*fs);
ecgOriginal = ecgOriginal(1:sampleCount);
time = (0:sampleCount-1)'/fs;

noise50Hz = 100*sin(2*pi*50*time);
ecgNoisy = ecgOriginal + noise50Hz;

%% Manual Butterworth bandstop designs from the lecture prototypes
omega0 = 2*pi*50*T;
omegaWidth = 2*pi*4*T;
Omega0 = (2/T)*tan(omega0/2);
OmegaWidth = (2/T)*tan(omegaWidth/2);

% Lecture 8 lists the normalized Butterworth low-pass prototype
% denominators below. The low-pass-to-bandstop transformation doubles the
% digital transfer-function degree: prototype order N gives digital degree 2N.
prototypeDenominators = {
    [1 1], ...
    [1 1.4142 1], ...
    [1 2 2 1], ...
    [1 2.6131 3.4142 2.6131 1]};
prototypeOrders = 1:4;
numerators = cell(size(prototypeOrders));
denominators = cell(size(prototypeOrders));
filteredByOrder = cell(size(prototypeOrders));
filteredOriginalByOrder = cell(size(prototypeOrders));
maximumPoleMagnitude = zeros(size(prototypeOrders));

for k = 1:numel(prototypeOrders)
    [numerators{k}, denominators{k}] = designBandstopFromPrototype( ...
        prototypeDenominators{k}, Omega0, OmegaWidth, T);
    maximumPoleMagnitude(k) = max(abs(roots(denominators{k})));
    assert(maximumPoleMagnitude(k) < 1, ...
        'The designed causal IIR filter must have all poles inside the unit circle.');
    filteredByOrder{k} = filter(numerators{k}, denominators{k}, ecgNoisy);
    filteredOriginalByOrder{k} = filter( ...
        numerators{k}, denominators{k}, ecgOriginal);
end

b = numerators{1};
a = denominators{1};
ecgFiltered = filteredByOrder{1};

fprintf('Prototype-order-1 normalized coefficients (digital degree 2)\n');
fprintf('b = [%s]\n', num2str(b, ' %.12f'));
fprintf('a = [%s]\n', num2str(a, ' %.12f'));

figure('Name', 'ECG filtering result', 'Color', 'w');
subplot(3,1,1);
plot(time, ecgOriginal, 'LineWidth', 0.8);
grid on; title('Original ECG'); ylabel('Amplitude');
subplot(3,1,2);
plot(time, ecgNoisy, 'LineWidth', 0.8);
grid on; title('ECG with added 50 Hz interference'); ylabel('Amplitude');
subplot(3,1,3);
plot(time, ecgFiltered, 'LineWidth', 0.8);
grid on; title('ECG after the prototype-order-1 bandstop filter');
xlabel('Time (s)'); ylabel('Amplitude');
saveas(gcf, fullfile(outputDirectory, 'topic05_ecg_signals.png'));

figure('Name', 'Butterworth bandstop order comparison', 'Color', 'w');
hold on;
legendLabels = cell(size(prototypeOrders));
for k = 1:numel(prototypeOrders)
    [response, responseFrequency] = freqz( ...
        numerators{k}, denominators{k}, 65536, fs);
    plot(responseFrequency, ...
        20*log10(max(abs(response), 1e-12)), 'LineWidth', 1.0);
    legendLabels{k} = sprintf('Prototype order %d (digital degree %d)', ...
        prototypeOrders(k), 2*prototypeOrders(k));
end
xline(50, '--', '50 Hz', 'LineWidth', 1.0);
grid on;
xlim([35 65]);
ylim([-120 5]);
xlabel('Frequency (Hz)');
ylabel('Magnitude (dB)');
title('Manual Butterworth bandstop magnitude responses');
legend(legendLabels, 'Location', 'southwest');
saveas(gcf, fullfile(outputDirectory, 'topic05_frequency_response.png'));

%% Requirement 2: change the Butterworth prototype order from 1 to 4
evaluationStart = 2*fs + 1;
fprintf('\nOrder comparison after the first two seconds\n');
fprintf('Prototype  Digital  Max pole   Output 50 Hz   RMSE to original\n');

figure('Name', 'Butterworth prototype-order outputs', 'Color', 'w');
for k = 1:numel(prototypeOrders)
    outputAmplitude = fftBinAmplitude( ...
        filteredByOrder{k}(evaluationStart:end), 50, fs);
    rmse = sqrt(mean((filteredByOrder{k}(evaluationStart:end) - ...
        ecgOriginal(evaluationStart:end)).^2));
    fprintf('%9d  %7d  %8.6f  %12.6f  %16.6f\n', ...
        prototypeOrders(k), 2*prototypeOrders(k), maximumPoleMagnitude(k), ...
        outputAmplitude, rmse);

    subplot(numel(prototypeOrders),1,k);
    plot(time, filteredByOrder{k}, 'LineWidth', 0.75);
    grid on;
    title(sprintf('Butterworth prototype order %d; digital degree %d', ...
        prototypeOrders(k), 2*prototypeOrders(k)));
    ylabel('Amplitude');
    if k == numel(prototypeOrders)
        xlabel('Time (s)');
    end
end
saveas(gcf, fullfile(outputDirectory, 'topic05_order_comparison.png'));

fprintf(['For this supplied record, prototype order 1 has the lowest measured ' ...
    'waveform RMSE among the four lecture-derived designs.\n']);

function [b, a] = designBandstopFromPrototype( ...
        prototypeDenominator, Omega0, OmegaWidth, T)
    prototypeOrder = numel(prototypeDenominator) - 1;
    bandstopBase = [Omega0^2 0 1];
    substitutionNumerator = [0 OmegaWidth];

    analogNumerator = polynomialPower(bandstopBase, prototypeOrder);
    analogDenominator = zeros(1, 2*prototypeOrder + 1);
    for coefficientIndex = 0:prototypeOrder
        term = prototypeDenominator(coefficientIndex + 1) * conv( ...
            polynomialPower(substitutionNumerator, ...
                prototypeOrder - coefficientIndex), ...
            polynomialPower(bandstopBase, coefficientIndex));
        analogDenominator(1:numel(term)) = ...
            analogDenominator(1:numel(term)) + term;
    end

    bilinearScale = 2/T;
    b = bilinearPolynomial(analogNumerator, bilinearScale, ...
        2*prototypeOrder);
    a = bilinearPolynomial(analogDenominator, bilinearScale, ...
        2*prototypeOrder);
    b = b/a(1);
    a = a/a(1);
end

function result = polynomialPower(base, exponent)
    result = 1;
    for k = 1:exponent
        result = conv(result, base);
    end
end

function digitalPolynomial = bilinearPolynomial( ...
        analogPolynomial, bilinearScale, degree)
    digitalPolynomial = zeros(1, degree + 1);
    for analogPower = 0:degree
        term = analogPolynomial(analogPower + 1) * ...
            bilinearScale^analogPower * conv( ...
                polynomialPower([1 -1], analogPower), ...
                polynomialPower([1 1], degree - analogPower));
        digitalPolynomial = digitalPolynomial + term;
    end
end

function amplitude = fftBinAmplitude(signal, targetFrequency, fs)
    signal = signal(:) - mean(signal(:));
    sampleCount = numel(signal);
    spectrum = fft(signal);
    frequency = (0:floor(sampleCount/2))'*fs/sampleCount;
    [~, index] = min(abs(frequency - targetFrequency));
    amplitude = 2*abs(spectrum(index))/sampleCount;
end
