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
- [x] Import reads into QIIME 2 using `metadata/manifest.tsv`.
- [x] Trim `341F`/`805R` primers with `qiime cutadapt trim-paired` if still present.
- [x] Run DADA2 paired-end denoising with truncation lengths chosen from MultiQC.

## December 21, 2026

### What I Did
- Wrote and ran `scripts/03.a_check_primers.sh` to check all 6 samples for `341F` and `805R` primers (first 1,000 reads per file, plus a look at the first 5 reads).
- Found that about half the reads are flipped (mixed orientation):
  - `341F` was at the start of about half the `_1` reads (494–530 / 1,000).
  - `805R` was at the start of fewer `_2` reads (302–351 / 1,000) because some `805R` reads are missing bases at the front.
- Checked 6 paired reads side by side in `ERR2139371` and confirmed each pair matches up (3 normal, 3 flipped).

### To Do Next
- [x] Import the reads into QIIME 2 using `metadata/manifest.tsv`.
- [x] Handle the flipped reads and trim primers (making sure not to drop the shorter `805R` starts).
- [x] Choose DADA2 truncation lengths using the MultiQC quality drop-off and run denoising.

## December 23, 2026

### What I Did
- Imported the reads into QIIME 2 with `scripts/03.b_import_qiime.sh` (`143k–161k` pairs for most samples, `90,611` for `ERR2139373`).
- Split and trimmed both orientations with `scripts/04_trim_primers.sh` using `cutadapt` (Ori A kept ~42%, Ori B kept ~40%, about 82% kept total).
- Ran DADA2 on both orientations separately with `scripts/05_dada2.sh`:
  - Ori A truncation: `270` / `205` (292,526 clean reads)
  - Ori B truncation: `270` / `207` (261,917 clean reads)
  - Combined: 554,443 non-chimeric reads (~80% of trimmed input)
- Started `scripts/06.a_reorient_oriB.py` (with AI help) to flip Ori B and update its IDs to match Ori A, but paused halfway and left it uncommitted for now.

### To Do Next
- [x] Finish and review `scripts/06.a_reorient_oriB.py` (or simplify it) and note AI assistance where used.
- [x] Merge Ori A and flipped Ori B into one table and sequence file (`scripts/06.b_merge_orientations.sh`).
- [x] Double-check how many ASVs and reads match between Ori A and Ori B.

## December 28, 2026

### What I Did
- Rewrote and walked through a simpler Python script (`scripts/06.a_reorient_oriB.py`) to reverse-complement Ori B ASVs, recompute MD5 IDs, and swap IDs in the count table (AI-assisted draft reviewed line by line).
- Ran `scripts/06.b_merge_orientations.sh` to export Ori B, convert BIOM ↔ TSV (AI assisted), run the Python reorientation step, re-import, and merge Ori A + Ori B.
- Verified merged outputs in QIIME 2 View:
  - 6 samples, **86 unique ASVs**, **554,443 total reads** (exact match to 292,526 Ori A + 261,917 Ori B).
  - Overlap: **46 shared** ASVs (74.2% of Ori A's 62; 65.7% of Ori B's 70), 16 Ori A-only, 24 Ori B-only.
  - Mean rep-seq length: **414.62 bp**.

### To Do Next
- [x] Assign taxonomy to `rep-seqs-merged.qza` with a pre-trained 16S classifier.
- [x] Generate a taxonomy barplot and check which bacteria dominate each kombucha sample.
- [x] Build a phylogenetic tree and run alpha/beta diversity metrics

## December 29, 2026

### What I Did
- Classified the 86 merged ASVs with `scripts/07_taxonomy.sh` using the pre-trained `SILVA138.2_SSURef_NR99_uniform_classifier_full-length.qza` (compatible with QIIME 2 2026.1.0 / scikit-learn 1.4.2; kept out of Git due to 209 MB file size).
- Confirmed no chloroplast or mitochondrial reads in `taxonomy.qzv`; kept `table-merged.qza` and `rep-seqs-merged.qza` unfiltered.
- Taxonomy result: *Komagataeibacter* (`f__Acetobacteraceae`) dominated every sample at **87%–99%** 
- Ran `scripts/08_phylogeny_diversity.sh` (MAFFT + FastTree phylogeny and `core-metrics-phylogenetic` at sampling depth **61,795**, retaining all 6 samples).

### Notes for Summary Poster
- Pipeline highlight: two-pass `cutadapt` + DADA2 + custom Python MD5 reorientation recovered 554,443 non-chimeric reads and 86 ASVs.
- Limitations: 16S V3–V4 excludes fungal/yeast members of the SCOBY; SILVA uniform stops at genus level; `n = 6` samples.
