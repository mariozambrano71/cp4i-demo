# CP4I Proof of Technology (aka PoT) set up guide.

This repository provides assets to help set up an OCP cluster to be used with the **IBM Integration PoT Labs** described in [this repo](https://ibm-cloudintegration.github.io/CP4I-PoT-Public/)

<details>
<summary>
A) Provision OCP Cluster in TechZone:
</summary>

1. Navigate to the ***Base OpenShift*** section of the ***TechZone Certified Base Images*** to request an OCP cluster using the **OpenShift VMWare Cluster - UPI - Deployer - V2** environment. You can use [this link](https://techzone.ibm.com/collection/tech-zone-certified-base-images/journey-base-open-shift) to get to the corresponding collection.

   Use the following image as a reference to locate the environment you have to request:

   ![PoT Collection](images/PoT_Collection_UPIDeployer.png)

2. Request OCP cluster using the following values:

   ![PoT Reservation](images/PoT_Reservation_UPIDeployer.png)

3. Wait for the OCP cluster to be ready. This will take around 2 hours, so be patient.

4. Once the cluster is ready get a token to login from your workstation to execute the rest of this guide.
</details>
&nbsp; 

<details>
<summary>
B) Set environment variables and default storage class for your cluster:
</summary>

1. Set the CP4I version to the latest CD versions to get the latest and greatest features of CP4I and the underlying capabilities, so use the following command:
   ```
   export CP4I_VER=CD
   ```
2. Set the OCP type to ODF which is the storage used by the UPI Deployer: 
   ```
   export OCP_TYPE=ODF
   ```
3. Set the proper default storage class for your cluster running the following script:
   ```
   scripts/99-odf-tkz-set-scs.sh
   ```
</details>
&nbsp; 

<details>
<summary>
C) Deploy and Configure OpenLdap and users:
</summary>

1. Install OpenLdap:

   Decide how many students you need to set up and replace *first-index* and *last-index* in the following command accordingly:
   ```
   scripts/80a-openldap-install.sh <first-index> <last-index>
   ```
   Write down the passwords provide by the script because you will use them later on to login to the cluster as proctor and you will share them with the students during the PoT.
   Confirm the deployment has completed successfully before moving to the next step:
   ```
   echo -n -e "\033[1;33m";oc get deployment openldap -n openldap --ignore-not-found -o jsonpath='{.status.conditions[0].type}{": "}{.status.conditions[0].status}';echo -e "\033[0m"
   ```
   You should get a response like this:
   ```
   Available: True
   ```
2. Configure Users:
   1. Set your entitlement key:
      ```
      export ENT_KEY=<my-key>
      ``` 
      If do not have a key available already, you can get the key from the [Container software library](https://myibm.ibm.com/products-services/containerlibrary).
   2. Execute the following script replacing *first-index* and *last-index* based on the number of students you configured in step C.1:
      ```
      scripts/80b-openldap-users-config.sh <first-index> <last-index>
      ```
      Write down the *indexes* because you will use them later on with other commands and it is important they match to avoid problems.
</details>
&nbsp; 

<details>
<summary>
D) Install Platform UI and pre-requisites:
</summary>

1. Install Cert Manager Operator:
   ```
   oc apply -f resources/00-cert-manager-namespace.yaml
   oc apply -f resources/00-cert-manager-operatorgroup.yaml
   oc apply -f resources/00-cert-manager-subscription.yaml
   ```
   Confirm the subscription has been completed successfully before moving to the next step running the following command:
   ```
   SUB_NAME=$(oc get deployment cert-manager-operator-controller-manager -n cert-manager-operator --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');if [ ! -z "$SUB_NAME" ]; then echo -n -e "\033[1;33m$(oc get csv/$SUB_NAME -n cert-manager-operator --ignore-not-found -o jsonpath='{.status.phase}')\033[0m";fi;echo
   ```
   You should get a response like this:
   ```
   Succeeded
   ```
2. Install Common Services Catalog Source:
   ```
   oc apply -f catalog-sources/${CP4I_VER}/02-common-services-catalog-source.yaml
   ```
   Confirm the catalog source has been deployed successfully before moving to the next step running the following command:
   ```
   echo -n -e "\033[1;33m";oc get catalogsources opencloud-operators -n openshift-marketplace -o jsonpath='{.status.connectionState.lastObservedState}';echo -e "\033[0m"
   ```
   You should get a response like this:
   ```
   READY
   ```
3. Create the Common Services namespace:
   ```
   oc create namespace ibm-common-services
   ```
4. Install Common Services Operator:
   ```
   oc apply -f subscriptions/${CP4I_VER}/00-common-service-subscription.yaml
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   SUB_NAME=$(oc get deployment/ibm-common-service-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');if [ ! -z "$SUB_NAME" ]; then echo -n -e "\033[1;33m$(oc get csv/$SUB_NAME --ignore-not-found -o jsonpath='{.status.phase}')\033[0m";fi;echo
   ```
   You should get a response like this:
   ```
   Succeeded
   ```
5. Create namespaces:
   ```
   scripts/02a-cp4i-ns-key-config.sh
   ```
6. Install Platform UI Catalog Source:
   ```
   oc apply -f catalog-sources/${CP4I_VER}/03-platform-navigator-catalog-source.yaml
   ```
   Confirm the catalog source has been deployed successfully before moving to the next step running the following command: 
   ```
   echo -n -e "\033[1;33m";oc get catalogsources ibm-integration-platform-navigator-catalog -n openshift-marketplace -o jsonpath='{.status.connectionState.lastObservedState}';echo -e "\033[0m"
   ```
   You should get a response like this:
   ```
   READY
   ```
7. Install Platform UI Operator:
   ```
   oc apply -f subscriptions/${CP4I_VER}/01-platform-navigator-subscription.yaml
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following commands:
   ```
   SUB_NAME=$(oc get deployment ibm-integration-platform-navigator-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');if [ ! -z "$SUB_NAME" ]; then echo -n -e "\033[1;33m$(oc get csv/$SUB_NAME --ignore-not-found -o jsonpath='{.status.phase}')\033[0m";fi;echo
   ```
   You should get a response like this:
   ```
   Succeeded
   ```
8. Update Platform UI Operator configuration:
   ```
   SUB_NAME=$(oc get deployment ibm-integration-platform-navigator-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');oc patch csv/$SUB_NAME  -n openshift-operators --type="json" --patch-file resources/88a-cp4i-operator-patch.json
   ```
9. Deploy the Platform UI instance:
   ```
   scripts/03a-platform-navigator-inst-deploy-pot.sh
   ```
   Confirm the instance has been deployed successfully before moving to the next step running the following command:
   ```
   echo -n -e "\033[1;33m";oc get platformnavigator cp4i-navigator -n tools -o jsonpath='{.status.conditions[0].type}';echo -e "\033[0m"
   ```
   Note this will take around 15 minutes, so be patient, and at the end you should get a response like this:
   ```
   Ready
   ```
9. Once the Platform UI instance is up and running get the access info:
   ```
   scripts/03b-cp4i-access-info.sh
   ```
   Note the password is temporary and you will be required to change it the first time you log into Platform UI.
</details>
&nbsp; 

<details>
<summary>
E) Configure Keycloak:
</summary>

1. Create UserGroups, Users, and assign Roles:

   Based on the number of students you configured in step C.1 replace *first-index* and *last-index* in the following command accordingly:
   ```
   scripts/80z-keycloak.sh <first-index> <last-index>
   ```
</details>
&nbsp; 

<details>
<summary>
F) Deploy Asset Repo: 
</summary>

1. Install Asset Repo Catalog Source:
   ```
   oc apply -f catalog-sources/${CP4I_VER}/04-asset-repo-catalog-source.yaml
   ```
   Confirm the catalog source has been deployed successfully before moving to the next step running the following command: 
   ```
   echo -n -e "\033[1;33m";oc get catalogsources ibm-integration-asset-repository-catalog -n openshift-marketplace -o jsonpath='{.status.connectionState.lastObservedState}';echo -e "\033[0m"
   ```
   You should get a response like this:
   ```
   READY
   ```
2. Install Asset Repo Operator:
   ```
   oc apply -f subscriptions/${CP4I_VER}/02-asset-repo-subscription.yaml
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   SUB_NAME=$(oc get deployment ibm-integration-asset-repository-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');if [ ! -z "$SUB_NAME" ]; then echo -n -e "\033[1;33m$(oc get csv/$SUB_NAME --ignore-not-found -o jsonpath='{.status.phase}')\033[0m";fi;echo
   ```
   You should get a response like this:
   ```
   Succeeded
   ```
3. Deploy the Asset Repo instance:
   ```
   scripts/05-asset-repo-inst-deploy.sh
   ```
   Confirm the instance has been deployed successfully before moving to the next step running the following command:
   ```
   echo -n -e "\033[1;33m";oc get assetrepository asset-repo-ai -n tools -o jsonpath='{.status.phase}';echo -e "\033[0m"
   ```
   You should get a response like this:
   ```
   Ready
   ```
4. Post-deployment configuration (optional):
   1. Navigate to the Asset Repo instance from Platform UI clicking on the instance name as shown below:
      ![Asset Repo Image 0](images/Asset-Repo-Access.png)
   2. From the main page select the `Remotes` tab and click `Add Remote` as shown below:
      ![Asset Repo Image 1](images/Asset-Repo-Remote.png)
   3. In the next page scroll all the way down and select `Select All` as shown below:
      ![Asset Repo Image 2](images/Asset-Repo-Types.png)
      Note at the moment not all the asset types are available in the repo but we are ready for future enhancements.
   4. Now scroll up again and enter the name of the remote repo, for instance `JGR CP4I Demo Assets` and then enter the `Git URL` "https://github.com/gomezrjo/cp4idemo" and then click "Create Remote" as shown below:
      ![Asset Repo Image 3](images/Asset-Repo-Create.png)
      You can add your own repo following the same process.
</details>
&nbsp; 

<details>
<summary>
G) Deploy APIC: 
</summary>

1. Install Mail Server (mailpit):
   1. Create namespace:
      ```
      oc new-project mailpit
      ```
   2. Deploy Mail Server:
      ```
      scripts/30a-mailpit-deploy-mail-server.sh
      ```
      Confirm the mail server has been deployed successfully before moving to the next step running the following command:
      ```
      echo -n -e "\033[1;33m";oc get deployment mailpit -n mailpit -o jsonpath='{.status.conditions[0].type}{": "}{.status.conditions[0].status}';echo -e "\033[0m"
      ```
      You should get a response like this:
      ```
      Available: True
      ```
   3. Create Mail Server Service and Route:
      ```
      oc apply -f resources/30b-mailpit-services.yaml
      oc apply -f resources/30c-mailpit-route.yaml
      ```
   4. Get Mail Server UI URL:
      ```
      echo -e "\033[1;33mhttp://$(oc get route mailpit-ui -n mailpit -o jsonpath='{.status.ingress[0].host}')\033[0m"
      ```
   5. Connect to Mail Server:
      Navigate to URL and use the credentials to access the UI.
2. Install DataPower Catalog Source:
   ```
   oc apply -f catalog-sources/${CP4I_VER}/05-datapower-catalog-source.yaml
   ```
   Confirm the catalog source has been deployed successfully before moving to the next step running the following command: 
   ```
   echo -n -e "\033[1;33m";oc get catalogsources ibm-datapower-operator-catalog -n openshift-marketplace -o jsonpath='{.status.connectionState.lastObservedState}';echo -e "\033[0m"
   ```
   You should get a response like this:
   ```
   READY
   ```
3. Install DataPower Operator:
   ```
   oc apply -f subscriptions/${CP4I_VER}/03-datapower-subscription.yaml 
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   SUB_NAME=$(oc get deployment datapower-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');if [ ! -z "$SUB_NAME" ]; then echo -n -e "\033[1;33m$(oc get csv/$SUB_NAME --ignore-not-found -o jsonpath='{.status.phase}')\033[0m";fi;echo 
   ```
   You should get responses like this:
   ```
   Succeeded
   ```
4. Install APIC Catalog Source:
   ```
   oc apply -f catalog-sources/${CP4I_VER}/07-api-connect-catalog-source.yaml
   ```
   Confirm the catalog source has been deployed successfully before moving to the next step running the following command: 
   ```
   echo -n -e "\033[1;33m";oc get catalogsources ibm-apiconnect-catalog -n openshift-marketplace -o jsonpath='{.status.connectionState.lastObservedState}';echo -e "\033[0m"
   ```
   You should get a response like this:
   ```
   READY
   ```
5. Install APIC Operator:
   ```
   oc apply -f subscriptions/${CP4I_VER}/04-api-connect-subscription.yaml 
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```  
   SUB_NAME=$(oc get deployment ibm-apiconnect -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');if [ ! -z "$SUB_NAME" ]; then echo -n -e "\033[1;33m$(oc get csv/$SUB_NAME --ignore-not-found -o jsonpath='{.status.phase}')\033[0m";fi;echo 
   ```
   You should get responses like these for both of them:
   ```
   Succeeded
   ```
6. Deploy APIC instance with basic configuration:
   ```
   scripts/07d-apic-inst-deploy-pot.sh
   ```
   Confirm the installation completed successfully before moving to the next step running the following commands:
   ```
   echo -n -e "\033[1;33m";oc get APIConnectCluster apim-demo -n tools -o jsonpath='{.status.phase}';echo -e "\033[0m"
   ```
   Note this will take almost 30 minutes, so be patient, and at the end you should get a response like this:
   ```
   Ready
   ```
7. Configure the email server in APIC:
   ```
   scripts/07f-apic-initial-config.sh
   ```
8. Create a Provider Organization for admin user:
   ```
   scripts/07g-apic-new-porg-cs.sh
   ```
9. Populate users in APIC OIDC Registry:
   
   Based on the number of students you configured in step C.1 replace *first-index* and *last-index* in the following command accordingly:
   ```
   scripts/07m-apic-new-users.sh <first-index> <last-index>
   ```
10. Create Provider Orgnaizations for students:
   
      Same as in the previous step, replace *first-index* and *last-index* in the following command accordingly:
      ```
      scripts/07n-apic-new-porg-pot.sh <first-index> <last-index>
      ```
</details>
&nbsp; 

<details>
<summary>
H) Configure Provider Organization per student (partial manual process):
</summary>

1. Create Catalog and Enable Developer Portal:
   1. Configure Catalog and Dev Portal:

      Based on the number of students you configured in step C.1 replace *student-number* in the following command accordingly:
      ```
      scripts/14b-apic-config-catalogs-pot.sh <student-number>
      ```
   2. Get Token to complete script:
      1. Type "n" and hit "Enter" in the message you are presented in the terminal from previous step. The message will be similar to the following with your own host name:
         ```
         Please copy and paste the url https://apim-demo-mgmt-api-manager-tools.apps.68a87c8c461b5497ae78c6be.ap1.techzone.ibm.com/manager/auth/manager/sign-in/?from=TOOLKIT to a browser to start the authentication process.
         Do you want to open the url in default browser? [y/n]:
         ```
      2. Copy the URL as instructed.
      3. Without closing the terminal, open an **incognito** or **private** window in your browser of choice and paste the URL you copied in the previous step.
      4. Click on "Cloud Pak User Registry" in the page you are presented to get to the login page. See image for reference: 
         ![APIC Manager Access](images/APIC_Manager_Access.png)
      5. Grab the student credentials you got in step C.1, enter them and clock the *Log in* button as shown in the image:
         ![APIC Manager Login](images/APIC_Manager_Login.png)
      6. Click the *Copy" button to get the token you are presented. See image for reference:
         ![APIC Manager Token](images/APIC_Manager_Token.png)
      7. Go back to the terminal and paste the token and type "Enter" to complete the script:
         ```
         API Key? xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
         ```
   3. Navigate to the *mailpit* UI in a regular window of your browser and wait for the email notification from APIC to confirm the Dev Portal is ready. See image for reference:
      ![Mailpit Notification](images/Mailpit_Notification.png)
   4. Click on the entry in the *mailpit* UI to open the email to confirm everything is OK checking the email is associated with the student you are configuring.
   5. Click on the link included in the email to reset the *admin* password for the student's portal. See image for reference:
      ![Mailpit Email Detail](images/Mailpit_Email_Detail.png)
   6. Click the "Sign-in" button in the page you are presented to proceed. See image for reference:
      ![APIC DevPortal Reset Password](images/APIC_DevPortal_ResetPwd.png)
   7. Enter the password for *admin* following the guidelines in the page and click "Submit". See image for reference:
      ![APIC DevPortal Change Password](images/APIC_DevPortal_ChangePwd.png)
      The Catalog and Dev Portal have been created. You can close the browse and move to the next step.
2. Configure Consumer Organization:

   Replace the "student-number" argument by the same value you used in the previous step:
   ```
   scripts/14c-apic-new-consumer-org-pot.sh <student-number>
   ```
   Follow the same steps as the previous section to get the token required to complete the script using a new tab in the same **incognito** or **private** window of the browser you used before. Note this time you will not be asked to enter the credentials since you are using the same browser.
   
   Once you complete the steps you can close the **incognito** or **private** window to get ready for the next student if needed.
3. Get Dev Portal info:
   Same as previous step, replace "student-number" accordingly:
   ```
   scripts/14f-apic-ptl-access-info.sh <student-number>
   ```
   Write down the information to share with students during the PoT.
</details>
&nbsp; 

<details>
<summary>
I) Deploy App Connect: 
</summary>

1. Install App Connect Catalog Source:
   ```
   oc apply -f catalog-sources/${CP4I_VER}/10-app-connect-catalog-source.yaml 
   ```
   Confirm the catalog source has been deployed successfully before moving to the next step running the following command: 
   ```
   echo -n -e "\033[1;33m";oc get catalogsources appconnect-operator-catalogsource -n openshift-marketplace -o jsonpath='{.status.connectionState.lastObservedState}';echo -e "\033[0m"
   ```
   You should get a response like this:
   ```
   READY
   ```
2. Install App Connect Operator:
   ```
   oc apply -f subscriptions/${CP4I_VER}/07-app-connect-subscription.yaml
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   SUB_NAME=$(oc get deployment ibm-appconnect-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');if [ ! -z "$SUB_NAME" ]; then echo -n -e "\033[1;33m$(oc get csv/$SUB_NAME --ignore-not-found -o jsonpath='{.status.phase}')\033[0m";fi;echo
   ```
   You should get a response like this:
   ```
   Succeeded
   ```
3. Update App Connect Operator configuration:
   ```
   SUB_NAME=$(oc get deployment ibm-appconnect-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');oc patch csv/$SUB_NAME -n openshift-operators --type="json" --patch-file resources/88b-ace-operator-patch.json
   ```
4. Deploy ACE Dashboard instances:
   
   Based on the number of students you configured in step C.1 replace *first-index* and *last-index* in the following command accordingly:
   ```
   scripts/09a-ace-dashboard-inst-deploy-pot.sh <first-index> <last-index>
   ```
5. Deploy Switch Server instances:
   
   Same as the previous step, replace the two arguments accordingly:
   ```
   scripts/09b-ace-switch-server-inst-deploy-pot.sh <first-index> <last-index>
   ```
6. Deploy Designer Authoring instances:
   
   Same as the previous two step, replace the arguments accordingly:
   ```
   scripts/09c-ace-designer-inst-deploy-pot.sh <first-index> <last-index>
   ```
</details>
&nbsp; 

<details>
<summary>
J) Deploy Enterprise Messaging - MQ: 
</summary>

1. Install MQ Catalog Source:
   ```
   oc apply -f catalog-sources/${CP4I_VER}/09-mq-catalog-source.yaml 
   ```
   Confirm the catalog source has been deployed successfully before moving to the next step running the following command: 
   ```
   echo -n -e "\033[1;33m";oc get catalogsources ibmmq-operator-catalogsource -n openshift-marketplace -o jsonpath='{.status.connectionState.lastObservedState}';echo -e "\033[0m"
   ```
   You should get a response like this:
   ```
   READY
   ```
2. Install MQ Operator:
   ```
   oc apply -f subscriptions/${CP4I_VER}/06-mq-subscription.yaml
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   SUB_NAME=$(oc get deployment ibm-mq-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');if [ ! -z "$SUB_NAME" ]; then echo -n -e "\033[1;33m$(oc get csv/$SUB_NAME --ignore-not-found -o jsonpath='{.status.phase}')\033[0m";fi;echo
   ```
   You should get a response like this:
   ```
   Succeeded
   ```
3. Deploy MQ Queue Manager instance:
   
   Based on the number of students you configured in step C.1 replace *first-index* and *last-index* in the following command accordingly:
   ```
   scripts/10b-qmgr-inst-deploy-pot.sh <first-index> <last-index>
   ```
</details>
&nbsp; 

Now you are ready to run the PoT for your customer. Good luck!