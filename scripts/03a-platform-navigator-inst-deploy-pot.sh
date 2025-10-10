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
	PrintLn "Syntax: 03a-platform-navigator-inst-deploy-pot.sh [-h|v|n|i]" "MAGENTA"
	PrintLn "Options:" "GREEN"
	PrintLn "   h     Print this Help." "CYAN"
	PrintLn "   v     Provide CP4I Version (CD | SC2)." "CYAN"
	PrintLn "   n     Provide CP4I Namespace value." "CYAN"
	PrintLn "   i     Provide CP4I Instance name." "CYAN"
}

############################################################
############################################################
# Main program                                             #
############################################################
############################################################

PrintLn "Deploy Platform UI instance." "YELLOW"

############################################################
# Set default values for variables                         #
############################################################
if [ -z "$CP4I_VER" ]; then
    CP4I_VERSION="CD"
else
    CP4I_VERSION=$CP4I_VER
fi
INST_NAME="cp4i-navigator"
NS_NAME="cp4i"

############################################################
# Process the input options. Add options as needed.        #
############################################################
OPTSTRING=":v:n:i:h"
# Get the options
while getopts ${OPTSTRING} option; do
	case $option in
		h) # display Help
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
		i) # Update instance value
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			INST_NAME=$OPTARG;;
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
ValidateVer "$CP4I_VERSION"
ValidateOC
ValidateNS "$NS_NAME"
ValidateOpDeployed "cp4i"
PressEnter

DEFAULT_SC=$(oc get sc -o jsonpath='{.items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")].metadata.name}')
if [ ! -z "$DEFAULT_SC" ]; then
	PrintLn "INFO: Default Storage Class is set to $DEFAULT_SC" "YELLOW"
	PrintLn "Getting info from CSV..." "BLUE"
	SUB_NAME=$(oc get deployment ibm-integration-platform-navigator-operator -n openshift-operators -o jsonpath='{.metadata.labels.olm\.owner}')
	INST_VER=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "PlatformNavigator")] | .[] | select(.metadata.name == "integration-quickstart") | .spec.version')
	INST_LIC=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "PlatformNavigator")] | .[] | select(.metadata.name == "integration-quickstart") | .spec.license.license')
	PrintLn "Preparing instance manifest..." "BLUE"
	( echo "cat <<EOF" ; cat instances/${CP4I_VERSION}/01-platform-navigator-pot-instance.yaml ;) | \
		INST_NAME=${INST_NAME} \
		INST_LIC=${INST_LIC} \
		INST_VER=${INST_VER} \
		sh > capability-instance.yaml
	PrintLn "Deploying Platform UI instance $INST_NAME..." "BLUE"
	oc apply -f capability-instance.yaml -n ${NS_NAME}
	PrintLn "Done! Check progress..." "GREEN"
else
	PrintLn "ERROR: NO Default Storage Class has been set in your OCP Cluster. Check your cluster and try again." "RED"
fi