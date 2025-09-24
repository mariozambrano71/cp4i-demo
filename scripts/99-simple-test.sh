#!/bin/bash
source ./scripts/00-cp4i-functions.sh

PrintLn ""
ValidateEnv "SC2" "x"
ValidateOperator ""
ValidateInstance "apim-demo" "APIConnectCluster" ""