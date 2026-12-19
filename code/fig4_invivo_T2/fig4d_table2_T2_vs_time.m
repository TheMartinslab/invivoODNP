%% Fig. 4(d), Table 2 and SI comparison: in vivo T2 over time
%
% Plots the fitted T2 values of all regions over time and calculates
% the weighted mean T2 values before and after the second phase of the
% experiment (Table 2).
%
% Figures:
%   1. Denoised vs. unprocessed data for every region (SI comparison)
%   2. Denoised data, grouped by organ (Fig. 4(d))
%   3. Weighted means with uncertainties (Table 2)
%
% Source of the T2 values:
%   source = 'stored'     - data/invivo_T2/T2_fit_results (values used in
%                           the paper; default)
%   source = 'recomputed' - results/ (written by
%                           fig4bc_T2_maps_and_ROI_fits.m)
%
% Output: results/table2_weighted_mean_T2.csv
%
% Requirements: base MATLAB only.


thisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(thisDir, '..', 'utils'));
paths = repo_paths();

source = 'stored';               % 'stored' or 'recomputed'

switch source
    case 'stored'
        resultDir = fullfile(paths.data, 'invivo_T2', 'T2_fit_results');
    case 'recomputed'
        resultDir = paths.results;
    otherwise
        error('source must be ''stored'' or ''recomputed''.');
end

%% 1. Load T2 results

regions = {'marker', 'bladder', 'GVleft', 'GVright', 'kidneyleft', 'kidneyright'};
titles = {'Marker', 'Bladder', 'GV left', 'GV right', 'Kidney left', 'Kidney right'};

% Time points evaluated for each region (before these, the region was
% not yet visible in the images)
used = struct('marker', 1:11, 'bladder', 1:11, 'GVleft', 2:11, ...
    'GVright', 2:11, 'kidneyleft', 4:11, 'kidneyright', [3 6:11]);

T2 = struct();
for r = regions
    for d = {'denoised', 'original'}
        file = fullfile(resultDir, sprintf('T2_%s_%s.mat', r{1}, d{1}));
        assert(isfile(file), 'Missing file %s. Run fig4bc_T2_maps_and_ROI_fits.m first.', file);
        T2.(r{1}).(d{1}) = load(file);
    end
end
time_min = T2.marker.denoised.time_min;

timeRange = [0 300];
T2range = [0 1800];

%% 2. SI: denoised vs. unprocessed data

figure('Name', 'T2: denoised vs unprocessed', 'Color', 'w');
for k = 1:numel(regions)
    r = regions{k};
    idx = used.(r);
    subplot(3, 2, k);
    hold on;
    errorbar(time_min(idx), T2.(r).original.T2fit_ms(idx), T2.(r).original.T2fitError_ms(idx), 'o');
    errorbar(time_min(idx), T2.(r).denoised.T2fit_ms(idx), T2.(r).denoised.T2fitError_ms(idx), 'o');
    hold off;
    xlabel('Time after 1st bolus (min)');
    ylabel('T_2 (ms)');
    xlim(timeRange);
    ylim(T2range);
    title(titles{k});
    box on;
    if k == 1
        legend('unprocessed', 'denoised');
    end
end

%% 3. Fig. 4(d): denoised data grouped by organ

pairs = {{'marker', 'bladder'}, {'GVleft', 'GVright'}, {'kidneyleft', 'kidneyright'}};

figure('Name', 'Fig. 4(d) T2 vs time', 'Color', 'w');
for p = 1:numel(pairs)
    subplot(3, 1, p);
    hold on;
    for q = 1:2
        r = pairs{p}{q};
        idx = used.(r);
        errorbar(time_min(idx), T2.(r).denoised.T2fit_ms(idx), T2.(r).denoised.T2fitError_ms(idx), 'o');
    end
    hold off;
    xlabel('Time after 1st bolus (min)');
    ylabel('T_2 (ms)');
    xlim(timeRange);
    ylim(T2range);
    legend(titles{strcmp(regions, pairs{p}{1})}, titles{strcmp(regions, pairs{p}{2})});
    box on;
end

%% 4. Mean T2 from measurement 7 onwards (printed)

late = 7:11;
kidneyLeftLate = T2.kidneyleft.denoised.T2fit_ms(late);
kidneyRightLate = T2.kidneyright.denoised.T2fit_ms(late);
GVleftLate = T2.GVleft.denoised.T2fit_ms(late);
GVrightLate = T2.GVright.denoised.T2fit_ms(late);

fprintf('Mean T2 from %d min onwards (denoised):\n', time_min(late(1)));
fprintf('  kidney left        %6.1f ms\n', mean(kidneyLeftLate));
fprintf('  kidney right       %6.1f ms\n', mean(kidneyRightLate));
fprintf('  kidneys combined   %6.1f ms\n', mean([kidneyLeftLate, kidneyRightLate]));
fprintf('  GV left            %6.1f ms\n', mean(GVleftLate));
fprintf('  GV right           %6.1f ms\n', mean(GVrightLate));
fprintf('  GV combined        %6.1f ms\n', mean([GVleftLate, GVrightLate]));

%% 5. Table 2: weighted means at the start (measurements 1-5) and end (6-11)

% Each category: {name, {region, indices}, {region, indices}, ...}
categories = {
    'bladder start',      {{'bladder', 1:5}}
    'bladder stop',       {{'bladder', 6:11}}
    'GV left start',      {{'GVleft', 2:5}}
    'GV left stop',       {{'GVleft', 6:11}}
    'GV right start',     {{'GVright', 2:5}}
    'GV right stop',      {{'GVright', 6:11}}
    'GV start',           {{'GVleft', 2:5}, {'GVright', 2:5}}
    'GV stop',            {{'GVleft', 6:11}, {'GVright', 6:11}}
    'kidney left start',  {{'kidneyleft', 4:5}}
    'kidney left stop',   {{'kidneyleft', 6:11}}
    'kidney right start', {{'kidneyright', 3}}
    'kidney right stop',  {{'kidneyright', 6:11}}
    'kidney start',       {{'kidneyleft', 4:5}, {'kidneyright', 3}}
    'kidney stop',        {{'kidneyleft', 6:11}, {'kidneyright', 6:11}}
    'marker start',       {{'marker', 1:5}}
    'marker stop',        {{'marker', 6:11}}
};

nCat = size(categories, 1);
names = categories(:, 1);
weightedMean = nan(nCat, 1);
weightedError = nan(nCat, 1);
arithmeticMean = nan(nCat, 1);
arithmeticError = nan(nCat, 1);
reducedChiSquared = nan(nCat, 1);

for k = 1:nCat
    values = [];
    errors = [];
    parts = categories{k, 2};
    for p = 1:numel(parts)
        r = parts{p}{1};
        idx = parts{p}{2};
        values = [values, T2.(r).denoised.T2fit_ms(idx)]; %#ok<AGROW>
        errors = [errors, T2.(r).denoised.T2fitError_ms(idx)]; %#ok<AGROW>
    end

    % Remove invalid entries
    valid = isfinite(values) & isfinite(errors) & errors > 0;
    values = values(valid);
    errors = errors(valid);
    n = numel(values);
    if n == 0
        continue
    end

    % Inverse-variance weighted mean and its uncertainty
    w = 1 ./ errors.^2;
    weightedMean(k) = sum(w .* values) / sum(w);
    weightedError(k) = sqrt(1 / sum(w));

    % Arithmetic mean, standard error and reduced chi-squared
    arithmeticMean(k) = mean(values);
    if n > 1
        arithmeticError(k) = std(values) / sqrt(n);
        reducedChiSquared(k) = sum(w .* (values - weightedMean(k)).^2) / (n - 1);
    end
end

Table2 = table(names, weightedMean, weightedError, arithmeticMean, ...
    arithmeticError, reducedChiSquared, ...
    'VariableNames', {'category', 'weightedMean_ms', 'weightedError_ms', ...
    'arithmeticMean_ms', 'arithmeticError_ms', 'reducedChiSquared'});
disp(Table2);
writetable(Table2, fullfile(paths.results, 'table2_weighted_mean_T2.csv'));

figure('Name', 'Table 2 weighted means', 'Color', 'w');
errorbar(1:nCat, weightedMean, weightedError, 'o', 'MarkerSize', 6, 'LineWidth', 1.5);
xticks(1:nCat);
xticklabels(names);
xtickangle(45);
ylabel('Weighted mean T_2 (ms)');
title('Weighted mean T_2 and uncertainty');
grid on;
box on;
