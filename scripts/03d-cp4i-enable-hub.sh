#!/bin/sh
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
echo "CP4I_VER is set to" $CP4I_VER
if [ "$CP4I_VER" != "CD" ]; then echo "The CP4I version is not valid"; exit 1; fi;
read -p "Press <Enter> to execute script..."
PN_NAMESPACE='tools'
LOC_NAME='jgr-remote-cp4i'
echo "Checking Platform UI status..."
PN_STATUS=$(oc get platformnavigator cp4i-navigator -n ${PN_NAMESPACE} --ignore-not-found -o jsonpath='{.status.conditions[0].type}')
if [ ! -z "$PN_STATUS" ]
then
    if [ "$PN_STATUS" == "Ready" ]
    then
        echo "Enabling Locations in Platform UI..."
        oc patch PlatformNavigator/cp4i-navigator -n ${PN_NAMESPACE} --type=merge --patch '{"spec":{"instanceLocations":{"enabled":true}}}'
        while ! oc wait --for=condition=Ready \
            PlatformNavigator/cp4i-navigator -n \
            ${PN_NAMESPACE} 2>/dev/null; do sleep 30; done
        echo "Defining Remote Location Name..."
        oc patch PlatformNavigator/cp4i-navigator -n tools --type=merge --patch '{"spec":{"instanceLocations":{"locationList":[{"name":"'$LOC_NAME'"}]}}}'
        while ! oc wait --for=condition=Ready \
            PlatformNavigator/cp4i-navigator -n \
            ${PN_NAMESPACE} 2>/dev/null; do sleep 30; done
        echo "Waiting for $LOC_NAME Cert to be ready..."
        while ! oc wait --for=jsonpath='{.status.conditions[0].type}'=Ready \
            certificate/$LOC_NAME-location -n \
            $PN_NAMESPACE 2>/dev/null; do sleep 30; done
        echo "Extracting Configuration File for Location..."
        oc extract secret/$LOC_NAME-location-configuration -n tools --keys=agent-config.json --to=artifacts/
    else
        echo "PN is NOT ready. Current status is $PN_STATUS"
    fi
else
    echo "PN does NOT exists"
fi
