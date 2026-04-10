function figureHandle = PlotThetaThetaDotPlane( ...
    experimentData, participantIdentifier, conditionName, trialIndex, alpha, showStabilityRegion)
% PlotThetaThetaDotPlane Plot theta/theta-dot trajectory with the stability region.

    if nargin < 5 || isempty(alpha)
        alpha = -0.4;
    end
    if nargin < 6 || isempty(showStabilityRegion)
        showStabilityRegion = true;
    end

    figureHandle = [];

    try
        trialData = extractTrialData(experimentData, participantIdentifier, conditionName, trialIndex);
    catch exception
        warning('PlotThetaThetaDotPlane:UnavailableTrial', ...
            'Could not plot the requested trial: %s', exception.message);
        return;
    end

    participantIndex = findParticipantIndex(experimentData, participantIdentifier);
    participantStruct = experimentData(participantIndex);
    stabilityStruct = GetStabilityRegionParameters(participantStruct, alpha);

    if isempty(trialData.trial_struct.data) || height(trialData.trial_struct.data) == 0
        warning('PlotThetaThetaDotPlane:EmptyTrial', ...
            'Participant %d, condition %s, trial %d has no data to plot.', ...
            trialData.participant_id, trialData.condition_name, trialData.trial_index);
        return;
    end

    figureHandle = figure('Color', 'w', ...
        'Name', sprintf('Theta Theta-Dot Plane - P%d - %s - Trial %d', ...
        trialData.participant_id, trialData.condition_name, trialData.trial_index));
    axesHandle = axes('Parent', figureHandle);
    hold(axesHandle, 'on');

    thetaValues = trialData.theta;
    thetaDotValues = trialData.theta_dot;
    axisLimits = calculateAxisLimits(thetaValues, thetaDotValues, stabilityStruct);

    stabilityMaskData = [];
    if showStabilityRegion
        stabilityMaskData = plotStabilityRegionBackground(axesHandle, axisLimits, stabilityStruct);
    end

    plot(axesHandle, thetaValues, thetaDotValues, '-', ...
        'Color', [0.00, 0.10, 1.00], 'LineWidth', 1.4);

    if showStabilityRegion && ~isempty(stabilityMaskData)
        plotStabilityRegionBoundary(axesHandle, stabilityMaskData);
    end

    xlim(axesHandle, axisLimits(1:2));
    ylim(axesHandle, axisLimits(3:4));
    grid(axesHandle, 'on');
    box(axesHandle, 'on');
    xlabel(axesHandle, '\theta');
    ylabel(axesHandle, '\theta-dot');
    title(axesHandle, 'Theta / Theta-Dot Plane with Stability Region', 'FontWeight', 'bold');
    set(axesHandle, 'FontSize', 11, 'LineWidth', 1.0);
end

function axisLimits = calculateAxisLimits(thetaValues, thetaDotValues, stabilityStruct)
% Calculate padded axis limits for the theta/theta-dot plane.

    thetaLimit = max([max(abs(thetaValues), [], 'omitnan'), 1.3 * stabilityStruct.theta_SD]);
    thetaDotLimit = max([max(abs(thetaDotValues), [], 'omitnan'), 1.3 * stabilityStruct.theta_dot_SD]);

    if ~isfinite(thetaLimit) || thetaLimit == 0
        thetaLimit = 1;
    end
    if ~isfinite(thetaDotLimit) || thetaDotLimit == 0
        thetaDotLimit = 1;
    end

    axisLimits = 1.15 * [-thetaLimit, thetaLimit, -thetaDotLimit, thetaDotLimit];
end

function stabilityMaskData = plotStabilityRegionBackground(axesHandle, axisLimits, stabilityStruct)
% Plot the stable region background and return mask data for the boundary.

    stabilityMaskData = [];

    if ~isfinite(stabilityStruct.theta_SD) || stabilityStruct.theta_SD <= 0 || ...
            ~isfinite(stabilityStruct.theta_dot_SD) || stabilityStruct.theta_dot_SD <= 0
        return;
    end

    gridN = 300;
    thetaGrid = linspace(axisLimits(1), axisLimits(2), gridN);
    thetaDotGrid = linspace(axisLimits(3), axisLimits(4), gridN);
    [thetaMesh, thetaDotMesh] = meshgrid(thetaGrid, thetaDotGrid);

    ellipseMask = (thetaMesh ./ stabilityStruct.theta_SD).^2 + ...
        (thetaDotMesh ./ stabilityStruct.theta_dot_SD).^2 <= 1;
    linearMask = thetaMesh .* (thetaDotMesh - stabilityStruct.alpha .* thetaMesh) < 0;
    stableMask = ellipseMask | linearMask;

    stableImage = ones(gridN, gridN, 3);
    stableImage(:, :, 1) = 0.88 * stableMask + stableImage(:, :, 1) .* ~stableMask;
    stableImage(:, :, 2) = 0.88 * stableMask + stableImage(:, :, 2) .* ~stableMask;
    stableImage(:, :, 3) = 0.88 * stableMask + stableImage(:, :, 3) .* ~stableMask;

    imageHandle = image(axesHandle, thetaGrid, thetaDotGrid, stableImage, ...
        'AlphaData', 0.45 * stableMask);
    set(axesHandle, 'YDir', 'normal');
    uistack(imageHandle, 'bottom');

    stabilityMaskData = struct( ...
        'thetaGrid', thetaGrid, ...
        'thetaDotGrid', thetaDotGrid, ...
        'stableMask', stableMask);
end

function plotStabilityRegionBoundary(axesHandle, stabilityMaskData)
% Plot the stable-region boundary above the trajectory.

    contour(axesHandle, ...
        stabilityMaskData.thetaGrid, ...
        stabilityMaskData.thetaDotGrid, ...
        double(stabilityMaskData.stableMask), ...
        [0.5, 0.5], ...
        'LineColor', [1.00, 0.00, 0.00], ...
        'LineStyle', '--', ...
        'LineWidth', 2.4);
end
