function figureHandle = PlotParticipantConditionSummary(experimentData, participantIdentifier)
% PlotParticipantConditionSummary Plot condition-level summaries for one participant.

    summaryTable = ParticipantSummaryTable(experimentData, participantIdentifier);
    participantID = summaryTable.participant_id(1);

    figureHandle = figure('Color', 'w', ...
        'Name', sprintf('Participant Summary - %d', participantID));
    tiledlayout(1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');

    plotMetric(summaryTable.condition_name, summaryTable.ML_RMS_mean, ...
        'ML RMS', 'ML RMS (m/s^2)', [0.14, 0.39, 0.73]);
    plotMetric(summaryTable.condition_name, summaryTable.AP_RMS_mean, ...
        'AP RMS', 'AP RMS (m/s^2)', [0.82, 0.35, 0.18]);
    plotMetric(summaryTable.condition_name, summaryTable.Ellipse95_mean, ...
        '95% Ellipse Area', 'Ellipse Area ((m/s^2)^2)', [0.24, 0.60, 0.34]);

    sgtitle(sprintf('Participant %d Condition Summary', participantID), ...
        'FontWeight', 'bold');
end

function plotMetric(conditionNames, values, panelTitle, yLabelText, barColor)
% Plot one participant summary metric panel.

    nexttile;
    bar(values, 0.72, 'FaceColor', barColor, 'EdgeColor', 'none');
    grid on;
    xticks(1:numel(conditionNames));
    xticklabels(cellstr(conditionNames));
    xtickangle(35);
    ylabel(yLabelText);
    title(panelTitle);
end
