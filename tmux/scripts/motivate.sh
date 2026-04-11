#!/usr/bin/env bash

set -euo pipefail

# --- Data ---
verbs=(
"Master"
"Secure"
"Crush"
"Level up"
"Analyze"
"Focus on"
"Memorize"
"Practice"
"Optimize"
)

topics=(
"Red Teaming"
"C++ Logic"
"The Quran"
"Data Structures"
"System Kernels"
"Bug Bounties"
"ICPC Problems"
"Linux Security"
"Touch Typing"
)

goals=(
"for the Ummah"
"like a legend"
"right now"
"to be #1"
"to sharpen your blade"
"on your system"
"step by step"
"for your legacy"
)

# --- Stable Random (changes every minute) ---
seed=$(date +%Y%m%d%H%M)
RANDOM=$seed

v_idx=$(( RANDOM % ${#verbs[@]} ))
t_idx=$(( RANDOM % ${#topics[@]} ))
g_idx=$(( RANDOM % ${#goals[@]} ))

# --- Output ---
printf "#[fg=#bb9af7]>> #[default]"
printf "#[fg=#7dcfff,bold]%s#[default] " "${verbs[$v_idx]}"
printf "#[fg=#ff9e64]%s#[default] " "${topics[$t_idx]}"
printf "#[fg=#9ece6a]%s#[default]" "${goals[$g_idx]}"
