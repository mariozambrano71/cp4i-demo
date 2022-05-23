# IBM Cloud Pak for Integration end to end demonstration

This document describes multiple use cases that highlight the multi-style integration patterns needed by an Integration Specialist to implement a digital transformation initiative that showcase the value Cloud Pak for Integration can provide.

In this case a customer has a system of record that has used for many years which ws designed to work with MQ to process requirements, and now they want to extend the application to expose an API in a asecure way as part of their mobile app.

But the requirement doesn't end there, they are also implementing a new CRM system as a Service and they want to keep both systems in sync without having to modify the original system of record.

Additionally as part of their digital transformation initiative they want to stay closer to their clients and they want to send email notifications when the client is taking certain actions in their mobile app. To support this strategy, the enterprise architecture team wants to implement an event backbone, as part of their event driven architecture.

The following diagram provides a high level view of the scenario:

![CP4I Demo Image 0](images/CP4I_MultiStyle_DemoScenario.png)

In order to implement this demo you will need to deploy an instance of each one of the following components in your OCP Cluster:

* Queue Manager
* App Connect Enterprise Integration Servers
* API Connect Cluster
* Event Streams Cluster

The following diagram provides a high level implementation view of the scenario with the core capabilities:

![CP4I Demo Image 0](images/CP4I_MultiStyle_HighLevelView.png)

To demonstrate the added value capabilities provided by CP4I you will deploy an instance of the following components in your OCP Cluster:

* Platform UI (formerly known as Platform Navigator)
* Automation Foundation Assets (formerly known as Asset Repository)
* Operations Dashboard

To use this guide you will need to clone this repo to your workstation alongside with the `cp4i-ace-artifacts` repo located [here](https://github.ibm.com/joel-gomez/cp4i-ace-artifacts) that includes the App Connect Integrations.

Additionally you will need to have installed the following tools in your workstation:

* [oc cli](https://docs.openshift.com/container-platform/4.8/cli_reference/openshift_cli/getting-started-cli.html)
* [cloudctl cli](https://www.ibm.com/docs/en/cloud-paks/cp-integration/2021.4?topic=SSGT7J_21.4/cloudctl/3.x.x/install_cli.html)
* zip
* [jq](https://stedolan.github.io/jq/)
* [apic cli](https://www.ibm.com/docs/en/api-connect/10.0.x?topic=configuration-installing-toolkit)
* [es cli](https://ibm.github.io/event-streams/installing/post-installation/)

And an account in the folllowing email service to configure APIC:

* [mailtrap](https://mailtrap.io/)

Lastly, this guide assumes you already have an OCP cluster up and running running on IBM Cloud, either in your own account or via [TechZone](https://techzone.ibm.com/environments).

In order to start the installation process you will need one namespace called `tools` where you will deploy the different capabilities. You can create the namespaces the way you want or you can use the following script which also creates the secret for the `ibm entitlement key`:

```
export ENT_KEY=<my-key>
scripts/cp4i-ns-key-config.sh
```

Now let's install the operators we will use for the demo. To do so, you will enable the IBM Catalog Source in your cluster. Once you login into the cluster run the following command:

```
oc apply -f subscriptions/00-ibm-catalog-source.yaml
```

Once the catalog source is available proceed to install the CP4I Platform UI operator running the following command:

```
oc apply -f subscriptions/01-platform-navigator-subscription.yaml
```

Once you see all the pods running in both namespaces you can proceed to the next step.

In this case we will require to replace the Automation Core Operator due to an issue with Asset Repo. To do this run the following commands:

```
oc delete subscription ibm-automation-core-v1.3-ibm-operator-catalog-openshift-marketplace -n openshift-operators
oc delete clusterserviceversion ibm-automation-core.v1.3.6 -n openshift-operators
```

Once you confirm the operator has been uninstall you can install the previous version running the following command:

```
oc apply -f subscriptions/02-automation-core-subscription.yaml
```

Validate the operator has been installed successfully and then proceed to install the rest of the operators using the following commands:

```
oc apply -f subscriptions/03-asset-repo-subscription.yaml
oc apply -f subscriptions/04-operations-dashboard-subscription.yaml
oc apply -f subscriptions/05-event-streams-subscription.yaml
oc apply -f subscriptions/06-mq-subscription.yaml
oc apply -f subscriptions/07-app-connect-subscription.yaml
oc apply -f subscriptions/08-api-connect-subscription.yaml
```

Once you have verified all the operators have been installed you can proceed to create the instance for each capability we will use in the demo, but before you do that, you may want to enable monitoring for the CP4I capabilities in your cluster. If you want to do that use the following command, otherwise go to the next step.

```
oc apply -f instances/00-monitoring-config.yaml
```

Let's start creating the Platform UI instance. You can use the following command which also install the License Service:

```
oc apply -f instances/01-platform-navigator-instance.yaml
```

Note that this step will also install the required common services, so it can take up to one hour to get the Platform UI ready.

Once you validate the Platform UI is ready you can deploy an instance of the Asset Repository and Operations Dashboard using the following commands:

```
oc apply -f instances/02-asset-repo-ai-instance.yaml
oc apply -f instances/03-operations-dashboard-instance.yaml
```

Once you confirm both components have been installed successfully you can proceed to deploy the Queue Manager instance.

We will use a ConfigMap to inject the objects needed for the demo environment. Use the following command to create the corresponding object:

```
oc apply -f instances/04-qmgr-mqsc-config.yaml
```

If you review the ConfigMap you will notice we have disabled security for simplicity, but most importantly we have enabled `mq streaming` to highlight this new feature during the demonstration.

Once the ConfigMap has been created you can deploy the Queue Manager instance with the following command:

```
oc apply -f instances/05-qmgr-ace-native-ha-trace-instance.yaml
```

Note the yaml file shows how to use annotations to let License Service know this is a Queue Manager that is used by ACE and therefore it won't consume VPCs. Additionally, the instance uses Native HA to show this functionality during the demonstration.

Since wew have enabled tracing now we need to register the queue manager with Operations Dashboard. After the registration request has been submitted execute the following command to create a secret template

```
oc create secret generic icp4i-od-store-cred -n tools --from-literal=icp4i-od-cacert.pem="empty" --from-literal=username="empty" --from-literal=password="empty" --from-literal=tracingUrl="empty"
```

And then run the following script to complete the registration

```
scripts/od-registration-mq.sh
```

Now that the queue manager is up and running and registered with the Operations Dashboard we can proceed to deploy an instance of the App Connect capabilities we will use during the demonstration. Technically speaking we only need Integration Servers, but to demonstrate the user experience we will also deploy the Dashboard and the Designer Authoring tool alongside with a Switch Server to talk about the `callabkle flow` functionality. You can use the following commands

```
oc apply -f instances/06-ace-dashboard-instance.yaml
oc apply -f instances/07-ace-switch-server-instance.yaml
oc apply -f instances/08-ace-designer-local-ai-instance.yaml
```

Once the auxiliary App Connect capabilities have been deployed we can proceed to deploy Integration Servers. We need to start deploying the supporting Configurations.

For automation purposes we are going to deploy BAR files directly. They are located in a public repo since at the time of writting of this guide an enterprise repo is not supported by App Connect due to the authentication requirements. Let's start creating the BARAuth Configuration that we will use for each deployment running the following script

```
scripts/ace-config-barauth-github.sh
```

Followed by the corresponding MQ Policy to allow the integration to connect to the queue manager we deployed before. You can use the following script

```
scripts/ace-config-policy-mq.sh
```

Now that we have the dependencies we can deploy the Integration Server with the Integration. Run the following command

```
oc apply -f instances/09-ace-is-mqapi-prem-trace-instance.yaml
```

Note the deployment enables tracing, but since we are using the same namespace there is no need to register again with Operations Dashboard. You only need to register once per namespace.

Check the Integration is working OK and proceed to deploy APIC using the following command

```
oc apply -f instances/10-apic-emm-tracing-hpa-test-billing-instance.yaml
```

The deployment will take around 30 minutes. Check the progress and once the instance is up and running execute the following commands to complete the inital configuration and the creation of the Provider Organization associated with the `admin` user.

```
export MAILTRAP_USER=<my-mailtrap-user>
export MAILTRAP_PWD=<my-mailtrap-pwd>
scripts/apic-initial-config.sh
scripts/apic-new-porg.sh
```

Once the initial configuration is completed and the new Provider Organization is ready we can proceed to publish the Product and API associated with the Integration.

First we will upload the API to the draft section to show how the API is enhaced. Run the following script

```
scripts/apic-publish-api.sh
```

==> Pending JGR - API Steps

Now that APIC is up and running, let's proceed to install Event Streams. Use the following commnand

```
oc apply -f instances/11-event-streams-instance.yaml
```

Once Event Streams is up and running we will perform the initial configuration to define te `topic` and `user` we will use in the demonstration. Run the following script

```
scripts/es-initial-config.sh
```

==> Pending JGR - Create ES Config for ACE