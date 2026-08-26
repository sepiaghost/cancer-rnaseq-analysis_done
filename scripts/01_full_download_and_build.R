library(TCGAbiolinks)
library(SummarizedExperiment)
library(data.table)

project_code <- "TCGA-BRCA"

query <- GDCquery(
  project       = project_code,
  data.category = "Transcriptome Profiling",
  data.type     = "Gene Expression Quantification",
  workflow.type = "STAR - Counts",
  sample.type   = c("Primary Tumor", "Solid Tissue Normal")
)

file_info_full <- getResults(query)
cat("Full cohort:", nrow(file_info_full), "samples queued for download.\n")
print(table(file_info_full$sample_type))

GDCdownload(query)

cat("\nDownload step complete (or already up to date).\n")

count_files <- list.files(
  ".",
  pattern = "augmented_star_gene_counts\\.tsv$",
  recursive = TRUE,
  full.names = TRUE
)

cat("Found", length(count_files), "gene-count files on disk.\n")
if (length(count_files) < nrow(file_info_full) * 0.95) {
  warning(
    "Found noticeably fewer files than expected (", length(count_files),
    " vs ", nrow(file_info_full), " expected). GDCdownload() may not have ",
    "finished -- consider re-running the download step before continuing."
  )
}

file_uuids <- basename(dirname(count_files))
match_idx  <- match(file_uuids, file_info_full$id)

if (any(is.na(match_idx))) {
  warning(
    sum(is.na(match_idx)), " downloaded file(s) could not be matched to ",
    "query metadata and will be dropped."
  )
  count_files <- count_files[!is.na(match_idx)]
  file_uuids  <- file_uuids[!is.na(match_idx)]
  match_idx   <- match_idx[!is.na(match_idx)]
}

sample_metadata <- file_info_full[match_idx, ]
sample_metadata$condition <- ifelse(
  sample_metadata$sample_type == "Primary Tumor", "Tumor", "Normal"
)
sample_metadata$condition <- factor(
  sample_metadata$condition, levels = c("Normal", "Tumor")
)

read_one_file <- function(path) {
  dt <- fread(path, skip = 1)
  dt <- dt[!grepl("^N_", dt[[1]]), ]
  setNames(dt$unstranded, dt$gene_id)
}

cat("Reading", length(count_files), "files (this takes a few minutes)...\n")
counts_list <- vector("list", length(count_files))
for (i in seq_along(count_files)) {
  counts_list[[i]] <- read_one_file(count_files[i])
  if (i %% 100 == 0) cat("  ", i, "/", length(count_files), "files read\n")
}

gene_ids <- names(counts_list[[1]])
stopifnot(all(sapply(counts_list, function(x) identical(names(x), gene_ids))))

counts_matrix <- do.call(cbind, counts_list)
colnames(counts_matrix) <- sample_metadata$cases
rownames(sample_metadata) <- sample_metadata$cases

se <- SummarizedExperiment(
  assays  = list(unstranded = counts_matrix),
  colData = DataFrame(sample_metadata)
)

dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
saveRDS(se, "data/processed/tcga_se.rds")

cat("\n=== Full-scale build complete ===\n")
cat("Samples:", ncol(se), " | Genes:", nrow(se), "\n")
cat("Sample type breakdown:\n")
print(table(se$sample_type))
cat("\nRe-run 02_qc.R through 05_pathway_enrichment.R now on the full ",
    "dataset -- no changes needed to those scripts.\n")