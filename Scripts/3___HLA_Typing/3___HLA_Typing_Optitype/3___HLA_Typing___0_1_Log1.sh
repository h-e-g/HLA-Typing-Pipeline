#!/bin/bash

#$1 Path to output directory for results
#$2 HLA Typing job's ID
#$3 User's on Zeus/Maestro


#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
#--- Sleep to allow update of jobs' state;                                     *
#--- Retrieve states of jobs;                                                  *
#--- If one of the jobs not "COMPLETED" (="CANCELLED" or "FAILED"), report     *
#    failure in HLA Typing's log file & HLA Typing Pipeline's                  *
#    log file;                                                                 *
#--- Else (if jobs "COMPLETED"), report success and start of next step in      *
#    HLA Typing's log file.                                                    *
#*******************************************************************************
submit_Log1="${1}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/1_Scripts/Log1.sh"
{
	echo "#!/bin/bash"
	echo "#SBATCH -J L_3_1"
	echo "#SBATCH -o ${1}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/2_LogFiles/Log1.out -e ${1}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/2_LogFiles/Log1.err"
	echo "#SBATCH --mem=1000"
	echo "sleep 90"
	echo "JOB1=\$(sacct -j ${2} --user ${3} --format State | sed \"1,2d\" | sort | uniq | grep -v \"COMPLETED\")"
	echo "if [[ \${#JOB1} -ne 0 ]]"
	echo "then"
	echo "	echo -e \$(date) \"--- \e[1mComputation of HLA Values failed\e[0m (see ${1}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/2_LogFiles/ for more details).\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \" \" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo -e \$(date) \"---\" \"\e[1mComputation of HLA Values failed. HLA Typing Pipeline interrupted\e[0m.\" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "  echo \" \" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "  exit 1"
	echo "else"
	echo "	echo -e \$(date) \"---\" \"\e[1mComputation of HLA Values completed with success\e[0m.\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \" \" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "  echo -e \"\033[1;4m Validate Computation of HLA Values \033[0m\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "  echo -e \$(date) \"---\" \"Validate Computation of HLA Values is running ...\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "fi"
} > "$submit_Log1"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_Log1
