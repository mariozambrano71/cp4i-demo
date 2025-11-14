#!/bin/bash
source ./scripts/00-cp4i-functions.sh
PrintLn "Generate Key Store to connect to Queue Manager" "YELLOW"

###################
# INPUT VARIABLES #
###################
QMGR_DCS=(london rome)

PrintLn "Checking pre-requisites..." "BLUE"
ValidateOC
ValidateOPENSSL
ValidateOpDeployed "mq"
for DC in "${QMGR_DCS[@]}"; do
    ValidateNS "$DC" 
done

#################
# CREATE FOLDER #
#################
CLUSTER_NAME=$(oc config view --minify --output 'jsonpath={.clusters[].name}' | cut -d':' -f1)
if [ ! -d "artifacts/${CLUSTER_NAME}" ]; then
    mkdir "artifacts/${CLUSTER_NAME}"
fi
######################
# GENERATE KEY STORES #
######################
PrintLn "Creating Key Store for CRR Queue Managers..." "BLUE"
for DC in "${QMGR_DCS[@]}"
do
    PrintLn "Getting Keys from Secret..." "BLUE"
    oc extract secret/nhacrr-$DC-app-tls -n $DC --keys=ca.crt
    oc extract secret/nhacrr-$DC-app-tls -n $DC --keys=tls.crt
    oc extract secret/nhacrr-$DC-app-tls -n $DC --keys=tls.key
    PrintLn "Creating P12 Key Store..." "BLUE"
    openssl pkcs12 -export -in tls.crt -inkey tls.key -certfile ca.crt -out artifacts/${CLUSTER_NAME}/qmgr-server-tls-${DC}${QMGR_DC}.p12 -name "nhacrr-${DC}-app" -passout pass:password
    ( echo "cat <<EOF" ; cat templates/template-mq-crr-mqclient.ini ;) | \
        QMGR_DC_NAME=${DC}${QMGR_DC} \
        sh > artifacts/${CLUSTER_NAME}/mqclient-$DC$QMGR_DC.ini    
    PrintLn "Cleaning up temp file..." "BLUE"
    rm -f ca.crt
    rm -f tls.crt
    rm -f tls.key
done
PrintLn "KeyStore has been created." "GREEN"