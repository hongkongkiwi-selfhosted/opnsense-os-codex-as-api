#!/bin/sh
# Build a native FreeBSD/OPNsense .pkg archive (os-codex-as-api-<version>.pkg).
# Run scripts/build-freebsd.sh first (dist/codex-as-api-freebsd-amd64),
# or run this on FreeBSD where the binary can be built in place.
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DEFAULT_ABI="$(pkg config ABI 2>/dev/null || echo FreeBSD:14:amd64)"
ABI="${CODEXASAPI_ABI:-${DEFAULT_ABI}}"
DEFAULT_VERSION="$(awk -F= '/^PLUGIN_VERSION/ {gsub(/[ \t]/, "", $2); print $2; exit}' "$REPO_ROOT/Makefile" 2>/dev/null || echo 0.1.0)"
VERSION="${CODEXASAPI_VERSION:-${DEFAULT_VERSION:-0.1.0}}"
STAGE="$REPO_ROOT/dist/pkg-stage"
OUT_DIR="$REPO_ROOT/dist"
BIN_SRC="$REPO_ROOT/dist/codex-as-api-freebsd-amd64"

if [ ! -f "$BIN_SRC" ]; then
    echo "ERROR: $BIN_SRC not found. Run scripts/build-freebsd.sh first." >&2
    exit 1
fi

rm -rf "$STAGE"
mkdir -p "$STAGE/usr/local/bin" "$STAGE/usr/local/etc/codex-as-api" "$OUT_DIR"

cp -R "$REPO_ROOT/src/etc" "$REPO_ROOT/src/opnsense" "$STAGE/usr/local/"
install -m 0755 "$BIN_SRC" "$STAGE/usr/local/bin/codex-as-api"

chmod 0755 "$STAGE/usr/local/etc/rc.d/os-codex-as-api" \
           "$STAGE/usr/local/etc/rc.syshook.d/start/92-codex-as-api" \
           "$STAGE/usr/local/opnsense/scripts/OPNsense/CodexAsApi/"* 2>/dev/null || true

(cd "$STAGE" && find usr -type f | sed 's|^|/|' | sort) > "$STAGE/plist"

cat >"$STAGE/+MANIFEST" <<EOF
name: "os-codex-as-api"
version: "${VERSION}"
origin: "sysutils/os-codex-as-api"
categories: ["sysutils"]
licenses: ["BSD2CLAUSE"]
comment: "ChatGPT/Codex OAuth as an OpenAI and Anthropic compatible API server"
www: "https://github.com/hongkongkiwi-selfhosted/opnsense-os-codex-as-api"
maintainer: "andy@starship.nexus"
prefix: "/"
abi: "${ABI}"
desc: "OPNsense plugin for running codex-as-api on the firewall: ChatGPT/Codex OAuth to OpenAI and Anthropic compatible API endpoints, with configd service control, config.xml settings, syslog and a bundled native Rust binary."
scripts: {
  post-install: "if ! id -u _codex >/dev/null 2>&1; then pw groupadd _codex >/dev/null 2>&1 || true; pw useradd _codex -g _codex -d /var/db/codex-as-api -s /usr/sbin/nologin >/dev/null 2>&1 || true; fi\nmkdir -p /var/db/codex-as-api /usr/local/etc/codex-as-api\nchown -R _codex:_codex /var/db/codex-as-api /usr/local/etc/codex-as-api\nchmod 750 /var/db/codex-as-api /usr/local/etc/codex-as-api\nif [ -f /usr/local/etc/rc.d/configd ]; then /usr/local/etc/rc.d/configd restart; fi\nif [ -f /usr/local/opnsense/mvc/script/run_migrations.php ]; then /usr/local/opnsense/mvc/script/run_migrations.php OPNsense/CodexAsApi; fi\nif [ -x /usr/local/sbin/configctl ]; then /usr/local/sbin/configctl template reload OPNsense/CodexAsApi >/dev/null 2>&1 || true; fi\nif [ -f /usr/local/etc/rc.configure_plugins ]; then /usr/local/etc/rc.configure_plugins POST_INSTALL; fi\n/usr/local/etc/rc.syshook.d/start/92-codex-as-api >/dev/null 2>&1 || true"
  pre-deinstall: "[ -x /usr/local/etc/rc.d/os-codex-as-api ] && /usr/local/etc/rc.d/os-codex-as-api stop >/dev/null 2>&1 || true"
  post-deinstall: "rm -f /etc/rc.conf.d/codexasapi\nif [ -f /usr/local/etc/rc.configure_plugins ]; then /usr/local/etc/rc.configure_plugins POST_DEINSTALL; fi"
}
EOF

if command -v pkg >/dev/null 2>&1 && [ "$(uname -s)" = "FreeBSD" ]; then
    pkg create -M "$STAGE/+MANIFEST" -r "$STAGE" -p "$STAGE/plist" -o "$OUT_DIR"
    ls -lh "$OUT_DIR/os-codex-as-api-${VERSION}.pkg"
else
    echo "==> Staged FreeBSD package manifest & plist in $STAGE (run on FreeBSD with 'pkg create' to emit .pkg)"
fi
