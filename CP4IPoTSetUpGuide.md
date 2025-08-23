# CP4I Proof of Technology (aka PoT) set up guide.

This repository provides assets to help set up an OCP cluster to be used with 
the **IBM Integration PoT Labs** described in [this repo](https://ibm-cloudintegration.github.io/CP4I-PoT-Public/)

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

1. Set the CP4I version to the latest CD versions to get the latest and gratest features of CP4I and the underlying capabilities, so use the following command:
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
   ```
   scripts/80a-openldap-install.sh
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
   2. Decide how many students you need to set up and replace *first-index* and *last-index* in the following command accordingly:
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
   SUB_NAME=$(oc get deployment cert-manager-operator-controller-manager -n cert-manager-operator --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');if [ ! -z "$SUB_NAME" ]; then oc get csv/$SUB_NAME -n cert-manager-operator --ignore-not-found -o jsonpath='{.status.phase}';fi;echo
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
   oc get catalogsources opencloud-operators -n openshift-marketplace -o jsonpath='{.status.connectionState.lastObservedState}';echo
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
   SUB_NAME=$(oc get deployment/ibm-common-service-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');if [ ! -z "$SUB_NAME" ]; then oc get csv/$SUB_NAME --ignore-not-found -o jsonpath='{.status.phase}';fi;echo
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
   oc get catalogsources ibm-integration-platform-navigator-catalog -n openshift-marketplace -o jsonpath='{.status.connectionState.lastObservedState}';echo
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
   SUB_NAME=$(oc get deployment ibm-integration-platform-navigator-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}');if [ ! -z "$SUB_NAME" ]; then oc get csv/$SUB_NAME --ignore-not-found -o jsonpath='{.status.phase}';fi;echo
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
   oc apply -f instances/$CP4I_VER/common/01-platform-navigator-pot-instance.yaml -n tools
   ```
   Confirm the instance has been deployed successfully before moving to the next step running the following command (note this will take 15 or 20 minutes so be patient):
   ```
   oc get platformnavigator cp4i-navigator -n tools -o jsonpath='{.status.conditions[0].type}';echo
   ```
   You should get a response like this:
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

Now you are ready to run the PoT for your customer. Good luck!