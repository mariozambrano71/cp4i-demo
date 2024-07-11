#!/bin/sh
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
echo "CP4I_VER has been set to " $CP4I_VER
if [ -z "$APPDEV_PWD" ]; then echo "APPDEV_PWD not set, it must be provided on the command line."; exit 1; fi;
#APIC_PTL_URI=$(oc get portalcluster apim-demo-ptl -n tools -o jsonpath='{range .status.endpoints[?(@.name=="portalWeb")]}{.uri}{end}')
APIC_PTL_URI=$(oc get portalcluster apim-demo-ptl -n tools -o jsonpath='{.status.endpoints[?(@.name=="portalWeb")].uri}')
if [ "$CP4I_VER" = "16.1.0" ]
then 
    #APIC_CONSUMER_CATALOG_URI=$(oc get managementcluster apim-demo-mgmt -n tools -o jsonpath='{range .status.endpoints[?(@.name=="consumerCatalog")]}{.uri}{end}')
    APIC_CONSUMER_CATALOG_URI=$(oc get managementcluster apim-demo-mgmt -n tools -o jsonpath='{.status.endpoints[?(@.name=="consumerCatalog")].uri}')
else
    APIC_CONSUMER_CATALOG_URI=$APIC_PTL_URI
fi
echo "API Connect Portals CP4I Demo POrg..."
echo "Sandbox Catalog:"
echo "   UI URL:" $APIC_CONSUMER_CATALOG_URI"cp4i-demo-org/sandbox"
echo "Demo Catalog:"
echo "   UI URL:" $APIC_PTL_URI"cp4i-demo-org/demo"
echo "   User name: andre"
echo "   User password:" $APPDEV_PWD