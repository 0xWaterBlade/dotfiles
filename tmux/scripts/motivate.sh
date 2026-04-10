#!/bin/bash

# --- Data Arrays (Your Goals) ---
verbs=("Master" "Secure" "Crush" "Level up" "Analyze" "Focus on" "Memorize" "Practice" "Optimize")
topics=("Red Teaming 🚩" "C++ Logic ⚔️" "The Quran 📖" "Data Structures " "System Kernels " "Bug Bounties " "ICPC Problems 🥇" "Linux Security " "Touch Typing ⌨️")
goals=("for the Ummah." "like a legend." "right now." "to be #1." "to sharpen your blade." "on your G15 💻" "step by step." "for your legacy.")

# --- Selection Logic (Changes exactly every 60 seconds) ---
current_time=$(date +%s)
seed=$(( current_time / 60 ))

# Generate unique random indexes based on the minute
v_idx=$(( seed % ${#verbs[@]} ))
t_idx=$(( (seed * 13) % ${#topics[@]} ))
g_idx=$(( (seed * 7) % ${#goals[@]} ))

# --- Build the Parts with Tokyo Night Tmux Colors ---
part1="#[fg=#7dcfff,bold]${verbs[$v_idx]}#[default]"  # Cyan
part2="#[fg=#ff9e64]${topics[$t_idx]}#[default]"       # Orange
part3="#[fg=#9ece6a]${goals[$g_idx]}#[default]"        # Green

# Output the dynamic sentence
echo "$part1 $part2 $part3"