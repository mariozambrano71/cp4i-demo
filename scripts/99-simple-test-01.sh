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
#echo -n -e "${MAGENTA_BOLD}"
#read -p "Press <Enter> to execute script..."
#echo -n -e "${RESET}" 
#scripts/99-simple-test-02.sh
FROM_IND=$1
TO_IND=$2
MASTER_PASSWORD='1234567890'
ADMIN_PASSWORD='6789012345'
USER_PASSWORD='0987654321'
( echo "cat <<EOF" ; cat templates/template-openldap-seed-base-config.txt ;) | \
    MASTER_PASSWORD=${MASTER_PASSWORD} \
    ADMIN_PASSWORD=${ADMIN_PASSWORD} \
    USER_PASSWORD=${USER_PASSWORD} \
    sh > openldap-seed-configuration.txt

STUDENT_PASSWORD='abcdefghij'
for i in $(seq $FROM_IND $TO_IND)
do
    STUDENT_NAME=="student$i"
    ( echo "cat <<EOF" ; cat templates/template-openldap-seed-student.txt ;) | \
        STUDENT_NAME=${STUDENT_NAME} \
        STUDENT_PASSWORD=${USER_PASSWORD} \
        sh > openldap-seed-student.txt
    cat openldap-seed-student.txt >> openldap-seed-configuration.txt
done

cat templates/template-openldap-seed-admin-group.txt >> openldap-seed-configuration.txt

cat templates/template-openldap-seed-student-group.txt >> openldap-seed-configuration.txt

for i in $(seq $FROM_IND $TO_IND)
do
    echo "uniquemember: uid=student$i,ou=People,dc=ibm,dc=com" >> openldap-seed-configuration.txt
done

oc create configmap openldap-seedusers -n tools --from-file=seedusers.ldif=openldap-seed-configuration.txt

rm -f openldap-seed-student.txt
rm -f openldap-seed-configuration.txt