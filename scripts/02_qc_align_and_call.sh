# FastQC
fastqc NA12878_R1.fastq -o ../fastqc
fastqc NA12878_R2.fastq -o ../fastqc
cd ../fastqc
# python3 -m http.server 8000  # open http://localhost:8000/ in browser if you want to view FastQC reports manually.

# Alignment
cd ../fastq
bwa mem -t 4 -R '@RG\tID:20FUKAAXX100202.5\tSM:NA12878\tPL:ILLUMINA' ../hg19/chr20.fa NA12878_R1.fastq NA12878_R2.fastq > ../alignment/NA12878.sam

# SAM to BAM, sorting, duplicate marking and coverage calculation
samtools view -b -o ../alignment/NA12878.bam ../alignment/NA12878.sam
cd ../alignment
samtools view -H NA12878.bam | grep '^@RG'
samtools flagstat NA12878.bam OR samtools flagstat NA12878.bam | grep -E 'primary mapped|properly paired'
samtools sort -@ 4 -o NA12878_sorted.bam NA12878.bam
samtools view -H NA12878_sorted.bam | grep 'SO:'

java -jar ~/gatk-4.6.2.0/gatk-package-4.6.2.0-local.jar MarkDuplicates -I NA12878_sorted.bam -O NA12878_marked.bam -M NA12878_dup_metrics.txt
grep -A1 'PERCENT_DUPLICATION' NA12878_dup_metrics.txt | awk '{print $(NF-1)'}

samtools index NA12878_marked.bam

printf "chr20\t0\t2000000\tchr20_2mb\t0\t+\n" > chr20_2mb.bed
cat chr20_2mb.bed

samtools depth -a -b chr20_2mb.bed NA12878_marked.bam | awk '{sum += $3; n += 1} END {print sum/n}'
echo "$(samtools depth -a -b chr20_2mb.bed NA12878_marked.bam | awk '$3>=15 {count += 1} END {print count}') / $(samtools depth -a -b chr20_2mb.bed NA12878_marked.bam | awk '{count += 1} END {print count}') * 100" | bc -l

# Reference indexing and variant calling with FreeBayes
samtools faidx ../hg19/chr20.fa

freebayes -f ../hg19/chr20.fa -b NA12878_marked.bam --genotype-qualities > ../variant/raw.vcf
