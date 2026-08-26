# =============================================================================
# 03_deseq2_analysis.R
# Runs DESeq2 differential expression: Tumor vs. Normal.
# Outputs a results table to results/deseq2_results.csv
# =============================================================================

library(DESeq2)

# ---- 1. Load cleaned inputs from step 2 -----------------------------------
counts_filtered  <- readRDS("data/processed/counts_filtered.rds")
sample_metadata  <- readRDS("data/processed/sample_metadata.rds")

# DESeq2 needs integer counts
counts_filtered <- round(counts_filtered)

# ---- 2. Build the DESeq2 dataset -------------------------------------------
dds <- DESeqDataSetFromMatrix(
  countData = counts_filtered,
  colData   = sample_metadata,
  design    = ~ condition
)

# Set "Normal" as the reference level so log2FC is Tumor-vs-Normal
dds$condition <- relevel(dds$condition, ref = "Normal")

# ---- 3. Run DESeq2 ----------------------------------------------------
dds <- DESeq(dds)

# ---- 4. Extract results -----------------------------------------------
res <- results(dds, contrast = c("condition", "Tumor", "Normal"), alpha = 0.05)
res <- res[order(res$padj), ]

res_df <- as.data.frame(res)
res_df$gene_id <- rownames(res_df)
res_df <- res_df[, c("gene_id", setdiff(colnames(res_df), "gene_id"))]

# ---- 5. Save results ----------------------------------------------------
dir.create("results", showWarnings = FALSE, recursive = TRUE)
write.csv(res_df, "results/deseq2_results.csv", row.names = FALSE)

# Also save the DESeq2 object itself for downstream scripts (plots, enrichment)
saveRDS(dds, "data/processed/dds.rds")
saveRDS(res, "data/processed/deseq2_res.rds")

# ---- 6. Quick summary -----------------------------------------------------
cat("DESeq2 summary (padj < 0.05):\n")
summary(res)

sig_up   <- sum(res_df$padj < 0.05 & res_df$log2FoldChange >  1, na.rm = TRUE)
sig_down <- sum(res_df$padj < 0.05 & res_df$log2FoldChange < -1, na.rm = TRUE)
cat("Significant upregulated genes (padj<0.05, log2FC>1):  ", sig_up, "\n")
cat("Significant downregulated genes (padj<0.05, log2FC<-1):", sig_down, "\n")
cat("Full table written to results/deseq2_results.csv\n")
