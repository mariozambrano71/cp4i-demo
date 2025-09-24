############################################################
############################################################
# Routines                                                 #
############################################################
############################################################

PrintLn()
{
    TEXT=$1
    COLOR=$2
    
    # BOLD COLORS    
    COLORS=(BLACK RED GREEN YELLOW BLUE MAGENTA CYAN WHITE)
    CODES=('\033[1;30m' '\033[1;31m' '\033[1;32m' '\033[1;33m' '\033[1;34m' '\033[1;35m' '\033[1;36m' '\033[1;37m')
    RESET='\033[0m'

    # Initialize a variable to store the index
    found_index=-1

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
    MAGENTA='\033[1;35m'
    RESET='\033[0m'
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

ValidateOperator()
{
    OP_NAME=$1

    # BOLD COLORS    
    OPERATORS=(cp4i asset-repo datapower apiconnect)
    DEPLOYMENTS=('ibm-integration-platform-navigator-operator' 'ibm-integration-asset-repository-operator'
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
            PrintLn "ERROR: Invalid Operator Name." "RED"
            exit 1
        fi

        if [[ -z "$(oc get deployment ${DEPLOYMENTS[$found_index]} -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')" ]]; then 
            PrintLn "ERROR: $OP_NAME Operator is not installed in OCP Cluster. Check and try again." "RED"
            exit 1
        fi
    fi
}

ValidateEnv()
{
    CPV=$1
    NS=$2
    SCT=$3
    SCN=$4

    PrintLn "INFO: CP4I_VER is set to $CPV" "YELLOW"
    if [ "$CPV" != "SC2" ] && [ "$CPV" != "CD" ]; then 
        PrintLn "ERROR: CP4I_VER is not valid. Check Env Variable CP4I_VER or Option -v. Valid values are CD | SC2." "RED"
        exit 1
    fi

    PrintLn "INFO: Namespace is set to $NS" "YELLOW"
    if [[ $(oc get projects | grep "${NS}" | wc -l) -eq 0 ]]; then
        PrintLn "ERROR: Namespace $NS doesn't exist. Check and try again." "RED"
        exit 1
    fi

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
