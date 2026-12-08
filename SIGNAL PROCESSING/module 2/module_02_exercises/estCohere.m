function C = estCohere(XL,XR,alpha)
%estCohere   Estimate the short-term interaural coherence
%
%USAGE
%   C = estCohere(XL,XR,alpha)
%
%INPUT ARGUMENTS
%      XL : left ear STFT representation [M x L]
%      XR : right ear STFT representation [M x L]
%   alpha : smoothing coefficient which controls the averaging of
%           the auto- and cross power spectral densities across
%           adjacent time frames
%
%OUTPUT ARGUMENTS
%   C : short-term interaural coherence [M x L]

if ~isequal(size(XL),size(XR))
    error('XL and XR must have the same dimensions.')
end

% IIR filter coefficients of the first-order moving average (Eq. 3.11)
b = 1 - alpha;
a = [1, -alpha];

% Instantaneous auto- and cross-power
phiLL = XL .* conj(XL);
phiRR = XR .* conj(XR);
phiLR = XL .* conj(XR);

% Recursive smoothing across time frames (dim = 2) (Eq. 3.10)
phiLL = filter(b, a, phiLL, [], 2);
phiRR = filter(b, a, phiRR, [], 2);
phiLR = filter(b, a, phiLR, [], 2);

% Short-term interaural coherence (Eq. 3.9), eps avoids division by zero
C = phiLR ./ sqrt(real(phiLL) .* real(phiRR) + eps);
end
