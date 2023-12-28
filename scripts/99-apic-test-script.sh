#!/bin/sh
# This script requires the oc command being installed in your environment
# This script requires the apic command being installed in your environment
# And before running the script you need to set the following environment variables:
# USER_NAME, USER_EMAIL, USER_FNAME, USER_LNAME, USER_PWD, PORG_NAME, and PORG_TITLE
# using the "export" command.
#########################
# COMMON APIC VARIABLES #
#########################
APIC_INST_NAME='apim-demo'
APIC_NAMESPACE='tools'
########################
# ADMIN APIC VARIABLES #
########################
APIC_ADMIN_USER='admin'
APIC_REALM='admin/default-idp-1'
APIC_ADMIN_ORG='admin'
#APIC_USER_REGISTRY='api-manager-lur'
APIC_USER_REGISTRY='integration-keycloak'
APIC_AVAILABILITY_ZONE='availability-zone-default'
#######################
# PORG APIC VARIABLES #
#######################
APIC_ORG='cp4i-demo-org'
APIC_CATALOG='sandbox'
APIC_PORTAL_TYPE='drupal'
CATALOG_NAME="demo"
CATALOG_TITLE="Demo"
CATALOG_SUMMARY="Demo Catalog"
######################
# SET APIC VARIABLES #
######################
APIC_MGMT_SERVER=$(oc get route "${APIC_INST_NAME}-mgmt-platform-api" -n $APIC_NAMESPACE -o jsonpath="{.spec.host}")
APIC_ADMIN_PWD=$(oc get secret "${APIC_INST_NAME}-mgmt-admin-pass" -n $APIC_NAMESPACE -o jsonpath="{.data.password}"| base64 -d)
#################################
# LOGIN TO APIC WITH ADMIN USER #
#################################
#echo "Login to APIC with CMC Admin User ..."
#apic client-creds:clear
#apic login --server $APIC_MGMT_SERVER --realm $APIC_REALM -u $APIC_ADMIN_USER -p $APIC_ADMIN_PWD
################################
# LOGIN TO APIC WITH PORG USER #
################################
echo "Login to APIC with CP4I Admin User using SSO..."
apic login --server $APIC_MGMT_SERVER --sso --context provider
################################
# TEST APIC CLI FOR ADMIN ROLE #
################################
#apic keystores:get --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG apim-demo-keystore
#apic truststores:get --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG apim-demo-truststore
#apic tls-client-profiles:get --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG apim-demo-tls-client-profile:1.0.0
#apic user-registries:list --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG
#apic users:list --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --user-registry $APIC_USER_REGISTRY
#apic gateway-services:list --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --availability-zone $APIC_AVAILABILITY_ZONE
#apic gateway-services:get --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --availability-zone $APIC_AVAILABILITY_ZONE --format json eem-gateway-service
#exit
###############################
# TEST APIC CLI FOR PORG ROLE #
###############################
#apic configured-gateway-services:list --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $APIC_CATALOG --scope catalog
#apic configured-gateway-services:get --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $APIC_CATALOG --scope catalog eem-gateway-service
#apic catalog-settings:get --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $APIC_CATALOG --format json
#apic catalogs:get --s
apic gateway-services:get --server $APIC_MGMT_SERVER --org $APIC_ORG --availability-zone $APIC_AVAILABILITY_ZONE --scope org --format json eem-gateway-service
exit
#########################
# PROCESS RESPONSE FILE #
#########################
GATEWAY_SERVICE_NAME=$(jq -r '.name' "eem-gateway-service.json")
GATEWAY_SERVICE_TITLE=$(jq -r '.title' "eem-gateway-service.json")
GATEWAY_SERVICE_SUMMARY=$(jq -r '.summary' "eem-gateway-service.json")
GATEWAY_SERVICE_URL=$(jq -r '.url' "eem-gateway-service.json")
GATEWAY_SERVICE_TYPE=$(jq -r '.gateway_service_type' "eem-gateway-service.json")
INTEGRATION_URL=$(jq -r '.integration_url' "eem-gateway-service.json")
AVAILABILITY_ZONE_URL=$(jq -r '.availability_zone_url' "eem-gateway-service.json")
ENDPOINT=$(jq -r '.endpoint' "eem-gateway-service.json")
API_ENDPOINT_BASE=$(jq -r '.api_endpoint_base' "eem-gateway-service.json")
TLS_CLIENT_PROFILE_URL=$(jq -r '.tls_client_profile_url' "eem-gateway-service.json")
TLS_SERVER_PROFILE_URL=$(jq -r '.sni[0].tls_server_profile_url' "eem-gateway-service.json")
#
#ORG_URL=$(jq -r '.org_url' "sandbox.json")
#CATALOG_URL=$(jq -r '.url' "sandbox.json")
#
#( echo "cat <<EOF" ; cat templates/template-apic-configured-gateway-service.yaml ;) | \
#    GATEWAY_SERVICE_NAME=${GATEWAY_SERVICE_NAME} \
#    GATEWAY_SERVICE_TITLE=${GATEWAY_SERVICE_TITLE} \
#    GATEWAY_SERVICE_SUMMARY=${GATEWAY_SERVICE_SUMMARY} \
#    GATEWAY_SERVICE_URL=${GATEWAY_SERVICE_URL} \
#    GATEWAY_SERVICE_TYPE=${GATEWAY_SERVICE_TYPE} \
#    INTEGRATION_URL=${INTEGRATION_URL} \
#    AVAILABILITY_ZONE_URL=${AVAILABILITY_ZONE_URL} \
#    ENDPOINT=${ENDPOINT} \
#    API_ENDPOINT_BASE=${API_ENDPOINT_BASE} \
#    TLS_CLIENT_PROFILE_URL=${TLS_CLIENT_PROFILE_URL} \
#    TLS_SERVER_PROFILE_URL=${TLS_SERVER_PROFILE_URL} \
#    sh > apic-configured-gateway-service.yaml
#apic configured-gateway-services:create --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $APIC_CATALOG --scope catalog apic-configured-gateway-service.yaml
#apic gateway-services:get --server $APIC_MGMT_SERVER --org $APIC_ORG --format json eem-gateway-service