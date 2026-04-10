function figureHandle = PlotNormalizedEffects(experimentData, showIndividualLines)
% PlotNormalizedEffects Plot normalized effects relative to NoFeedback.

    if nargin < 2 || isempty(showIndividualLines)
        showIndividualLines = true;
    end

    conditionOrder = GetConditionOrder(experimentData);
    displayInfo = GetConditionDisplayInfo(conditionOrder);
    metricInfo = getMetricInfo();

    figureHandle = figure('Color', 'w', 'Name', 'Normalized Effects');
    tiledlayout(1, numel(metricInfo), 'TileSpacing', 'compact', 'Padding', 'compact');

    for metricIndex = 1:numel(metricInfo)
        [effectMatrix, ~, conditionOrder] = ...
            computeNormalizedEffects(experimentData, metricInfo(metricIndex).fieldName, conditionOrder);

        meanValues = mean(effectMatrix, 1, 'omitnan');
        sdValues = std(effectMatrix, 0, 1, 'omitnan');

        nexttile;
        hold on;

        xPositions = displayInfo.x_positions;
        bar(xPositions, meanValues, 0.72, ...
            'FaceColor', metricInfo(metricIndex).barColor, ...
            'EdgeColor', 'none');
        errorbar(xPositions, meanValues, sdValues, 'k.', 'LineWidth', 1.1, 'CapSize', 10);

        if showIndividualLines
            plot(xPositions, effectMatrix.', '-o', ...
                'Color', [0.75, 0.75, 0.75], ...
                'MarkerFaceColor', [0.75, 0.75, 0.75], ...
                'MarkerEdgeColor', [0.75, 0.75, 0.75], ...
                'LineWidth', 0.8, 'MarkerSize', 3);
        end

        yline(0, '--', 'Color', [0.25, 0.25, 0.25], 'LineWidth', 1.0);
        grid on;
        box off;
        ApplyConditionNumberAxis(gca, conditionOrder);
        ylabel('Normalized Effect (relative to NoFeedback)');
        title(metricInfo(metricIndex).titleText, 'FontWeight', 'bold');
        set(gca, 'FontSize', 11, 'LineWidth', 1.0);
    end

    sgtitle('Normalized Effects Across Conditions', 'FontWeight', 'bold');
    AddConditionKeyAnnotation(figureHandle, conditionOrder, [0.12, 0.90, 0.76, 0.05]);
end

function metricInfo = getMetricInfo()
% Define metric plotting metadata once for consistency.

    metricInfo(1) = struct( ...
        'fieldName', 'ML_acceleration_RMS', ...
        'titleText', 'ML RMS Effect', ...
        'barColor', [0.14, 0.39, 0.73]);
    metricInfo(2) = struct( ...
        'fieldName', 'AP_acceleration_RMS', ...
        'titleText', 'AP RMS Effect', ...
        'barColor', [0.82, 0.35, 0.18]);
    metricInfo(3) = struct( ...
        'fieldName', 'Ellipse_95_Sway_Area', ...
        'titleText', '95% Ellipse Area Effect', ...
        'barColor', [0.24, 0.60, 0.34]);
end
