#!/bin/bash
# This script requires the oc command being installed in your environment 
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
if [ ! command -v oc &> /dev/null ]; then echo -e "${RED_BOLD}oc could not be found${RESET}"; exit 1; fi;
if [ -z "$OCP_TYPE" ]; then echo -e "${RED_BOLD}OCP_TYPE not set, it must be provided on the command line.${RESET}"; exit 1; fi;
echo -e "${YELLOW_BOLD}OCP_TYPE is set to $OCP_TYPE${RESET}"
if [ "$OCP_TYPE" != "ODF" ]; then echo -e "${RED_BOLD}This script is for OCP with ODF SCs${RESET}"; exit 1; fi;
echo -n -e "${MAGENTA_BOLD}"
read -p "Press <Enter> to execute script..."
echo -n -e "${RESET}" 
if [ $(oc get sc | grep default | wc -l) -gt 0 ]
then
    oc get sc | grep default | awk '{system("oc patch storageclass " $1 " --patch-file resources/99-sc-remove-default.yaml")}'
fi
oc patch storageclass ocs-storagecluster-ceph-rbd --patch-file resources/99-sc-set-default.yaml