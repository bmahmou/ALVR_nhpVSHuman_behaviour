function clr_map = get_alvr_clrs(varargin)

    % Parse optional parameters
return_rgb = false;
% Check if the last argument is 'rgb'
if ~isempty(varargin) && ischar(varargin{end}) && strcmpi(varargin{end}, 'rgb')
    return_rgb = true;
    varargin = varargin(1:end-1); % Remove the 'rgb' argument

    clr_map_rgb = nan(length(varargin), 3); % Preallocate for RGB values
end

% If no colors requested, return empty
if isempty(varargin)
    clr_map = [];
    return;
end

    clr_map = strings( length(varargin) ,1);

    for colorNum = 1:length(varargin)

        featureRequested = varargin{colorNum};
        
        switch featureRequested
            case 'first block'
                clr_map(colorNum) = "#41b6c4"; % "#74add1"; % "#fb8072"; %"#8856a7"; %"#a1dab4";% 
            case 'last block'
                clr_map(colorNum) = "#253494";  % "#f46d43"; %"#80b1d3"; %"#43a2ca";%"#41b6c4"; %
            case 'novel 1 block'
                clr_map(colorNum) = "#FFC300"; %"#bf812d"; 
            case 'novel 2 block'
                clr_map(colorNum) = "#FF5733"; %"#b2182b"; 
            case 'steel context'
                clr_map(colorNum) = "#636363"; 
            case 'wood context'
                clr_map(colorNum) = "#d95f0e"; 
            otherwise
                error('Invalid color requested: %s', featureRequested);
        end

        % Convert to RGB if requested
        if return_rgb
            clr_map_rgb(colorNum,:) = hex2rgb(clr_map{colorNum});
        end
    end

    if return_rgb
        clr_map = clr_map_rgb;
    end
end