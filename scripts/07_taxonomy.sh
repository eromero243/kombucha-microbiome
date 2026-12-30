#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="data/qiime2"
CLASSIFIER="data/qiime2/classifier/SILVA138.2_SSURef_NR99_uniform_classifier_full-length.qza"
METADATA="metadata/metadata.tsv"

echo "Classifying merged ASVs"
qiime feature-classifier classify-sklearn \
  --i-classifier "${CLASSIFIER}" \
  --i-reads "${OUT_DIR}/rep-seqs-merged.qza" \
  --p-n-jobs 1 \
  --o-classification "${OUT_DIR}/taxonomy.qza"

echo "Generating taxonomy table + barplot"
qiime metadata tabulate \
  --m-input-file "${OUT_DIR}/taxonomy.qza" \
  --o-visualization "${OUT_DIR}/taxonomy.qzv"

qiime taxa barplot \
  --i-table "${OUT_DIR}/table-merged.qza" \
  --i-taxonomy "${OUT_DIR}/taxonomy.qza" \
  --m-metadata-file "${METADATA}" \
  --o-visualization "${OUT_DIR}/taxa-barplot.qzv"

echo "Done! Saved taxonomy table and barplot visualizations to ${OUT_DIR}"
