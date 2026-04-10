% runAnalysis Example workflow for incremental loading, metric computation,
% and visualization for the balance experiment dataset.

mainFolder = pwd;
saveFolder = fullfile(mainFolder, 'analysis_output');

experimentData = UpdateExperimentData(mainFolder, saveFolder);
experimentData = ComputeMetrics(experimentData, saveFolder);

% Print a console summary for one participant.
DisplayParticipantMetrics(experimentData, 1001);

% Generate a representative single-trial figure.
PlotRepresentativeTrial(experimentData, 1001, 'NoFeedback', 1);
PlotRepresentativeTrial(experimentData, 1001, 'NoFeedback', 1, 'angle');
PlotRepresentativeTrial(experimentData, 1001, 'NoFeedback', 1, 'psd');

% Compare two representative trials side by side.
selectionA = struct( ...
    'participantIdentifier', 1001, ...
    'conditionName', 'NoFeedback', ...
    'trialIndex', 1);
selectionB = struct( ...
    'participantIdentifier', 1001, ...
    'conditionName', 'Continuous', ...
    'trialIndex', 1);
PlotRepresentativeComparison(experimentData, selectionA, selectionB);
PlotRepresentativeComparison(experimentData, selectionA, selectionB, 'angle');

PlotThetaThetaDotPlane(experimentData, 1001, 'DelayIntermittent', 5);

% Group-level figures.
PlotGroupMetrics(experimentData);
PlotGroupAngleMetrics(experimentData);
PlotGroupPsd(experimentData, {'ML_acceleration', 'theta'});
PlotNormalizedEffects(experimentData);

% Participant-level summary table and plot.
participantSummaryTable = ParticipantSummaryTable(experimentData, 1001);
disp(participantSummaryTable);
PlotParticipantConditionSummary(experimentData, 1001);
