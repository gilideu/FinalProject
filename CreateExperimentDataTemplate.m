function experimentData = CreateExperimentDataTemplate()
% CreateExperimentDataTemplate Initialize the top-level project structure.

    experimentData = struct( ...
        'BGU', repmat(CreateParticipantTemplate(GetProjectConstants('BGU')), 0, 1), ...
        'ADI_NEGEV', repmat(CreateParticipantTemplate(GetProjectConstants('ADI_NEGEV')), 0, 1));
end
