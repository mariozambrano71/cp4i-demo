#!/bin/sh
echo "Building Event Streams Policy Configuration"
###################
# INPUT VARIABLES #
###################
ES_INST_NAME='es-demo'
ES_NAMESPACE='tools'
##########################
# PREPARE CONFIG CONTENT #
##########################
CLUSTER_ADDRESS='https://'$(oc get route cp-console -n ibm-common-services -o jsonpath='{.status.ingress[0].host}')
ADMIN_PWD=$(oc get secret platform-auth-idp-credentials -n ibm-common-services -o jsonpath='{.data.admin_password}' | base64 --decode)
cloudctl login -a ${CLUSTER_ADDRESS} -u admin -p ${ADMIN_PWD} -n ${ES_NAMESPACE} --skip-ssl-validation
cloudctl es init -n ${ES_NAMESPACE}
#oc get eventstreams ${ES_INST_NAME} -n ${ES_NAMESPACE} -o=jsonpath='{range .status.kafkaListeners[*]}{.type} {.bootstrapServers}{"\n"}{end}'
#oc extract secret/${ES_INST_NAME}-cluster-ca-cert -n ${ES_NAMESPACE} --keys=ca.p12
#oc extract secret/${ES_INST_NAME}-cluster-ca-cert -n ${ES_NAMESPACE} --keys=ca.password
#ES_CERTIFICATE_PWD=`cat ca.password`
echo $ES_BOOTSATRAP_SERVER
echo $ES_CERTIFICATE_PWD
echo $CLUSTER_ADDRESS
echo $ADMIN_PWD
echo "Cleaning up temp files..."
#rm -f ca.p12
#rm -f ca.password
echo "Event Streams Policy Configuration has been created."