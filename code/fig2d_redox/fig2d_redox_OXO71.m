%% Fig. 2(d), part 1: redox stability of OXO71 (with ascorbate)
%
% Integrates the 1H ODNP spectra of the OXO71 redox experiment around
% the signal peak and calculates the time of each spectrum relative to
% the first measurement.
%
% Measurements (data/redox/):
%   k = 1-2  OXO71 only            (timestamps 007, 008)
%   k = 3-6  OXO71 + ascorbate     (timestamps 009, 010, 011, 013)
%
% Output (results/):
%   redox_OXO71.mat with
%     aup_1H_oxo   - cell array, integrated signal (area under peak) [fT]
%     difftime_oxo - cell array, time since first spectrum (duration)
%   This file is read by fig2d_redox_CP.m.
%
% Requirements: base MATLAB only.


thisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(thisDir, '..', 'utils'));
paths = repo_paths();
spectraDir = fullfile(paths.data, 'redox', 'spectra');
timestampDir = fullfile(paths.data, 'redox', 'timestamps');

%% 1. Input files

% Saved spectra: one file per measurement, containing
%   Y_k - complex spectra (frequency x time step)
%   F_k - frequency axis [Hz]
spectraFiles = arrayfun(@(k) sprintf('Y_1H_F_1H_k%02d_oxo.mat', k), 1:6, ...
    'UniformOutput', false);

timestampFiles = {
    '007_stabilityTimestamps.txt'
    '008_stabilityTimestamps.txt'
    '009_stability_ascorbateTimestamps.txt'
    '010_stability_ascorbateTimestamps.txt'
    '011_stability_ascorbateTimestamps.txt'
    '013_stability_ascorbateTimestamps.txt'
};

% Half width of the integration window around the peak [Hz]
dfHalf = 10;

%% 2. Integrate spectra

nMeas = numel(spectraFiles);
aup_1H_oxo = cell(1, nMeas);
fpeak_1H_oxo = cell(1, nMeas);
difftime_oxo = cell(1, nMeas);

for k = 1:nMeas
    S = load(fullfile(spectraDir, spectraFiles{k}));
    Y = S.Y_k;
    f = S.F_k(:);

    nSteps = size(Y, 2);
    areaUnderPeak = zeros(nSteps, 1);
    fpeak = zeros(nSteps, 1);

    for j = 1:nSteps
        % Peak search over the whole saved frequency range
        [~, iMax] = max(abs(Y(:, j)));
        fpeak(j) = f(iMax);

        % Integrate the magnitude spectrum around the peak
        inWindow = abs(f - fpeak(j)) < dfHalf;
        areaUnderPeak(j) = sum(abs(Y(inWindow, j)));
    end

    aup_1H_oxo{k} = areaUnderPeak;
    fpeak_1H_oxo{k} = fpeak;

    % Time relative to the first spectrum of the first measurement
    timestampPath = fullfile(timestampDir, timestampFiles{k});
    if k == 1
        [difftime_oxo{k}, startingTime] = getTime(timestampPath);
    else
        difftime_oxo{k} = getTime(timestampPath, startingTime);
    end
end

%% 3. Save and plot

save(fullfile(paths.results, 'redox_OXO71.mat'), 'aup_1H_oxo', 'difftime_oxo', 'fpeak_1H_oxo');

figure('Name', 'OXO71 redox stability', 'Color', 'w');
hold on;
for k = 1:nMeas
    plot(difftime_oxo{k}, aup_1H_oxo{k}, 'o');
end
hold off;
ylim([0 50000]);
xlabel('Time');
ylabel('Integrated magnitude signal (fT)');
set(gca, 'TickDir', 'out', 'TickLength', [0.02 0.025], ...
    'XMinorTick', 'on', 'YMinorTick', 'on', 'Box', 'on');

fprintf('OXO71 redox analysis completed. Results saved to %s\n', paths.results);
