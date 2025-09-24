#!/bin/bash
source ./scripts/00-cp4i-functions.sh

############################################################
# Help                                                     #
############################################################
Help()
{
	# Display Help
	PrintLn "This script requires the following utilities installed in your workstation:" "MAGENTA"
	PrintLn "   oc" "YELLOW"
   PrintLn "   yq" "YELLOW"
   PrintLn "   apic" "YELLOW"
	PrintLn "Syntax: 07f-apic-initial-config.sh [-h|s|t|v|n]" "MAGENTA"
	PrintLn "Options:" "GREEN"
	PrintLn "   h     Print this Help." "CYAN"
	PrintLn "   s     Provide SC Name directly." "CYAN"
   PrintLn "   t     Provide SC Type (ODF | TZEXT | ROKS)." "CYAN"
   PrintLn "   v     Provide CP4I Version (CD | SC2)." "CYAN"
	PrintLn "   n     Provide CP4I Namespace value." "CYAN"
	echo
}

############################################################
############################################################
# Main program                                             #
############################################################
############################################################

PrintLn "API Connect instance initial configuration." "YELLOW"

############################################################
# Set default values for variables                         #
############################################################
if [ -z "$CP4I_VER" ]; then
    CP4I_VERSION="CD"
else
    CP4I_VERSION=$CP4I_VER
fi
if [ -z "$OCP_TYPE" ]; then
    SC_TYPE="TZEXT"
else
    SC_TYPE=$OCP_TYPE
fi
INST_NAME="apim-demo"
NS_NAME="tools"
OCP_BLOCK_STORAGE=""

############################################################
# Process the input options. Add options as needed.        #
############################################################
OPTSTRING=":v:n:t:s:h"
# Get the options
while getopts ${OPTSTRING} option; do
	case $option in
		h) # Display Help
			Help
			exit;;
		v) # Update version value
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			CP4I_VERSION=$OPTARG;;
		n) # Update namespace value
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			NS_NAME=$OPTARG;;
		t) # Update type value
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			SC_TYPE=$OPTARG;;
		s) # Update storage class name
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			SC_NAME=$OPTARG;;
		:) # 
			PrintLn "ERROR: Option -$OPTARG requires an argument." "RED"
			Help
			exit 1;;
	  	?) # Invalid option
			PrintLn "ERROR: Invalid option: -$OPTARG" "RED"
			Help
			exit 1;;
    	*) #
      		PrintLn "ERROR: This should not happen." "RED"
			Help
      		exit 1;;
	esac
done

PrintLn "Checking pre-requisites..." "BLUE"
ValidatePreReqs "apiconnect"
ValidateEnv "$CP4I_VERSION" "$NS_NAME" "$SC_TYPE" "$SC_NAME"
PressEnter

if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ ! command -v apic &> /dev/null ]; then echo "apic could not be found"; exit 1; fi;
if [ ! command -v jq &> /dev/null ]; then echo "jq could not be found"; exit 1; fi;
echo "Configuring APIC..."
###################
# INPUT VARIABLES #
###################
APIC_INST_NAME='apim-demo'
APIC_NAMESPACE='tools'
#MAILTRAP_HOST='smtp.mailtrap.io'
MAILTRAP_HOST='mailpit-smtp.mailpit.svc.cluster.local'
#MAILTRAP_PORT=2525
MAILTRAP_PORT=1025
ADMINUSER_EMAIL='admin@cp4i.demo.net'
######################
# SET APIC VARIABLES #
######################
APIC_REALM='admin/default-idp-1'
APIC_ADMIN_USER='admin'
APIC_ADMIN_ORG='admin'
APIC_MAILSERVER_NAME='dummy-mail-server'
APIC_CMC_USER='integration-admin'
APIC_USER_REGISTRY='integration-keycloak'
APIC_MGMT_SERVER=$(oc get route "${APIC_INST_NAME}-mgmt-platform-api" -n $APIC_NAMESPACE -o jsonpath="{.spec.host}" --ignore-not-found)
APIC_ADMIN_PWD=$(oc get secret "${APIC_INST_NAME}-mgmt-admin-pass" -n $APIC_NAMESPACE -o jsonpath="{.data.password}" --ignore-not-found | base64 -d)
if [[ ! -z "${APIC_MGMT_SERVER}" ]]
then
   #################
   # LOGIN TO APIC #
   #################
   echo "Login to APIC with CMC Admin User..."
   apic client-creds:clear
   apic login --server $APIC_MGMT_SERVER --realm $APIC_REALM -u $APIC_ADMIN_USER -p $APIC_ADMIN_PWD
   ##################################################
   # INITIAL APIC CONFIGURATION RIGHT AFTER INSTALL #
   # ENABLE API KEY MULTIPLE TIME USAGRE,           #
   # UPDATE EMAIL SERVER WITH MAILTRAP INFO AND     #
   # ADMIN ACCOUNT EMAIL FIELD.                     #
   ################################################## 
   echo "Enabling API Key multiple time usage..."
   apic cloud-settings:update --server $APIC_MGMT_SERVER templates/template-apic-cloud-settings.yaml
   #echo "Update session expiration time to live..."
   #apic user-registries:update --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG integration-keycloak templates/template-apic-user-registry-settings.yaml
   echo "Getting Mail Server Info..."
   apic mail-servers:get --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --format json $APIC_MAILSERVER_NAME
   echo "Updating Mail Server Info..."
   #jq --arg MAILTRAP_HOST $MAILTRAP_HOST \
   #    --argjson MAILTRAP_PORT $MAILTRAP_PORT \
   #    --arg MAILTRAP_USER $MAILTRAP_USER \
   #    --arg MAILTRAP_PWD $MAILTRAP_PWD \
   #     '.host=$MAILTRAP_HOST |
   #     .port=$MAILTRAP_PORT |
   #     .credentials.username=$MAILTRAP_USER |
   #     .credentials.password=$MAILTRAP_PWD | 
   #     del(.created_at, .updated_at)' \
   #    "${APIC_MAILSERVER_NAME}.json"  > "${APIC_MAILSERVER_NAME}-updated.json"
   jq --arg MAILTRAP_HOST $MAILTRAP_HOST \
      --argjson MAILTRAP_PORT $MAILTRAP_PORT \
      '.host=$MAILTRAP_HOST |
      .port=$MAILTRAP_PORT |
      del(.credentials, .created_at, .updated_at)' \
      "${APIC_MAILSERVER_NAME}.json"  > "${APIC_MAILSERVER_NAME}-updated.json"
   echo "Updating Mail Server..."
   apic mail-servers:update --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG $APIC_MAILSERVER_NAME "${APIC_MAILSERVER_NAME}-updated.json"
   echo "Getting CMC Admin User Info..."
   apic users:get --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --user-registry $APIC_USER_REGISTRY --format json $APIC_CMC_USER
   echo "Updating CMC Admin User eMail Info..."
   jq --arg ADMINUSER_EMAIL $ADMINUSER_EMAIL \
      '.email=$ADMINUSER_EMAIL | 
      del(.created_at, .updated_at, .last_login_at)' \
      "${APIC_CMC_USER}.json" > "${APIC_CMC_USER}-updated.json"
   echo "Updating CMC Admin User..."
   apic users:update --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --user-registry $APIC_USER_REGISTRY $APIC_CMC_USER "${APIC_CMC_USER}-updated.json"
   echo "Cleaning up temp files..."
   rm -f "${APIC_MAILSERVER_NAME}.json"
   rm -f "${APIC_MAILSERVER_NAME}-updated.json"
   rm -f "${APIC_CMC_USER}.json"
   rm -f "${APIC_CMC_USER}-updated.json"
   echo "APIC has been configured."
else
    echo "APIC instance ${APIC_INST_NAME} is not deployed in namespace ${APIC_NAMESPACE}. Check and try again."
fi