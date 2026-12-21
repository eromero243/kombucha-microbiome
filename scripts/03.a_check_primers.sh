#!/usr/bin/env bash
set -eu pipefail

#loop through all the forward reads in the data/fastq directory
for sample in data/fastq/*_1.fastq.gz; do 
echo "id: ${sample}"
#Start of read matches (Primers 341F)
echo -n "Start of read matches (Primers 341F): "
zcat "${sample}" | sed -n '2~4p' | head -n 1000 | grep -cE '^CCTACGGG[ACGTN]GGC[ATW]GCAG' || true
#Check any where (Primers 341F)
echo -n "Any where (Primers 341F): "
zcat "${sample}" | sed -n '2~4p' | head -n 1000 | grep -cE 'CCTACGGG[ACGTN]GGC[ATW]GCAG' || true
#Check start of read
echo -n "Start of read: "
zcat "${sample}" | sed -n '2~4p' | head -n 5 | cut -c 1-30
echo
done

#loop through all the reverse reads in the data/fastq directory
for sample in data/fastq/*_2.fastq.gz; do 
echo "id: ${sample}"
#Start of read matches (Primers 805R)
echo -n "Start of read matches (Primers 805R): "
zcat "${sample}" | sed -n '2~4p' | head -n 1000 | grep -cE '^GACTAC[ACTH][ACGV]GGGTATCTAATCC' || true
#Check any where (Primers 805R)
echo -n "Any where (Primers 805R): "
zcat "${sample}" | sed -n '2~4p' | head -n 1000 | grep -cE 'GACTAC[ACTH][ACGV]GGGTATCTAATCC' ||true 
#Check start of read
echo -n "Start of read: "
zcat "${sample}" | sed -n '2~4p' | head -n 5 | cut -c 1-30
echo
done    