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
# INPUT ARGUMENTS
MIN_IND="1"
MAX_IND="20"
FROM_IND=$1
TO_IND=$2
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo -e "${RED_BOLD}oc could not be found${RESET}"; exit 1; fi;
if [[ ! -z "$FROM_IND" ]] && [[ ! -z "$TO_IND" ]]
then
    if [[ "$FROM_IND" -ge "$MIN_IND" && "$FROM_IND" -le "$MAX_IND" && "$TO_IND" -ge "$MIN_IND" && "$TO_IND" -le "$MAX_IND" && "$TO_IND" -ge "$FROM_IND" ]]
    then
        if [ -z "$CP4I_VER" ]; then echo -e "${RED_BOLD}CP4I_VER not set, it must be provided on the command line. Valid values are CD and SC2.${RESET}"; exit 1; fi;
        echo -e "${YELLOW_BOLD}CP4I_VER is set to $CP4I_VER${RESET}"
        if [ "$CP4I_VER" != "16.1.0" ] && [ "$CP4I_VER" != "SC2" ] && [ "$CP4I_VER" != "16.1.1" ] && [ "$CP4I_VER" != "CD" ]; then echo -e "${RED_BOLD}The CP4I version is not valid${RESET}"; exit 1; fi;
        echo -n -e "${MAGENTA_BOLD}"
        read -p "Press <Enter> to execute script..."
        echo -n -e "${RESET}" 
        echo "Getting info from CSV..."
        SUB_NAME=$(oc get deployment ibm-appconnect-operator -n openshift-operators -o jsonpath='{.metadata.labels.olm\.owner}')
        INST_VER=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "SwitchServer")] | .[] | select(.metadata.name == "default") | .spec.version')
        INST_LIC=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "SwitchServer")] | .[] | select(.metadata.name == "default") | .spec.license.license')
        for i in $(seq $FROM_IND $TO_IND)
        do
            NS="student$i"
            INST_NAME="ace-ss-$NS"
            ( echo "cat <<EOF" ; cat instances/${CP4I_VER}/07-ace-switch-server-instance.yaml ;) | \
                INST_NAME=${INST_NAME} \
                INST_VER=${INST_VER} \
                INST_LIC=${INST_LIC} \
                sh > ace-switch-server-instance.yaml
            echo -e "${BLUE_BOLD}Deploying ACE Switch Server instance...${RESET}"
            timestamp=$(date +%Y-%m-%d_%H:%M:%S)
            echo -e "${YELLOW_BOLD}$timestamp Starting deployment${RESET}"
            oc apply -f ace-switch-server-instance.yaml -n $NS
            echo -e "${MAGENTA_BOLD}Waiting for ace switch server instance to be ready in namespace $NS...${RESET}"
            while ! oc wait --for=jsonpath='{.status.phase}'=Ready \
                switchserver/$INST_NAME -n $NS 2>/dev/null; do sleep 30; done
            timestamp=$(date +%Y-%m-%d_%H:%M:%S)
            echo -e "${YELLOW_BOLD}$timestamp Deployment completed${RESET}"
            echo -e "${BLUE_BOLD}Cleaning up temp files...${RESET}"
            rm -f ace-switch-server-instance.yaml
            echo -e "${GREEN_BOLD}ACE Switch Server instance is ready${RESET}"
        done
    else
        echo -e "${RED_BOLD}Arguments are invalid. From and To indexes need to be numbers between 1 and 20.${RESET}"
    fi
else
    echo -e "${RED_BOLD}Two arguments are expected - From and To indexes are mandatory.${RESET}"
fi