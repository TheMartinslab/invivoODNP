function results = analyse_roi_T2(region, dataset, makePlots)
%ANALYSE_ROI_T2 T2 analysis of one region of interest over all time points.
%
%   results = analyse_roi_T2(region, dataset)
%   results = analyse_roi_T2(region, dataset, makePlots)
%
%   For each of the 11 in vivo multi-spin-echo measurements this function
%     1. extracts the pixel-wise T2 values inside the ROI mask
%        (mean, standard deviation, minimum, maximum), and
%     2. averages the magnitude echo signal inside the ROI and fits a
%        mono-exponential decay S(TE) = A*exp(-TE/T2).
%
%   Inputs
%     region    - 'bladder', 'marker', 'GVleft', 'GVright',
%                 'kidneyleft' or 'kidneyright'
%     dataset   - 'denoised' (processed data, main text) or
%                 'original' (unprocessed data, SI comparison)
%     makePlots - true to plot the ROI fits and T2 distributions
%                 (default false)
%
%   Output: struct with fields
%     region, dataset, measurementIDs, time_min,
%     pixelT2, meanT2, stdT2, minT2, maxT2       [ms]
%     echoSignal, echoTime_ms
%     T2fit_ms, T2fitCI95_ms (n x 2), T2fitError_ms (half-width of CI)
%
%   Data (data/invivo_T2/):
%     T2_maps_<dataset>/T2_map_<ID>.mat         variable T2_map
%     echo_images_<dataset>/echo_imgs_<ID>.mat  variable img (x, z, echo)
%     roi_masks/mask_<region>_group<g>_<dataset>.mat  variable mask
%   Measurements 1-5 (group 1) and 6-11 (group 2) were acquired with
%   different echo spacing and use separate masks.
%
%   Requirements: Curve Fitting Toolbox; Statistics and Machine Learning
%   Toolbox for the box plot (only when makePlots is true).

if nargin < 3
    makePlots = false;
end

validRegions = {'bladder', 'marker', 'GVleft', 'GVright', 'kidneyleft', 'kidneyright'};
region = validatestring(region, validRegions);
dataset = validatestring(dataset, {'denoised', 'original'});

thisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(thisDir, '..', 'utils'));
paths = repo_paths();
dataDir = fullfile(paths.data, 'invivo_T2');

%% Measurement settings

% Measurement identifiers and time after the first bolus [min]
measurementIDs = {'104', '106', '109', '201', '203', '206', '208', '300', '303', '400', '406'};
measurementTime = [36 51 69 82 105 136 169 174 210 254 298];
nMeas = numel(measurementIDs);

% Acquisition groups with different echo times [ms]
group1 = 1:5;
echoTime1 = 0:200:1400;
echoTime2 = 0:136:952;

% Fit model S(TE) = a*exp(-TE/b), b = T2 [ms]; bounds per group
fitModel = fittype('a*exp(-x/b)', 'independent', 'x', 'coefficients', {'a', 'b'});
fitOpts = fitoptions(fitModel);
fitOpts.Display = 'Off';
lowerBounds = {[0 1], [0 10]};
upperBounds = {[10 5000], [10 5000]};

%% Load ROI masks

masks = cell(1, 2);
for g = 1:2
    maskFile = fullfile(dataDir, 'roi_masks', sprintf('mask_%s_group%d_%s.mat', region, g, dataset));
    assert(isfile(maskFile), 'Missing ROI mask: %s', maskFile);
    S = load(maskFile);
    masks{g} = logical(S.mask);
end

%% Analysis

results = struct();
results.region = region;
results.dataset = dataset;
results.measurementIDs = measurementIDs;
results.time_min = measurementTime;
results.pixelT2 = cell(1, nMeas);
results.meanT2 = nan(1, nMeas);
results.stdT2 = nan(1, nMeas);
results.minT2 = nan(1, nMeas);
results.maxT2 = nan(1, nMeas);
results.echoSignal = cell(1, nMeas);
results.echoTime_ms = cell(1, nMeas);
results.T2fit_ms = nan(1, nMeas);
results.T2fitCI95_ms = nan(nMeas, 2);
results.T2fitError_ms = nan(1, nMeas);

for n = 1:nMeas
    id = measurementIDs{n};
    g = 1 + ~ismember(n, group1);
    mask = masks{g};
    if g == 1
        TE = echoTime1;
    else
        TE = echoTime2;
    end

    S = load(fullfile(dataDir, ['T2_maps_' dataset], ['T2_map_' id '.mat']));
    T2map = S.T2_map;
    S = load(fullfile(dataDir, ['echo_images_' dataset], ['echo_imgs_' id '.mat']));
    echoImages = S.img;
    assert(isequal(size(mask), size(T2map)), 'Mask size does not match T2 map (%s).', id);
    assert(size(echoImages, 3) == numel(TE), 'Unexpected number of echoes (%s).', id);

    % 1. Pixel-wise T2 values inside the ROI
    valid = mask & isfinite(T2map) & T2map > 0;
    pixelT2 = T2map(valid);
    results.pixelT2{n} = pixelT2;
    if ~isempty(pixelT2)
        results.meanT2(n) = mean(pixelT2);
        results.stdT2(n) = std(pixelT2);
        results.minT2(n) = min(pixelT2);
        results.maxT2(n) = max(pixelT2);
    end

    % 2. ROI-averaged echo signal and mono-exponential fit
    signal = zeros(numel(TE), 1);
    for k = 1:numel(TE)
        echo = abs(echoImages(:, :, k));
        signal(k) = 1e6 * mean(echo(mask & isfinite(echo)));
    end
    results.echoSignal{n} = signal;
    results.echoTime_ms{n} = TE;

    fitOpts.Lower = lowerBounds{g};
    fitOpts.Upper = upperBounds{g};
    fitResult = fit(TE(:), signal, fitModel, fitOpts);

    ci = confint(fitResult, 0.95);
    results.T2fit_ms(n) = fitResult.b;
    results.T2fitCI95_ms(n, :) = ci(:, 2).';
    results.T2fitError_ms(n) = diff(ci(:, 2)) / 2;

    if makePlots
        figure('Name', sprintf('%s %s: fit, %d min', region, dataset, measurementTime(n)), 'Color', 'w');
        TEfine = linspace(min(TE), max(TE), 200);
        plot(TE, signal, 'ko', 'MarkerFaceColor', 'k', 'DisplayName', 'ROI mean signal');
        hold on;
        plot(TEfine, feval(fitResult, TEfine), 'r-', 'LineWidth', 1.5, 'DisplayName', 'Mono-exponential fit');
        hold off;
        xlabel('Echo time (ms)');
        ylabel('Mean signal intensity (a.u.)');
        title(sprintf('%s, %d min: T_2 = %.1f ms', region, measurementTime(n), results.T2fit_ms(n)));
        legend('Location', 'best');
        box on;
    end
end

%% Summary plots

if makePlots
    allT2 = vertcat(results.pixelT2{:});
    allTimes = repelem(measurementTime(:), cellfun(@numel, results.pixelT2(:)));

    figure('Name', sprintf('%s %s: pixel-wise T2', region, dataset), 'Color', 'w');
    boxplot(allT2, allTimes, 'Positions', unique(allTimes), 'Widths', 7);
    xlabel('Time after first bolus (min)');
    ylabel('Pixel-wise T_2 (ms)');
    ylim([0 1000]);
    title(sprintf('Pixel-wise T_2 in the %s ROI (%s)', region, dataset));

    figure('Name', sprintf('%s %s: fitted T2', region, dataset), 'Color', 'w');
    errorbar(measurementTime, results.T2fit_ms, results.T2fitError_ms, 'ko', ...
        'MarkerFaceColor', 'k', 'LineWidth', 1.2, 'CapSize', 6);
    xlabel('Time after first bolus (min)');
    ylabel('Fitted T_2 (ms)');
    ylim([0 1000]);
    title(sprintf('T_2 from ROI-averaged echo signal: %s (%s)', region, dataset));
    box on;
end

end
