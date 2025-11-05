#!/bin/bash
# This script requires the oc command being installed in your environment
# This script requires the apic command being installed in your environment
MIN_IND="1"
MAX_IND="20"
FROM_IND=$1
TO_IND=$2
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ ! command -v apic &> /dev/null ]; then echo "apic could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
if [[ "$FROM_IND" -ge "$MIN_IND" && "$FROM_IND" -le "$MAX_IND" && "$TO_IND" -ge "$MIN_IND" && "$TO_IND" -le "$MAX_IND" && "$TO_IND" -ge "$FROM_IND" ]]
then
   echo "CP4I_VER is set to" $CP4I_VER
   read -p "Press <Enter> to execute script..."
   echo "Creating new Users..."
   ###################
   # INPUT VARIABLES #
   ###################
   APIC_INST_NAME='apim-demo'
   APIC_NAMESPACE='cp4i-apic'
   ######################
   # SET APIC VARIABLES #
   ######################
   APIC_REALM='admin/default-idp-1'
   APIC_ADMIN_USER='admin'
   APIC_ADMIN_ORG='admin'
   case "$CP4I_VER" in
      "2023.4" | "16.1.0" | "SC2" | "16.1.1" | "CD" )
         APIC_CMC_USER='integration-admin'
         APIC_USER_REGISTRY='integration-keycloak'
         ;;
      *)
         APIC_CMC_USER='admin'
         APIC_USER_REGISTRY='common-services'
         ;;
   esac
   APIC_MGMT_SERVER=$(oc get route "${APIC_INST_NAME}-mgmt-platform-api" -n $APIC_NAMESPACE -o jsonpath="{.spec.host}" --ignore-not-found)
   APIC_ADMIN_PWD=$(oc get secret "${APIC_INST_NAME}-mgmt-admin-pass" -n $APIC_NAMESPACE -o jsonpath="{.data.password}" --ignore-not-found | base64 -d)
   if [[ ! -z "${APIC_MGMT_SERVER}" ]]
   then
      #################
      # LOGIN TO APIC #
      #################
      echo "Login to APIC with CMC Admin User..."
      apic login --server $APIC_MGMT_SERVER --realm $APIC_REALM -u $APIC_ADMIN_USER -p $APIC_ADMIN_PWD
      ###########################
      # CREATE NEW PROVIDER ORG #
      ###########################
      for i in $(seq $FROM_IND $TO_IND)
      do
         APIC_USER="student$i"
         #echo $APIC_USER
         USER_NAME=$(apic users:list --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --user-registry $APIC_USER_REGISTRY | awk -v user=$APIC_USER '$1 == user {print $1}')
         echo $USER_NAME
         if [ -z $USER_NAME ] 
         then
            echo "username: $APIC_USER" > new-user.yaml
            apic users:create --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --user-registry $APIC_USER_REGISTRY new-user.yaml
            echo "User has been created."
         else 
            echo "User already existed."
         fi
         echo "Cleaning up temp file..."
         rm -f new-user.yaml
      done
   else
      echo "APIC instance ${APIC_INST_NAME} is not deployed in namespace ${APIC_NAMESPACE}. Check and try again."
   fi
else
     echo "Parameters are invalid."
fi