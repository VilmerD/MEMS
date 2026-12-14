%% Testing this covariance matrix thing
tt = -100:1:100;
[XX, YY, ZZ] = meshgrid(tt, tt, tt);

rx = 15;
ry = 45;
rz = 30;
ls_sph = 1 - (XX / rx).^2 - (YY / ry).^2 - (ZZ / rz).^2;

sph_label = ls_sph;
sph_label(sph_label >= 0) = 1;
sph_label(sph_label < 0) = 0;

% find connected components and label them
conncomp = bwconncomp(sph_label);
labels = labelmatrix(conncomp);

% Analyze data
sph_stats = regionprops3(labels, 'Volume', 'EigenVectors', 'Centroid', 'EigenValues', 'VoxelList');

% Get the eigenvalues
sph_stats.EigenVectors{1}
sph_stats.EigenValues{1}