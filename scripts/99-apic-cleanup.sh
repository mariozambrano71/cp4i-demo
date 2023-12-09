#!/bin/sh
# This script requires the oc command being installed in your environment 
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
######################
# SET APIC VARIABLES #
######################
APIC_INST_NAME='apic-demo'
APIC_NAMESPACE='cp4i'
#oc get pvc --no-headers -n $APIC_NAMESPACE | awk '$1 ~ "${APIC_INST_NAME}" {print $1}'
oc get pvc --no-headers -n $APIC_NAMESPACE | awk '$1 ~ "${APIC_INST_NAME}" { system("oc delete pvc " $1) }'
#oc get secret --no-headers -n $APIC_NAMESPACE | awk '$1 ~ "${APIC_INST_NAME}" {print $1}'
oc get secret --no-headers -n $APIC_NAMESPACE | awk '$1 ~ "${APIC_INST_NAME}" { system("oc delete secret " $1) }'