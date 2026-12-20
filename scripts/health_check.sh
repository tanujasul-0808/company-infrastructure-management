#!/bin/bash

LOG_DIR="/var/log/company-app"
LOG_FILE="$LOG_DIR/monitor.log"

DISK_THRESHOLD=80
MEMORY_THRESHOLD=80
CPU_THRESHOLD=80

mkdir -p "$LOG_DIR"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "Starting system monitoring"

# Disk usage
DISK=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
log "Disk Usage: ${DISK}%"

if [ "$DISK" -ge "$DISK_THRESHOLD" ]; then
    log "WARNING: High disk usage!"
fi

# Memory usage
MEMORY=$(free | awk '/Mem:/ {printf "%.0f", $3/$2*100}')
log "Memory Usage: ${MEMORY}%"

if [ "$MEMORY" -ge "$MEMORY_THRESHOLD" ]; then
    log "WARNING: High memory usage!"
fi

# CPU usage
read -r cpu user nice system idle iowait irq softirq steal _ < /proc/stat
TOTAL1=$((user + nice + system + idle + iowait + irq + softirq + steal))
IDLE1=$((idle + iowait))

sleep 1

read -r cpu user nice system idle iowait irq softirq steal _ < /proc/stat
TOTAL2=$((user + nice + system + idle + iowait + irq + softirq + steal))
IDLE2=$((idle + iowait))

CPU=$((100 * ( (TOTAL2 - TOTAL1) - (IDLE2 - IDLE1) ) / (TOTAL2 - TOTAL1)))
log "CPU Usage: ${CPU}%"

if [ "$CPU" -ge "$CPU_THRESHOLD" ]; then
    log "WARNING: High CPU usage!"
fi

# Application health
if curl -fsS http://127.0.0.1/health > /dev/null; then
    log "Application Health: HEALTHY"
else
    log "WARNING: Application health check FAILED!"
fi

# Service checks
systemctl is-active --quiet company-app && log "Company App: RUNNING" || log "WARNING: Company App is DOWN"
systemctl is-active --quiet nginx && log "Nginx: RUNNING" || log "WARNING: Nginx is DOWN"

log "Monitoring completed"
