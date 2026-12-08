function [H1,H2,C,f] = computeFRF(x,y,fsHz,w,R,M)
%computeFRF   Compute frequency response functions.


%% CHECK INPUT ARGUMENTS
%
%
% Check for proper input arguments
if nargin < 3 || nargin > 6
    help(mfilename);
    error('Wrong number of input arguments!')
end

% Set default values
if nargin < 4 || isempty(w)
    % Use a periodic window of length 32 milliseconds
    w = hamming(2*round(fs*32E-3/2),'periodic');
end
if nargin < 5 || isempty(R); R = round(numel(w)/4);        end
if nargin < 6 || isempty(M); M = pow2(nextpow2(numel(w))); end


%% ESTIMATE AUTO- AND CROSS-SPECTRAL DENSITIES
% 
% 
% STFT analysis
[X, t, f] = stft(x,fsHz,w,R,M,false);
Y = stft(y,fsHz,w,R,M,false);

% Single-sided spectra
X = X(1:M/2+1,:);
Y = Y(1:M/2+1,:);
f = f(1:M/2+1);

% Time-averaging
XX = mean(X .* conj(X),2);
YY = mean(Y .* conj(Y),2);
XY = mean(X .* conj(Y),2);


%% ESTIMATE H1, H2, Hv, COHERENCE AND SNR
% 
% 
% H1 estimate: Sensitivity to input noise
H1 = XY ./ XX;

% H2 estimate: Sensitivity to output noise
H2 = YY ./ conj(XY);

% Hv: Noise can be both in the input and the output, geometric mean of H1
% and H2 ... it approximates H2 at the resonances and H1 at the
% anti-resonances
Hv = sqrt(H1 .* H2);

% Coherence
C = abs(XY).^2 ./ (XX .* YY); % => C = H1 ./ H2;

% SNR
SNR = C ./ (1 - C);


%% PLOT RESULTS
% 
% 
% Plot if no output arguments are specified
if nargout == 0
        
    figure;
    ax(1) = subplot(211);
    hold on;
    grid on;
    plot(f,10 * log10(abs(H1)));
    plot(f,10 * log10(abs(H2)));
    plot(f,10 * log10(abs(Hv)));
    legend({'H_{1}' 'H_{2}' 'H_{v}'})
    xlabel('Frequency (Hz)')
    ylabel('Magnitude (dB)')
    
    ax(2) = subplot(212);
    hold on;
    plot(f,C);
    grid on;
    xlabel('Frequency (Hz)')
    ylabel('Coherence')    
    
    linkaxes(ax,'x')
    set(ax(:),'xscale','log')
end