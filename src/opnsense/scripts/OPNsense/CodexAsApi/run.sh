#!/bin/sh
set -eu
. /etc/rc.conf.d/codexasapi 2>/dev/null || true
[ -r /usr/local/etc/codex-as-api/env ] && . /usr/local/etc/codex-as-api/env
: "${codexasapi_host:=0.0.0.0}"
: "${codexasapi_port:=18080}"
: "${codexasapi_path:=/var/db/codex-as-api}"
export CODEX_AS_API_HOST="${codexasapi_host}"
export CODEX_AS_API_PORT="${codexasapi_port}"
export CODEX_AS_API_HOME="${codexasapi_path}"
if [ -n "${codexasapi_model:-}" ]; then export CODEX_AS_API_MODEL="${codexasapi_model}"; fi
exec /usr/local/bin/codex-as-api
