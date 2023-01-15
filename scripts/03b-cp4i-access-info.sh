#!/bin/sh
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
CP4I_URL=$(oc get platformnavigator cp4i-navigator -n tools -o jsonpath='{range .status.endpoints[?(@.name=="navigator")]}{.uri}{end}')
CP4I_USER=$(oc get secret ibm-iam-bindinfo-platform-auth-idp-credentials -n tools -o jsonpath={.data.admin_username} | base64 -d)
CP4I_PWD=$(oc get secret ibm-iam-bindinfo-platform-auth-idp-credentials -n tools -o jsonpath={.data.admin_password} | base64 -d)
echo "CP4I Platform UI URL: " $CP4I_URL
echo "CP4I admin user: " $CP4I_USER
echo "CP4I admin password: " $CP4I_PWD