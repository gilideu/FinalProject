function figureHandle = PlotGroupMetrics(experimentData, showIndividualLines)
% PlotGroupMetrics Plot group-level acceleration metrics across conditions.

    if nargin < 2 || isempty(showIndividualLines)
        showIndividualLines = true;
    end

    conditionOrder = GetConditionOrder(experimentData);
    displayInfo = GetConditionDisplayInfo(conditionOrder);
    metricInfo = getMetricInfo();

    figureHandle = figure('Color', 'w', 'Name', 'Group Acceleration Metrics');
    tiledlayout(1, numel(metricInfo), 'TileSpacing', 'compact', 'Padding', 'compact');

    for metricIndex = 1:numel(metricInfo)
        [metricMatrix, ~, conditionOrder] = ...
            extractConditionSummaryMatrix(experimentData, metricInfo(metricIndex).fieldName, conditionOrder);

        meanValues = mean(metricMatrix, 1, 'omitnan');
        sdValues = std(metricMatrix, 0, 1, 'omitnan');

        nexttile;
        hold on;

        bar(displayInfo.x_positions, meanValues, 0.72, ...
            'FaceColor', metricInfo(metricIndex).barColor, ...
            'EdgeColor', 'none');
        errorbar(displayInfo.x_positions, meanValues, sdValues, ...
            'k.', 'LineWidth', 1.1, 'CapSize', 10);

        if showIndividualLines
            plot(displayInfo.x_positions, metricMatrix.', '-o', ...
                'Color', [0.78, 0.78, 0.78], ...
                'MarkerFaceColor', [0.78, 0.78, 0.78], ...
                'MarkerEdgeColor', [0.78, 0.78, 0.78], ...
                'LineWidth', 0.9, 'MarkerSize', 3.5);
        end

        grid on;
        box off;
        ApplyConditionNumberAxis(gca, conditionOrder);
        ylabel(metricInfo(metricIndex).yLabel);
        title(metricInfo(metricIndex).titleText, 'FontWeight', 'bold');
        set(gca, 'FontSize', 11, 'LineWidth', 1.0);
    end

    sgtitle('Group-Level Acceleration Metrics', 'FontWeight', 'bold');
    AddConditionKeyAnnotation(figureHandle, conditionOrder, [0.12, 0.90, 0.76, 0.05]);
end

function metricInfo = getMetricInfo()
% Define metric plotting metadata once for consistency.

    metricInfo(1) = struct( ...
        'fieldName', 'ML_acceleration_RMS', ...
        'titleText', 'ML RMS', ...
        'yLabel', 'ML RMS (m/s^2)', ...
        'barColor', [0.14, 0.39, 0.73]);
    metricInfo(2) = struct( ...
        'fieldName', 'AP_acceleration_RMS', ...
        'titleText', 'AP RMS', ...
        'yLabel', 'AP RMS (m/s^2)', ...
        'barColor', [0.82, 0.35, 0.18]);
    metricInfo(3) = struct( ...
        'fieldName', 'Ellipse_95_Sway_Area', ...
        'titleText', 'Acceleration Ellipse', ...
        'yLabel', 'Ellipse Area ((m/s^2)^2)', ...
        'barColor', [0.24, 0.60, 0.34]);
end
