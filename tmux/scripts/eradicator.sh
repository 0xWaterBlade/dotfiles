#!/usr/bin/env bash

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

# --- Icons (fallback safe) ---
I_MAIN="󰚀"
I_SKULL=">"
I_TARGET=">"
I_STATUS=">"

# --- Terminal Size ---
cols=$(tput cols 2>/dev/null || echo 80)

# --- Helpers ---
line() {
    printf "%*s\n" "$cols" "" | tr ' ' '─'
}

center() {
    local text="$1"
    printf "%*s\n" $(((${#text} + cols) / 2)) "$text"
}

# --- Render ---
clear

line
printf "${B}│${N}  ${M}%s${N} ${Y}ERADICATOR MODE${N}" "$I_MAIN"

right="ENGINEER JOE"
padding=$((cols - 30))
[ $padding -lt 0 ] && padding=0

printf "%*s" "$padding" "$right"
printf " ${B}│${N}\n"
line

echo ""

printf "  ${G}%s MISSION${N}   ICPC | C++17\n" "$I_SKULL"
printf "  ${R}%s TARGET${N}    Red Team | Bug Bounty\n" "$I_TARGET"

echo ""

printf "  ${C}%s STATUS${N}\n\n" "$I_STATUS"
center "${R}ERADICATE DISTRACTIONS${N}"

echo ""
line
echo ""

# --- Smooth Output ---
sleep 0.2
printf "    ${M}>${N} ${Y}Focus engaged${N}\n"
sleep 0.2
printf "    ${M}>${N} ${Y}Noise eliminated${N}\n"
sleep 0.2
printf "    ${M}>${N} ${Y}Execution ready${N}\n"

echo ""
printf "    ${M}>${N} ${Y}Press ENTER to continue${N}"

read -r
