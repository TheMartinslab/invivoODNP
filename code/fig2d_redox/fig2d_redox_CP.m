%% Fig. 2(d), part 2: redox stability of CP and comparison with OXO71
%
% Integrates the 1H ODNP spectra of the CP redox experiment over a fixed
% frequency window, fits the signal decay after adding ascorbate and the
% recovery after adding superoxide, and plots the CP data together with
% the OXO71 data from fig2d_redox_OXO71.m (Fig. 2(d)).
%
% Measurements (data/redox/):
%   k = 1-2  CP only                       (timestamps 003, 004)
%   k = 3-4  CP + ascorbate                (timestamps 005, 006)
%   k = 5-7  CP + ascorbate + superoxide   (timestamps 008, 009, 010)
%
% All signals are normalised to the maximum CP signal. The OXO71 signal
% is about seven times larger and is therefore shown above the CP data.
%
% Output: figure; fit parameters printed to the command window and saved
% to results/fig2d_redox_CP_fits.csv.
%
% Requirements: Curve Fitting Toolbox (fittype, fit, confint).


thisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(thisDir, '..', 'utils'));
paths = repo_paths();
spectraDir = fullfile(paths.data, 'redox', 'spectra');
timestampDir = fullfile(paths.data, 'redox', 'timestamps');

%% 1. OXO71 results (computed first if not yet available)

oxoFile = fullfile(paths.results, 'redox_OXO71.mat');
if ~isfile(oxoFile)
    run(fullfile(thisDir, 'fig2d_redox_OXO71.m'));
end
oxo = load(oxoFile);

%% 2. Input files of the CP experiment

spectraFiles = arrayfun(@(k) sprintf('Y_1H_F_1H_k%02d.mat', k), 1:7, ...
    'UniformOutput', false);

timestampFiles = {
    '003_stability_CPTimestamps.txt'
    '004_stability_CPTimestamps.txt'
    '005_stability_CP_ascorbateTimestamps.txt'
    '006_stability_CP_ascorbateTimestamps.txt'
    '008_stability_CP_ascorbate_SuperoxideTimestamps.txt'
    '009_stability_CP_ascorbate_SuperoxideTimestamps.txt'
    '010_stability_CP_ascorbate_SuperoxideTimestamps.txt'
};

% Integration window [Hz]
fLow_1H = 32445;
fHigh_1H = 32465;

%% 3. Integrate spectra

nMeas = numel(spectraFiles);
aup_1H = cell(1, nMeas);
difftime = cell(1, nMeas);

for k = 1:nMeas
    S = load(fullfile(spectraDir, spectraFiles{k}));
    Y = S.Y_k;
    f = S.F_k(:);

    inWindow = fLow_1H < f & f < fHigh_1H;
    aup_1H{k} = sum(abs(Y(inWindow, :)), 1).';

    timestampPath = fullfile(timestampDir, timestampFiles{k});
    if k == 1
        [difftime{k}, startingTime] = getTime(timestampPath);
    else
        difftime{k} = getTime(timestampPath, startingTime);
    end
end

y_all = vertcat(aup_1H{:});
normFactor = max(y_all);

% Helper: concatenate measurements k into time [min] and normalised signal
collect = @(idx) deal(minutes([difftime{idx}].'), vertcat(aup_1H{idx}) / normFactor);

%% 4. Fits

% CP only
[t_CP, s_CP] = collect(1:2);

% CP + ascorbate: exponential decay to an offset
[t_asc, s_asc] = collect(3:4);
decayModel = fittype('a*exp(-x/b)+c');
fitDecay = fit(t_asc, s_asc, decayModel, 'StartPoint', [7, 15, 0]);

% CP + ascorbate + superoxide: exponential recovery
[t_sup, s_sup] = collect(5:7);
recoveryModel = fittype('a*(1-exp(-(x-c)/b))');
fitRecovery = fit(t_sup, s_sup, recoveryModel, 'StartPoint', [0, 150, 0]);

% Parameters and half-widths of the 95% confidence intervals
ciDecay = confint(fitDecay);
ciRecovery = confint(fitRecovery);

c1 = fitDecay.c;      dc1 = diff(ciDecay(:, 3)) / 2;
b1 = fitDecay.b;      db1 = diff(ciDecay(:, 2)) / 2;
a2 = fitRecovery.a;   da2 = diff(ciRecovery(:, 1)) / 2;
b2 = fitRecovery.b;   db2 = diff(ciRecovery(:, 2)) / 2;

fitTable = table( ...
    ["CP + ascorbate"; "CP + ascorbate + superoxide"], ...
    ["a*exp(-x/b)+c"; "a*(1-exp(-(x-c)/b))"], ...
    [b1; b2], [db1; db2], [c1; a2], [dc1; da2], ...
    'VariableNames', {'condition', 'model', 'tau_min', 'tau_ci95_halfwidth_min', ...
    'plateau', 'plateau_ci95_halfwidth'});
disp(fitTable);
writetable(fitTable, fullfile(paths.results, 'fig2d_redox_CP_fits.csv'));

%% 5. OXO71 data, normalised to the CP maximum

t_oxo = minutes([oxo.difftime_oxo{1:2}].');
s_oxo = vertcat(oxo.aup_1H_oxo{1:2}) / normFactor;

t_oxoAsc = minutes([oxo.difftime_oxo{3:6}].');
s_oxoAsc = vertcat(oxo.aup_1H_oxo{3:6}) / normFactor;

%% 6. Plot Fig. 2(d)

green = [0.0, 0.5, 0.0];
str1 = sprintf('CP + ascorbate:\n a*exp(-x/b)+c\n c = %.2f \\pm %.2f\n b = %.1f \\pm %.1f min', ...
    c1, dc1, b1, db1);
str2 = sprintf('CP + asc. + superoxide:\n a*(1-exp(-(x-c)/b))\n a = %.2f \\pm %.2f\n b = %.1f \\pm %.1f min', ...
    a2, da2, b2, db2);

figure('Name', 'Fig. 2(d) redox stability', 'Color', 'w');
hold on;

h1 = plot(fitDecay, t_asc, s_asc, 'o');
set(h1(1), 'MarkerSize', 3, 'Color', green);
plot(t_CP, s_CP, 'or', 'MarkerSize', 3);
h2 = plot(fitRecovery, t_sup, s_sup, 'ob');
set(h2(1), 'MarkerSize', 3);

plot(t_oxo, s_oxo, 'or', 'MarkerSize', 3);
plot(t_oxoAsc, s_oxoAsc, 'o', 'Color', green, 'MarkerSize', 3);

fontsize(9, 'points');
ylim([0 8]);
xlim([0 500]);
xlabel('Time (min)');
ylabel('Signal normalised to CP maximum');
set(gca, 'TickLength', [0.02 0.025], 'Box', 'on');
legend('off');

text(0.55, 0.78, str1, 'Units', 'normalized', 'VerticalAlignment', 'top', 'Color', green);
text(0.55, 0.48, str2, 'Units', 'normalized', 'VerticalAlignment', 'top', 'Color', 'b');
hold off;
