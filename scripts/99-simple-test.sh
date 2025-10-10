#!/bin/bash
source ./scripts/00-cp4i-functions.sh

#ValidateAPICcli

#PrintLn "Hello World!" "CYAN"
#ValidateNS "cp4i"
#ValidateEnv "SC2" "cp4i"
#ValidateOperator "apiconnect"
#ValidateInstance "apim-demo" "APIConnectCluster" "cp4i"

#INST_TYPE="apiconnectcluster"
#oc api-resources --no-headers | awk -v apiname="${INST_TYPE}" 'tolower($NF) == tolower(apiname) {print $NF}'

PROGRAM_NAME="apic"

if ! command -v "$PROGRAM_NAME" &> /dev/null; then
    echo "$PROGRAM_NAME does not exist or is not executable."
    echo "Please install $PROGRAM_NAME or ensure it's in your PATH."
    exit 1 # Exit with an error code
else
    echo "$PROGRAM_NAME exists and is executable."
    # You can now safely execute the program:
    # "$PROGRAM_NAME" -l
fi

exit

INI_TEXT=$(apic version | head -2 | tail -1)
TEMP_TEXT="${INI_TEXT#* }"
INI_TEXT=$(echo "$TEMP_TEXT" | sed 's/[[:space:]]*$//')
APIC_CLI_VER="${INI_TEXT:1}"
echo "$APIC_CLI_VER"JGR
INI_TEXT=$(oc get apiconnectcluster apim-demo -n tools -o jsonpath='{.status.versions.reconciled}')
APIC_DEP_VER="${INI_TEXT%-*}"
echo "$APIC_DEP_VER"JGR
if [ "$APIC_CLI_VER" == "$APIC_DEP_VER" ]; then
    echo "Iguales"
else
    echo "Diferentes"
fi
