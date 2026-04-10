function stabilityStruct = GetStabilityRegionParameters(participantStruct, alpha)
% GetStabilityRegionParameters Return stability-region parameters for a participant.

    if nargin < 2 || isempty(alpha)
        alpha = -0.4;
    end

    validateattributes(participantStruct, {'struct'}, {'scalar'}, mfilename, 'participantStruct');

    stabilityStruct = struct( ...
        'theta_SD', participantStruct.THETA_SD, ...
        'theta_dot_SD', participantStruct.THETA_DOT_SD, ...
        'alpha', alpha);
end
