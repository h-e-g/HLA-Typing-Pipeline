#!/bin/bash

#$1 Path to directory for Validate Optitype job
#$2 Number of samples processed
#$3 Path metadata file
#$4 Number of the column that states the IDs of the samples in the metadata file
#$5 Path to the directory that contains Optitype log files


#*******************************************************************************
#************************* Write the script to run *****************************
#*******************************************************************************
submit_ValidateOptitype="${1}/1_Scripts/Validate_Optitype.sh"

{
	echo "#!/bin/bash"
	echo "#SBATCH -J V_3_Opti"
	echo "#SBATCH -o ${1}/2_LogFiles/Validate_Optitype.out -e ${1}/2_LogFiles/Validate_Optitype.err"
	echo "#SBATCH --mem=1000"
	echo "module purge"
	
	echo "expected_count=1"
	echo "echo \"Expected files per sample: \$expected_count\""
	# --------------------------------------

	echo "i=0"
	echo "for a in \`seq 2 $((${2}+1))\`;"
	echo "do"
	echo "	sampleid=\`sed -n \${a}p ${3} | tr -s \" \" \"\t\" | cut -f${4}\`"
	echo "	b=\$((\${a}-1))"
	echo "	err_Optitype=\`grep \"Result dataframe has been constructed...\" ${5}/Optitype_array_*_\${b}.out | wc -l \`"
	echo "	echo \"Sample \${sampleid}: Found \${err_Optitype} lines (Expected: \${expected_count})\""
	
	echo "	if [ \${err_Optitype} -ne \${expected_count} ]"
	echo "	then"
	echo "		echo \" \""
	echo "		echo \":(:( There was a problem when running Optitype for sample \${sampleid} :(:(\""
	echo "		echo \"Expected: \${expected_count}, Got: \${err_Optitype}\""
	echo "		echo \" \""
	echo "	else"
	echo "		((i++))"
	echo "	fi"
	echo "done"
	
	echo "if [ \$i -eq ${2} ]"
	echo "then"
	echo "	echo \" \""
	echo "	echo \" :) Optitype step successfully executed :) \""
	echo "	echo \" \""
	echo "else"
	echo "	echo \" \""
	echo "	echo \" :( There was a problem when running the Optitype step :( \""
	echo "	echo \" \""
	echo "	exit 1"
	echo "fi"
} > "$submit_ValidateOptitype"


#*******************************************************************************
#********************************* Permission **********************************
#*******************************************************************************
chmod +x $submit_ValidateOptitype