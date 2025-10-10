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
	PrintLn "Syntax: 00e-cp4i-ckeck-operator-deploy.sh [-h|o]" "MAGENTA"
	PrintLn "Options:" "GREEN"
	PrintLn "   h     Print this Help." "CYAN"
	PrintLn "   o     Provide CP4I Short Operator name." "CYAN"
}

############################################################
############################################################
# Main program                                             #
############################################################
############################################################

PrintLn "Check CP4I Operators deployment." "YELLOW"

############################################################
# Set default values for variables                         #
############################################################
OP_NAME=""

############################################################
# Process the input options. Add options as needed.        #
############################################################
OPTSTRING=":o:h"
# Get the options
while getopts ${OPTSTRING} option; do
	case $option in
		h) # display Help
			Help
			exit;;
		o) # Get operator name
			if [[ "$OPTARG" == -* ]]; then
				PrintLn "ERROR: Option -$option requires an argument, but received another option: $OPTARG" "RED"
				Help
				exit 1
			fi
			OP_NAME=$OPTARG;;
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

# Check for mandatory arguments
if [ -z "$OP_NAME" ]; then
  PrintLn "ERROR: -o (operator name) is a mandatory argument." "RED"
  Help
  exit 1
fi

#PrintLn "Checking pre-requisites..." "BLUE"
ValidateOC
ValidateOpName "$OP_NAME"
#PressEnter

SUB_NAME=$(oc get deployment "${DEPLOYMENTS[$OP_IND]}" -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')

if [ ! -z "$SUB_NAME" ]; then 
	SUB_STATUS=$(oc get csv/$SUB_NAME --ignore-not-found -o jsonpath='{.status.phase}')
	if [ ! -z "$SUB_STATUS" ]; then
		PrintLn "$SUB_STATUS" "YELLOW"
	else
		PrintLn "Operator not ready yet. Wait few seconds and try again..." "MAGENTA"
	fi
else 
	PrintLn "Operator not ready yet. Wait few seconds and try again..." "MAGENTA"
fi