function varargout = SPIN_GUI(varargin)
% SPIN_GUI MATLAB code for SPIN_GUI.fig
%      SPIN_GUI, by itself, creates a new SPIN_GUI or raises the existing
%      singleton*.
%
%      H = SPIN_GUI returns the handle to a new SPIN_GUI or the handle to
%      the existing singleton*.
%
%      SPIN_GUI('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in SPIN_GUI.M with the given input arguments.
%
%      SPIN_GUI('Property','Value',...) creates a new SPIN_GUI or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before SPIN_GUI_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to SPIN_GUI_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help SPIN_GUI

% Last Modified by GUIDE v2.5 19-Oct-2014 14:42:30

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @SPIN_GUI_OpeningFcn, ...
                   'gui_OutputFcn',  @SPIN_GUI_OutputFcn, ...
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

% --- Executes just before SPIN_GUI is made visible.
function SPIN_GUI_OpeningFcn(hObject, eventdata, handles, varargin)
% Choose default command line output for SPIN_GUI
handles.output = hObject;
% Update handles structure
guidata(hObject, handles);
% initialize closing function
set(gcf,'CloseRequestFcn',@my_closefcn)     
% disable response interface
DisableResp()
% enable input panel
h = findobj('Tag','ET_subjectid'); set(h,'Enable','On');
% let user know what to do
set(handles.ST_status,'String','Enter subject ID, and press "Go!"');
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
function varargout = SPIN_GUI_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;

% --- Executes on button press in PB_go.
function PB_go_Callback(hObject, eventdata, handles)
global res_filename; global SSN; global fs; global noiselevel;  
global snrs; global lists; global N_list; global cnt_list;
global N_sentence; global cnt_sentence; global res;

% check if calibration value exists. Tell user and return if not.
if exist('noiselevel.mat') == 0
    set(handles.ST_status,'String','Calibration file missing. Run calibration first.')
    return
end
% check if subject ID exists. Tell user and return if not.
subjectID = get(handles.ET_subjectid,'String');
if (isempty(subjectID))
    set(handles.ST_status,'String','Subject ID missing. Please fill in.');
    return
end
% results filename
res_filename = ['Results_SPIN',filesep,subjectID,'.mat'];
% check if results file exists already. Let user know and return if so.
if (exist(res_filename) == 2)
    set(handles.ST_status,'String',[res_filename,' exists already. Delete, rename, or move to measure again.']);
    return
end
% check if Results folder exists. Create if not.
if (exist('Results_SPIN') == 0)
    mkdir('Results_SPIN')
end
% disable input panel
h = findobj('Tag','ET_subjectid'); set(h,'Enable','Off');
% set sampling rate
fs = 20000;
% load and resample speech-shaped noise
[SSN,fs_ssn] = audioread('SSN.wav');
SSN = resample(SSN,fs,fs_ssn);
% load noiselevel
load noiselevel noiselevel
% choose snrs
snrs = [5 0];
% randomly choose corresponding lists
lists = randperm(8);
lists = lists(1:length(snrs));
% specify number of lists
N_list = length(lists);
% initialize list counter
cnt_list = 1;
% specify number of sentences per list
N_sentence = 50;
% initialize sentence counter
cnt_sentence = 1;
% initialize cell for results
res = cell(N_sentence,N_list);
% initialize response fields
h = findobj('Tag','CB_high'); set(h,'Value',0);
h = findobj('Tag','CB_low'); set(h,'Value',0);
h = findobj('Tag','ET_word'); set(h,'String',[]);

playNext()


% --- Executes on button press in PB_next.
function PB_next_Callback(hObject, eventdata, handles)
global N_list; global cnt_list; global res_filename; global res;
global N_sentence; global cnt_sentence; global lists; global snrs;
DisableResp()
% Evaluate response
h = findobj('Tag','ET_word');
word = get(h,'String');
if isempty(word) % check if word was typed in
    EnableResp()
    set(handles.ST_status,'String','Please type last word.')
    return
end
if (get(handles.CB_high,'Value') == 0) && (get(handles.CB_low,'Value') == 0)    % check if context was chosen
    EnableResp()
    set(handles.ST_status,'String','Please choose context.')
    return
elseif get(handles.CB_high,'Value') == 1
    context = 'H';
elseif get(handles.CB_low,'Value') == 1
    context = 'L';
end
% Store response
resp_str = [word,', ',context];
res{cnt_sentence,cnt_list} = resp_str;
% reset reponse fields
h = findobj('Tag','CB_high'); set(h,'Value',0);
h = findobj('Tag','CB_low'); set(h,'Value',0);
h = findobj('Tag','ET_word'); set(h,'String',[]);
% update counters, play next signal
if cnt_sentence < N_sentence
    cnt_sentence = cnt_sentence + 1;
    playNext()
elseif (cnt_sentence == N_sentence) && (cnt_list < N_list)
    cnt_sentence = 1;
    cnt_list = cnt_list + 1;
    playNext()
elseif (cnt_sentence == N_sentence) && (cnt_list == N_list)
    save(res_filename,'res','lists','snrs')
    h = findobj('Tag','ST_status');
    set(h,'String',['Test done, results saved to ',res_filename,'.']);
    uiwait(gcf,5)
    h = findobj('Tag','ET_subjectid'); set(h,'Enable','On');
    h = findobj('Tag','ST_status');
    set(h,'String',['Enter new subject ID, select SNR, and press "Go!"']);
end


function playNext()
global SSN; global fs; global noiselevel; global snrs; 
global lists; global N_list; global cnt_list;
global N_sentence; global cnt_sentence;

T = audioread(['SPIN',num2str(lists(cnt_list)),'_',num2str(cnt_sentence,'%02d'),'.wav']);
T = T/rms(T)*10^((noiselevel+snrs(cnt_list))/20);
T = win(T,fs,50,50);
N_T = length(T);
idx_start = randi(length(SSN)-N_T);
noise_sample = SSN(idx_start:idx_start+N_T-1);
noise_sample = noise_sample/rms(noise_sample)*10^(noiselevel/20);
M = win(noise_sample,fs,50,50);
Mix = T + M;
sig = repmat(Mix(:),1,2);
% status text update
h = findobj('Tag','ST_status');
set(h,'String',['Playing list ',num2str(cnt_list),' of ',num2str(N_list),...
    ', sentence ',num2str(cnt_sentence),' of ',num2str(N_sentence),...
    ' @ SNR = ',num2str(snrs(cnt_list)),' dB']);
drawnow;
% play the stuff
p = audioplayer(sig,fs);
playblocking(p)
EnableResp()


function ET_word_Callback(hObject, eventdata, handles)
% hObject    handle to ET_word (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ET_word as text
%        str2double(get(hObject,'String')) returns contents of ET_word as a double


% --- Executes during object creation, after setting all properties.
function ET_word_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ET_word (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

% --- Executes on button press in CB_high.
function CB_high_Callback(hObject, eventdata, handles)
val = get(hObject,'Value');
h = findobj('Tag','CB_low');
if val == 0
    set(h,'Value',1);
elseif val == 1
    set(h,'Value',0);
end

% --- Executes on button press in CB_low.
function CB_low_Callback(hObject, eventdata, handles)
val = get(hObject,'Value');
h = findobj('Tag','CB_high');
if val == 0
    set(h,'Value',1);
elseif val == 1
    set(h,'Value',0);
end

function ET_subjectid_Callback(hObject, eventdata, handles)
% hObject    handle to ET_subjectid (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ET_subjectid as text
%        str2double(get(hObject,'String')) returns contents of ET_subjectid as a double


% --- Executes during object creation, after setting all properties.
function ET_subjectid_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ET_subjectid (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function DisableResp()
h = findobj('Tag','ET_word'); set(h,'Enable','Off');
h = findobj('Tag','CB_high'); set(h,'Enable','Off');
h = findobj('Tag','CB_low'); set(h,'Enable','Off');

function EnableResp()
h = findobj('Tag','ET_word'); set(h,'Enable','On');
h = findobj('Tag','CB_high'); set(h,'Enable','On');
h = findobj('Tag','CB_low'); set(h,'Enable','On');
