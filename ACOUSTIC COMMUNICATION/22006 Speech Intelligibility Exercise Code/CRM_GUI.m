function varargout = CRM_GUI(varargin)
% CRM_GUI MATLAB code for CRM_GUI.fig
%      CRM_GUI, by itself, creates a new CRM_GUI or raises the existing
%      singleton*.
%
%      H = CRM_GUI returns the handle to a new CRM_GUI or the handle to
%      the existing singleton*.
%
%      CRM_GUI('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in CRM_GUI.M with the given input arguments.
%
%      CRM_GUI('Property','Value',...) creates a new CRM_GUI or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before CRM_GUI_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to CRM_GUI_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help CRM_GUI

% Last Modified by GUIDE v2.5 14-Oct-2014 03:18:21

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @CRM_GUI_OpeningFcn, ...
                   'gui_OutputFcn',  @CRM_GUI_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT

% --- Executes just before CRM_GUI is made visible.
function CRM_GUI_OpeningFcn(hObject, eventdata, handles, varargin)
% Choose default command line output for CRM_GUI
handles.output = hObject;
% Update handles structure
guidata(hObject, handles);
% initialize closing function
set(gcf,'CloseRequestFcn',@my_closefcn)     
% disable all response buttons
DisableBut()    
% enable input panel
EnableInput()
% let user know what to do
set(handles.Text_statusinfo,'String','Enter subject ID, select test, and press "Go!"');
drawnow

% --- Executes when user attempts to close the GUI window
function my_closefcn(hObject, varargin)
% Ask for confirmation
button = questdlg(['Do you want to close the interface? If the ' ...
     'test is not finished, all data will be discarded'],'Closing interface...',...
     'Yes','No','No');
if strcmp(button,'Yes')
     delete(hObject)
     clear all
else
     return
end

% --- Outputs from this function are returned to the command line.
function varargout = CRM_GUI_OutputFcn(hObject, eventdata, handles) 
% Get default command line output from handles structure
varargout{1} = handles.output;

% --- Executes on button press in PB_go.
function PB_go_Callback(hObject, eventdata, handles)
global SSN; global MTB_noise; global noiselevel; global fs; global testID; global res_filename;
global N_sentences; global cnt_sentences; global N_repetitions; global cnt_repetitions;
global ID_callsigns; global ID_colors; global ID_numbers; global ID_talkers; global targetID;
global stepsize; global snr; global var_demo;

if var_demo == 1
    uiresume
    return
end

% check if calibration value exists. Tell user and return if not.
if exist('noiselevel.mat') == 0
    set(handles.Text_statusinfo,'String','Calibration file missing. Run calibration first.')
    return
end
% check if subject ID exists. Tell user and return if not.
subjectID = get(handles.Text_subjectid,'String');
if (isempty(subjectID)) && get(handles.LB_selecttest,'Value') < 8
    set(handles.Text_statusinfo,'String','Subject ID missing. Please fill in.');
    return
end
% check if Results folder exists. Create if not.
if (exist('Results_CRM') == 0) && get(handles.LB_selecttest,'Value') < 8
    mkdir('Results_CRM')
end
% read test ID
testID = get(handles.LB_selecttest,'Value');
testnames = {'1WN','2SSN','3AMSSN','4MTB_CRM3male','5MTB_CRM3female','6MTB_TIMIT3male','7MTB_Spatial','8Dummy'};
testname = testnames{testID};
% results filename 
res_filename = ['Results_CRM',filesep,subjectID,'_',testname,'.mat'];
% check if results file exists already. Let user know and return if so.
if (exist(res_filename) == 2) && get(handles.LB_selecttest,'Value') < 8
    set(handles.Text_statusinfo,'String',[res_filename,' exists already. Delete, rename, or move to measure again.']);
    return
end

DisableInput()

% load speech-shaped noise
[SSN,fs] = audioread('SSN.wav');
% load TIMIT MTB noise
MTB_noise = audioread('MTB.wav');
% load noiselevel
load noiselevel noiselevel
% Number of sentences per run
N_sentences = 20;
% Counter for sentences per run
cnt_sentences = 1;
% Number of repetitions per test
% N_repetitions = 3;
N_repetitions = 3;
% Counter for repetitions per test
cnt_repetitions = 1;
% specify stepsizes
stepsize = [round(linspace(4,1,N_sentences-5)'*4)/4; ones(5,1)];
% stepsize = ones(N_sentences,1);
% stepsize(1:3) = 4;
% stepsize(4:8) = 2;

% initialize SNR (first value is 0 dB)
snr = zeros(N_sentences+1,N_repetitions);

% load data
load addinfo_CRM.mat ID_callsigns ID_colors ID_numbers ID_talkers
% initialize target ID
targetID = [1 1 randi(4) randi(8)];     % talker, callsign, color, number

if testID == 8  % play ITD demo
    playDEMO()
    return
else    % play first stimulus
    playnext()
end

% --- Play next stimulus
function playnext()
global SSN; global MTB_noise; global noiselevel; global fs; global testID;
global N_sentences; global cnt_sentences; global N_repetitions; global cnt_repetitions; 
global ID_callsigns; global ID_colors; global ID_numbers; global ID_talkers; global targetID;
global snr;

% %%%%%%%%%%%%%%%%%%%%%% TARGET %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% define target signal
T = audioread(['CRM_',ID_talkers{targetID(1)},ID_callsigns{targetID(2)},ID_colors{targetID(3)},ID_numbers{targetID(4)},'.wav']);
% scale according to current snr
T = T/rms(T)*10^((noiselevel+snr(cnt_sentences,cnt_repetitions))/20);
% fade in/out
T = win(T,fs,10,50);

% %%%%%%%%%%%%%%%%%%%%%%   MASKER and MIX   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
idx_callsign = 1:8; idx_callsign = idx_callsign(idx_callsign~=targetID(2)); idx_callsign = idx_callsign(randperm(length(idx_callsign)));
idx_color = 1:4; idx_color = idx_color(idx_color~=targetID(3)); idx_color= idx_color(randperm(length(idx_color)));
idx_number = 1:8; idx_number = idx_number(idx_number~=targetID(4)); idx_number = idx_number(randperm(length(idx_number)));

if testID == 1 % WN masking
    % generate white noise sample
    noise_sample = randn(length(T),1);
    % scale level
    M = noise_sample/rms(noise_sample)*10^(noiselevel/20);
    % fade in/out
    M = win(M,fs,50,50);
    % mix masker and target
    mix = M + T;
    sig = repmat(mix(:),1,2);
elseif testID == 2 % SSN masking
    % cut noise sample
    startidx = randi(length(SSN)-5*fs);
    noise_sample = SSN(startidx:startidx+length(T)-1);
    % scale level
    M = noise_sample/rms(noise_sample)*10^(noiselevel/20);
    % fade in/out
    M = win(M,fs,10,50);
    % mix masker and target
    mix = M + T;
    sig = repmat(mix(:),1,2);
elseif testID == 3 % AMSSN masking
    % randomly select 3 sentences (1 per male interferer)
    M1 = audioread(['CRM_',ID_talkers{2},ID_callsigns{idx_callsign(1)},ID_colors{idx_color(1)},ID_numbers{idx_number(1)},'.wav']);
    M2 = audioread(['CRM_',ID_talkers{3},ID_callsigns{idx_callsign(2)},ID_colors{idx_color(2)},ID_numbers{idx_number(2)},'.wav']);
    M3 = audioread(['CRM_',ID_talkers{4},ID_callsigns{idx_callsign(3)},ID_colors{idx_color(3)},ID_numbers{idx_number(3)},'.wav']);
    % duration of individual signal
    NT = length(T); N1 = length(M1); N2 = length(M2); N3 = length(M3);
    % shorten/lengthen interferers by zero-padding according to target signal duration
    M1 = [M1(1:min(NT,N1));zeros(NT-N1,1)];
    M2 = [M2(1:min(NT,N2));zeros(NT-N2,1)];
    M3 = [M3(1:min(NT,N3));zeros(NT-N3,1)];
    M = win(M1,fs,0,10)/rms(M1)+win(M2,fs,0,10)/rms(M2)+win(M3,fs,0,10)/rms(M3);
    % extract envelope
    Env = abs(hilbert(M));
    [B,A] = butter(2,2*30/fs);
    Env = filter(B,A,Env);
    % cut noise file
    startidx = randi(length(SSN)-5*fs);
    noise_sample = SSN(startidx:startidx+NT-1);
    % combine SSN sample and talker envelope
    M = Env.*noise_sample;
    % scale level
    M = M/rms(M)*10^(noiselevel/20);
    % fade in/out
    M = win(M,fs,10,50);
    % mix masker and target
    mix = M + T;
    sig = repmat(mix(:),1,2);    
elseif testID == 4 % MTB (CRM, 3 male talkers) masking
    % randomly select 3 sentences (1 per male interferer)
    M1 = audioread(['CRM_',ID_talkers{2},ID_callsigns{idx_callsign(1)},ID_colors{idx_color(1)},ID_numbers{idx_number(1)},'.wav']);
    M2 = audioread(['CRM_',ID_talkers{3},ID_callsigns{idx_callsign(2)},ID_colors{idx_color(2)},ID_numbers{idx_number(2)},'.wav']);
    M3 = audioread(['CRM_',ID_talkers{4},ID_callsigns{idx_callsign(3)},ID_colors{idx_color(3)},ID_numbers{idx_number(3)},'.wav']);
    % duration of individual signal
    NT = length(T); N1 = length(M1); N2 = length(M2); N3 = length(M3);
    % shorten/lengthen interferers by zero-padding according to target signal duration
    M1 = [M1(1:min(NT,N1));zeros(NT-N1,1)];
    M2 = [M2(1:min(NT,N2));zeros(NT-N2,1)];
    M3 = [M3(1:min(NT,N3));zeros(NT-N3,1)];
    M = win(M1,fs,0,10)/rms(M1)+win(M2,fs,0,10)/rms(M2)+win(M3,fs,0,10)/rms(M3);
    M = M/rms(M)*10^(noiselevel/20);
    % fade in/out
    M = win(M,fs,10,50);
    % mix masker and target
    mix = M + T;
    sig = repmat(mix(:),1,2);    
elseif testID == 5 % MTB (CRM, 3 female talkers) masking
    % randomly select 3 sentences (1 per female interferer)
    M1 = audioread(['CRM_',ID_talkers{5},ID_callsigns{idx_callsign(1)},ID_colors{idx_color(1)},ID_numbers{idx_number(1)},'.wav']);
    M2 = audioread(['CRM_',ID_talkers{6},ID_callsigns{idx_callsign(2)},ID_colors{idx_color(2)},ID_numbers{idx_number(2)},'.wav']);
    M3 = audioread(['CRM_',ID_talkers{7},ID_callsigns{idx_callsign(3)},ID_colors{idx_color(3)},ID_numbers{idx_number(3)},'.wav']);
    % duration of individual signal
    NT = length(T); N1 = length(M1); N2 = length(M2); N3 = length(M3);
    % shorten/lengthen interferers by zero-padding according to target signal duration
    M1 = [M1(1:min(NT,N1));zeros(NT-N1,1)];
    M2 = [M2(1:min(NT,N2));zeros(NT-N2,1)];
    M3 = [M3(1:min(NT,N3));zeros(NT-N3,1)];
    M = win(M1,fs,0,10)/rms(M1)+win(M2,fs,0,10)/rms(M2)+win(M3,fs,0,10)/rms(M3);
    M = M/rms(M)*10^(noiselevel/20);
    % fade in/out
    M = win(M,fs,10,50);
    % mix masker and target
    mix = M + T;
    sig = repmat(mix(:),1,2);    
elseif testID == 6 % MTB (TIMIT, 3 male talkers) masking
    % cut noise sample
    startidx = randi(length(MTB_noise)-5*fs);
    noise_sample = MTB_noise(startidx:startidx+length(T)-1);
    % scale level
    M = noise_sample/rms(noise_sample)*10^(noiselevel/20);
    % fade in/out
    M = win(M,fs,10,50);
    % mix masker and target
    mix = M + T;
    sig = repmat(mix(:),1,2);
elseif testID == 7 % spatially separated MTB (male) masking
    % randomly select 3 sentences (1 per male interferer)
    M1 = audioread(['CRM_',ID_talkers{2},ID_callsigns{idx_callsign(1)},ID_colors{idx_color(1)},ID_numbers{idx_number(1)},'.wav']);
    M2 = audioread(['CRM_',ID_talkers{3},ID_callsigns{idx_callsign(2)},ID_colors{idx_color(2)},ID_numbers{idx_number(2)},'.wav']);
    M3 = audioread(['CRM_',ID_talkers{4},ID_callsigns{idx_callsign(3)},ID_colors{idx_color(3)},ID_numbers{idx_number(3)},'.wav']);
    % duration of individual signal
    NT = length(T); N1 = length(M1); N2 = length(M2); N3 = length(M3);
    % shorten/lengthen interferers by zero-padding according to target signal duration
    M1 = [M1(1:min(NT,N1));zeros(NT-N1,1)];
    M2 = [M2(1:min(NT,N2));zeros(NT-N2,1)];
    M3 = [M3(1:min(NT,N3));zeros(NT-N3,1)];
    M = win(M1,fs,0,10)/rms(M1)+win(M2,fs,0,10)/rms(M2)+win(M3,fs,0,10)/rms(M3);
    M = M/rms(M)*10^(noiselevel/20);
    % fade out
    M = win(M,fs,10,50);
    % lead/lag duration
    leadlag = 700*10^(-6);
    leadlag_samples = round(leadlag*fs);
    % select signal and masker direction
    sig_lead_direction = 1;
    sig_lag_direction = 2;
    % initialize signal matrix of correct length
    sig = zeros(NT+leadlag_samples,2);
    % fill in target
    sig(1:NT,sig_lead_direction) = T;    % leading side
    sig(1+leadlag_samples:NT+leadlag_samples,sig_lag_direction) = T;    % lagging side
    % fill in masker
    sig(1+leadlag_samples:NT+leadlag_samples,sig_lead_direction) = sig(1+leadlag_samples:NT+leadlag_samples,sig_lead_direction) + M;    % lagging side
    sig(1:NT,sig_lag_direction) = sig(1:NT,sig_lag_direction) + M;    % lagging side
end
h = findobj('Tag','Text_statusinfo');
set(h,'String',['Test ',num2str(testID),' run ',num2str(cnt_repetitions),'/',num2str(N_repetitions),', sentence ',num2str(cnt_sentences),'/',num2str(N_sentences),'.']);

drawnow;
p = audioplayer(sig,fs);

DeactivateBut()
% play the stuff
playblocking(p)
EnableBut()

function playDEMO()
global fs; global var_demo;
var_demo = 1;

DisableBut()
k = -3; % snr

h = findobj('Tag','PB_go'); set(h,'Enable','On');
% PLAY DEMO
% explanations
h = findobj('Tag','Text_statusinfo');
set(h,'String','This demo explains the effect observed in Test 6. Always press "GO!" to proceed.');
uiwait(gcf)
set(h,'String','A short recap: the signals sounded like this...');
uiwait(gcf)
% play first signal
[sig_mix,sig_target,sig_masker,N_all] = Get_Signals_DEMO(k);
set(h,'String','Playing: BOTH channels');
p = audioplayer(sig_mix,fs); playblocking(p)
uiwait(gcf)
set(h,'String','The target is perceptually located at the left side, the interferers at the right side.');
uiwait(gcf)
% play second signal
[sig_mix,sig_target,sig_masker,N_all] = Get_Signals_DEMO(k);
set(h,'String','Listen again to a similar stimulus...');
uiwait(gcf)
set(h,'String','Playing: BOTH channels');
p = audioplayer(sig_mix,fs); playblocking(p)
uiwait(gcf)
set(h,'String','How does it sound when we play only the left or right channel?');
uiwait(gcf)
set(h,'String','We might expect the target to be prominent in the left signal...');
uiwait(gcf)
set(h,'String','Playing: LEFT channel only');
p = audioplayer([sig_mix(:,1) zeros(N_all,1)],fs); playblocking(p)
uiwait(gcf)
set(h,'String','...and the interferers to be prominent in the right signal...');
uiwait(gcf)
set(h,'String','Playing: RIGHT channel only');
p = audioplayer([zeros(N_all,1) sig_mix(:,2)],fs); playblocking(p)
uiwait(gcf)
set(h,'String','The hypothesis about large left/right differences was not confirmed, was it?');
uiwait(gcf)
set(h,'String','Playing the same three stimuli again (the left and right channels are played to both ears):');
uiwait(gcf)
set(h,'String','Playing: BOTH channels');
p = audioplayer(sig_mix,fs); playblocking(p)
set(h,'String','Playing: LEFT channel only, presented to both ears');
p = audioplayer([sig_mix(:,1) sig_mix(:,1)],fs); playblocking(p)
set(h,'String','Playing: RIGHT channel only, presented to both ears');
p = audioplayer([sig_mix(:,2) sig_mix(:,2)],fs); playblocking(p)
uiwait(gcf)
set(h,'String','Did you hear a difference between the left and right channel signals?');
uiwait(gcf)
set(h,'String','Probably not, the acoustical difference is practically undetectable.');
uiwait(gcf)
% play third signal
[sig_mix,sig_target,sig_masker,N_all] = Get_Signals_DEMO(k);
set(h,'String','In which scenario is it easier to follow the target talker?');
uiwait(gcf)
set(h,'String','Original signal (BOTH channels)...');
p = audioplayer(sig_mix,fs); playblocking(p)
uiwait(gcf)
% play fourth signal
[sig_mix,sig_target,sig_masker,N_all] = Get_Signals_DEMO(k);
set(h,'String','or only one channel (LEFT channel presented to both ears)...?');
p = audioplayer([sig_mix(:,1) sig_mix(:,1)],fs); playblocking(p)
uiwait(gcf)
set(h,'String','The left/right separation helps to separate target and interferers.');
uiwait(gcf)
set(h,'String','Here is the trick and the perceptual effect behind it:');
uiwait(gcf)
set(h,'String','When a sound source is located to your left, the sound will arrive...');
uiwait(gcf)
set(h,'String','at the left ear a tiny bit earlier than at the right ear (due to different path lengths).');
uiwait(gcf)
set(h,'String','The auditory system exploits these interaural time differences (ITDs) for localization.');
uiwait(gcf)
set(h,'String','The maximal natural ITD is around 700 µs for a sound source to the extreme left/right.');
uiwait(gcf)
set(h,'String','For Test 7, the perceived direction was steered using only these temporal cues:');
uiwait(gcf)
set(h,'String','the target is played 700 µs earlier to the left than to the right ear (left side "leads")...');
uiwait(gcf)
% play fifth signal
[sig_mix,sig_target,sig_masker,N_all] = Get_Signals_DEMO(k);
set(h,'String','Playing target, BOTH channels');
p = audioplayer(sig_target,fs); playblocking(p)
uiwait(gcf)
set(h,'String','...so it is perceived as coming from the left.');
uiwait(gcf)
set(h,'String','Mind that the levels in left and right channel are identical:');
uiwait(gcf)
set(h,'String','Playing target, LEFT channel');
p = audioplayer([sig_target(:,1) zeros(N_all,1)],fs); playblocking(p)
set(h,'String','Playing target, RIGHT channel');
p = audioplayer([zeros(N_all,1) sig_target(:,2)],fs); playblocking(p)
uiwait(gcf)
set(h,'String','The interferers are played 700 µs earlier to the right ear (right side "leads")...');
uiwait(gcf)
set(h,'String','Playing interferers, BOTH channels');
p = audioplayer(sig_masker,fs); playblocking(p)
uiwait(gcf)
set(h,'String','...so it is perceived as coming from the right.');
uiwait(gcf)
set(h,'String','The levels in left and right channel are again identical:');
uiwait(gcf)
set(h,'String','Playing interferers, LEFT channel');
p = audioplayer([sig_masker(:,1) zeros(N_all,1)],fs); playblocking(p)
set(h,'String','Playing interferers, RIGHT channel');
p = audioplayer([zeros(N_all,1) sig_masker(:,2)],fs); playblocking(p)
uiwait(gcf)
set(h,'String','As a result, the target is much easier to understand due to perceived spatial separation...');
uiwait(gcf)
set(h,'String','...but the energetic masking at both ears is virtually identical.');
uiwait(gcf)
% play sixth signal
[sig_mix,sig_target,sig_masker,N_all] = Get_Signals_DEMO(k);
set(h,'String','To conclude this, again a stimulus WITH IMPOSED ITDs...');
uiwait(gcf)
p = audioplayer(sig_mix,fs); playblocking(p)
uiwait(gcf)
% play sixth signal
[sig_mix,sig_target,sig_masker,N_all] = Get_Signals_DEMO(k);
set(h,'String','... and a stimulus WITHOUT IMPOSED ITDs (left channel to both ears)...');
uiwait(gcf)
p = audioplayer([sig_mix(:,1) sig_mix(:,1)],fs); playblocking(p)
set(h,'String','Hope that was insightful. Discuss with your supervisors if anything is unclear.');

h = findobj('Tag','PB_go'); set(h,'Enable','Off');
uiwait(gcf,5)
h = findobj('Tag','Text_statusinfo');
set(h,'String',['Demo over. Select new test and press "GO!" or quit.']);
var_demo = 0;
% enable input panel
EnableInput()
return

function [sig_mix,sig_target,sig_masker,N_all] = Get_Signals_DEMO(k)
global noiselevel; global fs;
global ID_callsigns; global ID_colors; global ID_numbers; global ID_talkers;

% %%%%%%%%%%%%%%%%%%%%%% TARGET %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% define target signal
targetID = [1 1 randi(4) randi(8)];
T = audioread(['CRM_',ID_talkers{targetID(1)},ID_callsigns{targetID(2)},ID_colors{targetID(3)},ID_numbers{targetID(4)},'.wav']);
% scale according to current snr
T = T/rms(T)*10^((noiselevel+k)/20);
% fade in/out
T = win(T,fs,10,50);

% %%%%%%%%%%%%%%%%%%%%%%   MASKER and MIX   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
idx_callsign = 1:8; idx_callsign = idx_callsign(idx_callsign~=targetID(2)); idx_callsign = idx_callsign(randperm(length(idx_callsign)));
idx_color = 1:4; idx_color = idx_color(idx_color~=targetID(3)); idx_color= idx_color(randperm(length(idx_color)));
idx_number = 1:8; idx_number = idx_number(idx_number~=targetID(4)); idx_number = idx_number(randperm(length(idx_number)));

% randomly select 3 sentences (1 per male interferer)
M1 = audioread(['CRM_',ID_talkers{2},ID_callsigns{idx_callsign(1)},ID_colors{idx_color(1)},ID_numbers{idx_number(1)},'.wav']);
M2 = audioread(['CRM_',ID_talkers{3},ID_callsigns{idx_callsign(2)},ID_colors{idx_color(2)},ID_numbers{idx_number(2)},'.wav']);
M3 = audioread(['CRM_',ID_talkers{4},ID_callsigns{idx_callsign(3)},ID_colors{idx_color(3)},ID_numbers{idx_number(3)},'.wav']);
% duration of individual signal
NT = length(T); N1 = length(M1); N2 = length(M2); N3 = length(M3);
% shorten/lengthen interferers by zero-padding according to target signal duration
M1 = [M1(1:min(NT,N1));zeros(NT-N1,1)];
M2 = [M2(1:min(NT,N2));zeros(NT-N2,1)];
M3 = [M3(1:min(NT,N3));zeros(NT-N3,1)];
M = win(M1,fs,0,50)/rms(M1)+win(M2,fs,0,50)/rms(M2)+win(M3,fs,0,50)/rms(M3);
M = M/rms(M)*10^(noiselevel/20);
% fade out
M = win(M,fs,10,50);
% lead/lag duration
leadlag = 700*10^(-6);
leadlag_samples = round(leadlag*fs);
% select signal and masker direction
sig_lead_direction = 1;
sig_lag_direction = 2;
N_all = NT + leadlag_samples;
% Target signal with ITD difference
sig_target = zeros(N_all,2);
sig_target(1:NT,sig_lead_direction) = T;    % leading side
sig_target(1+leadlag_samples:N_all,sig_lag_direction) = T;    % lagging side
% Masker signal with ITD difference
sig_masker = zeros(N_all,2);
sig_masker(1+leadlag_samples:N_all,sig_lead_direction) = M;   % lagging side
sig_masker(1:NT,sig_lag_direction) = M;    % lagging side
% Mixed signal
sig_mix = sig_target + sig_masker;

function evaluate_response(color,number)
global N_sentences; global cnt_sentences; global N_repetitions; global cnt_repetitions;
global targetID; global stepsize; global snr; global testID;

DeactivateBut()

if (color == targetID(3)) && (number == targetID(4))    % both correct => decrease SNR
%     disp(['both correct.'])
    snr(cnt_sentences+1,cnt_repetitions) = snr(cnt_sentences,cnt_repetitions) - stepsize(cnt_sentences);
elseif (color ~= targetID(3)) && (number ~= targetID(4))    % both wrong => increase SNR
%     disp(['both wrong.'])
    snr(cnt_sentences+1,cnt_repetitions) = snr(cnt_sentences,cnt_repetitions) + stepsize(cnt_sentences);
else % one correct, one wrong => leave SNR unchanged
%     disp(['one correct, one wrong.'])
    snr(cnt_sentences+1,cnt_repetitions) = snr(cnt_sentences,cnt_repetitions);    
end

% if test is done already
if (cnt_sentences == N_sentences) && (cnt_repetitions == N_repetitions)
    % disable response buttons
    DisableBut()
    % call function that processes and stores the results
    saveresults()
    % let user know what to do
    h1 = findobj('Tag','Text_statusinfo');
    set(h1,'String',['Test ',num2str(testID),' done. Select new test and press "GO!" or quit.']);
    % enable input panel
    EnableInput()
    return

% if one run is over
elseif (cnt_sentences == N_sentences) && (cnt_repetitions < N_repetitions)
    % Reset counter for sentences per run
    cnt_sentences = 1;
    % update counter for repetitions per test
    cnt_repetitions = cnt_repetitions + 1;

% business as usual
elseif (cnt_sentences < N_sentences)
    % Update counter for sentences per run
    cnt_sentences = cnt_sentences + 1;
end
% update target ID
targetID = [1 1 randi(4) randi(8)];     % talker, callsign, color, number

% cnt_sentences
% cnt_repetitions
% snr(cnt_sentences,cnt_repetitions)

% play next stimulus
playnext()

function saveresults()
global res_filename; global snr;
save(res_filename,'snr')

% --- Executes on button press in PB_blue1.
function PB_blue1_Callback(hObject, eventdata, handles)
evaluate_response(1,1)
% --- Executes on button press in PB_blue2.
function PB_blue2_Callback(hObject, eventdata, handles)
evaluate_response(1,2)
% --- Executes on button press in PB_blue3.
function PB_blue3_Callback(hObject, eventdata, handles)
evaluate_response(1,3)
% --- Executes on button press in PB_blue4.
function PB_blue4_Callback(hObject, eventdata, handles)
evaluate_response(1,4)
% --- Executes on button press in PB_blue5.
function PB_blue5_Callback(hObject, eventdata, handles)
evaluate_response(1,5)
% --- Executes on button press in PB_blue6.
function PB_blue6_Callback(hObject, eventdata, handles)
evaluate_response(1,6)
% --- Executes on button press in PB_blue7.
function PB_blue7_Callback(hObject, eventdata, handles)
evaluate_response(1,7)
% --- Executes on button press in PB_blue8.
function PB_blue8_Callback(hObject, eventdata, handles)
evaluate_response(1,8)
% --- Executes on button press in PB_red1.
function PB_red1_Callback(hObject, eventdata, handles)
evaluate_response(2,1)
% --- Executes on button press in PB_red2.
function PB_red2_Callback(hObject, eventdata, handles)
evaluate_response(2,2)
% --- Executes on button press in PB_red3.
function PB_red3_Callback(hObject, eventdata, handles)
evaluate_response(2,3)
% --- Executes on button press in PB_red4.
function PB_red4_Callback(hObject, eventdata, handles)
evaluate_response(2,4)
% --- Executes on button press in PB_red5.
function PB_red5_Callback(hObject, eventdata, handles)
evaluate_response(2,5)
% --- Executes on button press in PB_red6.
function PB_red6_Callback(hObject, eventdata, handles)
evaluate_response(2,6)
% --- Executes on button press in PB_red7.
function PB_red7_Callback(hObject, eventdata, handles)
evaluate_response(2,7)
% --- Executes on button press in PB_red8.
function PB_red8_Callback(hObject, eventdata, handles)
evaluate_response(2,8)
% --- Executes on button press in PB_white1.
function PB_white1_Callback(hObject, eventdata, handles)
evaluate_response(3,1)
% --- Executes on button press in PB_white2.
function PB_white2_Callback(hObject, eventdata, handles)
evaluate_response(3,2)
% --- Executes on button press in PB_white3.
function PB_white3_Callback(hObject, eventdata, handles)
evaluate_response(3,3)
% --- Executes on button press in PB_white4.
function PB_white4_Callback(hObject, eventdata, handles)
evaluate_response(3,4)
% --- Executes on button press in PB_white5.
function PB_white5_Callback(hObject, eventdata, handles)
evaluate_response(3,5)
% --- Executes on button press in PB_white6.
function PB_white6_Callback(hObject, eventdata, handles)
evaluate_response(3,6)
% --- Executes on button press in PB_white7.
function PB_white7_Callback(hObject, eventdata, handles)
evaluate_response(3,7)
% --- Executes on button press in PB_white8.
function PB_white8_Callback(hObject, eventdata, handles)
evaluate_response(3,8)
% --- Executes on button press in PB_green1.
function PB_green1_Callback(hObject, eventdata, handles)
evaluate_response(4,1)
% --- Executes on button press in PB_green2.
function PB_green2_Callback(hObject, eventdata, handles)
evaluate_response(4,2)
% --- Executes on button press in PB_green3.
function PB_green3_Callback(hObject, eventdata, handles)
evaluate_response(4,3)
% --- Executes on button press in PB_green4.
function PB_green4_Callback(hObject, eventdata, handles)
evaluate_response(4,4)
% --- Executes on button press in PB_green5.
function PB_green5_Callback(hObject, eventdata, handles)
evaluate_response(4,5)
% --- Executes on button press in PB_green6.
function PB_green6_Callback(hObject, eventdata, handles)
evaluate_response(4,6)
% --- Executes on button press in PB_green7.
function PB_green7_Callback(hObject, eventdata, handles)
evaluate_response(4,7)
% --- Executes on button press in PB_green8.
function PB_green8_Callback(hObject, eventdata, handles)
evaluate_response(4,8)


function Text_subjectid_Callback(hObject, eventdata, handles)
% Hints: get(hObject,'String') returns contents of Text_subjectid as text
%        str2double(get(hObject,'String')) returns contents of Text_subjectid as a double


% --- Executes during object creation, after setting all properties.
function Text_subjectid_CreateFcn(hObject, eventdata, handles)

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in LB_selecttest.
function LB_selecttest_Callback(hObject, eventdata, handles)

% --- Executes during object creation, after setting all properties.
function LB_selecttest_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

% --- enables all response buttons
function EnableBut()
h = findobj('Tag','PB_blue1'); set(h,'Enable','On');
h = findobj('Tag','PB_blue2'); set(h,'Enable','On');
h = findobj('Tag','PB_blue3'); set(h,'Enable','On');
h = findobj('Tag','PB_blue4'); set(h,'Enable','On');
h = findobj('Tag','PB_blue5'); set(h,'Enable','On');
h = findobj('Tag','PB_blue6'); set(h,'Enable','On');
h = findobj('Tag','PB_blue7'); set(h,'Enable','On');
h = findobj('Tag','PB_blue8'); set(h,'Enable','On');
h = findobj('Tag','PB_red1'); set(h,'Enable','On');
h = findobj('Tag','PB_red2'); set(h,'Enable','On');
h = findobj('Tag','PB_red3'); set(h,'Enable','On');
h = findobj('Tag','PB_red4'); set(h,'Enable','On');
h = findobj('Tag','PB_red5'); set(h,'Enable','On');
h = findobj('Tag','PB_red6'); set(h,'Enable','On');
h = findobj('Tag','PB_red7'); set(h,'Enable','On');
h = findobj('Tag','PB_red8'); set(h,'Enable','On');
h = findobj('Tag','PB_white1'); set(h,'Enable','On');
h = findobj('Tag','PB_white2'); set(h,'Enable','On');
h = findobj('Tag','PB_white3'); set(h,'Enable','On');
h = findobj('Tag','PB_white4'); set(h,'Enable','On');
h = findobj('Tag','PB_white5'); set(h,'Enable','On');
h = findobj('Tag','PB_white6'); set(h,'Enable','On');
h = findobj('Tag','PB_white7'); set(h,'Enable','On');
h = findobj('Tag','PB_white8'); set(h,'Enable','On');
h = findobj('Tag','PB_green1'); set(h,'Enable','On');
h = findobj('Tag','PB_green2'); set(h,'Enable','On');
h = findobj('Tag','PB_green3'); set(h,'Enable','On');
h = findobj('Tag','PB_green4'); set(h,'Enable','On');
h = findobj('Tag','PB_green5'); set(h,'Enable','On');
h = findobj('Tag','PB_green6'); set(h,'Enable','On');
h = findobj('Tag','PB_green7'); set(h,'Enable','On');
h = findobj('Tag','PB_green8'); set(h,'Enable','On');

% --- disables all response buttons
function DisableBut()
h = findobj('Tag','PB_blue1'); set(h,'Enable','Off');
h = findobj('Tag','PB_blue2'); set(h,'Enable','Off');
h = findobj('Tag','PB_blue3'); set(h,'Enable','Off');
h = findobj('Tag','PB_blue4'); set(h,'Enable','Off');
h = findobj('Tag','PB_blue5'); set(h,'Enable','Off');
h = findobj('Tag','PB_blue6'); set(h,'Enable','Off');
h = findobj('Tag','PB_blue7'); set(h,'Enable','Off');
h = findobj('Tag','PB_blue8'); set(h,'Enable','Off');
h = findobj('Tag','PB_red1'); set(h,'Enable','Off');
h = findobj('Tag','PB_red2'); set(h,'Enable','Off');
h = findobj('Tag','PB_red3'); set(h,'Enable','Off');
h = findobj('Tag','PB_red4'); set(h,'Enable','Off');
h = findobj('Tag','PB_red5'); set(h,'Enable','Off');
h = findobj('Tag','PB_red6'); set(h,'Enable','Off');
h = findobj('Tag','PB_red7'); set(h,'Enable','Off');
h = findobj('Tag','PB_red8'); set(h,'Enable','Off');
h = findobj('Tag','PB_white1'); set(h,'Enable','Off');
h = findobj('Tag','PB_white2'); set(h,'Enable','Off');
h = findobj('Tag','PB_white3'); set(h,'Enable','Off');
h = findobj('Tag','PB_white4'); set(h,'Enable','Off');
h = findobj('Tag','PB_white5'); set(h,'Enable','Off');
h = findobj('Tag','PB_white6'); set(h,'Enable','Off');
h = findobj('Tag','PB_white7'); set(h,'Enable','Off');
h = findobj('Tag','PB_white8'); set(h,'Enable','Off');
h = findobj('Tag','PB_green1'); set(h,'Enable','Off');
h = findobj('Tag','PB_green2'); set(h,'Enable','Off');
h = findobj('Tag','PB_green3'); set(h,'Enable','Off');
h = findobj('Tag','PB_green4'); set(h,'Enable','Off');
h = findobj('Tag','PB_green5'); set(h,'Enable','Off');
h = findobj('Tag','PB_green6'); set(h,'Enable','Off');
h = findobj('Tag','PB_green7'); set(h,'Enable','Off');
h = findobj('Tag','PB_green8'); set(h,'Enable','Off');

% --- deactivate all response buttons
function DeactivateBut()
h = findobj('Tag','PB_blue1'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_blue2'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_blue3'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_blue4'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_blue5'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_blue6'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_blue7'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_blue8'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_red1'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_red2'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_red3'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_red4'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_red5'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_red6'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_red7'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_red8'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_white1'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_white2'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_white3'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_white4'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_white5'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_white6'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_white7'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_white8'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_green1'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_green2'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_green3'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_green4'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_green5'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_green6'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_green7'); set(h,'Enable','Inactive');
h = findobj('Tag','PB_green8'); set(h,'Enable','Inactive');

% --- enable input panel
function EnableInput()
h = findobj('Tag','Text_subjectid'); set(h,'Enable','On');
h = findobj('Tag','LB_selecttest'); set(h,'Enable','On');
h = findobj('Tag','PB_go'); set(h,'Enable','On');

% --- disable input panel
function DisableInput()
h = findobj('Tag','Text_subjectid'); set(h,'Enable','Off');
h = findobj('Tag','LB_selecttest'); set(h,'Enable','Off');
h = findobj('Tag','PB_go'); set(h,'Enable','Off');
