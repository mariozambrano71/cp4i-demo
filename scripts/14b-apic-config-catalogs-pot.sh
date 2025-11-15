#!/bin/sh
# BOLD COLORS
BLACK_BOLD='\033[1;30m'
RED_BOLD='\033[1;31m'
GREEN_BOLD='\033[1;32m'
YELLOW_BOLD='\033[1;33m'
BLUE_BOLD='\033[1;34m'
MAGENTA_BOLD='\033[1;35m'
CYAN_BOLD='\033[1;36m'
WHITE_BOLD='\033[1;37m'
RESET='\033[0m'
# INPUT ARGUMENTS
MIN_IND="1"
MAX_IND="20"
# This script requires the oc command being installed in your environment
# This script requires the apic command being installed in your environment
#set -o xtrace
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ ! command -v apic &> /dev/null ]; then echo "apic could not be found"; exit 1; fi;
if [ ! command -v jq &> /dev/null ]; then echo "jq could not be found"; exit 1; fi;
if [[ ! -z "$1" ]]
then
    if [[ "$1" -ge "$MIN_IND" && "$1" -le "$MAX_IND" ]]
    then
        if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
        echo "CP4I_VER is set to" $CP4I_VER
        if [ "$CP4I_VER" != "16.1.0" ] && [ "$CP4I_VER" != "SC2" ] && [ "$CP4I_VER" != "16.1.1" ] && [ "$CP4I_VER" != "CD" ]; then echo "The CP4I version is not valid"; exit 1; fi;
        read -p "Press <Enter> to execute script..."
        echo "Configuring Catalogs..."
        ###################
        # INPUT VARIABLES #
        ###################
        APIC_INST_NAME='apim-demo'
        APIC_NAMESPACE='cp4i-apic'
        ######################
        # SET APIC VARIABLES #
        ######################
        APIC_MGMT_SERVER=$(oc get route "${APIC_INST_NAME}-mgmt-platform-api" -n $APIC_NAMESPACE -o jsonpath="{.spec.host}" --ignore-not-found)
        APIC_CATALOG='sandbox'
        APIC_PORTAL_TYPE='drupal'
        CATALOG_NAME="demo"
        CATALOG_TITLE="Demo"
        CATALOG_SUMMARY="Demo Catalog"
        APIC_AVAILABILITY_ZONE='availability-zone-default'
        if [[ ! -z "${APIC_MGMT_SERVER}" ]]
        then
            #################
            # LOGIN TO APIC #
            #################
            echo "Login to APIC with Provider Organization user..."
            if [ -z "$APIC_API_KEY" ]
            then
                if [ -z "$USER_NAME" ]
                then
                    #APIC_ORG=$1
                    APIC_ORG="student$1-porg"
                    APIC_REALM='provider/integration-keycloak'
                    echo "Login to APIC with Keycloak User using SSO..."
                    apic login --server $APIC_MGMT_SERVER --sso --context provider
                else
                    APIC_ORG='tz-provider-org'
                    APIC_REALM='provider/default-idp-2'
                    echo "Login to APIC with User $USER_NAME..."
                    apic login --server $APIC_MGMT_SERVER --username $USER_NAME --password $USER_PWD --realm $APIC_REALM
                fi
            else
                #APIC_ORG=$1
                APIC_ORG="student$1-porg"
                APIC_REALM='provider/integration-keycloak'
                echo "Login to APIC with Keycloak User using API Key..."
                apic login --server $APIC_MGMT_SERVER --sso --context provider --apiKey $APIC_API_KEY
            fi
            if [ $? -eq 0 ]
            then
                ###########################################
                # UPDATE SANDBOX CATALOG TO ENABLE PORTAL #
                ###########################################
                echo "Getting Portal URL..."
                if [ "$CP4I_VER" = "CD" ]
                then 
                    APIC_PORTAL_URL=$(apic portal-services:list --server $APIC_MGMT_SERVER --scope org --org $APIC_ORG | awk '{print $3}')
                else
                    APIC_PORTAL_URL=$(apic portal-services:list --server $APIC_MGMT_SERVER --scope org --org $APIC_ORG | awk '{print $4}')
                fi
                echo $APIC_PORTAL_URL
                #echo "Getting Sandbox Catalog Settings..."
                #apic catalog-settings:get --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $APIC_CATALOG --format json
                #echo "Updating Catalog Settings File..."
                #jq --arg PORTAL_URL $APIC_PORTAL_URL \
                #   --arg APIC_PORTAL_TYPE $APIC_PORTAL_TYPE \
                #   '.portal.type=$APIC_PORTAL_TYPE |
                #   .portal.portal_service_url=$PORTAL_URL |
                #   del(.created_at, .updated_at)' \
                #   catalog-setting.json > catalog-setting-sandbox.json
                #echo "Enabling Portal in Catalog Sandbox..."
                #apic catalog-settings:update --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $APIC_CATALOG catalog-setting-sandbox.json
                #########################################
                # CREATE DEMO CATALOG AND ENABLE PORTAL #
                #########################################
                echo "Getting Sandbox Catalog definition..."
                apic catalogs:get --server $APIC_MGMT_SERVER --org $APIC_ORG --format json $APIC_CATALOG
                jq --arg CATALOG_NAME $CATALOG_NAME \
                --arg CATALOG_TITLE $CATALOG_TITLE \
                --arg CATALOG_SUMMARY "$CATALOG_SUMMARY" \
                '.name=$CATALOG_NAME |
                .title=$CATALOG_TITLE |
                .summary=$CATALOG_SUMMARY |
                del(.id, .created_at, .updated_at, .url)' \
                sandbox.json > demo.json
                echo "Checking if Demo Catalog already exists..."
                CATALOGS=$(apic catalogs:list --server $APIC_MGMT_SERVER --org $APIC_ORG | awk -v catname=$CATALOG_NAME '$1 == catname { ++count } END { print count }')
                if [ -z $CATALOGS ] 
                then 
                    echo "Creating Demo Catalog..."
                    CATALOG_URL=$(apic catalogs:create --server $APIC_MGMT_SERVER --org $APIC_ORG demo.json | awk '{print $2}')
                else
                    echo "Demo Catalog already exists in $APIC_ORG."
                    CATALOG_URL=$(apic catalogs:list --server $APIC_MGMT_SERVER --org $APIC_ORG | awk -v catname=$CATALOG_NAME '$1 == catname { print $2 }')
                fi
                echo "Getting Demo Catalog Settings..."
                #rm -f catalog-setting.json
                apic catalog-settings:get --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $CATALOG_NAME --format json
                echo "Updating Catalog Settings File..."
                jq --arg PORTAL_URL $APIC_PORTAL_URL \
                --arg APIC_PORTAL_TYPE $APIC_PORTAL_TYPE \
                '.portal.type=$APIC_PORTAL_TYPE |
                .portal.portal_service_url=$PORTAL_URL |
                .consumer_catalog_enabled=false |
                del(.created_at, .updated_at)' \
                catalog-setting.json > catalog-setting-demo.json
                echo "Enabling Portal in Catalog Demo..."
                apic catalog-settings:update --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $CATALOG_NAME catalog-setting-demo.json
                #######################################
                echo "Cleaning up temp files..." 
                rm -f catalog-setting.json
                #rm -f catalog-setting-sandbox.json
                rm -f catalog-setting-demo.json
                rm -f sandbox.json
                rm -f demo.json
                echo "Catalogs have been configured"
            else
                echo "Couldn't login to API Connect. Check the credentials provided and try again."
            fi
        else
            echo "APIC instance ${APIC_INST_NAME} is not deployed in namespace ${APIC_NAMESPACE}. Check and try again."
        fi
    else
        echo -e "${RED_BOLD}Argument is invalid. Student Number needs to be a number between 1 and 20.${RESET}"
    fi
else
    echo -e "${RED_BOLD}One argument is expected - Student Number is mandatory.${RESET}"
fi