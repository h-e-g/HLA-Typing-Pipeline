#!/bin/bash

#********************************************************************************************************************************
#**************************************************  Initialization  ************************************************************
#********************************************************************************************************************************

echo "*** Initialization ***"


#*******************************************************************************
#******************************** Arguments ************************************
#*******************************************************************************
#--- Path to directory for scripts ------
Dir_Scripts=${1}
#--- Path to configuration file ---------
source ${2}


#*******************************************************************************
#***************************** Define parameters *******************************
#*******************************************************************************

#========================================
#=== Columns of variables of interest ===
#=========== in metadata file ===========
#========================================
#--- Define column numbers --------------
SampleID=`head -n1 ${Info_File} | tr "\t" "\n" | grep -nx SampleID |  cut -d":" -f1`
BamFile=`head -n1 ${Info_File} | tr "\t" "\n" | grep -nx FileName1 |  cut -d":" -f1`

#--- Check that variables exist ---------
if [ -z $SampleID ]; then echo "ERROR: unable to find 'SampleID' in ${Info_File}"; echo -e "Process Interrupted.\n"; exit 1; fi
if [ -z $BamFile ]; then echo "ERROR: unable to find 'FileName1' in ${Info_File}"; echo -e "Process Interrupted.\n"; exit 1; fi

#========================================
#=========== Number of samples ==========
#========================================
Nb_sample=$(($(cat ${Info_File} | wc -l)-1))
echo "$Nb_sample samples detected."
#*******************************************************************************
#*************** Create directories for jobs' scripts and logfiles *************
#*******************************************************************************
#========================================
#======= HLA Reads Extraction ===========
#========================================
if [[ ! -d "${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion" ]]; then mkdir ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion; fi
if [[ ! -d "${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/1_Scripts" ]]; then mkdir ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/1_Scripts; fi
if [[ ! -d "${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/2_LogFiles" ]]; then mkdir ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/2_LogFiles; fi
#========================================
#======= Compute HLA values =============
#========================================
if [[ ! -d "${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/2_Validate_Conversion" ]]; then mkdir ${Out_Dir}//0_Jobs/2_BAM_to_FASTQ/2_Validate_Conversion; fi
if [[ ! -d "${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/2_Validate_Conversion/1_Scripts" ]]; then mkdir ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/2_Validate_Conversion/1_Scripts; fi
if [[ ! -d "${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/2_Validate_Conversion/2_LogFiles" ]]; then mkdir ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/2_Validate_Conversion/2_LogFiles; fi

#*******************************************************************************
#**********************  Create directories for results  ***********************
#*******************************************************************************
if [[ ! -d "${Out_Dir}/2_BAM_to_FASTQ" ]]; then mkdir ${Out_Dir}/2_BAM_to_FASTQ; fi
for a in `seq 2 $(($Nb_sample+1))`;
do
	sampleid=`sed -n ${a}p ${Info_File} | tr -s " " "\t" | cut -f${SampleID}`
	if [[ ! -d "${Out_Dir}/2_BAM_to_FASTQ/${sampleid}" ]]; then mkdir ${Out_Dir}/2_BAM_to_FASTQ/${sampleid}; fi
done


#*******************************************************************************
#**************************** Create Metadata file *****************************
#*******************************************************************************
#--- Load module ------------------------
module load ${Python_Module}
#--- Run script -------------------------
python ${Dir_Scripts}/2___BAM_to_FASTQ___0_0_0_Generate_Metadata_File.py ${Out_Dir}/2_BAM_to_FASTQ ${Info_File} ${Paired_End} ${SampleID}

#********************************************************************************************************************************
#****************************************************  Process  *****************************************************************
#********************************************************************************************************************************

#*******************************************************************************
#**************************** Workflow's log file ******************************
#*******************************************************************************
#========================================
#========= Generate job's script ========
#========================================

${Dir_Scripts}/2___BAM_to_FASTQ___0_0_Log0.sh ${Out_Dir} ${Nb_sample}

#========================================
#============== Run job =================
#========================================
#--- After 'Update of Ressources' ----
if [ ${Ressource_Update} = "TRUE" ]; then
	UpdateRessource_JobID=`grep -i "The final job of 'Ressource Update' workflow's is" ${Out_Dir}/0_Jobs/1_Update_Ressources/0_Initialization/2_LogFiles/Initialization_Update_Ressources.out | cut -f2 -d:`
	echo -e "BAM to FASTQ Conversion will begin after job: \c"
	echo ${UpdateRessource_JobID}
	jobLog0=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${UpdateRessource_JobID} ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/1_Scripts/Log0.sh)
#--- With no Dependency -----------------
else
	jobLog0=$(sbatch -A geh -p geh,depgg,common ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/1_Scripts/Log0.sh)
fi
#========================================
#========== Retrieve job's ID ===========
#========================================
jobIDLog0=$(echo ${jobLog0} | cut -f4 -d" ")

#*******************************************************************************
#*************************** BAM to FASTQ Conversion ***************************
#*******************************************************************************
#--- Generate job's script --------------
${Dir_Scripts}/2___BAM_to_FASTQ___1_Conversion_GenerateJob.sh ${Info_File} ${SampleID} ${BamFile} ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion ${Out_Dir}/2_BAM_to_FASTQ ${Data_Dir} ${TMP} ${Dir_Scripts}/2___BAM_to_FASTQ___1_Conversion_CommandLine.sh ${Samtools_Module} ${Java_Tool} ${Picard} ${Reference_Genome_Version} ${Paired_End}
#--- Run job ----------------------------
jobConversion=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${jobIDLog0} ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/1_Scripts/BAM_to_FASTQ_Conversion.sh)
#--- Retrieve job's ID ------------------
jobIDConversion=$(echo ${jobConversion} | cut -f4 -d" ")

#*******************************************************************************
#***************************  Workflow's LogFile  ******************************
#*******************************************************************************
#--- Generate job's script --------------
${Dir_Scripts}/2___BAM_to_FASTQ___0_1_Log1.sh ${Out_Dir} ${jobIDConversion} ${User}
#--- Run job ----------------------------
jobLog1=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${jobIDConversion} ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/1_Scripts/Log1.sh)
#--- Retrieve job's ID ------------------
jobIDLog1=$(echo ${jobLog1} | cut -f4 -d" ")


#*******************************************************************************
#***************************  Validate Conversion  *****************************
#*******************************************************************************

#--- Generate job's script --------------
${Dir_Scripts}/2___BAM_to_FASTQ___2_Validate.sh ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/2_Validate_Conversion ${Info_File} ${SampleID} ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/1_Conversion/2_LogFiles ${Out_Dir}/2_BAM_to_FASTQ
#--- Run job ----------------------------
jobValidate=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${jobIDLog1} ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/2_Validate_Conversion/1_Scripts/Validate_Conversion_Workflow.sh)
#jobValidate=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${jobIDLog0} ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/2_Validate_Conversion/1_Scripts/Validate_Conversion_Workflow.sh)
#--- Retrieve job's ID ------------------
jobIDValidate=$(echo ${jobValidate} | cut -f4 -d" ")

#*******************************************************************************
#***************************  Workflow's LogFile  ******************************
#*******************************************************************************
#--- Generate job's script --------------
${Dir_Scripts}/2___BAM_to_FASTQ___0_2_Log2.sh ${Out_Dir} ${jobIDValidate} ${User}
#--- Run job ----------------------------
jobLog2=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${jobIDValidate} ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/2_Validate_Conversion/1_Scripts/Log2.sh)
#--- Retrieve job's ID ------------------
jobIDLog2=$(echo ${jobLog2} | cut -f4 -d" ")

echo -e "The final job of 'BAM to FASTQ' workflow's is:\c"
echo ${jobIDLog2}
