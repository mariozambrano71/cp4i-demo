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
	PrintLn "Syntax: 05-asset-repo-inst-deploy.sh [-h|s|t|v|n]" "MAGENTA"
    echo
	PrintLn "Options:" "GREEN"
	PrintLn "h     Print this Help." "CYAN"
	PrintLn "s     Provide SC Name directly." "CYAN"
    PrintLn "t     Provide SC Type (ODF | TZEXT | ROKS)." "CYAN"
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
if [ ! command -v oc &> /dev/null ]; then echo -e "${RED_BOLD}oc could not be found${RESET}"; exit 1; fi;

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
ASSET_REPO_NAMESPACE="tools"

############################################################
# Process the input options. Add options as needed.        #
############################################################
OPTSTRING=":v:n:t:s:h"
# Get the options
while getopts ${OPTSTRING} option; do
	case $option in
		h) # display Help
			Help
			exit;;
		v) # Update version value
			CP4I_VERSION=$OPTARG;;
		n) # Update namespace value
			ASSET_REPO_NAMESPACE=$OPTARG;;
		t) # Update type value
			SC_TYPE=$OPTARG;;
		s) # Update storage class name
			SC_NAME=$OPTARG;;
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

if [ -z $SC_NAME ]; then
    PrintLn "OCP_TYPE is set to $SC_TYPE" "YELLOW"
else
    PrintLn "Storage Class is set to $SC_NAME" "YELLOW"
fi

PrintLn "Namespace is set to $ASSET_REPO_NAMESPACE" "YELLOW"
PressEnter

if [ -z $SC_NAME ]; then
    PrintLn "Setting Storage Class..." "BLUE"
    case "$SC_TYPE" in
        "ODF")
            OCP_BLOCK_STORAGE='ocs-storagecluster-ceph-rbd'
            ;;
        "ROKS")
            #OCP_BLOCK_STORAGE='ibmc-block-gold'
            OCP_BLOCK_STORAGE='ibmc-block-gold-wffc'
            ;;
        "TZEXT")
            OCP_BLOCK_STORAGE='ocs-external-storagecluster-ceph-rbd'
            ;;    
    *)
        PrintLn "Incorrect SC Type. Check Env Variable OCP_TYPE. Valid values are TZEXT | ODF | ROKS." "RED"
        exit 1
        ;;
    esac
else
    OCP_BLOCK_STORAGE=$SC_NAME
fi
PrintLn "Storage Class is set to $OCP_BLOCK_STORAGE" "CYAN"

if [ ! -z "$(oc get sc ${OCP_BLOCK_STORAGE} --no-headers --ignore-not-found)" ]; then
    ( echo "cat <<EOF" ; cat instances/${CP4I_VER}/02-asset-repo-ai-instance.yaml ;) | \
    OCP_BLOCK_STORAGE=${OCP_BLOCK_STORAGE} \
    sh > 02-asset-repo-ai-instance.yaml
    PrintLn "Deploying Asset Repo instance..." "BLUE"
    oc apply -f 02-asset-repo-ai-instance.yaml -n ${ASSET_REPO_NAMESPACE}
    PrintLn "Cleaning up temp files..." "BLUE"
    rm -f 02-asset-repo-ai-instance.yaml
    PrintLn "Done! Check progress..." "GREEN"
else
    PrintLn "Storage Class is NOT available in OCP Cluster. Check your cluster and try again." "RED"
fi