#!/bin/sh
echo "Building BAR Auth Configuration"
###################
# INPUT VARIABLES #
###################
NS="tools"
POLICY_NAME="github-barauth"
BARAUTH_DATA=$(base64 templates/template-ace-barauth-data.json)
########################
# CREATE CONFIGURATION #
########################
( echo "cat <<EOF" ; cat templates/template-ace-config-barauth.yaml ;) | \
NS=${NS} \
POLICY_NAME=${POLICY_NAME} \
BARAUTH_DATA=${BARAUTH_DATA} \
sh > ace-config-barauth.yaml
echo "Creating ACE Configuration..."
oc apply -f ace-config-barauth.yaml
echo "Cleaning up temp files..."
rm -f ace-config-barauth.yaml
echo "BAR Auth Configuration has been created."