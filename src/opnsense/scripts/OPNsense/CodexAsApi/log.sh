#!/bin/sh
logfile="/var/log/codex-as-api.log"

if [ -r "$logfile" ]; then
    tail -n 200 "$logfile"
else
    echo "Log file not found: $logfile"
fi
