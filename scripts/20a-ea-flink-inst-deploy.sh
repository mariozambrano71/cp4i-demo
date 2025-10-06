#!/bin/sh
# This script requires the oc command being installed in your environment
# Before running the script you need to set two environment variables called "EEM_ADMIN_PWD" and "ES_USER_PWD" with your maintrap info, using these command: 
# "export EEM_ADMIN_PWD=my-eem-admin-pwd"
# "export ES_USER_PWD=my-es-user-pwd"
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
echo "CP4I_VER is set to" $CP4I_VER
read -p "Press <Enter> to execute script..."
echo "Deploying Apache Flink..."
###################
# INPUT VARIABLES #
###################
FLINK_INST_NAME='ea-flink-demo'
FLINK_NAMESPACE='tools'
#oc apply -f instances/${CP4I_VER}/common/21-ea-flink-instance.yaml
SUB_NAME=$(oc get deployment flink-kubernetes-operator -n openshift-operators -o jsonpath='{.metadata.labels.olm\.owner}')
#INST_VER=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "FlinkDeployment")] | .[] | select(.metadata.name == "session-cluster-quick-start") | .spec.flinkConfiguration.version')
INST_LIC=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "FlinkDeployment")] | .[] | select(.metadata.name == "session-cluster-quick-start") | .spec.flinkConfiguration."license.license"')
( echo "cat <<EOF" ; cat instances/${CP4I_VER}/21-ea-flink-instance.yaml ;) | \
    INST_NAME=${FLINK_INST_NAME} \
    INST_LIC=${INST_LIC} \
    sh > ea-flink-instance.yaml
oc apply -f ea-flink-instance.yaml -n ${FLINK_NAMESPACE}
echo "Cleaning up temp files..."
rm -f ea-flink-instance.yaml
echo "Done! Check progress..."