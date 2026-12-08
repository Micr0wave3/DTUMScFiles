function analyseFrames(thrdB)
%analyseFrames   Speech/pause frame analysis of the dereverberation gain
%
%USAGE
%   analyseFrames          % threshold = -30 dB
%   analyseFrames(thrdB)   % e.g. analyseFrames([-20 -30 -40])
%
%   Frame classification
%     The direct-path signal d = s * h_direct (splitBRIR, both ears) is
%     transformed with the same STFT as in dereverb.m. The frame energy is
%     summed over both ears and all positive-frequency bins. A frame is a
%     SPEECH frame if its energy is within |thrdB| dB of the maximum frame
%     energy, otherwise a PAUSE frame (this includes the reverberant tail
%     after the end of the speech). The direct-path signal is used instead of
%     the dry speech because it has the same propagation delay as the
%     reverberant ear signals.
%
%   Frequency bands (8 ms window, M = 128, fs = 16 kHz -> 125 Hz spacing)
%     below 500 Hz : bins 0, 125, 250, 375 Hz
%     above 500 Hz : bins 500 Hz ... 8 kHz
%     octave bands above 500 Hz: 500 Hz (bins 500, 625 Hz), 1, 2, 4 kHz
%     (bins >= 500 Hz whose frequency lies in [fc/sqrt(2), fc*sqrt(2)) )
%
%   Energy reduction in dB (per class and band)
%     10*log10( sum |X_L|^2 + |X_R|^2  /  sum |S_L|^2 + |S_R|^2 )
%     X = STFT of the reverberant ear signals, S = STFT of the enhanced
%     ear signals (re-analysed after the ISTFT), summed over the frames of
%     the class and the bins of the band.
%
%   Mean gain: mean of G = |C|^2 over the frames of the class and the bins
%   of the band (or the single bin at 125, 250, 500 Hz).

if nargin < 1 || isempty(thrdB); thrdB = -30; end

addpath irs signals tools

fsHz       = 16E3;
winSec     = 8E-3;
tauSec     = 50E-3;
hatsLenSec = 3;

s = readAudio('speech@24kHz.wav',fsHz);
s = s(:,1);

rooms = {'Cortex_45deg.wav' 'Room_A_45deg.wav' 'Room_D_45deg.wav' ...
    'Module1HATSRecording.mat'};

N = 2 * round(winSec * fsHz / 2);
R = round(N / 4);
M = pow2(nextpow2(N));
w = cola(N,R,'hamming','wola');
nPos = M/2 + 1;
f = (0:nPos-1)' * fsHz / M;

bLow  = f <  500;
bHigh = f >= 500;
fcOct = [500 1000 2000 4000];

for rr = 1 : numel(rooms)
    h  = loadBRIR(rooms{rr},fsHz,hatsLenSec);
    hD = splitBRIR(h,fsHz);

    xL = convolveFFT_OLS(s,h(:,1));   xR = convolveFFT_OLS(s,h(:,2));
    dL = convolveFFT_OLS(s,hD(:,1));  dR = convolveFFT_OLS(s,hD(:,2));

    [sL,sR,G] = dereverb(xL,xR,fsHz,winSec,tauSec);

    XL = stft(xL,fsHz,w,R,M);  XR = stft(xR,fsHz,w,R,M);
    SL = stft(sL,fsHz,w,R,M);  SR = stft(sR,fsHz,w,R,M);
    DL = stft(dL,fsHz,w,R,M);  DR = stft(dR,fsHz,w,R,M);

    Px = abs(XL(1:nPos,:)).^2 + abs(XR(1:nPos,:)).^2;
    Ps = abs(SL(1:nPos,:)).^2 + abs(SR(1:nPos,:)).^2;
    Pd = abs(DL(1:nPos,:)).^2 + abs(DR(1:nPos,:)).^2;
    G  = G(1:nPos,:);

    eFrame = 10*log10(sum(Pd,1) + eps);
    eFrame = eFrame - max(eFrame);

    fprintf('\n================ %s (tau = %g ms, %d frames) ================\n',...
        rooms{rr},tauSec*1E3,numel(eFrame));

    for tt = 1 : numel(thrdB)
        bSpeech = eFrame >  -abs(thrdB(tt));
        bPause  = ~bSpeech;
        cls     = {bSpeech bPause};
        names   = {'speech' 'pause'};

        fprintf('Threshold %g dB re max direct-path frame energy: %d speech / %d pause frames\n',...
            -abs(thrdB(tt)),sum(bSpeech),sum(bPause));
        for cc = 1 : 2
            b = cls{cc};
            red = @(bins) 10*log10(sum(sum(Px(bins,b))) / sum(sum(Ps(bins,b))));
            octRed = zeros(1,numel(fcOct));
            for oo = 1 : numel(fcOct)
                octRed(oo) = red(bHigh & f >= fcOct(oo)/sqrt(2) & ...
                    f < fcOct(oo)*sqrt(2));
            end
            fprintf(['  %-6s mean G: all %.2f | <500 %.2f | >=500 %.2f | ' ...
                '125 Hz %.2f, 250 Hz %.2f, 500 Hz %.2f\n'],names{cc},...
                mean(mean(G(:,b))),mean(mean(G(bLow,b))),mean(mean(G(bHigh,b))),...
                mean(G(f==125,b)),mean(G(f==250,b)),mean(G(f==500,b)));
            fprintf(['         reduction: <500 Hz %.1f dB | >=500 Hz %.1f dB | ' ...
                'octaves 0.5/1/2/4 kHz: %s dB\n'],red(bLow),red(bHigh),...
                sprintf('%.1f ',octRed));
        end
    end
end
end


function h = loadBRIR(fileName,fsHz,maxLenSec)
%loadBRIR   Same as the local function in Module_02.m
[~,~,ext] = fileparts(fileName);
if strcmpi(ext,'.mat')
    S = load(fileName);
    h = S.h_norm;
    h = h(1:min(end,round(maxLenSec * S.fs)),:);
    if S.fs ~= fsHz
        h = resample(h,fsHz,S.fs);
    end
else
    h = readIR(fileName,fsHz);
end
h = h(:,1:2);
end
