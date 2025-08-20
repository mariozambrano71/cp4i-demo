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
echo -e "${YELLOW_BOLD}CP4I_VER is set to $CP4I_VER${RESET}"
if [ "$CP4I_VER" != "16.1.0" ] && [ "$CP4I_VER" != "SC2" ] && [ "$CP4I_VER" != "16.1.1" ] && [ "$CP4I_VER" != "CD" ]; then echo -e "${RED_BOLD}The CP4I version is incorrect. Valid values are CD and SC2.${RESET}"; exit 1; fi;
echo -n -e "${MAGENTA_BOLD}"
read -p "Press <Enter> to execute script..."
echo -n -e "${RESET}"
###################
# INPUT VARIABLES #
###################
EEM_INST_NAME='eem-demo-mgr'
EEM_NAMESPACE='tools'
EEM_GATEWAY_ROUTE=$(oc get route "${EEM_INST_NAME}-ibm-eem-gateway" -n $EEM_NAMESPACE --ignore-not-found -o jsonpath="{.spec.host}") 
if [[ ! -z "${EEM_GATEWAY_ROUTE}" ]]
then
    ( echo "cat <<EOF" ; cat instances/${CP4I_VER}/20-eem-gateway-ea-instance.yaml ;) | \
        EEM_GATEWAY_ROUTE=${EEM_GATEWAY_ROUTE} \
        sh > temp-eem-gateway-instance.yaml
    oc apply -f temp-eem-gateway-instance.yaml -n ${EEM_NAMESPACE}
    echo -e "${BLUE_BOLD}Cleaning up temp files...${RESET}"
    rm -f temp-eem-gateway-instance.yaml
else
    echo -e "${RED_BOLD}EEM Manager instance ${EEM_INST_NAME} is not deployed in namespace ${EEM_NAMESPACE}. Check and try again.${RESET}"
fi