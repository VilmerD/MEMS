function mask = makeMask(line, dmax)
dl = line(3:end) - line(1:end-2);
mask = (abs(dl) > dmax) + (abs(dl) < 1e-12);
end