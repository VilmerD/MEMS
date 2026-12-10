%% Compare exx strain field for frame 24
frameToPlot = 24;
paramNames = ["parametersC", "parametersD", "parametersE", "parametersF"];
outform = "int_img";   % change to "none" if you want the non-subpixel results

nclusters = 2;

results = cell(numel(paramNames), numel(skipVals));
dataAll = [];

for k = 1:numel(paramNames)
    for j = 1:numel(skipVals)
        s = skipVals(j);
        filename_base = sprintf("interpolate_image_skip%i_frame%i.mat", s, 24)
        file = fullfile("data", paramNames(k), filename_base);
        S = load(file, "data", "DICParams", "subpixel", "window");
    
        mask = MaskDIC(S.data, nclusters);
    
        S.data.exx(mask) = NaN;
        S.data.eyy(mask) = NaN;
        results{k, j} = S;
    
        dataAll = [dataAll; S.data.eyy(:)];
    end
end

% clim = [min(exxAll, [], "omitnan"), max(exxAll, [], "omitnan")];
clim = [-2e-2, 2e-2];

fig = figure("Color", "w");
theme(fig, "light");
tiledlayout(numel(paramNames), numel(skipVals), ...
    "TileSpacing", "none", "Padding", "compact")

for k = 1:numel(paramNames)
    for j = 1:numel(skipVals)
        nexttile
        imagesc(results{k, j}.data.exx)

        axis image tight
        set(gca, "YDir", "normal", "XTick", [], "YTick", [])
        colormap("parula")
        caxis(clim)

        p = results{k, j}.DICParams;

        if k == 1
            title(sprintf("skip = %d", p.skip), "Interpreter", "none")
        end

        if j == 1
            yl = ylabel(sprintf("W = %d", 2*p.LS + 1), "Rotation", 90, ...
                "HorizontalAlignment", "right", ...
                "VerticalAlignment", "middle")
            yl.Position(1) = -5.5;   % move label further left
        end
    end
end

cb = colorbar;
cb.Layout.Tile = "east";
cb.Ticks = [-2, -1, 0, 1, 2]*1e-2;
cb.TickLabels = {'-2%','-1%','0','1%','2%'};
cb.Label.String = "$\Delta \epsilon_{yy}$";
cb.Label.Interpreter = "latex";
cb.Label.FontSize = 14;

fig.Units = "centimeters";
fig.Position(3:4) = [18, 18];
sgtitle("Incremental strain at frame B", ...
    'Interpreter', 'latex', ...
    'FontSize', 16);
exportgraphics(gcf, "results/parameter_comparison.png", "Resolution", 300);

