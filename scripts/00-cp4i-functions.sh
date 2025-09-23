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