# AGENTS.md — OPNsense Codex as API (`os-codex-as-api`)

## Architecture
- **OPNsense MVC plugin (`src/opnsense/mvc/`):** PHP 8 + Volt + XML model under `OPNsense\CodexAsApi` (General page, RBAC ACL, menu entry, dashboard service registration).
- **Service and templates:** rc.d + syshook startup, configd actions (`codexasapi`), template `OPNsense/CodexAsApi` rendering `/etc/rc.conf.d/codexasapi` and `/usr/local/etc/codex-as-api/env`.
- **Scripts (`src/opnsense/scripts/OPNsense/CodexAsApi/`):** prepare/runtime wrapper/log helpers.
- **Daemon:** binary `/usr/local/bin/codex-as-api` bundled into the package; source lives in `hongkongkiwi-ai-lab/codex-as-api`.

## Commands
```sh
find src tests -name '*.php' -print0 | xargs -0 -n1 php -l
php tests/php_unit_test.php
for f in scripts/*.sh src/etc/rc.d/* src/etc/rc.syshook.d/start/* src/opnsense/scripts/OPNsense/CodexAsApi/*.sh; do
  [ -f "$f" ] && sh -n "$f"
done
sh scripts/build-pkg.sh   # on FreeBSD after scripts/build-freebsd.sh
```

## Invariants
- Persist settings in `/conf/config.xml` through `OPNsense\CodexAsApi\General`.
- Never modify core OPNsense files.
- Keep secrets in `/usr/local/etc/codex-as-api/env` (0600) rendered from config.xml, and keep the daemon running as `_codex`.
