function figureHandle = PlotRepresentativeComparison(experimentData, selectionA, selectionB, plotMode)
% PlotRepresentativeComparison Compare two representative trials side by side.
%
%   selectionA and selectionB are structs with fields:
%   participantIdentifier, conditionName, trialIndex

    if nargin < 4 || isempty(plotMode)
        plotMode = 'acceleration';
    end

    figureHandle = [];

    selectionA = validateSelection(selectionA, 'selectionA');
    selectionB = validateSelection(selectionB, 'selectionB');

    try
        trialA = extractTrialData( ...
            experimentData, selectionA.participantIdentifier, ...
            selectionA.conditionName, selectionA.trialIndex);
        trialB = extractTrialData( ...
            experimentData, selectionB.participantIdentifier, ...
            selectionB.conditionName, selectionB.trialIndex);
    catch exception
        warning('PlotRepresentativeComparison:UnavailableTrial', ...
            'Could not plot the requested comparison: %s', exception.message);
        return;
    end

    if isempty(trialA.trial_struct.data) || height(trialA.trial_struct.data) == 0 || ...
            isempty(trialB.trial_struct.data) || height(trialB.trial_struct.data) == 0
        warning('PlotRepresentativeComparison:EmptyTrial', ...
            'One or both requested trials have no data to plot.');
        return;
    end

    plotMode = validatestring(char(string(plotMode)), ...
        {'acceleration', 'angle'}, mfilename, 'plotMode');

    figureHandle = figure('Color', 'w', 'Name', 'Representative Trial Comparison');
    tiledlayout(3, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

    switch plotMode
        case 'acceleration'
            [xEllipseA, yEllipseA] = computeEllipseCoordinates(trialA.ml_accel, trialA.ap_accel);
            [xEllipseB, yEllipseB] = computeEllipseCoordinates(trialB.ml_accel, trialB.ap_accel);

            nexttile;
            plotTimeSeries(trialA.time_sec, trialA.ml_accel, 'ML Acceleration (m/s^2)', ...
                createTrialLabel(trialA, 'Trial A: ML'), [0.10, 0.35, 0.75]);

            nexttile;
            plotTimeSeries(trialB.time_sec, trialB.ml_accel, 'ML Acceleration (m/s^2)', ...
                createTrialLabel(trialB, 'Trial B: ML'), [0.10, 0.35, 0.75]);

            nexttile;
            plotTimeSeries(trialA.time_sec, trialA.ap_accel, 'AP Acceleration (m/s^2)', ...
                createTrialLabel(trialA, 'Trial A: AP'), [0.80, 0.28, 0.16]);

            nexttile;
            plotTimeSeries(trialB.time_sec, trialB.ap_accel, 'AP Acceleration (m/s^2)', ...
                createTrialLabel(trialB, 'Trial B: AP'), [0.80, 0.28, 0.16]);

            nexttile;
            plotStabilogramPanel(trialA.ml_accel, trialA.ap_accel, xEllipseA, yEllipseA, ...
                'ML Acceleration (m/s^2)', 'AP Acceleration (m/s^2)', ...
                createTrialLabel(trialA, 'Trial A Stabilogram'));

            nexttile;
            plotStabilogramPanel(trialB.ml_accel, trialB.ap_accel, xEllipseB, yEllipseB, ...
                'ML Acceleration (m/s^2)', 'AP Acceleration (m/s^2)', ...
                createTrialLabel(trialB, 'Trial B Stabilogram'));

        case 'angle'
            [xEllipseA, yEllipseA] = computeEllipseCoordinates(trialA.theta, trialA.theta_dot);
            [xEllipseB, yEllipseB] = computeEllipseCoordinates(trialB.theta, trialB.theta_dot);

            nexttile;
            plotTimeSeries(trialA.time_sec, trialA.theta, '\theta', ...
                createTrialLabel(trialA, 'Trial A: \theta'), [0.24, 0.43, 0.82]);

            nexttile;
            plotTimeSeries(trialB.time_sec, trialB.theta, '\theta', ...
                createTrialLabel(trialB, 'Trial B: \theta'), [0.24, 0.43, 0.82]);

            nexttile;
            plotTimeSeries(trialA.time_sec, trialA.theta_dot, '\theta-dot', ...
                createTrialLabel(trialA, 'Trial A: \theta-dot'), [0.86, 0.46, 0.21]);

            nexttile;
            plotTimeSeries(trialB.time_sec, trialB.theta_dot, '\theta-dot', ...
                createTrialLabel(trialB, 'Trial B: \theta-dot'), [0.86, 0.46, 0.21]);

            nexttile;
            plotStabilogramPanel(trialA.theta, trialA.theta_dot, xEllipseA, yEllipseA, ...
                '\theta', '\theta-dot', createTrialLabel(trialA, 'Trial A Plane'));

            nexttile;
            plotStabilogramPanel(trialB.theta, trialB.theta_dot, xEllipseB, yEllipseB, ...
                '\theta', '\theta-dot', createTrialLabel(trialB, 'Trial B Plane'));
    end

    sgtitle('Representative Trial Comparison', 'FontWeight', 'bold');
end

function selection = validateSelection(selection, selectionName)
% Validate the user selection struct for representative plots.

    requiredFields = {'participantIdentifier', 'conditionName', 'trialIndex'};
    if ~isstruct(selection) || ~all(isfield(selection, requiredFields))
        error('PlotRepresentativeComparison:InvalidSelection', ...
            '%s must be a struct with fields: %s.', ...
            selectionName, strjoin(requiredFields, ', '));
    end

    selection.conditionName = validateConditionName(selection.conditionName);
end

function plotStabilogramPanel(xValues, yValues, xEllipse, yEllipse, xLabelText, yLabelText, panelTitle)
% Plot one 2D trajectory panel.

    plot(xValues, yValues, '.', ...
        'Color', [0.55, 0.55, 0.55], 'MarkerSize', 8);
    hold on;
    if all(isfinite(xEllipse)) && all(isfinite(yEllipse))
        plot(xEllipse, yEllipse, 'k-', 'LineWidth', 1.8);
    end
    grid on;
    box off;
    xlabel(xLabelText);
    ylabel(yLabelText);
    title(panelTitle);
end

function plotTimeSeries(timeValues, signalValues, yLabelText, panelTitle, lineColor)
% Plot one comparison time-series panel.

    plot(timeValues, signalValues, 'LineWidth', 1.4, 'Color', lineColor);
    grid on;
    box off;
    xlabel('Time (s)');
    ylabel(yLabelText);
    title(panelTitle);
end

function labelText = createTrialLabel(trialData, panelTitle)
% Create a compact trial label for subplot titles.

    labelText = sprintf('%s | P%d | %s | T%d', panelTitle, ...
        trialData.participant_id, trialData.condition_name, trialData.trial_index);
end
