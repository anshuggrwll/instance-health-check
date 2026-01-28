#!/bin/bash

#===============================================================================
# Health Check Script
# Description: Checks instance health based on CPU and memory usage
# Usage: ./health_check.sh [--explain]
#===============================================================================

# Configuration - Threshold for unhealthy status (percentage)
readonly THRESHOLD=60

# Colors for output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly NC='\033[0m' # No Color

#-------------------------------------------------------------------------------
# Parse command line arguments
#-------------------------------------------------------------------------------
EXPLAIN=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --explain)
            EXPLAIN=true
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [--explain]"
            echo ""
            echo "Options:"
            echo "  --explain    Show reasons for unhealthy status"
            echo "  --help, -h   Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

#-------------------------------------------------------------------------------
# Health Check Functions
# Each function should:
#   - Return the current value (percentage)
#   - Echo the value to stdout
#-------------------------------------------------------------------------------

get_cpu_usage() {
    # Get CPU usage from /proc/stat (most reliable method for Linux)
    # Read two samples to get accurate current usage
    
    # First sample - extract all numeric values after "cpu"
    local values1
    values1=($(grep '^cpu ' /proc/stat | awk '{for(i=2;i<=NF;i++) print $i}'))
    
    local user1=${values1[0]:-0}
    local nice1=${values1[1]:-0}
    local system1=${values1[2]:-0}
    local idle1=${values1[3]:-0}
    local iowait1=${values1[4]:-0}
    local irq1=${values1[5]:-0}
    local softirq1=${values1[6]:-0}
    local steal1=${values1[7]:-0}
    
    # Wait briefly
    sleep 0.5
    
    # Second sample
    local values2
    values2=($(grep '^cpu ' /proc/stat | awk '{for(i=2;i<=NF;i++) print $i}'))
    
    local user2=${values2[0]:-0}
    local nice2=${values2[1]:-0}
    local system2=${values2[2]:-0}
    local idle2=${values2[3]:-0}
    local iowait2=${values2[4]:-0}
    local irq2=${values2[5]:-0}
    local softirq2=${values2[6]:-0}
    local steal2=${values2[7]:-0}
    
    # Calculate totals
    local total1=$((user1 + nice1 + system1 + idle1 + iowait1 + irq1 + softirq1 + steal1))
    local total2=$((user2 + nice2 + system2 + idle2 + iowait2 + irq2 + softirq2 + steal2))
    
    # Calculate deltas
    local idle_delta=$(( (idle2 + iowait2) - (idle1 + iowait1) ))
    local total_delta=$((total2 - total1))
    
    # Calculate CPU usage percentage
    local cpu_usage=0
    if [[ $total_delta -gt 0 ]]; then
        cpu_usage=$(( (total_delta - idle_delta) * 100 / total_delta ))
    fi
    
    echo "$cpu_usage"
}

get_memory_usage() {
    # Get memory usage using free command
    local mem_info
    mem_info=$(free | grep Mem)
    
    local total used
    total=$(echo "$mem_info" | awk '{print $2}')
    used=$(echo "$mem_info" | awk '{print $3}')
    
    local mem_usage=$((used * 100 / total))
    echo "$mem_usage"
}

#-------------------------------------------------------------------------------
# Main Health Check Logic
#-------------------------------------------------------------------------------

# Arrays to store check results
declare -a UNHEALTHY_REASONS=()
declare -A METRICS=()

# Perform health checks
echo "========================================"
echo "       Instance Health Check"
echo "========================================"
echo ""

# Check CPU Usage
cpu_usage=$(get_cpu_usage)
METRICS["CPU"]=$cpu_usage
echo -e "CPU Usage:    ${cpu_usage}%"

if [[ $cpu_usage -ge $THRESHOLD ]]; then
    UNHEALTHY_REASONS+=("High CPU usage: ${cpu_usage}% (threshold: ${THRESHOLD}%)")
fi

# Check Memory Usage
mem_usage=$(get_memory_usage)
METRICS["Memory"]=$mem_usage
echo -e "Memory Usage: ${mem_usage}%"

if [[ $mem_usage -ge $THRESHOLD ]]; then
    UNHEALTHY_REASONS+=("High Memory usage: ${mem_usage}% (threshold: ${THRESHOLD}%)")
fi

echo ""
echo "----------------------------------------"

#-------------------------------------------------------------------------------
# Determine and Display Health Status
#-------------------------------------------------------------------------------

if [[ ${#UNHEALTHY_REASONS[@]} -eq 0 ]]; then
    echo -e "Health Status: ${GREEN}Healthy${NC}"
    echo "----------------------------------------"
    echo ""
    echo "All metrics are within acceptable limits."
else
    echo -e "Health Status: ${RED}Unhealthy${NC}"
    echo "----------------------------------------"
    
    if [[ "$EXPLAIN" == true ]]; then
        echo ""
        echo -e "${YELLOW}Reasons for Unhealthy status:${NC}"
        for reason in "${UNHEALTHY_REASONS[@]}"; do
            echo "  • $reason"
        done
    else
        echo ""
        echo "Use --explain flag for detailed reasons."
    fi
fi

echo ""
echo "========================================"

# Exit with appropriate code (0 = healthy, 1 = unhealthy)
if [[ ${#UNHEALTHY_REASONS[@]} -eq 0 ]]; then
    exit 0
else
    exit 1
fi

