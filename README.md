# invivoODNP: analysis code and data for in vivo Overhauser MRI at microtesla fields

This repository contains the MATLAB analysis code and the processed data behind the figures and tables of

> K. Buckenmaier, M. Beyerlein, F. Schäfer, G. A. Solomakha, J. Engelmann, A. Rittinger, J. Becher, P. Fehling, L. Kübler, P. Pohlmann, R. Pohmann, P. Povolni, X. Ren, Q. Tao, J. Gassensmith, H. Dong, K. Scheffler, A. F. Martins.
> **Continuous Overhauser hyperpolarization enables quantitative in vivo MRI at microtesla magnetic fields.**
> *Journal*, (year). DOI: `TODO`

Overhauser dynamic nuclear polarization (ODNP) with the trityl radical OXO71 and the nitroxide carboxy-PROXYL (CP) was combined with SQUID detection to image rats at 0.28–1.04 mT. The code reproduces the radical comparison, the redox experiments and the quantitative in vivo *T*₂ analysis.

## Quick start

1. Clone or download this repository.
2. Open MATLAB and run `run_all.m` from the repository root.

All outputs (tables as CSV, intermediate results as MAT files) are written to `results/`. Every script can also be run on its own, from any working directory.

## Requirements

| Software | Used for |
| --- | --- |
| MATLAB R2022a or later | all scripts |
| Curve Fitting Toolbox | *T*₂ fits (Fig. 4) and redox fits (Fig. 2d) |
| Statistics and Machine Learning Toolbox | box plot of pixel-wise *T*₂ in `fig4bc_T2_maps_and_ROI_fits.m` |
| Image Processing Toolbox | only `code/utils/create_mask_with_cursor.m` (drawing new ROI masks) |

## Figures and scripts

| Paper item | Script | Data |
| --- | --- | --- |
| Fig. 2(b), Fig. S1: CP energy levels and ODNP transition frequencies | `code/fig2b_energy_levels/fig2b_CP_energy_levels.m` | none (calculation) |
| Fig. 2(c): SNR of OXO71 and CP vs. RF power and concentration | `code/fig2c_radical_comparison/fig2c_compare_OXO71_CP.m` | `data/radical_comparison/` |
| Fig. 2(d): redox stability of OXO71 and CP | `code/fig2d_redox/fig2d_redox_OXO71.m`, then `code/fig2d_redox/fig2d_redox_CP.m` | `data/redox/` |
| Fig. 4(b,c): first-echo images and *T*₂ maps; ROI *T*₂ fits | `code/fig4_invivo_T2/fig4bc_T2_maps_and_ROI_fits.m` (uses `analyse_roi_T2.m`) | `data/invivo_T2/` |
| Fig. 4(d), Table 2, SI processed vs. unprocessed comparison | `code/fig4_invivo_T2/fig4d_table2_T2_vs_time.m` | `data/invivo_T2/T2_fit_results/` |

## Repository structure

```
invivoODNP/
├── run_all.m                       runs all analyses
├── code/
│   ├── fig2b_energy_levels/
│   ├── fig2c_radical_comparison/
│   ├── fig2d_redox/
│   ├── fig4_invivo_T2/
│   │   ├── analyse_roi_T2.m        ROI analysis for one region (function)
│   │   ├── fig4bc_T2_maps_and_ROI_fits.m
│   │   └── fig4d_table2_T2_vs_time.m
│   └── utils/
│       ├── repo_paths.m            repository paths (platform independent)
│       ├── getTime.m               reads LabVIEW timestamp files
│       └── create_mask_with_cursor.m   tool used to draw the ROI masks
├── data/                           input data (see below)
└── results/                        created by the scripts (not version controlled)
```

## Data

All data files are MATLAB MAT files (v5, or v7.3/HDF5 for the redox spectra). They can also be read with Python (`scipy.io.loadmat`, `h5py`).

### `data/radical_comparison/`
`radcomp_<c>mM.mat` for *c* = 1, 2, 4, 8 mM: aqueous OXO71 and CP phantoms (1.2 mL) at an RF_ODNP frequency of 120 MHz.

| Variable | Description |
| --- | --- |
| `Power`, `Power_CP` | RF_ODNP power steps [W] |
| `Y_int`, `Y_int_CP` | integrated signal of OXO71 / CP [fT]; the last row is the full integral used in the paper |
| `vgl` | signal ratio S_OXO71 / S_CP per power step |
| `Y`, `Y_CP`, `f_fit`, `f_fit_CP` | complex spectra and their frequency axes [Hz] |
| `params`, `params_CP` | acquisition parameters |

### `data/redox/`
`spectra/Y_1H_F_1H_kNN.mat` (CP) and `spectra/Y_1H_F_1H_kNN_oxo.mat` (OXO71): complex 1H spectra `Y_k` (frequency × time step) with frequency axis `F_k` [Hz].
`timestamps/*.txt`: acquisition time of each spectrum, written by the LabVIEW acquisition software. The file name gives the measurement number and the sample condition (radical only, + ascorbate, + ascorbate + superoxide).

### `data/invivo_T2/`
Eleven 2D multi-spin-echo measurements (eight echoes) of one rat after intravenous OXO71 boluses, 36–298 min after the first bolus. Measurements 104–203 (group 1, echo spacing 200 ms) and 206–406 (group 2, echo spacing 136 ms) differ in readout settings (see SI Table S1).

| Folder / file | Content |
| --- | --- |
| `echo_images_denoised/`, `echo_images_original/` | `echo_imgs_<ID>.mat`, variable `img` (x × z × echo), processed and unprocessed reconstructed echo images |
| `T2_maps_denoised/`, `T2_maps_original/` | `T2_map_<ID>.mat`, variable `T2_map`: pixel-wise *T*₂ [ms] |
| `roi_masks/` | `mask_<region>_group<g>_<dataset>.mat`, variable `mask`: ROI masks for bladder, marker, seminal vesicles (GV, left/right) and kidneys (left/right) |
| `T2_fit_results/` | `T2_<region>_<dataset>.mat`: fitted ROI *T*₂ (`T2fit_ms`), half-width of the 95 % confidence interval (`T2fitError_ms`) and time after the first bolus (`time_min`). These are the values shown in Fig. 4(d) and Table 2. A value of 0 marks time points before the region was visible. |
| `axis_group1.mat`, `axis_group2.mat` | image coordinate axes (`X`, `Z` in mm) and reconstruction data of the two acquisition groups |

The images are provided after reconstruction. Raw *k*-space data, the reconstruction, centreline-artefact removal, total-variation/ℓ1 denoising and pixel-wise *T*₂ fitting are `TODO: included in code/... / available at Zenodo DOI ...`.

## Code authors

Code written by Kai Buckenmaier and Hui Dong; modified by Paul Fehling, Friedemann Bullinger, Asitan Rittinger and Matthias Rudolph; organised by Andre F. Martins.

## Licence

Code: MIT licence (see `LICENSE`). Data in `data/`: Creative Commons Attribution 4.0 International (CC BY 4.0).

## How to cite

If you use this code or data, please cite the paper above and this repository (see `CITATION.cff`, or use "Cite this repository" on GitHub). Archived version: DOI `TODO` (Zenodo).

## Contact

Kai Buckenmaier, High-Field Magnetic Resonance Center, Max Planck Institute for Biological Cybernetics, Tübingen, Germany. kai.buckenmaier@tuebingen.mpg.de
