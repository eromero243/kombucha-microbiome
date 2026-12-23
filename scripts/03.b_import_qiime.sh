#!/usr/bin/env bash
set -euo pipefail

#Paths relative to repo root
MANIFEST="metadata/manifest.tsv"
OUT_DIR="data/qiime2"

mkdir -p "${OUT_DIR}"

# Import the data into QIIME2
qiime tools import \
--type 'SampleData[PairedEndSequencesWithQuality]' \
--input-path "${MANIFEST}" \
--output-path "${OUT_DIR}/demux-paired-end.qza" \
--input-format PairedEndFastqManifestPhred33V2

#Create .qzv file for demux visualization
qiime demux summarize \
--i-data "${OUT_DIR}/demux-paired-end.qza" \
--o-visualization "${OUT_DIR}/demux-paired-end.qzv" 

echo "QIIME2 import complete. Output files are located in ${OUT_DIR}"
