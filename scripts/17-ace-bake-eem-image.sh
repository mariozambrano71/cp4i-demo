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
ASYNCAPI_CID=$(jq -r '."x-ibm-configuration".assembly.execute[0]."invoke-kafka".clusterconfigid' "artifacts/jgrasyncapi_1.0.0.json")
cat <<EOF >eemOverridesFile
SendEmail#KafkaConsumer.clientId=$ASYNCAPI_CID
EOF
source '/Applications/IBM App Connect Enterprise.app/Contents/mqsi/server/bin/mqsiprofile'
ibmint apply overrides 'eemOverridesFile' --input-bar-file 'resources/07-jgr-cp4i-kafka2mail.bar' --output-bar-file 'jgr-cp4i-kafka2mail.bar'
#
oc patch configs.imageregistry.operator.openshift.io/cluster --patch '{"spec":{"defaultRoute":true}}' --type=merge
sleep 20
HOST=$(oc get route default-route -n openshift-image-registry --template='{{ .spec.host }}')
podman login cp.icr.io -u cp -p $ENT_KEY
podman pull cp.icr.io/cp/appc/ace-server-prod@sha256:1f8e0d52d5ffb68232c9b6aa361bd1abe6617ef290469c3d99a0a67fc2cdc1bd
IMG_NAME="cp.icr.io/cp/appc/ace-server-prod"
IMG_ID=$(podman images | awk -v img_name=$IMG_NAME '$1 == img_name {print $3}')
podman tag $IMG_ID $IMG_NAME:12.0.6.0-r2-lts
#
cp extras/Dockerfile .
podman build -t $HOST/tools/ace-12.0.6.0-r2-lts-kafka2email:1.0.0 .
podman login -u $(oc whoami) -p $(oc whoami -t) $HOST
podman push $HOST/tools/ace-12.0.6.0-r2-lts-kafka2email:1.0.0
#
echo "Cleaning up temp files..."
rm -f Dockerfile
rm -f eemOverridesFile
rm -f jgr-cp4i-kafka2mail.bar
echo "ACE Image has been built."