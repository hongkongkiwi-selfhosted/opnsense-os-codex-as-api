#!/bin/sh
# Cleanly uninstall os-codex-as-api from OPNsense.
# Usage: sh scripts/uninstall.sh [--purge]
set -eu

PURGE=0
if [ "${1:-}" = "--purge" ]; then
    PURGE=1
fi

echo "==> Stopping Codex as API..."
[ -x /usr/local/etc/rc.d/os-codex-as-api ] && /usr/local/etc/rc.d/os-codex-as-api stop </dev/null >/dev/null 2>&1 || true

echo "==> Removing plugin files..."
rm -f /usr/local/bin/codex-as-api
rm -f /usr/local/etc/rc.d/os-codex-as-api
rm -f /etc/rc.conf.d/codexasapi
rm -f /usr/local/etc/rc.syshook.d/start/92-codex-as-api
rm -f /usr/local/etc/inc/plugins.inc.d/codexasapi.inc
rm -f /usr/local/opnsense/version/codex-as-api
rm -f /usr/local/opnsense/service/conf/actions.d/actions_codexasapi.conf
rm -rf /usr/local/opnsense/service/templates/OPNsense/CodexAsApi
rm -rf /usr/local/opnsense/mvc/app/models/OPNsense/CodexAsApi
rm -rf /usr/local/opnsense/mvc/app/controllers/OPNsense/CodexAsApi
rm -rf /usr/local/opnsense/mvc/app/views/OPNsense/CodexAsApi
rm -rf /usr/local/opnsense/scripts/OPNsense/CodexAsApi
rm -rf /usr/local/etc/codex-as-api

if [ "$PURGE" -eq 1 ]; then
    echo "==> Purging state and logs (/var/db/codex-as-api, /var/log/codex-as-api.log)..."
    rm -rf /var/db/codex-as-api /var/log/codex-as-api.log /var/run/codex-as-api.pid
fi

echo "==> Flushing OPNsense plugin & menu caches..."
[ -f /usr/local/etc/rc.d/configd ] && /usr/local/etc/rc.d/configd restart >/dev/null 2>&1 || true
[ -f /usr/local/etc/rc.configure_plugins ] && /usr/local/etc/rc.configure_plugins POST_DEINSTALL >/dev/null 2>&1 || true
echo "==> os-codex-as-api uninstalled."
