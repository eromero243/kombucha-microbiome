#!/usr/bin/env python3
import hashlib

pairs = {"A":"T", "T":"A", "C":"G", "G":"C", "N":"N"}

oriA_fasta = "data/qiime2/tmp_merge/oriA_seqs/dna-sequences.fasta"
oriB_fasta = "data/qiime2/tmp_merge/oriB_seqs/dna-sequences.fasta"
oriB_tsv  = "data/qiime2/tmp_merge/oriB_table.tsv"
out_fasta = "data/qiime2/tmp_merge/oriB_rc.fasta"
out_tsv = "data/qiime2/tmp_merge/oriB_rc.tsv"

id_map = {}

#Flip each oriB sequence and build old id to new id map
with open(oriB_fasta, 'r') as in_f, open(out_fasta, 'w') as out_f:
    for line in in_f:
        line = line.strip()
        if not line:
            continue
        if line.startswith(">"):
            old_id = line[1:]
        else:
            revcomp_seq = ""
            for base in line.upper()[::-1]:
                revcomp_seq += pairs[base]
            new_id = hashlib.md5(revcomp_seq.encode()).hexdigest()
            id_map[old_id] = new_id
            out_f.write(f">{new_id}\n{revcomp_seq}\n")

#Swap old IDs with new IDs in table
with open(oriB_tsv, 'r') as in_tsv, open(out_tsv, 'w') as out_f:
    for line in in_tsv:
        if line.startswith("#"):
            out_f.write(line)
        elif line.strip():
            parts = line.strip().split("\t")
            parts[0] = id_map.get(parts[0], parts[0])
            out_f.write("\t".join(parts) + "\n")

#Check how many flipped oriB sequences match oriA
oriA_ids = set()
with open(oriA_fasta, 'r') as f:
    for line in f:
        if line.startswith(">"):
            oriA_ids.add(line[1:].strip())

matches = 0
for new_id in id_map.values():
    if new_id in oriA_ids:
        matches += 1

print(f"Flipped {len(id_map)} oriB sequences")
print(f"Number of flipped oriB sequences matching oriA: {matches}")