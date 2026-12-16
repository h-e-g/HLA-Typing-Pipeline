#!/bin/bash

#$1 Path to output directory for results
#$2 Path to HLA Typing's workflow
#$3 Path to directory that contains scripts for HLA Typing's workflow
#$4 Path to file of settings (=configuration file)



#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
#--- Run HLA Typing's worfklow (= initialization);                             *
#--- If initialization failed:                                                 *
#    		- report failure in HLA Typing's log file;                         *
#    		- report failure & report interruption of initialization of next   *
#         workflow(s) in HLA Pipeline's log file.                              *
#--- Else: update "Initialization of HLA Typing" status &                      *
#    			 initialization status of next workflow in bioinformatic       *
#          processing's log file.                                              *
#*******************************************************************************
submit_Init="${1}/0_Jobs/3_HLA_Typing/0_Initialization/1_Scripts/Init_HLATyping.sh"
{
	echo "#!/bin/bash"
	echo "#SBATCH -J HLA"
	echo "#SBATCH -o ${1}/0_Jobs/3_HLA_Typing/0_Initialization/2_LogFiles/Initialization_HLATyping.out -e ${1}/0_Jobs/3_HLA_Typing/0_Initialization/2_LogFiles/Initialization_HLATyping.err"
	echo "#SBATCH --mem=1000"
	echo "${2} ${3} ${4}"
	echo "ExitStatus_HLATyping=\$?"
	echo "if [ \${ExitStatus_HLATyping} -eq 1 ]"
	echo "then"
	echo "	sleep 90"
	echo "	echo \" \" > ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \"***************************************************************************************************\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo -e \"**********************************\" \"\e[1mHLA_Typing\e[0m\" \"***********************************\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \"***************************************************************************************************\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \"*  Workflow's steps: 0) Initialization;                                                           *\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \"*                    1) Extraction of HLA reads;                                                  *\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \"*                    2) Computation of HLA values;                                                *\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \"*                    3) Validation of results.                                                    *\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \"***************************************************************************************************\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \" \" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo -e \"\033[1;4mInitialization\033[0m\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo -e \$(date) \"---\" \"\e[1mInitialization FAILED\e[0m\" \"(see ${1}/0_Jobs/3_HLA_Typing/0_Initialization/2_LogFiles/ for more details).\" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	echo \" \" >> ${1}/0_Jobs/3_HLA_Typing/HLA_Typing.log"
	echo "	sed -i -e \"s/Initialization of HLA Typing: is running./Initialization of HLA Typing: failed (see 3_HLA_Typing\/HLA_Typing.log for more details)./g\" ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "	sed -i -e \"s/Initialization of HLA Typing: will start after completed initialization of previous workflow./Initialization of HLA Typing: stopped./g\" ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "	exit 1"
	echo "else"
	echo "	sed -i -e \"s/Initialization of HLA Typing: is running./Initialization of HLA Typing: completed with success./g\" ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "fi"
} > "$submit_Init"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_Init
