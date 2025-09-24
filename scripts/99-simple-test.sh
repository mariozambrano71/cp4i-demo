#!/bin/bash
source ./scripts/00-cp4i-functions.sh

PrintLn "Hello World!" "CYAN"
ValidateNS "cp4i"
ValidateEnv "SC2" "cp4i"
ValidateOperator "apiconnect"
ValidateInstance "apim-demo" "APIConnectCluster" "cp4i"

#INST_TYPE="apiconnectcluster"
#oc api-resources --no-headers | awk -v apiname="${INST_TYPE}" 'tolower($NF) == tolower(apiname) {print $NF}'