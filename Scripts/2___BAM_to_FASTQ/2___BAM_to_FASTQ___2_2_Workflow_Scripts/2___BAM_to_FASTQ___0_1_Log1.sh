#!/bin/bash

#$1 Path to output directory for results
#$2 Bam to Fastq Conversion job's ID
#$3 User's on Zeus/Maestro


#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
#--- Sleep to allow update of jobs' state;                                     *
#--- Retrieve states of jobs;                                                  *
#--- If one of the jobs not "COMPLETED" (="CANCELLED" or "FAILED"), report     *
#    failure in Bam to Fastq Conversion's log file & HLA Typing Pipeline's     *
#    log file;                                                                 *
#--- Else (if jobs "COMPLETED"), report success and start of next step in      *
#    Bam to Fastq Conversion's log file.                                       *
#*******************************************************************************
submit_Log1="${1}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/1_Scripts/Log1.sh"
{
	echo "#!/bin/bash"
	echo "#SBATCH -J L_2_1"
	echo "#SBATCH -o ${1}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/2_LogFiles/Log1.out -e ${1}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/2_LogFiles/Log1.err"
	echo "#SBATCH --mem=1000"
	echo "sleep 90"
	echo "JOB1=\$(sacct -j ${2} --user ${3} --format State | sed \"1,2d\" | sort | uniq | grep -v \"COMPLETED\")"
	echo "if [[ \${#JOB1} -ne 0 ]]"
	echo "then"
	echo "	echo -e \$(date) \"--- \e[1mBam to Fastq Conversion failed\e[0m (see ${1}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/2_LogFiles/ for more details).\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "	echo \" \" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "	echo -e \$(date) \"---\" \"\e[1mBam to Fastq Conversion failed. HLA Typing Pipeline interrupted\e[0m.\" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "  echo \" \" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "  exit 1"
	echo "else"
	echo "	echo -e \$(date) \"---\" \"\e[1mBam to Fastq Conversion completed with success\e[0m.\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "	echo \" \" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "  echo -e \"\033[1;4m Validate Bam to Fastq Conversion \033[0m\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "  echo -e \$(date) \"---\" \"Validate Bam to Fastq is running ...\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/Bam_to_Fastq.log"
	echo "fi"
} > "$submit_Log1"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_Log1
