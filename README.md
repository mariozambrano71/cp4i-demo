# IBM Cloud Pak for Integration end to end demonstration

This document describes multiple use cases that highlight the multi-style integration patterns needed by an Integration Specialist to implement a digital transformation initiative that showcase the value Cloud Pak for Integration can provide.

In this case a customer has a system of record that has used for many years which was designed to work with MQ to process requirements, and now they want to extend the application to expose an API in a asecure way as part of their mobile app.

But the requirement doesn't end there, they are also implementing a new CRM system as a Service and they want to keep both systems in sync without having to modify the original system of record.

Additionally as part of their digital transformation initiative they want to stay closer to their clients and they want to send email notifications when the client is taking certain actions in their mobile app. To support this strategy, the enterprise architecture team wants to implement an event backbone, as part of their event driven architecture.

The following diagram provides a high level view of the scenario:

![CP4I Demo Image 0](images/CP4I_MultiStyle_DemoScenario.png)

In order to implement this demo you will need to deploy an instance of each one of the following components in your OCP Cluster:

* API Connect Cluster
* Event Streams Cluster
* Queue Manager
* App Connect Enterprise Integration Servers

The following diagram provides a high level implementation view of the scenario with the core capabilities:

![CP4I Demo Image 1](images/CP4I_MultiStyle_HighLevelView.png)

To demonstrate the added value capabilities provided by CP4I you will deploy an instance of the following components in your OCP Cluster:

* Platform UI (formerly known as Platform Navigator)
* Automation Foundation Assets (formerly known as Asset Repository)
* Operations Dashboard

To use this guide you will need to clone this repo to your workstation alongside with the `cp4i-ace-artifacts` repo located [here](https://github.ibm.com/joel-gomez/cp4i-ace-artifacts) that includes the App Connect Integrations.

Additionally you will need to have installed the following tools in your workstation:

* [oc cli](https://docs.openshift.com/container-platform/4.8/cli_reference/openshift_cli/getting-started-cli.html)
* zip
* keytool
* openssl
* [jq](https://stedolan.github.io/jq/)
* [apic cli](https://www.ibm.com/docs/en/api-connect/10.0.x?topic=configuration-installing-toolkit)

Note some of the tools will be available after you deploy an instance of the capability you are workimng on. And you also need an account in the folllowing email service to configure APIC:

* [mailtrap](https://mailtrap.io/)

And as part of the App Connect demosntration you will also need to have a SafesForce Developer Account. And in case you want to use the integration that uses the Event End Point Management Gateway you will also need the following tools in your workstation:

* [ACE for Developers](https://www.ibm.com/docs/en/app-connect/12.0?topic=enterprise-download-ace-developer-edition-get-started)
* [podman](https://podman.io/getting-started/installation)

The demo also enables the configuration to access the Queue Manager from ourside the cluster using MQ Explorer, and optionally from an application using the MQI API. If you want to use this part of the demo you will need to have at least the MQ Client install in your workstation.

Lastly, this guide assumes you already have an OCP cluster with the right version and capacity (v4.10.x and at least 80 vCPUs, i.e. 5 worker nodes 16 vCPUs each) up and running on IBM Cloud, either in your own account or via [TechZone](https://techzone.ibm.com/environments). And that you are already logged into your OCP cluster.

Based on where you have deployed your OCP cluster you will need to set up an environment vairiabe to use the proper `storage classes` when deploying the instances. The two option available at the moment are ROKS and ODF, so use one of the following commnands to set the environment variable to match your environment:

```
export OCP_TYPE=ROKS
or 
export OCP_TYPE=ODF
```

To select which version you want to deploy set up the correspponding environment variable. The options available are the latest LTS and CD versions, so use one of the following commands:

```
export CP4I_VER=2022.2
or
export CP4I_VER=2022.4
```

Before you start you can check you have the tools used by this repo running the following script:

```
scripts/00-cp4i-prereq-vaidation.sh
```

We'll follow the GitOps framework in the installation process, so you will need one namespace called `tools` where you will deploy the different capabilities. You can create the namespaces the way you want or you can use the following script which also creates the secret for the `ibm entitlement key`:

```
export ENT_KEY=<my-key>
scripts/01-cp4i-ns-key-config.sh
```

Then we will continue with the **Infrastructure** layer installing the operators we will use for the demo. To do so, you will enable the IBM Catalog Source in your cluster. Once you login into the cluster run the following command:

```
oc apply -f catalog-sources/${CP4I_VER}/00-cp4i-catalog-sources.yaml
```

Validate the catalog sources have been added successfully using the following command:

```
oc get catalogsource -n openshift-marketplace
```

You should have a response like this:

```
NAME                                           DISPLAY                                                  TYPE   PUBLISHER   AGE
appconnect-operator-catalogsource              ibm-appconnect-5.0.1                                     grpc   IBM         21m
aspera-operators                               ibm-aspera-hsts-operator-1.5.2                           grpc   IBM         21m
certified-operators                            Certified Operators                                      grpc   Red Hat     76m
cloud-native-postgresql-catalog                ibm-cloud-native-postgresql-4.0.9                        grpc   IBM         21m
community-operators                            Community Operators                                      grpc   Red Hat     76m
ibm-apiconnect-catalog                         ibm-apiconnect-4.0.1                                     grpc   IBM         21m
ibm-cloud-databases-redis-operator-catalog     ibm-cloud-databases-redis-1.5.3                          grpc   IBM         21m
ibm-datapower-operator-catalog                 ibm-datapower-operator-1.6.4-linux-amd64                 grpc   IBM         21m
ibm-eventstreams-catalog                       ibm-eventstreams-1.6.6                                   grpc   IBM         21m
ibm-integration-asset-repository-catalog       ibm-integration-asset-repository-1.5.2-linux-amd64       grpc   IBM         21m
ibm-integration-operations-dashboard-catalog   ibm-integration-operations-dashboard-2.6.3-linux-amd64   grpc   IBM         21m
ibm-integration-platform-navigator-catalog     ibm-integration-platform-navigator-1.7.3                 grpc   IBM         21m
ibmmq-operator-catalogsource                   ibm-mq-2.0.4                                             grpc   IBM         21m
opencloud-operators                            ibm-cp-common-services-1.15.5                            grpc   IBM         21m
redhat-marketplace                             Red Hat Marketplace                                      grpc   Red Hat     76m
redhat-operators                               Red Hat Operators                                        grpc   Red Hat     76m
```

Once you confirm the catalog sources are available you can proceed to install the CP4I operators running the following script. The script will track the progress and it will send you an email to your *mailtrap* inbox when the operators are ready or in case any problem is detected, for that you need to set the environment variables with your *mailtrap* account as shown below.

```
export MAILTRAP_USER=<my-mailtrap-user>
export MAILTRAP_PWD=<my-mailtrap-pwd>
scripts/02-cp4i-apply-subscriptions.sh
```

Once you get the email or if you want to check manually run the following command:

```
oc get csv -n openshift-operators
```

And you should get the following response with all the operators listed:

```
NAME                                          DISPLAY                                                                                        VERSION   REPLACES                                      PHASE
datapower-operator.v1.6.4                     IBM DataPower Gateway                                                                          1.6.4     datapower-operator.v1.6.3                     Succeeded
ibm-apiconnect.v3.0.0                         IBM API Connect                                                                                3.0.0                                                   Succeeded
ibm-appconnect.v5.0.1                         IBM App Connect                                                                                5.0.1     ibm-appconnect.v5.0.0                         Succeeded
ibm-aspera-hsts-operator.v1.5.2               IBM Aspera HSTS                                                                                1.5.2     ibm-aspera-hsts-operator.v1.5.1               Succeeded
ibm-cloud-databases-redis.v1.5.3              IBM Operator for Redis                                                                         1.5.3     ibm-cloud-databases-redis.v1.5.2              Succeeded
ibm-common-service-operator.v3.19.5           IBM Cloud Pak foundational services                                                            3.19.5    ibm-common-service-operator.v3.19.4           Succeeded
ibm-eventstreams.v3.0.5                       IBM Event Streams                                                                              3.0.5     ibm-eventstreams.v3.0.4                       Succeeded
ibm-integration-asset-repository.v1.5.2       IBM Automation Foundation assets (previously IBM Cloud Pak for Integration Asset Repository)   1.5.2                                                   Succeeded
ibm-integration-operations-dashboard.v2.6.3   IBM Cloud Pak for Integration Operations Dashboard                                             2.6.3     ibm-integration-operations-dashboard.v2.6.2   Succeeded
ibm-integration-platform-navigator.v6.0.3     IBM Cloud Pak for Integration                                                                  6.0.3     ibm-integration-platform-navigator.v6.0.2     Succeeded
ibm-mq.v2.0.4                                 IBM MQ                                                                                         2.0.4     ibm-mq.v2.0.3                                 Succeeded
```

Once you have verified all the operators have been installed we will work on the **Services** layer and
you can proceed to create the instance for each capability we will use in the demo, but before you do that, you may want to enable monitoring for the CP4I capabilities in your cluster. If you want to do that use the following command, otherwise go to the next step.

```
oc apply -f resources/01-monitoring-config.yaml
```

The first service we will create is the Platform UI instance. You can use the following script which also installs the License Service. 

```
scripts/03a-platform-navigator-inst-deploy.sh
```

Note that this step will also install the required common services, so it can take up to one hour to get the Platform UI ready. 

If you want to check the progress manually you can run the following command:

```
oc get platformnavigator -n tools
```

Once you receive the email or you get the following response from the previous command you can move to the next step:

```
NAME             REPLICAS   VERSION      READY   LASTUPDATE   AGE
cp4i-navigator   3          2022.2.1-3   True    33s          43m
```

The rest of the activities are executed from the *cli* but if you want to access the Platform UI to track the progress you can use the following script to get the URL and credentials.

```
scripts/03b-cp4i-access-info.sh
```

If you plan to demo License Service you will need to deploy an instance of License Reporter in order to show data via the dashboard. To do so, run the following script once Platform UI is up and running, otherwise go to the next step.

```
scripts/04-license-reporter-inst-deploy.sh
```

Confirm License Reported has been deployed successfully running the following commnand:

```
oc get pods -n ibm-common-services | grep ibm-license-service-reporter-instance
```

You will get a response like this:

```
ibm-license-service-reporter-instance-85dd967d7-bfr8m   3/3     Running     0             17h
```

Now you can deploy an instance of the Asset Repository and Operations Dashboard using the following scripts:

```
scripts/05-asset-repo-inst-deploy.sh
scripts/06-operations-dashboard-inst-deploy.sh
```

Once each instance is deployed you will get an email. To confirm both components have been installed successfully you can use the following commands:

```
oc get assetrepository -n tools
oc get operationsdashboard -n tools
```

Once they have been installed successfully you will see the following response for each command and you can proceed to the next step.

```
NAME            PHASE   VERSION      AGE
asset-repo-ai   Ready   2022.2.1-2   21m
```

```
NAME         PHASE   AGE   RESOLVEDVERSION   REPLICAS   CUSTOMIMAGES   READY
od-tracing   Ready   13m   2022.2.1-3-lts    0          false
```

Now you can go ahead and deploy API Connect using the following script:

```
scripts/07a-apic-inst-deploy.sh
```

The deployment will take around 45 minutes, and once again you will receive an email when things are ready to continue. You can also monitor the progress using the following command:

```
oc get apiconnectcluster -n tools
```

Since we have enabled tracing the deployment won't finish until you register the APIC Gateway with Operations Dashboard. The registration request will be submitted as part of the API Gateway deployment.  You can check the status with the following command:

```
oc get gatewaycluster -n tools
```
 
And you will get a response like this:

```
NAME           READY   STATUS    VERSION    RECONCILED VERSION   AGE
apim-demo-gw   1/2     Pending   10.0.5.1                        8m23s
```
 
Once you get the previous response or you get the email notification, execute the following command to create a secret template:

```
oc create secret generic icp4i-od-store-cred -n tools --from-literal=icp4i-od-cacert.pem="empty" --from-literal=username="empty" --from-literal=password="empty" --from-literal=tracingUrl="empty"
```

And then run the following script to complete the registration

```
scripts/07b-apic-od-registration.sh
```

Now you can use the following script to monitor the progress and get an email when APIC is ready:

```
scripts/07c-apic-deploy-progress.sh
```

You can also check the progress manually using the commands mentioned above. After sometime when you receive the new email, you will see the API Gateway in `Running` state as shown below.

```
NAME           READY   STATUS    VERSION    RECONCILED VERSION   AGE
apim-demo-gw   2/2     Running   10.0.5.1   10.0.5.1-2248        16m
```

And you should also get the following response for the whole API Connect Cluster showing a `Ready` state:

```
NAME        READY   STATUS   VERSION    RECONCILED VERSION   AGE
apim-demo   9/9     Ready    10.0.5.1   10.0.5.1-2248        69m
```

Once the instance is up and running execute the following commands to complete the inital configuration and the creation of the Provider Organization associated with the `admin` user.

```
scripts/07d-apic-initial-config.sh
scripts/07e-apic-new-porg.sh
```

Note: At the time of writting the APIC Operatir only supports DP v10.5.0.2, so you will see a message saying that there is a newer version available for DP. You can ignore the message it won't affect the demo.

Now that APIC is up and running, let's proceed to install Event Streams. Use the following script:

```
scripts/08a-event-streams-inst-deploy.sh
```

You will receive an email when the instance is ready, or you can check the progress of the deployment manually using the following command:

```
oc get eventstreams -n tools
```

After few minutes you will receive an email and you can confirm with a message like this:

```
NAME      STATUS
es-demo   Ready
```

Once Event Streams is up and running we will perform the initial configuration to define the `topics` and `user` we will use in the demonstration. Run the following command:

```
oc apply -f resources/02a-es-initial-config.yaml
```

Now we will enable `Kafka Connect` to show the integration between *Event Streams* and *MQ* running the following script:

```
scripts/08c-event-streams-kafka-connect-config.sh
```

Confirm the instance is up and running executuing the following command

```
oc get kafkaconnects -n tools
```

You will get a response like this:

```
NAME                  DESIRED REPLICAS   READY
jgr-connect-cluster   1                  True
```

In this case I have preconfigured the `Kafka Connect` instance with the *MQ Source* plugin that we will configure once the *Queue Manager* is ready and I have uploaded the image to [Quay](https://quay.io/) for simplicity, but if you want to create your own image I have included the Docker file as well as the *MQ Source* plugin in the *Extras* folder.

If you want to provide a REST API for integrating HTTP based client applications with your Event Streams cluster run the following script to enable the Kafka Bridge otherwise go to the next step.

```
scripts/08d-event-streams-kafka-bridge-config.sh
```

Confirm the Kafka Bridge was successfully deploy running the following commnd:

```
oc get kafkabridge -n tools
```

You will get a response like this:

```
NAME                 DESIRED REPLICAS   READY
jgr-es-demo-bridge   1                  True
```

Technically speaking we only need App Connect Integration Servers to run the demonstration, but to provide a complete user experience we will also deploy the Dashboard and the Designer Authoring tool alongside with a Switch Server to talk about the `callable flow` functionality as part of the **Services** layer. You can use the following scripts:

```
scripts/09a-ace-dashboard-inst-deploy.sh
scripts/09b-ace-switch-server-inst-deploy.sh
scripts/09c-ace-designer-inst-deploy.sh
```

After few minutes you will receive the corresponding emial, or you can run the following commands manually to confirm the deployments succeded:

```
oc get dashboard -n tools
oc get switchserver -n tools
oc get designerauthoring -n tools
```

You will get responses like these showing a `Ready` status for each instance:

```
NAME            RESOLVEDVERSION   REPLICAS   CUSTOMIMAGES   STATUS   URL                                                                                                                                                                      AGE
ace-dashboard   12.0.6.0-r1-lts   1          false          Ready    https://cpd-tools.itzroks-270007kcnp-k0rbj2-6ccd7f378ae819553d37d5f2ee142bd6-0000.us-east.containers.appdomain.cloud/integration/run/integrations/tools/ace-dashboard/   13m
```

```
NAME                RESOLVEDVERSION   CUSTOMIMAGES   STATUS   AGENTCONFIGURATIONNAME     AGE
ace-switch-server   12.0.6.0-r1-lts   false          Ready    ace-switch-server-agentx   98s
```

```
NAME              RESOLVEDVERSION   URL                                                                                                                                                                           CUSTOMIMAGES   STATUS   AGE
ace-designer-ai   12.0.6.0-r1-lts   https://cpd-tools.itzroks-270007kcnp-k0rbj2-6ccd7f378ae819553d37d5f2ee142bd6-0000.us-east.containers.appdomain.cloud/integration/design/integrations/tools/ace-designer-ai/   false          Ready    6m9s
```

At this point once the auxiliary App Connect capabilities have been deployed we have the **Infrastructure** and **Services** layers ready, so we can proceed to work on the **Application** layer. We will start creating the Queue Manager instance.

In order to enable external communication to the Queue Manager we will create the minimum required objects running the following script. Note it will include a trust store to be used by the MQ Explorer that you will need to install separately, but you will need to uncomment some commands if you plan to use an application using the MQI before running the script.

```
scripts/10a-qmgr-pre-config.sh
```

We will use a ConfigMap to inject the objects needed for the demo environment. Use the following command to create the corresponding object:

```
oc apply -f resources/03c-qmgr-mqsc-config.yaml
```

If you review the ConfigMap you will notice we have disabled security for simplicity, but most importantly we have enabled `mq streaming` to highlight this new feature during the demonstration.

Once the ConfigMap has been created you can deploy the Queue Manager instance with the following script:

```
scripts/10b-qmgr-inst-deploy.sh
```

Note the yaml file shows how to use annotations to let License Service know this is a Queue Manager that is used by ACE and therefore it won't consume VPCs. Additionally, the instance uses Native HA to show this functionality during the demonstration. Additionally the deployment enables tracing, but since we are using the same namespace there is no need to register again with Operations Dashboard. You only need to register once per namespace.

To manually check the progress of the deployment you can use the following command:

```
oc get queuemanager -n tools
```

After a few miutes you should receive an email that you can validate checking you get the following response with phase in `Running` state:

```
NAME        PHASE
qmgr-demo   Running
```

Once the queue manager is up and running and registered with the Operations Dashboard you can create a CCDT in case you need to show how to integrate an application running outside the cluster with a queue manager. To do so run the following script, just note it requires to have at least the MQ Client installed in your workstation and you should have updated the pre configuration script to create the corresponding certificates, otherwise you can skip this step, it won't affect the rest of the demo.

```
scripts/10c-qmgr-post-config.sh
```

Now that the queue manager is ready we will complete the configuration of the *MQ Source* connector as part of `Kafka Connect` running the following command:

```
oc apply -f resources/02b-es-mq-source.yaml
```

You can check the connector is ready running the following command:

```
oc get kafkaconnector -n tools
```

And you will get a response like this:

```
NAME        CLUSTER               CONNECTOR CLASS                                           MAX TASKS   READY
mq-source   jgr-connect-cluster   com.ibm.eventstreams.connect.mqsource.MQSourceConnector   1           True
```

We can proceed to work with the Integrations that we will use during the demonstration via Integration Servers. But first we need to start deploying the supporting Configurations.

For automation purposes we are going to deploy BAR files directly. They are located in a public repo since at the time of writting of this guide an enterprise repo is not supported by App Connect due to the authentication requirements. You do not to clone this repo, but if you want to take a look, the repo is located [here](https://github.com/gomezrjo/cp4idemo).

Let's start creating the BARAuth Configuration that we will use for each deployment running the following script

```
scripts/11-ace-config-barauth-github.sh
```

Followed by the corresponding MQ Policy and Designer SalesForce account to allow the integrations to connect to the queue manager we deployed before as well as SalesForce. You can use the following scripts

```
scripts/12-ace-config-policy-mq.sh
export SF_USER=<my-sf-user>
export SF_PWD=<my-sf-pwd>
export SF_CLIENT_ID=<my-sf-client-id>
export SF_CLIENT_SECRET=<my-sf-client-secret>
export SF_LOGIN_URL=<my-sf-login-url>
scripts/13-ace-config-accounts-sf.sh
```

Now that we have the dependencies we can deploy the Integration Servers with the Integrations directly related with the API. Run the following commands

```
oc apply -f instances/${CP4I_VER}/common/10-ace-is-mqapi-prem-trace-instance.yaml
oc apply -f instances/${CP4I_VER}/common/11-ace-is-mqapi-dflt-instance.yaml
oc apply -f instances/${CP4I_VER}/common/12-ace-is-designer-sfleads-instance.yaml
```

After a few minutes you can use the following command to confirm the deployments completed successfully:

```
oc get integrationservers -n tools
```

And you should get a response like this shown the Integration Servers in `Ready` state:

```
NAME                       RESOLVEDVERSION   REPLICAS   AVAILABLEREPLICAS   CUSTOMIMAGES   STATUS   AGE
ace-designer-ai-designer   12.0.6.0-r1-lts   1          1                   false          Ready    48m
jgr-designer-sfleads       12.0.6.0-r1-lts   1          1                   false          Ready    10m
jgr-mqapi-dflt             12.0.6.0-r1-lts   1          1                   false          Ready    10m
jgr-mqapi-prem             12.0.6.0-r1-lts   1          1                   false          Ready    10m
```

Now that the Integration end points are ready we can proceed to publish the Product and API associated with the Integration in APIC to demonstrate the API Management capabilities. Run the following commands:

```
scripts/14a-apic-create-apis-draft.sh
scripts/14b-apic-config-catalogs-publish-apis.sh
export APPDEV_PWD=<my-user-pwd>
scripts/14c-apic-new-consumer-org.sh
scripts/14d-apic-create-apps-subscription.sh
```

Note the second script will also enable the `Developer Portal` in the `Sandbox` catalog and it will create a second catalog called `Demo` with its corresponding `Developer Portal`. You will need to reset the password for the `admin` user in both catalogs once you receive the corresponding emails in your `mailtrap` inbox.

Additionally, the third script will create a `Consumer Organization` called *AppDev* and the associated user that you can use from the `Developer Portal`. The user is *andre* with the password you defined in the environment variable *APPDEV_PWD*. The fourth script will create  two `Apps` called *CP4I Dflt App* and *CP4I Prem App* tht will be used with the Rest API and another `App` called *CP4I Demo App* that we will use with the `AsyncAPI` and this will have the corresponding subscription.  

Since the demo scenario uses Event Streams we will need to create few additional *Configurations*, including a Policy, the Credentials (SetDBParms)  and a TrustStore since we are using a secure connection based on SCRAM to connect to Event Streams. To do so you can use the following scripts 

```
scripts/15a-ace-config-policy-es-scram.sh
scripts/15b-ace-config-setdbparms-es-scram.sh
scripts/15c-ace-config-truststore-es.sh
```

Now we'll deploy the rest of the micro-integrations and the required *Configurations* to complete the demo scenario, including a `User Defined Policy` and those needed to integrate with the *mailtrap* server. To do so use the following scripts and commands

```
oc apply -f instances/${CP4I_VER}/common/13-ace-is-mqfwd-event-trace-instance.yaml
oc apply -f instances/${CP4I_VER}/common/14-ace-is-mock-backend-instance.yaml
scripts/16-ace-config-policy-udp.sh
scripts/17a-ace-config-policy-email.sh
scripts/17b-ace-config-setdbparms-email.sh
```

The last micro-integration involves a kafka consumer node to demonstrate event notification associated with a basic *Event Driven Architecture* scenario. In this case you have two options, connect to *Event Streams* directly or use the *Event Gateway* instead.

If your demonstration wants to highlight *Event Endpoint Management* it is better if you use the *Event Gateway* even though it requires some extra work which is described below, otherwise just deploy the last micro-integration that is already configured to use Event Streams running the following command and skip the extra configuration and go straight to confirming the *Integration Servers* have been deployed successfully.

```
oc apply -f instances/${CP4I_VER}/common/15a-ace-is-kafka-email-trace-instance.yaml
```

First you need to create the subscription to authorize the `CP4I Demo App` to use the AsyncAPI with the *Default Plan*. You have to do this step manually in the *Developer Portal*.

Then we need to create an ACE custom image using the *bake* approach to inject the *client id* from the asyncapi into the integration flow we got from the previous step. To do so run the following script

```
scripts/18a-ace-bake-eem-image.sh
```

Check the process completed ssuccessfully running the following command:

```
oc get imagestreams -n tools
```

You should get a response like this:

```
NAME                              IMAGE REPOSITORY                                                                         TAGS    UPDATED
ace-12.0.6.0-r2-lts-kafka2email   image-registry.openshift-image-registry.svc:5000/tools/ace-12.0.6.0-r2-lts-kafka2email   1.0.0   4 minutes ago
```

Now we can procede to deploy the required configurations and the corresponding integration server instance. To do so run the following commands

```
scripts/18b-ace-config-policy-eem.sh
scripts/18c-ace-config-setdbparms-eem.sh
scripts/18d-ace-config-truststore-eem.sh
oc apply -f instances/${CP4I_VER}/common/15b-ace-is-kafka-email-trace-instance.yaml
```

To confirm the Integration Servers have been deployed successfully you can use this command again:

```
oc get integrationserver -n tools
```

After a few minutes you will see all the Integration Servers in `Ready` status as shown below:

```
NAME                       RESOLVEDVERSION   REPLICAS   AVAILABLEREPLICAS   CUSTOMIMAGES   STATUS   AGE
ace-designer-ai-designer   12.0.6.0-r1-lts   1          1                   false          Ready    60m
jgr-designer-sfleads       12.0.6.0-r1-lts   1          1                   false          Ready    21m
jgr-kafka-email            12.0.6.0-r1-lts   1          1                   false          Ready    3m7s
jgr-mock-backend           12.0.6.0-r1-lts   1          1                   false          Ready    3m48s
jgr-mqapi-dflt             12.0.6.0-r1-lts   1          1                   false          Ready    21m
jgr-mqapi-prem             12.0.6.0-r1-lts   1          1                   false          Ready    21m
jgr-mqfwd-event            12.0.6.0-r1-lts   1          1                   false          Ready    3m59s
```

To complete the demonstration from the API Management angle you will need to create the corresponding subscriptions from the Developer Portal to the plans associated with the products we published in previous steps. But for an initial test you can use API Manager and make the API online we published in Drafts and execute it from the Explorer perspective.

In addition to the Integration Servers needed for the demonstration I have included 3 more that can be used to show some specific capabilities, that even though are not part of the demo can be useful for small conversations. To enable those extra micro-integrations execute the following commands:

```
oc apply -f instances/${CP4I_VER}/common/16-ace-is-esapi-scram-instance.yaml
oc apply -f resources/08-ace-mount-volume-demo.yaml
oc apply -f instances/${CP4I_VER}/common/17-ace-is-mqivt-instance.yaml
oc apply -f instances/${CP4I_VER}/common/18-ace-is-aceivt-instance.yaml
```

The last one in particular can be used to explain two concepts:

1. `Bake` vs `Fry` deployment strategy in ACE. So far we have used the *Fry* approach, but this instance uses *Bake* to build the custom image using a specific ACEcc version. You can check the `DockerFile` in the *extras* folder to understand how I built the image. Note in this case I'm using [Quay](https://quay.io/) as the external image repository.

2. The `Horizontal Pod Autoscaling` functionality in ACE, since it deploys two replicas as part of the initial deployment, and you can complement it with the following command that will enable HPA. If this topic is not relevant for your demo you can skip it.

```
oc apply -f resources/09-ace-hpa-demo.yaml
```

At this point your CP4I demo environment is ready to be used. Your can start checking the Platform UI to confirm you have all the *Integration Instances* up and running as shown in the following image:

![CP4I Demo Image 2](images/CP4I_IntegrationInstances.png)

Good luck with your demo!

## Developer Experience

So far we have focused on the "runtime" aspect of the deployment, but to provide a full demo experience, in some cases you will need to walk a customer through the assets that make up the demo scenario.

Each one of the micro-integrations was developed using the App Connect Toolkit or the Designer Autoring Tool.

To show the App Connect Toolot assets you can take advantage of the `git` integration available in v12. You will simple fork this [repo](https://github.ibm.com/joel-gomez/cp4i-ace-artifacts) and then clone the repo following the instructions in Toolkit.

At the end you will have the following assets:

* 4 Applications
* 1 Library
* 3 REST API Projects
* 4 Policies

This is the detailed list:

* **JGRMQAPIPREM** is the Integration that exposes an MQ Queue as a REST API. 

* **JGRFWDMQEVNTMULTI** is the Integration that gets the MQ message produced by the previous flow and forwards it to another queue doing message transformation and protocol conversion to kafka.

* **JGREVENT2MAIL** is the Integration that is subscribed to a Kafka Topic and using that information sends an email with an attachment. The integration uses an UDP to get the information to be used by the Email Output node.

* **JGRCP4IBACKEND** is the Integration that simulates the Back End system that processes the request message.

The followin Integreations are not part of ther main scenario, but they can be used for specific topic points:

* **JGRESAPISCRAM** this integration shows how to interact with Event Streams using the Kafka Producer node exposing a REST API.

* **JGRACEIVT** this integration is a self contained REST API and can be used to deploy independent Integration Servers.

* **JGRMQIVT** is a simple flow to demonstrate the basic ACE functionality with MQ that most "traditional" ACE users want to see.

In the case of Designer assets we will leverage the integration between the Designer Authoring Tool and Asset Repository.

To do so,  you will connect Asset Repository to the following remote git repo: https://github.com/gomezrjo/cp4idemo and then from Designer import the asset.

The particular flow used in the demo scenario is called SFLead.