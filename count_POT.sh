#!/bin/bash
# Based on /annie/app/users/dingpf/GridSub_test.sh

#OUTPUT_FOLDER=/pnfs/annie/persistent/users/jminock/genie_rock2
#OUTPUT_NTUPLE=/pnfs/annie/persistent/users/jminock/ntuple_rock2

for RUN in {0..50} #skip 4661
do
#        if [[ ! -f ${OUTPUT_FOLDER}/gntp.${RUN}.ghep.root ]]
#        then
#            continue
#        fi
#        if [[ ! -f ${OUTPUT_NTUPLE}/PhaseIITree_0.${RUN}.0.root ]]
#        then
#            continue
#        fi
        echo "RUN ${RUN} , " >> POT.txt
        echo "Starting run ${RUN}"
        sed -i "s/gntp.0.ghep.root/gntp.${RUN}.ghep.root/g" configfiles/CC_MC_RECO_POT_counting/LoadGenieEventConfig
        ./Analyse configfiles/CC_MC_RECO_POT_counting/ToolChainConfig
        sed -i "s/gntp.${RUN}.ghep.root/gntp.0.ghep.root/g" configfiles/CC_MC_RECO_POT_counting/LoadGenieEventConfig
done


### END ###
