% out = win(in,fs,fadeIN,fadeOUT)
%
% windows signal using hann window with specified fade in and fade out
% times.
% in        ...input signal vector
% fs        ...sampling rate
% fadeIN    ...duration of fade in (in [ms])
% fadeOUT   ...duration of fade out (in [ms])
%
% out       ...windowed signal vector: length(in) X 1

function out = win(in,fs,fadeIN,fadeOUT)

in = in(:);
N = length(in);

len_start = round(fadeIN/1000*fs);          % fade in length in samples
len_end = round(fadeOUT/1000*fs);           % fade out length in samples

w_start = hann(2*len_start);                % fade in window
w_end = hann(2*len_end);                    % fade out window
out = in;
out(1:len_start) = out(1:len_start).*w_start(1:len_start);
out(end-len_end+1:end) = out(end-len_end+1:end).*w_end(len_end+1:end);