#!/bin/sh
# This script requires the oc command being installed in your environment
# Before running the script you need to set two environment variables called "MAILTRAP_USER" and "MAILTRAP_PWD" with your maintrap info, using these command: 
# "export MAILTRAP_USER=my-mailtrap-user"
# "export MAILTRAP_PWD=my-mailtrap-pwd"
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
if [ -z "$OCP_TYPE" ]; then echo "OCP_TYPE not set, it must be provided on the command line."; exit 1; fi;
if [ -z "$MAILTRAP_USER" ]; then echo "MAILTRAP_USER not set, it must be provided on the command line."; exit 1; fi;
if [ -z "$MAILTRAP_PWD" ]; then echo "MAILTRAP_PWD not set, it must be provided on the command line."; exit 1; fi;
echo "CP4I_VER is set to" $CP4I_VER
echo "OCP_TYPE is set to" $OCP_TYPE
echo "MAILTRAP_USER is set to" $MAILTRAP_USER
echo "MAILTRAP_PWD is set to" $MAILTRAP_PWD
read -p "Press <Enter> to execute script..."
oc apply -f instances/${CP4I_VER}/${OCP_TYPE}/05-event-streams-instance.yaml
i=0
while [ -z $(oc get eventstreams --no-headers -n tools | awk '{print $2}') ] && [ $i -lt 15 ]
do
echo "Checking status... " $i
echo "Sleeping for two minute..."
sleep 120
let "i++"
done
if [ -z $(oc get eventstreams --no-headers -n tools | awk '{print $2}') ] 
then
echo "Something is wrong!"
curl --ssl-reqd \
--url "smtp://smtp.mailtrap.io:2525" \
--user "${MAILTRAP_USER}:${MAILTRAP_PWD}" \
--mail-from cp4i-admin@ibm.com \
--mail-rcpt cp4i-user@ibm.com \
--upload-file - <<EOF
From: CP4I Admin <cp4i-admin@ibm.com>
To: Mailtrap Inbox <cp4i-user@ibm.com>
Subject: Event Streams hasn't been deployed yet!
Content-Type: multipart/alternative; boundary="boundary-string"

--boundary-string
Content-Type: text/plain; charset="utf-8"
Content-Transfer-Encoding: quoted-printable
Content-Disposition: inline

Something is wrong!

Inspect the Event Streams status.
Take corrective actions to complete the deployment.

Good luck! 

--boundary-string
EOF
else
i=0
while [ $(oc get eventstreams --no-headers -n tools | awk '{print $2}') != "Ready" ] && [ $i -lt 15 ]
do
echo "Checking status... " $i
echo "Sleeping for two minute..."
sleep 120
let "i++"
done
if [ $(oc get eventstreams --no-headers -n tools | awk '{print $2}') != "Ready" ]
then
echo "Something is wrong!"
curl --ssl-reqd \
--url "smtp://smtp.mailtrap.io:2525" \
--user "${MAILTRAP_USER}:${MAILTRAP_PWD}" \
--mail-from cp4i-admin@ibm.com \
--mail-rcpt cp4i-user@ibm.com \
--upload-file - <<EOF
From: CP4I Admin <cp4i-admin@ibm.com>
To: Mailtrap Inbox <cp4i-user@ibm.com>
Subject: Event Streams hasn't been deployed yet!
Content-Type: multipart/alternative; boundary="boundary-string"

--boundary-string
Content-Type: text/plain; charset="utf-8"
Content-Transfer-Encoding: quoted-printable
Content-Disposition: inline

Something is wrong!

Inspect the Event Streams status.
Take corrective actions to complete the deployment.

Good luck! 

--boundary-string
EOF
else
echo "Event Streams is Ready."
curl --ssl-reqd \
--url "smtp://smtp.mailtrap.io:2525" \
--user "${MAILTRAP_USER}:${MAILTRAP_PWD}" \
--mail-from cp4i-admin@ibm.com \
--mail-rcpt cp4i-user@ibm.com \
--upload-file - <<EOF
From: CP4I Admin <cp4i-admin@ibm.com>
To: Mailtrap Inbox <cp4i-user@ibm.com>
Subject: Event Streams has been deployed!
Content-Type: multipart/alternative; boundary="boundary-string"

--boundary-string
Content-Type: text/plain; charset="utf-8"
Content-Transfer-Encoding: quoted-printable
Content-Disposition: inline

Congrats Event Streams has been deployed.

Inspect it using the commands provided in the repo.
Now you can proceed to deploy the App Connect components.

Good luck! 

--boundary-string
EOF
fi
fi
echo "Done!"