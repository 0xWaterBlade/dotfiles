#!/usr/bin/env bash

# ==============================================================================
# ERADICATOR DASHBOARD
# ==============================================================================

set -euo pipefail

# --- Colors ---
if command -v tput &>/dev/null; then
    B=$(tput setaf 4; tput bold)
    R=$(tput setaf 1; tput bold)
    G=$(tput setaf 2; tput bold)
    Y=$(tput setaf 3; tput bold)
    C=$(tput setaf 6; tput bold)
    M=$(tput setaf 5; tput bold)
    N=$(tput sgr0)
else
    B='\e[1;34m'; R='\e[1;31m'; G='\e[1;32m'
    Y='\e[1;33m'; C='\e[1;36m'; M='\e[1;35m'; N='\e[0m'
fi

# --- Icons ---
I_MAIN="󰚀"
I_SKULL="☠"
I_TARGET="◎"
I_STATUS="⚡"

# --- Helpers ---
cols=$(tput cols)

line() {
    printf "%*s\n" "$cols" "" | tr ' ' '─'
}

center() {
    printf "%*s\n" $(((${#1}+cols)/2)) "$1"
}

# --- Render ---
clear

line
printf "${B}│${N}  ${M}%s${N} ${Y}ERADICATOR MODE${N}" "$I_MAIN"

right="ENGINEER JOE"
printf "%*s" $((cols-30)) "$right"
printf " ${B}│${N}\n"
line

echo ""
printf "  ${G}%s MISSION${N}   Dominate ICPC | Master C++17\n" "$I_SKULL"
printf "  ${R}%s TARGET${N}    Red Team | Bug Bounty\n" "$I_TARGET"
echo ""

printf "  ${C}%s STATUS${N}\n\n" "$I_STATUS"
center "${R}◢◤ ERADICATE DISTRACTIONS ◥◣${N}"
echo ""

line
echo ""

# --- Dramatic effect ---
printf "    ${M}>${N} ${Y}System locked. Focus engaged...${N}\n"
sleep 0.4
printf "    ${M}>${N} ${Y}Noise eliminated${N}\n"
sleep 0.4
printf "    ${M}>${N} ${Y}Target acquired${N}\n"
sleep 0.4

echo ""
printf "    ${M}%s${N} ${Y}Press [ENTER] to execute...${N}"

read -r