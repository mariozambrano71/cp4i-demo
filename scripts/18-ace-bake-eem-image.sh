#!/bin/sh
echo "Building Custom ACE Image"
###################
# INPUT VARIABLES #
###################
APIC_INST_NAME='apim-demo'
APIC_NAMESPACE='tools'
CONFIG_NAME="egw-cert.jks"
CONFIG_TYPE="truststore"
CONFIG_DESCRIPTION="JKS certificate for Event Endpoint Management Gateway"
CONFIG_NS="tools"
########################
# CREATE CONFIGURATION #
########################
#
echo "Override original BAR file..."
#ASYNCAPI_CID=`cat artifacts/asyncapi-cid.txt`
cat <<EOF >eemOverridesFile
SendEmail#KafkaConsumer.clientId=$ASYNCAPI_CID
EOF
source '/Applications/IBM App Connect Enterprise.app/Contents/mqsi/server/bin/mqsiprofile'
ibmint apply overrides 'eemOverridesFile' --input-bar-file 'resources/07-jgr-cp4i-kafka2mail.bar' --output-bar-file 'jgr-cp4i-kafka2mail.bar'
#
oc patch configs.imageregistry.operator.openshift.io/cluster --patch '{"spec":{"defaultRoute":true}}' --type=merge
HOST=$(oc get route default-route -n openshift-image-registry --template='{{ .spec.host }}')
podman login cp.icr.io -u cp -p $ENT_KEY
podman pull cp.icr.io/cp/appc/ace-server-prod@sha256:ee1ee4ac8da87686da1c47c1d347b1cac47aceea1d349244fdb3b8e7edaac5a6
IMG_NAME="cp.icr.io/cp/appc/ace-server-prod"
IMG_ID=$(podman images | awk -v img_name=$IMG_NAME '$1 == img_name {print $3}')
podman tag $IMG_ID $IMG_NAME:12.0.6.0-r1-lts
#
cp extras/Dockerfile .
podman build -t $HOST/tools/ace-12.0.6.0-r1-lts-kafka2email:1.0.0 .
podman login -u $(oc whoami) -p $(oc whoami -t) $HOST
podman push $HOST/tools/ace-12.0.6.0-r1-lts-kafka2email:1.0.0
#
echo "Cleaning up temp files..."
rm -f Dockerfile
#rm -f eemOverridesFile
#rm -f jgr-cp4i-kafka2mail.bar
#
#EGW_HOST=$(oc get route ${APIC_INST_NAME}-egw-event-gw-client -n ${APIC_NAMESPACE} -o jsonpath='{.spec.host}')
#echo -n | openssl s_client -connect $EGW_HOST:443 -servername $EGW_HOST -showcerts | openssl x509 > egw-cert.crt
#keytool -import -alias egwcert -file egw-cert.crt -keystore egw-cert.p12 -storetype pkcs12 -storepass password --noprompt
#keytool -importkeystore -srckeystore egw-cert.p12 -srcstoretype PKCS12 -destkeystore egw-cert.jks  -deststoretype JKS -srcstorepass password -deststorepass password -srcalias egwcert -destalias egwcert -noprompt
#CONFIG_DATA_BASE64=$(base64 egw-cert.jks)
#( echo "cat <<EOF" ; cat templates/template-ace-config-data.yaml ;) | \
#CONFIG_NAME=${CONFIG_NAME} \
#CONFIG_TYPE=${CONFIG_TYPE} \
#CONFIG_NS=${CONFIG_NS} \
#CONFIG_DESCRIPTION=${CONFIG_DESCRIPTION} \
#CONFIG_DATA_BASE64=${CONFIG_DATA_BASE64} \
#sh > ace-config-truststore.yaml
#echo "Creating ACE Configuration..."
#oc apply -f ace-config-truststore.yaml
#echo "Cleaning up temp files..."
#rm -f egw-cert.crt
#rm -f egw-cert.p12
#rm -f egw-cert.jks
#rm -f ace-config-truststore.yaml
echo "ACE Image has been built."