function data = TrackRegion(Images, r, c, motifW, searchW, subpixel, pixel)

% Create output
d = zeros(numel(Images)-1, 2);
loss = zeros(numel(Images)-1, 1);

% Extract stencil of surrounding points
Motif = ExtractWindow(ReadDICFile(Images{1}, 0), r, c, motifW);

for k = 2:numel(Images)
    CurrImage = ReadDICFile(Images{k}, 0);

    % Extract searching window
    if (k == 2)
        dr0 = 0;
        dc0 = 0;
    else
        dc0 = round(d(k-2, 1));
        dr0 = round(d(k-2, 2));
    end

    r0 = r + dr0;
    c0 = c + dc0;
    Search = ExtractWindow(CurrImage, r0, c0, searchW);
    
    % Find best fit using normalized cross-correlation
    if (subpixel.mode == "none")
        params = CCS(Motif, Search);
    elseif (subpixel.mode == "interpolate_loss")
        params = LossInterpolatedCCS(Motif, Search);
    elseif (subpixel.mode == "interpolate_image")
        q0 = [0, 0];
        [params, q0] = ImageInterpolatedCCS(Motif, Search, subpixel, q0);
    else
        error("Invalid subpixel mode %s\n", subpixel)
    end

    d(k-1, 1) = params.dc + dc0;
    d(k-1, 2) = params.dr + dr0;
    loss(k-1) = params.loss;

    % fprintf("dc = %6f dr = %6f\n", d(k-1, 1), d(k-1, 2));
end

data.d = d .* [pixel.w, pixel.h];
data.loss = loss;

end


function G = ExtractWindow(Image, r, c, W)
G = Image(r + (-W:W), c + (-W:W));
end