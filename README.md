# Instance Health Check Script

A lightweight bash script to monitor the health status of Linux instances based on CPU and memory usage.

## Features

- ✅ **CPU Monitoring** - Real-time CPU usage tracking via `/proc/stat`
- ✅ **Memory Monitoring** - Memory usage tracking via `free` command
- ✅ **Configurable Threshold** - Default 60% (easily adjustable)
- ✅ **Color-coded Output** - Green for healthy, red for unhealthy
- ✅ **Explain Mode** - Detailed reasons for unhealthy status
- ✅ **Exit Codes** - Returns 0 (healthy) or 1 (unhealthy) for automation
- ✅ **Extensible Design** - Easy to add new health checks

## Installation

```bash
# Clone the repository
git clone https://github.com/anshuggrwll/instance-health-check.git
cd instance-health-check

# Make the script executable
chmod +x health_check.sh
```

## Usage

### Basic Health Check
```bash
./health_check.sh
```

### With Detailed Explanation
```bash
./health_check.sh --explain
```

### Show Help
```bash
./health_check.sh --help
```

## Sample Output

### Healthy Instance
```
========================================
       Instance Health Check
========================================

CPU Usage:    5%
Memory Usage: 37%

----------------------------------------
Health Status: Healthy
----------------------------------------

All metrics are within acceptable limits.

========================================
```

### Unhealthy Instance (with --explain)
```
========================================
       Instance Health Check
========================================

CPU Usage:    75%
Memory Usage: 82%

----------------------------------------
Health Status: Unhealthy
----------------------------------------

Reasons for Unhealthy status:
  • High CPU usage: 75% (threshold: 60%)
  • High Memory usage: 82% (threshold: 60%)

========================================
```

## Configuration

Edit the threshold at the top of `health_check.sh`:

```bash
# Configuration - Threshold for unhealthy status (percentage)
readonly THRESHOLD=60
```

## Extending the Script

To add new health checks (e.g., disk usage):

1. **Add a new function:**
```bash
get_disk_usage() {
    df / | tail -1 | awk '{print $5}' | tr -d '%'
}
```

2. **Call it in the main section:**
```bash
disk_usage=$(get_disk_usage)
METRICS["Disk"]=$disk_usage
echo -e "Disk Usage:   ${disk_usage}%"

if [[ $disk_usage -ge $THRESHOLD ]]; then
    UNHEALTHY_REASONS+=("High Disk usage: ${disk_usage}% (threshold: ${THRESHOLD}%)")
fi
```

## Use Cases

- **Monitoring Scripts** - Integrate with cron jobs for periodic health checks
- **CI/CD Pipelines** - Validate instance health before deployments
- **Auto-scaling Triggers** - Use exit codes to trigger scaling decisions
- **Alerting Systems** - Parse output for monitoring dashboards

## Requirements

- Linux-based operating system
- Bash 4.0+
- Standard utilities: `grep`, `awk`, `free`

## License

MIT License - feel free to use and modify as needed.

## Author

Created for AIOps automation workflows.

