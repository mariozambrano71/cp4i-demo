# Guide to provision an OCP Cluster in TechZone to be used with this repo

These assets have been tested using the **OpenShift Cluster (VMware on IBM Cloud) - UPI - Public** template which is part of the *TechZone Certified Base Images* collection under *VMWare on IBM Cloud Environments*. You can access the collection clicking [here](https://techzone.ibm.com/collection/tech-zone-certified-base-images/journey-vmware-on-ibm-cloud-environments). You can use the following image as a reference:

![TechZone Collection](images/TZ_Collection.png)

When making the reservation select **v4.16** for the OCP version and at least **1TB** of **ODF** storage and 5 nodes with 32 cores and 128 GB of memory to get the best results. Note you can use OCP v4.15 but I recommend you use the latest version if possible. The following image shows the recommended values:

![TechZone Reservation](images/TZ_Reservation.png)

Once your cluster is ready you can proceed with the rest of the instructions.

Go back to the main instructions clicking [here](README.md).