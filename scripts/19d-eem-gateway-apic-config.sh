#!/bin/sh
# This script requires the oc command being installed in your environment
# This script requires the jq utility being installed in your environment
# This script requires the apic command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ ! command -v jq &> /dev/null ]; then echo "jq could not be found"; exit 1; fi;
if [ ! command -v apic &> /dev/null ]; then echo "apic could not be found"; exit 1; fi;
###################
# INPUT VARIABLES #
###################
APIC_INST_NAME='apim-demo'
APIC_NAMESPACE='tools'
APIC_REALM='admin/default-idp-1'
APIC_ADMIN_USER='admin'
APIC_ADMIN_ORG='admin'
APIC_AVAILABILITY_ZONE='availability-zone-default'
EEM_MANAGER_INST_NAME='eem-mgr-demo'
EEM_GATEWAY_INST_NAME='eem-gw-demo'
EEM_NAMESPACE='tools'
#APIC_JWKS_URL=$(oc get apiconnectcluster $APIC_INST_NAME -n $APIC_NAMESPACE -ojsonpath='{.status.endpoints[?(@.name=="jwksUrl")].uri}')
#APIC_PLATFORM_API=$(oc get apiconnectcluster $APIC_INST_NAME -n $APIC_NAMESPACE -ojsonpath='{.status.endpoints[?(@.name=="platformApi")].uri}' | cut -b 9- | cut -d/ -f1)
#echo -n | openssl s_client -connect $APIC_PLATFORM_API:443 -servername $APIC_PLATFORM_API -showcerts | openssl x509 > ${APIC_INST_NAME}-platform-api.pem
#oc create secret generic ${APIC_INST_NAME}-cpd --from-file=ca.crt=./${APIC_INST_NAME}-platform-api.pem -n $APIC_NAMESPACE
#oc get EventEndpointManagement eem-mgr-demo -n tools -o json \
#  | jq --arg APIC_INST_NAME $APIC_INST_NAME \
#       --arg APIC_JWKS_URL $APIC_JWKS_URL \
#  '.spec.manager.apic.jwks += {"endpoint": ($APIC_JWKS_URL)} | 
#  .spec.manager.apic += {"clientSubjectDN":"CN=ingress-ca"} | 
#  .spec.manager.tls += {"trustedCertificates":[{"certificate":"ca.crt","secretName":($APIC_INST_NAME + "-cpd")}]}' \
#  | oc apply -f -
#oc get secret ${APIC_INST_NAME}-ingress-ca -n ${APIC_NAMESPACE} -o jsonpath="{.data.ca\.crt}" | base64 -D > ${APIC_INST_NAME}-ca.pem
#oc get secret ${APIC_INST_NAME}-ingress-ca -n ${APIC_NAMESPACE} -o jsonpath="{.data.tls\.crt}" | base64 -D > ${APIC_INST_NAME}-tls-crt.pem
#oc get secret ${APIC_INST_NAME}-ingress-ca -n ${APIC_NAMESPACE} -o jsonpath="{.data.tls\.key}" | base64 -D > ${APIC_INST_NAME}-tls-key.pem
APIC_MGMT_SERVER=$(oc get route "${APIC_INST_NAME}-mgmt-platform-api" -n $APIC_NAMESPACE -o jsonpath="{.spec.host}")
APIC_ADMIN_PWD=$(oc get secret "${APIC_INST_NAME}-mgmt-admin-pass" -n $APIC_NAMESPACE -o jsonpath="{.data.password}"| base64 -d)
#################
# LOGIN TO APIC #
#################
echo "Login to APIC with CMC Admin User..."
apic client-creds:clear
apic login --server $APIC_MGMT_SERVER --realm $APIC_REALM -u $APIC_ADMIN_USER -p $APIC_ADMIN_PWD
### Create keystore
#cat $APIC_INST_NAME-tls-crt.pem $APIC_INST_NAME-tls-key.pem > $APIC_INST_NAME-tls-combined.pem
#APIC_CERT=$(awk 'NF {sub(/\r/, ""); printf "%s\\n",$0;}' $APIC_INST_NAME-tls-combined.pem)
#( echo "cat <<EOF" ; cat templates/template-eem-apic-keystore.json ;) | \
#    APIC_INST_NAME=${APIC_INST_NAME} \
#    APIC_CERT=${APIC_CERT} \
#    sh > eem-apic-keystore.json
#apic keystores:create --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --format json eem-apic-keystore.json
### Create Truststore
#APIC_CERT=$(awk 'NF {sub(/\r/, ""); printf "%s\\n",$0;}' $APIC_INST_NAME-ca.pem)
#( echo "cat <<EOF" ; cat templates/template-eem-apic-truststore.json ;) | \
#    APIC_INST_NAME=${APIC_INST_NAME} \
#    APIC_CERT=${APIC_CERT} \
#    sh > eem-apic-truststore.json
#apic truststores:create --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --format json eem-apic-truststore.json
### Create TLS-Client-Profile
#KEYSTORE_URL=$(apic keystores:get eem-keystore --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG | awk '{print$3}')
#TRUSTSTORE_URL=$(apic truststores:get eem-truststore --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG | awk '{print$3}')
#( echo "cat <<EOF" ; cat templates/template-eem-apic-tls-client-profile.json ;) | \
#    KEYSTORE_URL=${KEYSTORE_URL} \
#    TRUSTSTORE_URL=${TRUSTSTORE_URL} \
#    sh > eem-apic-tls-client-profile.json
#apic tls-client-profiles:create --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG --format json eem-apic-tls-client-profile.json
### Register the event gateway
EEM_MANAGER_APIC_HOST=$(oc get route $EEM_MANAGER_INST_NAME-ibm-eem-apic -n $EEM_NAMESPACE --template='{{ .spec.host }}')
#echo "$EEM_MANAGER_INST_NAME-apic-route: " $EEM_MANAGER_APIC_HOST
EEM_GATEWAY_RT_HOST=$(oc get route $EEM_GATEWAY_INST_NAME-ibm-egw-rt -n $EEM_NAMESPACE --template='{{ .spec.host }}')
#echo "$EEM_GATEWAY_INST_NAME-egw-rt: " $EEM_GATEWAY_RT_HOST
APIC_INST_NAME_TLS_CLIENT_PROFILE_URL=$(apic tls-client-profiles:list-all --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG  | grep eem-tls-client-profile | awk '{print$2}')
#echo "$APIC_INST_NAME-tls-client-profile URL: " $APIC_INST_NAME_TLS_CLIENT_PROFILE_URL
DEFAULT_TLS_SERVER_PROFILE_URL=$(apic tls-server-profiles:list-all --server $APIC_MGMT_SERVER --org $APIC_ADMIN_ORG | grep tls-server-profile-default | awk '{print$2}')
#echo "tls-server-profile-default url: " $DEFAULT_TLS_SERVER_PROFILE_URL
# Get event-gateway service integration_url
INTEGRATION_URL=$(apic integrations:get event-gateway --subcollection gateway-service --server $APIC_MGMT_SERVER --format json --fields url | awk '{print$3}')
#echo "integration url: " $INTEGRATION_URL
( echo "cat <<EOF" ; cat templates/template-eem-apic-event-gateway.json ;) | \
    EEM_MANAGER_APIC_HOST=${EEM_MANAGER_APIC_HOST} \
    EEM_GATEWAY_RT_HOST=${EEM_GATEWAY_RT_HOST} \
    APIC_INST_NAME_TLS_CLIENT_PROFILE_URL=${APIC_INST_NAME_TLS_CLIENT_PROFILE_URL} \
    DEFAULT_TLS_SERVER_PROFILE_URL=${DEFAULT_TLS_SERVER_PROFILE_URL} \
    INTEGRATION_URL=${INTEGRATION_URL} \
    sh > eem-apic-event-gateway.json
#echo "Wait 60 seconds to get TLS Profile ready..."
#sleep 60
apic gateway-services:create --server $APIC_MGMT_SERVER --availability-zone $APIC_AVAILABILITY_ZONE --org $APIC_ADMIN_ORG --format json eem-apic-event-gateway.json
#
echo "Cleaning up temp files..."
#rm -f ${APIC_INST_NAME}-platform-api.pem
#rm -f ${APIC_INST_NAME}-ca.pem
#rm -f ${APIC_INST_NAME}-tls-crt.pem
#rm -f ${APIC_INST_NAME}-tls-key.pem
#rm -f ${APIC_INST_NAME}-tls-combined.pem
#rm -f eem-apic-keystore.json
#rm -f eem-apic-truststore.json
#rm -f eem-apic-tls-client-profile.json
rm -f eem-apic-event-gateway.json
#rm -f eem-keystore.yaml
#rm -f eem-truststore.yaml
rm -f Integration.json
echo "Event Endpoint Manager has been registered with APIC."