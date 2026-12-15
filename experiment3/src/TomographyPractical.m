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

% Define some parameters
pixel_size = 2.8075e-6;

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
clear data mask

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
pl_data = phase1_mask;

PlotSlices(figure(5), pl_data, sl1_x_sliced, sl2_y_sliced, sl3_z_sliced);
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);

%% View phases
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
cb.TickLabels = ["C", "Fe", "Mo"];

filename = fullfile(outdir, "segmentations.png");
exportgraphics(gcf, filename, "Resolution", 300);

%% Segment version 1
% phase1_clean = uint8(data_sliced);
% phase1_clean(phase1_mask == 0) = 0;
% phase1_clean(phase1_mask == 1) = 1;
% phase1_clean = uint8(phase1_clean);
% 
% phase1_conn = bwconncomp(phase1_clean);
% phase1_labels = labelmatrix(phase1_conn);
% 
% phase1_stats = regionprops3(phase1_labels, ...
%     'Volume', 'VoxelList', 'EigenVectors', 'Centroid');
% 
% clear phase1_clean phase1_conn

%% Plot big chunk
% volumes = [phase1_stats.Volume];
% [idx_chunk, ~] = find(max(volumes) == volumes, 1, 'first');
% 
% mask_chunk = phase1_labels * 0;
% mask_chunk(phase1_labels == idx_chunk) = 1;
% mask_chunk = uint8(mask_chunk);
% PlotSlices(figure(7), mask_chunk, sl1_x_sliced, sl2_y_sliced, sl3_z_sliced);
% set(gcf, "Units", "centimeters");
% set(gcf, "Position", [0, 0, figsize]);
% 
% filename = fullfile(outdir, "chunk_segmented.png");
% exportgraphics(gcf, filename, "Resolution", 300);
%% Segment version 2
phase1_clean = uint8(data_sliced);
phase1_clean(phase1_mask == 0) = 0;
phase1_clean(phase1_mask == 1) = 1;
phase1_clean = uint8(phase1_clean);

bin2 = bwareaopen(phase1_clean, 10);
dist1 = bwdist(1 - bin2);

dist2 = imhmax(dist1, 2);
peak = imregionalmax(dist2, 26);
marks = bwlabeln(peak, 26);

surf = imimposemin(-dist1, marks > 0, 26);
labels = watershed(surf, 26);

labels(bin2 == 0) = 0;

phase1_stats = regionprops3(labels, ...
    'Volume', 'VoxelList', 'EigenVectors', 'Centroid', 'EquivDiameter', 'PrincipalAxisLength');

%% Filter bad spheres
% Filter out high and low aspect ratio spheres
nmax = size(phase1_stats, 1);

conds = zeros(nmax, 1);
for i = 1:nmax
    spherev = phase1_stats(i, :);
    conds(i) = spherev.PrincipalAxisLength(1) / spherev.PrincipalAxisLength(3);
end

aspect_min = 2/3;
aspect_max = 1.0 / aspect_min;
mask_cond = (conds > aspect_max) + (conds < aspect_min);

% Filter by size and condition number
volumes = [phase1_stats.Volume];
vmax = 5e4;
vmin = 27;
[idxmax, v] = find(volumes > vmax);
[idxmin, v] = find(volumes < vmin);
idx_outside = [idxmax(:); idxmin(:)];
idx_outside = unique([idx_outside; find(mask_cond)]);

phase1_stats_clean = phase1_stats;
phase1_stats_clean(idx_outside, :) = [];
%% Plot volumes

volumes_clean = phase1_stats_clean.Volume * pixel_size^3 * 1e15;

figure(8);
theme(gcf, "light");
clf(gcf);
histogram(volumes_clean, 5e1, "EdgeAlpha", 0.8);
yscale("log");
ylim([0.5, 1e3]);
xscale("log");
xlim([0, 400]);
xticks([0, 10, 100, 300, 1500]);

title("Filtered Grains")
xlabel("Volume [fm${}^3$]", 'Interpreter', 'latex')
ylabel("Count");

set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);

filename = fullfile(outdir, "histogram_grains_volume.png");
exportgraphics(gcf, filename, "Resolution", 300);


%% Plot the first eigenvectors components
orientations = zeros(size(phase1_stats_clean, 1), 3);

nmax = size(phase1_stats_clean, 1);
for i = 1:nmax
    spherev = phase1_stats_clean(i, :);
    ee = spherev.EigenVectors{:};
    orientations(i, :) = ee(:, 1);
end

figure(9);
theme(gcf, "light");
clf(gcf);
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, 20, 6]);


xComp = orientations(:,1);
yComp = orientations(:,2);
zComp = orientations(:,3);

edges = linspace(-1, 1, 41);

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

filename = fullfile(outdir, "histogram_grains_eigenvectors.png");
exportgraphics(gcf, filename, "Resolution", 300);

%% Make visualization of some of the extreme cases

[ihorz, ~] = find(abs(zComp) < 1e-2, 1, 'first');
[ivert, ~] = find(zComp > 0.99, 1, "first");

figure(10);
theme(gcf, "light");
clf(gcf);
set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize*2]);

t = tiledlayout(2, 3, "TileSpacing", "tight", "Padding", "compact");

spherev = phase1_stats_clean(ivert(1), :);
PlotGrain(t, spherev);

sphereh = phase1_stats_clean(ihorz(1), :);
PlotGrain(t, sphereh);

filename = fullfile(outdir, "grains_comparison.png");
exportgraphics(gcf, filename, "Resolution", 300);


%% Make strain mapping in z-direction

% Mask out interesting grains
zmin = 0.80;
mask_zz = orientations(:, 3) > zmin;
grains_zz = phase1_stats_clean(mask_zz, :);

f_mean = @(x, y, z) (x .* y .* z).^(1.0/3.0);

% Compute strain based on principal axis lengths
princ =  grains_zz.PrincipalAxisLength(:, :);
length_z_curr = princ(:, 1);
length_z_init = f_mean(princ(:, 1), princ(:, 2), princ(:, 3));
strainZ = (length_z_curr - length_z_init) ./ length_z_init;

%% Histogram of strains
figure(12);
theme(gcf, "light");
clf(gcf);
histogram(strainZ*100, 30, "Normalization", "probability", ...
    "EdgeColor", "none", "FaceColor", [0.2 0.4 0.8]);
xlabel("$\epsilon_{zz}$ [\%]", 'interpreter', 'latex');
ylabel("Probability");
grid on;

set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);

filename = fullfile(outdir, "histogram_grains_strain.png");
exportgraphics(gcf, filename, "Resolution", 300);

%% Set strain in each grain equal to estimate
X_samp = [];
Y_samp = [];
Z_samp = [];
V_samp = [];

for k = 1:size(grains_zz, 1)
    graini = grains_zz(k, :);
    % vl = graini.VoxelList{:};
    % X_samp = [X_samp; vl(:, 1)];
    % Y_samp = [Y_samp; vl(:, 2)];
    % Z_samp = [Z_samp; vl(:, 3)];
    % V_samp = [V_samp; ones(size(vl, 1), 1) * strainZ(k)];
    c = graini.Centroid;
    X_samp = [X_samp; c(1)];
    Y_samp = [Y_samp; c(2)];
    Z_samp = [Z_samp; c(3)];
    V_samp = [V_samp; strainZ(k)];
end

strain_map = scatteredInterpolant(X_samp, Y_samp, Z_samp, V_samp, "linear", "linear");
%%
% Interpolate strain in grains to outside grains
[NX, NY, NZ] = size(bin2);
skip = 4;
xx = 1:skip:NX;
yy = 1:skip:NY;
zz = 1:skip:NZ;
sampleMask = mask_sliced(xx, yy, zz) ~= 0;
[Xq, Yq, Zq] = ndgrid(xx, yy, zz);

strains = zeros(size(Xq), "like", V_samp);
strains(sampleMask) = strain_map(Xq(sampleMask), Yq(sampleMask), Zq(sampleMask));


%% Functions

%% Make volume view of the chunk
close all;
% volumeViewer(mask_chunk);

%% Make volume view of the chunk
% Mask the big chunk and small chunks
% [bigVolume, bigStats] = maskPhaseLabels(phase1_labels, phase1_stats, idxmax);
% [smallVolume, smallStats] = maskPhaseLabels(phase1_labels, phase1_stats, idxmin);
% 
% fig = figure(11);
% theme(fig, "light");
% clf(fig);
% set(fig, "Units", "centimeters");
% set(fig, "Position", [0, 0, figsize]);
% 
% ax = axes(fig);
% hold(ax, "on");
% 
% fv = isosurface(bigVolume, 0.5);
% p = patch(ax, fv);
% p.FaceColor = [0.2 0.6 0.9];
% p.EdgeColor = "none";
% p.FaceAlpha = 1.0;
% 
% fv = isosurface(smallVolume, 0.5);
% p = patch(ax, fv);
% p.FaceColor = [0.9 0.6 0.6];
% p.EdgeColor = "none";
% p.FaceAlpha = 1.0;
% 
% % isonormals(bigVolume, p);
% 
% axis(ax, "equal");
% axis(ax, "tight");
% view(ax, 3);
% grid(ax, "on");
% xlabel(ax, "x");
% ylabel(ax, "y");
% zlabel(ax, "z");
% title(ax, "Outlier components");
% 
% camlight(ax, "headlight");
% lighting(ax, "gouraud");
% 
% applyStructToHandle(ax, objectConfig);
% applyStructToHandle(fig, sceneConfig);


%% Save file
% filename = fullfile(outdir, "chunk_3d_2.png");
% exportgraphics(fig, filename, "Resolution", 300);
% 
% filename = fullfile(outdir, "chunk_3d_2.pdf");
% exportgraphics(fig, filename, "ContentType", "vector");

%% Read and plot attenuation data
T = readtable("data/attenuation.csv");

vars = T.Properties.VariableNames;

fig = figure(12);
theme(fig, "light");
ax = axes(fig);
clf;
hold on;
grid on;

mask_xx = vars == "energy_keV";
mask_yy = vars == "mu_over_rho_cm2_per_g";

mats = unique(T.material);
for k = 1:numel(mats)
    mat = mats{k};
    mask = T.material == string(mat);
    x = T(mask, :);
    xx = x{:, mask_xx};
    yy = x{:, mask_yy};
    plot(xx, yy, "DisplayName", mat);
end

xlim([0, 100]);
xlabel("Energy [$keV$]", "interpreter", "latex")

yscale("log");
axis tight
ylabel("Attenuation $\frac{\mu}{\rho}\, \left[cm^2/g\right]$", "interpreter", "latex");

legend("Location", "best");

title("Attenuation data from NIST");

set(gcf, "Units", "centimeters");
set(gcf, "Position", [0, 0, figsize]);
filename = fullfile(outdir, "attenuation_data.png");
exportgraphics(gcf, filename, "Resolution", 300);
