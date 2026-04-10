function conditionOrder = GetConditionOrder(experimentNameOrData)
% GetConditionOrder Return the trial-condition order for one experiment.

    bguConditionOrder = { ...
        'Continuous', ...
        'DelayContinuous', ...
        'DelayIntermittent', ...
        'Intermittent', ...
        'IntermittentSham', ...
        'NoFeedback', ...
        'SemiShamFeedback', ...
        'Sham'};

    adiNegevConditionOrder = { ...
        'DelayIntermittent', ...
        'IntermittentSham', ...
        'NoFeedback'};

    if nargin < 1 || isempty(experimentNameOrData)
        conditionOrder = bguConditionOrder;
        return;
    end

    if isstruct(experimentNameOrData)
        conditionOrder = conditionOrderFromData(experimentNameOrData, bguConditionOrder);
        return;
    end

    experimentName = normalizeExperimentName(experimentNameOrData);
    switch experimentName
        case 'BGU'
            conditionOrder = bguConditionOrder;
        case 'ADI_NEGEV'
            conditionOrder = adiNegevConditionOrder;
        otherwise
            error('GetConditionOrder:UnknownExperiment', ...
                'Unknown experiment name: %s', experimentName);
    end
end

function conditionOrder = conditionOrderFromData(experimentData, fullConditionOrder)
% Infer the condition order from a participant array.

    conditionOrder = fullConditionOrder;

    if isempty(experimentData)
        return;
    end

    if isfield(experimentData, 'conditions')
        conditionFields = fieldnames(experimentData(1).conditions);
        isPresent = ismember(fullConditionOrder, conditionFields);
        conditionOrder = fullConditionOrder(isPresent);
    end
end

function experimentName = normalizeExperimentName(experimentName)
% Normalize accepted text forms to field names.

    experimentName = upper(strrep(strrep(char(string(experimentName)), ' ', '_'), '-', '_'));
end
