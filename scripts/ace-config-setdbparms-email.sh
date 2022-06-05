#!/bin/sh
# Before running the script you need to set two environment variables called "MAILTRAP_USER" and "MAILTRAP_PWD" with your maintrap info, using these command: 
# "export MAILTRAP_USER=my-mailtrap-user"
# "export MAILTRAP_PWD=my-mailtrap-pwd"
echo "Building SetDBParms Configuration for eMail Server"
###################
# INPUT VARIABLES #
###################
CONFIG_NAME="ace-email-server-secid"
CONFIG_TYPE="setdbparms"
CONFIG_NS="tools"
CONFIG_DESCRIPTION="Credentials to connect to eMail Server MailTrap"
##########################
# PREPARE CONFIG CONTENT #
##########################
( echo "cat <<EOF" ; cat templates/template-ace-setdbparms-data-email.txt ;) | \
MAILTRAP_USER=${MAILTRAP_USER} \
MAILTRAP_PWD=${MAILTRAP_PWD} \
sh > ace-setdbparms-data-email.txt
CONFIG_DATA_BASE64=$(base64 ace-setdbparms-data-email.txt)
########################
# CREATE CONFIGURATION #
########################
( echo "cat <<EOF" ; cat templates/template-ace-config-data.yaml ;) | \
CONFIG_NAME=${CONFIG_NAME} \
CONFIG_TYPE=${CONFIG_TYPE} \
CONFIG_NS=${CONFIG_NS} \
CONFIG_DESCRIPTION=${CONFIG_DESCRIPTION} \
CONFIG_DATA_BASE64=${CONFIG_DATA_BASE64} \
sh > ace-config-setdbparms-email.yaml
echo "Creating ACE Configuration..."
oc apply -f ace-config-setdbparms-email.yaml
echo "Cleaning up temp files..."
rm -f ace-setdbparms-data-email.txt
rm -f ace-config-setdbparms-email.yaml
echo "SetDBParms Configuration for eMail Server has been created."