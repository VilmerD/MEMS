function PlotGrain(t, sphere)
voxels = sphere.VoxelList{1};
center = sphere.Centroid;
orientations = sphere.EigenVectors{:};
orientation = orientations(:, 1);

cube_opacity = 0.06;

linewidth = 2;
markersize = 5;
color = "r";
pad = 1;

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
% xz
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

xlim(axcurr, [lims(1,1)-pad, lims(2,1)+pad]);
ylim(axcurr, [lims(1,2)-pad, lims(2,2)+pad]);
zlim(axcurr, [lims(1,3)-pad, lims(2,3)+pad]);
axcurr.Color = "none";
axis(axcurr, "off");
box(axcurr, "off")
end