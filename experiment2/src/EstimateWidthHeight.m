%% Plot the width?
%% Get measurements
% Measurements are in mm and seconds
clearvars;

%% Get Files
resize = 0;
GetDICFileInfo;

Img0_tiff = Tiff(filenames{1}, 'r');
img0 = im2double(read(Img0_tiff));

% Shave off obvious outside
N = 500;
img0 = img0(N:end-N, N:end-N);

%% Filter image for edges
gx = conv2([1; 2; 1], conv2([-1, 0, 1], img0));
gy = conv2([1, 2, 1], conv2([-1; 0; 1], img0));
gg = sqrt(gx.*gx + gy.*gy);

[id, c] = kmeans(gg(:), 2);
id = reshape(id, size(gx));

id = id(3:end-3, 3:end-3);
img0 = img0(3:end-3, 3:end-3);

%% Find the first and last for each row to find thickness
id_outside = id(round(size(id, 1)/2), 1);

tt = zeros(size(id, 1), 1);
for row = 1:size(id, 1)
    cfirst = find(id(row, :) ~= id_outside, 1, "first");
    clast = find(id(row, :) ~= id_outside, 1, "last");

    if (isempty(cfirst) || isempty(clast))
        pix_thick = 0;
    else
        pix_thick = clast - cfirst;
    end

    tt(row) = pix_thick;
end

hh = zeros(size(id, 2), 1);
for col = 1:size(id, 2)
    rfirst = find(id(:, col) ~= id_outside, 1, "first");
    rlast = find(id(:, col) ~= id_outside, 1, "last");

    if (isempty(rfirst) || isempty(rlast))
        width = 0;
    else
        width = rlast - rfirst;
    end

    hh(col) = width;
end


%% Find thickness by searching for min value in regions
rowmin = 1750;
rowmax = 2000;
[pix_thick, r] = min(tt(rowmin:rowmax));
rmid = r + rowmin;

cmin = 2000;
cmax = 4000;
pix_height = median(hh(cmin:cmax));

%% Plot result
figure();
fig = gcf;
theme(fig, "light");
fig.Units = "centimeters";
fig.Position(3:4) = [10, 10];

t = tiledlayout(2, 2, ...
    'Padding', 'tight', ...
    'TileSpacing', 'none');

axImg = nexttile(t, 3);
imagesc(axImg, id);
axis("tight")
xticks(1000:1000:5000);
xticks([]);
yticks(1000:1000:5000);
yticks([]);

% Fixing color map and color bar
colormap(axImg, [0.2 0.2 0.2; 0.9 0.7 0.1]);
clim(axImg, [0.5 2.5]);

cb = colorbar(axImg, "southoutside");
cb.Ticks = [1 2];
cb.TickLabels = ["outside", "inside"];
cb.Label.String = "class";
cb.TickLength = 0;

nexttile(t, 4);
plot(tt, size(id, 1):-1:1);
axis("tight")
xlabel("thickness");
mxticks = [1000*(1:5), pix_thick];
xticks(sort(mxticks));
yticks([]);
hold on
plot([pix_thick, pix_thick], [1, size(id, 1)], 'r');

nexttile(t, 1);
plot(1:size(id, 2), hh);
axis("tight")
ylabel("height");
myticks = [1000:1000:5000, pix_height];
yticks(sort(myticks));
xticks([]);
hold on
plot([1, size(id, 2)], [pix_height, pix_height], 'r');


exportgraphics(fig, "results/pixel_measurements.png");

%% Save results
% Measurements are in mm and seconds
L1 = 80.6;
L2 = 10.0;
W1 = 25.5;
W2 = 9.7;
t = 3.1;

height_after = 48.0;
total_displacement = 7.25;
height_before = height_after - total_displacement;

displacement_rate = 2; % mm / minute

%% Compute the relationship between pixel and length by using measured distances
pix_h = pix_height;
pixel.h = height_before * 1e-3 / pix_h;

pix_w = pix_thick;
pixel.w = W2 * 1e-3 / pix_w;

save("data/pixel_info.mat", "pixel");