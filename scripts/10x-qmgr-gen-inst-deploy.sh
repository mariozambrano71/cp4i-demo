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
	PrintLn "Syntax: 10x-qmgr-gen-inst-deploy.sh [-h|b|t|n|i|x|q|v|m|s]" "MAGENTA"
	PrintLn "Options:" "GREEN"
	PrintLn "   h     Print this Help." "CYAN"
	PrintLn "   b     Provide SC Name directly." "CYAN"
    PrintLn "   t     Provide SC Type (ODF | TZEXT | ROKS)." "CYAN"
	PrintLn "   n     Provide QMGR Namespace value." "CYAN"
	PrintLn "   i     Provide QMGR Instance name." "CYAN"
	PrintLn "   q     Provide QMGR Name." "CYAN"
    PrintLn "   v     Provide QMGR Version reference." "CYAN"
    PrintLn "   m     Provide Deployment mode." "CYAN"
	PrintLn "   x     Enable Tracing." "CYAN"
	PrintLn "   s     Enable Save Manifest." "CYAN"
}

############################################################
############################################################
# Main program                                             #
############################################################
############################################################

PrintLn "Deploy Queue Manager instance." "YELLOW"

############################################################
# Set default values for variables                         #
############################################################
if [ -z "$OCP_TYPE" ]; then
    SC_TYPE="TZEXT"
else
    SC_TYPE=$OCP_TYPE
fi
INST_NAME="qmgr-test"
QMGR_NAME="QMGRTEST"
NS_NAME="tools"
MQ_VER_IND="0"
OCP_BLOCK_STORAGE=""
SC_NAME=""
XTRC=$CP4I_TRACING
DEP_MODE="STD"
SAVE_MANIFEST="NO"

############################################################
# Process the input options. Add options as needed.        #
############################################################
OPTSTRING=":n:t:b:i:m:q:v:sxh"
# Get the options
while getopts ${OPTSTRING} option; do
	case $option in
		h) # Display Help
			Help
			exit;;
		x) # Enable Tracing
			PrintLn "INFO: Tracing enabled" "YELLOW"
			XTRC="YES";;
		s) # Enable save manifest
			PrintLn "INFO: Save Manifest enabled" "YELLOW"
			SAVE_MANIFEST="YES";;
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
		q) # Update queue manager name value
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			QMGR_NAME=$OPTARG;;
		v) # Update queue manager version to deploy
            if ! [[ "$OPTARG" =~ ^[+-]?[0-9]+$ ]]; then                
				PrintLn "ERROR: Option -$option requires a negative number argument, but received value: $OPTARG" "RED"
				Help
				exit 1
            else
				if [ "$OPTARG" -ge 1 ]; then
					PrintLn "ERROR: Option -$option requires a negative number argument, but received value: $OPTARG" "RED"
					Help
					exit 1
				fi
			fi
			MQ_VER_IND=$OPTARG;;
		t) # Update type value
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			SC_TYPE=$(echo "$OPTARG" | tr '[:lower:]' '[:upper:]');;
		b) # Update storage class name
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			SC_NAME=$OPTARG;;
		m) # Update deployment mode
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			DEP_MODE=$(echo "$OPTARG" | tr '[:lower:]' '[:upper:]');;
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
ValidateJQ
ValidateOC
ValidateNS "$NS_NAME" 
ValidateSC "$SC_TYPE" "$SC_NAME"
ValidateOpDeployed "mq"
PressEnter

PrintLn "Getting info from CSV..." "BLUE"
SUB_NAME=$(oc get deployment ibm-mq-operator -n openshift-operators -o jsonpath='{.metadata.labels.olm\.owner}')
INST_VER=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "QueueManager")] | .[] | select(.metadata.name == "quickstart-cp4i") | .spec.version')
INST_LIC=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "QueueManager")] | .[] | select(.metadata.name == "quickstart-cp4i") | .spec.license.license')

if [ $MQ_VER_IND -ne 0 ]; then
    PrintLn "Getting MQ Version..." "BLUE"
    MQ_VER_IND=$(( MQ_VER_IND * -1 ))
    IFS=$'\n'
    MQ_VERS_RAW=( $(oc get csv $SUB_NAME -o json | jq -r '.spec.install.spec.deployments[0] | .spec.template.spec.containers[].env | .[] | select(.name | contains("IMAGE_MQ_ADVANCED_INTEGRATION")).name') )
    unset IFS
    declare -i INDEX=${#MQ_VERS_RAW[@]}
    if [ $MQ_VER_IND -ge $INDEX ]; then
        MQ_VER_IND=$(( INDEX - 1 ))
    fi
    declare -a MQ_VERS
    for full_ver in "${MQ_VERS_RAW[@]}"; do
        let "INDEX--"
        base_ver=$(cut -d '_' -f 5- <<< "$full_ver")
        mid_ver=$(echo "$base_ver" | sed 's/\(.*\)_\(.*\)/\1-\2/')
        real_ver="${mid_ver//_/.}"
        MQ_VERS[$INDEX]="$real_ver"
    done
    INST_VER=${MQ_VERS[$MQ_VER_IND]}
fi

( echo "cat <<EOF" ; cat instances/common/09-qmgr-instance.yaml ;) | \
    INST_NAME=${INST_NAME} \
	INST_LIC=${INST_LIC} \
    INST_VER=${INST_VER} \
    QMGR_NAME=${QMGR_NAME} \
    OCP_BLOCK_STORAGE=${OCP_BLOCK_STORAGE} \
    MQ_VERSION=${MQ_VERSION} \
    sh > 09-qmgr-instance.yaml

if [ ! -z "$CP4I_TRACING" ]
then
    PrintLn "Configuring Tracing for Queue Manager instance..." "BLUE"
    #yq -i '.spec.telemetry.tracing.instana.enabled = true' 09-qmgr-ace-single-instance.yaml
fi

PrintLn "Deploying Queue Manager instance..." "BLUE"
oc apply -f 09-qmgr-instance.yaml -n ${NS_NAME}

PrintLn "Cleaning up temp files..." "BLUE"
rm -f 09-qmgr-instance.yaml

PrintLn "Done! Check progress..." "GREEN"