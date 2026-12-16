#!/bin/bash

#$1 Path to output directory for results
#$2 Path to BAM To FASTQ's workflow
#$3 Path to directory that contains scripts for BAM To FASTQ's workflow
#$4 Path to file of settings (=configuration file)



#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
#--- Run BAM To FASTQ's worfklow (= initialization);                           *
#--- If initialization failed:                                                 *
#    		- report failure in BAM To FASTQ's log file;                       *
#    		- report failure & report interruption of initialization of next   *
#         workflow(s) in HLA Pipeline's log file.                              *
#--- Else: update "Initialization of BAM To FASTQ" status &                    *
#    			 initialization status of next workflow in HLA                 *
#          Pipeline's log file.                                                *
#*******************************************************************************
submit_Init="${1}/0_Jobs/2_BAM_to_FASTQ/0_Initialization/1_Scripts/Init_BAMtoFASTQ.sh"
{
	echo "#!/bin/bash"
	echo "#SBATCH -J BtoF"
	echo "#SBATCH -o ${1}/0_Jobs/2_BAM_to_FASTQ/0_Initialization/2_LogFiles/Initialization_BAM_to_FASTQ.out -e ${1}/0_Jobs/2_BAM_to_FASTQ/0_Initialization/2_LogFiles/Initialization_BAM_to_FASTQ.err"
	echo "#SBATCH --mem=1000"
	echo "${2} ${3} ${4}"
	echo "ExitStatus_BAMtoFASTQ=\$?"
	echo "if [ \${ExitStatus_BAMtoFASTQ} -eq 1 ]"
	echo "then"
	echo "	sleep 90"
	echo "	echo \" \" > ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	echo \"***************************************************************************************************\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	echo -e \"**********************************\" \"\e[1mBAM_to_FASTQ\e[0m\" \"******************************\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	echo \"***************************************************************************************************\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	echo \"*  Workflow's steps: 0) Initialization;                                                           *\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	echo \"*                    1) Conversion of Bam file(s) to Fastq ;                                      *\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	echo \"*                    2) Validation of conversion.                                                 *\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	echo \"***************************************************************************************************\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	echo \" \" >> ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	echo -e \"\033[1;4mInitialization\033[0m\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	echo -e \$(date) \"---\" \"\e[1mInitialization FAILED\e[0m\" \"(see ${1}/0_Jobs/2_BAM_to_FASTQ/0_Initialization/2_LogFiles/ for more details).\" >> ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	echo \" \" >> ${1}/0_Jobs/2_BAM_to_FASTQ/BAM_to_FASTQ.log"
	echo "	sed -i -e \"s/Initialization of Bam to Fastq Conversion: is running./Initialization of Bam to Fastq Conversion: failed (see 2_BAM_to_FASTQ\/BAM_to_FASTQ.log for more details)./g\" ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "	sed -i -e \"s/Initialization of Bam to Fastq Conversion: will start after completed initialization of previous workflow./Initialization of Bam to Fastq Conversion: stopped./g\" ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "	exit 1"
	echo "else"
	echo "	sed -i -e \"s/Initialization of Bam to Fastq Conversion: is running./Initialization of Bam to Fastq Conversion: completed with success./g\" ${1}/0_Jobs/HLA_Typing_Pipeline.log"
	echo "fi"
} > "$submit_Init"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_Init
