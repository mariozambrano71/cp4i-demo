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
   case "$CP4I_VER" in
      "16.1.0" | "SC2" | "16.1.1" | "CD" )
         ;;
      *)
         echo "This script is for CP4I v16.1.*"
         exit 1
         ;;
   esac
   read -p "Press <Enter> to execute script..."
   echo "Creating new Provider Organization..."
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
   APIC_USER_REGISTRY='integration-keycloak'
   ######################
   # SET APIC VARIABLES #
   ######################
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
         PORG_NAME="student$i-porg"
         PORG_TITLE="Student$i PoT Provider Org"
         #echo $APIC_USER
         #echo $PORG_NAME
         #echo $PORG_TITLE
         PORG=$(apic orgs:list --server $APIC_MGMT_SERVER | awk -v porgname=$PORG_NAME '$1 == porgname { ++count } END { print count }')
         if [ -z $PORG ] 
         then 
            echo "Getting Values to Create Provider Organization..."
            if [ "$CP4I_VER" = "CD" ]
            then 
               USER_URL=$(apic users:list --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --user-registry $APIC_USER_REGISTRY | awk -v user=$APIC_USER '$1 == user {print $3}')
            else
               USER_URL=$(apic users:list --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --user-registry $APIC_USER_REGISTRY | awk -v user=$APIC_USER '$1 == user {print $4}')
            fi
            echo $USER_URL
            echo "Preparing POrg File for user " $APIC_USER
            ( echo "cat <<EOF" ; cat templates/template-apic-provider-org.json ;) | \
               PORG_NAME=${PORG_NAME} \
               PORG_TITLE=${PORG_TITLE} \
               USER_URL=${USER_URL} \
               sh > provider-org.json
            echo "Creating PORG for user " $APIC_USER
            apic orgs:create --server $APIC_MGMT_SERVER provider-org.json
            echo "Cleaning up temp files..."
            rm -f provider-org.json
            echo "Provider Organization $PORG_NAME has been created."
         else 
            echo "Provider Organization $PORG_NAME already exists."
         fi
      done
   else
      echo "APIC instance ${APIC_INST_NAME} is not deployed in namespace ${APIC_NAMESPACE}. Check and try again."
   fi
else
     echo "Parameters are invalid."
fi