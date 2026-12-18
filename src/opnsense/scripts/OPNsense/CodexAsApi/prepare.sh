#!/bin/sh
set -u

RC="/etc/rc.conf.d/codexasapi"
. /etc/rc.conf.d/codexasapi 2>/dev/null || true
state="${codexasapi_path:-/var/db/codex-as-api}"

state_dir="/var/db/codex-as-api"
if [ -n "${state:-}" ]; then state_dir="$state"; fi
user="_codex"
group="_codex"
logfile="/var/log/codex-as-api.log"

if ! pw groupshow "$group" >/dev/null 2>&1; then
    pw groupadd "$group" >/dev/null
fi

if ! id -u "$user" >/dev/null 2>&1; then
    pw useradd "$user" -g "$group" -d "$state_dir" -s /usr/sbin/nologin -c "Codex as API" >/dev/null
fi

mkdir -p "$state_dir" /usr/local/etc/codex-as-api
chown -R "$user:$group" "$state_dir" /usr/local/etc/codex-as-api
chmod 750 "$state_dir" /usr/local/etc/codex-as-api

if [ -f /usr/local/etc/codex-as-api/env ]; then
    chown "$user:$group" /usr/local/etc/codex-as-api/env
    chmod 600 /usr/local/etc/codex-as-api/env
fi

if [ ! -f "$logfile" ]; then
    touch "$logfile"
    chown "$user:$group" "$logfile"
    chmod 640 "$logfile"
fi
