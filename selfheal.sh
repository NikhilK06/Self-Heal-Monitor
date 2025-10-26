#!/bin/bash
# ==========================================================
# Self-Healing Service Monitor
# Author: Nikhil K
# Description: Monitors services and auto-restores them if they go down.
# Version: 1.0
# ==========================================================

SERVICES=("nginx" "sshd")       
CHECK_INTERVAL=60               
LOG_FILE="/var/log/selfheal.log"
HOSTNAME=$(hostname)
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" | tee -a "$LOG_FILE"
}

check_service() {
    local service=$1
    systemctl is-active --quiet "$service"
    return $?
}

restart_service() {
    local service=$1
    log " Service '$service' is DOWN. Attempting restart..."
    sudo systemctl restart "$service"
    sleep 3
    if check_service "$service"; then
        log " Service '$service' restarted successfully on $HOSTNAME."
    else
        log " Failed to restart '$service'. Manual check required."
    fi
}
log " Starting Self-Healing Monitor on $HOSTNAME..."
while true; do
    for service in "${SERVICES[@]}"; do
        if ! check_service "$service"; then
            restart_service "$service"
        else
            log " '$service' is running normally."
        fi
    done
    sleep "$CHECK_INTERVAL"
done
