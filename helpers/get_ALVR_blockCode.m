function files_blockCodes = get_ALVR_blockCode(str_input)
% This function returns the block codes (1,2,3,4 for fixed start, novel, novel2, end blocks)
% The input is file names (string) and output is block codes assigned based on pattern matching (see below) of file names

    p = inputParser;

    addRequired(p, 'input_files',@(x) isstring(x))
    
    parse(p,str_input);
    input_files = p.Results.input_files;


    files_blockCodes = zeros(size(input_files));
    % Get the filename patterns used for determining the file code (start, mid, end)
    AL_start_pat= ("ALFixed" | "ALTaskFixed" | "ALFixed2") + ("Start"| "1" | "_Block1");
    AL_end_pat  = ("ALFixed" | "ALTaskFixed" | "ALFixedEnd2") + ("End"| "2" | "_Block2");
    AL_novel_block1    = ("ALNovel" | "ALTaskNovel") + ( "1" | "_Block1");
    AL_novel_block2  = ("ALNovel" | "ALTaskNovel") + ( "2" | "_Block2" | "Two");

    [AL_pat_struc(1:4).blockName] = deal("start" , "novel1" , "novel2" , "end" );

    [AL_pat_struc(1:4).code]      = deal(1 , 2 , 3 , 4);

    [AL_pat_struc(1:4).pat]       = deal( AL_start_pat ,  AL_novel_block1, AL_novel_block2, AL_end_pat );

    for file_counter = 1:size(AL_pat_struc,2)

        pat = AL_pat_struc(file_counter).pat;

        filesWithPat = contains(input_files, pat);

        files_blockCodes(filesWithPat) = AL_pat_struc(file_counter).code;

    end

end
