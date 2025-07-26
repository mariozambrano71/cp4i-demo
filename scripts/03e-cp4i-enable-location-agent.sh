#!/bin/sh
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
echo "CP4I_VER is set to" $CP4I_VER
if [ "$CP4I_VER" != "CD" ]; then echo "The CP4I version is not valid"; exit 1; fi;
read -p "Press <Enter> to execute script..."
PN_NAMESPACE='tools'
LOC_NAME='jgr-remote-cp4i'
echo "Checking Platform UI status..."
PN_STATUS=$(oc get platformnavigator cp4i-navigator -n ${PN_NAMESPACE} --ignore-not-found -o jsonpath='{.status.conditions[0].type}')
if [ ! -z "$PN_STATUS" ]
then
    if [ "$PN_STATUS" == "Ready" ]
    then
        if [ -f "artifacts/agent-config.json" ]; then
            echo "Create secret with Agent Config info..."
            SECRET_DATA_BASE64=$(base64 -i artifacts/agent-config.json | tr -d '\n')
            oc create secret generic $LOC_NAME-location-configuration -n $PN_NAMESPACE --from-literal=agent-config.json=$SECRET_DATA_BASE64
            echo "Preparing Location Agent manifest..."
            ( echo "cat <<EOF" ; cat templates/template-pn-location-agent.yaml ;) | \
                LOC_NAME=${LOC_NAME} \
                sh > pn-location-agent.yaml
            echo "Deploying Location Agent instance..."
            oc apply -f pn-location-agent.yaml -n ${PN_NAMESPACE}
            while ! oc wait --for=condition=Ready \
                LocationAgent/$LOC_NAME-location-agent -n \
                ${PN_NAMESPACE} 2>/dev/null; do sleep 30; done
            echo "Cleaning up temp files..."
            rm -f pn-location-agent.yaml
        else
            echo "File agent-config.json does NOT exist"
        fi
    else
        echo "PN is NOT ready. Current status is $PN_STATUS"
    fi
else
    echo "PN does NOT exists"
fi
