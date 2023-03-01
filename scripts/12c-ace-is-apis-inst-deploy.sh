#!/bin/sh
# This script requires the oc command being installed in your environment
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
echo "CP4I_VER is set to" $CP4I_VER
if [ -z "$CP4I_TRACING" ]; then echo "CP4I Tracing is enabled"; else echo "CP4I Tracing is NOT eabled"; fi;
if [ -z "$SF_CONNECTOR" ]; then echo "SalesForce Integration is enabled"; else echo "SalesForce Integration is NOT enabled"; fi;
read -p "Press <Enter> to execute script..."
if [ -z "$CP4I_TRACING" ]
then
  oc apply -f instances/${CP4I_VER}/common/tracing/10-ace-is-mqapi-prem-tracing-instance.yaml
  if [ -z "$SF_CONNECTOR" ]
  then
    oc apply -f instances/${CP4I_VER}/common/tracing/12a-ace-is-designer-sfleads-tracing-instance.yaml
  else
    oc apply -f instances/${CP4I_VER}/common/tracing/12b-ace-is-designer-sfleads-tracing-instance.yaml
  fi
else
  oc apply -f instances/${CP4I_VER}/common/10-ace-is-mqapi-prem-instance.yaml
  if [ -z "$SF_CONNECTOR" ]
  then
    oc apply -f instances/${CP4I_VER}/common/12a-ace-is-designer-sfleads-instance.yaml
  else
    oc apply -f instances/${CP4I_VER}/common/12b-ace-is-designer-sfleads-instance.yaml
  fi
fi
oc apply -f instances/${CP4I_VER}/common/11-ace-is-mqapi-dflt-instance.yaml
echo "Done!"