#!/bin/bash

#$1 Path to directory for Validate Workflow job
#$2 Path to raw metadata file
#$3 Number of the column that states the IDs of the samples in the raw metadata file
#$4 Path to the directory that contains Bam to Fastq Conversion log files
#$5 Path to directory that contains Alignment results


#*******************************************************************************
#********************************* Arguments ***********************************
#*******************************************************************************
Jobs_OutDir=${1}
Info_File=${2}
nblines=$(cat ${Info_File} | wc -l)
Col_SampleID=${3}
Jobs_OuDir_Bam_to_Fastq=${4}
Outdir=${5}


#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
# Check the content of Bam to Fastq Conversionlog files (check that all jobs   *
# completed with success): if so, update the Info file                         *
#*******************************************************************************
submit_ValidateWorkflow="${Jobs_OutDir}/1_Scripts/Validate_Conversion_Workflow.sh"
{
	echo "#!/bin/bash"
	echo "#SBATCH -J V_2_1"
	echo "#SBATCH -o ${Jobs_OutDir}/2_LogFiles/Validate_Conversion_Workflow.out -e ${Jobs_OutDir}/2_LogFiles/Validate_Conversion_Workflow.err"
	echo "#SBATCH --mem=1000"
	echo "module purge"
	echo "i=0"
	echo "for a in \`seq 2 ${nblines}\`;"
	echo "do"
	echo "	samplename=\`sed -n \${a}p ${Info_File} | tr -s \" \" \"\t\" | cut -f${Col_SampleID}\`"
	echo "	b=\$((\${a}-1))"
	echo "	err_BQSR=\`grep \"picard.sam.SamToFastq done. Elapsed time:\" ${Jobs_OuDir_Bam_to_Fastq}/Conversion_array_*_\${b}.err\`"
	echo "	if [ \${#err_BQSR} -eq 0 ]"
	echo "	then"
	echo "		echo \" \""
	echo "		echo \":(:( There was a problem when running Bam to Fastq Conversion for sample \${samplename} :(:(\""
	echo "		echo \" \""
	echo "	else"
	echo "		((i++))"
	echo "	fi"
	echo "done"
	echo "if [ \$i -eq $((${nblines}-1)) ]"
	echo "then"
	echo "	echo \" \""
	echo "	echo \" :) Bam to Fastq Conversion pipeline successfully executed :) \""
	echo "	echo \" \""
	echo "else"
	echo "	echo \" \""
	echo "	echo \" :( There was a problem when running the Bam to Fastq Conversion pipeline :( \""
	echo "	echo \" \""
	echo "	exit 1"
	echo "fi"
} >> "$submit_ValidateWorkflow"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_ValidateWorkflow
