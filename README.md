# Cancer RNA-seq Analysis: Tumor vs. Normal Differential Expression

## Overview

This project analyzes RNA-seq gene expression data from The Cancer Genome
Atlas (TCGA) to identify genes that are differentially expressed between
tumor and adjacent normal tissue, using the full TCGA-BRCA (breast invasive
carcinoma) cohort. The pipeline covers data acquisition, quality control,
differential expression analysis (DESeq2), visualization, and pathway
enrichment.

**Biological question:** Which genes and biological pathways are
significantly dysregulated in breast tumor tissue compared to normal
tissue?

## Data source

- **Source:** [The Cancer Genome Atlas (TCGA)](https://www.cancer.gov/ccg/research/genome-sequencing/tcga),
  accessed via the [GDC](https://portal.gdc.cancer.gov/) using the
  `TCGAbiolinks` R package
- **Cohort:** TCGA-BRCA (breast invasive carcinoma)
- **Samples:** 1,224 total: 1,111 Primary Tumor, 113 Solid Tissue Normal
- **Data type:** RNA-seq gene-level raw counts (STAR alignment workflow)

Raw data is not stored in this repository (about 5 GB, freely
re-downloadable). `scripts/01_full_download_and_build.R` reconstructs it
locally.

## Pipeline

| Script | Purpose |
|---|---|
| `scripts/01_full_download_and_build.R` | Downloads the full TCGA-BRCA cohort and builds the dataset by reading the count files directly (see Notes on reproducibility) |
| `scripts/01_data_download.R` | Simpler original downloader using `GDCprepare()`; kept for reference, failed on the full cohort |
| `scripts/02_qc.R` | Filters low-expression genes, checks library sizes, PCA |
| `scripts/03_deseq2_analysis.R` | Runs DESeq2 differential expression (Tumor vs. Normal) |
| `scripts/04_visualization.R` | Volcano plot, MA plot, heatmap of top DE genes |
| `scripts/05_pathway_enrichment.R` | GO Biological Process enrichment on significant genes |

Run them in order from the project root:

```r
source("scripts/01_full_download_and_build.R")
source("scripts/02_qc.R")
source("scripts/03_deseq2_analysis.R")
source("scripts/04_visualization.R")
source("scripts/05_pathway_enrichment.R")
```

## Reproducing this analysis

```bash
git clone https://github.com/sepiaghost/cancer-rnaseq-analysis_done.git
cd cancer-rnaseq-analysis_done
```

Install the packages listed under *Tools & packages* (Bioconductor packages
via `BiocManager::install()`), then run the scripts in order as shown above.
Package versions are not pinned yet (there is no `renv.lock` in this
repository).

## Results

All numbers below are from `results/deseq2_results.csv` and the two GO
enrichment tables in `results/`.

- **4,638** genes significantly upregulated (padj < 0.05, log2FC > 1) in
  tumor vs. normal tissue
- **2,737** genes significantly downregulated (padj < 0.05, log2FC < -1)
- **27,289** genes tested, after filtering from 60,660
- **MMP11** (Matrix Metallopeptidase 11, log2FC 6.3) and **COL10A1**
  (Collagen Type X Alpha 1, log2FC 7.1) are among the four genes whose
  p-values underflow to 0, the strongest signal in the analysis. Both are
  established breast cancer stromal markers reported in prior TCGA-BRCA
  literature, which suggests the pipeline recovers real biology rather than
  noise.
- **Top enriched GO Biological Process terms, upregulated genes** (370 terms
  in the table): nuclear division, cell cycle checkpoint signaling,
  chromosome segregation, organelle fission, and nuclear chromosome
  segregation. This is the proliferation signature expected in tumor tissue.
- **Top enriched GO Biological Process terms, downregulated genes** (1,082
  terms): blood circulation, muscle system process, muscle contraction,
  heart contraction, and chemotaxis, consistent with the loss of normal
  stromal, vascular and muscle tissue in tumor samples.

![Volcano plot](figures/volcano_plot.png)
![PCA of samples](figures/qc_pca.png)
![Top DE gene heatmap](figures/heatmap_top_genes.png)
![GO enrichment, upregulated](figures/go_enrichment_upregulated.png)

## Limitations

- Tumor and normal samples are compared as independent groups. In TCGA,
  normal samples usually come from patients who also have a tumor sample, and
  the design does not pair them.
- No batch or covariate correction (for example, tissue source site or PAM50
  subtype) is applied.
- "Normal" is adjacent normal tissue from cancer patients, not tissue from
  healthy donors.

## Notes on reproducibility

This pipeline works around two bugs encountered in TCGAbiolinks (as of
mid-2026):

1. **`GDCprepare()`** consistently failed to locate files that
   `GDCdownload()` had already downloaded, regardless of the `directory`
   parameter used. `01_full_download_and_build.R` works around this by
   reading the downloaded `.tsv` count files directly and building the
   `SummarizedExperiment` object by hand.
2. **`GDCdownload()`'s** chunked-download retry logic crashed with
   `Error in if (ret == 1) break : argument is of length zero` on this
   ~1,200-sample cohort, independent of chunk size. The fallback was to
   download each file directly from the GDC Data API
   (`https://api.gdc.cancer.gov/data/<file_id>`), checking file size and
   retrying on failure. That fallback script is not in this repository yet.

## Tools & packages

- R / Bioconductor
- `TCGAbiolinks`, `SummarizedExperiment`: data acquisition
- `data.table`: fast reading of count files
- `edgeR`: low-count filtering
- `DESeq2`: differential expression
- `EnhancedVolcano`, `pheatmap`, `ggplot2`: visualization
- `clusterProfiler`, `org.Hs.eg.db`: GO enrichment

## Project structure

```
cancer-rnaseq-analysis_done/
├── README.md
├── .gitignore
├── LICENSE
├── data/                 # gitignored; recreated by the download script
├── scripts/              # numbered analysis pipeline
├── results/              # DE and enrichment tables (CSV)
├── figures/              # output plots (PNG)
└── docs/                 # Git notes
```

## License

MIT, see LICENSE file.
