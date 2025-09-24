#!/bin/bash
source ./scripts/00-cp4i-functions.sh

############################################################
# Help                                                     #
############################################################
Help()
{
	# Display Help
	PrintLn "Get Platform UI access information." "YELLOW"
	echo
	PrintLn "Syntax: 03b-cp4i-access-info.sh [-h|n]" "MAGENTA"
    echo
	PrintLn "Options:" "GREEN"
	PrintLn "h     Print this Help." "CYAN"
	PrintLn "n     Provide CP4I Namespace value." "CYAN"
	echo
}

############################################################
############################################################
# Main program                                             #
############################################################
############################################################

PrintLn "Checking pre-requisites..." "BLUE"
ValidatePreReqs

############################################################
# Set default values for variables                         #
############################################################
if [ -z "$CP4I_VER" ]; then
    CP4I_VERSION="CD"
else
    CP4I_VERSION=$CP4I_VER
fi
INST_NAME="cp4i-navigator"
NAMESPACE_NAME="tools"

############################################################
# Process the input options. Add options as needed.        #
############################################################
OPTSTRING=":n:h"
# Get the options
while getopts ${OPTSTRING} option; do
	case $option in
		h) # display Help
			Help
			exit;;
		n) # Update namespace value
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			NAMESPACE_NAME=$OPTARG;;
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

ValidateEnv "$CP4I_VERSION" "$NAMESPACE_NAME"
PressEnter

PrintLn "Getting Platform UI instance $INST_NAME access info..." "BLUE"
CP4I_URL=$(oc get platformnavigator ${INST_NAME} -n ${NAMESPACE_NAME} --ignore-not-found -o jsonpath='{.status.endpoints[?(@.name=="navigator")].uri}') 
if [ ! -z $CP4I_URL ]; then
   case "$CP4I_VERSION" in
      "2023.4" | "16.1.0" | "SC2" | "16.1.1" | "CD" )
         CP4I_USER=$(oc get secret integration-admin-initial-temporary-credentials -n ibm-common-services -o jsonpath={.data.username} | base64 -d)
         CP4I_PWD=$(oc get secret integration-admin-initial-temporary-credentials -n ibm-common-services -o jsonpath={.data.password} | base64 -d)
         ;;
      *)
         CP4I_USER=$(oc get secret ibm-iam-bindinfo-platform-auth-idp-credentials -n ${NAMESPACE_NAME} -o jsonpath={.data.admin_username} | base64 -d)
         CP4I_PWD=$(oc get secret ibm-iam-bindinfo-platform-auth-idp-credentials -n ${NAMESPACE_NAME} -o jsonpath={.data.admin_password} | base64 -d)
         ;;
   esac
   PrintLn "CP4I Platform UI URL: $CP4I_URL" "YELLOW"
   PrintLn "CP4I admin user: $CP4I_USER" "YELLOW"
   PrintLn "CP4I admin password: $CP4I_PWD" "YELLOW"
else
   PrintLn "ERROR: CP4I Platform UI is NOT deployed in namespace $NAMESPACE_NAME. Check and try again." "RED"
fi