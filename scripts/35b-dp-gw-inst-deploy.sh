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
	PrintLn "Syntax: 35b-dp-gw-inst-deploy.sh [-h|v|n|i]" "MAGENTA"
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

PrintLn "Deploy DataPower Gateway instance." "YELLOW"

############################################################
# Set default values for variables                         #
############################################################
if [ -z "$CP4I_VER" ]; then
    CP4I_VERSION="CD"
else
    CP4I_VERSION=$CP4I_VER
fi
INST_NAME="dp-demo"
NS_NAME="cp4i-dp"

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
ValidateOC
ValidateVer "$CP4I_VERSION" 
ValidateNS "$NS_NAME" 
ValidateOpDeployed "datapower"
ValidateOpDeployed "apiconnect"
PressEnter

PrintLn "Creating DataPower Gateway configuration..." "BLUE"
oc apply -f resources/16a-dp-gw-webui-config.yaml -n ${NS_NAME}

PrintLn "Getting info from CSV..." "BLUE"
SUB_NAME=$(oc get deployment datapower-operator -n openshift-operators -o jsonpath='{.metadata.labels.olm\.owner}')
INST_VER=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "DataPowerService")] | .[] | select(.metadata.name == "quickstart") | .spec.version')
INST_LIC=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "DataPowerService")] | .[] | select(.metadata.name == "quickstart") | .spec.license.license')

PrintLn "Preparing instance manifest..." "BLUE"
( echo "cat <<EOF" ; cat instances/${CP4I_VERSION}/24-dp-gwy-instance.yaml ;) | \
	INST_NAME=${INST_NAME} \
	INST_VER=${INST_VER} \
	INST_LIC=${INST_LIC} \
	sh > capability-instance.yaml

PrintLn "Deploying DataPower Gateway instance $INST_NAME..." "BLUE"
oc apply -f capability-instance.yaml -n ${NS_NAME}

PrintLn "Cleaning up temp files..." "BLUE"
rm -f capability-instance.yaml

PrintLn "Done! Check progress..." "GREEN"
