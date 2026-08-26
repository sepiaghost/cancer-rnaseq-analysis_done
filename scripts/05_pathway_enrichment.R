# =============================================================================
# 05_pathway_enrichment.R
# Runs GO Biological Process enrichment on significantly upregulated and
# downregulated genes from the DESeq2 results.
# =============================================================================

library(clusterProfiler)
library(org.Hs.eg.db)
library(ggplot2)

# ---- 1. Load results -----------------------------------------------------
res_df <- read.csv("results/deseq2_results.csv")

# TCGA STAR-Counts gene_id is typically an Ensembl ID with a version suffix
# (e.g. ENSG00000141510.18) -- strip the version before mapping.
res_df$ensembl_clean <- sub("\\..*$", "", res_df$gene_id)

# ---- 2. Define significant gene sets --------------------------------------
sig_up <- res_df$ensembl_clean[
  !is.na(res_df$padj) & res_df$padj < 0.05 & res_df$log2FoldChange > 1
]
sig_down <- res_df$ensembl_clean[
  !is.na(res_df$padj) & res_df$padj < 0.05 & res_df$log2FoldChange < -1
]

cat("Upregulated genes for enrichment:  ", length(sig_up), "\n")
cat("Downregulated genes for enrichment:", length(sig_down), "\n")

dir.create("results", showWarnings = FALSE, recursive = TRUE)
dir.create("figures", showWarnings = FALSE, recursive = TRUE)

run_go <- function(genes, label) {
  if (length(genes) < 5) {
    cat("Too few genes for", label, "- skipping enrichment.\n")
    return(NULL)
  }
  ego <- enrichGO(
    gene          = genes,
    OrgDb         = org.Hs.eg.db,
    keyType       = "ENSEMBL",
    ont           = "BP",
    pAdjustMethod = "BH",
    pvalueCutoff  = 0.05,
    readable      = TRUE
  )
  write.csv(as.data.frame(ego), paste0("results/go_enrichment_", label, ".csv"), row.names = FALSE)

  if (nrow(as.data.frame(ego)) > 0) {
    p <- dotplot(ego, showCategory = 15) + ggtitle(paste("GO BP enrichment -", label))
    ggsave(paste0("figures/go_enrichment_", label, ".png"), p, width = 8, height = 7, dpi = 150)
  }
  ego
}

ego_up   <- run_go(sig_up, "upregulated")
ego_down <- run_go(sig_down, "downregulated")

cat("Enrichment complete. Tables in results/, plots in figures/.\n")
