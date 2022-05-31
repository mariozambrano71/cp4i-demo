#!/bin/sh
# This script requires the oc command being installed in your environment
# And before running the script you need to set an environment variable call "pwd" with your key, i.e. using this command: "export ENT_KEY=my-key"
USER_NAME="cp"
#cp4i_namespaces=(cp4i cp4i-ace cp4i-apic cp4i-aspera cp4i-assetrepo cp4i-dp cp4i-eventstreams cp4i-mq cp4i-tracing)
#CP4I_NAMESPACES=(tools)
CP4I_NAMESPACES=(es-test)
for NS in "${CP4I_NAMESPACES[@]}"
do
    oc new-project $NS
    oc create secret docker-registry ibm-entitlement-key \
        --docker-username=$USER_NAME \
        --docker-password=$ENT_KEY \
        --docker-server=cp.icr.io \
        --namespace=$NS
done