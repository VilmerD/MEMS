fileform = "../experiment1/data/DIC-%04i_0.tif";
step_init = 288;
step_final = 359;
nfiles = step_final - step_init;
filenames = cell(nfiles, 1);
for i = 1:nfiles
    stepnbr = step_init + i - 1;
    filenames{i} = sprintf(fileform, stepnbr);
end

% Select operating window
window_big.rows = [1240, 3760];
window_big.cols = [2440, 4160];
window_big = getHW(window_big, resize);

window_small.rows = [2080, 2720];
window_small.cols = [2880, 3720];
window_small = getHW(window_small, resize);

window_bottom.rows = [2700, 4000];
window_bottom.cols = [2440, 4160];
window_bottom = getHW(window_bottom, resize);

% Read force-displacement data
force_data = importdata("../experiment1/data/force.txt");
times = force_data.data(:, 1) * 1e-3;
times = times - times(1);

force_scaling = 26.07;
force = force_data.data(:, 2);        % N
force = force - force(end);
force = force * force_scaling;

sample_rate_force = mean(times(2:end) - times(1:end-1));
displacement_rate_mpers = (2e-3)/60; %

function window = getHW(window, resize)
if (resize)
    window.rows = window.rows/4;
    window.cols = window.cols/4;
end
window.H = window.rows(2) - window.rows(1);
window.W = window.cols(2) - window.cols(1);
end