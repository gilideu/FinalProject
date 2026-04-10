function [effectMatrix, participantIDs, conditionOrder] = computeNormalizedEffects(experimentData, metricName, conditionOrder)
% computeNormalizedEffects Compute normalized effects relative to NoFeedback.

    if nargin < 3 || isempty(conditionOrder)
        conditionOrder = GetConditionOrder();
    end

    [rawMatrix, participantIDs, conditionOrder] = ...
        extractConditionSummaryMatrix(experimentData, metricName, conditionOrder);

    referenceIndex = find(strcmp(conditionOrder, 'NoFeedback'), 1, 'first');
    if isempty(referenceIndex)
        error('computeNormalizedEffects:MissingReferenceCondition', ...
            'NoFeedback must exist in the condition order for normalization.');
    end

    referenceValues = rawMatrix(:, referenceIndex);
    effectMatrix = NaN(size(rawMatrix));

    for conditionIndex = 1:size(rawMatrix, 2)
        denominatorIsValid = isfinite(referenceValues) & referenceValues ~= 0;
        numerator = referenceValues - rawMatrix(:, conditionIndex);

        conditionEffects = NaN(size(referenceValues));
        conditionEffects(denominatorIsValid) = ...
            numerator(denominatorIsValid) ./ referenceValues(denominatorIsValid);

        effectMatrix(:, conditionIndex) = conditionEffects;
    end
end
