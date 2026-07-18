function lcResults = compute_lc_results(bhvData, resultsAllDir)
% compute_lc_results  Run Smith EM learning curve fitting on all included rows.
%
% INPUTS
%   bhvData       - table from build_bhvData (include column required)
%   resultsAllDir - path for saving output
%
% OUTPUT
%   lcResults - 8-column table, one row per included bhvData row
%               Columns: sess, blockCode, srcFile, pmid, p05, p95, cback, nTrials
%               Saves learningCurveResults_allSess.mat to resultsAllDir.

BackgroundProb = 0.5;
includedData   = bhvData(bhvData.include, :);

lcResults = table('Size', [0 8], ...
    'VariableTypes', {'string','double','string','cell','cell','cell','double','double'}, ...
    'VariableNames', {'sess','blockCode','srcFile','pmid','p05','p95','cback','nTrials'});

for rowIdx = 1:height(includedData)
    fprintf('Fitting row %d / %d (%s)...\n', rowIdx, height(includedData), ...
        includedData.srcFile(rowIdx));
    responses = includedData.outcome{rowIdx};
    [pmid, p05, p95, cback] = SmithLearningCurve_ALVR(responses, BackgroundProb);

    lcResults = [lcResults; table( ...
        includedData.sess(rowIdx), includedData.blockCode(rowIdx), ...
        includedData.srcFile(rowIdx), {pmid}, {p05}, {p95}, cback, ...
        includedData.nTrials(rowIdx), ...
        'VariableNames', {'sess','blockCode','srcFile','pmid','p05','p95','cback','nTrials'})];
end

save(fullfile(resultsAllDir, 'learningCurveResults_allSess.mat'), 'lcResults');
fprintf('Saved: %s\n', fullfile(resultsAllDir, 'learningCurveResults_allSess.mat'));
end
