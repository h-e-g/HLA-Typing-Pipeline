#!/bin/bash

#$1 Path to output directory for results
#$2 Summarize results job's ID
#$3 User's ID on Zeus/Maestro


#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
#--- Sleep to allow update of job's state;                                     *
#--- Retrieve state of job;                                                    *
#--- If job not "COMPLETED" (="CANCELLED" or "FAILED"), report failure in      *
#   HLA Typing's log file & HLA Pipeline's log file;                           *
#--- Else (if jobs "COMPLETED"), report success & path to results in HLA       *
# Typing's log file & HLA Typing Pipeline's log file;                          *
#*******************************************************************************
submit_Log3="${1}/0_Jobs/3_HLA_Typing/3_Summarize_Results/1_Scripts/Log3.sh"
{
	echo "#!/bin/bash"
	echo "#SBATCH -J L_3_3"
	echo "#SBATCH -o ${1}/0_Jobs/3_HLA_Typing/3_Summarize_Results/2_LogFiles/Log3.out -e ${1}/0_Jobs/3_HLA_Typing/3_Summarize_Results/2_LogFiles/Log3.err"
	echo "#SBATCH --mem=1000"
	echo "sleep 90"
	echo "JOB1=\$(sacct -j ${2} --user ${3} --format State | sed \"1,2d\" | sort | uniq | grep -v \"COMPLETED\")"
	echo "if [[ \${#JOB1} -ne 0 ]]"
	echo "then"
	echo "	echo -e \$(date) \"--- \e[1mSummarizing of HLA Typing results failed\e[0m (see ${1}/0_Jobs/3_HLA_Typing/3_Summarize_Results/2_LogFiles/ for more details).\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \" \" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo -e \$(date) \"---\" \"\e[1mComputation of HLA values failed. HLA Typing Pipeline interrupted\e[0m.\" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "  echo \" \" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "  exit 1"
	echo "else"
	echo "	echo -e \$(date) \"--- \e[1mSummarizing of HLA Typing results completed with success\e[0m.\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "  echo \" \" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo -e \"\e[1;4mResults (metrics, plots & metadata file) can be found here\e[0m: ${1}/3_HLA_Typing/.\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "  echo \" \" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo -e \$(date) \"---\" \"\e[1mComputation of HLA values completed with success\e[0m. \e[4mResults (metrics, plots & metadata file) can be found here\e[0m: ${1}/3_HLA_Typing/.\" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "	echo \" \" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "fi"
} > "$submit_Log3"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_Log3

