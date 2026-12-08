%% Acoustic Signal Processing 22001
% Beamforming - Exercise 1
% Fall 2026
% Samuel A. Verburg - saveri@dtu.dk

clc; clear

%% Define constants and load data
% Define speed of sound (in m/s)
c = 343; 

% Load the uniform linear array (ULA) data
% - recordings: nTime x nMics matrix with the signals of length nTime recorded by the nMics ULA.
% - rMics: nMics x 2 matrix with the position of the ULA mics. in 2D
% - fs: sampling frequency used for the recordings
load('ex1_data.mat')
rMics = mic_positions; clear mic_positions

% Plot the ULA mics. in 2D
figure 
scatter(rMics(:,1), rMics(:,2))
title('Mic. positions')
xlabel('x [m]'); ylabel('y [m]'); axis equal

% Take only the first column of mic_positions since the mics are placed along the x-axis
xMics = rMics(:, 1);

% TO DO: Define nMics as the number of mics in the ULA and nTime as the length of the signals
% write your code here: nMics = ...;
% write your code here : nTime = ...;
nMics = size(rMics, 1);
nTime = size(recordings, 1);

% TO DO: Calculate the spacing between ULA mics. dx. Since the mics are
% equally spaced, dx is just a constant.
% write your code here: dx = ...;
dx = xMics(2,1) - xMics(1,1);

% TO DO: Calculate the aperture length xAperture (distance between the two most distant ULA mics.)
% write your code here: xAperture = ...;
xAperture = xMics(length(xMics), 1) - xMics(1,1);

%% Fourier Transform of the recordings
% TO DO: Using nTime and fs, calculate the frequency vector f (from 0 to fs/2-fs/nTime)
% write your code here: f = ...;
%f = ((0:nTime)/2-1) .* fs/nTime;
f = fs/nTime*(0:floor(nTime/2)-1);

% TO DO: Calculate the wavenumbers k for the frequencies f
% write your code here: k = ...;
k = (f .* 2 * pi) / c;

% TO DO: Calculate fft of the recordings
% write your code here: p = ...;
p = fft(recordings);

% TO DO: Define p1 as the one-sided spectrum (i.e. length(p1) = length(f) = nFreq)
% write your code here: p1 = ...;
%p1 = p(:, 1);
p1 = p(1:length(f), :);          % nFreq x nMics
nFreq = size(p1, 1);

% TO DO: Plot the spectrum to identify the dominant frequency
% write your code here: plot(...)
figure
plot(f, abs(p1(:,1)))
title('Spectrum at mic. 1')
xlabel('f [Hz]'); ylabel('|p|')

% Dominant frequency = frequency bin with the largest magnitude (search along frequency, not mics)
[~, iF] = max(abs(p1(:,1)));
fDom = f(iF);
disp(['The dominant frequency is ' num2str(fDom) ' Hz.'])

%% Define steering directions
% Number of steering directions nDirect
nDirect = 180;

% TO DO: define the steering directions uniformly from -pi/2 to pi/2 rads.
% write your code here: theta = ...;
theta = linspace(-pi/2, pi/2, nDirect);

%% Calculate the steering vector and beamformer output for the dominant frequency
% TO DO: Calculate the delays (phase shifts) that we need to introduce in 
% each mic signal to steer the beam in each direction theta
% The matrix delay will thus be of size nMic x nDirect
% write your code here: n = ...;
% delay = ...;
n = (0:nMics-1)';                 % nMics x 1
delay = n * dx .* sin(theta) / c; % nMics x nDirect, time delays in seconds

% TO DO: Calculate the steering matrix v for the dominant frequency using the delays
% write your code here: v = ...;
% delay is in seconds, so the phase is omega*delay = 2*pi*f*delay (equivalently k*n*dx*sin(theta))
v = exp(1i * 2*pi*fDom * delay);  % nMics x nDirect

% TO DO: Calculate the beamformer output b for the dominant frequency using v and p1
% write your code here: b = ...;
pDom = p1(iF, :).';               % nMics x 1 vector of mic spectra at fDom
b = v' * pDom / nMics;            % nDirect x 1, b = v^H p

% TO DO: Calculate the beamformer output power for plotting
% write your code here: P = ...;
P = abs(b).^2;

[~, iPeaks] = findpeaks(P,'SortStr','descend');

% Plot of the beamformer output power (in dB)
figure
plot(180*theta/pi, 10*log10(P));
hold on
scatter(180*theta(iPeaks(1:2))/pi, 10*log10(P(iPeaks(1:2))))
title('Beamformer output power')
xlabel('Theta [deg]'); 

disp(['The direction of the 1st source is ' num2str(180*theta(iPeaks(1))/pi) ' deg.'])
disp(['The direction of the 2nd source is ' num2str(180*theta(iPeaks(2))/pi) ' deg.'])
