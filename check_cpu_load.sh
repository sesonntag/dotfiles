#!/bin/bash
# ==============================================================================
# Script Name : check_cpu_load.sh
# Description : Retrieves CPU load averages (1, 5, 15 min) on Linux, calculates
#               the percentage based on CPU cores, and prints the result as a
#               formatted table.
# Author      : Sebastian
# Date        : 2026-12-29
# Version     : 1.0
# Usage       : ./check_cpu_load.sh
# License     : MIT
# ==============================================================================

# Basic system information
hostname_short=$(uname -n | cut -d. -f1)
os_type=$(uname -s)

# Color definitions & threshold
GREEN="\033[0;32m"
YELLOW="\033[0;33m"
NC="\033[0m"
cpu_threshold=99.0

case "$os_type" in
    Linux)
        # Retrieve CPU load averages
        load_avg_1min=$(uptime  | awk -F'load average: ' '{print $2}' | cut -d',' -f1 | tr -d ' ')
        load_avg_5min=$(uptime  | awk -F'load average: ' '{print $2}' | cut -d',' -f2 | tr -d ' ')
        load_avg_15min=$(uptime | awk -F'load average: ' '{print $2}' | cut -d',' -f3 | tr -d ' ')

        # Get number of CPU cores
        cpu_cores=$(nproc --all)

        # Calculate load percentages
        pct_1min=$(echo  "scale=2; ($load_avg_1min / $cpu_cores) * 100"  | bc)
        pct_5min=$(echo  "scale=2; ($load_avg_5min / $cpu_cores) * 100"  | bc)
        pct_15min=$(echo "scale=2; ($load_avg_15min / $cpu_cores) * 100" | bc)

        # Determine status and color based on threshold
        if (( $(echo "$pct_1min >= $cpu_threshold" | bc -l) )); then
            status="High"
            status_color="$YELLOW"
        else
            status="Normal"
            status_color="$GREEN"
        fi

        # Print formatted table
        border="+------------------+-------------------+------------------+-----------------+--------+"
        printf "%s\n" "$border"
        printf "| %-16s | %-17s | %-16s | %-15s | %-6s |\n" \
            "HostName" "Time Intervals" "Load Average" "System Load (%)" "Status"
        printf "%s\n" "$border"
        printf "| %-16s | %-17s | %-16s | %-15s | ${status_color}%-6s${NC} |\n" \
            "" "1 minute" "$load_avg_1min" "${pct_1min}%" ""
        printf "| %-16s | %-17s | %-16s | %-15s | ${status_color}%-6s${NC} |\n" \
            "$hostname_short" "5 minutes" "$load_avg_5min" "${pct_5min}%" "$status"
        printf "| %-16s | %-17s | %-16s | %-15s | ${status_color}%-6s${NC} |\n" \
            "" "15 minutes" "$load_avg_15min" "${pct_15min}%" ""
        printf "%s\n" "$border"
        ;;

    *)
        echo "This script is not supported for $os_type - $hostname_short"
        ;;
esac
