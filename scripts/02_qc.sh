#!/usr/bin/env bash
set -euo pipefail

#paths relative to the root of the repository

RAW_dir="data/fastq"
FASTQC_DIR="results/fastqc"
MULTIQC_DIR="results/multiqc"

mkdir -p "${FASTQC_DIR}" "${MULTIQC_DIR}"

#run FastQC on all FASTQ files in the RAW_DIR
fastqc "${RAW_dir}"/*.fastq.gz --o "${FASTQC_DIR}" --t 4

#combine FastQC reports into a single MultiQC report
multiqc "${FASTQC_DIR}" --outdir "${MULTIQC_DIR}" --force

echo "Finished quality control. FastQC reports are in ${FASTQC_DIR}, and the MultiQC report is in ${MULTIQC_DIR}."