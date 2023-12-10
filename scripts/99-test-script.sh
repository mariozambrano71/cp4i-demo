#!/bin/sh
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
# Main program                                             #
############################################################
############################################################

# Set variables
NAMESPACE="tools"
INSTANCE="apim-demo"

############################################################
# Process the input options. Add options as needed.        #
############################################################
# Get the options
while getopts ":h:i:n:" option; do
   case $option in
      h) # display Help
         Help
         exit;;
      i) # Update instance name
         echo "instance..."
         INSTANCE=$OPTARG;;
      n) # Update namespace value
         echo "namespace..."
         NAMESPACE=$OPTARG;;
     \?) # Invalid option
         echo "Error: Invalid option"
         exit;;
   esac
done

echo "Namespace:" $NAMESPACE
echo "Instance name:" $INSTANCE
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