function plot_lc_heatmap(lcResults, mode)
% plot_lc_heatmap  Block 2 learning curve heatmap sorted by learning trial.
%
% INPUTS
%   lcResults - table from compute_lc_results
%   mode      - 'all'  : all sessions with non-NaN cback (no upper cap)
%               'lt40' : sessions where cback <= 40

switch mode
    case 'all'
        plotMask = lcResults.blockCode == 2 & ~isnan(lcResults.cback);
        modeLabel = 'all learned sessions';
    case 'lt40'
        plotMask = lcResults.blockCode == 2 & ~isnan(lcResults.cback) & lcResults.cback <= 40;
        modeLabel = 'learning trial \leq 40';
    otherwise
        error('plot_lc_heatmap: mode must be ''all'' or ''lt40'', got ''%s''', mode);
end

plotData      = lcResults(plotMask, :);
plotData.monk = extractBefore(plotData.sess, 2);

monks       = ["B", "T"];
fontSizeFig = 20;

fig      = figure('Position', [100 100 850 350]);
fig.Name = sprintf('block2_heatmap_%s', mode);
tlo      = tiledlayout(1, 2, 'TileSpacing', 'compact', 'Padding', 'tight');
title(tlo, sprintf('Block 2 learning curves sorted by learning trial (%s)', modeLabel), ...
    'FontSize', fontSizeFig);

for mi = 1:length(monks)

    monkMask = strcmp(plotData.monk, monks(mi));
    mData    = plotData(monkMask, :);
    if isempty(mData), continue; end

    [~, sortIdx] = sort(mData.cback);
    mData = mData(sortIdx, :);

    n_sess    = height(mData);
    if strcmp(mode, 'lt40')
        maxTrials = 40;
    else
        maxTrials = max(mData.nTrials);
    end

    probMat = NaN(n_sess, maxTrials);
    for ri = 1:n_sess
        pmid_vec = mData.pmid{ri}(1:end-1);
        n = min(numel(pmid_vec), maxTrials);
        probMat(ri, 1:n) = pmid_vec(1:n);
    end

    ax_h         = nexttile;
    ih           = imagesc(1:maxTrials, 1:n_sess, probMat);
    ih.AlphaData = ~isnan(probMat);
    colormap(ax_h, jet);
    caxis([0.4 1]);

    hold on;
    xline(40, '-w', 'LineWidth', 3);
    for ri = 1:n_sess
        scatter(mData.cback(ri), ri, 250, 'k', 'v', 'filled');
    end
    hold off;

    set(ax_h, 'Color', 'w', 'YDir', 'normal', 'TickDir', 'out', ...
        'FontSize', fontSizeFig, 'Layer', 'top');
    drawnow;
    ax_h.YAxis.Axle.Visible = 'off';
    ax_h.YAxis.TickLength   = [0 0];

    xlabel('Trial', 'FontSize', fontSizeFig);
    title("Subject " + monks(mi), 'FontSize', fontSizeFig);
    if strcmp(mode, 'lt40')
        xticks(0:10:maxTrials);
    else
        xticks(0:50:maxTrials);
    end
    xlim([0 maxTrials]);
    yticks(2:2:n_sess);
    box off;

    if mi == 1
        ylabel('Sessions (sorted by learning trial)', 'FontSize', fontSizeFig);
    end
end

cb                = colorbar;
cb.Layout.Tile    = 'east';
cb.Label.String   = 'Probability of a correct response';
cb.FontSize       = fontSizeFig;
cb.Label.FontSize = fontSizeFig;
caxis([0.4 1]);
end
