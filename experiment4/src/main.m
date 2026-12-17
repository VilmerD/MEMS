%% Load the data
% Images
data = LoadWAXSData("data");
outdir = "results";
center_x = 329.45;
center_y = 575.54;

% Beam data
lambda = 0.91e-10;
pixelW = 172e-6;
dist_sd = 0.3768;

% Force-displacement
xpoints     = readmatrix('data/X-ray_points.txt');
force_disp  = readmatrix('data/load_data.txt');

%% Plot example
figure(1)
for i = 1:numel(data)
    axis = subplot(2, 3, i);
    pcolor(axis, data(i).scattering_image)
    shading interp
    daspect([1 1 1])
    title(['Load step ',num2str(i)])
end

%% Normalize wrt beam stop diode
I_thresh = 1e-2;
normalized_data = cell(numel(data), 1);
for i = 1:numel(data)
    row = data(i);
    norm = NormalizeWAXS(row);
    % norm(norm < I_thresh) = NaN;
    normalized_data{i} = norm;
end
%% Plot normalized data
figure(2)
theme(gcf, "light");
t = tiledlayout(1, 6, "TileSpacing","compact", "Padding","none");
for i = 1:numel(normalized_data)
    ax = nexttile;
    pcolor(ax, normalized_data{i})
    shading interp
    daspect([1 1 1])
    title(['Load step ',num2str(i)])
    xticks([]);
    yticks([]);
end

sgtitle("Normalized data")

set(gcf, "units", "centimeters");
set(gcf, "Position", [0, 0, 18, 7]);
filename = fullfile(outdir, "normalized_data.png");
exportgraphics(gcf, filename, "Resolution", 300);

%% Plot along a line and average

figure(3);
clf(gcf);
theme(gcf, "light");

t = tiledlayout(1, 2, "TileSpacing","tight", "Padding","compact");
axa = nexttile;
axb = nexttile;

NMEAN = 11;
dphi = pi / 18;

angle_a = 0;
angle_b = -pi/2;
cmap_a = spring(6);
cmap_b = winter(6);

peaks_a = struct("q", [], "H", [], "W", []);
peaks_b = struct("q", [], "H", [], "W", []);

for i = 1:6
    Image = normalized_data{i};

    % -----------------------------------------------------------
    % X line
    % Interpolate to line
    [line_a, Img_line_a] = AzimuthalAverage(Image, center_x, center_y, angle_a, dphi, NMEAN);
    
    % Cut off zero values
    rmax = find(Img_line_a == 0, 1, "first")-1;
    Img_line_a = Img_line_a(1:rmax);
    line_a = line_a(1:rmax);
    maska = makeMask(Img_line_a, 1e-3);
    Img_line_a(maska == 1) = NaN;

    % Compute q-values
    pa = line_a * pixelW;
    tha = 0.5 * atan(pa / dist_sd);
    da = lambda ./ (2 * sin(tha));
    qa = 2 * pi ./ da;

    % Plots
    plot(axa, qa*1e-10, Img_line_a*1e3, "color", cmap_a(i, :), "DisplayName", sprintf("A%i", i));
    hold(axa, "on");

    % Extract peaks
    % [~, idx] = max(Img_line_a);
    data = FitGauss(qa, Img_line_a);
    peaks_a(i) = data;

    % -----------------------------------------------------------
    % Y line
    [line_b, Img_line_b] = AzimuthalAverage(Image, center_x, center_y, angle_b, dphi, NMEAN);

    % Cut off zero values
    rmax = find(Img_line_b == 0, 1, "first")-1;
    Img_line_b = Img_line_b(1:rmax);
    line_b = line_b(1:rmax);
    maskb = makeMask(Img_line_b, 1e-3);
    Img_line_b(maskb == 1) = NaN;

    % Compute q-values
    pb = line_b * pixelW;
    thb = 0.5 * atan(pb / dist_sd);
    db = lambda ./ (2 * sin(thb));
    qb = 2 * pi ./ db;

    % Plots
    hold(axb, "on");
    plot(axb, qb*1e-10, Img_line_b*1e3, "color", cmap_b(i, :), "DisplayName", sprintf("B%i", i));

    % Extract peaks
    % [~, idx] = max(Img_line_b);
    data = FitGauss(qb, Img_line_b);
    peaks_b(i) = data;
end

% Top axis
colormap(axa, cmap_a);
clim(axa, [0, 6]);
cb = colorbar(axa, "eastoutside");
cb.Ticks = (1:6) - 0.5;
cb.TickLabels = string(1:1:6);
cb.Label.String = "Time Step";

xlabel(axa, "q [Å^{-1}]");
xlim(axa, [0, qa(end)*1e-10]);
xline(axa, 1.2, 'k--');
xticks(axa, [0, 0.5, 1, 1.2, 1.5]);
yticks(axa, [1, 5, 10]);
ylabel(axa, "Intensity");

title(axa, "Azimuthal average Parallel");

% Bottom axis
colormap(axb, cmap_b);
clim(axb, [0, 6]);
cb = colorbar(axb, "eastoutside");
cb.Ticks = (1:6) - 0.5;
cb.TickLabels = string(1:1:6);
cb.Label.String = "Time Step";

xlabel(axb, "q [Å^{-1}]");
xticks(axb, [0, 0.5, 1, 1.2, 1.5]);
xlim(axb, [0, qb(end)*1e-10]);
xline(axb, 1.2, 'k--');
yticks(axb, [1, 5, 10]);

title(axb, "Azimuthal average Perpendicular");


set(gcf, "units", "centimeters");
set(gcf, "Position", [0, 0, 20, 8]);
filename = fullfile(outdir, "azimuthal_average.png");
exportgraphics(gcf, filename, "Resolution", 300);


%% Plot force-displacement
figure(4);
clf(gcf);
theme(gcf, "light");

plot(force_disp(:, 1), force_disp(:, 2));
xlabel("Displacement [mm]");
ylabel("Force [N]");


hold("on");
plot(xpoints(:, 1), xpoints(:, 2), 'rs');

center = mean(force_disp, 1);

for i = 1:size(xpoints, 1)
    x = xpoints(i, 1);
    y = xpoints(i, 2);

    dx = x - center(1);
    dy = y - center(2);

    % x = x - 0.2*dx;
    % y = y - 0.2*dy;
    x = x;
    y = y + 300;

    text(x, y, sprintf("%i", i));
end

xlim([0, max(force_disp(:, 1))]);
ylim([0, max(force_disp(:, 2)) + 300]);
title("Macroscopic Force Displacement Data")

set(gcf, "units", "centimeters");
set(gcf, "Position", [0, 0, 10, 8]);
filename = fullfile(outdir, "force_displacement.png");
exportgraphics(gcf, filename, "Resolution", 300);


%% Write peaks
WritePeaks(outdir, peaks_a, "peaksA");
WritePeaks(outdir, peaks_b, "peaksB");