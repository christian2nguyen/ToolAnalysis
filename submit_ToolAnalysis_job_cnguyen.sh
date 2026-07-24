# Submit multiple wcsim parallel job batches
# James Minock (code based on other people's code as usual)

export SCRIPT_PATH=/exp/annie/app/users/jminock/grid

#jobsub_submit -G annie --dag file://${SCRIPT_PATH}/wcsim.dagnabbit

QUEUE=long

INPUT_FOLDER=/pnfs/annie/scratch/users/jminock/input
#OUTPUT_FOLDER=/pnfs/annie/scratch/users/jminock/ntuple
OUTPUT_FOLDER=/pnfs/annie/persistent/users/jminock/MRDworld
OUTPUT_WCSIM=/pnfs/annie/persistent/simulations/wcsim/G1810a0211a/standardv2.0.0_tilt_shift/world/
OUTPUT_GENIE=/pnfs/annie/persistent/simulations/genie3/G1810a0211a/standardv1.0/world/
#OUTPUT_WCSIM=/pnfs/annie/persistent/users/jminock/wcsim_rock2
#OUTPUT_GENIE=/pnfs/annie/persistent/users/jminock/genie_rock2
OUTPUT_G4DIRT=/pnfs/annie/persistent/simulations/g4dirt/G1810a0211a/standardv1.0/tank/
#OUTPUT_TA=/pnfs/annie/persistent/analysis/v1.3.0/MC/tank_tilt_shift/
OUTPUT_TA=/pnfs/annie/persistent/users/jminock/control
GENIE_FOLDER=/pnfs/annie/scratch/users/jminock/genie
G4DIRT_FOLDER=/pnfs/annie/scratch/users/jminock/g4dirt
WCSIM_FOLDER=/pnfs/annie/scratch/users/jminock/wcsim

if [ ! -d ${OUTPUT_FOLDER} ]
then
    echo "${OUTPUT_FOLDER} does not exist"
    mkdir -p $OUTPUT_FOLDER
fi

redoruns=(1614 1629 1641 1650 1661 1679 1690 1695 1724 1805 1816 1822 1829 1831 1834 1837 1839 1842 1856 1885 1887 1888 1894 1903 1904 1905 1911 1916 1933 1934)

#there are 20000 events per GENIE and ANNIEDirt file
#only 1000 events per wcsim can be run on the grid in a reasonable amount of time
#loop through batches of 20 parallel jobs that use the same inputs files
for RUN in {0..3999} #skip 4661
do
    for SUBRUN in 0 #{0..19}
    do
        if [[ -f ${OUTPUT_FOLDER}/PhaseIITree_0.${RUN}.${SUBRUN}.root ]]
        then
            continue
        fi
        if [[ ! -f ${OUTPUT_WCSIM}/pmt/wcsim_0.${RUN}.${SUBRUN}.root ]]
        then
            continue
        fi
#        if [[ ! -f ${WCSIM_FOLDER}/wcsim_0.${RUN}.${SUBRUN}.root ]]
#        then
#            ifdh cp -D ${OUTPUT_WCSIM}/pmt/wcsim_0.${RUN}.${SUBRUN}.root ${WCSIM_FOLDER}/
#        fi
#        if [[ ! -f ${WCSIM_FOLDER}/wcsim_lappd_0.${RUN}.${SUBRUN}.root ]]
#        then
#            ifdh cp -D ${OUTPUT_WCSIM}/lappd/wcsim_lappd_0.${RUN}.${SUBRUN}.root ${WCSIM_FOLDER}/
#        fi
#        if [[ ! -f ${GENIE_FOLDER}/gntp.${RUN}.ghep.root ]]
#        then
#            ifdh cp -D ${OUTPUT_GENIE}/gntp.${RUN}.ghep.root ${GENIE_FOLDER}/ 
#        fi
	echo "Submitting job... ${RUN} ${SUBRUN}"
        jobsub_submit --memory=4000MB --expected-lifetime=${QUEUE} -G annie --disk=40GB --blacklist=Omaha,Wisconsin --onsite-only \
                -f ${INPUT_FOLDER}/run_toolanalysis.sh \
                -f ${INPUT_FOLDER}/TA.tar.gz \
                -f ${OUTPUT_GENIE}/gntp.${RUN}.ghep.root \
                -f ${OUTPUT_WCSIM}/pmt/wcsim_0.${RUN}.${SUBRUN}.root \
                -f ${OUTPUT_WCSIM}/lappd/wcsim_lappd_0.${RUN}.${SUBRUN}.root \
                -d OUTPUT $OUTPUT_FOLDER \
                file://${SCRIPT_PATH}/ta_grid_${SUBRUN}.sh $RUN
    done
done


