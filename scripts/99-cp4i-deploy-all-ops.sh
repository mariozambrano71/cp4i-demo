#!/bin/bash
# This script requires the oc command being installed in your environment 
# Before running the script you need to set two environment variables called "MAILTRAP_USER" and "MAILTRAP_PWD" with your maintrap info, using these command: 
#if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
#echo "CP4I_VER has been set to " $CP4I_VER
#read -p "Press <Enter> to execute script..."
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
timestamp=$(date +%Y-%m-%d_%H:%M:%S)
echo -e "${YELLOW_BOLD}$timestamp Starting script${RESET}"
echo -e "${BLUE_BOLD}Installing common services operator${RESET}"
oc apply -f subscriptions/${CP4I_VER}/00-common-service-subscription.yaml
echo -e "${BLUE_BOLD}Getting operator version...${RESET}"
SUB_NAME=''
while [ -z "$SUB_NAME" ]; do 
      sleep 3; SUB_NAME=$(oc get deployment/ibm-common-service-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
done
echo -e "${CYAN_BOLD}Operator: $SUB_NAME${RESET}"
echo -e "${MAGENTA_BOLD}Waiting for common services operator to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.phase}'=Succeeded \
      csv/$SUB_NAME 2>/dev/null 
do sleep 20; done
echo -e "${GREEN_BOLD}Common services operator is ready${RESET}"
echo -e "${BLUE_BOLD}Installing platform navigator operator${RESET}"
oc apply -f subscriptions/${CP4I_VER}/01-platform-navigator-subscription.yaml
echo -e "${BLUE_BOLD}Getting operator version...${RESET}"
SUB_NAME=''
while [ -z "$SUB_NAME" ]; do 
      sleep 3; SUB_NAME=$(oc get deployment ibm-integration-platform-navigator-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
done
echo -e "${CYAN_BOLD}Operator: $SUB_NAME${RESET}"
echo -e "${MAGENTA_BOLD}Waiting for platform navigator operator to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.phase}'=Succeeded \
      csv/$SUB_NAME 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Platform navigator operator is ready${RESET}"
echo -e "${BLUE_BOLD}Installing asset repository operator${RESET}"
oc apply -f subscriptions/${CP4I_VER}/02-asset-repo-subscription.yaml
echo -e "${BLUE_BOLD}Getting operator version...${RESET}"
SUB_NAME=''
while [ -z "$SUB_NAME" ]; do 
      sleep 3; SUB_NAME=$(oc get deployment ibm-integration-asset-repository-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
done
echo -e "${CYAN_BOLD}Operator: $SUB_NAME${RESET}"
echo -e "${MAGENTA_BOLD}Waiting for asset repository operator to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.phase}'=Succeeded \
      csv/$SUB_NAME 2>/dev/null
do sleep 20; done            
echo -e "${GREEN_BOLD}Asset repository operator is ready${RESET}"
echo -e "${BLUE_BOLD}Installing datapower operator${RESET}"
oc apply -f subscriptions/${CP4I_VER}/03-datapower-subscription.yaml
echo -e "${BLUE_BOLD}Getting operator version...${RESET}"
SUB_NAME=''
while [ -z "$SUB_NAME" ]; do 
      sleep 3; SUB_NAME=$(oc get deployment datapower-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
done
echo -e "${CYAN_BOLD}Operator: $SUB_NAME${RESET}"
echo -e "${MAGENTA_BOLD}Waiting for datapower operator to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.phase}'=Succeeded \
      csv/$SUB_NAME 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Datapower operator is ready${RESET}"
echo -e "${BLUE_BOLD}Installing apic operator${RESET}"
oc apply -f subscriptions/${CP4I_VER}/04-api-connect-subscription.yaml
echo -e "${BLUE_BOLD}Getting operator version...${RESET}"
SUB_NAME=''
while [ -z "$SUB_NAME" ]; do 
      sleep 3; SUB_NAME=$(oc get deployment ibm-apiconnect -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
done
echo -e "${CYAN_BOLD}Operator: $SUB_NAME${RESET}"
echo -e "${MAGENTA_BOLD}Waiting for apic operator to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.phase}'=Succeeded \
      csv/$SUB_NAME 2>/dev/null
do sleep 30; done
echo -e "${GREEN_BOLD}APIC operator is ready${RESET}"
echo -e "${BLUE_BOLD}Installing event streams operator${RESET}"
oc apply -f subscriptions/${CP4I_VER}/05-event-streams-subscription.yaml
echo -e "${BLUE_BOLD}Getting operator version...${RESET}"
SUB_NAME=''
while [ -z "$SUB_NAME" ]; do 
      sleep 3; SUB_NAME=$(oc get deployment eventstreams-cluster-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
done
echo -e "${CYAN_BOLD}Operator: $SUB_NAME${RESET}"
echo -e "${MAGENTA_BOLD}Waiting for event streams operator to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.phase}'=Succeeded \
      csv/$SUB_NAME 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Event Streams operator is ready${RESET}"
echo -e "${BLUE_BOLD}Installing event endpoint managenent operator${RESET}"
oc apply -f subscriptions/${CP4I_VER}/09-eem-subscription.yaml
echo -e "${BLUE_BOLD}Getting operator version...${RESET}"
SUB_NAME=''
while [ -z "$SUB_NAME" ]; do 
      sleep 3; SUB_NAME=$(oc get deployment ibm-eem-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
done
echo -e "${CYAN_BOLD}Operator: $SUB_NAME${RESET}"
echo -e "${MAGENTA_BOLD}Waiting for event endpoint management operator to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.phase}'=Succeeded \
      csv/$SUB_NAME 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Event endpoint management operator is ready${RESET}"
echo -e "${BLUE_BOLD}Installing mq operator${RESET}"
oc apply -f subscriptions/${CP4I_VER}/06-mq-subscription.yaml
echo -e "${BLUE_BOLD}Getting operator version...${RESET}"
SUB_NAME=''
while [ -z "$SUB_NAME" ]; do 
      sleep 3; SUB_NAME=$(oc get deployment ibm-mq-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
done
echo -e "${CYAN_BOLD}Operator: $SUB_NAME${RESET}"
echo -e "${MAGENTA_BOLD}Waiting for mq operator to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.phase}'=Succeeded \
      csv/$SUB_NAME 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}MQ operator is ready${RESET}"
echo -e "${BLUE_BOLD}Installing app connect operator${RESET}"
oc apply -f subscriptions/${CP4I_VER}/07-app-connect-subscription.yaml 
echo -e "${BLUE_BOLD}Getting operator version...${RESET}"
SUB_NAME=''
while [ -z "$SUB_NAME" ]; do 
      sleep 3; SUB_NAME=$(oc get deployment ibm-appconnect-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
done
echo -e "${CYAN_BOLD}Operator: $SUB_NAME${RESET}"
echo -e "${MAGENTA_BOLD}Waiting for app connect operator to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.phase}'=Succeeded \
      csv/$SUB_NAME 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}App connect operator is ready${RESET}"
echo -e "${BLUE_BOLD}Installing flink operator${RESET}"
oc apply -f subscriptions/${CP4I_VER}/10-ea-flink-subscription.yaml
echo -e "${BLUE_BOLD}Getting operator version...${RESET}"
SUB_NAME=''
while [ -z "$SUB_NAME" ]; do 
      sleep 3; SUB_NAME=$(oc get deployment flink-kubernetes-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
done
echo -e "${CYAN_BOLD}Operator: $SUB_NAME${RESET}"
echo -e "${MAGENTA_BOLD}Waiting for flink operator to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.phase}'=Succeeded \
      csv/$SUB_NAME 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Flink operator is ready${RESET}"
echo -e "${BLUE_BOLD}Installing event processing operator${RESET}"
oc apply -f subscriptions/${CP4I_VER}/11-event-processing-subscription.yaml
echo -e "${BLUE_BOLD}Getting operator version...${RESET}"
SUB_NAME=''
while [ -z "$SUB_NAME" ]; do 
      sleep 3; SUB_NAME=$(oc get deployment ibm-ep-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
done
echo -e "${CYAN_BOLD}Operator: $SUB_NAME${RESET}"
echo -e "${MAGENTA_BOLD}Waiting for event processing operator to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.phase}'=Succeeded \
      csv/$SUB_NAME 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Event processing operator is ready${RESET}"
#echo "Done!"
timestamp=$(date +%Y-%m-%d_%H:%M:%S)
echo -e "${YELLOW_BOLD}$timestamp Script completed${RESET}"