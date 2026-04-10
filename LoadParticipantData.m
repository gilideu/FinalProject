function participantStruct = LoadParticipantData(folderPath, folderName, constants)
% LoadParticipantData Load one participant folder into the standard struct.

    narginchk(3, 3);

    if ~isfolder(folderPath)
        error('LoadParticipantData:FolderNotFound', ...
            'Participant folder does not exist: %s', folderPath);
    end

    [participantID, protocolID, dateString] = ParseParticipantFolderName(folderName);

    participantStruct = CreateParticipantTemplate(constants);
    participantStruct.participant_id = participantID;
    participantStruct.protocol_id = protocolID;
    participantStruct.experiment_name = constants.experimentName;
    participantStruct.folder_name = folderName;
    participantStruct.date = dateString;

    statusFilePath = fullfile(folderPath, 'Status.json');
    statusData = readRequiredStatusFile(statusFilePath, folderName);
    participantStruct.THETA_SD = statusData.THETA_SD;
    participantStruct.THETA_DOT_SD = statusData.THETA_DOT_SD;

    for baselineIndex = 1:numel(constants.baselineConditions)
        conditionName = constants.baselineConditions{baselineIndex};
        fileName = sprintf('%s.csv', conditionName);
        filePath = fullfile(folderPath, fileName);
        participantStruct.conditions.(conditionName) = ...
            readBaselineFile(filePath, fileName, constants);
    end

    for conditionIndex = 1:numel(constants.trialConditions)
        conditionName = constants.trialConditions{conditionIndex};
        participantStruct.conditions.(conditionName) = ...
            readTrialCondition(folderPath, conditionName, constants);
    end
end

function statusData = readRequiredStatusFile(statusFilePath, folderName)
% Read and validate the required Status.json file.

    if ~isfile(statusFilePath)
        error('LoadParticipantData:MissingStatusFile', ...
            'Missing Status.json for participant folder: %s', folderName);
    end

    try
        statusData = jsondecode(fileread(statusFilePath));
    catch readException
        error('LoadParticipantData:InvalidStatusFile', ...
            'Could not read Status.json for participant folder %s: %s', ...
            folderName, readException.message);
    end

    if ~isfield(statusData, 'THETA_SD')
        error('LoadParticipantData:MissingThetaSD', ...
            'THETA_SD is missing in Status.json for participant folder: %s', ...
            folderName);
    end

    if ~isfield(statusData, 'THETA_DOT_SD')
        error('LoadParticipantData:MissingThetaDotSD', ...
            'THETA_DOT_SD is missing in Status.json for participant folder: %s', ...
            folderName);
    end
end

function baselineStruct = readBaselineFile(filePath, fileName, constants)
% Read one baseline file while preserving empty metric fields.

    baselineStruct = createBaselineTemplate();
    baselineStruct.file_name = fileName;

    if ~isfile(filePath)
        warning('LoadParticipantData:MissingBaselineFile', ...
            'Missing baseline file: %s', filePath);
        baselineStruct.qc.required_columns_present = false;
        baselineStruct.qc.missing_required_columns = constants.requiredColumns;
        return;
    end

    baselineStruct = populateFileStruct(baselineStruct, filePath, constants);
end

function conditionStruct = readTrialCondition(folderPath, conditionName, constants)
% Read all trial files for one condition.

    conditionStruct = createTrialConditionTemplate(constants.numberOfTrials);

    for trialArrayIndex = 1:constants.numberOfTrials
        fileTrialIndex = trialArrayIndex - 1;
        fileName = sprintf('%s_%d.csv', conditionName, fileTrialIndex);
        filePath = fullfile(folderPath, fileName);

        trialStruct = createTrialTemplate();
        trialStruct.trial_index = trialArrayIndex;
        trialStruct.file_name = fileName;

        if ~isfile(filePath)
            warning('LoadParticipantData:MissingTrialFile', ...
                'Missing trial file: %s', filePath);
            trialStruct.qc.required_columns_present = false;
            trialStruct.qc.missing_required_columns = constants.requiredColumns;
            conditionStruct.trials(trialArrayIndex) = trialStruct;
            continue;
        end

        trialStruct = populateFileStruct(trialStruct, filePath, constants);
        conditionStruct.trials(trialArrayIndex) = trialStruct;
    end
end

function fileStruct = populateFileStruct(fileStruct, filePath, constants)
% Read a CSV file, convert units, and populate QC metadata.

    dataTable = readExperimentCsv(filePath);
    [requiredPresent, missingColumns] = ...
        checkRequiredColumns(dataTable, constants.requiredColumns);
    dataTable = convertAccelerationUnits( ...
        dataTable, constants.accelerationColumns, constants.g_to_mps2);

    fileStruct.data = dataTable;
    fileStruct.qc.required_columns_present = requiredPresent;
    fileStruct.qc.missing_required_columns = missingColumns;
    fileStruct.qc.n_samples = height(dataTable);
    fileStruct.qc.duration_sec = estimateDurationSec(dataTable);
    fileStruct.qc.sampling_rate_estimated = estimateSamplingRate(dataTable);
end

function dataTable = readExperimentCsv(filePath)
% Read a participant CSV file with clear error handling.

    try
        dataTable = readtable(filePath);
    catch readException
        error('LoadParticipantData:CsvReadFailed', ...
            'Could not read CSV file %s: %s', filePath, readException.message);
    end

    if ~istable(dataTable)
        error('LoadParticipantData:InvalidCsvOutput', ...
            'The file %s did not produce a valid MATLAB table.', filePath);
    end
end

function [requiredPresent, missingColumns] = checkRequiredColumns(dataTable, requiredColumns)
% Check whether all required columns exist in a data table.

    validateattributes(dataTable, {'table'}, {}, mfilename, 'dataTable');

    variableNames = dataTable.Properties.VariableNames;
    missingMask = ~ismember(requiredColumns, variableNames);
    missingColumns = requiredColumns(missingMask);
    requiredPresent = isempty(missingColumns);
end

function dataTable = convertAccelerationUnits(dataTable, accelerationColumns, gToMps2)
% Convert selected acceleration variables from g to m/s^2.

    for columnIndex = 1:numel(accelerationColumns)
        variableName = accelerationColumns{columnIndex};

        if ~ismember(variableName, dataTable.Properties.VariableNames)
            continue;
        end

        if ~isnumeric(dataTable.(variableName))
            warning('LoadParticipantData:NonNumericAccelerationColumn', ...
                'Skipping unit conversion for non-numeric column %s.', variableName);
            continue;
        end

        dataTable.(variableName) = dataTable.(variableName) .* gToMps2;
    end
end

function durationSec = estimateDurationSec(dataTable)
% Estimate recording duration from the ms column when possible.

    durationSec = [];

    if ~ismember('ms', dataTable.Properties.VariableNames) || height(dataTable) < 2
        return;
    end

    if ~isnumeric(dataTable.ms)
        warning('LoadParticipantData:NonNumericMsColumn', ...
            'Could not estimate duration because the ms column is not numeric.');
        return;
    end

    durationMs = dataTable.ms(end) - dataTable.ms(1);
    if ~isfinite(durationMs)
        return;
    end

    durationSec = durationMs ./ 1000;
end

function samplingRate = estimateSamplingRate(dataTable)
% Estimate sample rate from the ms column when possible.

    samplingRate = [];

    if ~ismember('ms', dataTable.Properties.VariableNames) || height(dataTable) < 2
        return;
    end

    if ~isnumeric(dataTable.ms)
        warning('LoadParticipantData:NonNumericMsColumn', ...
            'Could not estimate sampling rate because the ms column is not numeric.');
        return;
    end

    deltaMs = diff(dataTable.ms);
    deltaMs = deltaMs(isfinite(deltaMs) & deltaMs > 0);

    if isempty(deltaMs)
        return;
    end

    samplingRate = 1000 ./ mean(deltaMs);
end

function baselineStruct = createBaselineTemplate()
% Create the required structure for one baseline file.

    baselineStruct = struct( ...
        'file_name', '', ...
        'data', table(), ...
        'metrics', createMetricsTemplate(), ...
        'qc', createQCTemplate());
end

function conditionStruct = createTrialConditionTemplate(numberOfTrials)
% Create the required structure for one trial-based condition.

    emptyTrial = createTrialTemplate();
    conditionStruct = struct( ...
        'trials', repmat(emptyTrial, 1, numberOfTrials), ...
        'summary', createSummaryTemplate());
end

function trialStruct = createTrialTemplate()
% Create the required structure for one trial.

    trialStruct = struct( ...
        'trial_index', [], ...
        'file_name', '', ...
        'data', table(), ...
        'metrics', createMetricsTemplate(), ...
        'qc', createQCTemplate());
end

function metricsStruct = createMetricsTemplate()
% Create the required metrics template with empty values.

    metricsStruct = struct( ...
        'ML_acceleration_RMS', [], ...
        'AP_acceleration_RMS', [], ...
        'Ellipse_95_Sway_Area', [], ...
        'angle_rms', [], ...
        'theta_dot_rms', [], ...
        'angle_ellipse95_area', [], ...
        'accel_psd', createAccelerationPsdTemplate(), ...
        'angle_psd', createAnglePsdTemplate());
end

function summaryStruct = createSummaryTemplate()
% Create the required summary template with empty values.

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

function qcStruct = createQCTemplate()
% Create the required QC template with empty values.

    qcStruct = struct( ...
        'required_columns_present', [], ...
        'missing_required_columns', {{}}, ...
        'n_samples', [], ...
        'duration_sec', [], ...
        'sampling_rate_estimated', []);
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
