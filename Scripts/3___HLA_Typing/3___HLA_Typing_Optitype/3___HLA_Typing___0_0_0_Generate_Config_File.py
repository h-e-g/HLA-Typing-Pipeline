# -*- coding: utf-8 -*-

import sys

#*******************************************************************************
#*********************************** Args **************************************
#*******************************************************************************

OutDir=sys.argv[1]
threads_mapping=int(sys.argv[2])
threads_ilp=int(sys.argv[3])
unpaired_weight=sys.argv[4]

#*******************************************************************************
#********************** Write Post Alignment Info File *************************
#*******************************************************************************
#--- Open File
res=open(OutDir+"/"+"Optitype_config.ini","w")

res.write("[mapping]\n")
res.write("razers3=/usr/local/bin/razers3\n")
res.write("threads="+str(1+threads_mapping)+"\n")
res.write("\n")

res.write("[ilp]\n")
res.write("solver=cbc\n")
res.write("threads="+str(1+threads_ilp)+"\n")
res.write("\n")

res.write("[behavior]\n")
res.write("deletebam=true\n")
res.write("unpaired_weight="+unpaired_weight+"\n")
res.write("use_discordant=false\n")

#--- Close File
res.close()
