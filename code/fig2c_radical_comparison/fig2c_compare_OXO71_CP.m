%% Fig. 2(c): ODNP signal of OXO71 and CP phantoms vs. RF power and concentration
%
% Compares the Overhauser-enhanced signal of aqueous OXO71 and CP
% phantoms (1, 2, 4 and 8 mM) at an RF_ODNP frequency of 120 MHz as a
% function of RF_ODNP power.
%
% Input (data/radical_comparison/radcomp_<c>mM.mat), variables used:
%   Power    - RF_ODNP power [W]
%   Y_int    - integrated OXO71 signal [fT]; last row = full integral
%   Y_int_CP - integrated CP signal [fT]; last row = full integral
%   vgl      - signal ratio S_OXO71 / S_CP for each power step
% The files also contain the spectra (Y, Y_CP with frequency axes
% f_fit, f_fit_CP) and the acquisition parameters (params, params_CP).
%
% Requirements: base MATLAB only.


thisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(thisDir, '..', 'utils'));
paths = repo_paths();
dataDir = fullfile(paths.data, 'radical_comparison');

%% 1. Load data

concentrations_mM = [1 2 4 8];
nConc = numel(concentrations_mM);
nPower = 73;                     % number of RF power steps used

phantom = cell(1, nConc);
for k = 1:nConc
    phantom{k} = load(fullfile(dataDir, sprintf('radcomp_%dmM.mat', concentrations_mM(k))));
end

noiseLevel_fT = 49.8399;         % measured noise level [fT]
RFpower_W = phantom{1}.Power(1:nPower);

% Integrated signal per concentration (rows) and RF power (columns)
OXO71_signal = zeros(nConc, nPower);
CP_signal = zeros(nConc, nPower);
signalRatio = zeros(nConc, nPower);
for k = 1:nConc
    OXO71_signal(k, :) = phantom{k}.Y_int(end, 1:nPower);
    CP_signal(k, :) = phantom{k}.Y_int_CP(end, 1:nPower);
    signalRatio(k, :) = phantom{k}.vgl(1:nPower);
end

OXO71_SNR = OXO71_signal / noiseLevel_fT;
CP_SNR = CP_signal / noiseLevel_fT;

colors = lines(nConc);
concLabels = arrayfun(@(c) sprintf('%d mM', c), concentrations_mM, 'UniformOutput', false);

%% 2. Overview: signal and ratio vs. RF power

figure('Name', 'Signal vs RF power', 'Color', 'w');
subplot(2, 1, 1);
hold on;
for k = 1:nConc
    plot(RFpower_W, CP_signal(k, :), 'o', 'Color', colors(k, :), ...
        'DisplayName', [concLabels{k} ' CP']);
    plot(RFpower_W, OXO71_signal(k, :), '*', 'Color', colors(k, :), ...
        'DisplayName', [concLabels{k} ' OXO71']);
end
hold off;
xlabel('RF_{ODNP} power (W)');
ylabel('Integrated signal (fT)');
legend('Location', 'eastoutside');

subplot(2, 1, 2);
plot(RFpower_W, signalRatio, 'o');
xlabel('RF_{ODNP} power (W)');
ylabel('S_{OXO71} / S_{CP}');
legend(concLabels, 'Location', 'eastoutside');

%% 3. Fig. 2(c), left: SNR maps and signal ratio

figure('Name', 'Fig. 2(c) SNR maps', 'Color', 'w');

ax1 = subplot(3, 1, 1);
imagesc(RFpower_W, 1:nConc, OXO71_SNR);
set(ax1, 'YDir', 'normal', 'YTick', 1:nConc, 'YTickLabel', concentrations_mM, 'CLim', [0 140]);
title('OXO71');
ylabel('Radical concentration (mM)');
cb1 = colorbar;
ylabel(cb1, 'SNR', 'FontSize', 11, 'Rotation', 270);

ax2 = subplot(3, 1, 2);
imagesc(RFpower_W, 1:nConc, CP_SNR);
set(ax2, 'YDir', 'normal', 'YTick', 1:nConc, 'YTickLabel', concentrations_mM, 'CLim', [0 140/3.5]);
title('CP');
ylabel('Radical concentration (mM)');
cb2 = colorbar;
ylabel(cb2, 'SNR', 'FontSize', 11, 'Rotation', 270);

subplot(3, 1, 3);
plot(RFpower_W, signalRatio, 'o');
xlabel('RF_{ODNP} power (W)');
ylabel('S_{OXO71} / S_{CP}');
legend(concLabels);
xlim([0 16]);

%% 4. Fig. 2(c), right: SNR vs. concentration at one RF power

% Power used for this plot (default: highest power step). Set
% selectedPower_W to another value to use the nearest power step.
selectedPower_W = RFpower_W(end);
[~, iPower] = min(abs(RFpower_W - selectedPower_W));

figure('Name', 'Fig. 2(c) SNR vs concentration', 'Color', 'w');
plot(concentrations_mM, CP_SNR(:, iPower), '-o', ...
     concentrations_mM, OXO71_SNR(:, iPower), '-o');
xlabel('Radical concentration (mM)');
ylabel('SNR');
xticks(concentrations_mM);
legend('CP', 'OXO71', 'Location', 'northwest');
title(sprintf('RF_{ODNP} power = %.1f W', RFpower_W(iPower)));

%% 5. Save values plotted in Fig. 2(c)

T = array2table([RFpower_W(:), OXO71_SNR.', CP_SNR.', signalRatio.'], ...
    'VariableNames', [{'RFpower_W'}, ...
    cellstr(strcat('OXO71_SNR_', string(concentrations_mM), 'mM')), ...
    cellstr(strcat('CP_SNR_', string(concentrations_mM), 'mM')), ...
    cellstr(strcat('ratio_', string(concentrations_mM), 'mM'))]);
writetable(T, fullfile(paths.results, 'fig2c_SNR_vs_power.csv'));
fprintf('Fig. 2(c) values saved to %s\n', paths.results);
