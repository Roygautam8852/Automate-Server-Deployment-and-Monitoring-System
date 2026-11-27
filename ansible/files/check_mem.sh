#!/usr/bin/env bash
# ==============================================================================
# Nagios plugin: check_mem.sh
# Author: Gautam Kumar (Reg: 12307749)
# Course: INT333 DevOps Advanced Configuration Management
# Purpose: Check memory usage (%) on target Linux host via NRPE
# ==============================================================================

WARN=80
CRIT=90

usage() {
    echo "Usage: $0 -w <warn_percentage> -c <crit_percentage>"
    exit 3
}

while getopts "w:c:h" opt; do
    case "$opt" in
        w) WARN=$OPTARG ;;
        c) CRIT=$OPTARG ;;
        h|*) usage ;;
    esac
done

# Read memory statistics from /proc/meminfo
TOTAL=$(awk '/MemTotal:/ {print $2}' /proc/meminfo)
FREE=$(awk '/MemFree:/ {print $2}' /proc/meminfo)
BUFFERS=$(awk '/Buffers:/ {print $2}' /proc/meminfo)
CACHED=$(awk '/^Cached:/ {print $2}' /proc/meminfo)

if [ -z "$TOTAL" ] || [ "$TOTAL" -le 0 ]; then
    echo "UNKNOWN - Unable to read memory information from /proc/meminfo"
    exit 3
fi

# Calculate used memory without buffers and cache
USED=$(( TOTAL - FREE - BUFFERS - CACHED ))
PERCENT=$(( (USED * 100) / TOTAL ))

TOTAL_MB=$(( TOTAL / 1024 ))
USED_MB=$(( USED / 1024 ))

PERFDATA="used=${USED_MB}MB;${WARN};${CRIT};0;${TOTAL_MB}"

if [ "$PERCENT" -ge "$CRIT" ]; then
    echo "CRITICAL - Memory usage is ${PERCENT}% (${USED_MB}MB / ${TOTAL_MB}MB) | ${PERFDATA}"
    exit 2
elif [ "$PERCENT" -ge "$WARN" ]; then
    echo "WARNING - Memory usage is ${PERCENT}% (${USED_MB}MB / ${TOTAL_MB}MB) | ${PERFDATA}"
    exit 1
else
    echo "OK - Memory usage is ${PERCENT}% (${USED_MB}MB / ${TOTAL_MB}MB) | ${PERFDATA}"
    exit 0
fi
