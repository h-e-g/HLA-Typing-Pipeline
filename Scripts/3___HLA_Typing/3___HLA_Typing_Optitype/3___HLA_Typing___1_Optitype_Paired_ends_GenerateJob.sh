#!/bin/bash

#$1 Path to metadata file 
#$2 Number of the column that states the IDS of the samples in the metadata file
#$3 Number of the column that states the R1 FASTQ file names in the metadata file
#$4 Number of the column that states the R2 FASTQ file names in the metadata file
#$5 Path to directory for HLA Typing jobs
#$6 Path to directory for HLA Typing results
#$7 Path to directory for input files
#$8 Path to directory for temporary storage
#$9 Path to HLA Typing Optitype command line
#$10 Name of Optitype docker container
#$11 Name of Apptainer module

#*******************************************************************************
#********************************* Arguments ***********************************
#*******************************************************************************

Info_File=${1}
nblines=$(cat ${Info_File} | wc -l)
Col_SampleName=${2}
Col_File1=${3}
Col_File2=${4}
Jobs_OutDir=${5}
Outdir=${6}
Indir=${7}
TMP=${8}
CommandLine=${9}
Optitype=${10}
Apptainer=${11}
CASE="Paired"

#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
# For each subsample (=corresponding to one pair of fastq files):              *
#		- retrieve sample's ID;                                                    *
#		- retrieve fastq files path;                                               *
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
  echo "file1=\$(sed -n \${i}p ${Info_File} | tr -s \" \" \"\t\" | cut -f${Col_File1})"
  echo "file2=\$(sed -n \${i}p ${Info_File} | tr -s \" \" \"\t\" | cut -f${Col_File2})"

  echo "${CommandLine} ${Apptainer} ${TMP} ${Optitype} ${Outdir} \${samplename} ${CASE} ${Indir}/\${file1} ${Indir}/\${file2} "
} > "$submit_Optitype"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_Optitype
