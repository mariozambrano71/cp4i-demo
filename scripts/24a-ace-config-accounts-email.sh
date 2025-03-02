#!/bin/sh
if [ -z "$SF_USER" ]; then echo "SF_USER not set, it must be provided on the command line."; exit 1; fi;
if [ -z "$SF_PWD" ]; then echo "SF_PWD not set, it must be provided on the command line."; exit 1; fi;
if [ -z "$SF_CLIENT_ID" ]; then echo "SF_CLIENT_ID not set, it must be provided on the command line."; exit 1; fi;
if [ -z "$SF_CLIENT_SECRET" ]; then echo "SF_CLIENT_SECRET not set, it must be provided on the command line."; exit 1; fi;
if [ -z "$SF_LOGIN_URL" ]; then echo "SF_LOGIN_URL not set, it must be provided on the command line."; exit 1; fi;
echo "SF_USER is set to" $SF_USER
echo "SF_PWD is set to" $SF_PWD
echo "SF_CLIENT_ID is set to" $SF_CLIENT_ID
echo "SF_CLIENT_SECRET is set to" $SF_CLIENT_SECRET
echo "SF_LOGIN_URL is set to" $SF_LOGIN_URL
read -p "Press <Enter> to execute script..."
echo "Building Account Configuration for MailPit"
###################
# INPUT VARIABLES #
###################
ACCOUNT_NAME="JGRMailPitAcct"
MAILPIT_USER="admin@cp4i.demo.net"
MAILPIT_URL="mailpit-smtp.mailpit.svc.cluster.local:1025"
CONFIG_NAME="ace-email-designer-account"
CONFIG_TYPE="accounts"
CONFIG_NS="tools"
CONFIG_DESCRIPTION="Credentials to connect to MailPit from Designer Flow"
##########################
# PREPARE CONFIG CONTENT #
##########################
( echo "cat <<EOF" ; cat templates/template-ace-config-account-sf.yaml ;) | \
    ACCOUNT_NAME=${ACCOUNT_NAME} \
    MAILPIT_USER=${MAILPIT_USER} \
    MAILPIT_PWD=${MAILPIT_PWD} \
    MAILPIT_URL=${MAILPIT_URL} \
    sh > ace-config-account-email.yaml
CONFIG_DATA_BASE64=$(base64 -i ace-config-account-email.yaml | tr -d '\n')
########################
# CREATE CONFIGURATION #
########################
( echo "cat <<EOF" ; cat templates/template-ace-config-data.yaml ;) | \
    CONFIG_NAME=${CONFIG_NAME} \
    CONFIG_TYPE=${CONFIG_TYPE} \
    CONFIG_NS=${CONFIG_NS} \
    CONFIG_DESCRIPTION=${CONFIG_DESCRIPTION} \
    CONFIG_DATA_BASE64=${CONFIG_DATA_BASE64} \
    sh > ace-config-accounts-designer.yaml
echo "Creating ACE Configuration..."
oc apply -f ace-config-accounts-designer.yaml
oc -n tools label configuration ace-sf-designer-account assembly.integration.ibm.com/tools.jgr-demo=true
echo "Cleaning up temp files..."
rm -f ace-config-account-email.yaml
rm -f ace-config-accounts-designer.yaml
echo "Account Configuration for MailPit has been created."
