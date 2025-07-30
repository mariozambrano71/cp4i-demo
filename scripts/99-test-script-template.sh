#!/bin/sh
DESTINATION_NAME="JGR Kafka Destination"
DEST_DESCRIPTION="Send event to ES using Kafka Bridge"
DEST_WHP_VALUE='"content-type": "application/vnd.kafka.json.v2+json"'
RULE_NAME="JGR Kafka Demo Rule"
TRIGGER_NAME="My trigger"
ACTION_NAME="My Action"
ACTION_MSG='{\n  \"records\": [\n    {\n      \"key\": \"apic-engagement\",\n      \"value\": {\n        \"message\": \"APIs failing with 40x\",\n        \"alert\": 123,\n        \"action\": \"Attention needed.\"\n      }\n    }\n  ]\n}'
ES_BRIDGE_NAME='jgr-es-demo-bridge'
ES_BRIDGE_NS='tools'
API_PATH='/topics/cp4i-ivt-topic'
DESTINATION_URL="http://"$(oc get route $ES_BRIDGE_NAME -n $ES_BRIDGE_NS --ignore-not-found -o jsonpath='{.status.ingress[0].host}')$API_PATH
if [ $DESTINATION_URL != "http://"$API_PATH ]
then
   echo "Preparing Destination File..."
   ( echo "cat <<EOF" ; cat templates/template-apic-engagement-destination.yaml ;) | \
      DESTINATION_URL=${DESTINATION_URL} \
      DESTINATION_NAME=${DESTINATION_NAME} \
      DEST_DESCRIPTION=${DEST_DESCRIPTION} \
      DEST_WHP_VALUE=${DEST_WHP_VALUE} \
      sh > apic-engagement-destination.yaml
else
   echo "Kafka Bridge ${ES_BRIDGE_NAME} is not deployed in namespace ${ES_BRIDGE_NS}. Check and try again."
fi
#
DESTINATION_ID='---1234567890---'
echo "Preparing Rule File..."
( echo "cat <<EOF" ; cat templates/template-apic-engagement-rule.yaml ;) | \
   DESTINATION_ID=${DESTINATION_ID} \
   RULE_NAME=${RULE_NAME} \
   TRIGGER_NAME=${TRIGGER_NAME} \
   ACTION_NAME=${ACTION_NAME} \
   ACTION_MSG=${ACTION_MSG} \
   sh > apic-engagement-rule.yaml