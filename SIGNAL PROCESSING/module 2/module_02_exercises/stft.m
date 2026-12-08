function [X,t,f] = stft(x,fs,w,R,M)
%stft   Compute the short-time Fourier transform (Eq. 3.1 / 3.2)
%
%USAGE
%   [X,t,f] = stft(x,fs,w,R,M)
%
%INPUT ARGUMENTS
%    x : input signal [nSamples x 1]
%   fs : sampling frequency in Hertz
%    w : analysis window [N x 1]
%    R : step size between adjacent frames in samples
%    M : DFT size (M >= N), frames are zero-padded to M samples
%
%OUTPUT ARGUMENTS
%   X : complex STFT matrix [M x L] (full spectrum, all M DFT bins)
%   t : time vector in seconds (start of each frame) [1 x L]
%   f : frequency vector in Hertz [M x 1]
%
%   The signal is zero-padded at the end so that every input sample is
%   covered by at least one frame, which allows reconstruction of the full
%   signal with istft(X,w,R,'wola',numel(x)).

x = x(:);
w = w(:);
N = numel(w);

if M < N
    error('DFT size "M" must be at least as large as the window size "N".')
end

% Number of frames such that every sample is covered by the full number of
% overlapping windows (COLA region), i.e. L*R >= nSamples
nSamples = numel(x);
L = max(ceil((nSamples - N) / R) + 1, ceil(nSamples / R));

% Zero-pad signal at the end
x = [x; zeros((L-1)*R + N - nSamples, 1)];

% Frame indices [N x L]
idx = (1:N)' + (0:L-1) * R;

% Window each frame and compute M-point DFT (fft zero-pads to M)
frames = x(idx) .* w;
X = fft(frames, M, 1);

% Time and frequency axes
t = (0:L-1) * R / fs;
f = (0:M-1)' * fs / M;
end
