#!/bin/sh
# This script requires the oc command being installed in your environment 
if [ ! command -v podman &> /dev/null ]; then echo "oc could not be found"; exit 1; fi;
######################
# SET APIC VARIABLES #
######################
ACE_SIGNATURE='7417b6c460e2d2f9add4ec22cd5df6a3f71ef26d5112c9c0b93ebba514aa8e89'
ACE_VER='12.0.9.0-r3'
QUAYIO_ACCT='jgomezr'
echo "Getting ACEcc image..."
podman pull cp.icr.io/cp/appc/ace-server-prod@sha256:${ACE_SIGNATURE}
echo "Getting ACEcc image id..."
IMG_ID=$(podman images | awk '$1 ~ "cp.icr.io/cp/appc/ace-server-prod" {print $3}')
echo "Tagging ACEcc image with proper version..."
podman tag $IMG_ID cp.icr.io/cp/appc/ace-server-prod:${ACE_VER}
echo "Building ACE image with sample BAR file.."
podman build -t quay.io/jgomezr/ace-${ACE_VER}-jgrcp4i-aceivt:1.0.0 --build-arg ACEVER=$ACE_VER --file extras/ACE-IS-Dockerfile
echo "Pushing ACE image to Quay.io repository"
podman push quay.io/${QUAYIO_ACCT}/ace-${ACE_VER}-jgrcp4i-aceivt:1.0.0
echo "Done!"
