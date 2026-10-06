#!/bin/bash
# system_monitor.sh - checks disk, memory and CPU usage, logs alerts,
# and optionally sends them to Slack.

DISK_THRESHOLD=${DISK_THRESHOLD:-80}
MEM_THRESHOLD=${MEM_THRESHOLD:-80}
CPU_THRESHOLD=${CPU_THRESHOLD:-80}
LOGFILE="${LOGFILE:-$HOME/monitor.log}"

# Optional: export SLACK_WEBHOOK_URL in your shell to enable Slack alerts

alert() {
    local msg="$1"
    echo "ALERT: $msg"
    echo "$(date '+%F %T') - $msg" >> "$LOGFILE"
    if [ -n "$SLACK_WEBHOOK_URL" ]; then
        curl -s -X POST -H 'Content-type: application/json' \
            --data "{\"text\":\"$(hostname): $msg\"}" \
            "$SLACK_WEBHOOK_URL" > /dev/null
    fi
}

echo "=============================="
echo " System Monitoring Report"
echo " Host: $(hostname)"
echo " Date: $(date)"
echo "=============================="

# Disk usage (root filesystem)
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
echo "Disk Usage:   ${DISK_USAGE}%"
if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    alert "Disk usage ${DISK_USAGE}% exceeded ${DISK_THRESHOLD}%"
fi

# Memory usage (based on available memory)
MEM_USAGE=$(free | awk '/Mem:/ {printf("%.0f", ($2-$7)/$2*100)}')
echo "Memory Usage: ${MEM_USAGE}%"
if [ "$MEM_USAGE" -gt "$MEM_THRESHOLD" ]; then
    alert "Memory usage ${MEM_USAGE}% exceeded ${MEM_THRESHOLD}%"
fi

# CPU usage (1 second sample)
CPU_USAGE=$(vmstat 1 2 | tail -1 | awk '{printf("%.0f", 100-$15)}')
echo "CPU Usage:    ${CPU_USAGE}%"
if [ "$CPU_USAGE" -gt "$CPU_THRESHOLD" ]; then
    alert "CPU usage ${CPU_USAGE}% exceeded ${CPU_THRESHOLD}%"
fi

echo ""
echo "Top 5 CPU Consuming Processes"
ps -eo pid,comm,%cpu --sort=-%cpu | head -6

echo ""
echo "Top 5 Memory Consuming Processes"
ps -eo pid,comm,%mem --sort=-%mem | head -6
