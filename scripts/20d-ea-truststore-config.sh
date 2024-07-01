#!/bin/sh
echo "Creating TrustStore for Event Automation..."
###################
# INPUT VARIABLES #
###################
ES_INST_NAME='es-demo'
ES_NAMESPACE='tools'
EEM_GW_INST_NAME='eem-demo-gw'
EEM_NAMESPACE='tools'
# PREPARE TRUSTSTORE
oc extract secret/${ES_INST_NAME}-cluster-ca-cert -n ${ES_NAMESPACE} --keys=ca.crt
keytool -importcert -noprompt -alias eventstreams -file ca.crt -trustcacerts -keystore eventautomation.jks -storepass "eventautomationstore"
rm -f ca.crt
oc extract secret/${EEM_GW_INST_NAME}-ibm-egw-cert -n ${EEM_NAMESPACE} --keys=ca.crt
keytool -importcert -noprompt -alias eventendpointmanagement -file ca.crt -trustcacerts -keystore eventautomation.jks -storepass "eventautomationstore"
oc create secret generic eventautomation-truststore -n tools --from-file=eventautomation.jks=./eventautomation.jks
#
echo "Cleaning up temp files..."
rm -f ca.crt
rm -f eventautomation.jks
echo "TrustStore for Event Automation has been created."
