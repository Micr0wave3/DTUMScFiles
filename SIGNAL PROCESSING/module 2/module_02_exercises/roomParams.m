function roomParams(exDir)
% T20/T30 (Schroeder, broadband + 1 kHz octave) and early-reverb fraction
addpath(fullfile(exDir,'irs')); addpath(fullfile(exDir,'tools'));
files = {'Room_A_45deg.wav','Room_D_45deg.wav'};
for f = 1:numel(files)
    info = audioinfo(files{f});
    for fsSel = [info.SampleRate 16E3]
        h = readIR(files{f},fsSel); h = h(:,1:2); fs = fsSel;
        fprintf('\n=== %s  (fs = %g Hz, length = %.3f s) ===\n',files{f},fs,size(h,1)/fs);
        % 1 kHz octave band filter (3rd-order Butterworth band-pass)
        [b,a] = butter(3,[1000/sqrt(2) 1000*sqrt(2)]/(fs/2),'bandpass');
        for e = 1:2
            [t20b,t30b,dr] = rt(h(:,e),fs);
            [t20o,t30o,dro] = rt(filter(b,a,h(:,e)),fs);
            fprintf('  ear %d: broadband T20=%.3f s T30=%.3f s (EDC range %.1f dB) | 1k oct T20=%.3f T30=%.3f (range %.1f dB)\n',...
                e,t20b,t30b,dr,t20o,t30o,dro);
        end
        % early fraction of reverberant energy (splitBRIR defaults)
        [d,r] = splitBRIR(h,fs);
        [~,pk] = max(abs(h),[],1);
        Eearly = 0; Etot = 0;
        for e = 1:2
            % reverberant part starts at index where winD ends
            iStart = find(d(:,e)~=0,1,'last')+1; % approx (see below)
            iStart = find(r(:,e)~=0,1,'first');
            n50 = pk(e) + round(0.050*fs);       % 50 ms after the direct peak
            ee = sum(r(1:min(end,n50),e).^2); et = sum(r(:,e).^2);
            n50b = iStart - 1 + round(0.050*fs); % 50 ms after end of 1 ms direct window
            eeb = sum(r(1:min(end,n50b),e).^2);
            fprintf('  ear %d: peak at %.2f ms, reverb starts %.2f ms | early(<=50 ms after peak)/reverb = %.3f | early(50 ms after direct window)/reverb = %.3f\n',...
                e,(pk(e)-1)/fs*1e3,(iStart-1)/fs*1e3,ee/et,eeb/et);
            Eearly = Eearly + ee; Etot = Etot + et;
        end
        fprintf('  both ears summed: early/reverb (<=50 ms after peak) = %.3f\n',Eearly/Etot);
        fprintf('  DRR of BRIR itself (both ears) = %.2f dB\n',10*log10(sum(d(:).^2)/sum(r(:).^2)));
    end
end
end

function [T20,T30,range] = rt(x,fs)
edc = flipud(cumsum(flipud(x.^2)));
edc = 10*log10(edc/edc(1) + eps);
range = -edc(end-1);
T20 = fitrt(edc,fs,-5,-25,3);
T30 = fitrt(edc,fs,-5,-35,2);
end

function T = fitrt(edc,fs,hi,lo,mult)
i1 = find(edc <= hi,1,'first'); i2 = find(edc <= lo,1,'first');
if isempty(i1) || isempty(i2); T = NaN; return; end
n = (i1:i2)'; p = polyfit((n-1)/fs,edc(n),1);
T = -60/p(1); % slope-based RT60
end
