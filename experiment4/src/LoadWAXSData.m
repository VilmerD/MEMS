function data = LoadWAXSData(data_path)
% --------------------------------------------------------------------------------
% Load WAXS data for Modern Experimental Mechanics course LAB4. The output is:
% scattering_diod_values    - The beamstop diod value during scattering.
% background_diod_values    - The beamstop diod value during background collection.
% scattering_images         - The detector images during scattering.
% background_images         - The detector images during background collection.
% --------------------------------------------------------------------------------

stem = "pc_05s_03_130604";
steps = [1, 9, 12, 14, 16, 23];
n_images = numel(steps);

% Allocate arrays for storing data
data = struct( ...
    "scattering_image", [], ...
    "scattering_diod_value", [], ...
    "background_image", [], ...
    "background_diod_value", []);

f_filename = @(i, ref) sprintf("%s_%03i_%03i.tif", stem, steps(i), ref);

% Read one file at the time
for i = 1:n_images
    % Load scattering image
    filename = fullfile(data_path, f_filename(i, 7));
    [I, diodI] = ReadWAXSFile(filename);
    datai.scattering_image = I;
    datai.scattering_diod_value = diodI;

    % Load background image
    filename = fullfile(data_path, f_filename(i, 0));
    [I0, diodI0] = ReadWAXSFile(filename);
    datai.background_image = I0;
    datai.background_diod_value = diodI0;

    data(i) = datai;
end

end

% Load a single file and header
function [I, diod] = ReadWAXSFile(filename)
I = double(imread(filename));

filename_head = strcat(filename, ".hdr");
fileID = fopen(filename_head);
s1 = fscanf(fileID, '%s');
s2 = strsplit(s1,'BSd=');
s3 = strsplit(s2{2},'Vacuum');
diod = str2double(s3{1});
fclose(fileID);
end