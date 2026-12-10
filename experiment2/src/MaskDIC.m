function mask = MaskDIC(S, nclusters)
size_img = size(S.exx);

[id, ~] = kmeans([S.loss(:)], nclusters);

ID = reshape(id, size_img);

rvoid = round(size_img(1)/2);
cvoid = 1;

% We know that the middle of column 1 is just void so use
% it as reference
mask = (ID == ID(rvoid, cvoid));
end