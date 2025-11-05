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
   scripts/00f-cert-manager-operator-install.sh
   ```
   Confirm the subscription has been completed successfully before moving to the next step running the following command:
   ```
   scripts/00e-cp4i-ckeck-operator-deploy.sh -o cert-manager -n cert-manager-operator
   ```
   You should get a response like this:
   ```
   Check CP4I Operators deployment.
   INFO: Operator Short Name is set to cert-manager
   INFO: Base Namespace is set to cert-manager-operator
   Succeeded
   ```
2. Install Common Services Operator:
   ```
   scripts/00d-cp4i-operators-install.sh -o common-services
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00e-cp4i-ckeck-operator-deploy.sh -o common-services
   ```
   You should get a response like this:
   ```
   Check CP4I Operators deployment.
   INFO: Operator Short Name is set to common-services
   INFO: Base Namespace is set to openshift-operators
   Succeeded
   ```
3. Create namespaces:
   ```
   scripts/02a-cp4i-ns-key-config.sh
   ```
4. Install Platform UI Operator:
   ```
   scripts/00d-cp4i-operators-install.sh -o cp4i
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following commands:
   ```
   scripts/00e-cp4i-ckeck-operator-deploy.sh -o cp4i
   ```
   You should get a response like this:
   ```
   Check CP4I Operators deployment.
   INFO: Operator Short Name is set to cp4i
   INFO: Base Namespace is set to openshift-operators
   Succeeded
   ```
6. Update Platform UI Operator configuration:
   ```
   SUB_NAME=$(oc get deployment ibm-integration-platform-navigator-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');oc patch csv/$SUB_NAME  -n openshift-operators --type="json" --patch-file resources/88a-cp4i-operator-patch.json
   ```
7. Deploy the Platform UI instance:
   ```
   scripts/03a-platform-navigator-inst-deploy.sh -m PoT -n cp4i
   ```
   Confirm the instance has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00g-cp4i-ckeck-instance-deploy.sh -c platformnavigator -i cp4i-navigator -n cp4i
   ```
   Note this will take around 15 minutes, so be patient, and at the end you should get a response like this:
   ```
   Check CP4I Capability instance deployment.
   INFO: Base Namespace is set to cp4i
   INFO: Resource Type is set to platformnavigator
   Ready
   ```
8. Once the Platform UI instance is up and running get the access info:
   ```
   scripts/03b-cp4i-access-info.sh -n cp4i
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

1. Install Asset Repo Operator:
   ```
   scripts/00d-cp4i-operators-install.sh -o asset-repo
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00e-cp4i-ckeck-operator-deploy.sh -o asset-repo
   ```
   You should get a response like this:
   ```
   Check CP4I Operators deployment.
   INFO: Operator Short Name is set to asset-repo
   INFO: Base Namespace is set to openshift-operators
   Succeeded
   ```
2. Deploy the Asset Repo instance:
   ```
   scripts/05-asset-repo-inst-deploy.sh -n cp4i
   ```
   Confirm the instance has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00g-cp4i-ckeck-instance-deploy.sh -c assetrepository -i asset-repo-ai -n cp4i
   ```
   You should get a response like this:
   ```
   Check CP4I Capability instance deployment.
   INFO: Base Namespace is set to cp4i
   INFO: Resource Type is set to assetrepository
   Ready
   ```
3. Post-deployment configuration (optional):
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
   1. Deploy Mail Server:
      ```
      scripts/30a-mailpit-deploy-mail-server.sh
      ```
   2. Connect to Mail Server:
      Navigate to URL and use the credentials to access the UI.
2. Install DataPower Operator:
   ```
   scripts/00d-cp4i-operators-install.sh -o datapower
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00e-cp4i-ckeck-operator-deploy.sh -o datapower 
   ```
   You should get responses like this:
   ```
   Check CP4I Operators deployment.
   INFO: Operator Short Name is set to datapower
   INFO: Base Namespace is set to openshift-operators
   Succeeded
   ```
3. Install APIC Operator:
   ```
   scripts/00d-cp4i-operators-install.sh -o apiconnect
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```  
   scripts/00e-cp4i-ckeck-operator-deploy.sh -o apiconnect
   ```
   You should get responses like these for both of them:
   ```
   Check CP4I Operators deployment.
   INFO: Operator Short Name is set to apiconnect
   INFO: Base Namespace is set to openshift-operators
   Succeeded
   ```
4. Deploy APIC instance with basic configuration:
   ```
   scripts/07d-apic-inst-deploy.sh -z -m POT -n cp4i-apic
   ```
   Confirm the installation completed successfully before moving to the next step running the following commands:
   ```
   scripts/00g-cp4i-ckeck-instance-deploy.sh -c apiconnectcluster -i apim-demo -n cp4i-apic
   ```
   Note this will take almost 30 minutes, so be patient, and at the end you should get a response like this:
   ```
   Check CP4I Capability instance deployment.
   INFO: Base Namespace is set to cp4i-apic
   INFO: Resource Type is set to apiconnectcluster
   Ready
   ```
5. Configure the email server in APIC:
   ```
   scripts/07f-apic-initial-config.sh -n cp4i-apic
   ```
6. Create a Provider Organization for admin user:
   ```
   scripts/07g-apic-new-porg-cs.sh -n cp4i-apic
   ```
7. Populate users in APIC OIDC Registry:
   
   Based on the number of students you configured in step C.1 replace *first-index* and *last-index* in the following command accordingly:
   ```
   scripts/07m-apic-new-users.sh <first-index> <last-index>
   ```
8. Create Provider Orgnaizations for students:
   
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

1. Install App Connect Operator:
   ```
   scripts/00d-cp4i-operators-install.sh -o appconnect
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00e-cp4i-ckeck-operator-deploy.sh -o appconnect
   ```
   You should get a response like this:
   ```
   Check CP4I Operators deployment.
   INFO: Operator Short Name is set to appconnect
   INFO: Base Namespace is set to openshift-operators
   Succeeded
   ```
2. Update App Connect Operator configuration:
   ```
   SUB_NAME=$(oc get deployment ibm-appconnect-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');oc patch csv/$SUB_NAME -n openshift-operators --type="json" --patch-file resources/88b-ace-operator-patch.json
   ```
3. Deploy ACE Dashboard instances:
   
   Based on the number of students you configured in step C.1 replace *first-index* and *last-index* in the following command accordingly:
   ```
   scripts/09a-ace-dashboard-inst-deploy-pot.sh <first-index> <last-index>
   ```
4. Deploy Switch Server instances:
   
   Same as the previous step, replace the two arguments accordingly:
   ```
   scripts/09b-ace-switch-server-inst-deploy-pot.sh <first-index> <last-index>
   ```
5. Deploy Designer Authoring instances:
   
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

1. Install MQ Operator:
   ```
   scripts/00d-cp4i-operators-install.sh -o mq
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00e-cp4i-ckeck-operator-deploy.sh -o mq
   ```
   You should get a response like this:
   ```
   Check CP4I Operators deployment.
   INFO: Operator Short Name is set to mq
   INFO: Base Namespace is set to openshift-operators
   Succeeded
   ```
2. Deploy MQ Queue Manager instance:
   
   Based on the number of students you configured in step C.1 replace *first-index* and *last-index* in the following command accordingly:
   ```
   scripts/10b-qmgr-inst-deploy-pot.sh <first-index> <last-index>
   ```
</details>
&nbsp; 

<details>
<summary>
K) Deploy Event Streams: 
</summary>

1. Install Event Streams Operator:
   ```
   scripts/00d-cp4i-operators-install.sh -o eventstreams
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00e-cp4i-ckeck-operator-deploy.sh -o eventstreams
   ```
   You should get a response like this:
   ```
   Check CP4I Operators deployment.
   INFO: Operator Short Name is set to eventstreams
   INFO: Base Namespace is set to openshift-operators
   Succeeded
   ```
2. Deploy Event Streams instance:
   ```
   scripts/08a-event-streams-inst-deploy.sh -n cp4i-es
   ```
   Confirm the instance has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00g-cp4i-ckeck-instance-deploy.sh -c eventstreams -i es-demo -n cp4i-es
   ```
   Note this will take few minutes, so be patient, and at some point you may see some errors, but at the end you should get a response like this:
   ```
   Check CP4I Capability instance deployment.
   INFO: Base Namespace is set to cp4i-es
   INFO: Resource Type is set to eventstreams
   Ready
   ```
   </details>
&nbsp; 

<details>
<summary>
M) Deploy Event Endpoint Management - EEM (optional): 
</summary>

1. Install EEM Operator:
   ```
   scripts/00d-cp4i-operators-install.sh -o eem
   ```
   Confirm the operator has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00e-cp4i-ckeck-operator-deploy.sh -o eem
   ```
   You should get a response like this:
   ```
   Check CP4I Operators deployment.
   INFO: Operator Short Name is set to eem
   INFO: Base Namespace is set to openshift-operators
   Succeeded
   ```
2. Deploy EEM Manager instance:
   ```
   scripts/19a-eem-manager-inst-deploy.sh -n cp4i-ea -a OIDC
   ```
   Confirm the instance has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00g-cp4i-ckeck-instance-deploy.sh -c eventendpointmanagement -i eem-demo-mgr -n cp4i-ea
   ```
   Note this will take few minutes, so be patient, but at the end you should get a response like this:
   ```
   Check CP4I Capability instance deployment.
   INFO: Base Namespace is set to cp4i-ea
   INFO: Resource Type is set to eventendpointmanagement
   Running
   ```
3. Deploy EEM Gateway instance:
   ```
   scripts/19b-eem-gateway-inst-deploy.sh -n cp4i-ea
   ```
   Confirm the instance has been deployed successfully before moving to the next step running the following command:
   ```
   scripts/00g-cp4i-ckeck-instance-deploy.sh -c eventgateway -i eem-demo-gw -n cp4i-ea
   ```
   Note this will take few minutes, so be patient, but at the end you should get a response like this:
   ```
   Check CP4I Capability instance deployment.
   INFO: Base Namespace is set to tools
   INFO: Resource Type is set to eventgateway
   Running
   ```
</details>
&nbsp; 

Now you are ready to run the PoT for your customer. Good luck!