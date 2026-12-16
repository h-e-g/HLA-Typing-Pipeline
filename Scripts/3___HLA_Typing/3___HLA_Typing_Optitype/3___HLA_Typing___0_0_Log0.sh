#!/bin/bash

#$1 Path to output directory for results
#$2 Number of samples processed


#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
#--- Initialization of HLA Typing's log file:                                  *
#				- report initialization of HLA Typing;                         *
#				- report start of HLA Typing's first step.                     *
#--- Update of HLA Typing Pipeli,e's logfile:                                  *
#    		- report start of HLA Typing.                                      *
#*******************************************************************************
submit_Log0="${1}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/1_Scripts/Log0.sh"
{
	echo "#!/bin/bash"
	echo "#SBATCH -J L_3_0"
	echo "#SBATCH -o ${1}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/2_LogFiles/Log0.out -e ${1}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/2_LogFiles/Log0.err"
	echo "#SBATCH --mem=1000"
	echo "echo \" \" > ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo    \"***************************************************************************************************\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo -e \"**********************************\" \"\e[1mHLA_Typing\e[0m\" \"***********************************\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo    \"***************************************************************************************************\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo \"*  Workflow's steps: 0) Initialization ;                                                             *\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo \"*                    1) Computation of HLA values;                                                   *\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo \"*                    2) Validation of results.                                                       *\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo \"******************************************************************************************************\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo \" \" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo -e \"\033[1;4mInitialization\033[0m\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo -e \"Number of samples detected: ${2}.\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo \" \" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo -e \"\033[1;4mCompute HLA values \033[0m\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo -e \$(date) \"---\" \"Compute HLA values is running ...\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "echo -e \"\033[1;4m HLA Typing\033[0m\" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "echo -e \$(date) \"---\" \"HLA Typing is running (see ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log for more details) ...\" >> ${1}/0_Jobs/HLA_Typing_Pipeline.log"
} > "$submit_Log0"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_Log0
