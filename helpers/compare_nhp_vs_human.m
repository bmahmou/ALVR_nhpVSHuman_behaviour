function stats = compare_nhp_vs_human(lcResults, humanDataFile, mode, resultsAllDir)
% compare_nhp_vs_human  Boxplot and rank-sum comparison of NHP vs human learning trials.
%
% INPUTS
%   lcResults      - table from compute_lc_results
%   humanDataFile  - full path to human .mat (must contain LearningTrials_ms.learningTrial)
%   mode           - 'all'  : all sessions with non-NaN cback, blockCode 2
%                    'lt40' : sessions where cback <= 40, blockCode 2
%   resultsAllDir  - path for saving stats .mat
%
% OUTPUT
%   stats - struct with fields:
%     p, stat                       — rank-sum p-value and test statistic
%     monk_ltrial, hmn_ltrial       — raw data vectors
%     monk_median, monk_iqr, monk_n — monkey descriptive stats
%     hmn_median,  hmn_iqr,  hmn_n  — human descriptive stats
%   Saves rankSumStats_{mode_label}.mat to resultsAllDir.

hmn_data   = load(humanDataFile);
hmn_ltrial = hmn_data.LearningTrials_ms.learningTrial(:);

switch mode
    case 'all'
        monkMask  = ~isnan(lcResults.cback) & lcResults.blockCode == 2;
        fileName  = 'allsessions';
        modeLabel = 'all sessions';
    case 'lt40'
        monkMask  = ~isnan(lcResults.cback) & lcResults.blockCode == 2 & lcResults.cback <= 40;
        fileName  = 'sessionsLessThan40';
        modeLabel = 'sessions with learning trial \leq 40';
    otherwise
        error('compare_nhp_vs_human: mode must be ''all'' or ''lt40'', got ''%s''', mode);
end

monk_ltrial_B = lcResults.cback(monkMask & startsWith(lcResults.sess, 'B'));
monk_ltrial_T = lcResults.cback(monkMask & startsWith(lcResults.sess, 'T'));
monk_ltrial   = [monk_ltrial_B(:); monk_ltrial_T(:)];

% Per-participant colours
monkColors = [
    0.00 0.83 0.83;   % Buzz — cyan
    0.85 0.00 0.85;   % Theo — magenta
];
humanPalette = [
    0.18 0.80 0.44; 0.98 0.60 0.06; 0.58 0.13 0.82; 0.93 0.17 0.22;
    0.85 0.72 0.08; 0.40 0.22 0.60; 0.95 0.45 0.13; 0.15 0.68 0.38;
    0.73 0.10 0.42; 0.13 0.55 0.90; 0.89 0.10 0.11; 0.55 0.80 0.25;
];
nHuman  = numel(hmn_ltrial);
hColors = humanPalette(mod((1:nHuman)-1, size(humanPalette,1))+1, :);
mColors = [repmat(monkColors(1,:), numel(monk_ltrial_B), 1);
           repmat(monkColors(2,:), numel(monk_ltrial_T), 1)];

gray = [0.55 0.55 0.55];
lw   = 2.5;

fig      = figure('Position', [100 100 450 550]);
fig.Name = sprintf('nhp_vs_human_%s', fileName);
hold on;

allData = [monk_ltrial; hmn_ltrial];
groups  = [ones(numel(monk_ltrial), 1); 2*ones(numel(hmn_ltrial), 1)];
boxplot(allData, groups, 'Positions', [1 2], 'Labels', {'Monkey','Human'}, ...
    'Symbol', '', 'Widths', 0.45);

set(findobj(gca,'Tag','Box'),                  'Color', gray, 'LineWidth', lw);
set(findobj(gca,'Tag','Median'),               'Color', 'k',  'LineWidth', 3.5);
set(findobj(gca,'Tag','Upper Whisker'),        'Color', gray, 'LineWidth', lw);
set(findobj(gca,'Tag','Lower Whisker'),        'Color', gray, 'LineWidth', lw);
set(findobj(gca,'Tag','Upper Adjacent Value'), 'Color', gray, 'LineWidth', lw);
set(findobj(gca,'Tag','Lower Adjacent Value'), 'Color', gray, 'LineWidth', lw);

swarmchart(ones(numel(monk_ltrial), 1), monk_ltrial, 120, mColors, 'filled', ...
    'XJitterWidth', 0.3, 'MarkerFaceAlpha', 0.7, 'MarkerEdgeAlpha', 0.7);
swarmchart(2*ones(nHuman, 1), hmn_ltrial, 120, hColors, 'filled', ...
    'XJitterWidth', 0.3, 'MarkerFaceAlpha', 0.7, 'MarkerEdgeAlpha', 0.7);

% Statistics
[p, ~, stat_struct] = ranksum(monk_ltrial, hmn_ltrial);
if     p < 0.001,  sigStr = '***';
elseif p < 0.01,   sigStr = '**';
elseif p < 0.05,   sigStr = '*';
else,               sigStr = 'ns';
end

yl     = ylim;
y_line = yl(2) + 0.08 * diff(yl);
y_drop = yl(2) + 0.02 * diff(yl);
plot([1 1 2 2], [y_drop y_line y_line y_drop], 'k-', 'LineWidth', 1.5);
text(1.5, y_line + 0.01 * diff(yl), sigStr, ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
    'FontSize', 24, 'FontWeight', 'bold', 'Color', 'k');
ylim([yl(1), y_line + 0.15 * diff(yl)]);

hold off;
set(gca, 'FontSize', 20, 'TickDir', 'out', 'XTick', [1 2], ...
    'XTickLabel', {'Monkey','Human'});
ylabel('Learning trial', 'FontSize', 20);
xlim([0.5 2.5]); box off;

% Build and save stats struct
stats.p           = p;
stats.stat        = stat_struct;
stats.monk_ltrial = monk_ltrial;
stats.hmn_ltrial  = hmn_ltrial;
stats.monk_median = median(monk_ltrial);
stats.monk_iqr    = iqr(monk_ltrial);
stats.monk_n      = numel(monk_ltrial);
stats.hmn_median  = median(hmn_ltrial);
stats.hmn_iqr     = iqr(hmn_ltrial);
stats.hmn_n       = numel(hmn_ltrial);

rankSumStats = stats;
save(fullfile(resultsAllDir, sprintf('rankSumStats_%s.mat', fileName)), 'rankSumStats');

fprintf('\n--- NHP vs Human (%s) ---\n', modeLabel);
fprintf('Monkey: n=%d, median=%.1f, IQR=%.1f\n', stats.monk_n, stats.monk_median, stats.monk_iqr);
fprintf('Human:  n=%d, median=%.1f, IQR=%.1f\n', stats.hmn_n, stats.hmn_median, stats.hmn_iqr);
fprintf('Wilcoxon rank-sum: p=%.4f (%s)\n', p, sigStr);
fprintf('Saved: %s\n', fullfile(resultsAllDir, sprintf('rankSumStats_%s.mat', fileName)));
end
