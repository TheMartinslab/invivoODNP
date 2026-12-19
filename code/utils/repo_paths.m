function paths = repo_paths()
%REPO_PATHS Absolute paths of the repository folders.
%
%   paths = repo_paths() returns a struct with the fields
%     root    - repository root folder
%     data    - data/ folder (input data, read only)
%     results - results/ folder (all script outputs; created if missing)
%
%   Using absolute paths means every script can be started from any
%   working directory and on any operating system.

utilsDir = fileparts(mfilename('fullpath'));
paths.root = fileparts(fileparts(utilsDir));
paths.data = fullfile(paths.root, 'data');
paths.results = fullfile(paths.root, 'results');

if ~isfolder(paths.results)
    mkdir(paths.results);
end

end
