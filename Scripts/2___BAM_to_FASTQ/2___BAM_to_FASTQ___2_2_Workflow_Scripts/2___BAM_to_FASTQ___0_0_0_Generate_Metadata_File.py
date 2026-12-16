# -*- coding: utf-8 -*-

import sys


#*******************************************************************************
#*********************************** Args **************************************
#*******************************************************************************
OutDir=sys.argv[1]
PathToInfoFile=sys.argv[2]
PairedEnds=sys.argv[3]
col_sampleID=int(sys.argv[4])-1



#*******************************************************************************
#**************** Retrieve Fields of Interest from Info File *******************
#*******************************************************************************
Samples=[]

#--- Open and Read Info File
info=open(PathToInfoFile,"r")
line_info=info.readline() # Remove Header line
line_info=info.readline()
while line_info:
	ls_info=line_info.split("\n")[0].split("\t")
	#--- Store Fields
	Samples.append(ls_info[col_sampleID])
	line_info=info.readline()
#--- Close Info File
info.close()
#--- Order List of Samples
Samples.sort()


#*******************************************************************************
#********************** Write Post Alignment Info File *************************
#*******************************************************************************
#--- Open File
res=open(OutDir+"/"+"Metadata_Post_Conversion.txt","w")
#--- Write Header
if(PairedEnds=="TRUE"):
    res.write("SampleID\tFileName1\tFileName2\n")
else:
    res.write("SampleID\tFileName1\n")
#--- Fill File
for a in range(len(Samples)):
    res.write(Samples[a])
    res.write("\t")
    if(PairedEnds=="TRUE"):
        res.write(Samples[a]+"/"+Samples[a]+"_R1.fastq")
        res.write("\t")
        res.write(Samples[a]+"/"+Samples[a]+"_R2.fastq")
    else:
        res.write(Samples[a]+"/"+Samples[a]+"_single.fastq")
    res.write("\n")

#--- Close File
res.close()
