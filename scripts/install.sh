#!/bin/sh
# 1-line installer for os-codex-as-api on OPNsense (run as root).
set -eu

REPO_URL="${CODEXASAPI_PLUGIN_REPO_URL:-https://github.com/hongkongkiwi-selfhosted/opnsense-os-codex-as-api}"
TMPDIR="$(mktemp -d /tmp/codex-as-api-plugin-install.XXXXXX)"
trap 'rm -rf "$TMPDIR"' EXIT

echo "==> Downloading opnsense-os-codex-as-api..."
fetch -o "$TMPDIR/src.tar.gz" "${REPO_URL}/archive/refs/heads/main.tar.gz"
tar -xzf "$TMPDIR/src.tar.gz" -C "$TMPDIR"
SRC_DIR="$(find "$TMPDIR" -maxdepth 1 -type d -name 'opnsense-os-codex-as-api-*' | head -n 1)"
if [ -z "$SRC_DIR" ]; then
    echo "ERROR: failed to extract source archive" >&2
    exit 1
fi

echo "==> Copying plugin files to /usr/local/..."
cp -R "$SRC_DIR/src/etc" "$SRC_DIR/src/opnsense" /usr/local/
mkdir -p /usr/local/etc/codex-as-api
chmod 0755 /usr/local/etc/rc.d/os-codex-as-api \
           /usr/local/etc/rc.syshook.d/start/92-codex-as-api \
           /usr/local/opnsense/scripts/OPNsense/CodexAsApi/*

if [ ! -x /usr/local/bin/codex-as-api ]; then
    if [ -f "$SRC_DIR/dist/codex-as-api-freebsd-amd64" ]; then
        echo "==> Installing bundled FreeBSD binary..."
        install -m 0755 "$SRC_DIR/dist/codex-as-api-freebsd-amd64" /usr/local/bin/codex-as-api
    else
        echo "==> Fetching latest release binary..."
        fetch -o "$TMPDIR/codex-as-api.new" "${REPO_URL}/releases/latest/download/codex-as-api-freebsd-amd64" || {
            echo "ERROR: no codex-as-api binary installed. Use a release .pkg or run scripts/build-freebsd.sh." >&2
            exit 1
        }
        install -m 0755 "$TMPDIR/codex-as-api.new" /usr/local/bin/codex-as-api
    fi
fi

if ! id -u _codex >/dev/null 2>&1; then
    pw groupadd _codex >/dev/null 2>&1 || true
    pw useradd _codex -g _codex -d /var/db/codex-as-api -s /usr/sbin/nologin >/dev/null 2>&1 || true
fi
mkdir -p /var/db/codex-as-api /usr/local/etc/codex-as-api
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

echo "==> os-codex-as-api installed! Open OPNsense GUI -> Services -> Codex as API"
