function AddConditionKeyAnnotation(figureHandle, conditionOrder, normalizedPosition)
% AddConditionKeyAnnotation Add a condition-number key to a figure.

    if nargin < 2 || isempty(conditionOrder)
        conditionOrder = GetConditionOrder();
    end

    if nargin < 3 || isempty(normalizedPosition)
        normalizedPosition = [0.12, 0.90, 0.76, 0.05];
    end

    displayInfo = GetConditionDisplayInfo(conditionOrder);
    keyLines = splitlines(displayInfo.key_text);

    splitIndex = ceil(numel(keyLines) / 2);
    firstLine = strjoin(cellstr(keyLines(1:splitIndex)), '   |   ');
    secondLine = strjoin(cellstr(keyLines(splitIndex + 1:end)), '   |   ');

    if isempty(strtrim(secondLine))
        formattedKeyText = firstLine;
    else
        formattedKeyText = sprintf('%s\n%s', firstLine, secondLine);
    end

    annotation(figureHandle, 'textbox', normalizedPosition, ...
        'String', formattedKeyText, ...
        'Interpreter', 'none', ...
        'FitBoxToText', 'off', ...
        'BackgroundColor', 'w', ...
        'EdgeColor', [0.75, 0.75, 0.75], ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'middle', ...
        'FontSize', 9);
end
