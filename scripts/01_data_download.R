# =============================================================================
# 01_data_download.R
# Downloads TCGA-BRCA (breast cancer) RNA-seq gene expression counts via
# TCGAbiolinks, restricted to Primary Tumor + Solid Tissue Normal samples.
#
# Swap "TCGA-BRCA" for any other TCGA project code (TCGA-LUAD, TCGA-COAD,
# TCGA-PRAD, etc.) to analyze a different cancer type.
# =============================================================================

# ---- 1. Install packages (only needs to run once) --------------------------
if (!requireNamespace("BiocManager", quietly = TRUE)) {
  install.packages("BiocManager")
}
BiocManager::install(
  c("TCGAbiolinks", "SummarizedExperiment"),
  update = FALSE,
  ask = FALSE
)

library(TCGAbiolinks)
library(SummarizedExperiment)

# ---- 2. Define the query -----------------------------------------------
project_code <- "TCGA-BRCA"  # <- change this for a different cancer type

query <- GDCquery(
  project       = project_code,
  data.category = "Transcriptome Profiling",
  data.type     = "Gene Expression Quantification",
  workflow.type = "STAR - Counts",
  sample.type   = c("Primary Tumor", "Solid Tissue Normal")
)

# ---- 3. Download raw data into data/raw/ --------------------------------
# This can take a while (can be several GB depending on cohort size).
# It will resume if interrupted -- safe to re-run.
GDCdownload(query, directory = "data/raw")

# ---- 4. Assemble into a SummarizedExperiment object ----------------------
se <- GDCprepare(query, directory = "data/raw")

# ---- 5. Save a clean, portable copy to data/processed/ --------------------
# NOTE: this .rds is gitignored by default (see .gitignore) because it can
# be large. If it's small enough to share, remove the rule in .gitignore.
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
saveRDS(se, "data/processed/tcga_se.rds")

cat("Done. Samples:", ncol(se), " | Genes:", nrow(se), "\n")
cat("Sample type breakdown:\n")
print(table(se$sample_type))
