#!/bin/sh
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
echo "CP4I_VER is set to" $CP4I_VER
if [ "$CP4I_VER" != "16.1.0" ] && [ "$CP4I_VER" != "SC2" ] && [ "$CP4I_VER" != "16.1.1" ] && [ "$CP4I_VER" != "CD" ]; then echo "The CP4I version is not valid"; exit 1; fi;
read -p "Press <Enter> to execute script..."
INST_NAME='ace-switch-server'
echo "Getting info from CSV..."
SUB_NAME=$(oc get deployment ibm-appconnect-operator -n openshift-operators -o jsonpath='{.metadata.labels.olm\.owner}')
INST_VER=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "SwitchServer")] | .[] | select(.metadata.name == "default") | .spec.version')
INST_LIC=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "SwitchServer")] | .[] | select(.metadata.name == "default") | .spec.license.license')
( echo "cat <<EOF" ; cat instances/${CP4I_VER}/07-ace-switch-server-instance.yaml ;) | \
    INST_NAME=${INST_NAME} \
	INST_VER=${INST_VER} \
	INST_LIC=${INST_LIC} \
    sh > 07-ace-switch-server-instance.yaml
echo "Deploying ACE Switch Server instance..."
oc apply -f 07-ace-switch-server-instance.yaml -n tools
rm -f 07-ace-switch-server-instance.yaml
echo "Done! Check progress..."