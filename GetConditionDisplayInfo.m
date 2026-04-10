function displayInfo = GetConditionDisplayInfo(conditionOrder)
% GetConditionDisplayInfo Return consistent numbering and display labels.

    if nargin < 1 || isempty(conditionOrder)
        conditionOrder = GetConditionOrder();
    end

    numberOfConditions = numel(conditionOrder);
    numericLabels = strings(1, numberOfConditions);
    keyLines = strings(1, numberOfConditions);

    for conditionIndex = 1:numberOfConditions
        numericLabels(conditionIndex) = string(conditionIndex);
        keyLines(conditionIndex) = sprintf('%d = %s', ...
            conditionIndex, conditionOrder{conditionIndex});
    end

    displayInfo = struct( ...
        'condition_order', {conditionOrder}, ...
        'x_positions', 1:numberOfConditions, ...
        'numeric_labels', numericLabels, ...
        'key_text', strjoin(keyLines, newline));
end
