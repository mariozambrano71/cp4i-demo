#!/bin/bash
# BOLD COLORS
BLACK_BOLD='\033[1;30m'
RED_BOLD='\033[1;31m'
GREEN_BOLD='\033[1;32m'
YELLOW_BOLD='\033[1;33m'
BLUE_BOLD='\033[1;34m'
MAGENTA_BOLD='\033[1;35m'
CYAN_BOLD='\033[1;36m'
WHITE_BOLD='\033[1;37m'
RESET='\033[0m'
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo -e "${RED_BOLD}oc could not be found${RESET}"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo -e "${RED_BOLD}CP4I_VER not set, it must be provided on the command line. Valid values are CD and SC2.${RESET}"; exit 1; fi;
if [ -z "$OCP_TYPE" ]; then echo -e "${RED_BOLD}OCP_TYPE not set, it must be provided on the command line. Valid values are ODF and TZEXT${RESET}"; exit 1; fi;
echo -e "${YELLOW_BOLD}CP4I_VER is set to $CP4I_VER${RESET}"
if [ "$CP4I_VER" != "16.1.0" ] && [ "$CP4I_VER" != "SC2" ] && [ "$CP4I_VER" != "16.1.1" ] && [ "$CP4I_VER" != "CD" ]; then echo -e "${RED_BOLD}The CP4I version is incorrect. Valid values are CD and SC2.${RESET}"; exit 1; fi;
echo -e "${YELLOW_BOLD}OCP_TYPE is set to $OCP_TYPE${RESET}"
echo -n -e "${MAGENTA_BOLD}"
read -p "Press <Enter> to execute script..."
echo -n -e "${RESET}"
ES_NAMESPACE='tools'
echo -e "${BLUE_BOLD}Setting Storage Class...${RESET}"
case "$OCP_TYPE" in
    "ODF")
        OCP_BLOCK_STORAGE='ocs-storagecluster-ceph-rbd'
        ;;
    "ROKS")
        OCP_BLOCK_STORAGE='ibmc-block-gold'
        ;;
    "TZEXT")
        OCP_BLOCK_STORAGE='ocs-external-storagecluster-ceph-rbd'
        ;;
   *)
      echo -e "${RED_BOLD}Incorrect Storage Class Type $OCP_TYPE. Check Environment Variable OCP_TYPE.${RESET}"
      exit 1
      ;;
esac
INST_NAME='es-demo'
( echo "cat <<EOF" ; cat instances/${CP4I_VER}/05-event-streams-ea-insecure-instance.yaml ;) | \
    OCP_BLOCK_STORAGE=${OCP_BLOCK_STORAGE} \
    sh > event-streams-instance.yaml
echo -e "${BLUE_BOLD}Deploying Event Streams instance $INST_DEMO in namespace $ES_NAMESPACE...${RESET}"
oc apply -f event-streams-instance.yaml -n ${ES_NAMESPACE}
echo -e "${BLUE_BOLD}Cleaning up temp files...${RESET}"
rm -f event-streams-instance.yaml
echo -e "${GREEN_BOLD}Done! Check progress...${RESET}"