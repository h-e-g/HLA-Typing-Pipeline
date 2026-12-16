#!/bin/bash

#$1 Path to metadata file 
#$2 Number of the column that states the IDS of the samples in the metadata file
#$3 Number of the column that states the bam files names in the metadata file
#$4 Path to directory for HLA Typing jobs
#$5 Path to directory for HLA Typing results
#$6 Path to directory for input files
#$7 Path to directory for temporary storage
#$8 Path to HLA Typing Optitype command line
#$9 Name of Optitype docker container
#$10 Name of Apptainer module
#$11 Name of Samtools module
#$12 Genome of reference version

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
Optitype=${9}
Apptainer=${10}
CASE="BAM"

#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
# For each subsample (=corresponding to one bam ):                             *
#		- retrieve sample's ID;                                                    *
#		- retrieve bam file path;                                                  *
#   - run Optitype command line.                                               *
#*******************************************************************************
submit_Optitype="${Jobs_OutDir}/1_Scripts/HLA_Typing_Optitype.sh"
{
  echo "#!/bin/bash"
  echo "#SBATCH -J Optitype"
  echo "#SBATCH -o ${Jobs_OutDir}/2_LogFiles/Optitype_array_%A_%a.out -e ${Jobs_OutDir}/2_LogFiles/Optitype_array_%A_%a.err"
  echo "#SBATCH --mem=10G"
  echo "#SBATCH --array=1-$((${nblines}-1))%96"
  echo "#SBATCH -c 8"
  echo "module purge"
  echo "i=\$((\${SLURM_ARRAY_TASK_ID}+1))"
  echo "samplename=\$(sed -n \${i}p ${Info_File} | tr -s \" \" \"\t\" | cut -f${Col_SampleName})"
  echo "file=\$(sed -n \${i}p ${Info_File} | tr -s \" \" \"\t\" | cut -f${Col_File1})"
  echo "${CommandLine} ${Apptainer} ${TMP} ${Optitype} ${Outdir} \${samplename} ${CASE} ${Indir}/\${file}"
} > "$submit_Optitype"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_Optitype
