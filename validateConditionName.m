function conditionName = validateConditionName(conditionName)
% validateConditionName Validate and normalize a trial condition name.

    if ~(ischar(conditionName) || isstring(conditionName))
        error('validateConditionName:InvalidType', ...
            'conditionName must be a character vector or string scalar.');
    end

    conditionName = char(string(conditionName));
    validConditions = GetConditionOrder();

    if ~ismember(conditionName, validConditions)
        error('validateConditionName:UnknownCondition', ...
            'Unknown condition "%s".', conditionName);
    end
end
