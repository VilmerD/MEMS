%% Read data
clear;
close all;

imstart = 1;
imend = 505;

groupid = 2;
dataset = sprintf("Group%i_DCI_tiffs", groupid);
dataset_basename = sprintf("Group%i_DCI", groupid);

for i = imstart:imend
    filename = fullfile("data", dataset, sprintf("%s_%04i.tiff", dataset_basename, i));
    data(:, :, i-imstart+1) = ReadTomographFile(filename);
end

% Create an initial mask
datamin = 1e-2;
mask = uint8(data > datamin);

% Define figure size and result directory
outdir = "results";
figsize = [12, 6];

%% Plot slices
pl_data = data;

sl1_x = 150;
sl2_y = 190;
sl3_z = 180;
PlotSlices(figure(1), pl_data, sl1_x, sl2_y, sl3_z);
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);


filename = fullfile(outdir, "initial_image.png");
exportgraphics(gcf, filename, "Resolution", 300);

%% Postprocess fix hardening?
% Average over the y-axis one slice
[NX, NY, NZ] = size(data);

xmid = 253;
meanv = reshape(mean(data, [1, 2]), 1, []);
xx = 1:NZ;
yy = meanv(xx);

% pp = polyfit(xx, yy, 10);
% zz = polyval(pp, xx);
% correction = - zz + zz(xmid);
% qq = yy + correction;

figure(2);
theme(gcf, "light");
clf(gcf);
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);

plot(xx, yy, 'k', "DisplayName", "Mean over each xy-slice");
hold on;
title("Mean intensity over slices in xy-plane")

% plot(xx, zz, 'r', "DisplayName", "second degree polynomial fit");
% plot(xx, qq, 'g', "DisplayName", "corrected mean");

axis tight
xlabel(gca, "z-position (pixel)")
ylabel(gca, "intensity");

filename = fullfile(outdir, "mean_over_height.png");
exportgraphics(gcf, filename, "Resolution", 300);

% Correction for full dataset
% [XX, YY, ZZ] = meshgrid(1:NX, 1:NY, 1:NZ);
% R = sqrt((XX - 253).^2 + (YY - 253).^2);
% zz = polyval(pp, ZZ);
% correction = -zz;

% data_corrected = data + correction;

zmin = 90;
zmax = 420;
data_sliced = data(:, :, zmin:zmax);
mask_sliced = mask(:, :, zmin:zmax);

data_sliced(mask_sliced == 0) = 0;

%% View phases
clear sl1 sl2 sl3
pl_data = data_sliced;

[NX, NY, NZ] = size(pl_data);

sl1_x_sliced = sl1_x;
sl2_y_sliced = sl2_y;
sl3_z_sliced = sl3_z - zmin + 1;
PlotSlices(figure(3), pl_data, sl1_x_sliced, sl2_y_sliced, sl3_z_sliced)

set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);

filename = fullfile(outdir, "data_sliced.png");
exportgraphics(gcf, filename, "Resolution", 300);

%% Manually finding peak widths
clear phase4 phase4_mask

phase1.min = 0.20;
phase1.max = 0.55;
phase1_mask = MaskPhase(data_sliced, phase1);

phase2.min = 0.55;
phase2.max = 0.78;
phase2_mask = MaskPhase(data_sliced, phase2);

phase3.min = 0.78;
phase3.max = 1.00;
phase3_mask = MaskPhase(data_sliced, phase3);

%% Histogram
figure(4);
theme(gcf, "light");
clf(gcf);
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);

histogram_data = data_sliced(:);

hh = histogram(histogram_data, 200, ...
    EdgeColor="none", ...
    FaceColor=[0.2 0.4 0.8]);

set(gca, "YScale", "log");
xlim([0, 1]);
hold on

phaseColors = lines(3);

xline(phase1.min, "--", "Phase 1", ...
    Color=phaseColors(1,:), LineWidth=1.5);

xline(phase1.max, "--", "Phase 1/2", ...
    Color=phaseColors(1,:), LineWidth=1.5);

xline(phase2.max, "--", "Phase 2/3", ...
    Color=phaseColors(2,:), LineWidth=1.5);

xlabel("Intensity");
ylabel("Count");
xticks(0:0.2:1);
yticks(10.^(0:2:8));
grid on

yl = ylim;

patch([phase1.min phase1.max phase1.max phase1.min], ...
      [yl(1) yl(1) yl(2) yl(2)], phaseColors(1,:), ...
      FaceAlpha=0.08, EdgeColor="none");

patch([phase2.min phase2.max phase2.max phase2.min], ...
      [yl(1) yl(1) yl(2) yl(2)], phaseColors(2,:), ...
      FaceAlpha=0.08, EdgeColor="none");

patch([phase3.min phase3.max phase3.max phase3.min], ...
      [yl(1) yl(1) yl(2) yl(2)], phaseColors(3,:), ...
      FaceAlpha=0.08, EdgeColor="none");

uistack(hh, "top")

filename = fullfile(outdir, "histogram_segmentation.png");
exportgraphics(gcf, filename, "Resolution", 300);

%% View individual phases
clear sl1 sl2 sl3
pl_data = phase1_mask;

PlotSlices(figure(5), pl_data, sl1_x_sliced, sl2_y_sliced, sl3_z_sliced);
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);

%% View phases
clear sl1 sl2 sl3
pl_data = data_sliced*0;
pl_data(phase1_mask == 1) = 1;
pl_data(phase2_mask == 1) = 2;
pl_data(phase3_mask == 1) = 3;

t = PlotSlices(figure(6), pl_data, sl1_x_sliced, sl2_y_sliced, sl3_z_sliced);
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);

nexttile(t, 1);
colormap(lines(4));
caxis([0 3]);

nexttile(t, 2);
colormap(lines(4));
caxis([0 3]);

nexttile(t, 3);
colormap(lines(4));
caxis([0 3]);

cb = colorbar("eastoutside");
cb.Ticks = 1:3;
cb.Label.String = "Phase";
cb.TickLabels = ["1", "2", "3"];

filename = fullfile(outdir, "segmentations.png");
exportgraphics(gcf, filename, "Resolution", 300);

%% 3D-visualization
phase1_clean = uint8(data_sliced);
phase1_clean(phase1_mask == 0) = 0;
phase1_clean(phase1_mask == 1) = 1;
phase1_clean = uint8(phase1_clean);

phase1_conn = bwconncomp(phase1_clean);
phase1_labels = labelmatrix(phase1_conn);

phase1_stats = regionprops3(phase1_labels, ...
    'Volume', 'VoxelList', 'EigenVectors', 'Centroid');
%% Plot big chunk
volumes = [phase1_stats.Volume];
[idx_chunk, ~] = find(max(volumes) == volumes, 1, 'first');

mask_chunk = phase1_labels * 0;
mask_chunk(phase1_labels == idx_chunk) = 1;
PlotSlices(figure(7), mask_chunk, sl1_x_sliced, sl2_y_sliced, sl3_z_sliced);
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);

filename = fullfile(outdir, "chunk_segmented.png");
exportgraphics(gcf, filename, "Resolution", 300);

%% Remove chunk and small pixels
vmax = 1e4;
vmin = 1e2;
[idxmax, v] = find(volumes > vmax);
[idxmin, v] = find(volumes < vmin);
idx_outside = [idxmax(:); idxmin(:)];

phase1_stats_clean = phase1_stats;
phase1_stats_clean(idx_outside, :) = [];

% Plot volumes
figure(8);
theme(gcf, "light");
clf(gcf);
histogram(phase1_stats_clean.Volume, 1e2);
yscale("log");

title("Filtered Grains")
xlabel("Volume [pixels]")
ylabel("Count");

axis tight
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);

filename = fullfile(outdir, "volumes_filtered.png");
exportgraphics(gcf, filename, "Resolution", 300);


%% Now run statistics on the phase
orientations = zeros(size(phase1_stats_clean, 1), 3);

nmax = size(phase1_stats_clean, 1);
for i = 1:nmax
    spherei = phase1_stats_clean(i, :);
    ee = spherei.EigenVectors{:};
    orientations(i, :) = ee(:, 1);
end

% Plot the eigenvectors
figure(9);
theme(gcf, "light");
clf(gcf);
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);


xComp = orientations(:,1);
yComp = orientations(:,2);
zComp = orientations(:,3);

edges = linspace(-1, 1, 40);

histogram(xComp, edges, Normalization="probability", ...
    DisplayStyle="stairs", LineWidth=1.5, ...
    EdgeColor=[0 0.4470 0.7410], DisplayName="x");
hold on
histogram(yComp, edges, Normalization="probability", ...
    DisplayStyle="stairs", LineWidth=1.5, ...
    EdgeColor=[0.8500 0.3250 0.0980], DisplayName="y");
histogram(zComp, edges, Normalization="probability", ...
    DisplayStyle="stairs", LineWidth=1.5, ...
    EdgeColor=[0.9290 0.6940 0.1250], DisplayName="z");

xlabel("Component value");
ylabel("Probability");
legend("Location","best");
title("Components of first eigenvector")
grid on

filename = fullfile(outdir, "histogram_eigenvector.png");
exportgraphics(gcf, filename, "Resolution", 300);

%% Make visualization of some of the extreme cases

[ihorz, ~] = find(abs(zComp) < 1e-2, 5, 'first');
[ivert, ~] = find(zComp > 0.99, 5, "first");



figure(10);
theme(gcf, "light");
clf(gcf);
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize*2]);

tiledlayout(2, 3, "TileSpacing", "tight", "Padding", "loose");

spherei = phase1_stats_clean(ivert(1), :);
PlotGrain(t, spherei);

spherei = phase1_stats_clean(ihorz(1), :);
PlotGrain(t, spherei);

filename = fullfile(outdir, "grains_comparison.png");
exportgraphics(gcf, filename, "Resolution", 300);

function PlotGrain(t, sphere)
voxels = sphere.VoxelList{1};
center = sphere.Centroid;
orientations = sphere.EigenVectors{:};
orientation = orientations(:, 1);

cube_opacity = 0.06;

linewidth = 2;
markersize = 5;
color = "r";

% ====================================================================
% xy
% ====================================================================
axcurr = nexttile;
plotVoxelCubes(axcurr, voxels, [0.2 0.4 0.8], cube_opacity);
view(axcurr, 2);
title(axcurr, "XY view")
hold(axcurr, "on")

dir = orientation(:) / norm(orientation);
span = max(max(voxels, [], 1) - min(voxels, [], 1));
p0 = center(:).' - 0.5 * span * dir.';
p1 = center(:).' + 0.5 * span * dir.';

plot3(axcurr, [p0(1) p1(1)], [p0(2) p1(2)], [p0(3) p1(3)], ...
    "Color", color, "LineStyle", "-", "LineWidth", linewidth);
plot3(axcurr, center(1), center(2), center(3), ...
    "Color", color, "Marker", ".", "MarkerSize", markersize);

daspect([1, 1, 1])
xticks([])
yticks([])
zticks([])
lims = [min(voxels, [], 1); max(voxels, [], 1)];
pad = 1;

xlim(axcurr, [lims(1,1)-pad, lims(2,1)+pad]);
ylim(axcurr, [lims(1,2)-pad, lims(2,2)+pad]);
zlim(axcurr, [lims(1,3)-pad, lims(2,3)+pad]);
axcurr.Color = "none";
axis(axcurr, "off");
box(axcurr, "off")

% ====================================================================
% yz
% ====================================================================

axcurr = nexttile;
plotVoxelCubes(axcurr, voxels, [0.2 0.4 0.8], cube_opacity);
view(axcurr, [90 0]);
title(axcurr, "YZ view")
hold(axcurr, "on")

dir = orientation(:) / norm(orientation);
span = max(max(voxels, [], 1) - min(voxels, [], 1));
p0 = center(:).' - 0.5 * span * dir.';
p1 = center(:).' + 0.5 * span * dir.';

plot3(axcurr, [p0(1) p1(1)], [p0(2) p1(2)], [p0(3) p1(3)], ...
    "Color", color, "LineStyle", "-", "LineWidth", linewidth);
plot3(axcurr, center(1), center(2), center(3), ...
    "Color", color, "Marker", ".", "MarkerSize", markersize);

daspect([1, 1, 1])
xticks([])
yticks([])
zticks([])
lims = [min(voxels, [], 1); max(voxels, [], 1)];

xlim(axcurr, [lims(1,1)-pad, lims(2,1)+pad]);
ylim(axcurr, [lims(1,2)-pad, lims(2,2)+pad]);
zlim(axcurr, [lims(1,3)-pad, lims(2,3)+pad]);
axcurr.Color = "none";
axis(axcurr, "vis3d");
axis(axcurr, "off")

% ====================================================================
% yz
% ====================================================================
axcurr = nexttile;
plotVoxelCubes(axcurr, voxels, [0.2 0.4 0.8], cube_opacity);
view(axcurr, [180 0]);
title(axcurr, "ZX view")
hold(axcurr, "on")

dir = orientation(:) / norm(orientation);
span = max(max(voxels, [], 1) - min(voxels, [], 1));
p0 = center(:).' - 0.5 * span * dir.';
p1 = center(:).' + 0.5 * span * dir.';

plot3(axcurr, [p0(1) p1(1)], [p0(2) p1(2)], [p0(3) p1(3)], ...
    "Color", color, "LineStyle", "-", "LineWidth", linewidth);
plot3(axcurr, center(1), center(2), center(3), ...
    "Color", color, "Marker", ".", "MarkerSize", markersize);

daspect([1, 1, 1])
xticks([])
yticks([])
zticks([])
lims = [min(voxels, [], 1); max(voxels, [], 1)];

xlim(axcurr, [lims(1,1)-pad, lims(2,1)+pad]);
ylim(axcurr, [lims(1,2)-pad, lims(2,2)+pad]);
zlim(axcurr, [lims(1,3)-pad, lims(2,3)+pad]);
axcurr.Color = "none";
axis(axcurr, "vis3d");
axis(axcurr, "off")
end