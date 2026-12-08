clear
close all
clc

addpath tools

rng(0);


%% EXERCISE
% •	Create an excitation signal x (white Gaussian noise) with a duration of 10 seconds at sampling frequency of fsHz = 48000
% •	Send x through the blackbox system from the impulse response lecture (‘preset_a’) to obtain the output y (note that the other presets include a significant delay!!)
% •	Use the STFT function to calculate the one-sided auto- and cross-power spectral densities ranging from 0 to fsHz/2 (which window length and window function should be used?)
% •	Compute and visualize the FRF using H1, H2 and the coherence
% •	Repeat the analysis using a SDOF system 


%% USER PARAMETERS
% 
% 
% Sampling frequency
fsHz = 48000;

% Duration of excitation signal (white Gaussian noise)
noiseSec = 10;

% Silence after excitation signal (will not be used for FRF estaimtion)
silenceSec = 1;

% Binary flag indicating if time delay between input and output signal
% should be compensated for
bAlign = true;

% STFT parameters
winSec  = 1;       % window duration in seconds
overlap = 0;       % window overlap
winType = 'hann';  % window type

% Select device under test (either 'blackbox' or 'sdof')
% dut = 'blackbox'; 
%dut = 'sdof'; 
dut = 'sdof+background noise'; 

% SDOF parameters
m = 50E-3; % Mass
r = 1;     % Damping
s = 1E6;   % Spring



%% CREATE WHITE GAUSSIAN NOISE
% 
% 
% Noise-only signal
nSamples = round(fsHz * noiseSec);

% Noise with silence period
x = cat(1,randn(nSamples,1),zeros(round(fsHz * silenceSec),1));


%% APPLY BLACKBOX SYSTEM
%
%
% Apply system
switch(lower(dut))
    case 'blackbox'
        
        % Telephone band-pass filter
        y = blackBox(x,fsHz,'system_a');
        
    case 'sdof'
        % Single-degree-of-freedom system
        y = sdofBox(x,fsHz,m,r,s);
        
    case 'sdof+background noise'
        % Single-degree-of-freedom system
        y = sdofBox(x,fsHz,m,r,s);
        y_rms=sqrt(mean(y.^2));
        bn=randn(size(x));bn_rms=sqrt(mean(bn.^2));
        y=y+bn/bn_rms*y_rms*0.1;
      
    otherwise
        error('Device under test "%s" is not supported.',lower(dut));
end


%% TIME ALIGNMENT
% 
% 
% Find integer delay using cross-correlation analysis
if bAlign
    D = finddelay(x,y);
else
    D = 0;
end

% Extract noise-only segment
xTrim = x(1:nSamples);

% Extract response to noise-only segment
yTrim = y((1:nSamples) + D);


%% ESTIMATE FRFs
% 
% 
% STFT parameters
N = 2 * round(winSec * fsHz / 2);
R = N - round(N * overlap);
M = N;
w = genWin(N,winType);

% Estimate frequency response function
computeFRF(xTrim,yTrim,fsHz,w,R,M);