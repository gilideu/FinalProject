function experimentName = GetExperimentNameFromProtocolID(protocolID)
% GetExperimentNameFromProtocolID Map protocol IDs to project experiments.

    validateattributes(protocolID, {'numeric'}, ...
        {'scalar', 'integer', '>=', 1, '<=', 10}, mfilename, 'protocolID');

    if protocolID >= 1 && protocolID <= 8
        experimentName = 'BGU';
    elseif protocolID == 9 || protocolID == 10
        experimentName = 'ADI_NEGEV';
    else
        error('GetExperimentNameFromProtocolID:UnsupportedProtocol', ...
            'Unsupported protocol ID: %d', protocolID);
    end
end
