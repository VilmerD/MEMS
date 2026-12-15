function [t] = PlotSlices(fig, pl_data, sl1_x, sl2_y, sl3_z, clims)
if (nargin < 6)
    clims = [0, 1];
end

% Get sizes
[NX, NY, NZ] = size(pl_data);

% Get slices
sl1(:, :) = pl_data(sl1_x, :, :);
sl1 = sl1';
sl2(:, :) = pl_data(:, sl2_y, :);
sl2 = sl2';
sl3(:, :) = pl_data(:, :, sl3_z);
sl3 = sl3';

clf(fig);
theme(fig, "light");
t = tiledlayout(1, 3, ...
    'Padding', 'tight', ...
    'TileSpacing', 'compact');

nexttile(t, 1);
imagesc(sl1);
shading flat
daspect([1, 1, 1]);
xticks({});
yticks({});
title(sprintf("(%i,:,:)", sl1_x));
clim(clims);
hold("on");
plot([sl2_y, sl2_y], [1, NZ], 'k--');
plot([1, NY], [sl3_z, sl3_z], 'k--');
xlabel("y");
ylabel("z")

nexttile(t, 2);
imagesc(sl2);
shading flat
daspect([1, 1, 1]);
xticks({});
yticks({});
title(sprintf("(:,%i,:)", sl2_y));
clim(clims);
hold("on");
plot([sl1_x, sl1_x], [1, NZ], 'k--');
plot([1, NY], [sl3_z, sl3_z], 'k--');
xlabel("x");
ylabel("z")

nexttile(t, 3);
imagesc(sl3);
shading flat
daspect([1, 1, 1]);
xticks({});
yticks({});
title(sprintf("(:,:,%i)", sl3_z));
clim(clims);
hold("on");
plot([sl1_x, sl1_x], [1, NY], 'k--');
plot([1, NX], [sl2_y, sl2_y], 'k--');
xlabel("x");
ylabel("y")

end