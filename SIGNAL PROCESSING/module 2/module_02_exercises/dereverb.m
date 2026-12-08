function [sL,sR,G] = dereverb(xL,xR,fs,winSec,tauSec)
%dereverb   Coherence-based dereverberation algorithm
%
%USAGE
%   [sL,sR,G] = dereverb(xL,xR,fs)
%   [sL,sR,G] = dereverb(xL,xR,fs,winSec,tauSec)
%
%INPUT ARGUMENTS
%       xL : left ear input signal [nSamples x 1]
%       xR : right ear input signal [nSamples x 1]
%       fs : sampling frequency in Hertz
%   winSec : window size in seconds across which the short-term
%            interaural coherence function is estimated
%            (default, winSec = 8E-3)
%   tauSec : time constant controlling the smoothing of the auto- and
%            cross-power spectral densitiy estimates across time
%            (default, tauSec = 50E-3, gives the largest DRR improvement
%            in the reverberant rooms A and D while hardly affecting the
%            nearly anechoic Cortex BRIR)
%
%OUTPUT ARGUMENTS
%   sL : enhanced left ear signal [nSamples x 1]
%   sR : enhanced right ear signal [nSamples x 1]
%    G : time-varying gain function [M x L]

%% 1. INITIALIZE PARAMETERS
if nargin < 3 || nargin > 5
    help(mfilename);
    error('Wrong number of input arguments!')
end
if nargin < 4 || isempty(winSec); winSec = 8E-3;  end
if nargin < 5 || isempty(tauSec); tauSec = 50E-3; end

xL = xL(:);
xR = xR(:);

% Window size in samples (even-numbered)
N = 2 * round(winSec * fs / 2);

% Step size: integer, 25 % of the window size
R = round(N / 4);

% DFT size: integer power of two
M = pow2(nextpow2(N));

% Same scaled window for analysis and synthesis (COLA for WOLA)
w = cola(N, R, 'hamming', 'wola');

% Smoothing coefficient (Eq. 3.12)
alpha = exp(-R / (tauSec * fs));

%% 2. STFT
XL = stft(xL, fs, w, R, M);
XR = stft(xR, fs, w, R, M);

%% 3. SHORT-TERM INTERAURAL COHERENCE
C = estCohere(XL, XR, alpha);

%% 4. GAIN FUNCTION AND ENHANCEMENT (Eq. 3.13 / 3.14)
G = abs(C).^2;

SL = abs(XL) .* G .* exp(1j * angle(XL));
SR = abs(XR) .* G .* exp(1j * angle(XR));

%% 5. ISTFT (WOLA)
sL = istft(SL, w, R, 'wola', numel(xL));
sR = istft(SR, w, R, 'wola', numel(xR));
end
