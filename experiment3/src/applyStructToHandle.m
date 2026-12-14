function applyStructToHandle(h, s)
if ~isstruct(s) || isempty(s)
    return
end

fields = fieldnames(s);
for i = 1:numel(fields)
    name = fields{i};
    if isprop(h, name)
        try
            h.(name) = s.(name);
        catch
            % Skip read-only or incompatible properties
        end
    end
end
end