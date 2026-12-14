% Example usage
function [maskedVolume, statsOut] = maskPhaseLabels(volumeIn, phase1_stats, labelIdx)
maskedVolume = volumeIn * 0;
statsOut = phase1_stats;

labelIdx = unique(labelIdx(:));
labelIdx = labelIdx(labelIdx >= 1 & labelIdx <= height(phase1_stats));

for i = 1:numel(labelIdx)
    voxels = phase1_stats.VoxelList{labelIdx(i)};
    linIdx = sub2ind(size(maskedVolume), voxels(:,1), voxels(:,2), voxels(:,3));
    maskedVolume(linIdx) = 1;
end

statsOut(labelIdx, :) = [];
end
% 
% labelsToMask = [3 7 12];
% [maskRemoved, phase1_stats_removed] = maskPhaseLabels(mask_chunk, phase1_stats, labelsToMask);