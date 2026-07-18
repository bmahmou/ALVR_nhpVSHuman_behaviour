function sessDates = get_monk_sessDates(monk,dirToGo)

    bhvFiles_exp = fullfile( dirToGo,monk,'**','BehavData','*.mat');
    bhvFiles = dir(bhvFiles_exp);

    AL_files = bhvFiles(contains({bhvFiles.name},'AL'));

    sessDates = unique( extract( {AL_files.name} , digitsPattern(8) ) );

end