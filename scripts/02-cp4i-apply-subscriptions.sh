#!/bin/sh
# This script requires the oc command being installed in your environment 
# Before running the script you need to set two environment variables called "MAILTRAP_USER" and "MAILTRAP_PWD" with your maintrap info, using these command: 
# "export MAILTRAP_USER=my-mailtrap-user"
# "export MAILTRAP_PWD=my-mailtrap-pwd"
if [ ! command -v oc &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
if [ -z "$CP4I_VER" ]; then echo "CP4I_VER not set, it must be provided on the command line."; exit 1; fi;
if [ -z "$MAILTRAP_USER" ]; then echo "MAILTRAP_USER not set, it must be provided on the command line."; exit 1; fi;
if [ -z "$MAILTRAP_PWD" ]; then echo "MAILTRAP_PWD not set, it must be provided on the command line."; exit 1; fi;
echo "CP4I_VER is set to" $CP4I_VER
echo "MAILTRAP_USER is set to" $MAILTRAP_USER
echo "MAILTRAP_PWD is set to" $MAILTRAP_PWD
read -p "Press <Enter> to execute script..."
oc apply -f subscriptions/${CP4I_VER}/01-platform-navigator-subscription.yaml
i=0
while [ -z $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') ] && [ $i -lt 5 ]
do
echo "Checking status... " $i
echo "Sleeping for one minute..."
sleep 60
let "i++"
done
if [ ! -z $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') ]
then
i=0
while [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count1 } END { print count1 }') -lt 2 ] && [ $i -lt 5 ]
do
echo "Checking status... " $i
echo "Sleeping for one minute..."
sleep 60
let "i++"
done
if [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count1 } END { print count1 }') -ge 2 ]
then
i=0
while [ -z $(oc get csv --no-headers -n ibm-common-services | awk '$(NF)=="Succeeded" { ++count } END { print count }') ] && [ $i -lt 5 ]
do
echo "Checking status... " $i
echo "Sleeping for one minute..."
sleep 60
let "i++"
done
if [ ! -z $(oc get csv --no-headers -n ibm-common-services | awk '$(NF)=="Succeeded" { ++count } END { print count }') ]
then
i=0
while [ $(oc get csv --no-headers -n ibm-common-services | awk '$(NF)=="Succeeded" { ++count } END { print count }') -lt 4 ] && [ $i -lt 5 ]
do
echo "Checking status... " $i
echo "Sleeping for one minute..."
sleep 60
let "i++"
done
if [ $(oc get csv --no-headers -n ibm-common-services | awk '$(NF)=="Succeeded" { ++count } END { print count }') -ge 4 ]
then
oc apply -f subscriptions/${CP4I_VER}/02-asset-repo-subscription.yaml
i=0
while [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -lt 3 ] && [ $i -lt 5 ]
do
echo "Checking status... " $i
echo "Sleeping for two minute..."
sleep 120
let "i++"
done
if [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -ge 3 ]
then
oc apply -f subscriptions/${CP4I_VER}/03-operations-dashboard-subscription.yaml
i=0
while [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -lt 4 ] && [ $i -lt 5 ]
do
echo "Checking status... " $i
echo "Sleeping for two minute..."
sleep 120
let "i++"
done
if [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -ge 4 ]
then
oc apply -f subscriptions/${CP4I_VER}/04-api-connect-subscription.yaml
i=0
while [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -lt 6 ] && [ $i -lt 5 ]
do
echo "Checking status... " $i
echo "Sleeping for two minute..."
sleep 120
let "i++"
done
if [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -ge 6 ]
then
oc apply -f subscriptions/${CP4I_VER}/05-event-streams-subscription.yaml
i=0
while [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -lt 7 ] && [ $i -lt 5 ]
do
echo "Checking status... " $i
echo "Sleeping for two minute..."
sleep 120
let "i++"
done
if [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -ge 7 ]
then
oc apply -f subscriptions/${CP4I_VER}/06-mq-subscription.yaml
i=0
while [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -lt 8 ] && [ $i -lt 5 ]
do
echo "Checking status... " $i
echo "Sleeping for two minute..."
sleep 120
let "i++"
done
if [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -ge 8 ]
then
oc apply -f subscriptions/${CP4I_VER}/07-app-connect-subscription.yaml
i=0
while [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -lt 9 ] && [ $i -lt 5 ]
do
echo "Checking status... " $i
echo "Sleeping for two minute..."
sleep 120
let "i++"
done
if [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -ge 9 ]
then
oc apply -f subscriptions/${CP4I_VER}/08-aspera-hsts-subscription.yaml
i=0
while [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -lt 11 ] && [ $i -lt 5 ]
do
echo "Checking status... " $i
echo "Sleeping for two minute..."
sleep 120
let "i++"
done
if [ $(oc get csv --no-headers -n openshift-operators | awk '$(NF)=="Succeeded" { ++count } END { print count }') -ge 11 ]
then
echo "CP4I Subscriptios are Ready."
curl --ssl-reqd \
--url "smtp://smtp.mailtrap.io:2525" \
--user "${MAILTRAP_USER}:${MAILTRAP_PWD}" \
--mail-from cp4i-admin@ibm.com \
--mail-rcpt cp4i-user@ibm.com \
--upload-file - <<EOF
From: CP4I Admin <cp4i-admin@ibm.com>
To: Mailtrap Inbox <cp4i-user@ibm.com>
Subject: CP4I Operators have been installed!
Content-Type: multipart/alternative; boundary="boundary-string"

--boundary-string
Content-Type: text/plain; charset="utf-8"
Content-Transfer-Encoding: quoted-printable
Content-Disposition: inline

Congrats CP4I Operators have been installed.

Inspect it using the commands provided in the repo.
Now you can proceed to configure Monitoring.

Good luck! 

--boundary-string
EOF
echo "Done!"
exit
fi
fi
fi
fi
fi
fi
fi
fi
fi
fi
fi
echo "Something is wrong!"
curl --ssl-reqd \
--url "smtp://smtp.mailtrap.io:2525" \
--user "${MAILTRAP_USER}:${MAILTRAP_PWD}" \
--mail-from cp4i-admin@ibm.com \
--mail-rcpt cp4i-user@ibm.com \
--upload-file - <<EOF
From: CP4I Admin <cp4i-admin@ibm.com>
To: Mailtrap Inbox <cp4i-user@ibm.com>
Subject: CP4I Operators haven't been fully installed!
Content-Type: multipart/alternative; boundary="boundary-string"

--boundary-string
Content-Type: text/plain; charset="utf-8"
Content-Transfer-Encoding: quoted-printable
Content-Disposition: inline

Something is wrong!

Inspect the CP4I Operators status.
Take corrective actions to complete the installation.

Good luck! 

--boundary-string
EOF
echo "Done!"