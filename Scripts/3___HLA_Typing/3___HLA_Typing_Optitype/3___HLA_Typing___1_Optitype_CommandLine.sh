#!/bin/bash

#$1 Apptainer module name
#$2 Path to TMP directory
#$3 Name of Optitype docker container
#$4 Path to directory for HLA Typing results
#$5 Sample name
#$6 User case (paired-ends, single ends or bam)
#$7 Path to bam / fastq file
#$8 Path to second fastq file (for paired-ends only)

#*******************************************************************************
#******************************* Pull Container ********************************
#******************************************************************************


module load ${1}
apptainer pull --dir ${2} ${3}

#*******************************************************************************
#******************************* Command Line **********************************
#*******************************************************************************
echo ${6}

if [ ${6} = "BAM" ]; then
    apptainer run \
    --bind ${4}:${4} \
    --bind ${7}:${7} \
    ${3} --dna \
        --verbose \
        --input ${7} \
        --outdir ${4}/${5} \
        --prefix ${5}
        --config ${4}/3_HLA_Typing/Optitype_config.ini

elif [ ${6} = "Single" ]; then
    apptainer run  \
    --bind ${4}:${4} \
    --bind ${7}:${7} \
    ${3} --dna \
        --verbose \
        --input ${7} \
        --outdir ${4}/${5}\
        --prefix ${5}
        --config ${4}/3_HLA_Typing/Optitype_config.ini
else

   apptainer run  \
    --bind ${4}:${4} \
    --bind ${7}:${7} \
    --bind ${8}:${8} \
    ${3} --dna \
        --verbose \
        --input ${7} ${8} \
        --outdir  ${4}/${5} \
        --prefix ${5} \
        --config ${4}/3_HLA_Typing/Optitype_config.ini
fi