function [line, I_line] = AzimuthalAverage(Image, cx, cy, phi, dphi, N)
pp = linspace(0, dphi, N+1);

[line, I_line] = InterpolateLine(Image, cx, cy, phi);

I_lines = zeros(2 * N + 1, numel(I_line));
I_lines(1, :) = I_line;
for i = 1:N
    dp = pp(i + 1);
    [~, I_line_incr] = InterpolateLine(Image, cx, cy, phi + dp);
    I_line(2 * i, :) = I_line_incr;

    [~, I_line_incr] = InterpolateLine(Image, cx, cy, phi - dp);
    I_line = I_line + I_line_incr;
    I_line(2 * i + 1, :) = I_line_incr;
end
I_line = mean(I_lines, 1, 'omitnan');
end

function [rr, I_line] = InterpolateLine(Image, cx, cy, phi)
% Get sizes etc
[NY, NX] = size(Image);

xmax = max(cx, NX-cx);
ymax = max(cy, NY-cy);
N = floor(norm([xmax, ymax]));

rr = 0:N;

% Coordinates
x = rr * cos(phi) + cx;
y = rr * sin(phi) + cy;

% Interpolate
xx = 1:NX; yy = 1:NY;
[XX, YY] = meshgrid(xx, yy);
I_line = interp2(XX, YY, Image, x, y);
end