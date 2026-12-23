#!/usr/bin/env bash
set -euo pipefail

in_qza="data/qiime2/demux-paired-end.qza"
out_dir="data/qiime2"

PRIMER_F="CCTACGGGNGGCWGCAG" #341F
PRIMER_R="GACTACHVGGGTATCTAATCC" #805R

#Orientation A: Forward primer on R1, Reverse primer on R2
echo "Trimming first orientation..."
qiime cutadapt trim-paired \
    --i-demultiplexed-sequences "${in_qza}" \
    --p-cores 4 \
    --p-front-f "${PRIMER_F}" \
    --p-front-r "${PRIMER_R}" \
    --p-overlap 5 \
    --p-match-adapter-wildcards \
    --p-match-read-wildcards \
    --p-discard-untrimmed \
    --o-trimmed-sequences "${out_dir}/trimmed-oriA.qza"

qiime demux summarize \
    --i-data "${out_dir}/trimmed-oriA.qza" \
    --o-visualization "${out_dir}/trimmed-oriA.qzv"

#Orientation B: Forward primer on R2, Reverse primer on R1
echo "Trimming second orientation..."
qiime cutadapt trim-paired \
    --i-demultiplexed-sequences "${in_qza}" \
    --p-cores 4 \
    --p-front-f "${PRIMER_R}" \
    --p-front-r "${PRIMER_F}" \
    --p-overlap 5 \
    --p-match-adapter-wildcards \
    --p-match-read-wildcards \
    --p-discard-untrimmed \
    --o-trimmed-sequences "${out_dir}/trimmed-oriB.qza"

qiime demux summarize \
    --i-data "${out_dir}/trimmed-oriB.qza" \
    --o-visualization "${out_dir}/trimmed-oriB.qzv"

echo "Primer trimming complete. Output files are located in ${out_dir}"