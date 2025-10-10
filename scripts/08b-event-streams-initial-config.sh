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
	PrintLn "Syntax: 08b-event-streams-initial-config.sh [-h|n|i]" "MAGENTA"
	PrintLn "Options:" "GREEN"
	PrintLn "   h     Print this Help." "CYAN"
	PrintLn "   n     Provide CP4I Namespace value." "CYAN"
	PrintLn "   i     Provide CP4I Instance name." "CYAN"
}

############################################################
############################################################
# Main program                                             #
############################################################
############################################################

PrintLn "Configure Event Streams instance." "YELLOW"

############################################################
# Set default values for variables                         #
############################################################
INST_NAME='es-demo'
NS_NAME='tools'
ES_INST_NAME='es-demo'
ES_NAMESPACE='tools'

############################################################
# Process the input options. Add options as needed.        #
############################################################
OPTSTRING=":n:i:h"
# Get the options
while getopts ${OPTSTRING} option; do
	case $option in
		h) # Display Help
			Help
			exit;;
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
ValidateOC 
ValidateNS "$NS_NAME" 
ValidateOpDeployed "eventstreams"
PressEnter

################################
# INITIAL EVENT STREAMS CONFIG #
################################

INST_STATUS=$(oc get eventstreams $INST_NAME -n $NS_NAME --ignore-not-found -o jsonpath='{.status.phase}')
if [ ! -z "$INST_STATUS" ]; then
    if [ "$INST_STATUS" == "Ready" ]; then
        PrintLn "Preparing resources manifests..." "BLUE"
	    ( echo "cat <<EOF" ; cat resources/02a-es-initial-config-jgr-topics.yaml ;) | \
		    INST_NAME=${INST_NAME} \
		    sh > es-initial-config-jgr-topics.yaml
	    ( echo "cat <<EOF" ; cat resources/02a-es-initial-config-jgr-users.yaml ;) | \
		    INST_NAME=${INST_NAME} \
		    sh > es-initial-config-jgr-users.yaml
	    ( echo "cat <<EOF" ; cat resources/02a-es-initial-config-ea-topics.yaml ;) | \
		    INST_NAME=${INST_NAME} \
		    sh > es-initial-config-ea-topics.yaml
	    ( echo "cat <<EOF" ; cat resources/02a-es-initial-config-watsonx-topics.yaml ;) | \
		    INST_NAME=${INST_NAME} \
		    sh > es-initial-config-watsonx-topics.yaml
        PrintLn "Deploying resources..." "BLUE"
        oc apply -f es-initial-config-jgr-topics.yaml -n $NS_NAME
        oc apply -f es-initial-config-jgr-users.yaml -n $NS_NAME
        oc apply -f es-initial-config-ea-topics.yaml -n $NS_NAME
        oc apply -f es-initial-config-watsonx-topics.yaml -n $NS_NAME
        PrintLn "Cleaning up temp files..." "BLUE"
        rm -f es-initial-config-jgr-topics.yaml
        rm -f es-initial-config-jgr-users.yaml
        rm -f es-initial-config-ea-topics.yaml
        rm -f es-initial-config-watsonx-topics.yaml
        PrintLn "Event Streams instance $INST_NAME in namespace $NS_NAME has been configured." "GREEN"
    else
        PrintLn "ERROR: Event Streams instance $INST_NAME in namespace $NS_NAME is not Ready. Check and try again." "RED"
    fi
else
    PrintLn "ERROR: Event Streams instance $INST_NAME is not deployed in namespace $NS_NAME. Check and try again." "RED"
fi
exit

CLUSTER_ADDRESS='https://'$(oc get route cp-console -n ibm-common-services -o jsonpath='{.status.ingress[0].host}')
ADMIN_PWD=$(oc get secret platform-auth-idp-credentials -n ibm-common-services -o jsonpath='{.data.admin_password}' | base64 --decode)
cloudctl login -a ${CLUSTER_ADDRESS} -u admin -p ${ADMIN_PWD} -n ${ES_NAMESPACE} --skip-ssl-validation
cloudctl es init -n ${ES_NAMESPACE}
cloudctl es topic-create --name cp4i-ivt-topic --partitions 1 --replication-factor 3 --config retention.ms=86400000
cloudctl es topic-create --name cp4i-es-demo-topic --partitions 1 --replication-factor 3 --config retention.ms=86400000
cloudctl es kafka-user-create --name ace-user --consumer --producer --schema-topic-create --all-topics --all-groups --all-txnids --auth-type scram-sha-512
echo "Event Streams has been configured."

oc apply -f resources/02a-es-initial-config-jgr-topics.yaml -n tools
oc apply -f resources/02a-es-initial-config-jgr-users.yaml -n tools
oc apply -f resources/02a-es-initial-config-ea-topics.yaml -n tools
oc apply -f resources/02a-es-initial-config-watsonx-topics.yaml -n tools