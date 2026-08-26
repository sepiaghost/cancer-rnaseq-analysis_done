# =============================================================================
# 04_visualization.R
# Produces the standard RNA-seq DE figures: volcano plot, MA plot, and a
# heatmap of the top differentially expressed genes.
# =============================================================================

library(DESeq2)
library(EnhancedVolcano)
library(pheatmap)

# ---- 1. Load results from step 3 -------------------------------------------
dds <- readRDS("data/processed/dds.rds")
res <- readRDS("data/processed/deseq2_res.rds")

dir.create("figures", showWarnings = FALSE, recursive = TRUE)

# ---- 2. Volcano plot --------------------------------------------------
png("figures/volcano_plot.png", width = 1600, height = 1400, res = 200)
print(
  EnhancedVolcano(
    res,
    lab = rownames(res),
    x = "log2FoldChange",
    y = "padj",
    pCutoff = 0.05,
    FCcutoff = 1,
    title = "Tumor vs. Normal",
    subtitle = "DESeq2 results",
    labSize = 3
  )
)
dev.off()

# ---- 3. MA plot ------------------------------------------------------------
png("figures/ma_plot.png", width = 1400, height = 1200, res = 200)
plotMA(res, main = "Tumor vs. Normal", ylim = c(-6, 6))
dev.off()

# ---- 4. Heatmap of top DE genes ----------------------------------------
vsd <- vst(dds, blind = FALSE)
res_ordered <- res[order(res$padj), ]
top_genes <- rownames(res_ordered)[1:min(50, sum(!is.na(res_ordered$padj)))]

mat <- assay(vsd)[top_genes, ]
mat <- mat - rowMeans(mat)  # center each gene

annotation_col <- data.frame(condition = colData(dds)$condition)
rownames(annotation_col) <- colnames(mat)

png("figures/heatmap_top_genes.png", width = 1800, height = 2200, res = 200)
pheatmap(
  mat,
  annotation_col = annotation_col,
  show_rownames = TRUE,
  show_colnames = FALSE,
  fontsize_row = 6,
  main = "Top 50 DE genes (variance-stabilized, centered)"
)
dev.off()

cat("Figures saved: figures/volcano_plot.png, figures/ma_plot.png, figures/heatmap_top_genes.png\n")
