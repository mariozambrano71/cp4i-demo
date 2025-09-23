#!/bin/bash
source ./scripts/00-cp4i-functions.sh

############################################################
# Help                                                     #
############################################################
Help()
{
	# Display Help
	PrintLn "Deploy Platform Navigator instance." "YELLOW"
	echo
	PrintLn "Syntax: 03a-platform-navigator-inst-deploy.sh [-h|v|n]" "MAGENTA"
    echo
	PrintLn "Options:" "GREEN"
	PrintLn "h     Print this Help." "CYAN"
	PrintLn "v     Provide CP4I Version (CD | SC2)." "CYAN"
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
OPTSTRING=":v:n:h"
# Get the options
while getopts ${OPTSTRING} option; do
	case $option in
		h) # display Help
			Help
			exit;;
		v) # Update version value
			CP4I_VERSION=$OPTARG;;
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
	DEFAULT_SC=$(oc get sc -o jsonpath='{.items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")].metadata.name}')
	if [ ! -z "$DEFAULT_SC" ]; then
		PrintLn "Default Storage Class is set to $DEFAULT_SC" "YELLOW"
		PrintLn "Deploying Platform UI instance..." "BLUE"
		oc apply -f instances/${CP4I_VERSION}/01-platform-navigator-instance.yaml -n ${NAMESPACE_NAME}
		PrintLn "Done! Check progress..." "GREEN"
	else
		PrintLn "NO Default Storage Class has been set in your OCP Cluster. Check your cluster and try again." "RED"
	fi
else
    PrintLn "Namespace $NAMESPACE_NAME doesn't exist. Check and try again." "RED"
fi