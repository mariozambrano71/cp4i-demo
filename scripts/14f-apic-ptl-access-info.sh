#!/bin/sh
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ -z "$APPDEV_PWD" ]; then echo "APPDEV_PWD not set, it must be provided on the command line."; exit 1; fi;
APIC_PTL_URI=$(oc get portalcluster apim-demo-ptl -n tools -o jsonpath='{.status.endpoints[1].uri}')
echo "API Connect Portals CP4I Demo POrg..."
echo "Sandbox Catalog:"
echo "   UI URL:" $APIC_PTL_URI"cp4i-demo-org/sandbox"
echo "Demo Catalog:"
echo "   UI URL:" $APIC_PTL_URI"cp4i-demo-org/demo"
echo "   User name: andre"
echo "   User password:" $APPDEV_PWD