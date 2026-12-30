#!/bin/bash
# ==============================================================================
# Script Name : check_cpu_load.sh
# Description : Retrieves CPU load averages (1, 5, 15 min) on Linux and macOS,
#               calculates the percentage based on CPU cores, and prints the
#               result as a formatted table.
# Author      : Sebastian Sonntag
# Date        : 2026-12-30
# Version     : 1.1
# Usage       : ./check_cpu_load.sh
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
        # Retrieve CPU load averages (comma-separated, e.g. 0.12, 0.34, 0.56)
        load_avg_1min=$(uptime  | awk -F'load average: ' '{print $2}' | cut -d',' -f1 | tr -d ' ')
        load_avg_5min=$(uptime  | awk -F'load average: ' '{print $2}' | cut -d',' -f2 | tr -d ' ')
        load_avg_15min=$(uptime | awk -F'load average: ' '{print $2}' | cut -d',' -f3 | tr -d ' ')

        # Get number of CPU cores
        cpu_cores=$(nproc --all)
        ;;

    Darwin)
        # Retrieve CPU load averages via sysctl (output format: "{ 1.23 1.45 1.67 }")
        read -r load_avg_1min load_avg_5min load_avg_15min <<< "$(sysctl -n vm.loadavg | tr -d '{}')"

        # Get number of CPU cores (logical cores, equivalent to nproc --all)
        cpu_cores=$(sysctl -n hw.ncpu)
        ;;

    *)
        echo "This script is not supported for $os_type - $hostname_short"
        exit 1
        ;;
esac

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
