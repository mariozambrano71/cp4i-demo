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
	PrintLn "Syntax: 08d-event-streams-kafka-bridge-config.sh [-h|n|i|d|u|s]" "MAGENTA"
	PrintLn "Options:" "GREEN"
	PrintLn "   h     Print this Help." "CYAN"
	PrintLn "   i     Provide Kafka Connect Instance name." "CYAN"
	PrintLn "   n     Provide ES & KC Namespace value." "CYAN"
	PrintLn "   d     Provide ES Instance name." "CYAN"
    PrintLn "   u     Provide ES User name." "CYAN"
    PrintLn "   s     Enable Save Manifest." "CYAN"
}

############################################################
############################################################
# Main program                                             #
############################################################
############################################################

PrintLn "Deploy Kafka Bridge instance." "YELLOW"

############################################################
# Set default values for variables                         #
############################################################
INST_NAME="jgr-connect-cluster"
NS_NAME="tools"
ES_INST_NAME="es-demo"
ES_USER="kafka-bridge-user"
###################
# INPUT VARIABLES #
###################
ES_NAMESPACE='tools'
SAVE_MANIFEST="NO"

############################################################
# Process the input options. Add options as needed.        #
############################################################
OPTSTRING=":n:i:d:u:sh"
# Get the options
while getopts ${OPTSTRING} option; do
	case $option in
		h) # Display Help
			Help
			exit;;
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
		d) # Update instance value
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			ES_INST_NAME=$OPTARG;;
		i) # Update instance value
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			INST_NAME=$OPTARG;;
		u) # Update user value
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			ES_USER=$OPTARG;;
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
ValidateNS "$NS_NAME" 
ValidateOpDeployed "eventstreams"
ValidateInstance "$ES_INST_NAME" "EventStreams" "$NS_NAME"

###################################
# EVENT STREAMS CONFIG VALIDATION #
###################################
PrintLn "Validating ES Configuration..." "BLUE"
if [[ -z "$(oc get kafkauser $ES_USER -n $NS_NAME --no-headers --ignore-not-found)" ]]; then
    PrintLn "ERROR: User $ES_USER is not defined in ES instance $ES_INST_NAME in namespace $NS_NAME. Check and try again." "RED"
    exit 1
fi

PrintLn "Getting Bootstrap information..." "BLUE"
# authsslsvc
ES_BOOTSTRAP_SERVER=$(oc get eventstreams $ES_INST_NAME -n $NS_NAME -o jsonpath='{.status.kafkaListeners[?(@.name=="external")].bootstrapServers}')
if [[ -z "${ES_BOOTSTRAP_SERVER}" ]]; then
    PrintLn "ERROR: ES instance $ES_INST_NAME in namespace $NS_NAME doesn't include the right Listener. Check and try again." "RED"
    exit 1
fi

PressEnter

ES_BOOTSTRAP_SERVER_AWK=$(oc get eventstreams ${ES_INST_NAME} -n ${NS_NAME} -o=jsonpath='{range .status.kafkaListeners[*]}{.name} {.bootstrapServers}{"\n"}{end}' | awk '$1=="external" {print $2}')
ES_BOOTSTRAP_SERVER_JP=$(oc get eventstreams $ES_INST_NAME -n $NS_NAME -o jsonpath='{.status.kafkaListeners[?(@.name=="external")].bootstrapServers}')
PrintLn "ES bootstrap server via AWK: $ES_BOOTSRAP_SERVER_AWK" "YELLOW"
PrintLn "ES bootstrap server via JsonPath: $ES_BOOTSRAP_SERVER_JP" "YELLOW"
exit

( echo "cat <<EOF" ; cat templates/template-es-kafka-bridge.yaml ;) | \
	ES_BOOTSTRAP_SERVER=${ES_BOOTSTRAP_SERVER} \
	sh > es-kafka-bridge.yaml

PrintLn "Creating Kafka Bridge instance..." "BLUE"
oc apply -f es-kafka-bridge.yaml

PrintLn "Creating Route for Kafka Bridge instance..." "BLUE"
oc apply -f resources/02d-es-kafka-bridge-route.yaml

PrintLn "Cleaning up temp files..." "BLUE"
rm -f es-kafka-bridge.yaml

PrintLn "Kafka Bridge has been configured." "GREEN"