function participantIndex = findParticipantIndex(experimentData, participantIdentifier)
% findParticipantIndex Resolve a participant identifier to an array index.

    validateattributes(experimentData, {'struct'}, {'nonempty'}, mfilename, 'experimentData');

    if isnumeric(participantIdentifier) && isscalar(participantIdentifier) && ...
            isfinite(participantIdentifier) && participantIdentifier == floor(participantIdentifier)
        numericIdentifier = double(participantIdentifier);

        if numericIdentifier >= 1 && numericIdentifier <= numel(experimentData)
            participantIndex = numericIdentifier;
            return;
        end

        participantIDs = [experimentData.participant_id];
        participantIndex = find(participantIDs == numericIdentifier, 1, 'first');
        if ~isempty(participantIndex)
            return;
        end
    end

    if ischar(participantIdentifier) || isstring(participantIdentifier)
        participantText = char(string(participantIdentifier));
        participantIDs = [experimentData.participant_id];
        numericIdentifier = str2double(participantText);

        if isfinite(numericIdentifier)
            participantIndex = find(participantIDs == numericIdentifier, 1, 'first');
            if ~isempty(participantIndex)
                return;
            end
        end

        folderNames = {experimentData.folder_name};
        participantIndex = find(strcmp(folderNames, participantText), 1, 'first');
        if ~isempty(participantIndex)
            return;
        end
    end

    error('findParticipantIndex:ParticipantNotFound', ...
        'Could not find a participant matching identifier: %s', ...
        convertIdentifierToText(participantIdentifier));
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
