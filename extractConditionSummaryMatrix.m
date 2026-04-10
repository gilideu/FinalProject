function [metricMatrix, participantIDs, conditionOrder] = extractConditionSummaryMatrix(experimentData, metricName, conditionOrder)
% extractConditionSummaryMatrix Extract participant-by-condition summary means.

    if nargin < 3 || isempty(conditionOrder)
        conditionOrder = GetConditionOrder(experimentData);
    end

    validateattributes(experimentData, {'struct'}, {}, mfilename, 'experimentData');
    metricName = char(string(metricName));

    metricMatrix = NaN(numel(experimentData), numel(conditionOrder));
    participantIDs = NaN(numel(experimentData), 1);

    for participantIndex = 1:numel(experimentData)
        participantIDs(participantIndex) = experimentData(participantIndex).participant_id;

        for conditionIndex = 1:numel(conditionOrder)
            conditionName = conditionOrder{conditionIndex};
            if ~isfield(experimentData(participantIndex).conditions, conditionName)
                continue;
            end

            summaryStruct = experimentData(participantIndex).conditions.(conditionName).summary;

            if isfield(summaryStruct, metricName) && isfield(summaryStruct.(metricName), 'mean')
                metricMatrix(participantIndex, conditionIndex) = summaryStruct.(metricName).mean;
            end
        end
    end
end
