#!/bin/sh
# This script requires the oc command being installed in your environment
# This script requires the yq utility being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ ! command -v yq &> /dev/null ]; then echo "yq could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
if [ -z "$OCP_TYPE" ]; then echo "OCP_TYPE not set, it must be provided on the command line."; exit 1; fi;
echo "CP4I_VER is set to" $CP4I_VER
if [ "$CP4I_VER" != "16.1.0" ] && [ "$CP4I_VER" != "SC2" ] && [ "$CP4I_VER" != "16.1.1" ] && [ "$CP4I_VER" != "CD" ]; then echo "The CP4I version is not valid"; exit 1; fi;
echo "OCP_TYPE is set to" $OCP_TYPE
if [ -z "$CP4I_TRACING" ]; then echo "CP4I Tracing is NOT enabled"; else echo "CP4I Tracing is enabled"; fi;
read -p "Press <Enter> to execute script..."
##################
# INPUT VARIABLE #
##################
INST_NAME='qmgr-demo'
MQ_NAMESPACE='tools'
case "$CP4I_VER" in
    "16.1.0" | "SC2")
        MQ_VERSION='9.4.0.15-r4'
        ;;
    "16.1.1")
        MQ_VERSION='9.4.2.1-r2'
        ;;
    "CD")
        MQ_VERSION='9.4.4.0-r2'
        ;;
esac
echo "Getting info from CSV..."
SUB_NAME=$(oc get deployment ibm-mq-operator -n openshift-operators -o jsonpath='{.metadata.labels.olm\.owner}')
MQ_VERSION=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "QueueManager")] | .[] | select(.metadata.name == "quickstart-cp4i") | .spec.version')
INST_LIC=$(oc get csv $SUB_NAME -o json | jq -r '.metadata.annotations."alm-examples" | fromjson | [.[] | select(.kind == "QueueManager")] | .[] | select(.metadata.name == "quickstart-cp4i") | .spec.license.license')
echo $MQ_VERSION
echo "Setting Storage Class..."
case "$OCP_TYPE" in
    "ODF")
        OCP_BLOCK_STORAGE='ocs-storagecluster-ceph-rbd'
        ;;
    "ROKS")
        OCP_BLOCK_STORAGE='ibmc-block-gold'
        ;;
    "TZEXT")
        OCP_BLOCK_STORAGE='ocs-external-storagecluster-ceph-rbd'
        ;;
   *)
      echo "Incorrect Storage Class Type. Check Environment Variable OCP_TYPE."
      exit 1
      ;;
esac
( echo "cat <<EOF" ; cat instances/${CP4I_VER}/09-qmgr-ace-single-instance.yaml ;) | \
    INST_NAME=${INST_NAME} \
	INST_LIC=${INST_LIC} \
    OCP_BLOCK_STORAGE=${OCP_BLOCK_STORAGE} \
    MQ_VERSION=${MQ_VERSION} \
    sh > 09-qmgr-ace-single-instance.yaml
if [ ! -z "$CP4I_TRACING" ]
then
    echo "Configuring Tracing for Queue Manager instance..."
    yq -i '.spec.telemetry.tracing.instana.enabled = true' 09-qmgr-ace-single-instance.yaml
fi
echo "Deploying Queue Manager instance..."
oc apply -f 09-qmgr-ace-single-instance.yaml -n ${MQ_NAMESPACE}
echo "Cleaning up temp files..."
rm -f 09-qmgr-ace-single-instance.yaml
echo "Done! Check progress..."