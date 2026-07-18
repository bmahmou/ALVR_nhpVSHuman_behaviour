function [bhvTbl , blockInfo_tbl] = open_ALVR_bhv(monk, opts)

arguments 
    monk (1,:) string

    opts.sess_num (1,1) double = nan;
    opts.dirToGo (1,1) string = alvr_dir("onedrive_root") ;
    opts.sess_dates (1,:) string = "";
 
end

    dirToGo = opts.dirToGo;

    monk_sess_dates = get_monk_sessDates(monk,dirToGo);
    if isnan(opts.sess_num)
       sess_date = opts.sess_dates;
    elseif ~isnan(opts.sess_num)
       sess_date = monk_sess_dates{opts.sess_num};
    end

    % turn sess_date string to a char.
    bhvFiles_exp = fullfile( dirToGo,monk,'**','BehavData',['*' ,sess_date{:}, '*.mat']);
    bhvFiles = dir(bhvFiles_exp);

    AL_files = bhvFiles(contains({bhvFiles.name},'AL'));
    
    data_preall = cell( size(AL_files) );
    blockInfo_tbl = table();

    % Only get info about these colours.
    clr_pat = ("Wood" | "Steel") + ("Colors");

    for fl = 1: max(size(AL_files))

        fileName = string(AL_files(fl).name);
        
        bhvFile_opened = load( fullfile(AL_files(fl).folder , fileName ) );

        % get the block number and sess date
        blockCode = get_ALVR_blockCode(  fileName );
        sess_dates = extract( fileName, digitsPattern(8) );

        trl_ids = fieldnames(bhvFile_opened.taskStruct.Trials);

        ascending_trl_order = sort_trl_IDs(trl_ids);

        fileConcat = cellfun(@(x) bhvFile_opened.taskStruct.Trials.(x), trl_ids(ascending_trl_order));

        [fileConcat.sess] = deal(sess_dates);

        % Get trial id and sort it.
        trl_ids_str = string( trl_ids(ascending_trl_order) ) ;
        [fileConcat.trl_id] = deal( trl_ids_str{:});

        % last 3 digits of trial ID are trial number (insert it sorted)
        trl_nums = num2cell(double( extractAfter(trl_ids_str, strlength(trl_ids_str)-3) ));
        [fileConcat(1:length(trl_nums)).trl_num] = trl_nums{:};

        % Put in a block code based on file name
        [fileConcat.block] = deal(blockCode);

        data_preall{fl} = fileConcat;

        % Extract info about the block (e.g. colors associated with
        % context etc.
        blockInfo = bhvFile_opened.taskStruct.BlockInfo;
        blockInfo_flds = fieldnames(bhvFile_opened.taskStruct.BlockInfo);
        blockInfo_goodFlds = contains(blockInfo_flds,clr_pat);
        blockInfo_fldsToRm = blockInfo_flds(~blockInfo_goodFlds);

        
        blockInfo_clean = rmfield(blockInfo, blockInfo_fldsToRm);
        blockInfo_clean.block = blockCode;
        blockInfo_clean.sess  = join( [monk(1) sess_dates],'');

        % If the "swanColors" field is present instead of steel and wood,
        % then make new fields.
        if ~any(blockInfo_goodFlds) && any(contains(blockInfo_flds, 'SwanColors' ))
           blockInfo_clean.SteelColors = blockInfo.SwanColors;
           blockInfo_clean.WoodColors = fliplr(blockInfo.SwanColors);
           
           blockInfo_flds = fieldnames(blockInfo_clean);
           % re-assign the fields
           blockInfo_goodFlds = contains(blockInfo_flds,clr_pat);
        end
        
        for fld = find(blockInfo_goodFlds')            
            blockInfo_clean.(blockInfo_flds{fld})(2) = [];
        end

        blockInfo_tbl = [blockInfo_tbl ; struct2table(blockInfo_clean)];

        clear fileConcat
    end
    
    %bhvTbl = struct2table(vertcat(data_preall{:}));
    bhvTbl = (vertcat(data_preall{:}));
  

end