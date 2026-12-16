#!/bin/bash

#$1 Path to metadata file 
#$2 Number of the column that states the IDS of the samples in the metadata file
#$3 Number of the column that states the bam files names in the metadata file
#$4 Path to directory for BAM to FASTQ jobs
#$5 Path to directory for BAM to FASTQ results
#$6 Path to directory for input files
#$7 Path to directory for temporary storage
#$8 Path to BAM to FASTQ Conversion command line
#$9 Name of Samtools module
#$10 Path to Java Command Line
#$11 Path to Picard Command Line
#$12 Genome of reference version
#$13 Wether the sequencing was paired or single ends

#*******************************************************************************
#********************************* Arguments ***********************************
#*******************************************************************************
Info_File=${1}
nblines=$(cat ${Info_File} | wc -l)
Col_SampleName=${2}
Col_File1=${3}
Jobs_OutDir=${4}
Outdir=${5}
Indir=${6}
TMP=${7}
CommandLine=${8}
Samtools=${9}
Java=${10}
Picard=${11}
Genome=${12}
Paired_ends=${13}

#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
# For each subsample (=corresponding to one bam ):                             *
#		- retrieve sample's ID;                                                *
#		- retrieve bam file path;                                              *
#   - run Conversion command line.                                             *
#*******************************************************************************
submit_Conversion="${Jobs_OutDir}/1_Scripts/BAM_to_FASTQ_Conversion.sh"
{
  echo "#!/bin/bash"
  echo "#SBATCH -J Conversion"
  echo "#SBATCH -o ${Jobs_OutDir}/2_LogFiles/Conversion_array_%A_%a.out -e ${Jobs_OutDir}/2_LogFiles/Conversion_array_%A_%a.err"
  echo "#SBATCH --mem=40G"
  echo "#SBATCH --array=1-$((${nblines}-1))%96"
  echo "#SBATCH -c 8"
  echo "module purge"
  echo "i=\$((\${SLURM_ARRAY_TASK_ID}+1))"
  echo "samplename=\$(sed -n \${i}p ${Info_File} | tr -s \" \" \"\t\" | cut -f${Col_SampleName})"
  echo "Bam_file=\$(sed -n \${i}p ${Info_File} | tr -s \" \" \"\t\" | cut -f${Col_File1})"
  echo "${CommandLine} ${Samtools} ${Genome} ${TMP} ${Outdir} \${samplename} ${Java} ${Picard} ${Paired_ends} ${Indir}/\${Bam_file}"
} > "$submit_Conversion"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_Conversion



