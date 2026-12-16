#!/bin/bash

Path_to_Scripts=/pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/Scripts

#********************************************************************************************************************************
#*********************************************** Initialization Step ************************************************************
#********************************************************************************************************************************

#*******************************************************************************
#**************************** Print for user ***********************************
#*******************************************************************************
echo ""
echo    "******************************************************************************************"
echo -e "**************************" "\e[1m HLA Typing Pipeline  \e[0m" "**************************"
echo    "******************************************************************************************"
echo ""

#*******************************************************************************
#********** Check that configuration file has been provided & exists ***********
#*******************************************************************************
Settings=${1}
if [ -z $Settings ]; then echo "ERROR: file of settings is MISSING."; echo -e "Process interrupted.\n"; exit 1; fi
if [ ! -f "$Settings" ]; then echo "ERROR: file of settings $Settings DOES NOT EXIST."; echo -e "Process interrupted.\n"; exit 1; fi

#*******************************************************************************
#************************** Import configuration file **************************
#*******************************************************************************
source ${Settings}

#*******************************************************************************
#*************************** Check configuration file **************************
#*******************************************************************************
if [ -z $Ressource_Update ]; then echo "ERROR: 'Ressource_Update' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
if [ $Ressource_Update != "TRUE" ] && [ $Ressource_Update != "FALSE" ]; then echo "ERROR: INVALID VALUE for 'Ressource_Update' in ${Settings}. TRUE or FALSE expected."; echo -e "Process interrupted.\n"; exit 1; fi
if [ -z $BAM_to_FASTQ ]; then echo "ERROR: 'BAM_to_FASTQ' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
if [ $BAM_to_FASTQ != "TRUE" ] && [ $BAM_to_FASTQ != "FALSE" ]; then echo "ERROR: INVALID VALUE for 'BAM_to_FASTQ' in ${Settings}. TRUE or FALSE expected."; echo -e "Process interrupted.\n"; exit 1; fi
if [ -z $HLA_typing ]; then echo "ERROR: 'HLA_typing' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
if [ $HLA_typing != "TRUE" ] && [ $HLA_typing != "FALSE" ]; then echo "ERROR: INVALID VALUE for 'HLA_typing' in ${Settings}. TRUE or FALSE expected."; echo -e "Process interrupted.\n"; exit 1; fi

#*******************************************************************************
#**************************** Print for user ***********************************
#*******************************************************************************
#========================================
#==== None of the workflows selected ====
#========================================
if [ $Ressource_Update = "FALSE" ] && [ $BAM_to_FASTQ = "FALSE" ] && [ $HLA_typing = "FALSE" ]
then
	echo "!!! WARNING !!!"
	echo "None of the possible steps (MAJ of ressources; Conversion from BAM to FASTQ; HLA Typing) was selected."
	echo "HLA Typing won't be performed."
	echo ""
#========================================
#===== Otherwise, follow processing =====
#========================================
else
	if [ -z $Out_Dir ]
	then
		echo "ERROR: 'Out_Dir' NOT DEFINED or EMPTY in ${Settings}."
		echo -e "Process interrupted.\n"
		exit 1
	else
		BaseNameOfOutDir=$(basename $Out_Dir)
		Prefix=${Out_Dir%$BaseNameOfOutDir}
		if [ ! -d $Prefix ]
		then
			echo "ERROR: $Prefix DOES NOT EXIST. UNABLE TO CREATE 'Out_Dir': ${Out_Dir}."
			echo -e "Process interrupted.\n"
			exit 1
		else
			echo -e "\033[4mSee ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log for details.\033[0m"
			echo ""
			if [[ ! -d "${Out_Dir}" ]]; then mkdir ${Out_Dir}; fi
			if [[ ! -d "${Out_Dir}/0_Jobs" ]]; then mkdir ${Out_Dir}/0_Jobs; fi
			echo " " > ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
			echo "********************************************************************************" >> ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
			echo -e "*******************************" "\e[1mHLA Typing Pipeline\e[0m" "****************************" >> ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
			echo "********************************************************************************" >> ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
			echo " " >> ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
			echo -e "\e[1;4mInitialization\e[0m" >> ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
			if [[ $Ressource_Update = "TRUE" ]]; then echo "* Initialization of Ressource update: stopped." >> ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log; fi
			if [[ $BAM_to_FASTQ = "TRUE" ]]; then echo "*Initialization of Bam to Fastq Conversion: stopped." >> ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log; fi
			if [[ $HLA_typing = "TRUE" ]]; then echo "* Initialization of HLA Typing: stopped." >> ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log; fi
			echo " " >> ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
		fi
	fi
fi


#********************************************************************************************************************************
#************************************************* Update of Ressource Files ****************************************************
#********************************************************************************************************************************
if [ $Ressource_Update = "TRUE" ]
then
	echo -e "***" "\033[1mUpdate of Ressource Files\033[0m" "***"
	# !!!!!!!!! L'ID du job doit etre UpdateRessource_JobID
	# !!!!!!!!!  Le directory d'outpout doit etre ${Out_Dir}/1_Update_Ressources
	# !!!!!!!!! Le log de l'étape doit etre : Initialization_Update_Ressources.out
	
fi



#********************************************************************************************************************************
#******************************************** Conversion of files from BAM to FASTQ *********************************************
#********************************************************************************************************************************
if [[ $BAM_to_FASTQ = "TRUE" ]]
then
	echo -e "***" "\033[1mConversion of files from BAM to FASTQ\033[0m" "***"
	#*******************************************************************************
	#*************************** Check configuration file **************************
	#*******************************************************************************
	if [ -z $User ]; then echo "ERROR: 'User' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $TMP ]; then echo "ERROR: 'TMP' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ ! -d $TMP ]; then echo -e "ERROR: INVALID PATH TO DIRECTORY for 'TMP' in ${Settings}.\n$TMP DOES NOT EXIST."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Reference_Genome_Version ]; then echo "ERROR: 'Reference_Genome_Version' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ $Reference_Genome_Version != "37" ] && [ $Reference_Genome_Version != "38" ]; then echo "ERROR: INVALID VALUE for 'Reference_Genome_Version' in ${Settings}. 37 or 38 expected."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Data_Dir ]; then echo "ERROR: 'Data_Dir' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ ! -d $Data_Dir ]; then echo -e "ERROR: INVALID PATH TO DIRECTORY for 'Data_Dir' in ${Settings}.\n$Data_Dir DOES NOT EXIST."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Input_Type ]; then echo "ERROR: 'Input_Type' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ $Input_Type != "BAM" ] && [ $Input_Type != "FASTQ" ]; then echo "ERROR: INVALID VALUE for 'Input_Type' in ${Settings}. BAM or FASTQ expected."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Paired_End ]; then echo "ERROR: 'Paired_End' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ $Paired_End != "TRUE" ] && [ $Paired_End != "FALSE" ]; then echo "ERROR: INVALID VALUE for 'Paired_End' in ${Settings}. TRUE or FALSE expected."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Info_File ]; then echo "ERROR: 'Info_File' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ ! -f "$Info_File" ]; then echo -e "ERROR: INVALID PATH TO FILE for 'Info_File' in ${Settings}.\n$Info_File DOES NOT EXIST."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Samtools_Module ]; then echo "ERROR: 'Samtools_Module' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $(module avail samtools| grep -o "$Samtools_Module") ]; then echo -e "ERROR: INVALID MODULE for 'Samtools_Module' in ${Settings}.\nMODULE $Samtools_Module NOT AVAILABLE on maestro."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Python_Module ]; then echo "ERROR: 'Python_Module' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $(module avail Python | grep -o "$Python_Module") ]; then echo -e "ERROR: INVALID MODULE for 'Python_Module' in ${Settings}.\nMODULE $Python_Module NOT AVAILABLE on maestro."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Java_Tool ]; then echo "ERROR : 'Java_Tool' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ ! -f "$Java_Tool" ]; then echo -e "ERROR: INVALID PATH for 'Java_Tool' in ${Settings}.\n${Java_Tool} DOES NOT EXIST."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Picard ]; then echo "ERROR: 'Picard' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ ! -f "$Picard" ]; then echo -e "ERROR: INVALID PATH for 'Picard' in ${Settings}.\n${Picard} DOES NOT EXIST."; echo -e "Process interrupted.\n"; exit 1; fi
	
	###### WIP 
	# Verification que input soit bien bam

	#*******************************************************************************
	#************************* Create directories for jobs *************************
	#*******************************************************************************
	if [[ ! -d "${Out_Dir}/0_Jobs/2_BAM_to_FASTQ" ]]; then mkdir ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ; fi
	if [[ ! -d "${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/0_Initialization" ]]; then mkdir ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/0_Initialization; fi
	if [[ ! -d "${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/0_Initialization/1_Scripts" ]]; then mkdir ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/0_Initialization/1_Scripts; fi
	if [[ ! -d "${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/0_Initialization/2_LogFiles" ]]; then mkdir ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/0_Initialization/2_LogFiles; fi
	#*******************************************************************************
  #*************************** HLA Typing's initialization *************************
  #*********************************************************************************
  
	BAMtoFASTQ_Init=${Path_to_Scripts}/2___BAM_to_FASTQ/2___BAM_to_FASTQ___1_Init.sh
	BAMtoFASTQ_Workflow=${Path_to_Scripts}/2___BAM_to_FASTQ/2___BAM_to_FASTQ___2_1_Workflow.sh
	BAMtoFASTQ_ScriptDir=${Path_to_Scripts}/2___BAM_to_FASTQ/2___BAM_to_FASTQ___2_2_Workflow_Scripts
	${BAMtoFASTQ_Init} ${Out_Dir} ${BAMtoFASTQ_Workflow} ${BAMtoFASTQ_ScriptDir} ${Settings} 

	#*****************************************************************************
  #******************************** Run HLA Typing *******************************
  #*******************************************************************************
	#========================================
	#= After Ressource Update
	#========================================
  	if [ $Ressource_Update = "TRUE" ]; then
		echo "Bam To Fastq Conversion will be performed (after Updating the ressource file)."
			BAMtoFASTQ_Job=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${UpdateRessource_JobID} ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/0_Initialization/1_Scripts/Init_BAMtoFASTQ.sh)
			BAMtoFASTQ_JobID=$(echo ${BAMtoFASTQ_Job} | cut -f4 -d" ")
			sed -i -e "s/Initialization of Bam to Fastq Conversion: stopped./Initialization of Bam to Fastq Conversion: will start after completed initialization of previous workflow./g" ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
	else
	#========================================
	#====== First step of the pipeline ======= 
	#========================================
  	echo "Bam to Fastq Conversion will be performed."
		BAMtoFASTQ_Job=$(sbatch -A geh -p geh,depgg,common ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/0_Initialization/1_Scripts/Init_BAMtoFASTQ.sh)
		BAMtoFASTQ_JobID=$(echo ${BAMtoFASTQ_Job} | cut -f4 -d" ")
		
		sed -i -e "s/Initialization of Bam to Fastq Conversion: stopped./Initialization of Bam to Fastq Conversion: is running./g" ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
	fi
	echo ""
fi



#********************************************************************************************************************************
#***************************************************** HLA Typing ***************************************************************
#********************************************************************************************************************************
if [ $HLA_typing = "TRUE" ]
then
	echo -e "***" "\033[1mHLA Typing\033[0m" "***"
	#*******************************************************************************
	#*************************** Check configuration file **************************
	#*******************************************************************************
	if [ -z $User ]; then echo "ERROR: 'User' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $TMP ]; then echo "ERROR: 'TMP' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ ! -d $TMP ]; then echo -e "ERROR: INVALID PATH TO DIRECTORY for 'TMP' in ${Settings}.\n$TMP DOES NOT EXIST."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Reference_Genome_Version ]; then echo "ERROR: 'Reference_Genome_Version' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ $Reference_Genome_Version != "37" ] && [ $Reference_Genome_Version != "38" ]; then echo "ERROR: INVALID VALUE for 'Reference_Genome_Version' in ${Settings}. 37 or 38 expected."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Method ]; then echo "ERROR: 'Method' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ $Method != "Optitype" ] && [ $Method != "arcasHLA" ] && [ $Method != "HLA-LA" ] && [ $Method != "HLAHD" ] && [ $Method != "T1K" ] && [ $Method != "xHLA" ]; then echo "ERROR: INVALID VALUE for 'Method' in ${Settings}. 'Optitype' or 'arcasHLA' or 'HLA-LA' or 'HLAHD' or 'T1K' or 'xHLA' expected."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Data_Dir ]; then echo "ERROR: 'Data_Dir' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ ! -d $Data_Dir ]; then echo -e "ERROR: INVALID PATH TO DIRECTORY for 'Data_Dir' in ${Settings}.\n$Data_Dir DOES NOT EXIST."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Input_Type ]; then echo "ERROR: 'Input_Type' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ $Input_Type != "BAM" ] && [ $Input_Type != "FASTQ" ]; then echo "ERROR: INVALID VALUE for 'Input_Type' in ${Settings}. BAM or FASTQ expected."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Paired_End ]; then echo "ERROR: 'Paired_End' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ $Paired_End != "TRUE" ] && [ $Paired_End != "FALSE" ]; then echo "ERROR: INVALID VALUE for 'Paired_End' in ${Settings}. TRUE or FALSE expected."; echo -e "Process interrupted.\n"; exit 1; fi
	
	if [ -z $threads_mapping ]; then echo "ERROR: 'threads_mapping' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if ! [[ "$threads_mapping" =~ ^[1-8]$ ]]; then echo "ERROR: 'threads_mapping' MUST BE AN INTEGER BETWEEN 1 AND 8 (inclusive)."; echo -e "Process interrupted.\n"; exit 1 ; fi
	if [ -z $threads_ilp ]; then echo "ERROR: 'User' NOT DEFINED or EMPTY in ${threads_ilp}."; echo -e "Process interrupted.\n"; exit 1; fi
	if ! [[ "$threads_ilp" =~ ^[1-8]$ ]]; then echo "ERROR: 'threads_ilp' MUST BE AN INTEGER BETWEEN 1 AND 8 (inclusive)."; echo -e "Process interrupted.\n"; exit 1 ; fi
	if [ -z $unpaired_weight ]; then echo "ERROR: 'User' NOT DEFINED or EMPTY in ${unpaired_weight}."; echo -e "Process interrupted.\n"; exit 1; fi
	if ! [[ "$unpaired_weight" =~ ^(0(\.[0-9]+)?|1(\.0+)?)$ ]]; then echo "ERROR: 'unpaired_weight' MUST BE A FLOAT BETWEEN 0 AND 1 (inclusive)."; echo -e "Process interrupted.\n"; exit 1; fi
	
	
	if [ -z $Info_File ]; then echo "ERROR: 'Info_File' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ ! -f "$Info_File" ]; then echo -e "ERROR: INVALID PATH TO FILE for 'Info_File' in ${Settings}.\n$Info_File DOES NOT EXIST."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Apptainer_Module ]; then echo "ERROR: 'Apptainer_Module' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $(module avail apptainer| grep -o "$Apptainer_Module") ]; then echo -e "ERROR: INVALID MODULE for 'Apptainer_Module' in ${Settings}.\nMODULE $Apptainer_Module NOT AVAILABLE on maestro."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $Samtools_Module ]; then echo "ERROR: 'Samtools_Module' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $(module avail samtools| grep -o "$Samtools_Module") ]; then echo -e "ERROR: INVALID MODULE for 'Samtools_Module' in ${Settings}.\nMODULE $Samtools_Module NOT AVAILABLE on maestro."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $R_module ]; then echo "ERROR: 'R_module' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $(module avail R | grep -o "$R_module") ]; then echo -e "ERROR: INVALID MODULE for 'R_module' in ${Settings}.\nMODULE $R_module NOT AVAILABLE on maestro."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ -z $R_Libraries ]; then echo "ERROR: 'R_Libraries' NOT DEFINED or EMPTY in ${Settings}."; echo -e "Process interrupted.\n"; exit 1; fi
	if [ ! -d $R_Libraries ]; then echo -e "ERROR: INVALID PATH TO DIRECTORY for 'R_Libraries' in ${Settings}.\n$R_Libraries DOES NOT EXIST."; echo -e "Process interrupted.\n"; exit 1; fi
	

	##### WIP ####
	# 1. Rajouter vérification que le type d'input corresponde bien aux fichiers d'input
	# 2. Rajouter vérification que le paired-ends corresponde bien aux fichiers d'input
	# 3. Rajouter vérification que la méthode choisie soit faisable avec les paramètres d'entrée
	# Verifier que l'ona  bien l'outil nécessaire poru al méthode 
	
	#*******************************************************************************
	#************************* Create directories for jobs *************************
	#*******************************************************************************
	if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing; fi
	if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/0_Initialization" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/0_Initialization; fi
	if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/0_Initialization/1_Scripts" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/0_Initialization/1_Scripts; fi
	if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/0_Initialization/2_LogFiles" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/0_Initialization/2_LogFiles; fi
	#*******************************************************************************
  #*************************** HLA Typing's initialization *************************
  #*********************************************************************************
	HLATyping_Init=${Path_to_Scripts}/3___HLA_Typing/3___HLA_Typing___1_Init.sh
	HLATyping_Workflow=${Path_to_Scripts}/3___HLA_Typing/3___HLA_Typing___2_1_Workflow.sh
	HLATyping_ScriptDir=${Path_to_Scripts}/3___HLA_Typing/3___HLA_Typing_${Method}
	${HLATyping_Init} ${Out_Dir} ${HLATyping_Workflow} ${HLATyping_ScriptDir} ${Settings} 
	#*****************************************************************************
  #******************************** Run HLA Typing *******************************
  #*******************************************************************************
	#========================================
	#==== After BAM to FASTQ Conversion =====
	#========================================
	if [ $BAM_to_FASTQ = "TRUE" ]; then
    	echo "HLA Typing will be performed (after BAM to FASTQ Conversion)."
			HLATyping_Job=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${BAMtoFASTQ_JobID}  ${Out_Dir}/0_Jobs/3_HLA_Typing/0_Initialization/1_Scripts/Init_HLATyping.sh)
			HLATyping_JobID=$(echo ${HLATyping_Job} | cut -f4 -d" ")
			sed -i -e "s/Initialization of HLA Typing: stopped./Initialization of HLA Typing: will start after completed initialization of previous workflow./g" ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
	#========================================
	#= After Ressource Update and BAM to FASTQ 
	#========================================
  	elif [ $Ressource_Update = "TRUE" ]; then
		echo "HLA Typing will be performed (after Updating the ressource file)."
			HLATyping_Job=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${UpdateRessource_JobID} ${Out_Dir}/0_Jobs/3_HLA_Typing/0_Initialization/1_Scripts/Init_HLATyping.sh)
			HLATyping_JobID=$(echo ${HLATyping_Job} | cut -f4 -d" ")
			sed -i -e "s/Initialization of HLA Typing: stopped./Initialization of HLA Typing: will start after completed initialization of previous workflow./g" ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
	else
	#========================================
	#====== Only step of the pipeline ======= 
	#========================================
  	echo "HLA Typing will be performed."
		HLATyping_Job=$(sbatch -A geh -p geh,depgg,common ${Out_Dir}/0_Jobs/3_HLA_Typing/0_Initialization/1_Scripts/Init_HLATyping.sh)
		HLATyping_JobID=$(echo ${HLATyping_Job} | cut -f4 -d" ")
		sed -i -e "s/Initialization of HLA Typing: stopped./Initialization of HLA Typing: is running./g" ${Out_Dir}/0_Jobs/HLA_Typing_Pipeline.log
	fi
	echo ""
fi

#********************************************************************************************************************************
#***************************************************** The End ******************************************************************
#********************************************************************************************************************************
