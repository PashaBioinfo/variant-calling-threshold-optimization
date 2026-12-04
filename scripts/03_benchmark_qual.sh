#!/usr/bin/env bash

# Inspect benchmark VCF/BED 
cd ../giab
bcftools query -f '%CHROM' HG001_benchmark.vcf.gz | sort -n | uniq
cat HG001_benchmark.bed | cut -f1 | sort -n | uniq

# Subset and index GIAB VCF and BED to chr20:1-2000000
bcftools view -r 20:1-2000000 HG001_benchmark.vcf.gz -Oz -o HG001_benchmark_chr20_2mb.vcf.gz
bcftools index -t HG001_benchmark_chr20_2mb.vcf.gz
bcftools query -f '%CHROM\n' HG001_benchmark_chr20_2mb.vcf.gz | sort -u && bcftools query -f '%POS\n' giab/HG001_benchmark_chr20_2mb.vcf.gz | sort -n | tail -1
awk -F '\t' 'BEGIN{OFS="\t"} $1=="20" && $2<2000000 && $3>0 {if($3>2000000) $3=2000000; print $1,$2,$3}' HG001_benchmark.bed > HG001_benchmark_chr20_2mb.bed
cat HG001_benchmark_chr20_2mb.bed | cut -f1 | sort -u && cat HG001_benchmark_chr20_2mb.bed | cut -f2,3 | tail -1

# Rename chr in FreeBayes VCF to match GIAB
bcftools query -f '%CHROM\n' ../variant/raw.vcf.gz | sort -n | uniq
printf "chr20\t20\n" > ../variant/chr_name.txt
cat ../variant/chr_name.txt
bcftools annotate --rename-chrs ../variant/chr_name.txt ../variant/raw.vcf -Oz -o ../variant/renamed.vcf.gz
bcftools query -f '%CHROM\n' ../variant/renamed.vcf.gz | sort -u

# Prepare and index reference for hap.py
grep '^>' ../hg19/chr20.fa 
sed 's/^>chr20/>20/' ../hg19/chr20.fa > ../hg19/chr20_happy.fa
grep '^>' ../hg19/chr20_happy.fa

# Run hap.py and check F1 values for INDELs and SNPs
conda activate happy
hap.py HG001_benchmark_chr20_2mb.vcf.gz ../variant/renamed.vcf.gz -f HG001_benchmark_chr20_2mb.bed -r ../hg19/chr20_happy.fa -o ../hap.py-qual/result --roc QUAL --engine vcfeval --threads 4
zcat ../hap.py-qual/result.roc.Locations.INDEL.csv.gz | awk -F',' 'NR>1 {print $7, $11}' | sort -k2 -g -r | head -10 | awk 'BEGIN {print "QUAL F1"} {print}' | column -t
zcat ../hap.py-qual/result.roc.Locations.SNP.csv.gz | awk -F',' 'NR>1 {print $7, $11}' | sort -k2 -g -r | head -10 | awk 'BEGIN {print "QUAL F1"} {print}' | column -t
