#!/usr/bin/env sh
# Deploy os-codex-as-api plugin files to an OPNsense host over SSH.
# Usage: ./scripts/deploy.sh [root@192.168.30.1]
set -eu

HOST="${1:-root@192.168.30.1}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BIN="${BIN:-$REPO_ROOT/dist/codex-as-api-freebsd-amd64}"

CTL_DIR="$(mktemp -d /tmp/codex-as-api-deploy.XXXXXX)"
CTL_SOCK="$CTL_DIR/ssh.sock"
SSH_OPTS="-o ControlMaster=auto -o ControlPath=$CTL_SOCK -o ControlPersist=60"
trap 'ssh -o ControlPath="$CTL_SOCK" -O exit "$HOST" >/dev/null 2>&1 || true; rm -rf "$CTL_DIR"' EXIT

echo "==> Syncing OPNsense plugin files to $HOST:/usr/local/ ..."
COPYFILE_DISABLE=1 tar --no-xattrs --no-mac-metadata --uid 0 --gid 0 --uname root --gname wheel -C "$REPO_ROOT/src" -cf - etc opnsense | \
    ssh $SSH_OPTS "$HOST" "tar --no-same-owner --no-same-permissions -C /usr/local -xf -"

if [ -f "$BIN" ]; then
    echo "==> Installing executable scripts & codex-as-api binary..."
    scp -o ControlPath="$CTL_SOCK" "$BIN" "$HOST:/usr/local/bin/codex-as-api.new"
else
    echo "==> WARN: $BIN not found; keeping existing /usr/local/bin/codex-as-api on $HOST (build it with scripts/build-freebsd.sh or install the release .pkg)."
fi

ssh $SSH_OPTS "$HOST" /bin/sh <<'EOF'
chmod 0755 \
    /usr/local/etc/rc.d/os-codex-as-api \
    /usr/local/etc/rc.syshook.d/start/92-codex-as-api \
    /usr/local/opnsense/scripts/OPNsense/CodexAsApi/*
mkdir -p /usr/local/etc/codex-as-api
if [ -f /usr/local/bin/codex-as-api.new ]; then
    chmod 0755 /usr/local/bin/codex-as-api.new
    mv -f /usr/local/bin/codex-as-api.new /usr/local/bin/codex-as-api
fi
if ! id -u _codex >/dev/null 2>&1; then
    pw groupadd _codex >/dev/null 2>&1 || true
    pw useradd _codex -g _codex -d /var/db/codex-as-api -s /usr/sbin/nologin >/dev/null 2>&1 || true
fi
mkdir -p /var/db/codex-as-api
chown -R _codex:_codex /var/db/codex-as-api /usr/local/etc/codex-as-api
chmod 750 /var/db/codex-as-api /usr/local/etc/codex-as-api
if [ -f /usr/local/etc/rc.d/configd ]; then
    /usr/local/etc/rc.d/configd restart
fi
if [ -f /usr/local/opnsense/mvc/script/run_migrations.php ]; then
    /usr/local/opnsense/mvc/script/run_migrations.php OPNsense/CodexAsApi
fi
if [ -x /usr/local/sbin/configctl ]; then
    /usr/local/sbin/configctl template reload OPNsense/CodexAsApi >/dev/null 2>&1 || true
fi
if [ -f /usr/local/etc/rc.configure_plugins ]; then
    /usr/local/etc/rc.configure_plugins POST_INSTALL
fi
/usr/local/etc/rc.syshook.d/start/92-codex-as-api >/dev/null 2>&1 || true
EOF

echo "==> Done! Open OPNsense GUI -> Services -> Codex as API"
