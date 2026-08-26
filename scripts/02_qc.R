# =============================================================================
# 02_qc.R
# Loads the SummarizedExperiment from step 1, builds a clean count matrix +
# sample metadata, filters low-count genes, and runs basic QC (library size,
# PCA, sample correlation) before differential expression.
# =============================================================================

library(SummarizedExperiment)
library(edgeR)
library(ggplot2)

# ---- 1. Load data -----------------------------------------------------
se <- readRDS("data/processed/tcga_se.rds")

counts_matrix <- assay(se, "unstranded")  # raw counts
sample_metadata <- as.data.frame(colData(se))

# Simplify to a clean two-level condition column
sample_metadata$condition <- ifelse(
  sample_metadata$sample_type == "Primary Tumor", "Tumor", "Normal"
)
sample_metadata$condition <- factor(
  sample_metadata$condition, levels = c("Normal", "Tumor")
)

cat("Samples per condition:\n")
print(table(sample_metadata$condition))

# ---- 2. Filter low-count / non-expressed genes -----------------------
# Keep genes with meaningful expression across a reasonable number of samples.
keep <- filterByExpr(counts_matrix, group = sample_metadata$condition)
counts_filtered <- counts_matrix[keep, ]

cat("Genes before filtering:", nrow(counts_matrix), "\n")
cat("Genes after filtering: ", nrow(counts_filtered), "\n")

# ---- 3. Library size check ---------------------------------------------
lib_sizes <- colSums(counts_filtered)
qc_libsize <- data.frame(
  sample = colnames(counts_filtered),
  condition = sample_metadata$condition,
  lib_size = lib_sizes
)

dir.create("figures", showWarnings = FALSE)

p_libsize <- ggplot(qc_libsize, aes(x = condition, y = lib_size, fill = condition)) +
  geom_boxplot() +
  labs(title = "Library size by condition", y = "Total counts", x = "") +
  theme_minimal()
ggsave("figures/qc_library_sizes.png", p_libsize, width = 6, height = 4, dpi = 150)

# ---- 4. PCA on log-CPM values --------------------------------------------
logcpm <- cpm(counts_filtered, log = TRUE)
pca <- prcomp(t(logcpm), scale. = TRUE)
pca_df <- data.frame(
  PC1 = pca$x[, 1],
  PC2 = pca$x[, 2],
  condition = sample_metadata$condition
)

p_pca <- ggplot(pca_df, aes(x = PC1, y = PC2, color = condition)) +
  geom_point(size = 2, alpha = 0.7) +
  labs(title = "PCA of samples (log-CPM)") +
  theme_minimal()
ggsave("figures/qc_pca.png", p_pca, width = 6, height = 5, dpi = 150)

# ---- 5. Save cleaned inputs for the next script ---------------------------
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
saveRDS(counts_filtered, "data/processed/counts_filtered.rds")
saveRDS(sample_metadata, "data/processed/sample_metadata.rds")

cat("QC complete. Figures saved to figures/. Cleaned data saved to data/processed/.\n")
