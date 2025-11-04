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
# INPUT ARGUMENTS
MIN_IND="1"
MAX_IND="20"
FROM_IND=$1
TO_IND=$2
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo -e "${RED_BOLD}oc could not be found${RESET}"; exit 1; fi;
if [ -z "$OCP_TYPE" ]; then echo -e "${RED_BOLD}OCP_TYPE not set, it must be provided on the command line${RESET}"; exit 1; fi;
echo -e "${YELLOW_BOLD}OCP_TYPE is set to $OCP_TYPE${RESET}"
echo -n -e "${MAGENTA_BOLD}"
read -p "Press <Enter> to execute script..."
echo -n -e "${RESET}" 
if [[ ! -z "$FROM_IND" ]] && [[ ! -z "$TO_IND" ]]
then
    if [[ "$FROM_IND" -ge "$MIN_IND" && "$FROM_IND" -le "$MAX_IND" && "$TO_IND" -ge "$MIN_IND" && "$TO_IND" -le "$MAX_IND" && "$TO_IND" -ge "$FROM_IND" ]]
    then
        echo -e "${BLUE_BOLD}Setting Storage Class...${RESET}"
        case "$OCP_TYPE" in
            "ODF")
                OCP_BLOCK_STORAGE='ocs-storagecluster-ceph-rbd'
                ;;
            "ROKS")
                OCP_BLOCK_STORAGE='ibmc-block-gold'
                ;;
            "TZEXT")
                OCP_BLOCK_STORAGE='ocs-external-storagecluster-ceph-rbd'
                ;;    
        *)
            echo -e "${RED_BOLD}Incorrect Storage Class Type. Check Environment Variable OCP_TYPE.${RESET}"
            exit 1
            ;;
        esac

        echo -e "${BLUE_BOLD}Generating Passwords for OpenLdap users...${RESET}"
        if [ "$MSYSTEM" != "MINGW64" ]
        then
            MASTER_PASSWORD=$(uuidgen | tr '[:upper:]' '[:lower:]' | tr -d '-')
            ADMIN_PASSWORD=$(uuidgen | tr '[:upper:]' '[:lower:]' | tr -d '-')
            USER_PASSWORD=$(uuidgen | tr '[:upper:]' '[:lower:]' | tr -d '-')
            STUDENT_PASSWORD=$(uuidgen | tr '[:upper:]' '[:lower:]' | tr -d '-')
        else
            # Windows git bash doesn't have uuidgen in some cases
            MASTER_PASSWORD=$(powershell -Command '[guid]::NewGuid().ToString()' | tr '[:upper:]' '[:lower:]' | tr -d '-');
            ADMIN_PASSWORD=$(powershell -Command '[guid]::NewGuid().ToString()' | tr '[:upper:]' '[:lower:]' | tr -d '-');
            USER_PASSWORD=$(powershell -Command '[guid]::NewGuid().ToString()' | tr '[:upper:]' '[:lower:]' | tr -d '-');
            STUDENT_PASSWORD=$(powershell -Command '[guid]::NewGuid().ToString()' | tr '[:upper:]' '[:lower:]' | tr -d '-');
        fi

        echo -e "${BLUE_BOLD}Creating namespace for OpenLdap ...${RESET}"
        if [[ -z "$(oc projects -q | awk '$1=="openldap" {print $1}')" ]]; then
            oc new-project openldap > /dev/null 2>&1
        else
            echo -e "${RED_BOLD}Namespace openldap already exists${RESET}"
        fi 

        echo -e "${BLUE_BOLD}Preparing OpenLdap Seed Configuration file...${RESET}"
        ( echo "cat <<EOF" ; cat templates/template-openldap-seed-base-config.txt ;) | \
            MASTER_PASSWORD=${MASTER_PASSWORD} \
            ADMIN_PASSWORD=${ADMIN_PASSWORD} \
            USER_PASSWORD=${USER_PASSWORD} \
            sh > openldap-seed-configuration.txt
        for i in $(seq $FROM_IND $TO_IND)
        do
            STUDENT_NAME="student$i"
            ( echo "cat <<EOF" ; cat templates/template-openldap-seed-student.txt ;) | \
                STUDENT_NAME=${STUDENT_NAME} \
                STUDENT_PASSWORD=${STUDENT_PASSWORD} \
                sh > openldap-seed-student.txt
            cat openldap-seed-student.txt >> openldap-seed-configuration.txt
        done
        cat resources/80a-openldap-seed-admin-group.txt >> openldap-seed-configuration.txt
        cat resources/80b-openldap-seed-student-group.txt >> openldap-seed-configuration.txt
        for i in $(seq $FROM_IND $TO_IND)
        do
            echo "uniquemember: uid=student$i,ou=People,dc=ibm,dc=com" >> openldap-seed-configuration.txt
        done

        echo -e "${BLUE_BOLD}Creating ConfigMap with seed configuration...${RESET}"
        oc create configmap openldap-seedusers -n openldap --from-file=seedusers.ldif=openldap-seed-configuration.txt

        echo -e "${BLUE_BOLD}Preparing OpenLdap Configurations manifests...${RESET}"
        ( echo "cat <<EOF" ; cat templates/template-openldap-configurations.yaml ;) | \
            OCP_BLOCK_STORAGE=${OCP_BLOCK_STORAGE} \
            MASTER_PASSWORD=${MASTER_PASSWORD} \
            sh > openldap-configurations.yaml

        echo -e "${BLUE_BOLD}Installing OpenLdap...${RESET}"
        oc apply -f openldap-configurations.yaml

        echo -e "${BLUE_BOLD}Generating encoded Bind Passwords ...${RESET}"
        BIND_PASSWORD=$(printf "%s" "$MASTER_PASSWORD" | base64)

        echo -e "${BLUE_BOLD}Preparing OAuth Configuration manifests...${RESET}"
        ( echo "cat <<EOF" ; cat templates/template-openldap-secret.yaml ;) | \
        BIND_PASSWORD=${BIND_PASSWORD} \
        sh > openldap-secret.yaml

        echo -e "${BLUE_BOLD}Create secret with OpenLdap Bind Password...${RESET}."
        oc apply -f openldap-secret.yaml

        echo -e "${BLUE_BOLD}Enabling OpenLdap in OpenShift...${RESET}."
        oc patch oauth cluster --type="json" --patch-file resources/20a-openldap-oauth-patch.json
        ### Alternate method for OCP-V
        #oc get oauth cluster -o json > oauth.json
        #jq '.spec.identityProviders += [{
        #    "ldap": {
        #        "attributes": {
        #        "email": ["mail"],
        #        "id": ["dn"],
        #        "name": ["cn"],
        #        "preferredUsername": ["uid"]
        #        },
        #        "bindDN": "cn=admin,dc=ibm,dc=com",
        #        "bindPassword": { "name": "openldap-secret" },
        #        "insecure": true,
        #        "url": "ldap://openldap.openldap.svc:389/ou=People,dc=ibm,dc=com?uid"
        #    },
        #    "mappingMethod": "claim",
        #    "name": "Enterprise LAP",
        #    "type": "LDAP"
        #    }]' oauth.json > oauth-modified.json
        #jq -f resources/20a-openldap-oauth-replace.jq oauth.json > oauth-modified.json
        #oc replace -f oauth-modified.json
        #rm -f oauth.json
        #rm -f oauth-modified.json

        echo -e "${BLUE_BOLD}Cleaning up temp files..${RESET}."
        rm -f openldap-seed-student.txt
        rm -f openldap-seed-configuration.txt
        rm -f openldap-configurations.yaml
        rm -f openldap-secret.yaml

        echo -n "${MASTER_PASSWORD}" > artifacts/temp_master_pwd.txt
        echo -e "${YELLOW_BOLD}Password for Proctor is: ${MASTER_PASSWORD}${RESET}"
        echo -e "${YELLOW_BOLD}Password for PoT Admin is: ${ADMIN_PASSWORD}${RESET}"
        echo -e "${YELLOW_BOLD}Password for PoT User is: ${USER_PASSWORD}${RESET}"
        echo -e "${YELLOW_BOLD}Password for Students is: ${STUDENT_PASSWORD}${RESET}"

        echo -n -e "${MAGENTA_BOLD}"
        read -p "Write down the passwords and then press <Enter> to finish..."
        echo -n -e "${RESET}" 

        echo -e "${GREEN_BOLD}Done! Check progress...${RESET}"
    else
        echo -e "${RED_BOLD}Parameters are invalid.${RESET}"
    fi
else
    echo -e "${RED_BOLD}Parameters are required.${RESET}"
fi