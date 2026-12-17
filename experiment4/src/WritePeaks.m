function WritePeaks(outdir, tableA, name)
filename = sprintf("%s.txt", name);
fid = fopen(fullfile(outdir, filename), "w");

% Header
% fprintf(fid, "\\begin{tabular}{l|ccc|ccc}\n");
fprintf(fid, "\\begin{tabular}{l|ccc}\n");
fprintf(fid, "\\hline\n");

% Row
fprintf(fid, "Step & ");
fprintf(fid, "$q_{peak}$ & $I_{peak}$ & $W$ ");

% Row
% fprintf(fid, "& ");
% fprintf(fid, "$q_{peak}$ & $I_{peak}$ & $W$ ");

fprintf(fid, "\\\\\n");
fprintf(fid, "\\hline\n");

for i = 1:6
    fprintf(fid, "%i &", i);
    fprintf(fid, PrintRow(tableA(i)));
    % fprintf(fid, "&");
    % fprintf(fid, PrintRow(tableB(i)));
    fprintf(fid, "\\\\\n");
end

% Footer
fprintf(fid, "\\hline\n");
fprintf(fid, "\\end{tabular}\n");

fclose(fid);
end

function row = PrintRow(table)
row = sprintf("%.3g & %.3g & %.3g", table.q, table.H, table.W);
end