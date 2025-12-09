#!/bin/bash

###############################################
# Chromecast Network Monitor
# Sends Slack alerts when the device becomes unreachable,
# and recovery alerts when it comes back online.
###############################################

set -euo pipefail

###############################################
#              ARGUMENT PARSING
###############################################
DRY_RUN=false

if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=true
    echo "🧪 Running in DRY RUN mode (no ping, no Slack calls)"
fi

###############################################
#               CONFIGURATION
###############################################

DEVICE_IP="${DEVICE_IP:-172.16.0.1}"   # Default safe IP in CI
SLACK_WEBHOOK_URL="${SLACK_WEBHOOK_URL:-DUMMY_WEBHOOK}"

LOG_FILE="/tmp/chromecast_slack.log"
ALERT_COOLDOWN_MINUTES=60

###############################################
#                PING CHECK
###############################################

if [[ "$DRY_RUN" == true ]]; then
    echo "DRY RUN: Simulating ping failure"
    PING_EXIT_CODE=1
else
    ping -c 5 -t 10 "$DEVICE_IP" > /dev/null 2>&1 || true
    PING_EXIT_CODE=$?
fi

###############################################
#         DEVICE OFFLINE (PING FAILED)
###############################################

if [[ $PING_EXIT_CODE -ne 0 ]]; then
    echo "❌ Chromecast unreachable."

    if [[ ! -f "$LOG_FILE" ]] || find "$LOG_FILE" -mmin +"$ALERT_COOLDOWN_MINUTES" | grep -q "$LOG_FILE"; then
        
        echo "❌ Failure detected → Slack alert needed"

        SLACK_PAYLOAD="{\"text\": \"🚨 *CRITICAL ALERT:* Chromecast ($DEVICE_IP) is disconnected from Wi-Fi.\"}"

        if [[ "$DRY_RUN" == true ]]; then
            echo "DRY RUN: Would POST Slack alert: $SLACK_PAYLOAD"
        else
            curl -s -X POST -H "Content-type: application/json" \
                --data "$SLACK_PAYLOAD" "$SLACK_WEBHOOK_URL"
            echo "$(date) - ALERT SENT: Chromecast DOWN" >> "$LOG_FILE"
        fi
    else
        echo "⚠️ Recently alerted — skipping Slack."
    fi

###############################################
#         DEVICE ONLINE (PING SUCCESS)
###############################################
else
    echo "✅ Chromecast reachable."

    if [[ -f "$LOG_FILE" ]]; then
        
        echo "📶 Device recovered → Slack recovery message"

        RECOVERY_PAYLOAD="{\"text\": \"✅ *RECOVERY:* Chromecast ($DEVICE_IP) is back online.\"}"

        if [[ "$DRY_RUN" == true ]]; then
            echo "DRY RUN: Would POST recovery alert: $RECOVERY_PAYLOAD"
        else
            curl -s -X POST -H "Content-type: application/json" \
                --data "$RECOVERY_PAYLOAD" "$SLACK_WEBHOOK_URL"
            rm "$LOG_FILE"
            echo "$(date) - RECOVERY SENT" >> "${LOG_FILE}.history"
        fi
    else
        echo "👍 Already online. No Slack needed."
    fi
fi
