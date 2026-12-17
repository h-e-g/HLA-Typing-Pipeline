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
#============= Path to data =============
#========================================
if [ ${BAM_to_FASTQ} = "TRUE" ]
    then
        #--- Directory that contains bam files --
        Data_Dir=${Out_Dir}/2_BAM_to_FASTQ
        #--- Metadata file post conversion ------
        Info_File=${Out_Dir}/2_BAM_to_FASTQ/Metadata_Post_Conversion.txt
        #--- Input type post conversion
        Input_Type=FASTQ
fi

#========================================
#=== Columns of variables of interest ===
#=========== in metadata file ===========
#========================================
#--- Define column numbers --------------
SampleID=`head -n1 ${Info_File} | tr "\t" "\n" | grep -nx SampleID |  cut -d":" -f1`
FileName1=`head -n1 ${Info_File} | tr "\t" "\n" | grep -nx FileName1 |  cut -d":" -f1`
if [ $Paired_End = "TRUE" ] && [ $Input_Type = "FASTQ" ] ; then
    FileName2=`head -n1 ${Info_File} | tr "\t" "\n" | grep -nx FileName2 |  cut -d":" -f1`
fi
#--- Check that variables exist ---------
if [ -z $SampleID ]; then echo "ERROR: unable to find 'SampleID' in ${Info_File}"; echo -e "Process Interrupted.\n"; exit 1; fi
if [ -z $FileName1 ]; then echo "ERROR: unable to find 'FileName1' in ${Info_File}"; echo -e "Process Interrupted.\n"; exit 1; fi
if [ $Paired_End = "TRUE" ] && [ $Input_Type = "FASTQ" ]; then
    if [ -z $FileName2 ]; then echo "ERROR: unable to find 'FileName2' in ${Info_File}"; echo -e "Process Interrupted.\n"; exit 1; fi
fi
#========================================
#=========== Number of samples ==========
#========================================
Nb_sample=$(($(cat ${Info_File} | wc -l)-1))
echo "$Nb_sample samples detected."
#*******************************************************************************
#*************** Create directories for jobs' scripts and logfiles *************
#*******************************************************************************
#========================================
#======= Compute HLA values =============
#========================================
if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values; fi
if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/1_Scripts" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/1_Scripts; fi
if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/2_LogFiles" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/2_LogFiles; fi
#========================================
#========== Validate HLA Typing =========
#========================================
if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/2_Validate_HLA_Typing" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/2_Validate_HLA_Typing; fi
if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/2_Validate_HLA_Typing/1_Scripts" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/2_Validate_HLA_Typing/1_Scripts; fi
if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/2_Validate_HLA_Typing/2_LogFiles" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/2_Validate_HLA_Typing/2_LogFiles; fi
#*******************************************************************************
#========================================
#========== Summarize Results ===========
#========================================
if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/3_Summarize_Results" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/3_Summarize_Results; fi
if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/3_Summarize_Results/1_Scripts" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/3_Summarize_Results/1_Scripts; fi
if [[ ! -d "${Out_Dir}/0_Jobs/3_HLA_Typing/3_Summarize_Results/2_LogFiles" ]]; then mkdir ${Out_Dir}/0_Jobs/3_HLA_Typing/3_Summarize_Results/2_LogFiles; fi

#*******************************************************************************
#**********************  Create directories for results  ***********************
#*******************************************************************************
if [[ ! -d "${Out_Dir}/3_HLA_Typing" ]]; then mkdir ${Out_Dir}/3_HLA_Typing; fi
if [[ ! -d "${Out_Dir}/3_HLA_Typing/AllSamples" ]]; then mkdir ${Out_Dir}/3_HLA_Typing/AllSamples; fi
for a in `seq 2 $(($Nb_sample+1))`;
do
	sampleid=`sed -n ${a}p ${Info_File} | tr -s " " "\t" | cut -f${SampleID}`
	if [[ ! -d "${Out_Dir}/3_HLA_Typing/${sampleid}" ]]; then mkdir ${Out_Dir}/3_HLA_Typing/${sampleid}; fi
done

#*******************************************************************************
#*********************** Create Optitype Configuration file ********************
#*******************************************************************************
if [ ${Method} = "Optitype" ]; then
    #--- Load module ------------------------
    module load ${Python_Module} 
    #--- Run script -------------------------
    python ${Dir_Scripts}/3___HLA_Typing___0_0_0_Generate_Config_File.py ${Out_Dir}/3_HLA_Typing ${threads_mapping} ${threads_ilp} ${unpaired_weight}
fi
#********************************************************************************************************************************
#****************************************************  Process  *****************************************************************
#********************************************************************************************************************************

#*******************************************************************************
#**************************** Workflow's log file ******************************
#*******************************************************************************
#========================================
#========= Generate job's script ========
#========================================
${Dir_Scripts}/3___HLA_Typing___0_0_Log0.sh ${Out_Dir} ${Nb_sample}
#========================================
#============== Run job =================
#========================================
#--- After 'BAM to FASTQ Conversion' ----
if [ ${BAM_to_FASTQ} = "TRUE" ]
then
	BamToFastq_JobID=`grep -i "The final job of 'BAM to FASTQ' workflow's is" ${Out_Dir}/0_Jobs/2_BAM_to_FASTQ/0_Initialization/2_LogFiles/Initialization_BAM_to_FASTQ.out | cut -f2 -d:`
	echo -e "HLA Typing will begin after job: \c"
	echo ${BamToFastq_JobID}
	jobLog0=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${BamToFastq_JobID} ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/1_Scripts/Log0.sh)
#--- After 'Update of Ressource files' ---
elif [ ${BAM_to_FASTQ} = "FALSE" ] && [ ${Ressource_Update} = "TRUE" ]
then
	UpdateRessource_JobID=`grep -i "The final job of 'Ressource Update' workflow's is" ${Out_Dir}/0_Jobs/1_Update_Ressources/0_Initialization/2_LogFiles/Initialization_Update_Ressources.out | cut -f2 -d:`
	echo -e "HLA Typing will begin after job: \c"
	echo ${UpdateRessource_JobID}
	jobLog0=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${UpdateRessource_JobID} ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/1_Scripts/Log0.sh)
#--- With no Dependency -----------------
elif [ ${BAM_to_FASTQ} = "FALSE" ] && [ ${Ressource_Update} = "FALSE" ]
then
	jobLog0=$(sbatch -A geh -p geh,depgg,common ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/1_Scripts/Log0.sh)
fi
#========================================
#========== Retrieve job's ID ===========
#======================================== 
jobIDLog0=$(echo ${jobLog0} | cut -f4 -d" ")

#*******************************************************************************
#***************************** Compute HLA Values ******************************
#*******************************************************************************
#--- Generate job's script --------------
if [ ${Input_Type} = "FASTQ" ]; then
    if [ ${Paired_End} = "TRUE" ]; then
        ${Dir_Scripts}/3___HLA_Typing___1_${Method}_Paired_ends_GenerateJob.sh ${Info_File} ${SampleID} ${FileName1} ${FileName2} ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values ${Out_Dir}/3_HLA_Typing ${Data_Dir} ${TMP} ${Dir_Scripts}/3___HLA_Typing___1_${Method}_CommandLine.sh ${Optitype} ${Apptainer_Module} 
    else
        ${Dir_Scripts}/3___HLA_Typing___1_${Method}_Single_ends_GenerateJob.sh ${Info_File} ${SampleID} ${FileName1} ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values ${Out_Dir}/3_HLA_Typing ${Data_Dir} ${TMP} ${Dir_Scripts}/3___HLA_Typing___1_${Method}_CommandLine.sh ${Optitype} ${Apptainer_Module}
    fi
else
    ${Dir_Scripts}/3___HLA_Typing___1_${Method}_From_BAM_GenerateJob.sh ${Info_File} ${SampleID} ${FileName1} ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values ${Out_Dir}/3_HLA_Typing ${Data_Dir} ${TMP} ${Dir_Scripts}/3___HLA_Typing___1_${Method}_CommandLine.sh ${Optitype} ${Apptainer_Module} 
fi
#--- Run job ----------------------------
jobHLA_Typing=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${jobIDLog0} ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/1_Scripts/HLA_Typing_${Method}.sh)
#--- Retrieve job's ID ------------------
jobIDHLA_Typing=$(echo ${jobHLA_Typing} | cut -f4 -d" ")

#*******************************************************************************
#***************************  Workflow's LogFile  ******************************
#*******************************************************************************
#--- Generate job's script --------------
${Dir_Scripts}/3___HLA_Typing___0_1_Log1.sh ${Out_Dir} ${jobIDHLA_Typing} ${User}
#--- Run job ----------------------------
jobLog1=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${jobIDHLA_Typing} ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/1_Scripts/Log1.sh)
#--- Retrieve job's ID ------------------
jobIDLog1=$(echo ${jobLog1} | cut -f4 -d" ")


#*******************************************************************************
#***************************  Validate Conversion  *****************************
#*******************************************************************************

#--- Generate job's script --------------
${Dir_Scripts}/3___HLA_Typing___2_Validate.sh ${Out_Dir}/0_Jobs/3_HLA_Typing/2_Validate_HLA_Typing ${Nb_sample} ${Info_File} ${SampleID} ${Out_Dir}/0_Jobs/3_HLA_Typing/1_Compute_HLA_Values/2_LogFiles 
#--- Run job ----------------------------
jobValidate=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${jobIDLog1} ${Out_Dir}/0_Jobs/3_HLA_Typing/2_Validate_HLA_Typing/1_Scripts/Validate_${Method}.sh)
#--- Retrieve job's ID ------------------
jobIDValidate=$(echo ${jobValidate} | cut -f4 -d" ")


#*******************************************************************************
#***************************  Workflow's LogFile  ******************************
#*******************************************************************************
#--- Generate job's script --------------
${Dir_Scripts}/3___HLA_Typing___0_2_Log2.sh ${Out_Dir} ${jobIDValidate} ${User}
#--- Run job ----------------------------
jobLog2=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${jobIDValidate} ${Out_Dir}/0_Jobs/3_HLA_Typing/2_Validate_HLA_Typing/1_Scripts/Log2.sh)
#--- Retrieve job's ID ------------------
jobIDLog2=$(echo ${jobLog2} | cut -f4 -d" ")


#*******************************************************************************
#***************************  Workflow's LogFile  ******************************
#--- Generate job's script --------------
  ${Dir_Scripts}/3___HLA_Typing___3_Summarize_Results_Job.sh ${Out_Dir}/0_Jobs/3_HLA_Typing/3_Summarize_Results ${R_module} ${Dir_Scripts}/3___HLA_Typing___3_Summarize_Results.R ${R_Libraries} ${Info_File} ${SampleID} ${Out_Dir}/3_HLA_Typing 
  #--- Run job ----------------------------
  jobSum=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${jobIDLog2} ${Out_Dir}/0_Jobs/3_HLA_Typing/3_Summarize_Results/1_Scripts/Summarize_Results.sh 2>&1)
  #--- Retrieve jobID ---------------------
  jobIDSum=$(echo ${jobSum} | cut -f4 -d" ")

#*******************************************************************************
#***************************  Workflow's LogFile  ******************************
#*******************************************************************************
#--- Generate job's script --------------
${Dir_Scripts}/3___HLA_Typing___0_3_Log3.sh ${Out_Dir} ${jobIDValidate} ${User}
#--- Run job ----------------------------
jobLog3=$(sbatch -A geh -p geh,depgg,common --dependency=afterok:${jobIDSum} ${Out_Dir}/0_Jobs/3_HLA_Typing/3_Summarize_Results/1_Scripts/Log3.sh)
#--- Retrieve job's ID ------------------
jobIDLog3=$(echo ${jobLog3} | cut -f4 -d" ")

echo -e "The final job of 'HLA Typing' workflow's is:\c"
echo ${jobIDLog3}