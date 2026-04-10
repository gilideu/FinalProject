function experimentData = UpdateExperimentData(mainFolder, saveFolder)
% UpdateExperimentData Incrementally add new participants to experimentData.
%
%   experimentData = UpdateExperimentData(mainFolder, saveFolder) loads the
%   existing experimentData.mat file when present, scans all participant
%   folders in mainFolder, adds only participants with new participant_id
%   values, and saves the updated experimentData back to saveFolder.

    [mainFolder, saveFolder] = validateUpdateInputs(mainFolder, saveFolder);

    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    dataFilePath = fullfile(saveFolder, 'experimentData.mat');

    if isfile(dataFilePath)
        loadedData = load(dataFilePath, 'experimentData');
        if ~isfield(loadedData, 'experimentData')
            error('UpdateExperimentData:MissingVariable', ...
                'The file %s does not contain an experimentData variable.', ...
                dataFilePath);
        end

        experimentData = loadedData.experimentData;
        validateattributes(experimentData, {'struct'}, {}, mfilename, 'experimentData');
        experimentData = UpgradeExperimentDataSchema(experimentData);
        fprintf(['\nUpdateExperimentData: loaded existing experimentData ' ...
            '(BGU=%d, ADI_NEGEV=%d participant(s)).\n'], ...
            numel(experimentData.BGU), numel(experimentData.ADI_NEGEV));
    else
        experimentData = CreateExperimentDataTemplate();
        fprintf('\nUpdateExperimentData: no existing experimentData.mat found. Creating a new dataset.\n');
    end

    participantFolders = ListParticipantFolders(mainFolder);
    existingParticipantIDs = getExistingParticipantIDs(experimentData);
    numberAdded = 0;

    for participantIndex = 1:numel(participantFolders)
        folderName = participantFolders(participantIndex).name;
        folderPath = fullfile(mainFolder, folderName);
        [participantID, protocolID] = ParseParticipantFolderName(folderName);
        experimentName = GetExperimentNameFromProtocolID(protocolID);

        if any(existingParticipantIDs == participantID)
            fprintf('UpdateExperimentData: participant %d already exists, skipping folder %s.\n', ...
                participantID, folderName);
            continue;
        end

        constants = GetProjectConstants(experimentName);
        participantStruct = LoadParticipantData(folderPath, folderName, constants);
        experimentData.(experimentName)(end + 1, 1) = participantStruct; %#ok<AGROW>
        existingParticipantIDs(end + 1) = participantStruct.participant_id; %#ok<AGROW>
        numberAdded = numberAdded + 1;

        fprintf('UpdateExperimentData: new participant %d added from folder %s to %s.\n', ...
            participantStruct.participant_id, folderName, experimentName);
    end

    save(dataFilePath, 'experimentData');
    fprintf(['UpdateExperimentData: experimentData updated and saved to %s ' ...
        '(added %d new participant(s), BGU=%d, ADI_NEGEV=%d).\n'], ...
        dataFilePath, numberAdded, ...
        numel(experimentData.BGU), numel(experimentData.ADI_NEGEV));
end

function [mainFolder, saveFolder] = validateUpdateInputs(mainFolder, saveFolder)
% Validate public inputs for UpdateExperimentData.

    narginchk(2, 2);

    if ~(ischar(mainFolder) || isstring(mainFolder))
        error('UpdateExperimentData:InvalidMainFolderType', ...
            'mainFolder must be a character vector or string scalar.');
    end

    if ~(ischar(saveFolder) || isstring(saveFolder))
        error('UpdateExperimentData:InvalidSaveFolderType', ...
            'saveFolder must be a character vector or string scalar.');
    end

    mainFolder = char(string(mainFolder));
    saveFolder = char(string(saveFolder));

    if ~isfolder(mainFolder)
        error('UpdateExperimentData:MainFolderNotFound', ...
            'The mainFolder does not exist: %s', mainFolder);
    end
end

function participantIDs = getExistingParticipantIDs(experimentData)
% Return participant_id values from the current experimentData struct.

    if isempty(experimentData)
        participantIDs = [];
        return;
    end

    if isfield(experimentData, 'BGU') && isfield(experimentData, 'ADI_NEGEV')
        participantIDs = [getExistingParticipantIDs(experimentData.BGU), ...
            getExistingParticipantIDs(experimentData.ADI_NEGEV)];
        return;
    end

    if ~isfield(experimentData, 'participant_id')
        error('UpdateExperimentData:MissingParticipantIDField', ...
            'Existing experimentData is missing the participant_id field.');
    end

    participantIDs = [experimentData.participant_id];
    participantIDs = participantIDs(isfinite(participantIDs));
end
