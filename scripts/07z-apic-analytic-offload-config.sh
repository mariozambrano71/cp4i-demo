#!/bin/sh
echo "Creating Kafka configuration for APIC Analytics offloading"
###################
# INPUT VARIABLES #
###################
ES_INST_NAME='es-demo'
ES_NAMESPACE='tools'
########################
# CREATE CONFIGURATION #
########################
oc extract secret/${ES_INST_NAME}-cluster-ca-cert -n ${ES_NAMESPACE} --keys=ca.password
TRUSTSTORE_PWD=`cat ca.password`
oc extract secret/${ES_INST_NAME}-cluster-ca-cert -n ${ES_NAMESPACE} --keys=ca.p12
keytool -importkeystore -srckeystore ca.p12 -srcstoretype PKCS12 -destkeystore es-cert.jks  -deststoretype JKS -srcstorepass ${TRUSTSTORE_PWD} -deststorepass ${TRUSTSTORE_PWD} -srcalias ca.crt -destalias ca.crt -noprompt
echo "Creating Kafka TrustStore Cert..."
oc create secret generic apim-demo-offload-a7s-certificate -n tools --from-file=es-cert.jks=./es-cert.jks
( echo "cat <<EOF" ; cat templates/template-apic-offload-kafka-secret.yaml ;) | \
    TRUSTSTORE_PWD=${TRUSTSTORE_PWD} \
    sh > apic-offload-kafka-secret.yaml
echo "Creating Kafka TrustStore Secret..."
oc apply -f apic-offload-kafka-secret.yaml
echo "Cleaning up temp files..."
rm -f ca.password
rm -f ca.p12
rm -f es-cert.jks
rm -f apic-offload-kafka-secret.yaml
echo "APIC Analytics Offload with Kafka configuration has been created."
