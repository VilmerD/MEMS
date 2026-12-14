function mask = MaskPhase(data, phase)
mask = uint8((data > phase.min) .* (data < phase.max));
end