%% I need to do some analysis of the displacement?
% Measurements are in mm and seconds
clearvars;
load("data/pixel_info.mat");

%% Get Files
resize = 1;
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

%% DO DIC with image interpolation
% Select convolution parameters
params.name = "allframes";
params.LS = 8;
params.LG = 24;
params.skip = 10;


%% Do image interpolation dic
subpixel.mode = "interpolate_image";
subpixel.params = "disp";
subpixel.order = 4;

ProcessParameters(filenames, 2:length(filenames), window_bottom, pixel, resize, params, "int_img", subpixel);


function data = ProcessParameters(filenames, frames, window, pixel, resize, DICParams, outform, subpixel)
for frame = frames
    fprintf("Processing frame %i, %s\n", frame, outform);
    PrevImage = ReadDICFile(filenames{frame-1}, resize);
    CurrImage = ReadDICFile(filenames{frame}, resize);

    % Perform dic
    data = DIC(PrevImage, CurrImage, window, pixel, DICParams.LS, DICParams.LG, DICParams.skip, subpixel, 1);
    filename = fullfile("data", DICParams.name, sprintf("%s_%i.mat", outform, frame));
    save(filename, "DICParams", "data", "subpixel", "window");
end
end

%% Plot the movement of each pixel
outform = "int_img";

% Read first file to get size info
filename = fullfile("data", params.name, sprintf("%s_%i.mat", outform, 2));
data = load(filename);

uy = zeros(nfiles-1, size(data.data.ux, 1), size(data.data.ux, 2));
ux = zeros(nfiles-1, size(data.data.ux, 1), size(data.data.ux, 2));
mmask = zeros(size(data.data.ux));

for frame = 2:length(filenames)
    filename = fullfile("data", params.name, sprintf("%s_%i.mat", outform, frame));
    data = load(filename);

    % Mask out bad values
    eyy_frame = data.data.eyy;
    mask = (abs(eyy_frame) > 1e-7);
    mask = (data.data.loss < 0.95);
    % mask = (abs(eyy_frame) > 1e-7) .* data.data.loss < 0.99;
    % mask = zeros(size(data.data.uy)) == 1;

    uy_frame = data.data.uy;
    uy_frame(mask) = 0;
    uy(frame-1, :, :) = uy_frame;

    ux_frame = data.data.ux;
    ux_frame(mask) = 0;
    ux(frame-1, :, :) = ux_frame;

    mmask = mmask + mask;
end

uy_flat = reshape(uy, nfiles-1, numel(data.data.ux));
ux_flat = reshape(ux, nfiles-1, numel(data.data.ux));

dt = 3;
binning = 2;
tt = (1:nfiles-1) * dt;
yplot = uy_flat * 1e6 / dt * binning;


fig = figure("Theme", "light");
h = plot(tt, yplot, 'k', 'linestyle', 'none', 'marker', '.', 'HandleVisibility', 'off');
axis tight
ylim([0, 80]);
hold on

plot(tt(1), yplot(1), 'k', 'linestyle', 'none', 'marker', '.', "Displayname", "measured rates")

% Expected displacement between frames is 2mm/60seconds
expected_uy = displacement_rate_mpers * 1e6; % The two is from the binning

plot(tt, ones(1, numel(tt))*expected_uy, 'r--', 'LineWidth', 2, "Displayname", "expected rate");

xlabel("Time [s]")
ylabel("Instantaneous vertical speed $[\mu m/s]$", "interpreter", "latex")
legend();

fig.Units = "centimeters";
fig.Position(3:4) = [10, 10];
exportgraphics(fig, "results/displacement_rate.png");