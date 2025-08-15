#!/bin/bash
# This script requires the oc command being installed in your environment
echo "Creating openldap project"
oc new-project openldap

echo "Installing openldap "
oc apply -f resources/80a-openldap-config.yaml

echo "Enabling OpenShift to use OpenLdap"
oc apply -f resources/80b-openldap-oauth-enable.yaml

echo "Finish"