%% Read data
clear;

close all;

imstart = 1;
imend = 505;

dataset = "Group2_DCI_tiffs";

for i = imstart:imend
    filename = fullfile("data", dataset, sprintf("Group2_DCI_%04i.tiff", i));
    data(:, :, i-imstart+1) = ReadTomographFile(filename);
end

%% Plot slices

pl_data = data;

sl1(:, :) = pl_data(100, :, :);
sl2(:, :) = pl_data(:, 150, :);
sl3(:, :) = pl_data(:, :, 250);

figure(1);

ax1 = subplot(1, 3, 1);
imagesc(sl1);
shading flat
daspect([1, 1, 1]);

ax2 = subplot(1, 3, 2);
imagesc(sl2);
shading flat
daspect([1, 1, 1]);

ax3 = subplot(1, 3, 3);
imagesc(sl3);
shading flat
daspect([1, 1, 1]);

%% Histogram
figure(2);
hh = histogram(data, 1000);
set(gca, "YScale", "log");

thresh_upper = 0.42;
thresh_lower = 0.31;

binCenters = (hh.BinEdges(2:end) + hh.BinEdges(1:end-1)) / 2;
counts = hh.Values;

% Use the histogram's existing bin centers and counts
x = binCenters(:);
y = counts(:);


%% Find peaks
% Smooth only for detection; retain original counts for fitting
ys = smoothdata(y, 'gaussian', 9);

% Detect local maxima in the displayed region
[pks, locs] = findpeaks(ys, x, ...
    'MinPeakProminence', 1e4, ...
    'MinPeakDistance', 0.1);

figure(2);
plot(x, y, '.')
hold on
plot(x, ys, 'k-')
plot(locs, pks, 'rv', 'MarkerFaceColor', 'r')
set(gca, 'YScale', 'log')

%% Fit data to gaussian
% Use the histogram's existing bin centers and counts
x = binCenters(:);
y = counts(:);

% Ignore empty bins for fitting
use = y > 0;
xFit = x(use);
yFit = y(use);

% Example: fit one Gaussian peak plus a constant background
ft = fittype(['b + ' ...
    'a1*exp(-((x-mu1)^2)/(2*sigma1^2)) + ' ...
    'a2*exp(-((x-mu2)^2)/(2*sigma2^2)) + ' ...
    'a3*exp(-((x-mu3)^2)/(2*sigma3^2))'], ...
    'independent', 'x', ...
    'coefficients', {'a1','mu1','sigma1','a2','mu2','sigma2','a3','mu3','sigma3','b'});

opts = fitoptions(ft);
opts.StartPoint = [...
    8e7, 0.70, 0.05, ...
    6e4, 0.37, 0.05, ...
    1e4, 0.50, 0.50, ...
    1e0];
opts.Lower = [...
    0, min(xFit), 0, ...
    0, min(xFit), 0, ...
    0, min(xFit), 0, ...
    0];

[curve, goodness] = fit(xFit, yFit, ft, opts);

figure(10);
clf;
plot(x, y, '.')
hold on
plot(xFit, curve(xFit), 'r-', 'LineWidth', 2)
set(gca, 'YScale', 'log')

%% Manually finding peak widths
phase1.min = 0.23;
phase1.max = 0.29;
phase1_mask = MaskPhase(data, phase1);

phase2.min = 0.32;
phase2.max = 0.42;
phase2_mask = MaskPhase(data, phase2);

phase3.min = 0.64;
phase3.max = 0.76;
phase3_mask = MaskPhase(data, phase3);

%% Binarize

bin = phase1_mask;
pl_data = phase1_mask;

sl1(:, :) = pl_data(100, :, :);
sl2(:, :) = pl_data(:, 150, :);
sl3(:, :) = pl_data(:, :, 250);

figure(4);

ax1 = subplot(1, 3, 1);
imagesc(sl1);
shading flat
daspect([1, 1, 1]);

ax2 = subplot(1, 3, 2);
imagesc(sl2);
shading flat
daspect([1, 1, 1]);

ax3 = subplot(1, 3, 3);
imagesc(sl3);
shading flat
daspect([1, 1, 1]);

%% Classify image
CC = bwconncomp(bin);
LL = labelmatrix(CC);

pl_data = LL;
sl1(:, :) = pl_data(100, :, :);
sl2(:, :) = pl_data(:, 150, :);
sl3(:, :) = pl_data(:, :, 250);

figure(5);

ax1 = subplot(1, 3, 1);
imagesc(sl1);
shading flat
daspect([1, 1, 1]);

ax2 = subplot(1, 3, 2);
imagesc(sl2);
shading flat
daspect([1, 1, 1]);

ax3 = subplot(1, 3, 3);
imagesc(sl3);
shading flat
daspect([1, 1, 1]);

%% Segment
data_min = 1e-3;
mask = single(data > data_min);

DD = bwdist(bin);

DD_masked = DD .* mask;
pl_data = DD_masked;
sl1(:, :) = pl_data(100, :, :);
sl2(:, :) = pl_data(:, 150, :);
sl3(:, :) = pl_data(:, :, 250);

figure(6);

ax1 = subplot(1, 3, 1);
imagesc(sl1);
shading flat
daspect([1, 1, 1]);

ax2 = subplot(1, 3, 2);
imagesc(sl2);
shading flat
daspect([1, 1, 1]);

ax3 = subplot(1, 3, 3);
imagesc(sl3);
shading flat
daspect([1, 1, 1]);

%% Watershed
L = watershed(DD_masked);

pl_data = L;
sl1(:, :) = pl_data(100, :, :);
sl2(:, :) = pl_data(:, 150, :);
sl3(:, :) = pl_data(:, :, 250);

figure(7);

ax1 = subplot(1, 3, 1);
imagesc(sl1);
shading flat
daspect([1, 1, 1]);

ax2 = subplot(1, 3, 2);
imagesc(sl2);
shading flat
daspect([1, 1, 1]);

ax3 = subplot(1, 3, 3);
imagesc(sl3);
shading flat
daspect([1, 1, 1]);