function figureHandle = PlotGroupAngleMetrics(experimentData, showIndividualLines)
% PlotGroupAngleMetrics Plot group-level angle metrics across conditions.

    if nargin < 2 || isempty(showIndividualLines)
        showIndividualLines = true;
    end

    conditionOrder = GetConditionOrder(experimentData);
    displayInfo = GetConditionDisplayInfo(conditionOrder);
    metricInfo = getMetricInfo();

    figureHandle = figure('Color', 'w', 'Name', 'Group Angle Metrics');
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

    sgtitle('Group-Level Angle Metrics', 'FontWeight', 'bold');
    AddConditionKeyAnnotation(figureHandle, conditionOrder, [0.12, 0.90, 0.76, 0.05]);
end

function metricInfo = getMetricInfo()
% Define angle metric plotting metadata once for consistency.

    metricInfo(1) = struct( ...
        'fieldName', 'angle_rms', ...
        'titleText', 'Theta RMS', ...
        'yLabel', 'Theta RMS', ...
        'barColor', [0.35, 0.46, 0.76]);
    metricInfo(2) = struct( ...
        'fieldName', 'theta_dot_rms', ...
        'titleText', 'Theta-Dot RMS', ...
        'yLabel', 'Theta-Dot RMS', ...
        'barColor', [0.86, 0.49, 0.20]);
    metricInfo(3) = struct( ...
        'fieldName', 'angle_ellipse95_area', ...
        'titleText', 'Theta / Theta-Dot Ellipse', ...
        'yLabel', 'Ellipse Area', ...
        'barColor', [0.25, 0.63, 0.40]);
end
