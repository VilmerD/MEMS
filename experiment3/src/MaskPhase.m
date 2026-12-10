function mask = MaskPhase(data, phase)
mask = (data > phase.min) .* (data < phase.max);
end