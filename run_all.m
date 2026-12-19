%% run_all: reproduce all figures and tables of the paper
%
% Runs every analysis script in order. Outputs are written to results/.
% Each script can also be run on its own, from any working directory.
%
% Requires MATLAB R2022a or later (see README for required toolboxes).

rootDir = fileparts(mfilename('fullpath'));
codeDir = fullfile(rootDir, 'code');
addpath(fullfile(codeDir, 'utils'));

run(fullfile(codeDir, 'fig2b_energy_levels', 'fig2b_CP_energy_levels.m'));
run(fullfile(codeDir, 'fig2c_radical_comparison', 'fig2c_compare_OXO71_CP.m'));
run(fullfile(codeDir, 'fig2d_redox', 'fig2d_redox_OXO71.m'));
run(fullfile(codeDir, 'fig2d_redox', 'fig2d_redox_CP.m'));
run(fullfile(codeDir, 'fig4_invivo_T2', 'fig4bc_T2_maps_and_ROI_fits.m'));
run(fullfile(codeDir, 'fig4_invivo_T2', 'fig4d_table2_T2_vs_time.m'));

disp('All analyses completed. Outputs are in the results/ folder.');
