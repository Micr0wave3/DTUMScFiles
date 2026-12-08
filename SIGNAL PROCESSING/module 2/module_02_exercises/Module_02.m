clear
close all
clc

% Install subfolders
addpath irs
addpath signals
addpath tools


%% USER PARAMETERS
%
%
% Sampling frequency
fsHz = 16E3;

% Source signal
fileName = 'speech@24kHz.wav';

% Impulse response: all BRIRs found in the "irs" folder (.wav, and .mat
% files such as our own HATS recording from Module #01, variable "h_norm")
irFiles  = [dir(fullfile('irs','*.wav')); dir(fullfile('irs','*.mat'))];
allRooms = {irFiles.name};

% Ask which BRIR to use when the script starts (false = use defaultRoom)
bAskRoom    = true;
defaultRoom = 'Module1HATSRecording.mat';

if bAskRoom
    roomName = chooseIR(allRooms,defaultRoom);
else
    roomName = defaultRoom;
end
fprintf('Using impulse response: %s\n',roomName);

% Length to which the HATS BRIR is truncated in seconds (beyond ~3 s the
% measured response is only background noise at about -65 dB)
hatsLenSec = 3;

% Window length
winSec = 8E-3;

% Integration time constant for coherence estimation in seconds
tauSec = 50E-3;

% Time constants tested in the parameter sweep
tauSweepSec = [1 2 5 10 20 50 100 200 500] * 1E-3;

% Listen to the signals (dry, reverberant, dereverberated)
bPlayAudio = false;


%% CREATE BINAURAL SIGNAL
%
%
% Load source signal
s = readAudio(fileName,fsHz);
s = s(:,1);

% Load impulse response
h = loadBRIR(roomName,fsHz,hatsLenSec);
hL = h(:,1);
hR = h(:,2);

% Fast convolution using the overlap-save method
xL = convolveFFT_OLS(s,hL);
xR = convolveFFT_OLS(s,hR);

% Sanity check of the overlap-save implementation against conv
errOLS = max(abs(xL - conv(s,hL)));
fprintf('Overlap-save vs. conv: max. abs. error = %.2e\n',errOLS);

% Direct-path reference signal (Eq. 4.1)
hDirect = splitBRIR(cat(2,hL,hR),fsHz);
dL = convolveFFT_OLS(s,hDirect(:,1));
dR = convolveFFT_OLS(s,hDirect(:,2));


%% PERFORM COHERENCE-BASED DEREVERBERATION
%
%
% Check perfect reconstruction of the STFT/ISTFT framework (no processing)
N = 2 * round(winSec * fsHz / 2);
R = round(N / 4);
M = pow2(nextpow2(N));
w = cola(N,R,'hamming','wola');
xRec = istft(stft(xL,fsHz,w,R,M),w,R,'wola',numel(xL));
fprintf('STFT/ISTFT reconstruction error (excl. first frame) = %.2e\n',...
    max(abs(xRec(N+1:end) - xL(N+1:end))));

% Dereverberation
[sL,sR,G] = dereverb(xL,xR,fsHz,winSec,tauSec);

% Objective evaluation (Eq. 4.2 / 4.3)
[dDRR,DRRpre,DRRpost] = calcDeltaDRR(xL,xR,sL,sR,dL,dR);
fprintf('\nRoom: %s, tau = %g ms\n',roomName,tauSec*1E3);
fprintf('   DRR pre  = %6.2f dB\n',DRRpre);
fprintf('   DRR post = %6.2f dB\n',DRRpost);
fprintf('   Delta DRR = %6.2f dB\n',dDRR);


%% INFLUENCE OF THE TIME CONSTANT TAU
%
%
dDRRtau = zeros(numel(tauSweepSec),1);
for ii = 1 : numel(tauSweepSec)
    [tL,tR] = dereverb(xL,xR,fsHz,winSec,tauSweepSec(ii));
    dDRRtau(ii) = calcDeltaDRR(xL,xR,tL,tR,dL,dR);
end

fprintf('\nDelta DRR as a function of tau (%s):\n',roomName);
for ii = 1 : numel(tauSweepSec)
    fprintf('   tau = %6.1f ms : Delta DRR = %6.2f dB\n',...
        tauSweepSec(ii)*1E3,dDRRtau(ii));
end

figure;
semilogx(tauSweepSec*1E3,dDRRtau,'o-','linewidth',1.5);
grid on;
xlabel('\tau (ms)');
ylabel('\DeltaDRR (dB)');
title(sprintf('DRR improvement vs. time constant (%s)',...
    strrep(roomName,'_','\_')));


%% SPECTROGRAMS: DRY, REVERBERANT, DEREVERBERATED
%
%
% Dry signal zero-padded to the same length as the binaural signals
sDry = [s; zeros(numel(xL)-numel(s),1)];

sigs   = {sDry xL sL};
titles = {'Dry speech' 'Reverberant speech (left ear)' ...
    'Dereverberated speech (left ear)'};

figure('Position',[100 100 800 800]);
for ii = 1 : numel(sigs)
    [X,t,f] = stft(sigs{ii},fsHz,w,R,M);

    % Positive frequencies only
    nPos = M/2 + 1;
    XdB  = 20 * log10(abs(X(1:nPos,:)) + eps);

    % Normalize maximum to 0 dB
    XdB = XdB - max(XdB(:));

    subplot(3,1,ii);
    imagesc(t,f(1:nPos)/1E3,XdB);
    axis xy;
    caxis([-60 0]);
    colormap(colormapVoicebox);
    colorbar;
    ylabel('Frequency (kHz)');
    title(titles{ii});
end
xlabel('Time (s)');

% Gain function
figure;
imagesc(t,f(1:nPos)/1E3,G(1:nPos,:));
axis xy;
caxis([0 1]);
colorbar;
xlabel('Time (s)');
ylabel('Frequency (kHz)');
title(sprintf('Gain function G = |C|^2 (\\tau = %g ms)',tauSec*1E3));


%% TIME SIGNALS: REVERBERANT VS. ENHANCED
%
%
tSig = (0:numel(xL)-1) / fsHz;

figure;
hold on;
plot(tSig,xL,'color',[0.6 0.6 0.6]);
plot(tSig,sL,'color',[0 0.3895 0.9712]);
grid on;
xlim([tSig(1) tSig(end)]);
xlabel('Time (s)');
ylabel('Amplitude');
legend({'reverberant x_L[n]' 'enhanced \^s_L[n]'});
title(sprintf('Left ear signal (%s)',strrep(roomName,'_','\_')));


%% LISTEN
%
%
if bPlayAudio
    scale = 0.9 / max(abs([xL; xR]));
    disp('Playing dry signal ...');
    sound(scale * [sDry sDry],fsHz);  pause(numel(xL)/fsHz + 0.5);
    disp('Playing reverberant signal ...');
    sound(scale * [xL xR],fsHz);      pause(numel(xL)/fsHz + 0.5);
    disp('Playing dereverberated signal ...');
    sound(scale * [sL sR],fsHz);      pause(numel(xL)/fsHz + 0.5);
end


%% DRR IMPROVEMENT FOR ALL BRIRs
%
%
fprintf('\nDelta DRR for all BRIRs (tau = %g ms):\n',tauSec*1E3);
fprintf('   %-28s %10s %10s %10s\n','BRIR','DRRpre','DRRpost','DeltaDRR');

for ii = 1 : numel(allRooms)
    if ~exist(allRooms{ii},'file')
        fprintf('   %-28s (file not found, skipped)\n',allRooms{ii});
        continue
    end

    hh  = loadBRIR(allRooms{ii},fsHz,hatsLenSec);
    hhD = splitBRIR(hh(:,1:2),fsHz);

    yL  = convolveFFT_OLS(s,hh(:,1));
    yR  = convolveFFT_OLS(s,hh(:,2));
    rL  = convolveFFT_OLS(s,hhD(:,1));
    rR  = convolveFFT_OLS(s,hhD(:,2));

    [eL,eR] = dereverb(yL,yR,fsHz,winSec,tauSec);
    [d,pre,post] = calcDeltaDRR(yL,yR,eL,eR,rL,rR);

    fprintf('   %-28s %8.2f dB %7.2f dB %7.2f dB\n',...
        allRooms{ii},pre,post,d);
end


%% LOCAL FUNCTIONS
%
%
function [dDRR,DRRpre,DRRpost] = calcDeltaDRR(xL,xR,sHatL,sHatR,sL,sR)
%calcDeltaDRR   Relative DRR improvement (Eq. 4.2 / 4.3)
%   xL, xR       : reverberant ear signals
%   sHatL, sHatR : enhanced ear signals
%   sL, sR       : direct-path reference signals
eDirect = sum(sL.^2) + sum(sR.^2);
DRRpre  = 10*log10(eDirect / (sum((xL - sL).^2) + sum((xR - sR).^2)));
DRRpost = 10*log10(eDirect / (sum((sHatL - sL).^2) + sum((sHatR - sR).^2)));
dDRR    = DRRpost - DRRpre;
end

function name = chooseIR(names,defaultName)
%chooseIR   Let the user pick a BRIR from a list when the script starts
%   MATLAB desktop : selection dialog (listdlg)
%   no desktop     : numbered list in the Command Window
%   batch mode     : no interaction possible, the default is used
iDef = find(strcmp(names,defaultName),1);
if isempty(iDef); iDef = 1; end

if batchStartupOptionUsed
    name = names{iDef};
    return
end

if usejava('desktop')
    [idx,bOK] = listdlg('Name','Impulse response',...
        'PromptString','Select the BRIR to use:',...
        'SelectionMode','single','ListString',names,...
        'InitialValue',iDef,'ListSize',[300 120]);
else
    fprintf('\nAvailable impulse responses:\n');
    for ii = 1 : numel(names)
        fprintf('   %d: %s\n',ii,names{ii});
    end
    idx = input(sprintf('Select BRIR [1-%d] (Enter = %d): ',...
        numel(names),iDef));
    bOK = isscalar(idx) && any(idx == 1:numel(names));
end

if bOK
    name = names{idx};
else
    name = names{iDef};
    fprintf('No valid selection, using default.\n');
end
end

function h = loadBRIR(fileName,fsHz,maxLenSec)
%loadBRIR   Load a BRIR from a .wav file or from our Module #01 .mat file
%   .wav : read with readIR (resampled to fsHz)
%   .mat : uses variable "h_norm" [nSamples x 2] and "fs", truncated to
%          maxLenSec seconds and resampled to fsHz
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
