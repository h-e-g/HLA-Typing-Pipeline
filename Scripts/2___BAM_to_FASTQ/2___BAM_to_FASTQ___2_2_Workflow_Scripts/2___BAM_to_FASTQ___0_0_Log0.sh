#!/bin/bash

#$1 Path to output directory for results
#$2 Number of samples processed


#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
#--- Initialization of HLA Typing's log file:                                  *
#				- report initialization of Bam to Fastq Conversion;            *
#				- report start of Bam to Fastq Conversion's first step.        *
#--- Update of HLA Typing Pipeline's logfile:                                  *
#    		- report start of Bam to Fastq Conversion.                         *
#*******************************************************************************
submit_Log0="${1}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/1_Scripts/Log0.sh"
{
	echo "#!/bin/bash"
	echo "#SBATCH -J L_2_0"
	echo "#SBATCH -o ${1}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/2_LogFiles/Log0.out -e ${1}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/2_LogFiles/Log0.err"
	echo "#SBATCH --mem=1000"
	echo "echo \" \" > ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo    \"***************************************************************************************************\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo -e \"**********************************\" \"\e[1mBam to Fastq Conversion\e[0m\" \"**********************\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo    \"***************************************************************************************************\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo \"*  Workflow's steps: 0) Initialization ;                                                             *\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo \"*                    1) Conversion of Bam file(s) to Fastq;                                          *\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo \"*                    2) Validation of conversion.                                                    *\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo \"******************************************************************************************************\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo \" \" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo -e \"\033[1;4mInitialization\033[0m\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo -e \"Number of samples detected: ${2}.\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo \" \" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo -e \"\033[1;4mBAM to FASTQ Conversion \033[0m\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo -e \$(date) \"---\" \"BAM to FASTQ Conversion is running ...\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "echo -e \"\033[1;4mConversion\033[0m\" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "echo -e \$(date) \"---\" \"Conversion is running (see ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log for more details) ...\" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
} > "$submit_Log0"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_Log0
