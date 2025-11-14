#!/bin/bash
source ./scripts/00-cp4i-functions.sh
PrintLn "Build CCDT to connect to Queue Manager" "YELLOW"
###################
# INPUT VARIABLES #
###################
QMGR_DCS=(london rome)
QMGR_NAME='exampleqm'
QMGR_INT_NAME='EXAMPLEQM'
QMGR_CHANNEL_BASE="MTLS.SVRCONN."

PrintLn "Checking pre-requisites..." "BLUE"
ValidateOC
ValidateOpDeployed "mq"
for DC in "${QMGR_DCS[@]}"; do
    ValidateNS "$DC" 
    ValidateInstance "$QMGR_NAME" "QueueManager" "$DC"
done
PressEnter

#################
# CREATE FOLDER #
#################
CLUSTER_NAME=$(oc config view --minify --output 'jsonpath={.clusters[].name}' | cut -d':' -f1)
if [ ! -d "artifacts/${CLUSTER_NAME}" ]; then
    mkdir "artifacts/${CLUSTER_NAME}"
fi

###############
# CREATE CCDT #
###############
PrintLn "Creating CCDTs for CRR Queue Managers..." "BLUE"
for DC in "${QMGR_DCS[@]}"; do
    QMGR_HOST=$(oc get route ${QMGR_NAME}-ibm-mq-qm -n $DC -o jsonpath="{.spec.host}")
    QMGR_DC_NAME=$(echo $DC | tr '[:lower:]' '[:upper:]')
    QMGR_CHANNEL=${QMGR_CHANNEL_BASE}${QMGR_DC_NAME}
    QMGR_CERT_LABEL="nhacrr-$DC-app"
    ( echo "cat <<EOF" ; cat templates/template-mq-crr-ccdt.json ;) | \
        QMGR_CHANNEL=${QMGR_CHANNEL} \
        QMGR_HOST=${QMGR_HOST} \
        QMGR_INT_NAME=${QMGR_INT_NAME} \
        QMGR_CERT_LABEL=${QMGR_CERT_LABEL} \
        sh > artifacts/${CLUSTER_NAME}/mqcrrccdt-$DC$QMGR_DC.json
done

PrintLn "CCDTs have been created." "GREEN"