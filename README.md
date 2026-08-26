# Cancer RNA-seq Analysis: Tumor vs. Normal Differential Expression

## Overview

This project analyzes RNA-seq gene expression data from The Cancer Genome
Atlas (TCGA) to identify genes that are differentially expressed between
tumor and adjacent normal tissue, using breast cancer (TCGA-BRCA) as the
example cohort. The pipeline covers data acquisition, quality control,
differential expression analysis (DESeq2), visualization, and pathway
enrichment.

**Biological question:** Which genes and biological pathways are
significantly dysregulated in breast tumor tissue compared to matched
normal tissue?

## Data source

- **Source:** [The Cancer Genome Atlas (TCGA)](https://www.cancer.gov/ccg/research/genome-sequencing/tcga),
  accessed via the [GDC](https://portal.gdc.cancer.gov/) using the
  `TCGAbiolinks` R package
- **Cohort:** TCGA-BRCA (breast invasive carcinoma)
- **Samples:** Primary Tumor vs. Solid Tissue Normal
- **Data type:** RNA-seq gene-level raw counts (STAR alignment workflow)

Raw data is not stored in this repository (it's large and freely
re-downloadable). Running `scripts/01_data_download.R` reconstructs it
locally.

## Pipeline

| Script | Purpose |
|---|---|
| `scripts/01_data_download.R` | Downloads TCGA-BRCA RNA-seq counts via TCGAbiolinks |
| `scripts/02_qc.R` | Filters low-expression genes, checks library sizes, PCA |
| `scripts/03_deseq2_analysis.R` | Runs DESeq2 differential expression (Tumor vs. Normal) |
| `scripts/04_visualization.R` | Volcano plot, MA plot, heatmap of top DE genes |
| `scripts/05_pathway_enrichment.R` | GO Biological Process enrichment on significant genes |

Run them in order from the project root:

```r
source("scripts/01_data_download.R")
source("scripts/02_qc.R")
source("scripts/03_deseq2_analysis.R")
source("scripts/04_visualization.R")
source("scripts/05_pathway_enrichment.R")
```

## Reproducing this analysis

```bash
git clone https://github.com/<your-username>/cancer-rnaseq-analysis.git
cd cancer-rnaseq-analysis
```

```r
install.packages("renv")
renv::restore()   # installs the exact package versions used here
```

Then run the scripts in order as shown above.

## Results

*(Fill in after running the pipeline — replace this section with your
actual numbers and embed 2-3 key figures, e.g.)*

- **X** genes significantly upregulated (padj < 0.05, log2FC > 1) in tumor
  vs. normal tissue
- **Y** genes significantly downregulated
- Top enriched GO Biological Process terms included: ...

![Volcano plot](figures/volcano_plot.png)
![PCA](figures/qc_pca.png)
![Top DE gene heatmap](figures/heatmap_top_genes.png)

## Tools & packages

- R / Bioconductor
- `TCGAbiolinks`, `SummarizedExperiment` — data acquisition
- `edgeR` — low-count filtering
- `DESeq2` — differential expression
- `EnhancedVolcano`, `pheatmap`, `ggplot2` — visualization
- `clusterProfiler`, `org.Hs.eg.db` — GO enrichment
- `renv` — reproducible package environment

## Project structure

```
cancer-rnaseq-analysis/
├── README.md
├── .gitignore
├── renv.lock
├── data/
│   ├── raw/            # gitignored — recreated by 01_data_download.R
│   └── processed/       # intermediate .rds files
├── scripts/             # numbered analysis pipeline
├── results/              # DE tables, enrichment tables (CSV)
├── figures/              # output plots (PNG)
└── docs/                 # optional extended methods notes
```

## License

MIT — see LICENSE file.
