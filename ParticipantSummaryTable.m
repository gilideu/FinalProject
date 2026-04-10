function summaryTable = ParticipantSummaryTable(experimentData, participantIdentifier)
% ParticipantSummaryTable Return a condition-level summary table for one participant.

    participantIndex = findParticipantIndex(experimentData, participantIdentifier);
    participantStruct = experimentData(participantIndex);
    conditionOrder = GetConditionOrder(participantStruct);

    numberOfConditions = numel(conditionOrder);
    conditionNames = strings(numberOfConditions, 1);
    mlMean = NaN(numberOfConditions, 1);
    apMean = NaN(numberOfConditions, 1);
    ellipseMean = NaN(numberOfConditions, 1);
    validTrials = NaN(numberOfConditions, 1);

    for conditionIndex = 1:numberOfConditions
        conditionName = conditionOrder{conditionIndex};
        if ~isfield(participantStruct.conditions, conditionName)
            continue;
        end

        summaryStruct = participantStruct.conditions.(conditionName).summary;

        conditionNames(conditionIndex) = string(conditionName);
        mlMean(conditionIndex) = summaryStruct.ML_acceleration_RMS.mean;
        apMean(conditionIndex) = summaryStruct.AP_acceleration_RMS.mean;
        ellipseMean(conditionIndex) = summaryStruct.Ellipse_95_Sway_Area.mean;
        validTrials(conditionIndex) = summaryStruct.n_trials;
    end

    summaryTable = table( ...
        repmat(participantStruct.participant_id, numberOfConditions, 1), ...
        conditionNames, ...
        mlMean, ...
        apMean, ...
        ellipseMean, ...
        validTrials, ...
        'VariableNames', { ...
            'participant_id', ...
            'condition_name', ...
            'ML_RMS_mean', ...
            'AP_RMS_mean', ...
            'Ellipse95_mean', ...
            'n_valid_trials'});
end
