#!/bin/sh
# This script requires the oc command being installed in your environment
#GUUID='87fad48d-cd5c-45ad-8e89-659b6ed49f30'
#cat <<< "$GUUID" > artifacts/asyncapi-guuid.txt
#function usage
# {
#	if [ -n "$1" ]; then echo $1; fi
#	echo "Usage: twilio-sms [-v] [-c configfile] [-d callerid] [-u accountsid] [-p authtoken] number [number[number[...]]]"
#	exit 1
#}
#
#if [ -z "$MY_ENV_VAR" ]; then usage "MY_ENV_VAR not set, it must be provided on the command line."; fi;
#if [ -z "$MY_ENV_VAR" ]; then echo "MY_ENV_VAR not set, it must be provided on the command line."; exit 1; fi;
#echo $MY_ENV_VAR
#if [ -z "$OCP_TYPE" ]; then echo "MY_ENV_VAR not set, it must be provided on the command line."; exit 1; fi;
#echo "OCP_TYPE is set to" $OCP_TYPE
#read -p "Press <Enter> to continue..."
#CAP_STATUS=$(oc get platformnavigator --no-headers -n tools | awk '{print $2}') -> True / 5 mins
#CAP_STATUS=$(oc get assetrepository --no-headers -n tools | awk '{print $2}') -> Ready / 2 mins
#CAP_STATUS=$(oc get operationsdashboard --no-headers -n tools | awk '{print $2}') -> Ready / 2 mins
#CAP_STATUS=$(oc get apiconnectcluster --no-headers -n tools | awk '{print $2}') -> 6/9 / 5 mins
#CAP_STATUS=$(oc get apiconnectcluster --no-headers -n tools | awk '{print $3}') -> Ready / 5 mins
#CAP_STATUS=$(oc get gatewaycluster --no-headers -n tools | awk '{print $2}') -> 1/2 / 3 mins
#CAP_STATUS=$(oc get gatewaycluster --no-headers -n tools | awk '{print $3}') -> Running / 3 mins
#CAP_STATUS=$(oc get eventstreams --no-headers -n tools | awk '{print $2}') -> Ready / 2 mins
#CAP_STATUS=$(oc get dashboard --no-headers -n tools | awk '{print $5}') -> Ready / 2 mins
#CAP_STATUS=$(oc get switchserver --no-headers -n tools | awk '{print $4}') -> Ready / 1 min
#CAP_STATUS=$(oc get designerauthoring --no-headers -n tools | awk '{print $5}') -> Ready / 2 mins
#CAP_STATUS=$(oc get queuemanager --no-headers -n tools | awk '{print $2}') -> Running / 1 min
echo $CAP_STATUS
#exit 1
while [ "$CAP_STATUS" != "Running" ]
#while [ $(oc get operationsdashboard --no-headers -n tools | awk '{print $2}') != "Ready" ]
do
echo "Checking status..."
CAP_STATUS=$(oc get queuemanager --no-headers -n tools | awk '{print $2}')
echo $CAP_STATUS
echo "Sleeping for one minute..."
sleep 60
done
echo "Capability is Ready."
curl --ssl-reqd \
--url 'smtp://smtp.mailtrap.io:2525' \
--user '114154f0ef95cc:3f69b1306a33d0' \
--mail-from from@example.com \
--mail-rcpt to@example.com \
--upload-file - <<EOF
From: Magic Elves <from@example.com>
To: Mailtrap Inbox <to@example.com>
Subject: You are awesome!
Content-Type: multipart/alternative; boundary="boundary-string"

--boundary-string
Content-Type: text/plain; charset="utf-8"
Content-Transfer-Encoding: quoted-printable
Content-Disposition: inline

Congrats for sending test email with Mailtrap!

Inspect it using the tabs above and learn how this email can be improved.
Now send your email using our fake SMTP server and integration of your choice!

Good luck! Hope it works.

--boundary-string
EOF
echo "Done!"