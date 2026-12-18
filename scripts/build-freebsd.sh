#!/usr/bin/env sh
# Build codex-as-api natively for FreeBSD amd64 (OPNsense).
# Run on FreeBSD/OPNsense, or in CI via vmactions/freebsd-vm.
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
OUT_DIR="$REPO_ROOT/dist"
OUT_BIN="$OUT_DIR/codex-as-api-freebsd-amd64"
SOURCE_REPO="${CODEX_AS_API_REPO:-hongkongkiwi-ai-lab/codex-as-api}"
REF="${CODEX_AS_API_REF:-6c4f396326274c0877fde3c646084c8593ebbddc}"

if [ "$(uname -s)" != "FreeBSD" ]; then
    echo "ERROR: this build must run on FreeBSD (use the release binary/.pkg on other hosts, or run in the CI FreeBSD VM)." >&2
    exit 1
fi

for tool in cargo fetch tar; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "ERROR: required tool not found: $tool" >&2
        exit 1
    fi
done

WORK="$(mktemp -d /tmp/codex-as-api-build.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$OUT_DIR"

echo "==> Fetching codex-as-api ${REF}..."
fetch -q -o "$WORK/src.tar.gz" "https://github.com/${SOURCE_REPO}/archive/${REF}.tar.gz"
tar -xzf "$WORK/src.tar.gz" -C "$WORK"
SRC="$WORK/codex-as-api-${REF}"

echo "==> Building Rust binary..."
(
    cd "$SRC"
    cargo build --release --locked --manifest-path rust/Cargo.toml
)

install -m 0755 "$SRC/rust/target/release/codex-as-api" "$OUT_BIN"
echo "==> Built $OUT_BIN"
ls -lh "$OUT_BIN"
