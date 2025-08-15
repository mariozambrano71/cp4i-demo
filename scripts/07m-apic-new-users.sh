#!/bin/sh
# This script requires the oc command being installed in your environment
# This script requires the apic command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ ! command -v apic &> /dev/null ]; then echo "apic could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
echo "CP4I_VER is set to" $CP4I_VER
read -p "Press <Enter> to execute script..."
echo "Creating new Users..."
###################
# INPUT VARIABLES #
###################
APIC_INST_NAME='apim-demo'
APIC_NAMESPACE='tools'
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
   APIC_USER_LIST=(student1 student2 student3 student4 student5 student6 student7 student8 student9 student10 student11 student12 student13 student14 student15 student16 student17 student18 student19 student20)
   for APIC_USER in "${APIC_USER_LIST[@]}"
   do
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