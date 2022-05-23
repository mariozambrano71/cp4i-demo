#!/bin/sh
echo "Building MQ Policy Configuration"
###################
# INPUT VARIABLES #
###################
NS="tools"
POLICY_NAME="ace-mq-policy"
##########################
# PREPARE CONFIG CONTENT #
##########################
echo "Packaging Policy..."
mkdir CP4iQMGRDEMO && cp -a ../cp4i-ace-artifacts/CP4iQMGRDEMO/. CP4iQMGRDEMO/
zip -r CP4iQMGRDEMO.zip CP4iQMGRDEMO
POLICY_BASE64_CONTENT=$(base64 CP4iQMGRDEMO.zip)
( echo "cat <<EOF" ; cat templates/template-ace-config-policy.yaml ;) | \
NS=${NS} \
POLICY_NAME=${POLICY_NAME} \
POLICY_BASE64_CONTENT=${POLICY_BASE64_CONTENT} \
sh > ace-config-policy-mq.yaml
########################
# CREATE CONFIGURATION #
########################
echo "Creating ACE Configuration..."
oc apply -f ace-config-policy-mq.yaml
echo "Cleaning up temp files..."
rm -rf CP4iQMGRDEMO
rm -f CP4iQMGRDEMO.zip
rm -f ace-config-policy-mq.yaml
echo "MQ Policy Configuration has been created."