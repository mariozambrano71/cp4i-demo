############################################################
############################################################
# Routines                                                 #
############################################################
############################################################

PrintLn()
{
    if [ $# -lt 1 ]; then
        echo -e "\033[1;31mERROR: PrintLn routine missing argument. Check if you have modified the scripts.\033[0m"
        exit 1
    fi
    
    local TEXT=$1
    local COLOR=$2
    
    # BOLD COLORS    
    local COLORS=(BLACK RED GREEN YELLOW BLUE MAGENTA CYAN WHITE)
    local CODES=('\033[1;30m' '\033[1;31m' '\033[1;32m' '\033[1;33m' '\033[1;34m' '\033[1;35m' '\033[1;36m' '\033[1;37m')
    local RESET='\033[0m'

    # Initialize a variable to store the index
    local found_index=-1

    # Iterate through the array with its indices
    for i in "${!COLORS[@]}"; do
        if [[ "${COLORS[$i]}" == "$COLOR" ]]; then
            found_index=$i
            break # Exit the loop once the element is found
        fi
    done

    # Check if the element was not found and set default color
    if [[ $found_index -eq -1 ]]; then found_index=7; fi;

    echo -e "${CODES[$found_index]}$TEXT${RESET}"
}

PressEnter()
{
    # BOLD COLORS
    local MAGENTA='\033[1;35m'
    local RESET='\033[0m'
    echo -n -e "${MAGENTA}"
    read -p "Press <Enter> to execute script..."
    echo -n -e "${RESET}"
}

ValidateOC()
{
    # Check if oc cli is available in workstation
    if [ ! command -v oc &> /dev/null ]; then 
        PrintLn "ERROR: oc could not be found in workstation." "RED"
        exit 1
    fi
}

ValidateAWK()
{
    # Check if oc cli is available in workstation
    if [ ! command -v awk &> /dev/null ]; then 
        PrintLn "ERROR: awk could not be found in workstation." "RED"
        exit 1
    fi
}

ValidateJQ()
{
    # Check if jq cli is available in workstation
    if [ ! command -v jq &> /dev/null ]; then 
        PrintLn "ERROR: jq could not be found in workstation." "RED"
        exit 1
    fi
}

ValidateAPICcli()
{
    # Check if apic cli is available in workstation
    if [ ! command -v apic &> /dev/null ]; then 
        PrintLn "ERROR: apic cli could not be found in workstation." "RED"
        exit 1
    fi
}

ValidateNS()
{
    if [ $# -lt 1 ]; then
        PrintLn "ERROR: ValidateNS routine missing argument. Check if you have modified the scripts." "RED"
        exit 1
    fi

    if [ -z "$1" ]; then
        PrintLn "ERROR: ValidateNS routine empty argument. Check if you have modified the scripts." "RED"
        exit 1
    fi

    local NS=$1

    if [[ -z "$(oc get project --no-headers | awk -v nsname="${NS}" '$1 == nsname {print $1}')" ]]; then
        PrintLn "ERROR: Namespace $NS doesn't exist. Check and try again." "RED"
        exit 1
    fi

}

ValidateEnv()
{
    if [ $# -lt 2 ]; then
        PrintLn "ERROR: ValidateEnv routine missing argument(s). Check if you have modified the scripts." "RED"
        exit 1
    fi

    if [ -z "$1" ] || [ -z "$2" ]; then
        PrintLn "ERROR: ValidateEnv routine empty argument(s). Check if you have modified the scripts." "RED"
        exit 1
    fi
    
    local CPV=$1
    local NS=$2
    local SCT=$3
    local SCN=$4

    PrintLn "INFO: CP4I_VER is set to $CPV" "YELLOW"
    if [ "$CPV" != "SC2" ] && [ "$CPV" != "CD" ]; then 
        PrintLn "ERROR: CP4I_VER is not valid. Check Env Variable CP4I_VER or Option -v. Valid values are CD | SC2." "RED"
        exit 1
    fi

    PrintLn "INFO: Namespace is set to $NS" "YELLOW"
    ValidateNS "$NS"

    if [ ! -z $SCT ]; then
        if [ -z $SCN ]; then
            PrintLn "INFO: OCP_TYPE is set to $SCT" "YELLOW"
        else
            PrintLn "INFO: Storage Class is set to $SCN" "YELLOW"
        fi

        if [ -z $SCN ]; then
            PrintLn "Setting Storage Class..." "BLUE"
            case "$SCT" in
                "ODF")
                    OCP_BLOCK_STORAGE='ocs-storagecluster-ceph-rbd'
                    ;;
                "ROKS")
                    #OCP_BLOCK_STORAGE='ibmc-block-gold'
                    OCP_BLOCK_STORAGE='ibmc-block-gold-wffc'
                    ;;
                "TZEXT")
                    OCP_BLOCK_STORAGE='ocs-external-storagecluster-ceph-rbd'
                    ;;    
            *)
                PrintLn "ERROR: Incorrect SC Type. Check Env Variable OCP_TYPE or Option -t. Valid values are TZEXT | ODF | ROKS." "RED"
                exit 1
                ;;
            esac
            PrintLn "Storage Class is set to $OCP_BLOCK_STORAGE" "CYAN"
        else
            OCP_BLOCK_STORAGE=$SCN
        fi
        if [ -z "$(oc get sc ${OCP_BLOCK_STORAGE} --no-headers --ignore-not-found)" ]; then
            PrintLn "ERROR: Storage Class is NOT available in OCP Cluster. Check your cluster and try again." "RED"
            exit 1
        fi
    fi    
}

ValidateOperator()
{
    if [ $# -lt 1 ]; then
        PrintLn "ERROR: ValidateOperator routine missing argument. Check if you have modified the scripts." "RED"
        exit 1
    fi

    if [ -z "$1" ]; then
        PrintLn "ERROR: ValidateEnv routine empty argument. Check if you have modified the scripts." "RED"
        exit 1
    fi

    local OP_NAME=$1

    # BOLD COLORS    
    local OPERATORS=(cp4i asset-repo datapower apiconnect)
    local DEPLOYMENTS=('ibm-integration-platform-navigator-operator' 'ibm-integration-asset-repository-operator'
                 'datapower-operator' 'ibm-apiconnect')

    if [ ! -z "$OP_NAME" ]; then
        # Initialize a variable to store the index
        found_index=-1

        # Iterate through the array with its indices
        for i in "${!OPERATORS[@]}"; do
            if [[ "${OPERATORS[$i]}" == "$OP_NAME" ]]; then
                found_index=$i
                break # Exit the loop once the element is found
            fi
        done

        # Check if the element was not found and set default color
        if [[ $found_index -eq -1 ]]; then 
            PrintLn "ERROR: Invalid Operator Name $OP_NAME. Check if you have modified the scripts." "RED"
            exit 1
        fi

        if [[ -z "$(oc get deployment ${DEPLOYMENTS[$found_index]} -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')" ]]; then 
            PrintLn "ERROR: $OP_NAME Operator is not installed in OCP Cluster. Check and try again." "RED"
            exit 1
        fi
    fi
}

ValidateInstance()
{
    if [ $# -lt 3 ]; then
        PrintLn "ERROR: ValidateInstance routine missing arguments. Check if you have modified the scripts." "RED"
        exit 1
    fi

    if [ -z "$1" ] || [ -z "$2" ] || [ -z "$3" ]; then
        PrintLn "ERROR: ValidateEnv routine empty argument(s). Check if you have modified the scripts." "RED"
        exit 1
    fi

    local INST_NAME=$1
    local INST_TYPE=$2
    local NS=$3

    if [[ -z "$(oc api-resources --no-headers | awk -v apiname="${INST_TYPE}" 'tolower($NF) == tolower(apiname) {print $NF}')" ]]; then
        PrintLn "ERROR: The OCP Cluster does NOT have a Resource Type $INST_TYPE. Check if you have modified the scripts." "RED"
        exit 1
    fi

    ValidateNS "$NS"

    if [[ -z "$(oc get ${INST_TYPE} ${INST_NAME} -n ${NS} --ignore-not-found --no-headers)" ]]; then
        PrintLn "ERROR: Instance $INST_NAME is not installed in namespace $NS. Check and try again." "RED"
        exit 1
    fi
}