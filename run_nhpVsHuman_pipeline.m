%% NHP vs Human Behavioural Pipeline
% Reproduces all NHP vs human learning curve figures and statistical comparisons.
%
% SETUP: Edit the three path variables below, then run this script (F5).
%
% OUTPUTS:
%   ResultsAll/bhvData_allSess.mat
%   ResultsAll/learningCurveResults_allSess.mat
%   ResultsAll/rankSumStats_allsessions.mat
%   ResultsAll/rankSumStats_sessionsLessThan40.mat
%   figuresDir/*.pdf and *.png (4 figures total)
%
% PIPELINE DAG: See pipeline_dag.png

% -------------------------------------------------------------------------
% USER CONFIGURATION — edit these three lines
% -------------------------------------------------------------------------
resultsAllDir = '/path/to/ResultsAll';                % folder with Buzz/ and Theo/
humanDataFile = '/path/to/input_human_bhv_data.mat';  % human learning trial data
figuresDir    = '/path/to/figures/output';             % where to save PDF and PNG
% -------------------------------------------------------------------------

pipelineDir = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(pipelineDir, 'helpers')));

%% Stage 1: Build behavioural data table (one row per .mat file)
% Applies inclusion criteria: nTrials>=30, blockCode in {2,3}, reversal exclusion.
% Saves: ResultsAll/bhvData_allSess.mat
bhvData = build_bhvData(resultsAllDir);

%% Stage 2: Compute Smith EM learning curves for all included rows
% Saves: ResultsAll/learningCurveResults_allSess.mat
lcResults = compute_lc_results(bhvData, resultsAllDir);

%% Stage 3: Heatmap — all learned sessions (non-NaN cback, block 2)
plot_lc_heatmap(lcResults, 'all');

%% Stage 4: Heatmap — sessions with learning trial <= 40 (block 2)
plot_lc_heatmap(lcResults, 'lt40');

%% Stage 5: NHP vs Human boxplot — all learned sessions
% Saves: ResultsAll/rankSumStats_allsessions.mat
compare_nhp_vs_human(lcResults, humanDataFile, 'all', resultsAllDir);

%% Stage 6: NHP vs Human boxplot — sessions with learning trial <= 40
% Saves: ResultsAll/rankSumStats_sessionsLessThan40.mat
compare_nhp_vs_human(lcResults, humanDataFile, 'lt40', resultsAllDir);

%% Stage 7: Save all figures as PDF + PNG
save_open_figures(figuresDir);

fprintf('\nPipeline complete. Figures saved to: %s\n', figuresDir);
