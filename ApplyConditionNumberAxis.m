function ApplyConditionNumberAxis(axisHandle, conditionOrder)
% ApplyConditionNumberAxis Format the x-axis using numeric condition labels.

    if nargin < 2 || isempty(conditionOrder)
        conditionOrder = GetConditionOrder();
    end

    displayInfo = GetConditionDisplayInfo(conditionOrder);

    xlim(axisHandle, [0.4, numel(conditionOrder) + 0.6]);
    xticks(axisHandle, displayInfo.x_positions);
    xticklabels(axisHandle, cellstr(displayInfo.numeric_labels));
    xlabel(axisHandle, 'Condition Number');
end
