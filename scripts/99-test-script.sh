#!/bin/bash
source ./scripts/00-cp4i-functions.sh

############################################################
# Help                                                     #
############################################################
Help()
{
	# Display Help
	echo "Add description of the script functions here."
	echo
	echo "Syntax: scriptTemplate [-h|i|n]"
	echo "options:"
	echo "h     Print this Help."
	echo "i     Provide Instance name."
	echo "n     Provide Namespace value."
	echo
}

############################################################
############################################################
# Routines                                                 #
############################################################
############################################################

function print_message {
	echo "Starting message output..."
	cat <<-EOF
		This is the first line of the message.
			This line is indented with tabs in the script,
			but the leading tabs will be removed in the output.
			The closing EOF must also be indented with tabs.
EOF
	echo "Message output complete."
}

############################################################
############################################################
# Main program                                             #
############################################################
############################################################

############################################################
# Set default values for variables                         #
############################################################
NAMESPACE="tools"
INSTANCE="apim-demo"

############################################################
# Process the input options. Add options as needed.        #
############################################################
OPTSTRING=":i:n:q:h"
# Get the options
while getopts ${OPTSTRING} option; do
	case $option in
		h) # display Help
			Help
			exit;;
		i) # Update instance name
			INSTANCE=$OPTARG;;
		n) # Update namespace value
			NAMESPACE=$OPTARG;;
		q) # Update queue manager version to deploy
            if ! [[ "$OPTARG" =~ ^[+-]?[0-9]+$ ]]; then                
				PrintLn "ERROR: Option -$option requires a negative number argument." "RED"
				#Help
				exit 1
            else
				if [ "$OPTARG" -ge 1 ]; then
					PrintLn "ERROR: Option -$option requires a negative number argument" "RED"
					#Help
					exit 1
				fi
			fi
			;;
		:) # 
			PrintLn "ERROR: Option -$OPTARG requires an argument." "RED"
			#Help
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
exit
echo "Namespace:" $NAMESPACE
echo "Instance name:" $INSTANCE
OCSTATUS=$(oc whoami 2>&1)
echo "$OCSTATUS"
#case "$CP4I_VER" in
#    "2023"*) 
#        echo "Found it!"
#        ;;
#    *) 
#        echo "Something is wrong"
#        ;;
#esac
#if [[ "$CP4I_VER" == *"2023"* ]]
#then
#    echo "Found it!"
#else
#    echo "Something is wrong"
#fi
topics=("CANCELLATIONS" "CUSTOMERS.NEW" "DOOR.BADGEIN" "ORDERS.ONLINE" "ORDERS.NEW" "STOCK.NOSTOCK" "SENSOR.READINGS" "STOCK.MOVEMENT" "PRODUCT.RETURNS" "PRODUCT.REVIEWS" "cp4i-es-demo-topic")
topicName=("JGR" "IAHA" "CAGH" "MJGH")
i=0
for topic in "${topics[@]}"
do
	echo $topic
	echo $i
	let "i+=1"
	echo ${topicName[0]}
done

echo
print_message