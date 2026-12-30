#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="data/qiime2"
TABLE="${OUT_DIR}/table-merged.qza"
METADATA="metadata/metadata.tsv"
DEPTH=61795

echo "Building phylogeny tree"
qiime phylogeny align-to-tree-mafft-fasttree \
  --i-sequences "${OUT_DIR}/rep-seqs-merged.qza" \
  --o-alignment "${OUT_DIR}/aligned-rep-seqs.qza" \
  --o-masked-alignment "${OUT_DIR}/masked-aligned-rep-seqs.qza" \
  --o-tree "${OUT_DIR}/unrooted-tree.qza" \
  --o-rooted-tree "${OUT_DIR}/rooted-tree.qza"

echo "Done! Saved phylogeny tree to ${OUT_DIR}"

echo "Calculating diversity metric"
qiime diversity core-metrics-phylogenetic \
  --i-phylogeny "${OUT_DIR}/rooted-tree.qza" \
  --i-table "${TABLE}" \
  --p-sampling-depth "${DEPTH}" \
  --m-metadata-file "${METADATA}" \
  --output-dir "${OUT_DIR}/core-metrics-results"

echo "Done! Saved core metrics results to ${OUT_DIR}/core-metrics-results"
