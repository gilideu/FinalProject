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

    for participantIndex = 1:numel(participantArray)
        participantArray(participantIndex) = mergeStructWithTemplate( ...
            participantTemplate, participantArray(participantIndex));
    end
end

function isFlat = isFlatParticipantArray(experimentData)
% Detect the previous top-level schema: one participant struct array.

    isFlat = isfield(experimentData, 'participant_id') && isfield(experimentData, 'conditions');
end

function isProjectData = isProjectExperimentData(experimentData)
% Detect the current top-level schema with separated experiments.

    isProjectData = isscalar(experimentData) && ...
      