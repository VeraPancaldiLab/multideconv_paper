# multideconv

An integrative pipeline for combining first and second generation cell type deconvolution results 

This repository contains the code to reproduce the analysis of the paper:

*Hurtado, M., Essabbar, A., Khajavi, L., & Pancaldi, V. (2025). multideconv – Integrative pipeline for cell type deconvolution from bulk RNAseq using first and second generation methods. bioRxiv. https://doi.org/10.1101/2025.04.29.651220*

### Install from source
Clone the repository:
```
git clone https://github.com/VeraPancaldiLab/multideconv_paper
```

## Project organization
- **input/**: Data used by the analysis: bulk RNAseq of Mariathasan et al. (bladder cancer, atezolizumab), six melanoma immunotherapy cohorts (Gide, Hugo, Liu, MGH, Riaz, Van Allen), Finotello PBMCs with FACS (GSE107572), TCGA-LUAD, and the PROGENy pathway collection.
- **output/**: Intermediate results, one folder per dataset (deconvolutions, subgroups, pseudobulks, machine learning predictions). Slow steps are only recomputed when their file is missing: delete a file to recompute it.
- **scripts/**: The analyses, as R Markdown/Quarto files (see below).
- **Results/**: Figures, one folder per analysis.
- **Supplementary_tables/**: Supplementary Tables of the paper, one folder per analysis.

Not included because of their size (GitHub limit of 100 MB): the scRNAseq objects of Senosain et al. 2023 (Vanderbilt, `input/Vanderbilt_scRNA/`) and Zilionis et al. 2019 (`input/Zilionis_scRNA/`) with their metacells, and the trained machine learning models (`output/Melanoma/ML_LODO/ML_model_*.rds`). The scripts that need the scRNAseq objects are steps 1 and 2 below; every later step runs from the files in `output/`.

## Analysis workflow
Run a script after the ones it depends on.

| Step | Script | Analysis | Figures |
|---|---|---|---|
| 1 | `Metacells_Vanderbilt.Rmd`, `Metacells_Zilionis.Rmd` | Metacells from the scRNAseq data (references for the single-cell signatures and second generation methods) | |
| 2 | `Deconvolution_Vanderbilt.Rmd`, `Deconvolution_Zilionis.Rmd` | Pseudobulk per patient, first and second generation deconvolution, benchmark of every method-signature combination against the true cell proportions | `Benchmark_pseudobulk_*` |
| 3 | `Benchmark_Vanderbilt.Rmd`, `Benchmark_Zilionis.Rmd` | Subgroups vs true proportions; multideconv vs Consensus TME and Decosus (uses `benchmark_function.R`) | `Benchmark_pseudobulk_*`, `Benchmark` |
| 4 | `Validation_PBMC.qmd` | Finotello PBMCs: deconvolution, subgroups and raw estimates vs FACS | `PBMC_validation` |
| 5 | `Subgroups_analysis.Rmd` | Mariathasan: deconvolution, subgroups and their quality | `Subgroups_Mariathasan` |
| 6 | `Response_association_Mariathasan.Rmd` | Association of every estimate with response to immunotherapy | `Response_association_Mariathasan` |
| 7 | `Heterogeneity_TCGA_LUAD.Rmd` | Agreement between estimates of the same cell type in TCGA-LUAD | `Heterogeneity_TCGA_LUAD` |
| 8 | `Subgroups_cell_states_Vanderbilt.Rmd` | Deconvolution features of a cell type vs its scRNAseq subclusters (abundance and PROGENy pathways) | `Cell_states_Vanderbilt` |
| 9 | `ML_analysis.Rmd` | Prediction of immunotherapy response in the melanoma cohorts (leave-one-dataset-out, pipeML) | `ML_melanoma` |
| 10 | `Parameter_sensitivity.Rmd` | Effect of the subgrouping parameters (`corr`, `zero_thr`, `cv_thr`) | `Parameter_sensitivity` |
| 11 | `Runtime_profiling.Rmd` | Runtime of each method and of the integration | |

## Environment

If you would like to reproduce the analysis done here, we invite you to use our provided r-environment. Setting it up will install all the neccessary packages, along with their specific versions in an isolated environment.

For this, open the project `multideconv_paper.Rproj` in the root folder of the repository (or start R from the root folder; the environment is activated automatically) and in the R console run:

```r
# To download and install all the required libraries and packages (if you are using it for the first time)
renv::restore() 
```

This requires R 4.3.3 (Bioconductor 3.18). Some packages are installed from GitHub, so setting a `GITHUB_PAT` is recommended to avoid API rate limits. The single-cell method Autogenes runs in Python; omnideconv sets up its own miniconda environment (`r-omnideconv`) the first time it is used.

Once all packages have been installed, you can start testing the scripts but be sure to still be inside the .Rproj!

Note that this is a **one-time step**, only when running `multideconv_paper` for the **first time**. For the following times, you will only need to open the `multideconv_paper.Rproj` and you are ready to go!

Once all packages have been installed, you can start reproducing the analysis using the scripts inside the `scripts/` folder.

For more information about how R-environments work, visit the main page of the tool [renv](https://rstudio.github.io/renv/articles/renv.html).

## CIBERSORTx credentials

Scripts that run CIBERSORTx read your account from environment variables. Request a token at https://cibersortx.stanford.edu and add these lines to `~/.Renviron` (never commit them), then restart R:

```
CBSX_EMAIL=your_email
CBSX_TOKEN=your_token
```

## R package

The multideconv R package and tutorials can be found at: https://github.com/VeraPancaldiLab/multideconv

## Contributing

If you are interested or have questions about the analysis done in this project, we invite you to open an issue in https://github.com/VeraPancaldiLab/multideconv_paper/issues or contact Marcelo Hurtado (marcelo.hurtado@inserm.fr) for more information.

## Acknowledgements

This repository was created by [Marcelo Hurtado](https://github.com/mhurtado13) in the [Network Biology for Immuno-oncology (NetB(IO)²)](https://www.crct-inserm.fr/en/netbio2_en/) group at the Cancer Research Center of Toulouse in supervision of [Vera Pancaldi](https://github.com/VeraPancaldi).
