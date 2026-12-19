# Lab Notebook — Kombucha Microbiome (16S rRNA)

## 12/18/2026

### What I Did
- **Selected dataset:** Picked NCBI/ENA BioProject `ERP104502` (Arikan et al., 2020), which has paired-end 16S rRNA (V3–V4) Illumina MiSeq reads from two controlled kombucha starters (Batches A & B) across 3 fermentation time points.
- **Subsetted samples (6 total):** Chose liquid-phase (`S`) samples at Days 3, 10, and 15 to keep conditions consistent across time (`AS3`, `BS3`, `AS10`, `BS10`, `AS15`, `BS15`).
- **Built metadata:** Created `metadata/metadata.tsv` with sample-id, original name, batch, phase, fermentation day, and stage columns (formatted with Unix `LF` line endings and QIIME 2 `#q2:types`) and extracted the 6 `ERR` IDs into `metadata/ERR_Acc_List.txt`.
- **Downloaded & organized reads:** Wrote and ran `scripts/01_download_sra.sh` using `prefetch`, `fasterq-dump`, and `gzip` to download all 6 paired-end FASTQ pairs into `data/fastq/` and auto-generate `metadata/manifest.tsv`.

### To Do Next
- [x] Write and run `scripts/02_qc.sh` (FastQC + MultiQC) on `data/fastq/*.fastq.gz`.
- [x] Open the MultiQC report to check:
  - Whether 16S V3–V4 primers (`341F`/`805R`) are still attached at the start of reads.
  - Where forward (`_1`) and reverse (`_2`) quality scores drop off for DADA2 truncation lengths.
- [ ] Import reads into QIIME 2 via `metadata/manifest.tsv` (and trim primers with `cutadapt` if present).
- [ ] Run DADA2 paired-end denoising and VSEARCH taxonomic classification against SILVA 16S.
- [ ] Write Python analysis scripts (`gc_content.py` and `read_retention.py`) and export figures/tables for the poster.

## December 19, 2026

### What I Did
- Wrote and ran `scripts/02_qc.sh` (FastQC + MultiQC) on all 6 paired-end FASTQ pairs (12 files).
- Inspected `results/multiqc/multiqc_report.html`:
  - Read counts / lengths: 90,611–161,656 pairs/sample (845,460 total) ; `ERR2139373` lowest at 90,611
  - Quality drop-off (`_1` / `_2`): All 6 forward (`_1`) stayed above Q28.9 (below Q30 at position 290-300); all 6 reverse (`_2`) dropped below Q30 at position 205-215 and below Q20 at position 270

### To Do Next
- [ ] Import reads into QIIME 2 using `metadata/manifest.tsv`.
- [ ] Trim `341F`/`805R` primers with `qiime cutadapt trim-paired` if still present.
- [ ] Run DADA2 paired-end denoising with truncation lengths chosen from MultiQC.
