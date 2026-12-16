#rm -fr /pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/Results_Bam/0*/3_HLA_Typing/*
#rm -fr /pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/Results_Bam/3_HLA_Typing/*
rm -fr /pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/Results_Bam/
#rm -fr /pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/Results_MI/
#rm -fr /pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/ResultsNGSEFS/*

#--- Define Path to Settings (=configuration file)
ConfigurationFile=/pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/settings.txt
#ConfigurationFile=/pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/settings_MI.txt
#ConfigurationFile=/pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/settings_fastq.txt

#--- Run HS Bioinformatic Processing
/pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/Scripts/HLA_Pipeline_Workflow.sh ${ConfigurationFile}