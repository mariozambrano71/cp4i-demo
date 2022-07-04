#!/bin/sh
echo "Publising API, Enabling Portal in Sandbox Catalog and Creating Catalog Demo with Portal enabled..."
###################
# INPUT VARIABLES #
###################
APIC_INST_NAME='apim-demo'
APIC_NAMESPACE='tools'
APIC_ORG='cp4i-demo-org'
######################
# SET APIC VARIABLES #
######################
APIC_CATALOG='sandbox'
APIC_PORTAL_TYPE='drupal'
APIC_MGMT_SERVER=$(oc get route "${APIC_INST_NAME}-mgmt-platform-api" -n $APIC_NAMESPACE -o jsonpath="{.spec.host}")
CATALOG_NAME="demo"
CATALOG_TITLE="Demo"
CATALOG_SUMMARY="Demo Catalog"
#################
# LOGIN TO APIC #
#################
echo "Login to APIC with CP4I Admin User using SSO..."
apic login --server $APIC_MGMT_SERVER --sso --context provider
#echo "Enter test apic command below..."
#apic user-registries:list --server $APIC_MGMT_SERVER --org $APIC_ORG
#apic catalog-settings:get --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $CATALOG_NAME --format json
#echo $APIC_MGMT_SERVER
#exit 0
########################################
# PUBLISH NEW API AND PRODUCT TO DRAFT #
########################################
echo "Getting Values to Publish API..."
TARGET_URL=$(oc get integrationserver jgr-designer-sfleads -n tools -o jsonpath='{.status.endpoints[0].uri}')'/SFLeads/lead'
PREMIUM_URL=$(oc get integrationserver jgr-mqapi-prem -n tools -o jsonpath='{.status.endpoints[0].uri}')
DEFAULT_URL=$(oc get integrationserver jgr-mqapi-dflt -n tools -o jsonpath='{.status.endpoints[0].uri}')
echo "Preparing API File..."
( echo "cat <<EOF" ; cat templates/template-apic-api-def-jgrmqapiv2.yaml ;) | \
TARGET_URL=${TARGET_URL} \
PREMIUM_URL=${PREMIUM_URL} \
DEFAULT_URL=${DEFAULT_URL} \
MSG_BODY_VAL='$(message.body)' \
INVOKE_URL_VAL1='$(target-url)' \
INVOKE_URL_VAL2='$(default-url)$(my-path)' \
INVOKE_URL_VAL3='$(premium-url)$(my-path)' \
ref='$ref' \
sh > artifacts/jgrmqapi_1.2.0.yaml
echo "Publishing API and Product in Draft mode..."
apic draft-apis:create --server $APIC_MGMT_SERVER --org $APIC_ORG artifacts/jgrmqapi_1.2.0.yaml
apic draft-products:create --server $APIC_MGMT_SERVER --org $APIC_ORG artifacts/03-jgr-mqapi-product.yaml
###########################################
# UPDATE SANDBOX CATALOG TO ENABLE PORTAL #
###########################################
echo "Getting Poratl URL..."
APIC_PORTAL_URL=$(apic portal-services:list --server $APIC_MGMT_SERVER --scope org --org $APIC_ORG | awk '{print $4}')
echo $APIC_PORTAL_URL
echo "Getting Sandbox Catalog Settings..."
apic catalog-settings:get --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $APIC_CATALOG --format json
echo "Updating Catalog Settings File..."
jq  --arg PORTAL_URL $APIC_PORTAL_URL \
    --arg APIC_PORTAL_TYPE $APIC_PORTAL_TYPE \
        '.portal.type=$APIC_PORTAL_TYPE |
        .portal.portal_service_url=$PORTAL_URL |
        del(.created_at, .updated_at)' \
        catalog-setting.json > catalog-setting-sandbox.json
echo "Enabling Portal in Catalog Sandbox..."
apic catalog-settings:update --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $APIC_CATALOG catalog-setting-sandbox.json
###########################################
# CREATE DEMO CATALOG AND ENABLE PORTAL #
###########################################
apic catalogs:get --server $APIC_MGMT_SERVER --org $APIC_ORG --format json $APIC_CATALOG
jq  --arg CATALOG_NAME $CATALOG_NAME \
    --arg CATALOG_TITLE $CATALOG_TITLE \
    --arg CATALOG_SUMMARY "$CATALOG_SUMMARY" \
        '.name=$CATALOG_NAME |
        .title=$CATALOG_TITLE |
        .summary=$CATALOG_SUMMARY |
        del(.id, .created_at, .updated_at, .url)' \
        sandbox.json > demo.json
echo "Creating Demo Catalog..."
apic catalogs:create --server $APIC_MGMT_SERVER --org $APIC_ORG demo.json
echo "Getting Demo Catalog Settings..."
rm -f catalog-setting.json
apic catalog-settings:get --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $CATALOG_NAME --format json
echo "Updating Catalog Settings File..."
jq  --arg PORTAL_URL $APIC_PORTAL_URL \
    --arg APIC_PORTAL_TYPE $APIC_PORTAL_TYPE \
        '.portal.type=$APIC_PORTAL_TYPE |
        .portal.portal_service_url=$PORTAL_URL |
        del(.created_at, .updated_at)' \
        catalog-setting.json > catalog-setting-demo.json
echo "Enabling Portal in Catalog Demo..."
apic catalog-settings:update --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $CATALOG_NAME catalog-setting-demo.json
###################################
# PUBLISH PRODUCT TO DEMO CATALOG #
###################################
echo "Publishing Product in Demo Catalog..."
apic products:publish --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $CATALOG_NAME artifacts/03-jgr-mqapi-product.yaml
echo "Cleaning up temp files..." 
rm -f artifacts/jgrmqapi_1.2.0.yaml
rm -f catalog-setting.json
rm -f catalog-setting-sandbox.json
rm -f catalog-setting-demo.json
rm -f sandbox.json
rm -f demo.json
echo "API has been published and Portal enabled"    