#!/usr/bin/env bash
set -euo pipefail

# paths relative to the root of the repository
ACC_LIST="metadata/ERR_Acc_List.txt"
RAW_DIR="data/fastq"
SRA_CACHE="data/sra_cache"
MANIFEST="metadata/manifest.tsv"

mkdir -p "${RAW_DIR}" "${SRA_CACHE}"

# initialize QIIME2 PairedEndedFastqManifestPhred33V2 header
echo -e "sample-id\tforward-absolute-filepath\treverse-absolute-filepath" > "${MANIFEST}"

while read SAMPLE; do
    # download compressed .sra archive
    prefetch "${SAMPLE}" --output-directory "${SRA_CACHE}"

    # SRA files to FASTQ files
    fasterq-dump "${SRA_CACHE}/${SAMPLE}/${SAMPLE}.sra" \
        --outdir "${RAW_DIR}" \
        --split-files \
        --threads 4 \
        --progress
    
    #compress FASTQ files w/ gzip
    gzip -f "${RAW_DIR}/${SAMPLE}_1.fastq" "${RAW_DIR}/${SAMPLE}_2.fastq"

    # append sample info to manifest file
    FWD_PATH="$(realpath "${RAW_DIR}/${SAMPLE}_1.fastq.gz")"
    REV_PATH="$(realpath "${RAW_DIR}/${SAMPLE}_2.fastq.gz")"
    echo -e "${SAMPLE}\t${FWD_PATH}\t${REV_PATH}" >> "${MANIFEST}"
done < "${ACC_LIST}"   

#rmv SRA cache 
rm -rf "${SRA_CACHE}"
echo "Finished downloading and processing. Manifest file created at ${MANIFEST}."