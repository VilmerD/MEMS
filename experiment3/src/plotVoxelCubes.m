function h = plotVoxelCubes(ax, voxels, faceColor, faceAlpha)
if nargin < 3 || isempty(faceColor)
    faceColor = [0.2 0.4 0.8];
end
if nargin < 4 || isempty(faceAlpha)
    faceAlpha = 0.8;
end

edgeColor = [0.1 0.1 0.1]*1;

baseVerts = [-0.5 -0.5 -0.5;
    0.5 -0.5 -0.5;
    0.5  0.5 -0.5;
    -0.5  0.5 -0.5;
    -0.5 -0.5  0.5;
    0.5 -0.5  0.5;
    0.5  0.5  0.5;
    -0.5  0.5  0.5];

baseFaces = [1 2 3 4;
    5 6 7 8;
    1 2 6 5;
    2 3 7 6;
    3 4 8 7;
    4 1 5 8];

nVox = size(voxels, 1);
verts = zeros(nVox * 8, 3);
faces = zeros(nVox * 6, 4);

for k = 1:nVox
    vIdx = (k - 1) * 8;
    fIdx = (k - 1) * 6;

    verts(vIdx + (1:8), :) = baseVerts + voxels(k, :);
    faces(fIdx + (1:6), :) = baseFaces + vIdx;
end

h = patch(ax, "Vertices", verts, "Faces", faces, ...
    "FaceColor", faceColor, ...
    "EdgeColor", edgeColor, ...
    "FaceAlpha", faceAlpha);
end