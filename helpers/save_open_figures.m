function save_open_figures(saveDir)
% save_open_figures  Save all open figures as PDF (vector) and PNG (300 dpi).
%
% INPUT
%   saveDir - output directory (created if it does not exist)
%
% Filenames are derived from figure.Name; unsafe characters stripped and
% spaces replaced with underscores. Unnamed figures use 'figure_<N>'.

if ~exist(saveDir, 'dir'), mkdir(saveDir); end

openFigs = findall(0, 'Type', 'figure');

for fi = 1:numel(openFigs)
    fig     = openFigs(fi);
    figName = fig.Name;
    if isempty(figName)
        figName = sprintf('figure_%d', fig.Number);
    end
    safeName = regexprep(figName, '[^\w ]', '');
    safeName = strtrim(strrep(safeName, ' ', '_'));

    pdfPath = fullfile(saveDir, [safeName '.pdf']);
    pngPath = fullfile(saveDir, [safeName '.png']);

    exportgraphics(fig, pdfPath, 'ContentType', 'vector');
    exportgraphics(fig, pngPath, 'Resolution', 300);
    fprintf('Saved: %s (.pdf + .png)\n', safeName);
end
end
