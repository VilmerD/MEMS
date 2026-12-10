%% I need to do some analysis of the displacement?
% Measurements are in mm and seconds
clearvars;
load("data/pixel_info.mat");

%% Do image interpolation dic
subpixel.mode = "interpolate_image";
subpixel.params = "disp";
subpixel.order = 4;

%% Get Files
resize = 0;
GetDICFileInfo;

%% Track individual regions
skip = 100;
cols = 2700:skip:3900;
rows = [3200:skip:3400, 1350:skip:1600];

motifW = 12;
searchW = 50;

nrows = numel(rows);
ncols = numel(cols);
nframes = numel(filenames) - 1;

dr = zeros(nrows, ncols, nframes);
dc = dr;
loss = dr;
for r = rows
    i = find(rows == r, 1, 'first');
    for c = cols
        j = find(cols == c, 1, "first");
        data = TrackRegion(filenames, r, c, motifW, searchW, subpixel, pixel);
        dc(i, j, :) = data.d(:, 1);
        dr(i, j, :) = data.d(:, 2);
        loss(i, j, :) = data.loss(:);
        datacell_k.r = r;
        datacell_k.c = c;
        datacell_k.dc(:) = data.d(:, 1);
        datacell_k.dr(:) = data.d(:, 2);
        datacell_k.loss(:) = data.loss(:);
        datacell((ri - 1) * numel(cols) + ci) = datacell_k;
    end
end

%% Plot data
r1 = 1550;
r2 = 3300;

dt = 3;
time = (2:numel(filenames)) * dt;

lineColors = parula(numel(cols));

fig = figure("Color", "w");
theme(fig, "light");

ax_y = subplot(2, 1, 1);
hold(ax_y, "on");
colororder(ax_y, lineColors);
ylim(ax_y, [0, 8]);
xlim(ax_y, [time(1), time(end)]);
ylabel(ax_y, "$y\,$ [mm]", "Interpreter", "latex")

ax_dy = subplot(2, 1, 2);
hold(ax_dy, "on");
colororder(ax_dy, lineColors);
ylim(ax_dy, [0.5, 1.2] * displacement_rate_mpers * 1e6);
xlim(ax_dy, [time(1), time(end)]);
ylabel(ax_dy, "$\dot{y}\, [\mu m/s]$", "Interpreter", "latex")
xlabel(ax_dy, "Time [s]");

% Legend handles
hMeasured = plot(ax_dy, nan, nan, "-", "Color", lineColors(1, :), "LineWidth", 1.5);
hGiven = plot(ax_dy, nan, nan, "k--", "LineWidth", 1.5);

for i = 1:numel(cols)
    c = cols(i);
    colmask = [datacell.c] == c;
    rowmask1 = [datacell.r] == r1;
    rowmask2 = [datacell.r] == r2;
    rowData1 = datacell(colmask & rowmask1);
    rowData2 = datacell(colmask & rowmask2);

    dy = (rowData1.dr + rowData2.dr) * 1e3;
    dy_dt = (dy(3:end) - dy(1:end-2)) / (2 * dt);

    plot(ax_y, time, dy, "LineStyle", "-", "HandleVisibility", "off");
    plot(ax_dy, time(2:end-1), dy_dt * 1e3, "LineStyle", "--", "HandleVisibility", "off");
end

plot(ax_dy, time, ones(numel(time), 1) * displacement_rate_mpers * 1e6, ...
    "k--", "HandleVisibility", "off");

legend(ax_dy, [hMeasured, hGiven], ...
    {"Measured data", "Given displacement rate"}, ...
    "Location", "best", ...
    "Box", "off")

sgtitle("Virtual strain gauge");
fig.Units = "centimeters";
fig.Position(3:4) = [10, 10];
exportgraphics(fig, "results/virtual_strain_gauge.png");