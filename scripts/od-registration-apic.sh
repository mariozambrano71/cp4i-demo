#!/bin/sh
echo "Registering MQ instance with Operations Dashboard..."
###################
# INPUT VARIABLES #
###################
NS="tools"
CAPABILITY_INST_NAME="apim-demo"
#CAPABILITY_POD_NAME=$(base64 templates/template-ace-barauth-data.json)
CAPABILITY_POD_NAME="apim-demo-gw-0"
#######################
# CREATE REGISTRATION #
#######################
( echo "cat <<EOF" ; cat templates/template-od-registration.yaml ;) | \
NS=${NS} \
CAPABILITY_INST_NAME=${CAPABILITY_INST_NAME} \
CAPABILITY_POD_NAME=${CAPABILITY_POD_NAME} \
sh > od-registration-apic.yaml
echo "Creating OD Registraion Binding..."
oc apply -f od-registration-apic.yaml
echo "Cleaning up temp files..."
rm -f od-registration-apic.yaml
echo "Registration has been completed."