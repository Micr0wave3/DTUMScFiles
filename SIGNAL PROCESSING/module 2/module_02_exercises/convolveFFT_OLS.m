function y = convolveFFT_OLS(x,h,nfft)
%convolveFFT_OLS   Fast convolution using the overlap-save method
%
%USAGE
%   y = convolveFFT_OLS(x,h)
%   y = convolveFFT_OLS(x,h,nfft)
%
%INPUT ARGUMENTS
%      x : input signal [nSamples x 1]
%      h : impulse response [nTaps x 1]
%   nfft : FFT block size (default, nfft = pow2(nextpow2(4*nTaps)))
%
%OUTPUT ARGUMENTS
%   y : output signal, equal to conv(x,h) [nSamples + nTaps - 1 x 1]

x = x(:);
h = h(:);

Lx = numel(x);
Lh = numel(h);
Ly = Lx + Lh - 1;

% FFT size: power of two, clearly larger than the filter length
if nargin < 3 || isempty(nfft)
    nfft = pow2(nextpow2(4 * Lh));
end
if nfft < Lh
    error('FFT size "nfft" must be at least as large as the filter length.')
end

% Number of new (valid) output samples per block
B = nfft - Lh + 1;

% Filter spectrum
H = fft(h, nfft);

% Number of blocks needed to produce Ly output samples
nBlocks = ceil(Ly / B);

% Prepend Lh-1 zeros (initial "saved" samples) and zero-pad the end
xPad = [zeros(Lh-1,1); x; zeros(nBlocks*B + nfft - (Lh - 1 + Lx), 1)];

% Allocate memory
y = zeros(nBlocks * B, 1);

% Process blocks
for ii = 1 : nBlocks
    % Input block of length nfft (overlaps previous block by Lh-1 samples)
    xIdx = (1:nfft) + (ii-1) * B;

    % Circular convolution in the frequency domain
    yb = ifft(fft(xPad(xIdx)) .* H);

    % Discard the first Lh-1 (aliased) samples, save the rest
    y((1:B) + (ii-1) * B) = yb(Lh:end);
end

% Trim to linear convolution length and remove numerical imaginary part
y = real(y(1:Ly));
end
