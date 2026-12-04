#!/usr/bin/env bash

# Create directories
mkdir NA12878
cd NA12878/
mkdir -p fastq hg19 giab alignment variant fastqc hap.py-qual

# Download NA12878 reads
cd NA12878/fastq
wget -O NA12878_R1.fastq https://swift.rc.nectar.org.au:8888/v1/AUTH_377/public/variantCalling_ADVNCD/NA12878.hiseq.wgs_chr20_2mb.30xPE.fastq_1
wget -O NA12878_R2.fastq https://swift.rc.nectar.org.au:8888/v1/AUTH_377/public/variantCalling_ADVNCD/NA12878.hiseq.wgs_chr20_2mb.30xPE.fastq_2

# Download, decompress and index reference sequence
cd ../hg19
wget -O chr20.fa.gz https://hgdownload.soe.ucsc.edu/goldenPath/hg19/chromosomes/chr20.fa.gz
gzip -dc chr20.fa.gz > chr20.fa
bwa index chr20.fa

# Download GIAB benchmark VCF, index and BED
cd ../giab
wget -O HG001_benchmark.vcf.gz https://ftp-trace.ncbi.nlm.nih.gov/ReferenceSamples/giab/release/NA12878_HG001/NISTv4.2.1/GRCh37/HG001_GRCh37_1_22_v4.2.1_benchmark.vcf.gz
wget -O HG001_benchmark.vcf.gz.tbi https://ftp-trace.ncbi.nlm.nih.gov/ReferenceSamples/giab/release/NA12878_HG001/NISTv4.2.1/GRCh37/HG001_GRCh37_1_22_v4.2.1_benchmark.vcf.gz.tbi
wget -O HG001_benchmark.bed https://ftp-trace.ncbi.nlm.nih.gov/ReferenceSamples/giab/release/NA12878_HG001/NISTv4.2.1/GRCh37/HG001_GRCh37_1_22_v4.2.1_benchmark.bed
