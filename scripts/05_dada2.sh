#!/usr/bin/env bash
set -euo pipefail

out_dir="data/qiime2"

#Orientation A: Forward primer on R1, Reverse primer on R2
echo "Running DADA2 on first orientation..."
qiime dada2 denoise-paired \
    --i-demultiplexed-seqs "${out_dir}/trimmed-oriA.qza" \
    --p-trim-left-f 0 \
    --p-trim-left-r 0 \
    --p-trunc-len-f 270 \
    --p-trunc-len-r 205 \
    --p-n-threads 4 \
    --o-table "${out_dir}/table-oriA.qza" \
    --o-representative-sequences "${out_dir}/rep-seqs-oriA.qza" \
    --o-denoising-stats "${out_dir}/stats-oriA.qza" \
    --o-base-transition-stats "${out_dir}/base-transition-stats-oriA.qza"

qiime metadata tabulate \
    --m-input-file "${out_dir}/stats-oriA.qza" \
    --o-visualization "${out_dir}/stats-oriA.qzv"

#Orientation B: Forward primer on R2, Reverse primer on R1
echo "Running DADA2 on second orientation..."
qiime dada2 denoise-paired \
    --i-demultiplexed-seqs "${out_dir}/trimmed-oriB.qza" \
    --p-trim-left-f 0 \
    --p-trim-left-r 0 \
    --p-trunc-len-f 270 \
    --p-trunc-len-r 207 \
    --p-n-threads 4 \
    --o-table "${out_dir}/table-oriB.qza" \
    --o-representative-sequences "${out_dir}/rep-seqs-oriB.qza" \
    --o-denoising-stats "${out_dir}/stats-oriB.qza" \
    --o-base-transition-stats "${out_dir}/base-transition-stats-oriB.qza"

qiime metadata tabulate \
    --m-input-file "${out_dir}/stats-oriB.qza" \
    --o-visualization "${out_dir}/stats-oriB.qzv"

echo "DADA2 denoising complete. Output files are located in ${out_dir}"