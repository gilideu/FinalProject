function DisplayParticipantMetrics(experimentData, participantIdentifier)
% DisplayParticipantMetrics Print participant metadata and computed metrics.
%
%   DisplayParticipantMetrics(experimentData, participantIdentifier) prints
%   a console-friendly summary for one participant. participantIdentifier
%   may be either the array index into experimentData or the participant_id.

    narginchk(2, 2);
    validateattributes(experimentData, {'struct'}, {'nonempty'}, mfilename, 'experimentData');

    participantIndex = findParticipantIndex(experimentData, participantIdentifier);
    participantStruct = experimentData(participantIndex);

    fprintf('\nParticipant Summary\n');
    fprintf('-------------------\n');
    fprintf('participant_id   : %s\n', formatValue(participantStruct.participant_id));
    fprintf('protocol_id      : %s\n', formatValue(participantStruct.protocol_id));
    if isfield(participantStruct, 'experiment_name')
        fprintf('experiment_name  : %s\n', formatText(participantStruct.experiment_name));
    end
    fprintf('folder_name      : %s\n', formatText(participantStruct.folder_name));
    fprintf('date             : %s\n', formatText(participantStruct.date));
    fprintf('THETA_SD         : %s\n', formatValue(participantStruct.THETA_SD));
    fprintf('THETA_DOT_SD     : %s\n', formatValue(participantStruct.THETA_DOT_SD));

    fprintf('\nBaselines\n');
    fprintf('---------\n');
    printBaselineStatus(participantStruct.conditions.Baseline1, 'Baseline1');
    printBaselineStatus(participantStruct.conditions.Baseline2, 'Baseline2');

    fprintf('\nExperimental Conditions\n');
    fprintf('-----------------------\n');

    trialConditions = getTrialConditionList(participantStruct);
    for conditionIndex = 1:numel(trialConditions)
        conditionName = trialConditions{conditionIndex};
        printConditionMetrics(participantStruct.conditions.(conditionName), conditionName);
    end
end

function participantIndex = findParticipantIndex(experimentData, participantIdentifier)
% Resolve a participant identifier as either array index or participant_id.

    if isnumeric(participantIdentifier) && isscalar(participantIdentifier) && ...
            isfinite(participantIdentifier) && participantIdentifier == floor(participantIdentifier)
        numericIdentifier = double(participantIdentifier);

        if numericIdentifier >= 1 && numericIdentifier <= numel(experimentData)
            participantIndex = numericIdentifier;
            return;
        end

        participantIDs = [experimentData.participant_id];
        matchIndex = find(participantIDs == numericIdentifier, 1, 'first');
        if ~isempty(matchIndex)
            participantIndex = matchIndex;
            return;
        end
    end

    error('DisplayParticipantMetrics:ParticipantNotFound', ...
        'Could not find a participant matching identifier: %s', ...
        convertIdentifierToText(participantIdentifier));
end

function printBaselineStatus(baselineStruct, baselineName)
% Print a compact status line for one baseline.

    isLoaded = ~isempty(baselineStruct.data) && height(baselineStruct.data) > 0;
    statusText = ternaryText(isLoaded, 'loaded', 'missing');

    fprintf('%s\n', baselineName);
    fprintf('  status          : %s\n', statusText);
    fprintf('  file_name       : %s\n', formatText(baselineStruct.file_name));
    fprintf('  sample_count    : %s\n', formatValue(baselineStruct.qc.n_samples));
    fprintf('  duration_sec    : %s\n', formatValue(baselineStruct.qc.duration_sec));
    fprintf('  sampling_rate   : %s\n', formatValue(baselineStruct.qc.sampling_rate_estimated));
end

function printConditionMetrics(conditionStruct, conditionName)
% Print trial-level metrics and the condition summary.

    fprintf('\n%s\n', conditionName);
    fprintf('%s\n', repmat('-', 1, numel(conditionName)));

    for trialIndex = 1:numel(conditionStruct.trials)
        trialStruct = conditionStruct.trials(trialIndex);

        fprintf('Trial %d\n', trialStruct.trial_index);
        fprintf('  file_name                : %s\n', formatText(trialStruct.file_name));
        fprintf('  number_of_samples        : %s\n', formatValue(trialStruct.qc.n_samples));
        fprintf('  ML_acceleration_RMS      : %s\n', formatValue(trialStruct.metrics.ML_acceleration_RMS));
        fprintf('  AP_acceleration_RMS      : %s\n', formatValue(trialStruct.metrics.AP_acceleration_RMS));
        fprintf('  Ellipse_95_Sway_Area     : %s\n', formatValue(trialStruct.metrics.Ellipse_95_Sway_Area));
        fprintf('  angle_rms                : %s\n', formatValue(trialStruct.metrics.angle_rms));
        fprintf('  theta_dot_rms            : %s\n', formatValue(trialStruct.metrics.theta_dot_rms));
        fprintf('  angle_ellipse95_area     : %s\n', formatValue(trialStruct.metrics.angle_ellipse95_area));
    end

    summaryStruct = conditionStruct.summary;
    fprintf('Summary\n');
    fprintf('  n_trials                 : %s\n', formatValue(summaryStruct.n_trials));
    fprintf('  ML_acceleration_RMS mean : %s\n', formatValue(summaryStruct.ML_acceleration_RMS.mean));
    fprintf('  ML_acceleration_RMS sd   : %s\n', formatValue(summaryStruct.ML_acceleration_RMS.sd));
    fprintf('  AP_acceleration_RMS mean : %s\n', formatValue(summaryStruct.AP_acceleration_RMS.mean));
    fprintf('  AP_acceleration_RMS sd   : %s\n', formatValue(summaryStruct.AP_acceleration_RMS.sd));
    fprintf('  Ellipse_95_Sway_Area mean: %s\n', formatValue(summaryStruct.Ellipse_95_Sway_Area.mean));
    fprintf('  Ellipse_95_Sway_Area sd  : %s\n', formatValue(summaryStruct.Ellipse_95_Sway_Area.sd));
    fprintf('  angle_rms mean           : %s\n', formatValue(summaryStruct.angle_rms.mean));
    fprintf('  angle_rms sd             : %s\n', formatValue(summaryStruct.angle_rms.sd));
    fprintf('  theta_dot_rms mean       : %s\n', formatValue(summaryStruct.theta_dot_rms.mean));
    fprintf('  theta_dot_rms sd         : %s\n', formatValue(summaryStruct.theta_dot_rms.sd));
    fprintf('  angle_ellipse95_area mean: %s\n', formatValue(summaryStruct.angle_ellipse95_area.mean));
    fprintf('  angle_ellipse95_area sd  : %s\n', formatValue(summaryStruct.angle_ellipse95_area.sd));
    fprintf('  accel_psd bins           : %s\n', formatValue(numel(summaryStruct.accel_psd.frequency)));
    fprintf('  angle_psd bins           : %s\n', formatValue(numel(summaryStruct.angle_psd.frequency)));
end

function trialConditions = getTrialConditionList(participantStruct)
% Return the trial-based conditions present for this participant.

    trialConditions = GetConditionOrder(participantStruct);
end

function textValue = formatValue(value)
% Format numeric or empty values for console output.

    if isempty(value)
        textValue = '[]';
        return;
    end

    if isnumeric(value) || islogical(value)
        if isscalar(value)
            textValue = num2str(value, '%.6g');
        else
            textValue = mat2str(value);
        end
        return;
    end

    if isstring(value) || ischar(value)
        textValue = char(string(value));
        return;
    end

    textValue = '<unprintable>';
end

function textValue = formatText(value)
% Format text fields while preserving empty placeholders.

    if isempty(value)
        textValue = '[]';
    else
        textValue = char(string(value));
    end
end

function textValue = ternaryText(condition, trueText, falseText)
% Small helper to keep display code readable.

    if condition
        textValue = trueText;
    else
        textValue = falseText;
    end
end

function textValue = convertIdentifierToText(participantIdentifier)
% Convert an identifier to text for error messages.

    if isnumeric(participantIdentifier) || islogical(participantIdentifier)
        textValue = mat2str(participantIdentifier);
    elseif ischar(participantIdentifier) || isstring(participantIdentifier)
        textValue = char(string(participantIdentifier));
    else
        textValue = '<unsupported identifier type>';
    end
end
