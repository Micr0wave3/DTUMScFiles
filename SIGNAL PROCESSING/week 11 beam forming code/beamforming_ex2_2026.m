%% Acoustic Signal Processing 22001
% Beamforming - Exercise 2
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
load('ex2_data.mat')
rMics = mic_positions; clear mic_positions

% Plot the ULA mics. in 2D
figure 
scatter(rMics(:,1), rMics(:,2))
title('Mic. positions')
xlabel('x [m]'); ylabel('y [m]'); axis equal

% Take only the first column of mic_positions since the mics are placed along the x-axis
xMics = rMics(:, 1);

% Play recording for the first mic. (make sure headphones/speaker are conneted)
soundsc(recordings(:,1), fs)

% TO DO: Define nMics as the number of mics in the ULA and nTime as the length of the signals
% write your code here: nMics = ...;
% write your code here : nTime = ...;
nMics = size(rMics, 1);
nTime = size(recordings, 1);

% TO DO: Calculate the spacing between ULA mics. dx.
% write your code here: dx = ...;
dx = xMics(2,1) - xMics(1,1);

% TO DO: Calculate the aperture length xAperture (distance between the two most distant ULA mics.)
% write your code here: xAperture = ...;
xAperture = xMics(length(xMics), 1) - xMics(1,1);

% TO DO: Calculate the max. frequency that the ULA can resolve.
% write your code here: f_ULA = ...;
f_ULA = c / (2 * dx);

%% Fourier Transform of the recordings
% TO DO: Using nTime and fs, calculate the frequency vector f (from 0 to fs/2-fs/nTime)
% write your code here: f = ...;
f = fs/nTime*(0:floor(nTime/2)-1);

% TO DO: Calculate the wavenumbers k for the frequencies f
% write your code here: k = ...;
k = (f .* 2 * pi) / c;

% TO DO: Calculate fft of the recordings
% write your code here: p = ...;
p = fft(recordings);

% TO DO: Define p1 as the one-sided spectrum (i.e. length(p1) = length(f) = nFreq)
% write your code here: p1 = ...;
p1 = p(1:length(f), :);
nFreq = length(p1);

%% Define steering directions
% Number of steering directions nDirect
nDirect = 180;

% TO DO: define the steering directions uniformly from -pi/2 to pi/2 rads.
% write your code here: theta = ...;
theta = linspace(-pi/2, pi/2, nDirect);

%% Calculate the steering vector and beamformer output for each frequency
% TO DO: Calculate the delays (phase shifts) that we need to introduce in 
% each mic signal to steer the beam in each direction theta
% The matrix delay will thus be of size nMic x nDirect
% write your code here: n = ...;
% delay = ...;
n = (0:nMics-1)';
delay = n * dx .* sin(theta) / c;

% Initialize the beamformer output b
b = zeros(nDirect, nFreq);

% Calculte the beamformer output for each frequency bin
for iF = 1:nFreq
    % TO DO: Calculate the steering vector v for the i^th frequency bin using k and delay
    % write your code here: v = ...;
    v = exp(1i * 2*pi.*f(iF) * delay);  % nMics x nDirect

    % TO DO: Calculate the beamformer output b for the i^th frequency bin using v and p1
    % write your code here: b(:,iF) = ...;
    b(:,iF) = v' * p1(:,iF);

end

% TO DO: Calculate the beamformer output power for plotting
% write your code here: beta = ...;


% Plot of the beamformer output power (in dB) across frequencies
% - observe the aliasing above f_ULA
% - observe how the low frequencies are not very directional
figure
imagesc(180*theta/pi, f, 10*log10(P.'));
ylim([50, f_ULA*2]) 
title('Beamformer output power')
ylabel('Frequency [Hz]'); xlabel('Theta [deg]'); 
set(gca,'YDir','normal');

%% Cumulative beamformer power
% TO DO: Calculate the cumulative beamformer power across frequency. 
% Do NOT include the frequencies above f_ULA (f > f_ULA) and the less 
% directional low frequencies (e.g. freqs. lower than 500 Hz).
% write your code here: Psum = ...;



% Find the direction of the two sources present in the signals
[peak,iPeak] = findpeaks(Psum); 

% Plot beta_cum to observe the directions
figure
plot(180*theta/pi, Psum); 
hold on
scatter(180*theta(iPeak)/pi, peak)
title('Cumulative beamformer power')
xlabel('steering direction [deg]'); ylabel('beamformer output power')

%% Filter recordings
% Calculate the inverse Fourier transform of the beamformer output 
% corresponding to the direction of speech (in this case that is the first
% peak iPeak(1))
recoringDirectional = ifft([b(iPeak(1),:), flip(conj(b(iPeak(1),2:end)),2)]);

% Listen to the original recording
soundsc(recordings(:,1), fs)
pause(nTime/fs)
clear playsnd
pause(1)

% Listen to the filtered speech
% - note that the low frequencies are not denoised (why?)
% - note the artifacts present in the background noise (why?)  
soundsc(recoringDirectional,fs)



