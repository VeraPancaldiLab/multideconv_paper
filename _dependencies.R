# Packages needed at runtime that renv cannot detect from the scripts.
#
# multideconv, pipeML and CellTFusion list these under "Suggests" and load them
# only when a given method/algorithm runs, so renv's implicit snapshot would not
# record them in renv.lock. Listing them here makes renv::snapshot() keep them,
# so that renv::restore() installs everything the analysis needs.
# This file is never sourced by the analysis.

# multideconv: bulk deconvolution methods (default: Quantiseq, CBSX, Epidish, DeconRNASeq, DWLS)
library(DeconRNASeq)
library(DWLS)
library(MOMF)

# multideconv: single-cell deconvolution methods via omnideconv
# (default methods_sc: Autogenes, BayesPrism, Bisque, CPM, MuSic, SCDC)
library(BayesPrism)
library(BisqueRNA)
library(MuSiC)
library(SCDC)
library(scBio)       # CPM
library(reticulate)  # Autogenes (Python; omnideconv creates an "r-omnideconv" miniconda env on first use)

# pipeML: caret engines for the default classification algorithms
# (treebag, rf, C5.0, glmnet, knn, rpart, lasso, ridge, svmRadial, svmLinear, xgbTree)
library(ipred)
library(randomForest)
library(C50)
library(glmnet)
library(rpart)
library(kernlab)
library(xgboost)
