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

## December 21, 2026

### What I Did
- Wrote and ran `scripts/03.a_check_primers.sh` to check all 6 samples for `341F` and `805R` primers (first 1,000 reads per file, plus a look at the first 5 reads).
- Found that about half the reads are flipped (mixed orientation):
  - `341F` was at the start of about half the `_1` reads (494–530 / 1,000).
  - `805R` was at the start of fewer `_2` reads (302–351 / 1,000) because some `805R` reads are missing bases at the front.
- Checked 6 paired reads side by side in `ERR2139371` and confirmed each pair matches up (3 normal, 3 flipped).

### To Do Next
- [ ] Import the reads into QIIME 2 using `metadata/manifest.tsv`.
- [ ] Handle the flipped reads and trim primers (making sure not to drop the shorter `805R` starts).
- [ ] Choose DADA2 truncation lengths using the MultiQC quality drop-off and run denoising.
