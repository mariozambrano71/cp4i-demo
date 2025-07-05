#!/bin/bash
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ ! command -v jq &> /dev/null ]; then echo "jq could not be found"; exit 1; fi;
if [ ! command -v awk &> /dev/null ]; then echo "awk could not be found"; exit 1; fi;
total_cpu_jq=$(oc get nodes -o json | jq '.items | map(select(.metadata.labels."node-role.kubernetes.io/worker") | .status.capacity.cpu) | map(tonumber) | add')
if [[ "$total_cpu_jq" -ge 80 ]]
then
    echo "Pass"
else
    echo "Fail"
fi
#
total_mem_jq=$(oc get nodes -o json | jq '.items | map(select(.metadata.labels."node-role.kubernetes.io/worker") | .status.capacity.memory) | map(sub("Ki";"") | tonumber) | add')
if [[ "$total_mem_jq" -ge 329066552 ]]
then
    echo "Pass"
else
    echo "Fail"
fi
#
if [ ! -z $(oc get csv | awk '$1 ~ "openshift-pipelines-operator-rh" {print "True"}') ]
then
    echo "Pass"
else
    echo "Fail"
fi
#
if [ ! -z $(oc get csv | awk '$1 ~ "ibm-tz-deployer" {print "True"}') ]
then
    echo "Pass"
else
    echo "Fail"
fi
#
if [ ! -z $(oc get sc --no-headers | wc -l | awk '{if ($1+0 > 0) print "True"}') ]
then
    echo "Pass"
else
    echo "Fail"
fi