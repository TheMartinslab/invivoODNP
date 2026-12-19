%% Fig. 2(b) / Fig. S1: Breit-Rabi energy levels and ODNP transition frequencies of CP
%
% Calculates the magnetic-field-dependent energy levels of a spin-1/2
% electron coupled to a 14N nuclear spin (I = 1), as in the nitroxide
% radical CP, using the Breit-Rabi equation. Transition frequencies are
% obtained from the differences between energy levels.
%
% The implementation follows the Breit-Rabi formulation described in:
%   http://demonstrations.wolfram.com/BreitRabiDiagram/
%
% Output (results/):
%   CP_Breit_Rabi_results.mat - energy levels, transition frequencies and
%                               the parameters used
%
% Requirements: base MATLAB only.


thisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(thisDir, '..', 'utils'));
paths = repo_paths();

%% 1. Physical constants and spin parameters

% Nuclear and electron spin quantum numbers
I = 1;                       % Nuclear spin quantum number (14N)
J = 1/2;                     % Electron spin quantum number

% Gyromagnetic ratios [Hz/T]
gammaN = 4.32e6;             % Nuclear gyromagnetic ratio
gammaE = 28.054e9;           % Electron gyromagnetic ratio

% Zero-field hyperfine splitting [Hz]
% DeltaE = A * (I + 1/2), with hyperfine coupling constant A = 45.5 MHz
hyperfineSplitting = 45.5e6 * (I + 1/2);

%% 2. Magnetic-field range

magneticField = linspace(0, 10e-3, 1000);     % [T]

% Dimensionless field parameter x = (gammaE - gammaN) * B / DeltaE
x = (gammaE - gammaN) .* magneticField ./ hyperfineSplitting;

%% 3. Breit-Rabi energy levels

% Magnetic quantum numbers of the upper (F = I + 1/2) and
% lower (F = I - 1/2) hyperfine manifolds
mFUpper = (I + 1/2):-1:-(I + 1/2);
mFLower = -(I - 1/2):1:(I - 1/2);

% Columns 1-4: upper manifold, columns 5-6: lower manifold
normalizedEnergy = zeros(numel(magneticField), numel(mFUpper) + numel(mFLower));

commonEnergy = -1 / (2 * (2*I + 1));

% Upper hyperfine manifold
for n = 1:numel(mFUpper)
    mF = mFUpper(n);
    normalizedEnergy(:, n) = commonEnergy ...
        - mF / (gammaE/gammaN - 1) ...
        + 0.5 * sqrt(1 + (4*mF/(2*I + 1)).*x + x.^2);
end

% Stretched state mF = -(I + 1/2): the Breit-Rabi expression reduces
% to a linear function of the field
mFStretched = -(I + 1/2);
normalizedEnergy(:, end - numel(mFLower)) = commonEnergy ...
    - mFStretched / (gammaE/gammaN - 1) ...
    + 0.5 * (1 - x);

% Lower hyperfine manifold
for n = 1:numel(mFLower)
    mF = mFLower(n);
    columnIndex = numel(mFUpper) + n;
    normalizedEnergy(:, columnIndex) = commonEnergy ...
        - mF / (gammaE/gammaN - 1) ...
        - 0.5 * sqrt(1 + (4*mF/(2*I + 1)).*x + x.^2);
end

%% 4. Convert to frequency units

energyLevels = normalizedEnergy .* hyperfineSplitting ./ 1e6;   % [MHz]
magneticField_mT = magneticField .* 1e3;                        % [mT]

%% 5. Transition frequencies [MHz]

% Pi transitions shown in Fig. 2(b)
transition.T16_pi = energyLevels(:, 1) - energyLevels(:, 6);
transition.T25_pi = energyLevels(:, 2) - energyLevels(:, 5);
transition.T34_pi = energyLevels(:, 3) - energyLevels(:, 4);

% Further transitions (not shown in the figure)
transition.T12_pi = energyLevels(:, 1) - energyLevels(:, 2);
transition.T23_pi = energyLevels(:, 2) - energyLevels(:, 3);
transition.T36_pi = energyLevels(:, 3) - energyLevels(:, 6);
transition.T45_pi = energyLevels(:, 4) - energyLevels(:, 5);
transition.T56_pi = energyLevels(:, 5) - energyLevels(:, 6);
transition.T26_sigma = energyLevels(:, 2) - energyLevels(:, 6);
transition.T35_sigma = energyLevels(:, 3) - energyLevels(:, 5);

%% 6. Free-electron resonance frequency [MHz] (trityl radicals, e.g. OXO71)

electronFrequency = 28024.95 .* magneticField;

%% 7. Plot

figure('Name', 'Breit-Rabi diagram of CP (14N nitroxide)', 'Color', 'w');
hold on;
plot(magneticField_mT, transition.T16_pi, 'LineWidth', 1.5, 'DisplayName', 'T_{16} (\pi) CP');
plot(magneticField_mT, transition.T25_pi, 'LineWidth', 1.5, 'DisplayName', 'T_{25} (\pi) CP');
plot(magneticField_mT, transition.T34_pi, 'LineWidth', 1.5, 'DisplayName', 'T_{34} (\pi) CP');
plot(magneticField_mT, electronFrequency, '--k', 'LineWidth', 1.5, ...
    'DisplayName', 'Free electron (trityl)');
xlabel('Magnetic field (mT)');
ylabel('Frequency (MHz)');
legend('Location', 'northwest');
box on;
hold off;

%% 8. Save results

results.magneticField_T = magneticField;
results.magneticField_mT = magneticField_mT;
results.dimensionlessField = x;
results.energyLevels_MHz = energyLevels;
results.transitionFrequencies_MHz = transition;
results.electronFrequency_MHz = electronFrequency;
results.nuclearSpin = I;
results.electronSpin = J;
results.nuclearGyromagneticRatio_Hz_T = gammaN;
results.electronGyromagneticRatio_Hz_T = gammaE;
results.hyperfineSplitting_Hz = hyperfineSplitting;

save(fullfile(paths.results, 'CP_Breit_Rabi_results.mat'), 'results');
fprintf('Breit-Rabi calculation completed. Results saved to %s\n', paths.results);
