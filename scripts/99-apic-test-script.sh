#!/bin/sh
# This script requires the oc command being installed in your environment
# This script requires the apic command being installed in your environment
# And before running the script you need to set the following environment variables:
# USER_NAME, USER_EMAIL, USER_FNAME, USER_LNAME, USER_PWD, PORG_NAME, and PORG_TITLE
# using the "export" command.
######################
# SET APIC VARIABLES #
######################
APIC_INST_NAME='apim-demo'
APIC_NAMESPACE='tools'
APIC_ADMIN_USER='admin'
APIC_REALM='admin/default-idp-1'
APIC_ADMIN_ORG='admin'
#APIC_USER_REGISTRY='api-manager-lur'
APIC_USER_REGISTRY='integration-keycloak'
APIC_MGMT_SERVER=$(oc get route "${APIC_INST_NAME}-mgmt-platform-api" -n $APIC_NAMESPACE -o jsonpath="{.spec.host}")
APIC_ADMIN_PWD=$(oc get secret "${APIC_INST_NAME}-mgmt-admin-pass" -n $APIC_NAMESPACE -o jsonpath="{.data.password}"| base64 -d)
#################
# LOGIN TO APIC #
#################
echo "Login to APIC with CMC Admin User ..."
apic client-creds:clear
apic login --server $APIC_MGMT_SERVER --realm $APIC_REALM -u $APIC_ADMIN_USER -p $APIC_ADMIN_PWD
#################
# TEST APIC CLI #
#################
#apic keystores:get --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG apim-demo-keystore
#apic truststores:get --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG apim-demo-truststore
#apic tls-client-profiles:get --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG apim-demo-tls-client-profile:1.0.0
#apic user-registries:list --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG
apic users:list --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --user-registry $APIC_USER_REGISTRY