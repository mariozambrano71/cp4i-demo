#!/bin/bash
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ ! command -v jq &> /dev/null ]; then echo "jq could not be found"; exit 1; fi;
if [ ! command -v awk &> /dev/null ]; then echo "awk could not be found"; exit 1; fi;
# BASE COLORS
BLACK='\033[30m'
RED='\033[31m'
GREEN='\033[32m'
YELLOW='\033[33m'
BLUE='\033[34m'
MAGENTA='\033[35m'
CYAN='\033[36m'
WHITE='\033[37m'
# BOLD COLORS
BLACK_BOLD='\033[1;30m'
RED_BOLD='\033[1;31m'
GREEN_BOLD='\033[1;32m'
YELLOW_BOLD='\033[1;33m'
BLUE_BOLD='\033[1;34m'
MAGENTA_BOLD='\033[1;35m'
CYAN_BOLD='\033[1;36m'
WHITE_BOLD='\033[1;37m'
# UNDERLINE COLORS
BLACK_UNDER='\033[4;30m'
RED_UNDER='\033[4;31m'
GREEN_UNDER='\033[4;32m'
YELLOW_UNDER='\033[4;33m'
BLUE_UNDER='\033[4;34m'
MAGENTA_UNDER='\033[4;35m'
CYAN_UNDER='\033[4;36m'
WHITE_UNDER='\033[4;37m'
# BOLD UNDERLINE COLORS
BLACK_BOLD_UNDER='\033[1;4;30m'
RED_BOLD_UNDER='\033[1;4;31m'
GREEN_BOLD_UNDER='\033[1;4;32m'
YELLOW_BOLD_UNDER='\033[1;4;33m'
BLUE_BOLD_UNDER='\033[1;4;34m'
MAGENTA_BOLD_UNDER='\033[1;4;35m'
CYAN_BOLD_UNDER='\033[1;4;36m'
WHITE_BOLD_UNDER='\033[1;4;37m'
# BACKGROUND COLORS
BLACK_BACK='\033[40m'
RED_BACK='\033[41m'
GREEN_BACK='\033[42m'
YELLOW_BACK='\033[43m'
BLUE_BACK='\033[44m'
MAGENTA_BACK='\033[45m'
CYAN_BACK='\033[46m'
WHITE_BACK='\033[47m'
# BACKGROUND BOLD COLORS
BLACK_BACK_BOLD='\033[1;40m'
RED_BACK_BOLD='\033[1;41m'
GREEN_BACK_BOLD='\033[1;42m'
YELLOW_BACK_BOLD='\033[1;43m'
BLUE_BACK_BOLD='\033[1;44m'
MAGENTA_BACK_BOLD='\033[1;45m'
CYAN_BACK_BOLD='\033[1;46m'
WHITE_BACK_BOLD='\033[1;47m'
# BACKGROUND UNDERLINE COLORS
BLACK_BACK_UNDER='\033[4;40m'
RED_BACK_UNDER='\033[4;41m'
GREEN_BACK_UNDER='\033[4;42m'
YELLOW_BACK_UNDER='\033[4;43m'
BLUE_BACK_UNDER='\033[4;44m'
MAGENTA_BACK_UNDER='\033[4;45m'
CYAN_BACK_UNDER='\033[4;46m'
WHITE_BACK_UNDER='\033[4;47m'
# BACKGROUND BOLD UNDERLINE COLORS
BLACK_BACK_BOLD_UNDER='\033[1;4;40m'
RED_BACK_BOLD_UNDER='\033[1;4;41m'
GREEN_BACK_BOLD_UNDER='\033[1;4;42m'
YELLOW_BACK_BOLD_UNDER='\033[1;4;43m'
BLUE_BACK_BOLD_UNDER='\033[1;4;44m'
MAGENTA_BACK_BOLD_UNDER='\033[1;4;45m'
CYAN_BACK_BOLD_UNDER='\033[1;4;46m'
WHITE_BACK_BOLD_UNDER='\033[1;4;47m'
RESET='\033[0m'
###
#echo -e "${RED}TEXT TEXT TEXT${RESET}";echo
#echo -e "${RED_BACK}TEXT TEXT TEXT${RESET}";echo
#echo -e "${RED_BOLD}TEXT TEXT TEXT${RESET}";echo
#echo -e "${RED_BACK_BOLD}TEXT TEXT TEXT${RESET}";echo
#echo -e "${RED_UNDER}TEXT TEXT TEXT${RESET}";echo
#echo -e "${RED_BACK_UNDER}TEXT TEXT TEXT${RESET}";echo
#echo -e "${RED_BOLD_UNDER}TEXT TEXT TEXT${RESET}";echo
#echo -e "${RED_BACK_BOLD_UNDER}TEXT TEXT TEXT${RESET}";echo
###
echo -e "${MAGENTA_BOLD}Checking minimum compute and operators requirements...${RESET}"
num_worker_nodes_jq=$(oc get nodes -o json | jq '.items | map(select(.metadata.labels."node-role.kubernetes.io/worker")) | map(select(.spec.taints == null)) | length')
if [[ "$num_worker_nodes_jq" -ge 3 ]]
then
    echo -e "${YELLOW_BOLD}Num Nodes ${GREEN_BOLD}Pass${RESET}"
else
    echo -e "${YELLOW_BOLD}Num Nodes ${RED}Fail${RESET}"
fi
#
#total_cpu_jq=$(oc get nodes -o json | jq '.items | map(select(.metadata.labels."node-role.kubernetes.io/worker") | .status.capacity.cpu) | map(tonumber) | add')
total_cpu_jq=$(oc get nodes -o json | jq '.items | map(select(.metadata.labels."node-role.kubernetes.io/worker")) | map(select(.spec.taints == null) | .status.capacity.cpu) | map(tonumber) | add')
if [[ "$total_cpu_jq" -ge 80 ]]
then
    #echo -e "${BLACK_BOLD}vCPU ${GREEN_BOLD}Pass${RESET}"
    #echo -e "${RED_BOLD}vCPU ${GREEN_BOLD}Pass${RESET}"
    #echo -e "${GREEN_BOLD}vCPU ${GREEN_BOLD}Pass${RESET}"
    echo -e "${YELLOW_BOLD}vCPU ${GREEN_BOLD}Pass${RESET}"
    #echo -e "${BLUE_BOLD}vCPU ${GREEN_BOLD}Pass${RESET}"
    #echo -e "${MAGENTA_BOLD}vCPU ${GREEN_BOLD}Pass${RESET}"
    #echo -e "${CYAN_BOLD}vCPU ${GREEN_BOLD}Pass${RESET}"
    #echo -e "${WHITE_BOLD}vCPU ${GREEN_BOLD}Pass${RESET}"
else
    echo -e "${YELLOW_BOLD}vCPU ${RED}Fail${RESET}"
fi
#
#total_mem_jq=$(oc get nodes -o json | jq '.items | map(select(.metadata.labels."node-role.kubernetes.io/worker") | .status.capacity.memory) | map(sub("Ki";"") | tonumber) | add')
total_mem_jq=$(oc get nodes -o json | jq '.items | map(select(.metadata.labels."node-role.kubernetes.io/worker")) | map(select(.spec.taints == null) | .status.capacity.memory) | map(sub("Ki";"") | tonumber) | add')
if [[ "$total_mem_jq" -ge 325058560 ]] 
then
    echo -e "${YELLOW_BOLD}Memory ${GREEN_BOLD}Pass${RESET}"
else
    echo -e "${YELLOW_BOLD}Memory ${RED_BOLD}Fail${RESET}"
fi
#
if [ ! -z $(oc get sc --no-headers | wc -l | awk '{if ($1+0 > 0) print "True"}') ]
then
    echo -e "${YELLOW_BOLD}Storage Classes ${GREEN_BOLD}Pass${RESET}"
else
    echo -e "${YELLOW_BOLD}Storage Classes ${RED_BOLD}Fail${RESET}"
fi
#
if [ ! -z $(oc get csv | awk '$1 ~ "openshift-pipelines-operator-rh" {print "True"}') ]
then
    echo -e "${YELLOW_BOLD}RedHat OpenShift Pipelines Operator ${GREEN_BOLD}Pass${RESET}"
else
    echo -e "${YELLOW_BOLD}RedHat OpenShift Pipelines Operator ${RED_BOLD}Fail${RESET}"
fi
#
if [ ! -z $(oc get csv | awk '$1 ~ "ibm-tz-deployer" {print "True"}') ]
then
    echo -e "${YELLOW_BOLD}IBM TZ Deployer Operator ${GREEN_BOLD}Pass${RESET}"
else
    echo -e "${YELLOW_BOLD}IBM TZ Deployer Operator ${RED_BOLD}Fail${RESET}"
fi