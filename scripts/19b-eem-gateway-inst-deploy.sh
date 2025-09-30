#!/bin/sh
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
echo "CP4I_VER is set to" $CP4I_VER
if [ "$CP4I_VER" != "16.1.0" ] && [ "$CP4I_VER" != "SC2" ] && [ "$CP4I_VER" != "16.1.1" ] && [ "$CP4I_VER" != "CD" ]; then echo "The CP4I version is not valid"; exit 1; fi;
read -p "Press <Enter> to execute script..."
###################
# INPUT VARIABLES #
###################
EEM_INST_NAME='eem-demo-mgr'
EEM_NAMESPACE='tools'
INST_NAME='eem-demo-gw'
EEM_GATEWAY_ROUTE=$(oc get route "${EEM_INST_NAME}-ibm-eem-gateway" -n $EEM_NAMESPACE --ignore-not-found -o jsonpath="{.spec.host}") 
if [[ ! -z "${EEM_GATEWAY_ROUTE}" ]]
then
    echo "Getting info from CSV..."
    SUB_NAME=$(oc get deployment ibm-eem-operator -n openshift-operators -o jsonpath='{.metadata.labels.olm\.owner}')
    #INST_VER=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "EventGateway")] | .[] | select(.metadata.name == "quick-start-gw") | .spec.version')
    INST_LIC=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "EventGateway")] | .[] | select(.metadata.name == "quick-start-gw") | .spec.license.license')
    ( echo "cat <<EOF" ; cat instances/${CP4I_VER}/20-eem-gateway-instance.yaml ;) | \
        INST_NAME=${INST_NAME} \
	    INST_LIC=${INST_LIC} \
        EEM_GATEWAY_ROUTE=${EEM_GATEWAY_ROUTE} \
        sh > temp-eem-gateway-instance.yaml
    oc apply -f temp-eem-gateway-instance.yaml -n ${EEM_NAMESPACE}
    rm -f temp-eem-gateway-instance.yaml
else
    echo "EEM Manager instance ${EEM_INST_NAME} is not deployed in namespace ${EEM_NAMESPACE}. Check and try again."
fi