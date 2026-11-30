# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This repository contains the analysis code for the **multideconv** paper — an integrative pipeline combining first and second generation cell type deconvolution methods from bulk RNAseq data. The paper validates that grouped deconvolution features preserve sample clustering structure and predict immunotherapy response.

Paper: https://doi.org/10.1101/2025.04.29.651220

## Environment Setup

This project uses `renv` for R package management (**R 4.3.3**, Bioconductor 3.18). The renv project lives at the **repository root**: `renv.lock`, `renv/` and `.Rprofile` (which auto-activates renv) are all there. There is no renv setup inside `scripts/`.

R 4.3.3 is required because the pinned `CellTFusion` declares `R (>= 4.3.3)`. On this machine R versions are managed with `rig` (default is 4.3.1); run this project with `/opt/R/4.3.3/bin/R` (or `rig default 4.3.3`, or select 4.3.3 in RStudio).

Open `multideconv_paper.Rproj` (root) or start R from the root directory, then run once:

```r
renv::restore()    # Install all locked package versions (first time only)
```

- Snapshot type is `implicit`: `renv::snapshot()` scans every `.R`/`.Rmd`/`.qmd` file in the project (including `scripts/`) and records only packages that are used, plus their dependencies.
- `_dependencies.R` (root, never sourced) lists packages that the lab packages load only at runtime via `Suggests` (deconvolution methods such as DWLS, DeconRNASeq, BayesPrism, MuSiC, SCDC; caret engines used by pipeML such as randomForest, C50, xgboost). Without it the implicit snapshot would drop them. Add to it when a script starts using another optional method/algorithm.
- After adding a new `library()`/`require()`/`pkg::` call to a script, install the package with `renv::install()` and run `renv::snapshot()`; `renv::status()` should report no issues.
- Lab packages (`multideconv`, `pipeML`, `CellTFusion`) are pinned to specific GitHub commits of `VeraPancaldiLab/*` in `renv.lock`. To update one, `renv::install("VeraPancaldiLab/<pkg>")` then `renv::snapshot()`.
- GitHub installs need a `GITHUB_PAT` to avoid API rate limits.
- Autogenes (a default single-cell method) runs in Python: omnideconv creates an `r-omnideconv` miniconda environment via reticulate on first use; this is outside renv.

Scripts are knitted as R Markdown/Quarto files — there is no CLI build step.

## Repository Structure

- `input/` — Raw data: bulk RNAseq counts (Mariathasan, Gide datasets) and clinical metadata
- `output/` — Cached intermediate deconvolution results (`.RData` files)
- `Results/` — Generated figures (PDFs) and custom cell signatures
- `scripts/` — All analysis as `.Rmd` files

## Analysis Workflow

Scripts should be run in this order:

1. **`Deconvolution_dictionary.Rmd`** — Runs `multideconv::compute.deconvolution()` on raw counts; computes pathway activity via decoupleR
2. **`Subgroups_analysis.Rmd`** — Calls `compute.deconvolution.analysis(corr=0.7)` to group correlated cell types; validates structure preservation
3. **`ML_analysis.Rmd`** — Tests predictive power of raw vs. grouped deconvolution features on Gide immunotherapy response data using pipeML/caret (AUROC)
4. **`Benchmark_Vanderbilt.Rmd`** / **`Benchmark_Zilionis.Rmd`** — Cross-validates deconvolution accuracy against single-cell benchmarks
5. **`Metacells_Vanderbilt.Rmd`** / **`Metacells_Zilionis.Rmd`** — Constructs metacells from scRNAseq for signature validation

Intermediate results are cached as `.RData` files in `output/` so later scripts can load them without rerunning earlier steps.

## Key Parameters

- Correlation threshold for subgrouping: `corr = 0.7` (in `compute.deconvolution.analysis`)
- ML metric: AUROC; response variable: immunotherapy response (Gide dataset)
- Deconvolution methods: multiple first- and second-generation methods combined via the `multideconv` package
