%% TOPIC 3: LINEAR CHANNEL EQUALIZER USING THE Z-TRANSFORM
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

x = [1 2 3];
h = [1 3];
y = conv(x, h);

%% Requirement 1: compare equalizer lengths
equalizerLengths = [2 3 5];
equalizedOutputs = cell(size(equalizerLengths));

figure('Name', 'Equalizer length comparison', 'Color', 'w');
for k = 1:numel(equalizerLengths)
    L = equalizerLengths(k);
    heq = (-3).^(0:L-1);
    equalizedOutputs{k} = conv(y, heq);

    subplot(numel(equalizerLengths),1,k);
    stem(0:numel(equalizedOutputs{k})-1, equalizedOutputs{k}, ...
        'filled', 'LineWidth', 1.0);
    grid on;
    xlabel('Sample index');
    ylabel('Amplitude');
    title(sprintf('Truncated equalizer length L = %d', L));

    fprintf('L = %d, heq = [%s], output = [%s]\n', L, ...
        num2str(heq), num2str(equalizedOutputs{k}));
end
saveas(gcf, fullfile(outputDirectory, 'topic03_equalizer_lengths.png'));

%% Requirement 2: one-half attenuation and noise energy of one tenth
attenuatedChannelOutput = y/2;
rawNoise = randn(size(attenuatedChannelOutput));
targetNoiseEnergy = sum(attenuatedChannelOutput.^2)/10;
noise = rawNoise*sqrt(targetNoiseEnergy/sum(rawNoise.^2));
receivedNoisy = attenuatedChannelOutput + noise;

% The factor two compensates the known one-half attenuation.
heqAttenuated = 2*[1 -3 9];
restoredNoisy = conv(receivedNoisy, heqAttenuated);
leadingEstimate = restoredNoisy(1:numel(x));
leadingRmse = sqrt(mean((leadingEstimate-x).^2));
tailEnergy = sum(restoredNoisy(numel(x)+1:end).^2);

fprintf('\nNoisy and attenuated case\n');
fprintf('Noise-energy ratio: %.12f\n', sum(noise.^2)/sum(attenuatedChannelOutput.^2));
fprintf('Recovered leading samples: [%s]\n', num2str(leadingEstimate));
fprintf('Leading-sample RMSE: %.12f\n', leadingRmse);
fprintf('Residual-tail energy: %.12f\n', tailEnergy);

figure('Name', 'Noise and attenuation effect', 'Color', 'w');
subplot(3,1,1);
stem(0:numel(x)-1, x, 'filled', 'LineWidth', 1.0);
grid on; title('Original symbols'); xlabel('Sample index'); ylabel('Amplitude');
subplot(3,1,2);
stem(0:numel(receivedNoisy)-1, receivedNoisy, 'filled', 'LineWidth', 1.0);
grid on; title('Received symbols after one-half attenuation and added noise');
xlabel('Sample index'); ylabel('Amplitude');
subplot(3,1,3);
stem(0:numel(restoredNoisy)-1, restoredNoisy, 'filled', 'LineWidth', 1.0);
grid on; title('Equalizer output: leading estimate and residual tail');
xlabel('Sample index'); ylabel('Amplitude');
saveas(gcf, fullfile(outputDirectory, 'topic03_noise_and_attenuation.png'));

%% Requirement 3: estimate the channel with a known pilot, then equalize data
actualPilotChannel = 0.5*[1 3];
xp = [1 2 3];
yp = conv(xp, actualPilotChannel);
hp = deconv(yp, xp);
hp(abs(hp) < 1e-12) = 0;

xData = [5 6 7];
yData = conv(xData, actualPilotChannel);
pilotEqualizerLength = 3;
heqPilot = truncatedInverse(hp, pilotEqualizerLength);
xDataEstimateFull = conv(yData, heqPilot);
xDataEstimate = xDataEstimateFull(1:numel(xData));

fprintf('\nPilot-based channel estimation\n');
fprintf('Estimated channel hp: [%s]\n', num2str(hp));
fprintf('Pilot-derived equalizer: [%s]\n', num2str(heqPilot));
fprintf('Recovered leading data symbols: [%s]\n', num2str(xDataEstimate));
fprintf('Full equalizer output: [%s]\n', num2str(xDataEstimateFull));

figure('Name', 'Pilot-based equalization', 'Color', 'w');
subplot(2,1,1);
stem(0:numel(xData)-1, xData, 'filled', 'LineWidth', 1.0);
grid on; title('Transmitted data symbols'); xlabel('Sample index'); ylabel('Amplitude');
subplot(2,1,2);
stem(0:numel(xDataEstimateFull)-1, xDataEstimateFull, ...
    'filled', 'LineWidth', 1.0);
grid on; title('Pilot-derived equalizer output'); xlabel('Sample index'); ylabel('Amplitude');
saveas(gcf, fullfile(outputDirectory, 'topic03_pilot_equalization.png'));

function inverse = truncatedInverse(channel, lengthRequired)
    channel = channel(:).';
    if isempty(channel) || abs(channel(1)) <= eps
        error('The first channel coefficient must be nonzero.');
    end
    inverse = zeros(1, lengthRequired);
    inverse(1) = 1/channel(1);
    for n = 2:lengthRequired
        accumulated = 0;
        for k = 2:min(numel(channel), n)
            accumulated = accumulated + channel(k)*inverse(n-k+1);
        end
        inverse(n) = -accumulated/channel(1);
    end
end
