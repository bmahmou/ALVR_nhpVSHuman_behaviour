function trlID_sortOrder = sort_trl_IDs(trlIDs)
% This function sorts ALVR Trial IDs by their trial number (i.e. last 3 digits of their trial id). As some of the sessions (e.g. 20171109) don't have
% the trial IDs in the correct order of occurence, they can cause problems down the road if extracted in their original order
%
% Input: trial IDs which are fieldnames
% Output: the correct sorted order of the trials

lastThreeDig = cellfun(@(x) x(end-2:end), extract(trlIDs,digitsPattern),'UniformOutput',false);

[trlnum_sorted,trlID_sortOrder] = sort(str2double(lastThreeDig));


end