function experimentData = UpgradeExperimentDataSchema(experimentData)
% UpgradeExperimentDataSchema Add missing fields to match the current schema.

    validateattributes(experimentData, {'struct'}, {}, mfilename, 'experimentData');

    if isFlatParticipantArray(experimentData)
        experimentData = convertFlatArrayToProjectData(experimentData);
    end

    if isProjectExperimentData(experimentData)
        experimentNames = fieldnames(experimentData);
        for experimentIndex = 1:numel(experimentNames)
            experimentName = experimentNames{experimentIndex};
            experimentData.(experimentName) = upgradeParticipantArray( ...
                experimentData.(experimentName), experimentName);
        end
        return;
    end

    if isempty(experimentData)
        return;
    end

    experimentData = upgradeParticipantArray(experimentData, 'BGU');
end

function participantArray = upgradeParticipantArray(participantArray, experimentName)
% Add current-template fields to each participant in one experiment.

    if isempty(participantArray)
        return;
    end

    participantTemplate = CreateParticipantTemplate(GetProjectConstants(experimentName));
    upgradedArray = repmat(participantTemplate, size(participantArray));

    for participantIndex = 1:numel(participantArray)
        upgradedArray(participantIndex) = mergeStructWithTemplate( ...
            participantTemplate, participantArray(participantIndex));
    end

    participantArray = upgradedArray;
end

function isFlat = isFlatParticipantArray(experimentData)
% Detect the previous top-level schema: one participant struct array.

    isFlat = isfield(experimentData, 'participant_id') && isfield(experimentData, 'conditions');
end

function isProjectData = isProjectExperimentData(experimentData)
% Detect the current top-level schema with separated experiments.

    isProjectData = isscalar(experimentData) && ...
        isfield(experimentData, 'BGU') && isfield(experimentData, 'ADI_NEGEV');
end

function experimentData = convertFlatArrayToProjectData(participantArray)
% Convert old BGU-only arrays into the separated top-level structure.

    experimentData = CreateExperimentDataTemplate();

    for participantIndex = 1:numel(participantArray)
        participantStruct = participantArray(participantIndex);
        experimentName = GetExperimentNameFromProtocolID(participantStruct.protocol_id);
        participantStruct = mergeStructWithTemplate( ...
            CreateParticipantTemplate(GetProjectConstants(experimentName)), ...
            participantStruct);
        experimentData.(experimentName)(end + 1, 1) = participantStruct; %#ok<AGROW>
    end
end

function outputStruct = mergeStructWithTemplate(templateStruct, inputStruct)
% Recursively add missing fields from templateStruct into inputStruct.

    outputStruct = templateStruct;
    templateFields = fieldnames(templateStruct);

    for fieldIndex = 1:numel(templateFields)
        fieldName = templateFields{fieldIndex};

        if ~isfield(inputStruct, fieldName)
            continue;
        end

        templateValue = templateStruct.(fieldName);
        inputValue = inputStruct.(fieldName);

        if isstruct(templateValue) && isscalar(templateValue) && ...
                isstruct(inputValue) && isscalar(inputValue)
            outputStruct.(fieldName) = mergeStructWithTemplate(templateValue, inputValue);
        elseif isstruct(templateValue) && isstruct(inputValue) && ...
                numel(templateValue) == numel(inputValue)
            mergedArray = templateValue;
            for elementIndex = 1:numel(inputValue)
                mergedArray(elementIndex) = mergeStructWithTemplate( ...
                    templateValue(elementIndex), inputValue(elementIndex));
            end
            outputStruct.(fieldName) = mergedArray;
        else
            outputStruct.(fieldName) = inputValue;
        end
    end
end
