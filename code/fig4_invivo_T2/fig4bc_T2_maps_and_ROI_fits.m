%% Fig. 4(b,c): in vivo first-echo images, T2 maps and ROI T2 fits (OXO71)
%
% 1. Shows the first-echo images and pixel-wise T2 maps of all 11
%    multi-spin-echo measurements (Fig. 4(b,c)).
% 2. Runs the ROI analysis (analyse_roi_T2.m) for the bladder with all
%    diagnostic plots, as a worked example.
% 3. Runs the ROI analysis for all regions, for the denoised and the
%    unprocessed data, saves the results to results/ and compares them
%    with the stored values in data/invivo_T2/T2_fit_results/ that were
%    used for Fig. 4(d) and Table 2.
%
% Set dataset = 'original' below to show the unprocessed data (SI).
%
% Requirements: Curve Fitting Toolbox; Statistics and Machine Learning
% Toolbox (box plot in step 2).


thisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(thisDir, '..', 'utils'));
paths = repo_paths();
dataDir = fullfile(paths.data, 'invivo_T2');

dataset = 'denoised';            % 'denoised' or 'original'

measurementIDs = {'104', '106', '109', '201', '203', '206', '208', '300', '303', '400', '406'};
measurementTime = [36 51 69 82 105 136 169 174 210 254 298];
nMeas = numel(measurementIDs);
group1 = 1:5;

%% 1. First-echo images and T2 maps

% Image coordinate axes [mm] of the two acquisition groups
S = load(fullfile(dataDir, 'axis_group1.mat'));
axes1 = S.a104_Eo;
S = load(fullfile(dataDir, 'axis_group2.mat'));
axes2 = S.a206_Eo;

% Display limits of the first-echo images per group, T2 maps [ms]
echoLimits = [1.8e-6, 0.9e-6];
T2limits = [0 1000];

figure('Name', ['First-echo images and T2 maps (' dataset ')'], 'Color', 'w');
sgtitle(sprintf('First-echo images and T_2 maps (%s)', dataset));

for n = 1:nMeas
    id = measurementIDs{n};
    g = 1 + ~ismember(n, group1);
    if g == 1
        ax = axes1;
    else
        ax = axes2;
    end

    S = load(fullfile(dataDir, ['echo_images_' dataset],['echo_imgs_' id '.mat']));
    firstEcho = abs(S.img(:, :, 1));
    S = load(fullfile(dataDir, ['T2_maps_' dataset], ['T2_map_' id '.mat']));
    T2map = S.T2_map;
    T2map(T2map == 0) = NaN;

    subplot(6, 4, 2*n - 1);
    imagesc(ax.Z, ax.X, firstEcho);
    axis image off;
    xlim([-48 48]);
    clim([0 echoLimits(g)]);
    colormap(gca, jet);
    title(sprintf('%d min', measurementTime(n)));

    subplot(6, 4, 2*n);
    imagesc(ax.Z, ax.X, T2map);
    axis image off;
    xlim([-48 48]);
    clim(T2limits);
    colormap(gca, jet);
end

%% 2. Worked example: bladder ROI with all diagnostic plots

bladder = analyse_roi_T2('bladder', dataset, true);
disp(table(bladder.time_min(:), bladder.meanT2(:), bladder.stdT2(:), ...
    bladder.T2fit_ms(:), bladder.T2fitError_ms(:), ...
    'VariableNames', {'time_min', 'pixelMeanT2_ms', 'pixelStdT2_ms', 'fittedT2_ms', 'fitError_ms'}));

%% 3. All regions: save and compare with the stored values

regions = {'bladder', 'marker', 'GVleft', 'GVright', 'kidneyleft', 'kidneyright'};

% Time points evaluated for each region in Fig. 4(d) and Table 2 (before
% these, the region was not yet visible)
usedPoints = struct('bladder', 1:11, 'marker', 1:11, 'GVleft', 2:11, ...
    'GVright', 2:11, 'kidneyleft', 4:11, 'kidneyright', [3 6:11]);

fprintf('\nComparison with stored values (data/invivo_T2/T2_fit_results):\n');
for d = {'denoised', 'original'}
    for r = regions
        res = analyse_roi_T2(r{1}, d{1});
        T2fit_ms = res.T2fit_ms;
        T2fitError_ms = res.T2fitError_ms;
        time_min = res.time_min;
        save(fullfile(paths.results, sprintf('T2_%s_%s.mat', r{1}, d{1})), ...
            'T2fit_ms', 'T2fitError_ms', 'time_min');

        stored = load(fullfile(dataDir, 'T2_fit_results', sprintf('T2_%s_%s.mat', r{1}, d{1})));
        idx = usedPoints.(r{1});
        maxDev = max(abs(T2fit_ms(idx) - stored.T2fit_ms(idx)) ./ stored.T2fit_ms(idx));
        fprintf('  %-12s %-9s max. relative deviation %6.2f %%\n', r{1}, d{1}, 100 * maxDev);
    end
end
