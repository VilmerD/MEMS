function normalized = NormalizeWAXS(row)
A = (row.scattering_image / row.scattering_diod_value);
B = (row.background_image / row.background_diod_value);
normalized = A - B; 
end