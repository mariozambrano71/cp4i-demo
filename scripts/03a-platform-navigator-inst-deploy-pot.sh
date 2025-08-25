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
if [ -z "$CP4I_VER" ]; then echo -e "${RED_BOLD}CP4I_VER not set, it must be provided on the command line.${RESET}"; exit 1; fi;
echo -e "${YELLOW_BOLD}CP4I_VER is set to $CP4I_VER${RESET}"
if [ "$CP4I_VER" != "SC2" ]; then echo -e "${RED_BOLD}The CP4I version is not valid. This script is for latest CD release.${RESET}"; exit 1; fi;
echo -n -e "${MAGENTA_BOLD}"
read -p "Press <Enter> to execute script..."
echo -n -e "${RESET}"
CP4I_NAMESPACE="tools"
echo -e "${BLUE_BOLD}Deploying Platform UI instance...${RESET}"
oc apply -f instances/${CP4I_VER}/01-platform-navigator-pot-instance.yaml -n ${CP4I_NAMESPACE}
echo -e "${GREEN_BOLD}Done! Check progress...${RESET}"