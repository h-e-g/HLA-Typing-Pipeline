#!/usr/bin/env Rscript

#args[1] Path to R libraries
#args[2] Path to metadata file
#args[3] Number of the column that states the IDs of the samples in the metadata file
#args[4] Path to input/output directory (directory for HLA Typing results)
#*******************************************************************************
#****************************** Initial Step ***********************************
#*******************************************************************************
options(stringsAsFactors=FALSE,max.print=9999)
args = commandArgs(trailingOnly=TRUE)
#.libPaths(c("/pasteur/helix/projects/IGSR/R_libraries/4.4_new", .libPaths()))
# args = c("/pasteur/helix/projects/IGSR/R_libraries/4.4_new",
#         "/pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/Data/metadata_bam.tsv",
#         "1",
#         "/pasteur/helix/projects/IGSR/HLA_Typing_Pipeline/Results/3_HLA_Typing/")


.libPaths(new = args[1])         
library(ggplot2)
library(tidyr)
library(parallel)
CPUs = detectCores()-1

#*******************************************************************************
#********************* Load post-alignment metadata file ***********************
#*******************************************************************************
f<-read.table(args[2],h=T)


#*******************************************************************************
#****************************** Obtain SampleIDs *******************************
#*******************************************************************************
samples<-f[,as.numeric(args[3])]


#*******************************************************************************
#********************* Generate the DataFrame of HLA Typing ********************
#*******************************************************************************
HLA<-data.frame()
for (i in 1:length(samples)){
  HLA_all<-read.delim(paste(args[4],"/", samples[i],"/",samples[i],"_result.tsv",sep=""),h=T,dec=",")
  HLA<-rbind(HLA,cbind(samples[i],HLA_all[1,2:9]))
  #COV<-rbind(COV,cbind(samples[i],aut_cov[1,c(9,27)],X_cov[1,c(9,27)]))
}
colnames(HLA)<-c("SampleID","A1","A2","B1","B2","C1","C2", "Reads", "Objective")

HLA[,8]<-as.numeric(as.character(HLA[,8]))
HLA[,9]<-as.numeric(as.character(HLA[,9]))


#*******************************************************************************
#***************************** Generate Outputs ********************************
#*******************************************************************************

write.table(HLA,paste(args[4],"/AllSamples/HLA_Typing.tsv",sep=""),row.names=FALSE,sep="\t",quote=FALSE)

