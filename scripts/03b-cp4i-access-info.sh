#!/bin/bash
source ./scripts/00-cp4i-functions.sh

############################################################
# Help                                                     #
############################################################
Help()
{
	# Display Help
	PrintLn "Get Platform Navigator access information." "YELLOW"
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

# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;

############################################################
# Set default values for variables                         #
############################################################
if [ -z "$CP4I_VER" ]; then
    CP4I_VERSION="CD"
else
    CP4I_VERSION=$CP4I_VER
fi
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
			NAMESPACE_NAME=$OPTARG;;
	  \?) # Invalid option
			echo "Error: Invalid option"
			exit;;
	esac
done

PrintLn "CP4I_VER is set to $CP4I_VERSION" "YELLOW"
if [ "$CP4I_VERSION" != "16.1.0" ] && [ "$CP4I_VERSION" != "SC2" ] &&
   [ "$CP4I_VERSION" != "16.1.1" ] && [ "$CP4I_VERSION" != "CD" ]; then 
   PrintLn "The CP4I version is not valid" "RED"
   exit 1
fi
PrintLn "Namespace is set to $NAMESPACE_NAME" "YELLOW"
PressEnter

if [[ $(oc get projects | grep "${NAMESPACE_NAME}" | wc -l) -gt 0 ]]; then
   CP4I_URL=$(oc get platformnavigator cp4i-navigator -n ${NAMESPACE_NAME} --ignore-not-found -o jsonpath='{.status.endpoints[?(@.name=="navigator")].uri}') 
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
      PrintLn "CP4I Platform UI is NOT deployed in namespace $NAMESPACE_NAME. Check and try again." "RED"
   fi
else
   PrintLn "Namespace $NAMESPACE_NAME doesn't exist. Check and try again." "RED"
fi