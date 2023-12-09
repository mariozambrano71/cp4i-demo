#!/bin/sh
# This script requires the oc command being installed in your environment 
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
######################
# SET APIC VARIABLES #
######################
ACE_INST_NAME='jgr-ace-bake-ace'
ACE_NAMESPACE='cp4i'
TARGET_URL=$(oc get IntegrationRuntime $ACE_INST_NAME -n $ACE_NAMESPACE -o jsonpath='{.status.endpoints[0].uri}')'/jgraceivt/v1/hello'
echo "Invoking Integration Runtime endpoint:"
echo
curl $TARGET_URL; echo
echo