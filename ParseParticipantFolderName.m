function [participantID, protocolID, dateString] = ParseParticipantFolderName(folderName)
% ParseParticipantFolderName Parse folder names of the form ####_YYYYMMDD.

    if ~(ischar(folderName) || isstring(folderName))
        error('ParseParticipantFolderName:InvalidFolderNameType', ...
            'Participant folder names must be character vectors or strings.');
    end

    folderName = char(string(folderName));
    tokens = regexp(folderName, '^(\d{4})_(\d{8})$', 'tokens', 'once');

    if isempty(tokens)
        error('ParseParticipantFolderName:InvalidParticipantFolderName', ...
            'Invalid participant folder name format: %s', folderName);
    end

    participantID = str2double(tokens{1});
    protocolID = str2double(tokens{1}(1));
    if protocolID == 0
        protocolID = 10;
    end
    dateString = tokens{2};
end
