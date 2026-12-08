function [X,t,f] = stft(x,fs,w,R,M)
% STFT  Short-time Fourier transform (Eq. (19)-(20) du cours)
%
%   [X,t,f] = stft(x,fs,w,R,M)
%
%   Entrees
%     x  : input signal (vector, length Nx)
%     fs : sampling frequency, Hz
%     w  : window (vector, length N)
%     R  : shift (hop size) between two adjacent window, in samples
%     M  : DFT size after zero-padding (M >= N, best if 2^p)
%
%   Sorties
%     X  : complex matrix M x L  (X(k+1, lambda+1) = X[k,lambda])
%     t  : time vector (1 x M), s
%     f  : frequency vector (M x 1), Hz

x  = x(:);    % column vector
w  = w(:);    % column vector

N = numel(w);
Nx = numel(x);

if M < N
    error('M doit etre >= N (taille de la fenetre).');
end
if R < 1 || R > N
    error('R doit verifier 1 <= R <= N.');
end

O = N - R; % Overlap
L = ceil((Nx-O)/R); % Number of frame

x = [x;zeros((O+L*R)-Nx,1)]; % Zero-padding

X = zeros(M,L);
for lambda = 1:L-1
    idx = (lambda*R+1 : lambda*R + N);
    frame = x(idx).*w; % Multiplication with the window
    frame = [frame;;zeros(M-N,1)]; % Zero padding
    spectrum = fft(frame); % FFT
    X(:,lambda+1) = spectrum; % Storage
end

t = ((0:M-1)) / fs;           % time (s)
f = (0:M-1).' * fs / M;       % f_k = Fs/M * k  (Eq. (12) with M)

end