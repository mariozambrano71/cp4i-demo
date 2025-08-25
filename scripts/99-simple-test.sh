#!/bin/bash
#if [[ -f artifacts/cp4i-es-demo-topic.yaml ]] && [[ -s artifacts/cp4i-es-demo-topic.yaml ]]; then
#        echo "File exists and larger than zero."
#else
#        echo "File does not exists or has zero bytes."
#fi
#DIRECTORY="../cp4i-ace-artifacts/CP4iQMGRDEMO"
#if [[ -d "${DIRECTORY}" ]]; then
#        if [[ "$(ls -A "${DIRECTORY}")" ]]; then
#                echo "Directory exists and is not empty."
#        else
#                echo "Directory exists but is empty."
#        fi
#else
#        echo "Directory does not exist"
#fi
#MQ_CHANNEL="CP4I.ADMIN.SVRCONN"
#CHANNEL_SNI=$(echo $MQ_CHANNEL | tr '[:upper:]' '[:lower:]')
#OCP_ROUTE="${CHANNEL_SNI//./2e-}.chl.mq.ibm.com"
#echo "$OCP_ROUTE"
#MY_VAR=$1
#echo $MY_VAR
#MIN_IND="1"
#MAX_IND="20"
#FROM_IND=$1
#TO_IND=$2
#if [[ "$FROM_IND" -ge "$MIN_IND" && "$FROM_IND" -le "$MAX_IND" && "$TO_IND" -ge "$MIN_IND" && "$TO_IND" -le "$MAX_IND" && "$TO_IND" -ge "$FROM_IND" ]]
#then
#    for i in $(seq $FROM_IND $TO_IND); do
#    echo "Current number: $i"
#    done
#else
#  echo "Error!"
#fi
#export cp4i_role_name="assets-viewer"
#export cp4i_role_name="viewer"
BLUE_BOLD='\033[1;34m'
RESET='\033[0m'
#cp4i_roles=("assets-viewer")
#for cp4i_role_name in "${cp4i_roles[@]}"
#do
#  echo -e "${BLUE_BOLD}Getting id for role $cp4i_role_name...${RESET}"
#  cp4i_role_id=$(jq --arg role_name $cp4i_role_name -r '.[] | select(.name == $role_name) | .id' keycloak-roles.json) 
#  echo $cp4i_role_id
#done
#if [ "$#" -ge "1" ]; then
#    echo "Script received arguments."
#    echo "Argument 1: $1"
#else
#    echo "Usage: $0 <student-porg>"
#fi
#if [[ "$TERM_PROGRAM" == "vscode" ]]; then
#    echo "Running in VS Code terminal."
#    # Further checks to distinguish between direct invocation and invocation by another script
#else
#    echo "Not running in VS Code terminal."
#fi
SEARCH_STRING="student0"
FILE_NAME="openldap-seed-configuration.txt"

# Search for the string in the file and print matching lines
#grep "$SEARCH_STRING" "$FILE_NAME"

#grep -i "$SEARCH_STRING" "$FILE_NAME"

#grep -c "$SEARCH_STRING" "$FILE_NAME"

grep -q "$SEARCH_STRING" "$FILE_NAME"
if [ $? -eq 0 ]; then
    echo "String found."
else
    echo "String not found."
fi