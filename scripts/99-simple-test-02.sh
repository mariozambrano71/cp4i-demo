#!/bin/bash
# BOLD COLORS
BLACK_BOLD='\033[1;30m'
RED_BOLD='\033[1;31m'
GREEN_BOLD='\033[1;32m'
YELLOW_BOLD='\033[1;33m'
BLUE_BOLD='\033[1;34m'
MAGENTA_BOLD='\033[1;35m'
CYAN_BOLD='\033[1;36m'
WHITE_BOLD='\033[1;37m'
RESET='\033[0m'
#if [[ -t 0 ]]; then
#    echo -e "${GREEN_BOLD}Invoked from a terminal (likely command line).${RESET}"
#else
#    echo -e "${RED_BOLD}Not invoked from a terminal (likely from another script or background process).${RESET}"
#fi
#PARENT_CMD=$(ps -o comm= -p $PPID)
#if [[ "$PARENT_CMD" == "bash" || "$PARENT_CMD" == "sh" || "$PARENT_CMD" == "zsh" ]]; then
#    echo -e "${GREEN_BOLD}Invoked from command line (a shell).${RESET}"
#else
#    echo -e "${RED_BOLD}Invoked from another script or application: $PARENT_CMD${RESET}"
#fi

# Get the parent process ID
#PARENT_PID=$PPID

# Get the command line of the parent process
#PARENT_CMD=$(ps -o command= -p "$PARENT_PID")

# Check if the parent command is a shell or another script
#if [[ "$PARENT_CMD" =~ ^(-?bash|-?sh|-?zsh|-?ksh)$ ]]; then
#    echo -e "${GREEN_BOLD}Script invoked from a shell (likely command line).${RESET}"
#else
#    echo -e "${RED_BOLD}Script invoked by another script or application.${RESET}"
#fi

if [[ "$TERM_PROGRAM" == "vscode" ]]; then
    echo -e "${GREEN_BOLD}Running in VS Code terminal.${RESET}"
    # Further checks to distinguish between direct invocation and invocation by another script
else
    echo -e "${RED_BOLD}Not running in VS Code terminal.${RESET}"
fi