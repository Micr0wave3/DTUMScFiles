%% Acoustic Signal Processing 22001
% Beamforming - Exercise 2 (worked solution / testing copy)
% Based on beamforming_ex2_2026.m

clc; clear

playAudio = true;   % set to false to skip listening (e.g. when running in batch)

%% Define constants and load data
c = 343;   % speed of sound [m/s]

% - recordings: nTime x nMics
% - mic_positions: nMics x 2
% - fs: sampling frequency
load('ex2_data.mat')
rMics = mic_positions; clear mic_positions

figure
scatter(rMics(:,1), rMics(:,2))
title('Mic. positions')
xlabel('x [m]'); ylabel('y [m]'); axis equal

xMics = rMics(:, 1);

% 1. Listen to the recording of the first mic.
if playAudio
    soundsc(recordings(:,1), fs)
    pause(size(recordings,1)/fs + 0.5)
end

nMics = size(rMics, 1);
nTime = size(recordings, 1);

dx        = xMics(2) - xMics(1);        % mic spacing
xAperture = xMics(end) - xMics(1);      % aperture length

% Max. frequency without spatial aliasing: dx <= lambda/2  ->  f <= c/(2*dx)
f_ULA = c / (2*dx);
fprintf('dx = %.3f m, aperture = %.3f m, f_ULA = %.1f Hz\n', dx, xAperture, f_ULA)

%% Fourier transform of the recordings
f = fs/nTime * (0:floor(nTime/2)-1);    % 0 ... fs/2 - fs/nTime
k = 2*pi*f / c;

p     = fft(recordings);                % nTime x nMics
p1    = p(1:length(f), :);              % one-sided, nFreq x nMics
nFreq = size(p1, 1);

%% 2. Steering directions
nDirect = 180;
theta   = linspace(-pi/2, pi/2, nDirect);

%% Steering vectors and beamformer output for every frequency
n     = (0:nMics-1)';                   % nMics x 1
delay = n * dx .* sin(theta) / c;       % nMics x nDirect, time delays [s]

b = zeros(nDirect, nFreq);
for iF = 1:nFreq
    v = exp(1i * 2*pi*f(iF) * delay);           % nMics x nDirect
    b(:, iF) = v' * p1(iF, :).' / nMics;        % b = v^H p, nDirect x 1
end

%% 3. Beamformer output power
P = abs(b).^2;                          % nDirect x nFreq

% - aliasing (grating lobes) appears above f_ULA
% - low frequencies are not very directional (wide main lobe)
figure
imagesc(180*theta/pi, f, 10*log10(P.'));
ylim([50, f_ULA*2])
title('Beamformer output power [dB]')
ylabel('Frequency [Hz]'); xlabel('Theta [deg]');
set(gca, 'YDir', 'normal'); colorbar
hold on
yline(f_ULA, 'w--', 'f_{ULA}');

%% Cumulative beamformer power
% Only integrate between 500 Hz and f_ULA (directional, no aliasing)
fMin  = 500;
iBand = (f >= fMin) & (f <= f_ULA);
df    = f(2) - f(1);
Psum  = sum(P(:, iBand), 2) * df;       % approx. integral over frequency, nDirect x 1

[peak, iPeak] = findpeaks(Psum, 'SortStr', 'descend');
iPeak = iPeak(1:min(2, numel(iPeak)));  % the two strongest sources
peak  = peak(1:numel(iPeak));

figure
plot(180*theta/pi, 10*log10(Psum));
hold on
scatter(180*theta(iPeak)/pi, 10*log10(peak), 'filled')
title('Cumulative beamformer power (500 Hz - f_{ULA})')
xlabel('Steering direction [deg]'); ylabel('Power [dB]')

for iS = 1:numel(iPeak)
    fprintf('Source %d direction: %.1f deg\n', iS, 180*theta(iPeak(iS))/pi)
end

%% 4. Filter the recordings towards one source
% b(theta, f) is the spectrum of the array output steered to theta.
% Rebuild the full two-sided spectrum (Hermitian symmetric) and take the ifft.
% Change iSrc to 2 to listen to the other source.
iSrc  = 1;
bDir  = b(iPeak(iSrc), :);                      % 1 x nFreq (0 ... fs/2 - df)
bFull = [bDir, 0, conj(flip(bDir(2:end)))];     % 1 x nTime, 0 at Nyquist bin
recordingDirectional = real(ifft(bFull)).';     % nTime x 1

% Compare with the original recording at mic 1
t = (0:nTime-1)/fs;
figure
subplot(2,1,1); plot(t, recordings(:,1)); title('Original (mic 1)'); xlabel('t [s]')
subplot(2,1,2); plot(t, recordingDirectional);
title(sprintf('Beamformed towards %.1f deg', 180*theta(iPeak(iSrc))/pi)); xlabel('t [s]')

if playAudio
    soundsc(recordings(:,1), fs)
    pause(nTime/fs + 1)
    soundsc(recordingDirectional, fs)
end

% Notes:
% - Low frequencies are not denoised: the main lobe is very wide when
%   wavelength >> aperture, so the noise source is not attenuated.
% - Artifacts in the residual noise: frequency-dependent beam pattern
%   (sidelobes / grating lobes above f_ULA) colour the leaked noise.
