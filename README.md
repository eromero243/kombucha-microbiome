# Kombucha Microbiome Analysis

## Project Overview
An end-to-end bioinformatics pipeline profiling the bacterial communities of kombucha across three fermentation time points (Days 3, 10, and 15) using public paired-end 16S rRNA (V3–V4) amplicon sequencing data from BioProject `ERP104502`. This project adapts a modular Bash/QIIME 2 workflow, adds custom Python scripts for sequence composition and quality-control metrics, and ends off with a scientific research poster. 

## Project Goals
- Process raw paired-end 16S rRNA amplicon reads from NCBI/ENA through quality control, denoising, and taxonomic classification.
- Compare bacterial community shifts across early (Day 3), mid (Day 10), and late (Day 15) fermentation in liquid-phase kombucha from two controlled starter cultures (Batches A and B).
- Write beginner-friendly Python scripts to compute ASV GC-content distributions (`gc_content.py`) and summarize DADA2 read-retention statistics (`read_retention.py`).
- Synthesize taxonomic barplots, pipeline workflow, and QC metrics into a visual research poster.

## Data Source & Sample Subset
- **BioProject:** [`ERP104502`](https://www.ncbi.nlm.nih.gov/Traces/study/?acc=ERP104502) (Illumina MiSeq 2 × 300 bp paired-end, 16S rRNA V3–V4 amplicon reads targeting `341F`/`805R`)
- **Experimental design:** Two independent kombucha starter cultures (Batches `A` and `B`) fermented under identical lab conditions at 28 °C. Only liquid-phase (`S`) samples were selected to keep substrate and phase constant across time points.
- **Original study:** Arikan, M., Mitchell, A. L., Finn, R. D., & Gürel, F. (2020). *Microbial composition of Kombucha determined using amplicon sequencing and shotgun metagenomics*. PMCID: `PMC7027524`.

| Sample ID | Original Name | Batch | Phase | Day | Stage |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `ERR2139371` | `AS3_16S` | A | liquid | 3 | early |
| `ERR2139377` | `BS3_16S` | B | liquid | 3 | early |
| `ERR2139369` | `AS10_16S` | A | liquid | 10 | mid |
| `ERR2139375` | `BS10_16S` | B | liquid | 10 | mid |
| `ERR2139373` | `AS15_16S` | A | liquid | 15 | late |
| `ERR2139376` | `BS15_16S` | B | liquid | 15 | late |

## Pipeline Workflow & Status
1. **[x] Data Acquisition:** Download raw paired-end FASTQ reads from `metadata/ERR_Acc_List.txt` via `prefetch`, `fasterq-dump`, and `gzip`, and auto-generate `metadata/manifest.tsv` (`scripts/01_download_sra.sh`).
2. **[x] Quality Control:** Assess read quality and check for residual V3–V4 primers via `FastQC` and `MultiQC` (`scripts/02_qc.sh`).
3. **[ ] Import & Denoising:** Import reads via `metadata/manifest.tsv`, trim primers with `cutadapt` if present, and filter, merge, and remove chimeras using `DADA2` in `QIIME 2`.
4. **[ ] Taxonomic Classification:** Assign taxonomy via `VSEARCH` against the `SILVA` 16S reference database.
5. **[ ] Python Post-Processing:** Run `gc_content.py` on exported `rep-seqs.fasta` and `read_retention.py` on DADA2 `denoising-stats.tsv`.
6. **[ ] Visualization & Poster:** Generate relative abundance taxa barplots and compile results into a research poster (`poster/`).

## Reproducing Completed Steps
With the `qiime2` Conda environment active and `sra-tools` installed:

```bash
conda activate qiime2
chmod +x scripts/01_download_sra.sh
./scripts/01_download_sra.sh
```

Raw `.fastq.gz` files are written to `data/fastq/` (excluded from Git via `.gitignore`) and mapped in `metadata/manifest.tsv`.

## Repository Structure
- `data/` — Raw sequencing reads (`fastq/`), SILVA reference databases, and intermediate QIIME 2 artifacts (`qiime2/`).
- `metadata/` — Sample accession list (`ERR_Acc_List.txt`), QIIME 2 manifest (`manifest.tsv`), and experimental metadata (`metadata.tsv`).
- `scripts/` — Bash pipeline scripts (`01_download_sra.sh`) and upcoming Python analysis utilities.
- `results/` — Tabular outputs, taxonomic summaries, and Python-generated QC/GC metrics.
- `figures/` — High-resolution plots exported for documentation and poster layout.
- `poster/` — Scientific poster drafts, layout assets, and final PDF export.
- `LAB_NOTEBOOK.md` — Dated session notes and next steps.

## Progress Log
Session-by-session notes and to-do items are tracked in [`LAB_NOTEBOOK.md`](LAB_NOTEBOOK.md).