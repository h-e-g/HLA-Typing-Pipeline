#!/bin/bash

#$1 Path to directory for Summarize Results job
#$2 Name of R module
#$3 Path to Summarize Results script
#$4 Path to R libraries
#$5 Path to metadata file
#$6 Number of the column that states the IDs of the samples in the post alignment metadata file
#$7 Path to input/output directory (directory for Summarize Results results)

#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
# Run Summarize Results script                                                 *
#*******************************************************************************
echo "#!/bin/bash
#SBATCH -J Summary
#SBATCH -o ${1}/2_LogFiles/Summarize_Results.out -e ${1}/2_LogFiles/Summarize_Results.err
#SBATCH -c 5
#SBATCH --mem=16G
module purge
module load ${2}
Rscript ${3} ${4} ${5} ${6} ${7}" > ${1}/1_Scripts/Summarize_Results.sh


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x ${1}/1_Scripts/Summarize_Results.sh
