function figureHandle = PlotRepresentativeTrial( ...
    experimentData, participantIdentifier, conditionName, trialIndex, plotMode)
% PlotRepresentativeTrial Plot representative trial views for one trial.
%
%   plotMode may be:
%   'acceleration' - ML/AP time series and acceleration stabilogram
%   'angle'        - theta/theta-dot time series and angle-plane ellipse
%   'psd'          - acceleration and angle PSD views
%   'all'          - combined time-series and plane plots

    if nargin < 5 || isempty(plotMode)
        plotMode = 'acceleration';
    end

    figureHandle = [];

    try
        trialData = extractTrialData(experimentData, participantIdentifier, conditionName, trialIndex);
    catch exception
        warning('PlotRepresentativeTrial:UnavailableTrial', ...
            'Could not plot the requested trial: %s', exception.message);
        return;
    end

    if isempty(trialData.trial_struct.data) || height(trialData.trial_struct.data) == 0
        warning('PlotRepresentativeTrial:EmptyTrial', ...
            'Participant %d, condition %s, trial %d has no data to plot.', ...
            trialData.participant_id, trialData.condition_name, trialData.trial_index);
        return;
    end

    plotMode = validatestring(char(string(plotMode)), ...
        {'acceleration', 'angle', 'psd', 'all'}, mfilename, 'plotMode');

    switch plotMode
        case 'acceleration'
            figureHandle = plotAccelerationFigure(trialData);
        case 'angle'
            figureHandle = plotAngleFigure(trialData);
        case 'psd'
            figureHandle = plotPsdFigure(trialData);
        case 'all'
            figureHandle = plotCombinedFigure(trialData);
    end
end

function figureHandle = plotAccelerationFigure(trialData)
% Plot acceleration time series and stabilogram.

    [xEllipse, yEllipse] = computeEllipseCoordinates(trialData.ml_accel, trialData.ap_accel);

    figureHandle = figure('Color', 'w', ...
        'Name', sprintf('Representative Trial - P%d - %s - Trial %d', ...
        trialData.participant_id, trialData.condition_name, trialData.trial_index));
    tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

    nexttile;
    plot(trialData.time_sec, trialData.ml_accel, 'LineWidth', 1.6, 'Color', [0.10, 0.35, 0.75]);
    grid on;
    box off;
    xlabel('Time (s)');
    ylabel('ML Acceleration (m/s^2)');
    title('ML Acceleration', 'FontWeight', 'bold');

    nexttile;
    plot(trialData.time_sec, trialData.ap_accel, 'LineWidth', 1.6, 'Color', [0.80, 0.28, 0.16]);
    grid on;
    box off;
    xlabel('Time (s)');
    ylabel('AP Acceleration (m/s^2)');
    title('AP Acceleration', 'FontWeight', 'bold');

    nexttile([1 2]);
    plot(trialData.ml_accel, trialData.ap_accel, '.', ...
        'Color', [0.55, 0.55, 0.55], 'MarkerSize', 8);
    hold on;
    if all(isfinite(xEllipse)) && all(isfinite(yEllipse))
        plot(xEllipse, yEllipse, 'k-', 'LineWidth', 1.8);
    end
    grid on;
    box off;
    axis equal;
    xlabel('ML Acceleration (m/s^2)');
    ylabel('AP Acceleration (m/s^2)');
    title('Acceleration Stabilogram', 'FontWeight', 'bold');
    set(gca, 'FontSize', 11, 'LineWidth', 1.0);

    sgtitle(createFigureTitle(trialData), 'FontWeight', 'bold');
end

function figureHandle = plotAngleFigure(trialData)
% Plot angle time series and theta/theta-dot plane ellipse.

    [xEllipse, yEllipse] = computeEllipseCoordinates(trialData.theta, trialData.theta_dot);

    figureHandle = figure('Color', 'w', ...
        'Name', sprintf('Representative Angle Trial - P%d - %s - Trial %d', ...
        trialData.participant_id, trialData.condition_name, trialData.trial_index));
    tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

    nexttile;
    plot(trialData.time_sec, trialData.theta, 'LineWidth', 1.6, 'Color', [0.24, 0.43, 0.82]);
    grid on;
    box off;
    xlabel('Time (s)');
    ylabel('\theta');
    title('\theta vs Time', 'FontWeight', 'bold');

    nexttile;
    plot(trialData.time_sec, trialData.theta_dot, 'LineWidth', 1.6, 'Color', [0.86, 0.46, 0.21]);
    grid on;
    box off;
    xlabel('Time (s)');
    ylabel('\theta-dot');
    title('\theta-dot vs Time', 'FontWeight', 'bold');

    nexttile([1 2]);
    plot(trialData.theta, trialData.theta_dot, '.', ...
        'Color', [0.55, 0.55, 0.55], 'MarkerSize', 8);
    hold on;
    if all(isfinite(xEllipse)) && all(isfinite(yEllipse))
        plot(xEllipse, yEllipse, 'k-', 'LineWidth', 1.8);
    end
    grid on;
    box off;
    xlabel('\theta');
    ylabel('\theta-dot');
    title('\theta / \theta-dot Plane', 'FontWeight', 'bold');
    set(gca, 'FontSize', 11, 'LineWidth', 1.0);

    sgtitle(createFigureTitle(trialData), 'FontWeight', 'bold');
end

function figureHandle = plotPsdFigure(trialData)
% Plot representative-trial PSD views.

    [accelFrequency, mlPower] = ComputeSignalPsd(trialData.ml_accel, trialData.sampling_rate_hz);
    [~, apPower] = ComputeSignalPsd(trialData.ap_accel, trialData.sampling_rate_hz);
    [angleFrequency, thetaPower] = ComputeSignalPsd(trialData.theta, trialData.sampling_rate_hz);
    [~, thetaDotPower] = ComputeSignalPsd(trialData.theta_dot, trialData.sampling_rate_hz);

    figureHandle = figure('Color', 'w', ...
        'Name', sprintf('Representative PSD - P%d - %s - Trial %d', ...
        trialData.participant_id, trialData.condition_name, trialData.trial_index));
    tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

    nexttile;
    plotPsdAxis(accelFrequency, mlPower, 'ML Acceleration PSD', 'PSD ((m/s^2)^2/Hz)', [0.10, 0.35, 0.75]);

    nexttile;
    plotPsdAxis(accelFrequency, apPower, 'AP Acceleration PSD', 'PSD ((m/s^2)^2/Hz)', [0.80, 0.28, 0.16]);

    nexttile;
    plotPsdAxis(angleFrequency, thetaPower, 'Theta PSD', 'PSD (theta^2/Hz)', [0.24, 0.43, 0.82]);

    nexttile;
    plotPsdAxis(angleFrequency, thetaDotPower, 'Theta-Dot PSD', 'PSD (theta-dot^2/Hz)', [0.86, 0.46, 0.21]);

    sgtitle(createFigureTitle(trialData), 'FontWeight', 'bold');
end

function figureHandle = plotCombinedFigure(trialData)
% Plot a combined representative-trial summary.

    [accelEllipseX, accelEllipseY] = computeEllipseCoordinates(trialData.ml_accel, trialData.ap_accel);
    [angleEllipseX, angleEllipseY] = computeEllipseCoordinates(trialData.theta, trialData.theta_dot);

    figureHandle = figure('Color', 'w', ...
        'Name', sprintf('Representative Trial Summary - P%d - %s - Trial %d', ...
        trialData.participant_id, trialData.condition_name, trialData.trial_index));
    tiledlayout(3, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

    nexttile;
    plot(trialData.time_sec, trialData.ml_accel, 'LineWidth', 1.5, 'Color', [0.10, 0.35, 0.75]);
    grid on;
    box off;
    xlabel('Time (s)');
    ylabel('ML Acceleration (m/s^2)');
    title('ML Acceleration', 'FontWeight', 'bold');

    nexttile;
    plot(trialData.time_sec, trialData.ap_accel, 'LineWidth', 1.5, 'Color', [0.80, 0.28, 0.16]);
    grid on;
    box off;
    xlabel('Time (s)');
    ylabel('AP Acceleration (m/s^2)');
    title('AP Acceleration', 'FontWeight', 'bold');

    nexttile;
    plot(trialData.time_sec, trialData.theta, 'LineWidth', 1.5, 'Color', [0.24, 0.43, 0.82]);
    grid on;
    box off;
    xlabel('Time (s)');
    ylabel('\theta');
    title('\theta', 'FontWeight', 'bold');

    nexttile;
    plot(trialData.time_sec, trialData.theta_dot, 'LineWidth', 1.5, 'Color', [0.86, 0.46, 0.21]);
    grid on;
    box off;
    xlabel('Time (s)');
    ylabel('\theta-dot');
    title('\theta-dot', 'FontWeight', 'bold');

    nexttile;
    plot(trialData.ml_accel, trialData.ap_accel, '.', 'Color', [0.55, 0.55, 0.55], 'MarkerSize', 8);
    hold on;
    if all(isfinite(accelEllipseX)) && all(isfinite(accelEllipseY))
        plot(accelEllipseX, accelEllipseY, 'k-', 'LineWidth', 1.8);
    end
    grid on;
    box off;
    xlabel('ML Acceleration (m/s^2)');
    ylabel('AP Acceleration (m/s^2)');
    title('Acceleration Stabilogram', 'FontWeight', 'bold');

    nexttile;
    plot(trialData.theta, trialData.theta_dot, '.', 'Color', [0.55, 0.55, 0.55], 'MarkerSize', 8);
    hold on;
    if all(isfinite(angleEllipseX)) && all(isfinite(angleEllipseY))
        plot(angleEllipseX, angleEllipseY, 'k-', 'LineWidth', 1.8);
    end
    grid on;
    box off;
    xlabel('\theta');
    ylabel('\theta-dot');
    title('\theta / \theta-dot Plane', 'FontWeight', 'bold');

    sgtitle(createFigureTitle(trialData), 'FontWeight', 'bold');
end

function plotPsdAxis(frequencyVector, powerVector, panelTitle, yLabelText, lineColor)
% Plot one PSD axis with log-scaled power.

    validMask = isfinite(frequencyVector) & isfinite(powerVector) & powerVector > 0;
    if ~any(validMask)
        warning('PlotRepresentativeTrial:EmptyPsd', ...
            'No valid PSD samples were available for %s.', panelTitle);
        return;
    end

    plot(frequencyVector(validMask), powerVector(validMask), ...
        'LineWidth', 1.6, 'Color', lineColor);
    grid on;
    box off;
    set(gca, 'YScale', 'log', 'FontSize', 11, 'LineWidth', 1.0);
    xlabel('Frequency (Hz)');
    ylabel(yLabelText);
    title(panelTitle, 'FontWeight', 'bold');
end

function titleText = createFigureTitle(trialData)
% Create a shared representative-trial figure title.

    titleText = sprintf('Participant %d | %s | Trial %d', ...
        trialData.participant_id, trialData.condition_name, trialData.trial_index);
end
