function [frequencyVector, meanPowerMatrix, semPowerMatrix, participantCount] = ...
    extractConditionPsdSummary(experimentData, psdGroupName, powerFieldName, conditionOrder)
% extractConditionPsdSummary Aggregate summary PSD values across participants.

    if nargin < 4 || isempty(conditionOrder)
        conditionOrder = GetConditionOrder(experimentData);
    end

    validateattributes(experimentData, {'struct'}, {}, mfilename, 'experimentData');

    frequencyVector = [];
    meanPowerMatrix = NaN(0, numel(conditionOrder));
    semPowerMatrix = NaN(0, numel(conditionOrder));
    participantCount = zeros(1, numel(conditionOrder));

    for conditionIndex = 1:numel(conditionOrder)
        conditionName = conditionOrder{conditionIndex};
        powerMatrix = NaN(0, numel(experimentData));

        for participantIndex = 1:numel(experimentData)
            if ~isfield(experimentData(participantIndex).conditions, conditionName)
                continue;
            end

            summaryStruct = experimentData(participantIndex).conditions.(conditionName).summary;
            if ~isfield(summaryStruct, psdGroupName)
                continue;
            end

            psdStruct = summaryStruct.(psdGroupName);
            if ~isfield(psdStruct, 'frequency') || ~isfield(psdStruct, powerFieldName)
                continue;
            end

            currentFrequency = psdStruct.frequency;
            currentPower = psdStruct.(powerFieldName);

            if isempty(currentFrequency) || isempty(currentPower)
                continue;
            end

            currentFrequency = currentFrequency(:);
            currentPower = currentPower(:);

            if isempty(frequencyVector)
                frequencyVector = currentFrequency;
                meanPowerMatrix = NaN(numel(frequencyVector), numel(conditionOrder));
                semPowerMatrix = NaN(numel(frequencyVector), numel(conditionOrder));
            end

            if numel(currentFrequency) ~= numel(frequencyVector) || ...
                    any(abs(currentFrequency - frequencyVector) > max(eps(frequencyVector), 1e-12))
                warning('extractConditionPsdSummary:InconsistentFrequencyVector', ...
                    'Skipping participant %d in condition %s because the PSD frequency vector is inconsistent.', ...
                    experimentData(participantIndex).participant_id, conditionName);
                continue;
            end

            if isempty(powerMatrix)
                powerMatrix = NaN(numel(frequencyVector), numel(experimentData));
            end

            powerMatrix(:, participantIndex) = currentPower;
        end

        if isempty(powerMatrix)
            continue;
        end

        validParticipantMask = any(isfinite(powerMatrix), 1);
        participantCount(conditionIndex) = sum(validParticipantMask);

        if participantCount(conditionIndex) == 0
            continue;
        end

        meanPowerMatrix(:, conditionIndex) = mean(powerMatrix, 2, 'omitnan');
        semPowerMatrix(:, conditionIndex) = std(powerMatrix, 0, 2, 'omitnan') ./ sqrt(participantCount(conditionIndex));
    end
end
