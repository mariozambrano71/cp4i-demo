#!/bin/bash
source ./scripts/00-cp4i-functions.sh
PrintLn "Generate Key Store to connect to Queue Manager" "YELLOW"
###################
# INPUT VARIABLES #
###################
QMGR_NAME='qmgr-native-ha'
QMGR_NAMESPACE='cp4i-mq'

PrintLn "Checking pre-requisites..." "BLUE"
ValidateOC
ValidateOPENSSL
ValidateNS "$QMGR_NAMESPACE" 
ValidateOpDeployed "mq"
ValidateInstance "$QMGR_NAME" "QueueManager" "$QMGR_NAMESPACE"
PressEnter

#################
# CREATE FOLDER #
#################
CLUSTER_NAME=$(oc config view --minify --output 'jsonpath={.clusters[].name}' | cut -d':' -f1)
if [ ! -d "artifacts/${CLUSTER_NAME}" ]; then
    mkdir "artifacts/${CLUSTER_NAME}"
fi
######################
# GENERATE KEY STORE #
######################
PrintLn "Getting Keys from Secret..." "BLUE"
oc extract secret/${QMGR_NAME}-tls-secret -n ${QMGR_NAMESPACE} --keys=ca.crt
oc extract secret/${QMGR_NAME}-tls-secret -n ${QMGR_NAMESPACE} --keys=tls.crt
oc extract secret/${QMGR_NAME}-tls-secret -n ${QMGR_NAMESPACE} --keys=tls.key
PrintLn "Creating P12 Key Store..." "BLUE"
openssl pkcs12 -export -in tls.crt -inkey tls.key -certfile ca.crt -out artifacts/${CLUSTER_NAME}/qmgr-server-nha-tls.p12 -name "${QMGR_NAME}-app" -passout pass:password
( echo "cat <<EOF" ; cat templates/template-mq-nha-mqclient.ini ;) | \
    QMGR_CCDT_NAME='mqnhaccdt' \
    QMGR_CERT_NAME='qmgr-server-nha-tls' \
    sh > artifacts/${CLUSTER_NAME}/mqclient-nha.ini
PrintLn "Cleaning up temp file..." "BLUE"
rm -f ca.crt
rm -f tls.crt
rm -f tls.key
PrintLn "KeyStore has been created." "GREEN"