function dir_fetched = alvr_dir(key_word)
% key words available:
% "server_root"
% "onedrive_root"
% "pc_neural_data_root"
% "ResultsAll"
% "Rasters"
% "Volume E Mo"
% "figures"
% "stats"
% "data results"
% "fixData"
% "code"

switch key_word 

    case "server_root"
        
       dir_fetched = "T:\rgulli\ALVR";

    case "onedrive_root"
    
        if ismac
            % change the directory for your mac
           dir_fetched = "/Users/bornamahmoudian/Library/CloudStorage/GoogleDrive-bornamahmoudian@gmail.com/My Drive/PhD/ALVR/";

        elseif ispc
           dir_fetched = "G:\My Drive\PhD\ALVR";

        end
    
    case "pc_neural_data_root"

        dir_fetched = "D:\ALVR";

    case "ResultsAll"
        dir_fetched = fullfile(alvr_dir("onedrive_root"),"ResultsAll");

    case "Rasters"
        dir_fetched = fullfile(alvr_dir("onedrive_root"),"Rasters");

    case "Volume E Mo"

        dir_fetched = fullfile(alvr_dir("pc_neural_data_root"), "Mo\New Volume (E drive)");

    case "figures"

        dir_fetched = fullfile(alvr_dir("onedrive_root"), "figures");

    case "stats"
        dir_fetched = fullfile(alvr_dir("onedrive_root"),"results", "stats");

    case "data results"
        dir_fetched = fullfile(alvr_dir("onedrive_root"),"results", "data");

    case "fixData"
        dir_fetched = fullfile(alvr_dir("pc_neural_data_root") , 'Ben', 'myprocessing');

    case "code"
        dir_fetched = fullfile(alvr_dir("onedrive_root") , "code");

end

end