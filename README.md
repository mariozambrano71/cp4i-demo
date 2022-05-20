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

First let's install the operators we will use for the demo. To do so, you will enable the IBM Catalog Source in your cluster. Once you login into the cluster run the following command:

```
oc apply -f subscriptions/00-ibm-catalog-source.yaml
```

Once the catalog source is available proceed to install the CP4I Platform UI operator running the following command:

```
oc apply -f subscriptions/01-platform-navigator-subscription.yaml
```

To check the status use the following commands:

```
oc get pods -n openshift-operators
oc get pods -n ibm-common-services
```

Once you see all the pods running in both namespaces you can proceed to the next step.

In this case we will require to replace the Auto