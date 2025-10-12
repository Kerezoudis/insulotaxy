function pk_insula_reslice()

% Wait box
uiwait(msgbox(['This is the GUI that reslices the brain volume along the ' ...
    'insular axes. Let''s get started!'], 'Getting Started'));

% Initialize figure
MAIN = figure('Units', 'Normalized', 'Position', [0.1, 0.1, 0.85, 0.85], ...
    'Color', [0.8 0.8 0.8], 'MenuBar', 'none', 'Pointer', 'hand', ...
    'Visible', 'on', 'Name', 'Insular Reslicing', 'NumberTitle', 'off');

% Button controls, position input parameters
% [x, y, width, height]

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%% GUI LAYOUT DESIGN %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Helper function to create buttons ---------------------------------------
function button = createButton(pos, bgColor, text, callback)
    button = uicontrol('Parent', MAIN, 'Style', 'pushbutton', 'Units', 'Normalized', ...
              'Position', pos, 'FontSize', 16, 'BackgroundColor', bgColor, ...
              'ForegroundColor', [0 0 0], 'Callback', callback, 'String', text); end

% Helper function to create sliders ---------------------------------------
function sliderHandle = createSlider(pos, callback)
    sliderHandle = uicontrol('Parent', MAIN, 'Style', 'slider', 'Units', ...
        'normalized', 'Position', pos, 'Callback', callback); end

% Helper function to create axes ------------------------------------------
function axesHandle = createAxes(pos)
    axesHandle = axes('Parent', MAIN, 'Units', 'normalized', 'Position', ...
        pos, 'XTick', [], 'YTick', []); end

% Creating Axes and Sliders -----------------------------------------------
handles.AxImgAxes = createAxes([0.01 0.52 0.38 0.45]);
handles.AxSlider = createSlider([0.385, 0.52, 0.02, 0.45], @AxSlider_Callback);

handles.SagImgAxes = createAxes([0.43 0.52 0.38 0.45]);
handles.SagSlider = createSlider([0.805, 0.52, 0.02, 0.45], @SagSlider_Callback);

handles.CorImgAxes = createAxes([0.01 0.05 0.38 0.45]);
handles.CorSlider = createSlider([0.385, 0.05, 0.02, 0.45], @CorSlider_Callback);

% Zoom slider -------------------------------------------------------------
handles.ZoomSlider = createSlider([0.45, 0.05, 0.02, 0.30], @ZoomSlider_Callback);

ZoomText = annotation('textbox', [0.44, 0.33, 0.1, 0.1], ...
    'Units', 'normalized', 'Color', 'black', 'FontSize', 14, ...
    'EdgeColor', 'none', 'FontWeight', 'bold', ...
    'String', 'Zoom (>1)');

handles.ZoomFactor = uicontrol('Style', 'edit', 'Units', 'normalized', ...
    'Position', [0.445, 0.355, 0.04 0.04], 'FontSize', 12, 'String', '1.0', ...
    'Callback', @ZoomFactor_Callback); 

% Adding Warning Text and Intensity Range Labels --------------------------
annotation('textbox', [0.45, 0.3, 0.2, 0.2], 'Units', 'normalized', 'Color', 'red', 'FontSize', 14, ...
    'String', 'Warning: Right side is Right!', 'EdgeColor', 'none');

annotation('textbox', [0.85, 0.875, 0.1, 0.1], 'Units', 'normalized', 'Color', 'black', 'FontSize', 14, ...
    'EdgeColor', 'none', 'FontWeight', 'bold', 'String', 'MRI Intensity Range');

handles.Lclim = uicontrol('Style', 'edit', 'Units', 'normalized', ...
    'Position', [0.85, 0.90, 0.05 0.045], 'FontSize', 12, 'String', '0.0', 'Callback', @CLimLow_Callback);

handles.Uclim = uicontrol('Style', 'edit', 'Units', 'normalized', ...
    'Position', [0.905, 0.90, 0.05 0.045], 'FontSize', 12, 'String', '1.0', 'Callback', @CLimHigh_Callback);

% Notification text that data have been saved -----------------------------
handles.StatusText = uicontrol('Style', 'text', 'Units', 'Normalized', ...
    'Position', [0.50, 0.25, 0.2, 0.2], 'String', '', 'FontSize', 16, ...
    'BackgroundColor', [0.8 0.8 0.8], 'ForegroundColor', [0 0 0]);

guidata(MAIN, handles); 

% Adding Buttons ----------------------------------------------------------
createButton([0.85, 0.81, 0.14, 0.05], [1 1 0.8], 'Load subject T1 MRI (.nii)', @UploadImage);
createButton([0.85, 0.76, 0.14, 0.05], [0.6 1 0.6], 'Load Ride Along (.nii)', @ImportRideAlong);
createButton([0.85, 0.68, 0.14, 0.05], [1 0.7 0.7], 'Save MRI & landmarks', @SaveMRI_Callback);
createButton([0.85, 0.63, 0.14, 0.05], [1 1 0.8], 'Load MRI & landmarks', @LoadMRIMarks_Callback);
createButton([0.85, 0.52, 0.14, 0.10], [0.8 0.8 0.9], 'Launch Insulotaxy', @LaunchInsulotaxy_Callback);

% Creating additional controls (Ad Hoc point controls) --------------------
handles.AdHocPntName = uicontrol('Style', 'edit', 'Units', 'Normalized', ...
    'Position', [0.85, 0.45, 0.128, 0.03], 'FontSize', 16, 'BackgroundColor', [1 1 1], ...
    'ForegroundColor', [0, 0, 0], 'Callback', @AdHocLabel_Callback, 'String', 'Ad Hoc point Name');

createButton([0.85, 0.395, 0.13, 0.05], [0.8 1 1], 'Set Ad Hoc point', @AdHocPoint_Callback);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Points for AC-PC space %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Anterior Commisure
handles.SetAC = createButton([0.52, 0.25, 0.15, 0.05], [0.5 0.5 1], 'Set AC', @SetAC_Callback);
GoTo1 = createButton([0.67, 0.25, 0.04, 0.05], [0.5 0.5 1], 'GoTo', @GoToAC_Callback);

% Posterior Commisure
handles.SetPC = createButton([0.52, 0.20, 0.15, 0.05], [1 0.6 1], 'Set PC', @SetPC_Callback);
GoTo2 = createButton([0.67, 0.20, 0.04, 0.05], [1 0.6 1], 'GoTo', @GoToPC_Callback);

% Midline point 1
handles.SetML1 = createButton([0.52, 0.15, 0.15, 0.05], [1 1 0.7], 'Set Midline 1', @SetML1_Callback);
GoTo3 = createButton([0.67, 0.15, 0.04, 0.05], [1 1 0.7], 'GoTo', @GoToML1_Callback);

% Midline point 2
handles.SetML2 = createButton([0.52, 0.10, 0.15, 0.05], [1 1 0.7], 'Set Midline 2', @SetML2_Callback);
GoTo4 = createButton([0.67, 0.10, 0.04, 0.05], [1 1 0.7], 'GoTo', @GoToML2_Callback);

% Midline point 3
handles.SetML3 = createButton([0.52, 0.05, 0.15, 0.05], [1 1 0.7], 'Set Midline 3', @SetML3_Callback);
GoTo5 = createButton([0.67, 0.05, 0.04, 0.05], [1 1 0.7], 'GoTo', @GoToML3_Callback);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Points for Insular space %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Central sulcus site 1
handles.Lmark1 = createButton([0.75, 0.25, 0.15, 0.05], [0.82, 0.71, 0.55], ...
    'Central Sulcus Site 1', @Lmark1_Callback);
GoTo6 = createButton([0.90, 0.25, 0.04, 0.05], [0.82, 0.71, 0.55], 'GoTo', ...
    @GoToLmark1_Callback);

% Central sulcus site 2
handles.Lmark2 = createButton([0.75, 0.20, 0.15, 0.05], [0.82, 0.71, 0.55], ...
    'Central Sulcus Site 2', @Lmark2_Callback);
GoTo7 = createButton([0.90, 0.20, 0.04, 0.05], [0.82, 0.71, 0.55], 'GoTo', ...
    @GoToLmark2_Callback);

% Central sulcus site 3
handles.Lmark3 = createButton([0.75, 0.15, 0.15, 0.05], [0.82, 0.71, 0.55], ...
    'Central Sulcus Site 3', @Lmark3_Callback);
Goto8 = createButton([0.90, 0.15, 0.04, 0.05], [0.82, 0.71, 0.55], 'GoTo', ...
    @GoToLmark3_Callback);

% Central sulcus site 4
handles.Lmark4 = createButton([0.75, 0.10, 0.15, 0.05], [0.82, 0.71, 0.55], ...
    'Central Sulcus Site 4', @Lmark4_Callback);
Goto9 = createButton([0.90, 0.10, 0.04, 0.05], [0.82, 0.71, 0.55], 'GoTo', ...
    @GoToLmark4_Callback);

% Limen point
handles.LimPnt = createButton([0.75, 0.05, 0.15, 0.05], [0.71, 0.40, 0.30], ...
    'Set Limen Point', @LimPnt_Callback);
GoTo10 = createButton([0.90, 0.05, 0.04, 0.05], [0.71, 0.40, 0.30], 'GoTo', ...
    @GoToLimPnt_Callback);

% Update GUI handles
guidata(MAIN, handles); 

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CALLBACK FUNCTIONS HERE %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Executes on mouse press over axes background ----------------------------
function AxAxes_ButtonDownFcn(hObject, eventdata, handles)
    handles = guidata(hObject);
    a = get(hObject); pt = round(a.Parent.CurrentPoint(1, 1:2));
    handles.currentXYZ(1) = pt(1); handles.currentXYZ(2) = pt(2);
    imageUpdate(hObject, eventdata, handles); end

function CorAxes_ButtonDownFcn(hObject, eventdata, handles)
    handles = guidata(hObject);
    a = get(hObject); pt = round(a.Parent.CurrentPoint(1, 1:2));
    handles.currentXYZ(1) = pt(1); handles.currentXYZ(3)=pt(2);
    imageUpdate(hObject, eventdata, handles); end    

function SagAxes_ButtonDownFcn(hObject, eventdata, handles)
    handles = guidata(hObject);
    a = get(hObject); pt = round(a.Parent.CurrentPoint(1, 1:2));
    handles.currentXYZ(2) = pt(1); handles.currentXYZ(3) = pt(2);
    imageUpdate(hObject, eventdata, handles); end

% Exeutes when pressing 'Save MRI' ----------------------------------------
function SaveMRI_Callback(hObject, eventdata, handles) 
    handles = guidata(hObject); 
    data = handles.data; uisave({'data'}); end

% Executes when pressing 'Load MRI' ---------------------------------------
function LoadMRIMarks_Callback(hObject, eventdata, handles) 
    handles = guidata(hObject);
    [fileName, filePath] = uigetfile('*.mat', 'Select MRI Data File');
    fullFileName = fullfile(filePath, fileName);
    loadedData = load(fullFileName);
    handles.data = loadedData.data;
    handles.currentXYZ = round(size(handles.data.brain_vol)/2);
    handles.MaxXYZ = size(handles.data.brain_vol);
    handles.clims = [0 1];
    guidata(hObject, handles);
    imageInitiate(hObject, eventdata, handles);
    
    % Call the function to update the button coordinates
    updateAllButtonsWithCoordinates(hObject, eventdata, handles);
end

% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function updateAllButtonsWithCoordinates(hObject, eventdata, handles)
    
    handles = guidata(hObject);
    
    % Update the AC button
    if isfield(handles.data, 'AC')
        set(handles.SetAC, 'String', ['AC - ' int2str(handles.data.AC(1)) ' ' ...
            int2str(handles.data.AC(2)) ' ' int2str(handles.data.AC(3))]);
    end

    % Update the PC button
    if isfield(handles.data, 'PC')
        set(handles.SetPC, 'String', ['PC - ' int2str(handles.data.PC(1)) ' ' ...
            int2str(handles.data.PC(2)) ' ' int2str(handles.data.PC(3))]);
    end

    % Update Midline 1, 2, 3 buttons
    if isfield(handles.data, 'ML1')
        set(handles.SetML1, 'String', ['Midline 1 - ' int2str(handles.data.ML1(1)) ' ' ...
            int2str(handles.data.ML1(2)) ' ' int2str(handles.data.ML1(3))]);
    end
    if isfield(handles.data, 'ML2')
        set(handles.SetML2, 'String', ['Midline 2 - ' int2str(handles.data.ML2(1)) ' ' ...
            int2str(handles.data.ML2(2)) ' ' int2str(handles.data.ML2(3))]);
    end
    if isfield(handles.data, 'ML3')
        set(handles.SetML3, 'String', ['Midline 3 - ' int2str(handles.data.ML3(1)) ' ' ...
            int2str(handles.data.ML3(2)) ' ' int2str(handles.data.ML3(3))]);
    end

    % Update Landmark buttons
    if isfield(handles.data, 'LMark')
        set(handles.Lmark1, 'String', ['CS Site 1 - ' int2str(handles.data.LMark(1,1)) ' ' ...
            int2str(handles.data.LMark(1,2)) ' ' int2str(handles.data.LMark(1,3))]);
        set(handles.Lmark2, 'String', ['CS Site 2 - ' int2str(handles.data.LMark(2,1)) ' ' ...
            int2str(handles.data.LMark(2,2)) ' ' int2str(handles.data.LMark(2,3))]);
        set(handles.Lmark3, 'String', ['CS Site 3 - ' int2str(handles.data.LMark(3,1)) ' ' ...
            int2str(handles.data.LMark(3,2)) ' ' int2str(handles.data.LMark(3,3))]);
        set(handles.Lmark4, 'String', ['CS Site 4 - ' int2str(handles.data.LMark(4,1)) ' ' ...
            int2str(handles.data.LMark(4,2)) ' ' int2str(handles.data.LMark(4,3))]);
    end

    % Update Limen Point button
    if isfield(handles.data, 'LimPnt')
        set(handles.LimPnt, 'String', ['Limen Point - ' int2str(handles.data.LimPnt(1)) ' ' ...
            int2str(handles.data.LimPnt(2)) ' ' int2str(handles.data.LimPnt(3))]);
    end

    % Save updated handles structure
    guidata(hObject, handles);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Launch Insulotaxy %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function LaunchInsulotaxy_Callback(hObject, eventdata, handles)
    handles = guidata(hObject);
    pk_insulotaxy(handles.data); 
    set(handles.StatusText, 'String', 'DATA SAVED!'); 
    guidata(hObject, handles); end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Sliders -----------------------------------------------------------------
function SagSlider_Callback(hObject, eventdata, handles)
    handles = guidata(hObject);
    handles.currentXYZ(1) = round(get(hObject, 'Value'));
    imageUpdate(hObject, eventdata, handles); end
    
function CorSlider_Callback(hObject, eventdata, handles)
    handles = guidata(hObject);
    handles.currentXYZ(2) = round(get(hObject, 'Value'));
    imageUpdate(hObject, eventdata, handles); end

function AxSlider_Callback(hObject, eventdata, handles) 
    handles = guidata(hObject);
    handles.currentXYZ(3) = round(get(hObject, 'Value'));
    imageUpdate(hObject, eventdata, handles); end

% Set Points --------------------------------------------------------------
function updatePoint(hObject, eventdata, handles, buttonHandle, label, dataField, isMatrix, index)
    handles = guidata(hObject); 
    set(buttonHandle, 'String', [label ' - ' int2str(handles.currentXYZ(1)) ' ' ...
        int2str(handles.currentXYZ(2)) ' ' int2str(handles.currentXYZ(3))]);
    if isMatrix
        handles.data.(dataField)(index, :) = handles.currentXYZ;
    else handles.data.(dataField) = handles.currentXYZ; end
    imageUpdate(hObject, eventdata, handles); 
    guidata(hObject, handles); end

function SetAC_Callback(hObject, eventdata)
    handles = guidata(hObject);
    updatePoint(hObject, eventdata, handles, handles.SetAC, 'AC', 'AC', false, []); end

function SetPC_Callback(hObject, eventdata)
    handles = guidata(hObject);
    updatePoint(hObject, eventdata, handles, handles.SetPC, 'PC', 'PC', false, []); end

function SetML1_Callback(hObject, eventdata)
    handles = guidata(hObject);
    updatePoint(hObject, eventdata, handles, handles.SetML1, 'Midline 1', 'ML1', false, []); end

function SetML2_Callback(hObject, eventdata)
    handles = guidata(hObject);
    updatePoint(hObject, eventdata, handles, handles.SetML2, 'Midline 2', 'ML2', false, []); end

function SetML3_Callback(hObject, eventdata)
    handles = guidata(hObject);
    updatePoint(hObject, eventdata, handles, handles.SetML3, 'Midline 3', 'ML3', false, []); end

function Lmark1_Callback(hObject, eventdata)
    handles = guidata(hObject);
    updatePoint(hObject, eventdata, handles, handles.Lmark1, 'CS Site 1', 'LMark', true, 1); end

function Lmark2_Callback(hObject, eventdata)
    handles = guidata(hObject);
    updatePoint(hObject, eventdata, handles, handles.Lmark2, 'CS Site 2', 'LMark', true, 2); end

function Lmark3_Callback(hObject, eventdata)
    handles = guidata(hObject);
    updatePoint(hObject, eventdata, handles, handles.Lmark3, 'CS Site 3', 'LMark', true, 3); end

function Lmark4_Callback(hObject, eventdata)
    handles = guidata(hObject);
    updatePoint(hObject, eventdata, handles, handles.Lmark4, 'CS Site 4', 'LMark', true, 4); end

function LimPnt_Callback(hObject, eventdata)
    handles = guidata(hObject);
    updatePoint(hObject, eventdata, handles, handles.LimPnt, 'Limen Point', 'LimPnt', false, []); end

% Ad hoc point saving, with label to be determined
function AdHocPoint_Callback(hObject, eventdata, handles)
    handles = guidata(hObject);
    if isfield(handles, 'tmpadhocname')
        % save stuff here.
            k = length(handles.data.adhoc)+1;
            handles.data.adhoc(k).pt = handles.currentXYZ;
            handles.data.adhoc(k).name = handles.tmpadhocname;
    else handles.Warning = 'Need to define name of ad hoc, save point first'; end
    imageUpdate(hObject, eventdata, handles); 
    guidata(hObject, handles); end 

function AdHocLabel_Callback(hObject, eventdata, handles)
    handles = guidata(hObject);
    handles.tmpadhocname = get(hObject, 'String'); end

% Go To Points ------------------------------------------------------------
function goToPoint(hObject, eventdata, handles, dataField, isMatrix, index)
    handles = guidata(hObject);
    if isMatrix
        handles.currentXYZ = handles.data.(dataField)(index, :);
    else handles.currentXYZ = handles.data.(dataField); end
    imageUpdate(hObject, eventdata, handles);
    guidata(hObject, handles); end

function GoToAC_Callback(hObject, eventdata)
    handles = guidata(hObject);
    goToPoint(hObject, eventdata, handles, 'AC', false, []); end

function GoToPC_Callback(hObject, eventdata)
    handles = guidata(hObject);
    goToPoint(hObject, eventdata, handles, 'PC', false, []); end

function GoToML1_Callback(hObject, eventdata)
    handles = guidata(hObject);
    goToPoint(hObject, eventdata, handles, 'ML1', false, []); end

function GoToML2_Callback(hObject, eventdata)
    handles = guidata(hObject);
    goToPoint(hObject, eventdata, handles, 'ML2', false, []); end

function GoToML3_Callback(hObject, eventdata)
    handles = guidata(hObject);
    goToPoint(hObject, eventdata, handles, 'ML3', false, []); end

function GoToLmark1_Callback(hObject, eventdata)
    handles = guidata(hObject);
    goToPoint(hObject, eventdata, handles, 'LMark', true, 1); end

function GoToLmark2_Callback(hObject, eventdata)
    handles = guidata(hObject);
    goToPoint(hObject, eventdata, handles, 'LMark', true, 2); end

function GoToLmark3_Callback(hObject, eventdata)
    handles = guidata(hObject);
    goToPoint(hObject, eventdata, handles, 'LMark', true, 3); end

function GoToLmark4_Callback(hObject, eventdata)
    handles = guidata(hObject);
    goToPoint(hObject, eventdata, handles, 'LMark', true, 4); end

function GoToLimPnt_Callback(hObject, eventdata)
    handles = guidata(hObject);
    goToPoint(hObject, eventdata, handles, 'LimPnt', false, []); end

% Changing MR intensity ---------------------------------------------------
function CLimLow_Callback(hObject, eventdata, handles)
    handles = guidata(hObject);
    tmp = str2double(get(hObject, 'String'));
    if and(tmp >= 0, tmp < handles.clims(2)), handles.clims(1) = tmp; end
    imageUpdate(hObject, eventdata, handles); end
    
function CLimHigh_Callback(hObject, eventdata, handles)
    handles = guidata(hObject);
    tmp = str2double(get(hObject, 'String'));
    if and(tmp <= 1, tmp > handles.clims(1)), handles.clims(2) = tmp; end
    imageUpdate(hObject, eventdata, handles); end

% Changing zoom -----------------------------------------------------------
function ZoomFactor_Callback(hObject, eventdata, handles)
    handles = guidata(hObject);
    tmp = str2double(get(hObject, 'String'));
    if and(tmp >= 1, tmp < 6), handles.zoom = tmp; 
    else handles.Warning = 'Zoom Between 1-6 Only'; end
    imageUpdate(hObject, eventdata, handles); end

function ZoomSlider_Callback(hObject, eventdata, handles)
    handles = guidata(hObject);
    handles.zoom = get(hObject, 'Value');
    imageUpdate(hObject, eventdata, handles); end        

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function UploadImage(hObject, eventdata, handles)
    
    % Load handles
    handles = guidata(hObject);

    [tmp] = spm_select(1, 'image', 'select structural mri to import');
    if isequal(tmp, 0)
        disp('No file selected');
    else
    handles.data.brain_info = spm_vol(tmp); 
    [brain_vol] = spm_read_vols(handles.data.brain_info);
    handles.mat0 = handles.data.brain_info.mat;
    
    % Brain volume pre-processing based on Aff.Transform. matrix
    [handles.data.brain_info.mat, brain_vol] = matfix(handles.mat0,brain_vol);
    
    % Scale MR intensity 0-1
    brain_vol = brain_vol/(max(reshape(brain_vol, 1, [])));
    handles.clims = [0 1];
    
    % Threshold and clip sides of brain image 
    brain_vol(brain_vol < .05) = 0;

    handles.bx = find(squeeze(sum(sum(brain_vol, 2), 3)) > 0); 
    handles.by = find(squeeze(sum(sum(brain_vol, 1), 3)) > 0); 
    handles.bz = find(squeeze(sum(sum(brain_vol, 1), 2)) > 0); 

    handles.data.brain_info.mat(1:3, 4) = handles.data.brain_info.mat(1:3, 4) + ...
        [handles.bx(1); handles.by(1); handles.bz(1)];

    % Assign brain image
    handles.data.brain_vol = brain_vol(handles.bx, handles.by, handles.bz);
    
    % Set starting and max cross-sections
    handles.currentXYZ = round(size(handles.data.brain_vol)/2);
    handles.MaxXYZ = size(handles.data.brain_vol);
    
    % Set ridealong
    handles.data.ridealong = [];
    
    % Set ad-hoc pts
    handles.data.adhoc = [];

    % Initiate images to show
    guidata(hObject, handles);
    imageInitiate(hObject, eventdata, handles)

    end
end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function ImportRideAlong(hObject, eventdata, handles)

    % Load handles
    handles = guidata(hObject);

    % Use spm_select to get MRI
    [tmp] = spm_select(1, 'image','select ride along image, must be same as original');
    tmp2 = spm_vol(tmp); 
    [ridealong_vol] = spm_read_vols(tmp2);
    
    [tmp, ridealong_vol] = matfix(handles.mat0,ridealong_vol);
    ridealong_vol = ridealong_vol(handles.bx, handles.by, handles.bz);
    
    % assign ride along image -- CONTINUE HERE!!!
    k = length(handles.data.ridealong)+1;

    handles.data.ridealong(k).vol = ridealong_vol;
    handles.data.ridealong(k).name = tmp2.fname;

    guidata(hObject,handles);
    imageInitiate(hObject, eventdata, handles)
end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function imageInitiate(hObject, eventdata, handles)

    % Initiate sliders - images
    set(handles.SagSlider, 'Min', 1, 'Max', handles.MaxXYZ(1), 'Value', ...
        handles.currentXYZ(1), 'SliderStep', [1 1]/handles.MaxXYZ(1));
    set(handles.CorSlider, 'Min', 1, 'Max', handles.MaxXYZ(2), 'Value', ...
        handles.currentXYZ(2), 'SliderStep', [1 1]/handles.MaxXYZ(2));
    set(handles.AxSlider, 'Min', 1, 'Max', handles.MaxXYZ(3), 'Value', ...
        handles.currentXYZ(3), 'SliderStep', [1 1]/handles.MaxXYZ(3));
        
    % Initiate slider - Zoom
    set(handles.ZoomSlider, 'Min', 1,'Max', 6,'Value',1 , 'SliderStep', [.1 .1]);
    
    % Set zoom factor to 1
    handles.zoom = 1;
        
    % Warning flag stuff
    handles.Warning = 'No Warning';

    imageUpdate(hObject, eventdata, handles);
    guidata(hObject, handles);

end

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function imageUpdate(hObject, eventdata, handles)
    
    % Load handles appropriately
    guidata(hObject, handles);

    % Update sliders
    set(handles.SagSlider, 'Value', handles.currentXYZ(1));
    set(handles.CorSlider, 'Value', handles.currentXYZ(2));
    set(handles.AxSlider, 'Value', handles.currentXYZ(3));
    set(handles.ZoomSlider, 'Value', handles.zoom);

    % Update MRI intensity ranges
    set(handles.Lclim, 'String', num2str(handles.clims(1)));
    set(handles.Uclim, 'String', num2str(handles.clims(2)));
    
    % Update Zoom
    set(handles.ZoomFactor,'String',num2str(handles.zoom));
    
    % Determine axes for zooming
    zoomWinSize = floor(handles.MaxXYZ/handles.zoom);
    
    % Set cross-section to be shown based on zoom -------------------------
    xtmp = handles.currentXYZ(1) + floor([-1 1]*zoomWinSize(1)/2);
    if xtmp(1) < 1, xrange = [1 zoomWinSize(1)]; 
    elseif xtmp(2) > handles.MaxXYZ(1), ...
            xrange = [-zoomWinSize(1)+1 0] + handles.MaxXYZ(1); 
    else xrange = xtmp; end, clear xtmp
    
    ytmp = handles.currentXYZ(2) + floor([-1 1]*zoomWinSize(2)/2);
    if ytmp(1) < 1, yrange = [1 zoomWinSize(2)]; 
    elseif ytmp(2) > handles.MaxXYZ(2), ...
            yrange = [-zoomWinSize(2)+1 0] + handles.MaxXYZ(2); 
    else yrange = ytmp; end, clear ytmp

    ztmp = handles.currentXYZ(3) + floor([-1 1]*zoomWinSize(3)/2);
    if ztmp(1) < 1, zrange = [1 zoomWinSize(3)]; 
    elseif ztmp(2) > handles.MaxXYZ(3), ...
            zrange = [-zoomWinSize(3)+1 0] + handles.MaxXYZ(3); 
    else zrange = ztmp; end, clear ztmp    
    
    % Update cross-sectional images ---------------------------------------          
    % Show Sagittal Slices (change x)
    axes(handles.SagImgAxes)
    tmp = imagesc(squeeze(handles.data.brain_vol(handles.currentXYZ(1), :, :)).', ...
        handles.clims);
    hold on, plot(handles.currentXYZ(2), handles.currentXYZ(3), 'r*')
    axis equal, axis off, colormap(gray), set(gca,'YDir','normal')
    set(gca, 'xlim', yrange, 'ylim', zrange) 
    set(tmp, 'ButtonDownFcn', {@SagAxes_ButtonDownFcn, handles}, 'HitTest', 'on');

    % Show Coronal Slices (change y)
    axes(handles.CorImgAxes),
    tmp = imagesc(squeeze(handles.data.brain_vol(:, handles.currentXYZ(2), :)).', ...
        handles.clims);
    hold on, plot(handles.currentXYZ(1), handles.currentXYZ(3), 'r*')
    axis equal, axis off, colormap(gray), set(gca,'YDir','normal')
    set(gca, 'xlim', xrange, 'ylim', zrange) 
    set(tmp,'ButtonDownFcn', {@CorAxes_ButtonDownFcn, handles},'HitTest', 'on');
    
    % Show Axial Slices (change z)
    axes(handles.AxImgAxes)
    tmp = imagesc(squeeze(handles.data.brain_vol(:, :, handles.currentXYZ(3))).', ...
        handles.clims);
    hold on, plot(handles.currentXYZ(1), handles.currentXYZ(2), 'r*')
    axis equal, axis off, colormap(gray), set(gca, 'YDir', 'normal')
    set(gca, 'xlim', xrange, 'ylim', yrange) 
    set(tmp,'ButtonDownFcn', {@AxAxes_ButtonDownFcn, handles},'HitTest', 'on');
    
    
hold off

end

end



