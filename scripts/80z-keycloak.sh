#!/bin/bash
#set -o xtrace
# BOLD COLORS
BLACK_BOLD='\033[1;30m'
RED_BOLD='\033[1;31m'
GREEN_BOLD='\033[1;32m'
YELLOW_BOLD='\033[1;33m'
BLUE_BOLD='\033[1;34m'
MAGENTA_BOLD='\033[1;35m'
CYAN_BOLD='\033[1;36m'
WHITE_BOLD='\033[1;37m'
RESET='\033[0m'
MIN_IND="1"
MAX_IND="20"
FROM_IND=$1
TO_IND=$2
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo -e "${RED_BOLD}oc could not be found{RESET}"; exit 1; fi;
if [[ "$FROM_IND" -ge "$MIN_IND" && "$FROM_IND" -le "$MAX_IND" && "$TO_IND" -ge "$MIN_IND" && "$TO_IND" -le "$MAX_IND" && "$TO_IND" -ge "$FROM_IND" ]]
then
     echo -e "${YELLOW_BOLD}Keycloak Configuration...${RESET}"
     ###################
     # INPUT VARIABLES #
     ###################
     echo -e "${BLUE_BOLD}Getting Keycloak URL...${RESET}"
     KEYCLOAK_URL="https://"$(oc get routes keycloak -n ibm-common-services --ignore-not-found -o jsonpath='{range .status.ingress[*]}{.routerName} {.host}{"\n"}{end}' | awk '$1=="default" {print $2}')
     echo "KEYCLOAK_URL: $KEYCLOAK_URL"
     if [[ "${KEYCLOAK_URL}" == "https://" ]]
     then
          echo -e "${RED_BOLD}Keycloak instance is not deployed. Check and try again.${RESET}"
     else
          echo -e "${BLUE_BOLD}Getting Keycloak admin credentials...${RESET}"
          #KEYCLOAK_CLIENT_ID=$(oc get secret integration-admin-initial-temporary-credentials -n ibm-common-services -o jsonpath={.data.username} | base64 -d)
          KEYCLOAK_CLIENT_ID=$(oc get secret cs-keycloak-initial-admin -n ibm-common-services -o jsonpath={.data.username} | base64 -d)
          #KEYCLOAK_CLIENT_SECRET=$(oc get secret integration-admin-initial-temporary-credentials -n ibm-common-services -o jsonpath={.data.password} | base64 -d)
          KEYCLOAK_CLIENT_SECRET=$(oc get secret cs-keycloak-initial-admin -n ibm-common-services -o jsonpath={.data.password} | base64 -d)
          echo "KEYCLOAK_CLIENT_ID: $KEYCLOAK_CLIENT_ID"
          echo "KEYCLOAK_CLIENT_SECRET: $KEYCLOAK_CLIENT_SECRET"
          echo -e "${BLUE_BOLD}Getting token...${RESET}"
          RESP_CODE=$(curl -X POST -s -k \
               --dump-header keycloak-api-header \
               -H 'Content-Type: application/x-www-form-urlencoded' \
               -d "username=${KEYCLOAK_CLIENT_ID}" \
               -d "password=${KEYCLOAK_CLIENT_SECRET}" \
               -d 'grant_type=password' \
               -d 'client_id=admin-cli' \
               --output keycloak-response-data.json \
               --write-out '%{response_code}\n' \
               $KEYCLOAK_URL/realms/master/protocol/openid-connect/token)
          echo "RESP_CODE: $RESP_CODE"
          if [[ "${RESP_CODE}" != "200" ]]
          then
               echo -e "${RED_BOLD}There is a problem getting Keycloak Token. Response code ${RESP_CODE}${RESET}"
               echo -e "${RED_BOLD}Check Keycloak is up and running and properly configured.${RESET}"
          else
               if [[ -f artifacts/temp_master_pwd.txt ]] && [[ -s artifacts/temp_master_pwd.txt ]]
               then
                    echo -e "${BLUE_BOLD}Preparing OpenLdap User Federation template...${RESET}"
                    BIND_PASSWORD=$(cat artifacts/temp_master_pwd.txt)
                    #echo $BIND_PASSWORD
                    rm -f artifacts/temp_master_pwd.txt
                    ( echo "cat <<EOF" ; cat templates/template-keycloak-ldap-user-federation.json ;) | \
                         BIND_PASSWORD=${BIND_PASSWORD} \
                         sh > keycloak-ldap-user-federation.json
                    echo -e "${BLUE_BOLD}Creating OpenLdap User Federation directory...${RESET}"
                    TKN=$(jq -r '.access_token' keycloak-response-data.json)
                    #echo $TKN
                    ###
                    #  CREATE LDAP USER FEDERATION
                    ###
                    RESP_CODE=$(curl -X POST -s -k \
                         --dump-header keycloak-api-header \
                         -H 'Accept: application/json' \
                         -H 'Content-Type: application/json' \
                         -H "Authorization: Bearer $TKN" \
                         --data @keycloak-ldap-user-federation.json \
                         --output keycloak-response-data.json \
                         --write-out '%{response_code}\n' \
                         $KEYCLOAK_URL/admin/realms/cloudpak/components)
                    #RESP_CODE='201'
                    if [[ "${RESP_CODE}" != "201" ]]
                    then
                         echo -e "${RED_BOLD}There is a problem creating Ldap Uer Federation directory. Response code ${RESP_CODE}${RESET}"
                         echo -e "${RED_BOLD}Check Keycloak is up and running and properly configured.${RESET}"
                    else
                         kgroups=("potadmins" "potusers")
                         for kgroup in "${kgroups[@]}"
                         do
                              echo -e "${BLUE_BOLD}Preparing Group $kgroup template...${RESET}"
                              #echo $BIND_PASSWORD
                              ( echo "cat <<EOF" ; cat templates/template-keycloak-group.json ;) | \
                                   GROUP_NAME=${kgroup} \
                                   sh > keycloak-group.json
                              echo -e "${BLUE_BOLD}Creating Group $kgroup...${RESET}"
                              ###
                              #  CREATE GROUP
                              ###
                              RESP_CODE=$(curl -X POST -s -k \
                                   --dump-header keycloak-api-header \
                                   -H 'Accept: application/json' \
                                   -H 'Content-Type: application/json' \
                                   -H "Authorization: Bearer $TKN" \
                                   --data @keycloak-group.json \
                                   --output keycloak-response-data.json \
                                   --write-out '%{response_code}' \
                                   $KEYCLOAK_URL/admin/realms/cloudpak/groups)
                              #RESP_CODE='201'
                              if [[ "${RESP_CODE}" != "201" ]]
                              then
                                   echo -e "${RED_BOLD}There is a problem creating Group $kgroup. Response code ${RESP_CODE}${RESET}"
                                   echo -e "${RED_BOLD}Check Keycloak is up and running and properly configured.${RESET}"
                                   exit 1
                              fi
                         done
                         echo -e "${BLUE_BOLD}Getting Groups information...${RESET}"
                         ###
                         #  GET GROUPS
                         ###
                         RESP_CODE=$(curl -X GET -s -k \
                              --dump-header keycloak-api-header \
                              -H 'Accept: application/json' \
                              -H "Authorization: Bearer $TKN" \
                              --output keycloak-groups.json \
                              --write-out '%{response_code}\n' \
                              $KEYCLOAK_URL/admin/realms/cloudpak/groups)
                         if [[ "${RESP_CODE}" != "200" ]]
                         then
                              echo -e "${RED_BOLD}There is a problem getting Groups information. Response code ${RESP_CODE}${RESET}"
                              echo -e "${RED_BOLD}Check Keycloak is up and running and properly configured.${RESET}"
                              exit 1
                         fi
                         echo -e "${BLUE_BOLD}Getting Users information...${RESET}"
                         ###
                         #  GET USERS
                         ###
                         RESP_CODE=$(curl -X GET -s -k \
                              --dump-header keycloak-api-header \
                              -H 'Accept: application/json' \
                              -H "Authorization: Bearer $TKN" \
                              --output keycloak-users.json \
                              --write-out '%{response_code}\n' \
                              $KEYCLOAK_URL/admin/realms/cloudpak/users)
                         if [[ "${RESP_CODE}" != "200" ]]
                         then
                              echo -e "${RED_BOLD}There is a problem getting Users information. Response code ${RESP_CODE}${RESET}"
                              echo -e "${RED_BOLD}Check Keycloak is up and running and properly configured.${RESET}"
                              exit 1
                         fi
                         kgroup_name='potadmins'
                         kuser_name='proctor'
                         echo -e "${BLUE_BOLD}Getting User $kuser_name and Group $kgroup_name ids...${RESET}"
                         kgroup_id=$(jq --arg kgroup_name $kgroup_name -r '.[] | select(.name == $kgroup_name) | .id' keycloak-groups.json)
                         #echo $kgroup_id
                         kuser_id=$(jq --arg kuser_name $kuser_name -r '.[] | select(.username == $kuser_name) | .id' keycloak-users.json)
                         #echo $kuser_id
                         #jq 'length' keycloak-groups.json
                         #jq 'length' keycloak-users.json
                         echo -e "${BLUE_BOLD}Adding User $kuser_name to Group $kgroup_name...${RESET}"
                         ###
                         #  ADD USER TO GROUP
                         ###
                         RESP_CODE=$(curl -X PUT -s -k \
                              --dump-header keycloak-api-header \
                              -H 'Accept: application/json' \
                              -H "Authorization: Bearer $TKN" \
                              --output keycloak-response-data.json \
                              --write-out '%{response_code}' \
                              $KEYCLOAK_URL/admin/realms/cloudpak/users/$kuser_id/groups/$kgroup_id)
                         #RESP_CODE='204'
                         if [[ "${RESP_CODE}" != "204" ]]
                         then
                              echo -e "${RED_BOLD}There is a problem adding User $kuser_name to Group $kgroup_name. Response code ${RESP_CODE}${RESET}"
                              echo -e "${RED_BOLD}Check Keycloak is up and running and properly configured.${RESET}"
                              exit 1
                         fi
                         echo -e "${BLUE_BOLD}Getting CP4I Admin Client UUID...${RESET}"
                         CLIENT_NAME=$(oc get IntegrationKeycloakClient -n ibm-common-services --no-headers | awk '{print $1}')
                         CLIENT_UUID=$(oc get IntegrationKeycloakClient $CLIENT_NAME -n ibm-common-services -o jsonpath='{.spec.client.id}')
                         #echo $CLIENT_UUID
                         echo -e "${BLUE_BOLD}Getting Roles information...${RESET}"
                         ###
                         #  GET ROLES
                         ###
                         RESP_CODE=$(curl -X GET -s -k \
                              --dump-header keycloak-api-header \
                              -H 'Accept: application/json' \
                              -H "Authorization: Bearer $TKN" \
                              --output keycloak-cp4i-roles.json \
                              --write-out '%{response_code}\n' \
                              $KEYCLOAK_URL/admin/realms/cloudpak/clients/$CLIENT_UUID/roles)
                         if [[ "${RESP_CODE}" != "200" ]]
                         then
                              echo -e "${RED_BOLD}There is a problem getting CP4I Roles information. Response code ${RESP_CODE}${RESET}"
                              echo -e "${RED_BOLD}Check Keycloak is up and running and properly configured.${RESET}"
                              exit 1
                         fi
                         cp4i_role_name='admin'
                         echo -e "${BLUE_BOLD}Getting id for role $cp4i_role_name...${RESET}"
                         cp4i_role_id=$(jq --arg role_name $cp4i_role_name -r '.[] | select(.name == $role_name) | .id' keycloak-cp4i-roles.json)
                         #echo $cp4i_role_id
                         echo -e "${BLUE_BOLD}Preparing config json file...${RESET}"    
                         jq -n \
                         --arg role_id $cp4i_role_id \
                         --arg role_name $cp4i_role_name \
                         '[{id: $role_id, name: $role_name}]' > keycloak-roles-config.json
                         echo -e "${BLUE_BOLD}Mapping Roles to Group $kgroup_name...${RESET}"
                         ###
                         #  MAPPING ROLES TO GROUP
                         ###                    
                         RESP_CODE=$(curl -X POST -s -k \
                              --dump-header keycloak-api-header \
                              -H 'Accept: application/json' \
                              -H 'Content-Type: application/json' \
                              -H "Authorization: Bearer $TKN" \
                              --data @keycloak-roles-config.json \
                              --output keycloak-response-data.json \
                              --write-out '%{response_code}' \
                              $KEYCLOAK_URL/admin/realms/cloudpak/groups/$kgroup_id/role-mappings/clients/$CLIENT_UUID)
                         #RESP_CODE='204'
                         if [[ "${RESP_CODE}" != "204" ]]
                         then
                              echo -e "${RED_BOLD}There is a problem mapping roles for group $kgroup_name. Response code ${RESP_CODE}${RESET}"
                              echo -e "${RED_BOLD}Check Keycloak is up and running and properly configured.${RESET}"
                              exit 1
                         fi
                         kgroup_name='potusers'
                         kgroup_id=$(jq --arg kgroup_name $kgroup_name -r '.[] | select(.name == $kgroup_name) | .id' keycloak-groups.json)
                         #echo $kgroup_id
                         for i in $(seq $FROM_IND $TO_IND)
                         do
                              kuser_name="student$i"
                              kuser_id=$(jq --arg kuser_name $kuser_name -r '.[] | select(.username == $kuser_name) | .id' keycloak-users.json)
                              #echo $kuser_id
                              echo -e "${BLUE_BOLD}Adding User $kuser_name to Group $kgroup_name...${RESET}"
                              ###
                              #  ADD USER TO GROUP
                              ###
                              RESP_CODE=$(curl -X PUT -s -k \
                                   --dump-header keycloak-api-header \
                              -H 'Accept: application/json' \
                                   -H "Authorization: Bearer $TKN" \
                                   --output keycloak-response-data.json \
                                   --write-out '%{response_code}' \
                                   $KEYCLOAK_URL/admin/realms/cloudpak/users/$kuser_id/groups/$kgroup_id)
                              #RESP_CODE='204'
                              if [[ "${RESP_CODE}" != "204" ]]
                              then
                                   echo -e "${RED_BOLD}There is a problem adding User $kuser_name to Group $kgroup_name. Response code ${RESP_CODE}${RESET}"
                                   echo -e "${RED_BOLD}Check Keycloak is up and running and properly configured.${RESET}"
                                   exit 1
                              fi
                         done
                         cp4i_role_name='viewer'
                         echo -e "${BLUE_BOLD}Getting id for role $cp4i_role_name...${RESET}"
                         cp4i_role_id=$(jq --arg role_name $cp4i_role_name -r '.[] | select(.name == $role_name) | .id' keycloak-cp4i-roles.json)
                         #echo $cp4i_role_id
                         echo -e "${BLUE_BOLD}Preparing config json file...${RESET}"
                         jq -n \
                         --arg role_id $cp4i_role_id \
                         --arg role_name $cp4i_role_name \
                         '[{id: $role_id, name: $role_name}]' > keycloak-roles-config.json
                         cp4i_roles=("eventstreams-admin" "dashboard-admin" "dashboard-viewer" "designerauthoring-admin" "queuemanager-webuser")
                         #cp4i_roles=("assets-viewer")
                         for cp4i_role_name in "${cp4i_roles[@]}"
                         do
                              echo -e "${BLUE_BOLD}Getting id for role $cp4i_role_name...${RESET}"
                              cp4i_role_id=$(jq --arg role_name $cp4i_role_name -r '.[] | select(.name == $role_name) | .id' keycloak-cp4i-roles.json) 
                              #echo $cp4i_role_id
                              jq --arg role_id $cp4i_role_id \
                              --arg role_name $cp4i_role_name \
                              '. += [{id: $role_id, name: $role_name}]' keycloak-roles-config.json \
                              > temp-kroles-config.json && mv temp-kroles-config.json keycloak-roles-config.json
                         done
                         echo -e "${BLUE_BOLD}Mapping Roles to Group $kgroup_name...${RESET}"
                         ###
                         #  MAPPING ROLES TO GROUP
                         ###                    
                         RESP_CODE=$(curl -X POST -s -k \
                              --dump-header keycloak-api-header \
                              -H 'Accept: application/json' \
                              -H 'Content-Type: application/json' \
                              -H "Authorization: Bearer $TKN" \
                              --data @keycloak-roles-config.json \
                              --output keycloak-response-data.json \
                              --write-out '%{response_code}' \
                              $KEYCLOAK_URL/admin/realms/cloudpak/groups/$kgroup_id/role-mappings/clients/$CLIENT_UUID)
                         #RESP_CODE='204'
                         if [[ "${RESP_CODE}" != "204" ]]
                         then
                              echo -e "${RED_BOLD}There is a problem mapping roles for group $kgroup_name. Response code ${RESP_CODE}${RESET}"
                              echo -e "${RED_BOLD}Check Keycloak is up and running and properly configured.${RESET}"
                              exit 1
                         fi
                         echo -e "${BLUE_BOLD}Cleaning up temp files...${RESET}"
                         rm -f keycloak-api-header
                         rm -f keycloak-response-data.json
                         rm -f keycloak-ldap-user-federation.json
                         rm -f keycloak-group.json
                         rm -f keycloak-groups.json
                         rm -f keycloak-users.json
                         rm -f keycloak-cp4i-roles.json
                         rm -f keycloak-roles-config.json
                         echo -e "${YELLOW_BOLD}Keycloak has been configured.${RESET}"
                    fi
               else
                    echo -e "${RED_BOLD}Bind password is NOT available. Confirm you ran the OpenLdap installation script.${RESET}"
               fi
          fi
     fi
else
     echo -e "${RED_BOLD}Parameters are invalid.${RESET}"
fi