function participantFolders = ListParticipantFolders(mainFolder)
% ListParticipantFolders Return participant folders in the main directory.

    folderListing = dir(mainFolder);
    isVisibleDirectory = [folderListing.isdir] & ...
        ~ismember({folderListing.name}, {'.', '..'});
    folderListing = folderListing(isVisibleDirectory);

    isParticipantFolder = false(size(folderListing));
    for folderIndex = 1:numel(folderListing)
        isParticipantFolder(folderIndex) = ...
            ~isempty(regexp(folderListing(folderIndex).name, '^\d{4}_\d{8}$', 'once'));
    end

    participantFolders = folderListing(isParticipantFolder);
    [~, sortIndex] = sort({participantFolders.name});
    participantFolders = participantFolders(sortIndex);
end
