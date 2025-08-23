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
if [ -z "$ENT_KEY" ]; then echo -e "${RED_BOLD}ENT_KEY not set, it must be provided on the command line.${RESET}"; exit 1; fi;
echo -e "${YELLOW_BOLD}ENT_KEY is set to $ENT_KEY${RESET}"
echo -n -e "${MAGENTA_BOLD}"
read -p "Press <Enter> to execute script..."
echo -n -e "${RESET}"
if [[ ! -z "$FROM_IND" ]] && [[ ! -z "$TO_IND" ]]
then
    if [[ "$FROM_IND" -ge "$MIN_IND" && "$FROM_IND" -le "$MAX_IND" && "$TO_IND" -ge "$MIN_IND" && "$TO_IND" -le "$MAX_IND" && "$TO_IND" -ge "$FROM_IND" ]]
    then
        echo -e "${BLUE_BOLD}Granting access to openshift for admins${RESET}"
        oc adm policy add-cluster-role-to-user cluster-admin proctor

        echo -e "${BLUE_BOLD}Granting access to openshift for students${RESET}"
        USER_NAME="cp"
        DOCKER_SERVER="cp.icr.io"
        for i in $(seq $FROM_IND $TO_IND)
        do
            NS="student$i"
            echo -e "${BLUE_BOLD}Creating namespace/project for $NS${RESET}"
            oc new-project $NS > /dev/null 2>&1

            echo -e "${BLUE_BOLD}Granting full access to $NS's namespace and view access to all other namespaces${RESET}"

cat << EOF | oc apply -f -
kind: RoleBinding
apiVersion: rbac.authorization.k8s.io/v1
metadata:
  name: '$NS:admin'
  namespace: $NS
subjects:
  - kind: User
    apiGroup: rbac.authorization.k8s.io
    name: $NS
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: admin
EOF

      echo -e "${BLUE_BOLD}Granting view access for student$i to all other namespaces in the cluster${RESET}"
cat << EOF | oc apply -f -
kind: ClusterRoleBinding
apiVersion: rbac.authorization.k8s.io/v1
metadata:
  name: '$NS:view'
subjects:
  - kind: User
    apiGroup: rbac.authorization.k8s.io
    name: $NS
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-reader
EOF

            echo -e "${BLUE_BOLD}Creating ibm-entitlement-key in namespace $NS${RESET}"  
            oc create secret docker-registry ibm-entitlement-key \
                --docker-username=$USER_NAME \
                --docker-password=$ENT_KEY \
                --docker-server=$DOCKER_SERVER \
                --namespace=$NS

        done
        echo -e "${GREEN_BOLD}Done!${RESET}"
    else
        echo -e "${RED_BOLD}Parameters are invalid.${RESET}"
    fi
else
    echo -e "${RED_BOLD}Parameters are required.${RESET}"
fi