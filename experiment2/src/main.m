% Measurements are in mm and seconds
clearvars;
load("data/pixel_info.mat");

%% Get Files
resize = 0;
GetDICFileInfo;

%% Read some metadata
Img0_tiff = Tiff(filenames{1}, 'r');
Imge_tiff = Tiff(filenames{end}, 'r');

% Time span of images
t0 = datetime(dir(Img0_tiff.FileName).date);
te = datetime(dir(Imge_tiff.FileName).date);
dT = seconds(te - t0);

% Read image size
[ImgH, ImgW] = size(read(Img0_tiff));

%% Get key frames
% Time values
key_frames = [28, 70, 82, 144, 202];

% Translate into frame numbers assuming that the image captures and force-displacement
% started at the same time
% and that at time = 0 the first image is taken
% such that we should round up
key_frames_id = ceil(key_frames / 3); 

%% DO DIC with image interpolation
% Select convolution parameters
paramsC.name = "parametersC";
paramsC.LS = 6;
paramsC.LG = 18;
paramsC.skip = 8;

paramsD.name = "parametersD";
paramsD.LS = 8;
paramsD.LG = 20;
paramsD.skip = 8;

paramsE.name = "parametersE";
paramsE.LS = 12;
paramsE.LG = 24;
paramsE.skip = 8;

paramsF.name = "parametersF";
paramsF.LS = 20;
paramsF.LG = 32;
paramsF.skip = 8;

allParams = {paramsC, paramsD, paramsE, paramsF};

%% Do image interpolation dic
subpixel.mode = "interpolate_image";
subpixel.params = "disp";
subpixel.order = 4;

for params = allParams
    ProcessParameters(filenames, key_frames_id, window_small, pixel, resize, params{1}, "int_img", subpixel);
end

%% No subpixel refinement
subpixel.mode = "none";

% Load images
for params = allParams
    ProcessParameters(filenames, key_frames_id, window_small, pixel, resize, params{1}, "none", subpixel);
end

%% Sweep parameters
%% DO DIC with image interpolation
% Select convolution parameters
baseNames = ["parametersC", "parametersD", "parametersE", "parametersF"];
lsVals = [6, 12, 24, 36];
lgVals = lsVals + 12;
skipVals = [8, 12, 16];

allParams = cell(1, numel(baseNames) * numel(skipVals));
idx = 1;

subpixel.mode = "interpolate_image";
subpixel.params = "disp";
subpixel.order = 4;

frames = [24];
for s = skipVals
    for k = 1:numel(baseNames)
        params.LS = lsVals(k);
        params.LG = lgVals(k);
        params.skip = s;

        outform = sprintf("%s_skip%i", subpixel.mode, params.skip);
        ProcessParameters(filenames, frames, window_small, pixel, resize, baseNames{k}, outform, params, subpixel);
    end
end


%% 

function data = ProcessParameters(filenames, frames, window, pixel, resize, outdir, outform, DICParams, subpixel)
for frame = frames
    fprintf("Processing frame %i, %s, %s\n", frame, outdir, outform);
    PrevImage = ReadDICFile(filenames{frame-1}, resize);
    CurrImage = ReadDICFile(filenames{frame}, resize);

    % Perform dic
    data = DIC(PrevImage, CurrImage, window, pixel, DICParams.LS, DICParams.LG, DICParams.skip, subpixel, 1);
    filename = fullfile("data", outdir, sprintf("%s_frame%i.mat", outform, frame));
    save(filename, "DICParams", "data", "subpixel", "window");
end
end