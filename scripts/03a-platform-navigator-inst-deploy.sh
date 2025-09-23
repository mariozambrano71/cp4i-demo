#!/bin/bash
############################################################
# Help                                                     #
############################################################
Help()
{
	# Display Help
	PrintLn "Deploy Platform Navigator instance." "YELLOW"
	echo
	PrintLn "Syntax: 03a-platform-navigator-inst-deploy.sh [-h|i|n]" "MAGENTA"
    echo
	PrintLn "Options:" "GREEN"
	PrintLn "h     Print this Help." "CYAN"
	PrintLn "v     Provide CP4I Version (CD | SC2)." "CYAN"
	PrintLn "n     Provide CP4I Namespace value." "CYAN"
	echo
}

############################################################
############################################################
# Routines                                                 #
############################################################
############################################################

PrintLn()
{
    TEXT=$1
    COLOR=$2
    
    # BOLD COLORS    
    COLORS=(BLACK RED GREEN YELLOW BLUE MAGENTA CYAN WHITE)
    CODES=('\033[1;30m' '\033[1;31m' '\033[1;32m' '\033[1;33m' '\033[1;34m' '\033[1;35m' '\033[1;36m' '\033[1;37m')
    RESET='\033[0m'

    # Initialize a variable to store the index
    found_index=-1

    # Iterate through the array with its indices
    for i in "${!COLORS[@]}"; do
    if [[ "${COLORS[$i]}" == "$COLOR" ]]; then
        found_index=$i
        break # Exit the loop once the element is found
    fi
    done

    # Check if the element was not found and set default color
    if [[ $found_index -eq -1 ]]; then found_index=7; fi;

    echo -e "${CODES[$found_index]}$TEXT${RESET}"
}

PressEnter()
{
    # BOLD COLORS
    MAGENTA='\033[1;35m'
    RESET='\033[0m'
    echo -n -e "${MAGENTA}"
    read -p "Press <Enter> to execute script..."
    echo -n -e "${RESET}"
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
CP4I_NAMESPACE="tools"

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
		v) # Update instance name
			CP4I_VERSION=$OPTARG;;
		n) # Update namespace value
			CP4I_NAMESPACE=$OPTARG;;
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
PrintLn "CP4I_NAMESPACE is set to $CP4I_NAMESPACE" "YELLOW"
PressEnter
PrintLn "Deploying Platform UI instance..." "BLUE"
oc apply -f instances/${CP4I_VERSION}/01-platform-navigator-instance.yaml -n ${CP4I_NAMESPACE}
PrintLn "Done! Check progress..." "GREEN"