function bhvData = build_bhvData(resultsAllDir)
% build_bhvData  Build long-format behavioural data table, one row per .mat file.
%
% INPUT
%   resultsAllDir - path to ResultsAll folder (contains Buzz/ and Theo/ subfolders)
%
% OUTPUT
%   bhvData - 16-column table saved to resultsAllDir/bhvData_allSess.mat
%
% INCLUSION CRITERIA (stored in bhvData.include; rows kept but flagged false):
%   1. nTrials >= 30
%   2. blockCode in {2, 3}  (Novel 1 / Novel 2 only)
%   3. NOT (flagReversal == true AND blockCode ~= 2)

monk = ["Buzz" "Theo"];

bhvData = table('Size', [0 16], ...
    'VariableTypes', {'string','string','string','string','double','double', ...
                      'double','double','double','string','string', ...
                      'cell','cell','cell','logical','logical'}, ...
    'VariableNames', {'sess','monk','date','srcFile','blockCode','fileOrder', ...
                      'startTime','endTime','nTrials','WoodColor','SteelColor', ...
                      'outcome','trl_ctx','trl_color','flagReversal','include'});

for monkCount = 1:length(monk)

    currMonk     = monk(monkCount);
    bhvFiles_exp = fullfile(resultsAllDir, currMonk, '**', 'BehavData', '*.mat');
    bhvFiles     = dir(bhvFiles_exp);
    allFileNames = string({bhvFiles.name});
    fileDates    = extract(allFileNames, digitsPattern(8));
    unq_dates    = unique(fileDates);

    for sessCount = 1:length(unq_dates)

        sessDate  = unq_dates(sessCount);
        sessId    = join([currMonk{:}(1), sessDate], "");
        sessIdx   = find(fileDates == sessDate);
        sessFiles = bhvFiles(sessIdx);
        sessRows  = table();

        for fi = 1:length(sessFiles)

            fileName = string(sessFiles(fi).name);
            filePath = fullfile(sessFiles(fi).folder, fileName);
            fileData = load(filePath);

            if ~isfield(fileData, 'taskStruct')
                warning('taskStruct not found in %s — skipping', fileName);
                continue
            end

            blockCode = get_ALVR_blockCode(fileName);

            trl_flds    = fieldnames(fileData.taskStruct.Trials);
            trl_order   = sort_trl_IDs(trl_flds);
            allTrials   = cellfun(@(x) fileData.taskStruct.Trials.(x), trl_flds(trl_order));
            validMask   = ismember({allTrials.OutcomeWord}, {'Correct','Incorrect'});
            validTrials = allTrials(validMask);

            if isempty(validTrials), continue; end

            startTime = validTrials(1).SOT_Time;
            endTime   = validTrials(end).SOT_Time;

            blockInfo  = fileData.taskStruct.BlockInfo;
            biFlds     = fieldnames(blockInfo);
            woodColor  = ""; steelColor = "";

            if any(contains(biFlds, 'WoodColors'))
                woodColor  = join(string(blockInfo.WoodColors), "");
            end
            if any(contains(biFlds, 'SteelColors'))
                steelColor = join(string(blockInfo.SteelColors), "");
            end
            if woodColor == "" && steelColor == "" && any(contains(biFlds, 'SwanColors'))
                steelColor = join(string(blockInfo.SwanColors), "");
                woodColor  = join(string(fliplr(blockInfo.SwanColors)), "");
            end

            newRow = table( ...
                sessId, currMonk, sessDate, fileName, double(blockCode), 0, ...
                startTime, endTime, numel(validTrials), woodColor, steelColor, ...
                {ismember({validTrials.OutcomeWord}, 'Correct')}, ...
                {string({validTrials.Context})}, ...
                {string({validTrials.OutcomeColor})}, ...
                false, true, ...
                'VariableNames', {'sess','monk','date','srcFile','blockCode','fileOrder', ...
                                  'startTime','endTime','nTrials','WoodColor','SteelColor', ...
                                  'outcome','trl_ctx','trl_color','flagReversal','include'});

            sessRows = [sessRows; newRow];
        end

        if isempty(sessRows), continue; end

        [~, tOrd]        = sort(sessRows.startTime);
        sessRows         = sessRows(tOrd, :);
        sessRows.fileOrder = (1:height(sessRows))';
        bhvData          = [bhvData; sessRows];
    end
end

% Auto-flag reversals: same sess+blockCode, different WoodColor or SteelColor
unq_sess = unique(bhvData.sess);
for si = 1:length(unq_sess)
    for bc = 1:4
        mask = strcmp(bhvData.sess, unq_sess(si)) & bhvData.blockCode == bc;
        if sum(mask) < 2, continue; end
        grp = bhvData(mask, :);
        if numel(unique(grp.WoodColor)) > 1 || numel(unique(grp.SteelColor)) > 1
            bhvData.flagReversal(mask) = true;
        end
    end
end

% Apply inclusion criteria
bhvData.include(bhvData.nTrials < 30)                          = false;
bhvData.include(~ismember(bhvData.blockCode, [2 3]))           = false;
bhvData.include(bhvData.flagReversal & bhvData.blockCode ~= 2) = false;

fprintf('Rows included: %d / %d\n', sum(bhvData.include), height(bhvData));

save(fullfile(resultsAllDir, 'bhvData_allSess.mat'), 'bhvData');
fprintf('Saved: %s\n', fullfile(resultsAllDir, 'bhvData_allSess.mat'));
end
