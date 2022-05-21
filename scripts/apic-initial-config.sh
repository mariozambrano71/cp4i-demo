#!/bin/sh
echo "Configuring APIC..."
###################
# INPUT VARIABLES #
###################
APIC_INST_NAME='apim-demo'
APIC_NAMESPACE='tools'
MAILTRAP_HOST='smtp.mailtrap.io'
MAILTRAP_PORT=2525
MAILTRAP_USER='114154f0ef95cc'
MAILTRAP_PWD='3f69b1306a33d0'
ADMINUSER_EMAIL='admin@cp4i.demo.net'
######################
# SET APIC VARIABLES #
######################
APIC_REALM='admin/default-idp-1'
APIC_ADMIN_USER='admin'
APIC_ADMIN_ORG='admin'
APIC_MAILSERVER_NAME='dummy-mail-server'
APIC_USER_REGISTRY='common-services'
APIC_MGMT_SERVER=$(oc get route "${APIC_INST_NAME}-mgmt-platform-api" -n $APIC_NAMESPACE -o jsonpath="{.spec.host}")
PWD=$(oc get secret "${APIC_INST_NAME}-mgmt-admin-pass" -n $APIC_NAMESPACE -o jsonpath="{.data.password}"| base64 -d)
#################
# LOGIN TO APIC #
#################
echo "Login to APIC with CMC Admin User..."
apic login --server $APIC_MGMT_SERVER --realm $APIC_REALM -u $APIC_ADMIN_USER -p $PWD
##################################################
# INITIAL APIC CONFIGURATION RIGHT AFTER INSTALL #
# UPDATE EMAIL SERVER WITH MAILTRAP INFO AND     #
# ADMIN ACCOUNT EMAIL FIELD.                     #
################################################## 
echo "Getting Mail Server Info..."
apic mail-servers:get --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --format json $APIC_MAILSERVER_NAME
echo "Updating Mail Server Info..."
jq --arg MAILTRAP_HOST $MAILTRAP_HOST \
    --argjson MAILTRAP_PORT $MAILTRAP_PORT \
    --arg MAILTRAP_USER $MAILTRAP_USER \
    --arg MAILTRAP_PWD $MAILTRAP_PWD \
     '.host=$MAILTRAP_HOST |
     .port=$MAILTRAP_PORT |
     .credentials.username=$MAILTRAP_USER |
     .credentials.password=$MAILTRAP_PWD | 
     del(.created_at, .updated_at)' \
    "${APIC_MAILSERVER_NAME}.json"  > "${APIC_MAILSERVER_NAME}-updated.json"
echo "Updating Mail Server..."
apic mail-servers:update --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG $APIC_MAILSERVER_NAME "${APIC_MAILSERVER_NAME}-updated.json"
echo "Getting CMC Admin User Info..."
apic users:get --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --user-registry $APIC_USER_REGISTRY --format json $APIC_ADMIN_USER
echo "Updating CMC Admin User eMail Info..."
jq --arg ADMINUSER_EMAIL $ADMINUSER_EMAIL \
     '.email=$ADMINUSER_EMAIL | 
     del(.created_at, .updated_at, .last_login_at)' \
     "${APIC_ADMIN_USER}.json" > "${APIC_ADMIN_USER}-updated.json"
echo "Updating CMC Admin User..."
apic users:update --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --user-registry $APIC_USER_REGISTRY $APIC_ADMIN_USER "${APIC_ADMIN_USER}-updated.json"
echo "Cleaning up temp files..."
rm -f "${APIC_MAILSERVER_NAME}.json"
rm -f "${APIC_MAILSERVER_NAME}-updated.json"
rm -f "${APIC_ADMIN_USER}.json"
rm -f "${APIC_ADMIN_USER}-updated.json"
echo "APIC has been configured."