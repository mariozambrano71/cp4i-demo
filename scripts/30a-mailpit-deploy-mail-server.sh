#!/bin/sh
# This script requires the oc command being installed in your environment
echo "Generating mailpit-admin password..."

if [ "$MSYSTEM" != "MINGW64" ]; then
  MAILPIT_ADMIN_PWD=$(uuidgen | tr '[:upper:]' '[:lower:]' | tr -d '-');
else
  # Windows git bash doesn't have uuidgen in some cases
  MAILPIT_ADMIN_PWD=$(powershell -Command '[guid]::NewGuid().ToString()' | tr '[:upper:]' '[:lower:]' | tr -d '-');
fi;

echo "Preparing mailpit deployment manifest..."
( echo "cat <<EOF" ; cat resources/30a-mailpit-deployment.yaml ;) | \
MAILPIT_ADMIN_PWD=${MAILPIT_ADMIN_PWD} \
sh > mailpit-deployment.yaml
echo "Deploying mailtraip server..."
oc apply -f mailpit-deployment.yaml
echo "Cleaning up temp files..."
rm -f mailpit-deployment.yaml
echo "Password for mailpit-admin is:" ${MAILPIT_ADMIN_PWD}
read -p "Write down the password and then press <Enter> to finish..."
echo "Done! Check progress..."