function plot_session_lc(lcResults, bhvData)
% plot_session_lc  Plot per-session learning curves with CI ribbons and outcome ticks.
%
% INPUTS
%   lcResults - table from compute_lc_results
%   bhvData   - table from build_bhvData (provides outcome and trl_ctx for tick marks)

clrmap      = get_alvr_clrs('first block', 'novel 1 block', 'novel 2 block', 'last block');
blockTitles = ["Fixed Start", "Novel 1", "Novel 2", "Fixed End"];
tickColors  = get_alvr_clrs('steel context', 'wood context', 'rgb');
gap          = 0.02;
left_margin  = 0.07;
right_margin = 0.02;
y_limits       = [0.2 1.08];
learningTrialY = 1.055;
chancePerf     = 0.5;
outcomeTickPos = [0.23 1.030];

unq_sess = unique(lcResults.sess, 'stable');

for sessIdx = 1:length(unq_sess)

    sessMask = strcmp(lcResults.sess, unq_sess(sessIdx));
    sessLC   = lcResults(sessMask, :);
    n_blocks = height(sessLC);

    trl_counts     = sessLC.nTrials';
    learningTrials = sessLC.cback';

    allBlocks = cell(1, n_blocks);
    hitOrMiss = cell(1, n_blocks);
    trlCtx    = cell(1, n_blocks);
    ax        = gobjects(1, n_blocks);

    for blk = 1:n_blocks
        bhvRow         = bhvData(strcmp(bhvData.srcFile, sessLC.srcFile(blk)), :);
        allBlocks{blk} = {sessLC.pmid{blk}(1:end-1); sessLC.p05{blk}(1:end-1); sessLC.p95{blk}(1:end-1)};
        hitOrMiss{blk} = bhvRow.outcome{1};
        trlCtx{blk}    = bhvRow.trl_ctx{1};
    end

    segments        = arrayfun(@(x) 1:x, trl_counts, "UniformOutput", false);
    total_gap_space = gap .* (n_blocks - 1);
    available_width = 1 - left_margin - right_margin - total_gap_space;
    widths          = (trl_counts ./ sum(trl_counts)) .* available_width;
    offsets         = cumsum([left_margin, widths(1:end-1) + gap]);

    figHdl      = figure('Position', [100 100 1200 600]);
    figHdl.Name = unq_sess(sessIdx);
    sgtitle(unq_sess(sessIdx) + " (novel blocks)");

    for ii = 1:n_blocks

        learningCurve   = allBlocks{ii};
        outcomeTickData = outcomeTickPos(hitOrMiss{ii} + 1);
        isWood          = (trlCtx{ii} == "Wood") + 1;

        xAxisTicks = 0:50:trl_counts(ii); xAxisTicks(1) = 1;
        blockCode  = sessLC.blockCode(ii);
        plot_clr   = clrmap(blockCode);

        ax(ii) = axes('Position', [offsets(ii), 0.35, widths(ii), 0.3]);
        hold(ax(ii), 'on');

        if ~isnan(learningTrials(ii)) && learningTrials(ii) > 0
            plot([learningTrials(ii) learningTrials(ii)], [y_limits(1) 1], '--', ...
                'Color', [0.5 0.5 0.5], 'LineWidth', 2.5);
        end

        plot(segments{ii}, learningCurve{1}, '-', 'Color', plot_clr, 'LineWidth', 2);
        fill([segments{ii}, fliplr(segments{ii})], ...
             [learningCurve{2}, fliplr(learningCurve{3})], 'w', ...
             'FaceColor', plot_clr, 'FaceAlpha', 0.3, 'EdgeColor', 'none');
        scatter(segments{ii}, outcomeTickData, 60, tickColors(isWood, :), 'Marker', '.');

        if ~isnan(learningTrials(ii)) && learningTrials(ii) > 0
            scatter(learningTrials(ii), learningTrialY, 120, [0.35 0.35 0.35], 'v', 'filled');
        end

        ax(ii).Title.String  = blockTitles(blockCode);
        ax(ii).XLabel.String = 'Trial number';
        ax(ii).XAxis.TickValues = xAxisTicks;
        ylim(y_limits); xlim([0 trl_counts(ii)]);
        set(ax(ii), 'TickDir', 'out'); box off;

        if ii ~= 1
            set(ax(ii), 'YTickLabel', []);
            ax(ii).YAxis.Visible = 'off';
        else
            ylabel('Probability of Correct Response');
        end

        yline(chancePerf, 'LineWidth', 1, 'LineStyle', '--', 'Color', [0.5 0.5 0.5]);
        hold(ax(ii), 'off');
    end
    set(ax, 'FontSize', 20);
end
end
