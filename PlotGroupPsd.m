function figureHandle = PlotGroupPsd(experimentData, signalNames, conditionOrder)
% PlotGroupPsd Plot group-level PSD summaries across conditions.
%
%   signalNames may be a character vector, string scalar, or cell array
%   containing any of: 'ML_acceleration', 'AP_acceleration', 'theta',
%   'theta_dot'.

    if nargin < 2 || isempty(signalNames)
        signalNames = {'ML_acceleration', 'AP_acceleration', 'theta', 'theta_dot'};
    end
    if nargin < 3 || isempty(conditionOrder)
        conditionOrder = GetConditionOrder(experimentData);
    end

    signalNames = normalizeSignalNames(signalNames);
    colorMap = lines(numel(conditionOrder));

    figureHandle = figure('Color', 'w', 'Name', 'Group PSD');
    tiledlayout(numel(signalNames), 1, 'TileSpacing', 'compact', 'Padding', 'compact');

    for signalIndex = 1:numel(signalNames)
        signalInfo = getSignalInfo(signalNames{signalIndex});
        [frequencyVector, meanPowerMatrix, semPowerMatrix, participantCount] = ...
            extractConditionPsdSummary( ...
                experimentData, ...
                signalInfo.groupName, ...
                signalInfo.powerField, ...
                conditionOrder);

        nexttile;
        hold on;

        for conditionIndex = 1:numel(conditionOrder)
            if isempty(frequencyVector) || participantCount(conditionIndex) == 0
                continue;
            end

            meanPower = meanPowerMatrix(:, conditionIndex);
            semPower = semPowerMatrix(:, conditionIndex);
            validMask = isfinite(meanPower) & meanPower > 0;
            if ~any(validMask)
                continue;
            end

            frequencyPlot = frequencyVector(validMask);
            meanPowerPlot = meanPower(validMask);
            lowerBound = max(meanPowerPlot - semPower(validMask), eps);
            upperBound = max(meanPowerPlot + semPower(validMask), eps);

            fill([frequencyPlot; flipud(frequencyPlot)], ...
                [lowerBound; flipud(upperBound)], ...
                colorMap(conditionIndex, :), ...
                'FaceAlpha', 0.12, ...
                'EdgeColor', 'none');
            plot(frequencyPlot, meanPowerPlot, ...
                'Color', colorMap(conditionIndex, :), ...
                'LineWidth', 1.6, ...
                'DisplayName', sprintf('C%d', conditionIndex));
        end

        grid on;
        box off;
        set(gca, 'YScale', 'log', 'FontSize', 11, 'LineWidth', 1.0);
        xlabel('Frequency (Hz)');
        ylabel(signalInfo.yLabel);
        title(signalInfo.titleText, 'FontWeight', 'bold');
        legend('Location', 'northeastoutside');
    end

    sgtitle('Group-Level Power Spectral Density', 'FontWeight', 'bold');
    AddConditionKeyAnnotation(figureHandle, conditionOrder, [0.12, 0.90, 0.76, 0.05]);
end

function signalNames = normalizeSignalNames(signalNames)
% Normalize the signalNames input to a cell array of character vectors.

    if ischar(signalNames) || isstring(signalNames)
        signalNames = cellstr(string(signalNames));
    end

    if ~iscell(signalNames)
        error('PlotGroupPsd:InvalidSignalNames', ...
            'signalNames must be a string, char vector, or cell array.');
    end

    signalNames = cellfun(@char, signalNames, 'UniformOutput', false);
end

function signalInfo = getSignalInfo(signalName)
% Return PSD metadata for a requested signal.

    switch char(string(signalName))
        case 'ML_acceleration'
            signalInfo = struct( ...
                'groupName', 'accel_psd', ...
                'powerField', 'ML_mean_power', ...
                'titleText', 'ML Acceleration PSD', ...
                'yLabel', 'PSD ((m/s^2)^2/Hz)');
        case 'AP_acceleration'
            signalInfo = struct( ...
                'groupName', 'accel_psd', ...
                'powerField', 'AP_mean_power', ...
                'titleText', 'AP Acceleration PSD', ...
                'yLabel', 'PSD ((m/s^2)^2/Hz)');
        case 'theta'
            signalInfo = struct( ...
                'groupName', 'angle_psd', ...
                'powerField', 'theta_mean_power', ...
                'titleText', 'Theta PSD', ...
                'yLabel', 'PSD (theta^2/Hz)');
        case 'theta_dot'
            signalInfo = struct( ...
                'groupName', 'angle_psd', ...
                'powerField', 'theta_dot_mean_power', ...
                'titleText', 'Theta-Dot PSD', ...
                'yLabel', 'PSD (theta-dot^2/Hz)');
        otherwise
            error('PlotGroupPsd:UnsupportedSignal', ...
                'Unsupported PSD signal "%s".', signalName);
    end
end
