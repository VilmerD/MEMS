function data = FitGauss(q, img)
qmin = 0.7e10;
qmax = 1.8e10;
mask = (q > qmin).*(q < qmax);
mask = mask == 1;

x = q(mask) * 1e-10;     % or qb * 1e-10
y = img(mask) * 1e3;     % intensity

% pick a window around the peak
idx = isfinite(x) & isfinite(y);
x = x(idx);
y = y(idx);

f = fit(x(:), y(:), "gauss1");

data.q = f.b1;
data.H = f.a1;
data.W = f.c1;
end
