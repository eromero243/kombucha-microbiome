#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="data/qiime2"
WORK_DIR="${OUT_DIR}/tmp_merge"
mkdir -p "${WORK_DIR}"

#export ori a sequences
qiime tools export \
    --input-path "${OUT_DIR}/rep-seqs-oriA.qza" \
    --output-path "${WORK_DIR}/oriA_seqs"

#export ori b sequences and feature table
qiime tools export \
    --input-path "${OUT_DIR}/rep-seqs-oriB.qza" \
    --output-path "${WORK_DIR}/oriB_seqs"

qiime tools export \
    --input-path "${OUT_DIR}/table-oriB.qza" \
    --output-path "${WORK_DIR}/oriB_table"

#convert oriB BIOM table to TSV so python can swap IDs
biom convert \
    -i "${WORK_DIR}/oriB_table/feature-table.biom" \
    -o "${WORK_DIR}/oriB_table.tsv" \
    --to-tsv

#run python script to flip oriB and update IDs in both files
python3 scripts/06.a_reorient_oriB.py

#convert  TSV back to BIOM
biom convert \
    -i "${WORK_DIR}/oriB_rc.tsv" \
    -o "${WORK_DIR}/oriB_rc.biom" \
    --table-type="OTU table" \
    --to-hdf5

#re-import flipped oriB sequences and table into QIIME 2
qiime tools import \
    --input-path "${WORK_DIR}/oriB_rc.fasta" \
    --type 'FeatureData[Sequence]' \
    --output-path "${OUT_DIR}/rep-seqs-oriB-rc.qza"

qiime tools import \
    --input-path "${WORK_DIR}/oriB_rc.biom" \
    --type 'FeatureTable[Frequency]' \
    --input-format BIOMV210Format \
    --output-path "${OUT_DIR}/table-oriB-rc.qza"

#merge oriA and flipped oriB (sum counts when ASVs match identically)
qiime feature-table merge \
    --i-tables "${OUT_DIR}/table-oriA.qza" \
    --i-tables "${OUT_DIR}/table-oriB-rc.qza" \
    --p-overlap-method sum \
    --o-merged-table "${OUT_DIR}/table-merged.qza"

qiime feature-table merge-seqs \
    --i-data "${OUT_DIR}/rep-seqs-oriA.qza" \
    --i-data "${OUT_DIR}/rep-seqs-oriB-rc.qza" \
    --o-merged-data "${OUT_DIR}/rep-seqs-merged.qza"

#build summary visualizations
qiime feature-table summarize \
    --i-table "${OUT_DIR}/table-merged.qza" \
    --o-summary "${OUT_DIR}/table-merged.qzv" \
    --o-feature-frequencies "${OUT_DIR}/feature-frequencies.qza" \
    --o-sample-frequencies "${OUT_DIR}/sample-frequencies.qza"


qiime feature-table tabulate-seqs \
    --i-data "${OUT_DIR}/rep-seqs-merged.qza" \
    --o-visualization "${OUT_DIR}/rep-seqs-merged.qzv"

echo "Finished! merged outputs saved to ${OUT_DIR}/table-merged.qza and rep-seqs-merged.qza"