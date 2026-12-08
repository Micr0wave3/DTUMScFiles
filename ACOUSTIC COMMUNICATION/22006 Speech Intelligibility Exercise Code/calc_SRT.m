function out = calc_SRT(snr)
% CALC_SRT  Speech reception threshold for each adaptive run.
%
%   out = calc_SRT(snr)
%
%   snr : 21-by-N matrix of SNRs (dB) from CRM_GUI. Row k is the SNR
%         presented in trial k (rows 1-20); row 21 is the SNR that would
%         have been presented after the last response.
%   out : 1-by-N vector with one SRT (dB) per run (column).
%
%   The step size shrinks from 4 dB to 1 dB over the first 15 trials and
%   stays at 1 dB for the last 5. The early trials are the track
%   converging from the 0 dB start, so they are discarded. The SRT is the
%   mean of the SNRs in the final 1 dB phase (trials 16-20 plus the
%   final 21st value), where the track oscillates around the threshold.

n_avg = 6;  % number of final SNR values averaged
out = mean(snr(end-n_avg+1:end, :), 1);
end
