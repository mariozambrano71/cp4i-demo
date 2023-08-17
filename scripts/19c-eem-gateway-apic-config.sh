#!/bin/sh
APIC_INST_NAME='apim-demo'
APIC_NAMESPACE='tools'
APIC_PLATFORM_API=$(oc get apiconnectcluster $APIC_INST_NAME -n $APIC_NAMESPACE -ojsonpath='{.status.endpoints[?(@.name=="platformApi")].uri}' | cut -b 9- | cut -d/ -f1)
echo $APIC_PLATFORM_API
echo -n | openssl s_client -connect $APIC_PLATFORM_API:443 -servername $APIC_PLATFORM_API -showcerts | openssl x509 > ${APIC_INST_NAME}-platform-api.pem
oc create secret generic ${APIC_INST_NAME}-cpd --from-file=ca.crt=./${APIC_INST_NAME}-platform-api.pem -n $APIC_NAMESPACE
oc get secret ${APIC_INST_NAME}-ingress-ca -n ${APIC_NAMESPACE} -o jsonpath="{.data.ca\.crt}" | base64 -D > ${APIC_INST_NAME}-ca.pem
oc get secret ${APIC_INST_NAME}-ingress-ca -n ${APIC_NAMESPACE} -o jsonpath="{.data.tls\.crt}" | base64 -D > ${APIC_INST_NAME}-tls-crt.pem
oc get secret ${APIC_INST_NAME}-ingress-ca -n ${APIC_NAMESPACE} -o jsonpath="{.data.tls\.key}" | base64 -D > ${APIC_INST_NAME}-tls-key.pem
openssl x509 -in ${APIC_INST_NAME}-tls-crt.pem -text -noout
exit
EEM_INST_NAME='eem-demo'
EEM_NAMESPACE='tools'
EEM_GATEWAY_ROUTE=$(oc get route "${EEM_INST_NAME}-ibm-eem-gateway" -n $EEM_NAMESPACE -o jsonpath="{.spec.host}")
( echo "cat <<EOF" ; cat instances/${CP4I_VER}/common/20-eem-gateway-instance.yaml ;) | \
    EEM_GATEWAY_ROUTE=${EEM_GATEWAY_ROUTE} \
    sh > temp-em-gateway-instance.yaml
oc apply -f temp-em-gateway-instance.yaml
rm -f temp-em-gateway-instance.yaml