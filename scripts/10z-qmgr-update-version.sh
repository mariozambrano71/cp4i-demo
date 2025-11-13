#!/bin/bash
source ./scripts/00-cp4i-functions.sh

IFS=$'\n' # Set IFS to newline to split by lines
my_qmgrs=( $(oc get queuemanagers --all-namespaces --no-headers -o=custom-columns='NAME:.metadata.name') )
qmgr_ns=( $(oc get queuemanagers --all-namespaces --no-headers -o=custom-columns='NAMESPACE:.metadata.namespace') )
unset IFS # Restore default IFS if needed later

declare -i index=0
for qmgr in "${my_qmgrs[@]}"; do
    ns="${qmgr_ns[$index]}"
    oc get queuemanager $qmgr -n $ns -o json > qmgr.json
    L=$(jq '.status.versions.available.versions | length' qmgr.json)
    if [ $L -gt 1 ]; then
        MQ_VER="$(jq -r '.status.versions.available.versions[0].name' qmgr.json)"
        MQ_LIC="$(jq --arg mq_ver $MQ_VER -r '[.status.versions.available.versions[] | select(.name == $mq_ver).licenses[]] | .[] | select(.matchesCurrentType == true).name' qmgr.json)"
        PATCH_STRING='[{"op": "replace", "path": "/spec/version", "value": "'${MQ_VER}'"}, {"op": "replace", "path": "/spec/license/license", "value": "'${MQ_LIC}'"}]'
        oc patch queuemanager/${qmgr} -n ${ns} --type json -p "${PATCH_STRING}"
    else
        echo "$qmgr doesn't need to be updated"
    fi
    index+=1
    rm -f qmgr.json
done

echo "Done! Check progress..."