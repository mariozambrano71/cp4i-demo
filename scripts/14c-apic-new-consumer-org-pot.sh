#!/bin/bash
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
# And before running the script you need to set an environment variable call "APPDEV_PWD" with the user password, i.e. using this command: "export APPDEV_PWD=my-pwd"
#set -o xtrace
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ ! command -v apic &> /dev/null ]; then echo "apic could not be found"; exit 1; fi;
if [[ ! -z "$1" ]]
then
    if [[ "$1" -ge "$MIN_IND" && "$1" -le "$MAX_IND" ]]
    then
        echo "CP4I_VER is set to" $CP4I_VER
        if [ "$CP4I_VER" != "16.1.0" ] && [ "$CP4I_VER" != "SC2" ] && [ "$CP4I_VER" != "16.1.1" ] && [ "$CP4I_VER" != "CD" ]; then echo "The CP4I version is not valid"; exit 1; fi;
        read -p "Press <Enter> to execute script..."
        #if [ -z "$APPDEV_PWD" ]; then echo "APPDEV_PWD not set, it must be provided on the command line."; exit 1; fi;
        #echo "APPDEV_PWD is set to" $APPDEV_PWD
        #read -p "Press <Enter> to execute script..."
        echo "Creating Consumer Organization..."
        ###################
        # INPUT VARIABLES #
        ###################
        APIC_INST_NAME='apim-demo'
        APIC_NAMESPACE='cp4i-apic'
        APIC_REALM='admin/default-idp-1'
        APIC_ADMIN_USER='admin'
        CATALOG_NAME="demo"
        CONSUMER_ORG_NAME='AppDevOrg'
        APPDEV_USER='andre'
        APPDEV_FNAME='Andre'
        ######################
        # SET APIC VARIABLES #
        ######################
        APIC_MGMT_SERVER=$(oc get route "${APIC_INST_NAME}-mgmt-platform-api" -n $APIC_NAMESPACE -o jsonpath="{.spec.host}" --ignore-not-found)
        if [[ ! -z "${APIC_MGMT_SERVER}" ]]
        then
            #################
            # LOGIN TO APIC #
            #################
            echo "Login to APIC with CMC Admin User..."
            APIC_ADMIN_PWD=$(oc get secret "${APIC_INST_NAME}-mgmt-admin-pass" -n $APIC_NAMESPACE -o jsonpath="{.data.password}"| base64 -d)
            apic login --server $APIC_MGMT_SERVER --realm $APIC_REALM -u $APIC_ADMIN_USER -p $APIC_ADMIN_PWD
            echo "Setting APIC variables..."
            if [ -z "$USER_NAME" ]
            then
                #APIC_ORG=$1
                APIC_ORG="student$1-porg"
                APIC_REALM='provider/integration-keycloak'  
            else
                APIC_ORG='tz-provider-org'
                APIC_REALM='provider/default-idp-2'
            fi
            echo "Getting Provider Organization URL..."
            if [ "$CP4I_VER" = "CD" ]
            then 
                PORG_URL=$(apic orgs:list --server $APIC_MGMT_SERVER | awk -v porgname="${APIC_ORG}" '$1 == porgname {print $3}')
            else
                PORG_URL=$(apic orgs:list --server $APIC_MGMT_SERVER | awk -v porgname="${APIC_ORG}" '$1 == porgname {print $4}')
            fi      
            echo "PORG URL: $PORG_URL"
            echo "Login to APIC with Provider Organization user..."
            if [ -z "$APIC_API_KEY" ]
            then
                if [ -z "$USER_NAME" ]
                then
                    echo "Login to APIC with CP4I Admin User using SSO..."
                    apic login --server $APIC_MGMT_SERVER --sso --context provider
                else
                    echo "Login to APIC with User $USER_NAME..."
                    apic login --server $APIC_MGMT_SERVER --username $USER_NAME --password $USER_PWD --realm $APIC_REALM
                fi
            else
                echo "Login to APIC with CP4I Admin User using API Key..."
                apic login --server $APIC_MGMT_SERVER --sso --context provider --apiKey $APIC_API_KEY
            fi
            if [ $? -eq 0 ]
            then
                echo "Getting User Registry URL..." 
                USER_REGISTRY_URL=$(apic user-registries:list --server $APIC_MGMT_SERVER --org $APIC_ORG | awk -v catname="${CATALOG_NAME}-catalog" '$1 == catname {print $2}')
                echo "USER REGISTRY URL: $USER_REGISTRY_URL"
                echo "Getting Catalog URL..." 
                CATALOG_URL=$(apic catalogs:list --server $APIC_MGMT_SERVER --org $APIC_ORG | awk -v catname="${CATALOG_NAME}" '$1 == catname {print $2}')
                echo "CATALOG URL: $CATALOG_URL"
                #######################################
                # CREATE CONSUMER ORG IN DEMO CATALOG #
                #######################################
                CORG_USER=$(apic users:list --server $APIC_MGMT_SERVER --org $APIC_ORG --user-registry ${CATALOG_NAME}-catalog | awk -v username="${APPDEV_USER}" '$1 == username { ++count } END { print count }')
                if [ -z $CORG_USER ]
                then
                    APPDEV_PWD=$(uuidgen | tr '[:upper:]' '[:lower:]' | tr -d '-')
                    echo "Preparing Consumer Org User File"
                    ( echo "cat <<EOF" ; cat templates/template-apic-consumer-org-user.json ;) | \
                        CATALOG_NAME=${CATALOG_NAME} \
                        APPDEV_USER=${APPDEV_USER} \
                        APPDEV_FNAME=${APPDEV_FNAME} \
                        APPDEV_PWD=${APPDEV_PWD} \
                        PORG_URL=${PORG_URL} \
                        USER_REGISTRY_URL=${USER_REGISTRY_URL} \
                        sh > consumer-org-user.json
                    echo "Creating Consumer Org User..."
                    if [ "$CP4I_VER" = "CD" ]
                    then 
                        OWNER_URL=$(apic users:create --server $APIC_MGMT_SERVER --org $APIC_ORG --user-registry ${CATALOG_NAME}-catalog consumer-org-user.json | awk '{print $3}')
                    else
                        OWNER_URL=$(apic users:create --server $APIC_MGMT_SERVER --org $APIC_ORG --user-registry ${CATALOG_NAME}-catalog consumer-org-user.json | awk '{print $4}')
                    fi
                    echo "Password for App Developer in $APIC_ORG is:" ${APPDEV_PWD}
                    read -p "Write down the password and then press <Enter> to continue..."
                else
                    echo "Consumer Org User andre already exists in $CATALOG_NAME catalog part of $APIC_ORG."
                    if [ "$CP4I_VER" = "CD" ]
                    then 
                        OWNER_URL=$(apic users:list --server $APIC_MGMT_SERVER --org $APIC_ORG --user-registry ${CATALOG_NAME}-catalog | awk '$1 == "andre" {print $3}')
                    else
                        OWNER_URL=$(apic users:list --server $APIC_MGMT_SERVER --org $APIC_ORG --user-registry ${CATALOG_NAME}-catalog | awk '$1 == "andre" {print $4}')
                    fi
                fi
                echo "OWNER URL: $OWNER_URL"
                CORG_LIST=$(apic consumer-orgs:list --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $CATALOG_NAME | awk -v conorgname=$CONSUMER_ORG_NAME '$1 == conorgname { ++count } END { print count }')
                if [ -z $CORG_LIST ]
                then
                    echo "Preparing Consumer Org File"
                    ( echo "cat <<EOF" ; cat templates/template-apic-consumer-org.json ;) | \
                        ORG_NAME=${CONSUMER_ORG_NAME} \
                        OWNER_URL=${OWNER_URL} \
                        PORG_URL=${PORG_URL} \
                        CATALOG_URL=${CATALOG_URL} \
                        sh > consumer-org.json
                    echo "Creating Consumer Org..."
                    apic consumer-orgs:create --server $APIC_MGMT_SERVER --org $APIC_ORG --catalog $CATALOG_NAME consumer-org.json
                else
                    echo "Consumer Org AppDevOrg in $APIC_ORG already exists."
                fi
                #######################################
                echo "Cleaning up temp files..." 
                rm -f consumer-org-user.json
                rm -f consumer-org.json
                echo "Consumer Organization has been created."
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