# Benchmark multideconv against other tools (e.g. Consensus TME, Decosus) on samples with known cell proportions.
#
# multideconv:  output of compute.deconvolution.analysis() ("Deconvolution matrix"), columns
#               CellType_Subgroup.i or Method_Signature_CellType.
# others:       estimates of the other tools, one column per cell type named Tool_CellType.
# groundtruth:  true proportions (samples x cell types).
#
# Matching of tools and cell types to the ground truth and the correlations are done with
# multideconv::compute.benchmark() (anchored names: ^Tool_ ... _CellType$). For each cell type,
# multideconv is represented by its best-correlated feature (subgroup or standalone feature).
# No average across cell types is computed, because the tools estimate different sets of cell types.
benchmarking_deconvolution <- function(multideconv, others, groundtruth, cells_extra = NULL, corr_type = "spearman",
                                       pval = 0.05, file_name, width, height) {
  require(dplyr)
  require(ggplot2)

  cells_extra <- union(cells_extra, colnames(groundtruth)) # ground-truth names outside multideconv's nomenclature
  samples     <- intersect(rownames(multideconv), rownames(groundtruth))
  groundtruth <- groundtruth[samples, , drop = FALSE]
  ct_pattern  <- paste0("_(", paste(gsub(".", "\\.", colnames(groundtruth), fixed = TRUE), collapse = "|"), ")$")
  benchmark   <- function(data) {
    corr <- multideconv::compute.benchmark(data, groundtruth, cells_extra = cells_extra, corr_type = corr_type,
                                           scatter = FALSE, plot = FALSE, pval = pval)
    corr[rownames(corr) != "average", , drop = FALSE]
  }

  # 1. Best multideconv feature per cell type (compute.benchmark renames subgroups to Subgroup.i_CellType)
  corr_md <- benchmark(multideconv[samples, , drop = FALSE])
  best_combo <- sapply(rownames(corr_md), function(ct) {
    r <- unlist(corr_md[ct, ])
    if (all(is.na(r))) NA else names(r)[which.max(r)]
  })
  best_combo   <- best_combo[!is.na(best_combo)]
  best_feature <- ifelse(startsWith(best_combo, "Subgroup."),
                         paste0(names(best_combo), "_", best_combo), # back to CellType_Subgroup.i
                         paste0(best_combo, "_", names(best_combo)))
  names(best_feature) <- names(best_combo)
  md_best <- multideconv[samples, best_feature, drop = FALSE]
  colnames(md_best) <- paste0("multideconv_", names(best_feature))

  # 2. All tools together (other tools' columns restricted to ground-truth cell types)
  others <- others[samples, grepl(ct_pattern, colnames(others)), drop = FALSE]
  data   <- cbind(md_best, others)
  corr   <- benchmark(data)

  # p-values for the labels
  long <- reshape2::melt(as.matrix(corr), varnames = c("Cell_type", "Tool"), value.name = "r") %>%
    mutate(Cell_type = as.character(Cell_type), Tool = as.character(Tool)) %>%
    filter(!is.na(r)) %>%
    rowwise() %>%
    mutate(p = suppressWarnings(stats::cor.test(data[, paste0(Tool, "_", Cell_type)], groundtruth[, Cell_type],
                                                method = corr_type, exact = FALSE)$p.value)) %>%
    ungroup()

  tools <- colnames(corr)
  long$Tool      <- factor(long$Tool, levels = rev(c("multideconv", setdiff(tools, "multideconv"))))
  long$Cell_type <- factor(long$Cell_type, levels = colnames(groundtruth)[colnames(groundtruth) %in% long$Cell_type])

  g <- ggplot(long, aes(Cell_type, Tool, fill = r)) +
    geom_tile() +
    # every correlation is printed, significant or not
    geom_text(aes(label = sprintf("%.2f", round(r, 2) + 0))) +
    scale_fill_gradient2(mid = "#FBFEF9", low = "#0C6291", high = "#A63446", limits = c(-1, 1), na.value = "grey50") +
    labs(x = NULL, y = NULL, fill = paste0(corr_type, "'s\nCorrelation"), title = file_name,
         subtitle = "All correlations shown; multideconv = best feature per cell type") +
    theme_classic() +
    scale_x_discrete(expand = c(0, 0), drop = FALSE) +
    scale_y_discrete(expand = c(0, 0)) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1), panel.background = element_rect(fill = "grey50"))

  dir.create("Results", showWarnings = FALSE)
  pdf(paste0("Results/Benchmark_plot_", file_name, ".pdf"), width = width, height = height)
  print(g)
  dev.off()

  list(correlation = corr, long = long, best_features = best_feature, plot = g)
}
