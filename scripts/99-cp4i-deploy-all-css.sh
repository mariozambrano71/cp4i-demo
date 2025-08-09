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
echo -e "${BLUE_BOLD}Enabling common services catalog source${RESET}"
oc apply -f catalog-sources/${CP4I_VER}/02-common-services-catalog-source.yaml
echo -e "${MAGENTA_BOLD}Waiting for common services catalog source to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.connectionState.lastObservedState}'=READY \
      catalogsources/opencloud-operators -n openshift-marketplace 2>/dev/null 
do sleep 20; done
echo -e "${GREEN_BOLD}Common services catalog source is ready${RESET}"
echo -e "${BLUE_BOLD}Enabling platform navigator catalog source${RESET}"
oc apply -f catalog-sources/${CP4I_VER}/03-platform-navigator-catalog-source.yaml
echo -e "${MAGENTA_BOLD}Waiting for platform navigator catalog source to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.connectionState.lastObservedState}'=READY \
      catalogsources/ibm-integration-platform-navigator-catalog -n openshift-marketplace 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Platform navigator catalog source is ready${RESET}"
echo -e "${BLUE_BOLD}Enabling asset reposiroty catalog source${RESET}"
oc apply -f catalog-sources/${CP4I_VER}/04-asset-repo-catalog-source.yaml
echo -e "${MAGENTA_BOLD}Waiting for asset repository catalog source to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.connectionState.lastObservedState}'=READY \
      catalogsources/ibm-integration-asset-repository-catalog -n openshift-marketplace 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Asset repository catalog source is ready${RESET}"
echo -e "${BLUE_BOLD}Enabling datapower catalog source${RESET}"
oc apply -f catalog-sources/${CP4I_VER}/05-datapower-catalog-source.yaml
echo -e "${MAGENTA_BOLD}Waiting for datapower catalog source to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.connectionState.lastObservedState}'=READY \
      catalogsources/ibm-datapower-operator-catalog -n openshift-marketplace 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Datapower catalog source is ready${RESET}"
echo -e "${BLUE_BOLD}Enabling apic catalog source${RESET}"
oc apply -f catalog-sources/${CP4I_VER}/07-api-connect-catalog-source.yaml
echo -e "${MAGENTA_BOLD}Waiting for apic catalog source to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.connectionState.lastObservedState}'=READY \
      catalogsources/ibm-apiconnect-catalog -n openshift-marketplace 2>/dev/null 
do sleep 20; done
echo -e "${GREEN_BOLD}APIC catalog source is ready${RESET}"
echo -e "${BLUE_BOLD}Enabling event streams catalog source${RESET}"
oc apply -f catalog-sources/${CP4I_VER}/08-event-streams-catalog-source.yaml
echo -e "${MAGENTA_BOLD}Waiting for event streams catalog source to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.connectionState.lastObservedState}'=READY \
      catalogsources/ibm-eventstreams-catalog -n openshift-marketplace 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Event streams catalog source is ready${RESET}"
echo -e "${BLUE_BOLD}Enabling event endpoint management catalog source${RESET}"
oc apply -f catalog-sources/${CP4I_VER}/13-eem-catalog-source.yaml
echo -e "${MAGENTA_BOLD}Waiting for event endpoint management catalog source to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.connectionState.lastObservedState}'=READY \
      catalogsources/ibm-eventendpointmanagement-catalog -n openshift-marketplace 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Event endpoint management catalog source is ready${RESET}"
echo -e "${BLUE_BOLD}Enabling mq catalog source"
oc apply -f catalog-sources/${CP4I_VER}/09-mq-catalog-source.yaml
echo -e "${MAGENTA_BOLD}Waiting for mq catalog source to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.connectionState.lastObservedState}'=READY \
      catalogsources/ibmmq-operator-catalogsource -n openshift-marketplace 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}MQ catalog source is ready${RESET}"
echo -e "${BLUE_BOLD}Enabling app connect catalog source${RESET}"
oc apply -f catalog-sources/${CP4I_VER}/10-app-connect-catalog-source.yaml
echo -e "${MAGENTA_BOLD}Waiting for app connect catalog source to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.connectionState.lastObservedState}'=READY \
      catalogsources/appconnect-operator-catalogsource -n openshift-marketplace 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}App connect catalog source is ready${RESET}"
echo -e "${BLUE_BOLD}Enabling flink catalog source${RESET}"
oc apply -f catalog-sources/${CP4I_VER}/14-ea-flink-catalog-source.yaml
echo -e "${MAGENTA_BOLD}Waiting for flink catalog source to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.connectionState.lastObservedState}'=READY \
      catalogsources/ibm-eventautomation-flink-catalog -n openshift-marketplace 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Flink catalog source is ready${RESET}"
echo -e "${BLUE_BOLD}Enabling event processing catalog source${RESET}"
oc apply -f catalog-sources/${CP4I_VER}/15-event-processing-catalog-source.yaml
echo -e "${MAGENTA_BOLD}Waiting for event processing catalog source to be ready...${RESET}"
while ! oc wait --for=jsonpath='{.status.connectionState.lastObservedState}'=READY \
      catalogsources/ibm-eventprocessing-catalog -n openshift-marketplace 2>/dev/null
do sleep 20; done
echo -e "${GREEN_BOLD}Event processing catalog source is ready${RESET}"
#echo "Done!"
timestamp=$(date +%Y-%m-%d_%H:%M:%S)
echo -e "${YELLOW_BOLD}$timestamp Script completed${RESET}"