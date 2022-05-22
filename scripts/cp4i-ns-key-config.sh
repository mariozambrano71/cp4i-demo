#!/bin/sh
# This script requires the oc command being installed in your environment
# And before running the script you need to set an environment variable call "pwd" with your key, i.e. using this command: "export pwd=my-key"
username="cp"
#cp4i_namespaces=(cp4i cp4i-ace cp4i-apic cp4i-aspera cp4i-assetrepo cp4i-dp cp4i-eventstreams cp4i-mq cp4i-tracing)
cp4i_namespaces=(tools)
for ns in "${cp4i_namespaces[@]}"
do
    oc new-project $ns
    oc create secret docker-registry ibm-entitlement-key \
        --docker-username=$username \
        --docker-password=$pwd \
        --docker-server=cp.icr.io \
        --namespace=$ns
done