#!/bin/bash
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
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo -e "${RED_BOLD}oc could not be found{RESET}"; exit 1; fi;

echo -e "${YELLOW_BOLD}Keycloak Configuration...${RESET}"

###################
# INPUT VARIABLES #
###################
echo -e "${BLUE_BOLD}Getting Keycloak URL...${RESET}"
KEYCLOAK_URL="https://"$(oc get routes keycloak -n ibm-common-services --ignore-not-found -o jsonpath='{range .status.ingress[*]}{.routerName} {.host}{"\n"}{end}' | awk '$1=="default" {print $2}')"/"
#echo $KEYCLOAK_URL
if [[ "${KEYCLOAK_URL}" == "https:///" ]]
then
     echo -e "${RED_BOLD}Keycloak instance is not deployed. Check and try again.${RESET}"
else
     echo -e "${BLUE_BOLD}Getting Keycloak admin credentials...${RESET}"
     #KEYCLOAK_CLIENT_ID=$(oc get secret integration-admin-initial-temporary-credentials -n ibm-common-services -o jsonpath={.data.username} | base64 -d)
     KEYCLOAK_CLIENT_ID=$(oc get secret cs-keycloak-initial-admin -n ibm-common-services -o jsonpath={.data.username} | base64 -d)
     #KEYCLOAK_CLIENT_SECRET=$(oc get secret integration-admin-initial-temporary-credentials -n ibm-common-services -o jsonpath={.data.password} | base64 -d)
     KEYCLOAK_CLIENT_SECRET=$(oc get secret cs-keycloak-initial-admin -n ibm-common-services -o jsonpath={.data.password} | base64 -d)
     CLIENT_NAME=$(oc get IntegrationKeycloakClient -n ibm-common-services --no-headers | awk '{print $1}')
     CLIENT_UUID=$(oc get IntegrationKeycloakClient $CLIENT_NAME -n ibm-common-services -o jsonpath='{.spec.client.id}')
     #echo $CLIENT_UUID
     #echo $KEYCLOAK_URL
     #echo $KEYCLOAK_CLIENT_ID
     #echo $KEYCLOAK_CLIENT_SECRET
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
     if [[ "${RESP_CODE}" != "200" ]]
     then
          echo -e "${RED_BOLD}There is a problem getting Keycloak Token. Response code ${RESP_CODE}${RESET}"
          echo -e "${RED_BOLD}Check Keycloak is up and running and properly configured.${RESET}"
     else
          TKN=$(jq -r '.access_token' keycloak-response-data.json)
          echo $TKN
          exit
          echo "Invoking Keycloak Admin API"
          ###
          #  CREATE LDAP IDENTITY PROVIDER - READY
          ###
          #curl -X POST -s -k \
          #     --dump-header keycloak-api-header \
          #     -H 'Accept: application/json' \
          #     -H 'Content-Type: application/json' \
          #     -H "Authorization: Bearer $TKN" \
          #     --data @openldap.json \
          #     --output keycloak-response-data.json \
          #     --write-out '%{response_code}\n' \
          #     $KEYCLOAK_URL/admin/realms/cloudpak/components

          ###
          #  GET USERS - READY
          ###
          #curl -X GET -s -k \
          #     --dump-header keycloak-api-header \
          #     -H 'Accept: application/json' \
          #     -H "Authorization: Bearer $TKN" \
          #     --output keycloak-response-data.json \
          #     --write-out '%{response_code}\n' \
          #     $KEYCLOAK_URL/admin/realms/cloudpak/users

          # jq -r '.[] | select(.username == "integration-admin") | .id' keycloak-users.json

          ###
          #  CREATE GROUP - READY
          ###
          #GROUP_NAME='potusers'
          #( echo "cat <<EOF" ; cat templates/template-keycloak-group.json ;) | \
          #GROUP_NAME=${GROUP_NAME} \
          #sh > keycloak-group.json
          #curl -X POST -s -k \
          #     --dump-header keycloak-api-header \
          #     -H 'Accept: application/json' \
          #     -H 'Content-Type: application/json' \
          #     -H "Authorization: Bearer $TKN" \
          #     --data @keycloak-group.json \
          #     --output keycloak-response-data.json \
          #     --write-out '%{response_code}' \
          #     $KEYCLOAK_URL/admin/realms/cloudpak/groups

          ###
          #  GET GROUPS - READY
          ###
          #curl -X GET -s -k \
          #     --dump-header keycloak-api-header \
          #     -H 'Accept: application/json' \
          #     -H "Authorization: Bearer $TKN" \
          #     --output keycloak-response-data.json \
          #     --write-out '%{response_code}\n' \
          #     $KEYCLOAK_URL/admin/realms/cloudpak/groups

          # jq -r '.[] | select(.name == "potadmins") | .id' keycloak-groups.json

          ###
          #  ADD USER TO GROUP - READY
          ###
          #GROUP_NAME='potusers'
          #curl -X PUT -s -k \
          #     --dump-header keycloak-api-header \
          #     -H 'Accept: application/json' \
          #     -H "Authorization: Bearer $TKN" \
          #     --output keycloak-response-data.json \
          #     --write-out '%{response_code}' \
          #     $KEYCLOAK_URL/admin/realms/cloudpak/users/3948e3d9-da5c-4ec9-9fff-f1fb86fc1221/groups/9b16092e-f872-44c3-a475-b2a3864a632a

          ###
          #  GET ROLES - READY
          ###
          #curl -X GET -s -k \
          #     --dump-header keycloak-api-header \
          #     -H 'Accept: application/json' \
          #     -H "Authorization: Bearer $TKN" \
          #     --output keycloak-response-data.json \
          #     --write-out '%{response_code}\n' \
          #     $KEYCLOAK_URL/admin/realms/cloudpak/clients/$CLIENT_UUID/roles

          # jq -r '.[] | select(.name == "admin") | .id' keycloak-roles.json
          # jq -n '[ { "id": "my-id", "name": "my-name" } ]' > users.json
          #ROLE_ID='1234567890'
          #ROLE_NAME='test'
          #jq -n \
          #  --arg role_id "$ROLE_ID" \
          #  --arg role_name "$ROLE_NAME" \
          #  '[{id: $role_id, name: $role_name}]' > config.json
          #jq --arg role_id "$ROLE_ID" \
          #  --arg role_name "$ROLE_NAME" \
          #  '. += [{id: $role_id, name: $role_name}]' config.json \
          #  > temp.json && mv temp.json config.json

          curl -X POST -s -k \
               --dump-header keycloak-api-header \
               -H 'Accept: application/json' \
               -H 'Content-Type: application/json' \
               -H "Authorization: Bearer $TKN" \
               --data @config.json \
               --output keycloak-response-data.json \
               --write-out '%{response_code}' \
               $KEYCLOAK_URL/admin/realms/cloudpak/groups/e633b61a-146d-4173-9495-e3226dee9e14/role-mappings/clients/$CLIENT_UUID

          exit
          cat keycloak-api-header;echo
          yq keycloak-response-data.json
          echo "Cleaning up temp files..."
          rm -f keycloak-api-header
          rm -f keycloak-response-data.json
          rm -f keycloak-group.json
          echo "Keycloak has been configured."
     fi
fi