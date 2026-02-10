#!/usr/bin/env bash

DOT="•"
OK_ARROW="✔"     # success icon
FAIL_ARROW="✗"   # you can use a different one, e.g. "✗" or "↯"

RED='\e[31m'
RESET='\e[0m'
GREEN='\e[32m'

child_pid=""
LOG_FILE="log.out"

Cleanup() {
    # kill background child if still running
    if [[ -n "$child_pid" ]] && kill -0 "$child_pid" 2>/dev/null; then
        kill "$child_pid" 2>/dev/null
        wait "$child_pid" 2>/dev/null
    fi

    # Show cursor
    tput cvvis
}

trap Cleanup EXIT INT TERM

RunCommand() {
    desc=$1
    shift
    "$@" > $LOG_FILE 2>&1 &
    child_pid=$! # Process Id of the previous running command

    i=0
    spin=('-' '\' '|' '/')
    frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')

    while kill -0 $child_pid 2> /dev/null; do
        i=$(( (i + 1) % ${#frames[@]} ))
        printf "\r $DOT $desc ${frames[$i]}"
        sleep .1
    done

    if wait "$child_pid"; then
        printf "\r $DOT $desc $GREEN$OK_ARROW$RESET\n"
        child_pid=""
        rm $LOG_FILE
    else
        printf "\r $DOT $desc $RED$FAIL_ARROW$RESET\n"
        child_pid=""
        exit 1
    fi
}

# Hide cursor
tput civis

RunCommand "Compiling" sleep 2
RunCommand "Change settings" sleep 2
RunCommand "Run test dir" sleep 2
RunCommand "Revert settings" git status
RunCommand "Should NOT run" echo "Hello"

