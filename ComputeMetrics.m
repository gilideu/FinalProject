function experimentData = ComputeMetrics(experimentData, saveFolder)
% ComputeMetrics Compute trial metrics for experimental conditions only.
%
%   experimentData = ComputeMetrics(experimentData, saveFolder) computes
%   trial-level metrics for the non-baseline conditions, updates condition
%   summaries across valid trials only, and saves experimentData.mat into
%   saveFolder.

    narginchk(2, 2);
    validateattributes(experimentData, {'struct'}, {}, mfilename, 'experimentData');

    if ~(ischar(saveFolder) || isstring(saveFolder))
        error('ComputeMetrics:InvalidSaveFolderType', ...
            'saveFolder must be a character vector or string scalar.');
    end
    saveFolder = char(string(saveFolder));

    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    experimentData = UpgradeExperimentDataSchema(experimentData);

    if isProjectExperimentData(experimentData)
        experimentData.BGU = computeParticipantArrayMetrics(experimentData.BGU);
        experimentData.ADI_NEGEV = computeParticipantArrayMetrics(experimentData.ADI_NEGEV);
        save(fullfile(saveFolder, 'experimentData.mat'), 'experimentData');
        return;
    end

    experimentData = computeParticipantArrayMetrics(experimentData);

    save(fullfile(saveFolder, 'experimentData.mat'), 'experimentData');
end

function participantArray = computeParticipantArrayMetrics(participantArray)
% Compute metrics for one experiment-specific participant array.

    trialConditions = GetConditionOrder(participantArray);

    for participantIndex = 1:numel(participantArray)
        for conditionIndex = 1:numel(trialConditions)
            conditionName = trialConditions{conditionIndex};
            if ~isfield(participantArray(participantIndex).conditions, conditionName)
                continue;
            end

            [updatedCondition, numberOfValidTrials] = computeConditionMetrics( ...
                participantArray(participantIndex), ...
                participantArray(participantIndex).conditions.(conditionName), ...
                conditionName);

            updatedCondition.summary.n_trials = numberOfValidTrials;
            participantArray(participantIndex).conditions.(conditionName) = updatedCondition;
        end
    end
end

function isProjectData = isProjectExperimentData(experimentData)
% Detect the separated top-level project structure.

    isProjectData = isscalar(experimentData) && ...
        isfield(experimentData, 'BGU') && isfield(experimentData, 'ADI_NEGEV');
end

function [conditionStruct, numberOfValidTrials] = computeConditionMetrics( ...
    participantStruct, conditionStruct, conditionName)
% Compute all metrics for one condition and update the summary.

    metricArrays = initializeScalarMetricArrays(numel(conditionStruct.trials));
    accelPsdTrials = repmat(createAccelerationPsdTemplate(), 1, numel(conditionStruct.trials));
    anglePsdTrials = repmat(createAnglePsdTemplate(), 1, numel(conditionStruct.trials));

    for trialIndex = 1:numel(conditionStruct.trials)
        trialStruct = conditionStruct.trials(trialIndex);
        dataTable = trialStruct.data;

        if isempty(dataTable) || height(dataTable) == 0
            continue;
        end

        [columnsAvailable, missingColumns] = areMetricColumnsAvailable(dataTable);
        if ~columnsAvailable
            warning('ComputeMetrics:MissingMetricColumns', ...
                ['Skipping participant %d, condition %s, trial %d because ', ...
                 'required metric columns are missing: %s'], ...
                participantStruct.participant_id, ...
                conditionName, ...
                trialIndex, ...
                strjoin(missingColumns, ', '));
            continue;
        end

        trialMetrics = computeMetricsFromTable(dataTable);
        conditionStruct.trials(trialIndex).metrics = trialMetrics;

        metricArrays.ML_acceleration_RMS(trialIndex) = trialMetrics.ML_acceleration_RMS;
        metricArrays.AP_acceleration_RMS(trialIndex) = trialMetrics.AP_acceleration_RMS;
        metricArrays.Ellipse_95_Sway_Area(trialIndex) = trialMetrics.Ellipse_95_Sway_Area;
        metricArrays.angle_rms(trialIndex) = trialMetrics.angle_rms;
        metricArrays.theta_dot_rms(trialIndex) = trialMetrics.theta_dot_rms;
        metricArrays.angle_ellipse95_area(trialIndex) = trialMetrics.angle_ellipse95_area;
        accelPsdTrials(trialIndex) = trialMetrics.accel_psd;
        anglePsdTrials(trialIndex) = trialMetrics.angle_psd;
    end

    conditionStruct.summary = createSummaryFromValues(metricArrays, accelPsdTrials, anglePsdTrials);
    numberOfValidTrials = sum(isfinite(metricArrays.ML_acceleration_RMS) & ...
        isfinite(metricArrays.AP_acceleration_RMS) & ...
        isfinite(metricArrays.Ellipse_95_Sway_Area));
    conditionStruct.summary.n_trials = numberOfValidTrials;
end

function metricArrays = initializeScalarMetricArrays(numberOfTrials)
% Initialize scalar metric arrays for one condition.

    metricArrays = struct( ...
        'ML_acceleration_RMS', nan(1, numberOfTrials), ...
        'AP_acceleration_RMS', nan(1, numberOfTrials), ...
        'Ellipse_95_Sway_Area', nan(1, numberOfTrials), ...
        'angle_rms', nan(1, numberOfTrials), ...
        'theta_dot_rms', nan(1, numberOfTrials), ...
        'angle_ellipse95_area', nan(1, numberOfTrials));
end

function summaryStruct = createSummaryFromValues(metricArrays, accelPsdTrials, anglePsdTrials)
% Create the summary struct from per-trial metrics.

    summaryStruct = createSummaryTemplate();
    scalarMetricNames = fieldnames(metricArrays);

    for metricIndex = 1:numel(scalarMetricNames)
        metricName = scalarMetricNames{metricIndex};
        summaryStruct.(metricName).mean = computeMeanOmitNan(metricArrays.(metricName));
        summaryStruct.(metricName).sd = computeStdOmitNan(metricArrays.(metricName));
    end

    summaryStruct.accel_psd = summarizeAccelerationPsd(accelPsdTrials);
    summaryStruct.angle_psd = summarizeAnglePsd(anglePsdTrials);
end

function summaryStruct = createSummaryTemplate()
% Match the summary template required by the project.

    emptyMetricSummary = struct('mean', [], 'sd', []);
    summaryStruct = struct( ...
        'ML_acceleration_RMS', emptyMetricSummary, ...
        'AP_acceleration_RMS', emptyMetricSummary, ...
        'Ellipse_95_Sway_Area', emptyMetricSummary, ...
        'angle_rms', emptyMetricSummary, ...
        'theta_dot_rms', emptyMetricSummary, ...
        'angle_ellipse95_area', emptyMetricSummary, ...
        'accel_psd', createAccelerationPsdSummaryTemplate(), ...
        'angle_psd', createAnglePsdSummaryTemplate(), ...
        'n_trials', []);
end

function metricsStruct = computeMetricsFromTable(dataTable)
% Compute all requested metrics from one trial table.

    samplingRate = EstimateSamplingRateFromMs(dataTable.ms);
    [accelFrequency, mlPower] = ComputeSignalPsd(dataTable.ML_accel_calibrated, samplingRate);
    [~, apPower] = ComputeSignalPsd(dataTable.AP_accel_calibrated, samplingRate);
    [angleFrequency, thetaPower] = ComputeSignalPsd(dataTable.roll_angle_calibrated, samplingRate);
    [~, thetaDotPower] = ComputeSignalPsd(dataTable.x_gyro_calibrated, samplingRate);

    metricsStruct = struct( ...
        'ML_acceleration_RMS', RMS(dataTable.ML_accel_calibrated), ...
        'AP_acceleration_RMS', RMS(dataTable.AP_accel_calibrated), ...
        'Ellipse_95_Sway_Area', Ellipse95SwayArea( ...
            dataTable.ML_accel_calibrated, ...
            dataTable.AP_accel_calibrated), ...
        'angle_rms', RMS(dataTable.roll_angle_calibrated), ...
        'theta_dot_rms', RMS(dataTable.x_gyro_calibrated), ...
        'angle_ellipse95_area', Ellipse95SwayArea( ...
            dataTable.roll_angle_calibrated, ...
            dataTable.x_gyro_calibrated), ...
        'accel_psd', struct( ...
            'frequency', accelFrequency, ...
            'ML_power', mlPower, ...
            'AP_power', apPower), ...
        'angle_psd', struct( ...
            'frequency', angleFrequency, ...
            'theta_power', thetaPower, ...
            'theta_dot_power', thetaDotPower));
end

function [isAvailable, missingColumns] = areMetricColumnsAvailable(dataTable)
% Check whether the columns required for metric computation exist.

    requiredMetricColumns = { ...
        'ms', ...
        'ML_accel_calibrated', ...
        'AP_accel_calibrated', ...
        'roll_angle_calibrated', ...
        'x_gyro_calibrated'};
    variableNames = dataTable.Properties.VariableNames;
    missingMask = ~ismember(requiredMetricColumns, variableNames);
    missingColumns = requiredMetricColumns(missingMask);
    isAvailable = isempty(missingColumns);
end

function value = RMS(signalVector)
% Compute root mean square while ignoring NaN values.

    validateattributes(signalVector, {'numeric'}, {}, mfilename, 'signalVector');

    signalVector = signalVector(:);
    signalVector = signalVector(~isnan(signalVector));

    if isempty(signalVector)
        value = NaN;
        return;
    end

    value = sqrt(mean(signalVector .^ 2));
end

function ellipseArea = Ellipse95SwayArea(xValues, yValues)
% Compute the 95% sway ellipse area from the covariance eigenvalues.

    validateattributes(xValues, {'numeric'}, {}, mfilename, 'xValues');
    validateattributes(yValues, {'numeric'}, {}, mfilename, 'yValues');

    xValues = xValues(:);
    yValues = yValues(:);

    validMask = ~(isnan(xValues) | isnan(yValues));
    xValues = xValues(validMask);
    yValues = yValues(validMask);

    if numel(xValues) < 2 || numel(yValues) < 2
        ellipseArea = NaN;
        return;
    end

    covarianceMatrix = cov(xValues, yValues);
    eigenValues = eig(covarianceMatrix);
    eigenValues = max(eigenValues, 0);

    ellipseArea = pi * sqrt(prod(eigenValues)) * (1.96 ^ 2);
end

function psdSummary = summarizeAccelerationPsd(psdTrials)
% Summarize acceleration PSD values across trials.

    psdSummary = createAccelerationPsdSummaryTemplate();
    [frequency, mlPowerMatrix] = collectPsdField(psdTrials, 'frequency', 'ML_power');
    [~, apPowerMatrix] = collectPsdField(psdTrials, 'frequency', 'AP_power');

    psdSummary.frequency = frequency;
    psdSummary.ML_mean_power = mean(mlPowerMatrix, 2, 'omitnan');
    psdSummary.ML_sd_power = std(mlPowerMatrix, 0, 2, 'omitnan');
    psdSummary.AP_mean_power = mean(apPowerMatrix, 2, 'omitnan');
    psdSummary.AP_sd_power = std(apPowerMatrix, 0, 2, 'omitnan');
end

function psdSummary = summarizeAnglePsd(psdTrials)
% Summarize angular PSD values across trials.

    psdSummary = createAnglePsdSummaryTemplate();
    [frequency, thetaPowerMatrix] = collectPsdField(psdTrials, 'frequency', 'theta_power');
    [~, thetaDotPowerMatrix] = collectPsdField(psdTrials, 'frequency', 'theta_dot_power');

    psdSummary.frequency = frequency;
    psdSummary.theta_mean_power = mean(thetaPowerMatrix, 2, 'omitnan');
    psdSummary.theta_sd_power = std(thetaPowerMatrix, 0, 2, 'omitnan');
    psdSummary.theta_dot_mean_power = mean(thetaDotPowerMatrix, 2, 'omitnan');
    psdSummary.theta_dot_sd_power = std(thetaDotPowerMatrix, 0, 2, 'omitnan');
end

function [referenceFrequency, powerMatrix] = collectPsdField(psdTrials, frequencyFieldName, powerFieldName)
% Collect PSD vectors across trials using a shared frequency grid.

    referenceFrequency = [];
    powerMatrix = NaN(0, numel(psdTrials));

    for trialIndex = 1:numel(psdTrials)
        currentFrequency = psdTrials(trialIndex).(frequencyFieldName);
        currentPower = psdTrials(trialIndex).(powerFieldName);

        if isempty(currentFrequency) || isempty(currentPower)
            continue;
        end

        currentFrequency = currentFrequency(:);
        currentPower = currentPower(:);

        if isempty(referenceFrequency)
            referenceFrequency = currentFrequency;
            powerMatrix = NaN(numel(referenceFrequency), numel(psdTrials));
        end

        if numel(currentFrequency) ~= numel(referenceFrequency) || ...
                any(abs(currentFrequency - referenceFrequency) > max(eps(referenceFrequency), 1e-12))
            warning('ComputeMetrics:InconsistentPsdFrequency', ...
                'Skipping a PSD trial because the frequency vector does not match the reference grid.');
            continue;
        end

        powerMatrix(:, trialIndex) = currentPower;
    end
end

function value = computeMeanOmitNan(values)
% Compute the mean while omitting NaN values.

    validValues = values(~isnan(values));
    if isempty(validValues)
        value = NaN;
    else
        value = mean(validValues);
    end
end

function value = computeStdOmitNan(values)
% Compute the standard deviation while omitting NaN values.

    validValues = values(~isnan(values));
    if isempty(validValues)
        value = NaN;
    else
        value = std(validValues);
    end
end

function psdStruct = createAccelerationPsdTemplate()
% Create the PSD template for acceleration signals.

    psdStruct = struct( ...
        'frequency', [], ...
        'ML_power', [], ...
        'AP_power', []);
end

function psdStruct = createAnglePsdTemplate()
% Create the PSD template for angular signals.

    psdStruct = struct( ...
        'frequency', [], ...
        'theta_power', [], ...
        'theta_dot_power', []);
end

function psdSummaryStruct = createAccelerationPsdSummaryTemplate()
% Create the summary template for acceleration PSD values.

    psdSummaryStruct = struct( ...
        'frequency', [], ...
        'ML_mean_power', [], ...
        'ML_sd_power', [], ...
        'AP_mean_power', [], ...
        'AP_sd_power', []);
end

function psdSummaryStruct = createAnglePsdSummaryTemplate()
% Create the summary template for angular PSD values.

    psdSummaryStruct = struct( ...
        'frequency', [], ...
        'theta_mean_power', [], ...
        'theta_sd_power', [], ...
        'theta_dot_mean_power', [], ...
        'theta_dot_sd_power', []);
end
