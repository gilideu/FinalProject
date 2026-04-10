% runAnalysis Example workflow for incremental loading, metric computation,
% and visualization for the balance experiment dataset.

mainFolder = pwd;
saveFolder = fullfile(mainFolder, 'analysis_output');

experimentData = UpdateExperimentData(mainFolder, saveFolder);
experimentData = ComputeMetrics(experimentData, saveFolder);

bguData = experimentData.BGU;
adiNegevData = experimentData.ADI_NEGEV;

% Print a console summary for one participant.
DisplayParticipantMetrics(bguData, 1001);
if ~isempty(adiNegevData)
    DisplayParticipantMetrics(adiNegevData, 9001);
end

% Generate a representative single-trial figure.
PlotRepresentativeTrial(bguData, 1001, 'NoFeedback', 1);
PlotRepresentativeTrial(bguData, 1001, 'NoFeedback', 1, 'angle');
PlotRepresentativeTrial(bguData, 1001, 'NoFeedback', 1, 'psd');

% Compare two representative trials side by side.
selectionA = struct( ...
    'participantIdentifier', 1001, ...
    'conditionName', 'NoFeedback', ...
    'trialIndex', 1);
selectionB = struct( ...
    'participantIdentifier', 1001, ...
    'conditionName', 'Continuous', ...
    'trialIndex', 1);
PlotRepresentativeComparison(bguData, selectionA, selectionB);
PlotRepresentativeComparison(bguData, selectionA, selectionB, 'angle');

PlotThetaThetaDotPlane(bguData, 1001, 'DelayIntermittent', 5);

% Group-level figures are run separately for each experiment.
PlotGroupMetrics(bguData);
PlotGroupAngleMetrics(bguData);
PlotGroupPsd(bguData, {'ML_acceleration', 'theta'});
PlotNormalizedEffects(bguData);

if ~isempty(adiNegevData)
    PlotGroupMetrics(adiNegevData);
    PlotGroupAngleMetrics(adiNegevData);
    PlotGroupPsd(adiNegevData, {'ML_acceleration', 'theta'});
    PlotNormalizedEffects(adiNegevData);
end

% Participant-level summary table and plot.
participantSummaryTable = ParticipantSummaryTable(bguData, 1001);
disp(participantSummaryTable);
PlotParticipantConditionSummary(bguData, 1001);
