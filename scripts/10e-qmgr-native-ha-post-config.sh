#!/bin/bash
source ./scripts/00-cp4i-functions.sh
PrintLn "Build CCDT to connect to Queue Manager" "YELLOW"
###################
# INPUT VARIABLES #
###################
QMGR_NAMESPACE='cp4i-mq'
QMGR_NAME='qmgr-native-ha'
QMGR_INT_NAME='QMGRNATIVEHA'
QMGR_CHANNEL="MTLS.SVRCONN"
QMGR_CERT_LABEL="qmgr-native-ha-app"

PrintLn "Checking pre-requisites..." "BLUE"
ValidateOC
ValidateNS "$QMGR_NAMESPACE" 
ValidateOpDeployed "mq"
ValidateInstance "$QMGR_NAME" "QueueManager" "$QMGR_NAMESPACE"
PressEnter

########################
# CREATE FOLDER        #
########################
CLUSTER_NAME=$(oc config view --minify --output 'jsonpath={.clusters[].name}' | cut -d':' -f1)
if [ ! -d "artifacts/${CLUSTER_NAME}" ]; then
    mkdir "artifacts/${CLUSTER_NAME}"
fi
########################
# CREATE CCDT          #
########################
PrintLn "Generating CCDT..." "BLUE"
QMGR_HOST=$(oc get route ${QMGR_NAME}-ibm-mq-qm -n ${QMGR_NAMESPACE} -o jsonpath="{.spec.host}")
( echo "cat <<EOF" ; cat templates/template-mq-nha-ccdt.json ;) | \
    QMGR_CHANNEL=${QMGR_CHANNEL} \
    QMGR_HOST=${QMGR_HOST} \
    QMGR_INT_NAME=${QMGR_INT_NAME} \
    QMGR_CERT_LABEL=${QMGR_CERT_LABEL} \
    sh > artifacts/${CLUSTER_NAME}/mqnhaccdt.json
    
PrintLn "CCDT has been created." "GREEN"