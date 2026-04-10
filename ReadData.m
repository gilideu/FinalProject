function experimentData = ReadData(mainFolder, saveFolder)
% ReadData Rebuild experimentData from all participant folders.
%
%   experimentData = ReadData(mainFolder, saveFolder) scans all participant
%   folders in mainFolder, rebuilds experimentData from scratch using the
%   project-standard structure, and saves experimentData.mat into saveFolder.

    [mainFolder, saveFolder] = validateReadDataInputs(mainFolder, saveFolder);

    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    participantFolders = ListParticipantFolders(mainFolder);

    experimentData = CreateExperimentDataTemplate();

    fprintf('\nReadData: rebuilding experimentData from %d participant folder(s).\n', ...
        numel(participantFolders));

    for participantIndex = 1:numel(participantFolders)
        folderName = participantFolders(participantIndex).name;
        folderPath = fullfile(mainFolder, folderName);
        [~, protocolID] = ParseParticipantFolderName(folderName);
        experimentName = GetExperimentNameFromProtocolID(protocolID);
        constants = GetProjectConstants(experimentName);

        participantStruct = LoadParticipantData(folderPath, folderName, constants);
        experimentData.(experimentName)(end + 1, 1) = participantStruct; %#ok<AGROW>

        fprintf('ReadData: added participant %d from folder %s to %s.\n', ...
            participantStruct.participant_id, folderName, experimentName);
    end

    save(fullfile(saveFolder, 'experimentData.mat'), 'experimentData');
    fprintf('ReadData: experimentData saved to %s (BGU=%d, ADI_NEGEV=%d).\n', ...
        fullfile(saveFolder, 'experimentData.mat'), ...
        numel(experimentData.BGU), numel(experimentData.ADI_NEGEV));
end

function [mainFolder, saveFolder] = validateReadDataInputs(mainFolder, saveFolder)
% Validate the public inputs for ReadData.

    narginchk(2, 2);

    if ~(ischar(mainFolder) || isstring(mainFolder))
        error('ReadData:InvalidMainFolderType', ...
            'mainFolder must be a character vector or string scalar.');
    end

    if ~(ischar(saveFolder) || isstring(saveFolder))
        error('ReadData:InvalidSaveFolderType', ...
            'saveFolder must be a character vector or string scalar.');
    end

    mainFolder = char(string(mainFolder));
    saveFolder = char(string(saveFolder));

    if ~isfolder(mainFolder)
        error('ReadData:MainFolderNotFound', ...
            'The mainFolder does not exist: %s', mainFolder);
    end
end
