#!/bin/sh
# This script requires the oc command being installed in your environment 
URL=$(oc get routes -n ibm-common-services | grep ibm-licensing-service-instance | awk '{print $2}')
TKN=$(oc get secret ibm-licensing-token -o jsonpath={.data.token} -n ibm-common-services | base64 -D)
echo "License Service Status Report URL: https://"$URL"/status?token="$TKN
echo "License Service Snapshot Report URL: https://"$URL"/snapshot?token="$TKN
echo "License Service Products Report URL: https://"$URL"/products?token="$TKN
echo "License Service Bundle Report URL: https://"$URL"/bundled_products?token="$TKN