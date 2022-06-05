#!/bin/sh
echo "Publising API..."
###################
# INPUT VARIABLES #
###################
APIC_INST_NAME='apim-demo'
APIC_NAMESPACE='tools'
APIC_ORG='cp4i-demo-org'
######################
# SET APIC VARIABLES #
######################
APIC_MGMT_SERVER=$(oc get route "${APIC_INST_NAME}-mgmt-platform-api" -n $APIC_NAMESPACE -o jsonpath="{.spec.host}")
#################
# LOGIN TO APIC #
#################
echo "Login to APIC with CP4I Admin User using SSO..."
apic login --server $APIC_MGMT_SERVER --sso --context provider
###################
# PUBLISH NEW API #
###################
echo "Getting Values to Publish API..."
TARGET_URL=$(oc get integrationserver jgr-mqapi-prem -n tools -o jsonpath='{.status.endpoints[0].uri}')
echo "Preparing API File..."
( echo "cat <<EOF" ; cat templates/template-apic-api-def-jgrmqapi.yaml ;) | \
TARGET_URL=${TARGET_URL} \
INVOKE_CMD='$(target-url)$(request.path)' \
ref='$ref' \
sh > apic-api-def-jgrmqapi.yaml
echo "Publishing API..."
apic draft-apis:create --server $APIC_MGMT_SERVER --org $APIC_ORG apic-api-def-jgrmqapi.yaml
echo "Cleaning up temp files..."
rm -f apic-api-def-jgrmqapi.yaml
echo "API has been published."