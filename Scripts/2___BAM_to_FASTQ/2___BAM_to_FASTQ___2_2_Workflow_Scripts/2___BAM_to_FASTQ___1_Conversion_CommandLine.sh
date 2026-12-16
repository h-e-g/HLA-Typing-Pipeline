#!/bin/bash

#$1 Samtools module name
#$2 Version of genome of reference (37 or 38)
#$3 TMP directory
#$4 Outpout directory for BAM to FASTQ results
#$5 Sample ID
#$6 Path to java tool
#$7 Path to picard tool
#$8 Paired_ends (TRUE) or Single_Ends (FALSE)
#$9 Bam File Path  

set -euo pipefail 

#*******************************************************************************
#******************************** Load Module **********************************
#*******************************************************************************

module load ${1}

#*******************************************************************************
#******************************* Command Line **********************************
#*******************************************************************************

echo ""
echo "$(date) --- 1. Sorting bam file"
samtools sort -@ 8 -m 4G -T ${3} --verbosity 1 -o ${4}/${5}/${5}_sorted.bam ${9}

echo ""
echo "$(date) --- 2. Indexing bam file"
samtools index ${4}/${5}/${5}_sorted.bam

echo ""
echo "$(date) --- 3. Retrieval of HLA genes coordinates "
chr6=$(samtools idxstats ${4}/${5}/${5}_sorted.bam | cut -f1 | grep -E '^chr6$|^6$')
echo ""
echo " --- Chromosomes retrieved : ---"
echo ${chr6}
[[ ${2} == "37" ]] && Coordinates=${chr6}:28,477,797-33,480,577 || Coordinates=${chr6}:28,510,120-33,480,577

echo ""
echo "$(date) --- 4.  Extracting mapped HLA reads from bam file"
#samtools view -h -b -F 0x4 ${4}/${5}/${5}_sorted.bam ${Coordinates} > ${4}/${5}/${5}.mhc.bam
samtools view -h -b -F 4 ${4}/${5}/${5}_sorted.bam ${Coordinates} > ${4}/${5}/${5}.mhc.bam

echo ""
echo "$(date) --- 5.  Extracting non mapped HLA reads from bam file"
samtools view -b -f 4 ${4}/${5}/${5}_sorted.bam > ${4}/${5}/${5}.unmap.bam

echo ""
echo "$(date) --- 6. Merging bam file"
samtools merge ${4}/${5}/${5}_merge.bam ${4}/${5}/${5}.unmap.bam ${4}/${5}/${5}.mhc.bam

# 3. Creation of Fastq file(s) 

if [ ${8} = "TRUE" ]; then

    echo ""
    echo "$(date) --- 7. Creating R1 and R2 Fastq files"

    
    ${6} -jar ${7} SamToFastq \
        -I ${4}/${5}/${5}_merge.bam \
        -F ${3}/${5}_R1_tmp.fastq \
        -F2 ${3}/${5}_R2_tmp.fastq \
        --VALIDATION_STRINGENCY LENIENT
    
    cat ${3}/${5}_R1_tmp.fastq | awk '{if(NR%4 == 1){O=$0;gsub("/1"," 1",O);print O}else{print $0}}' > ${4}/${5}/${5}_R1.fastq
    cat ${3}/${5}_R2_tmp.fastq |awk '{if(NR%4 == 1){O=$0;gsub("/2"," 2",O);print O}else{print $0}}' >${4}/${5}/${5}_R2.fastq

else 
    echo ""
    echo "$(date) --- 7. Creating one Fastq file"

    ${6} -jar ${7} SamToFastq \
        -I ${4}/${5}/${5}_merge.bam \
        -F ${4}/${5}/${5}_single.fastq \
        --VALIDATION_STRINGENCY LENIENT 
fi

echo ""
echo "$(date) --- Conversion completed"

