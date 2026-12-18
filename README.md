# os-codex-as-api

**ChatGPT/Codex OAuth as an OpenAI and Anthropic compatible API server**, packaged as a native OPNsense plugin.

OPNsense plugin for running codex-as-api on the firewall: ChatGPT/Codex OAuth to OpenAI and Anthropic compatible API endpoints, with configd service control, config.xml settings, syslog and a bundled native Rust binary.

Part of the [`hongkongkiwi-selfhosted`](https://github.com/hongkongkiwi-selfhosted) collection. Install via [`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages) once a `v*` release is tagged.

## Features

- Native OPNsense service under **Services → Codex as API**, persisted in `/conf/config.xml` with RBAC ACLs.
- Bundled FreeBSD amd64 `codex-as-api` binary, configd start/stop/restart, syslog/rotating log file and boot syshook.
- Runs as the unprivileged `_codex` user with state under `/var/db/codex-as-api` and secrets rendered to a `0600` env file.

## Settings

| Setting | Default | Notes |
| --- | --- | --- |
| **Enabled** | `0` | Enable the codex-as-api server. |
| **Listen Address** | `0.0.0.0` | IP address to bind to. Use 0.0.0.0 for all IPv4 interfaces. |
| **Port** | `18080` | TCP port for the API server. Default is 18080. |
| **Admin Key** | `` | Administrator bearer key for /auth/* management endpoints. Required to log in and store ChatGPT credentials. |
| **Default Model** | `` | Optional default model override (CODEX_AS_API_MODEL). Leave empty to use the live catalog default. |
| **State Directory** | `/var/db/codex-as-api` | Directory for the application-owned OAuth credential store (auth.json). Default is /var/db/codex-as-api. |

## Install

### Via `opnsense-packages`

```sh
fetch -o /tmp/bootstrap.sh https://github.com/hongkongkiwi-selfhosted/opnsense-packages/releases/latest/download/bootstrap.sh && sh /tmp/bootstrap.sh
pkg install -y os-codex-as-api
```

Then open **Services → Codex as API** and click **Save** to apply.

### From a GitHub release `.pkg`

```sh
pkg add -f os-codex-as-api-<version>.pkg
```

### 1-line installer

```sh
fetch -o - https://raw.githubusercontent.com/hongkongkiwi-selfhosted/opnsense-os-codex-as-api/main/scripts/install.sh | sh
```

### Build from source

```sh
sh scripts/build-freebsd.sh   # on FreeBSD (or in the CI FreeBSD VM)
sh scripts/build-pkg.sh
```

## Development

```sh
find src tests -name '*.php' -print0 | xargs -0 -n1 php -l
php tests/php_unit_test.php
sh scripts/deploy.sh root@192.168.30.1
```

## TrueNAS / Docker

Also packaged as a TrueNAS SCALE app in [`truenas-packages`](https://github.com/hongkongkiwi-selfhosted/truenas-packages/tree/main/apps/codex-as-api).

## Related OPNsense Plugins

- [`os-cliproxyapi`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-cliproxyapi) — AI API gateway plugin
- [`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages) — unified OPNsense package repository
- [`hongkongkiwi-selfhosted`](https://github.com/hongkongkiwi-selfhosted) — organization home

## License

BSD-2-Clause plugin packaging (`LICENSE`). Upstream source: [`hongkongkiwi-ai-lab/codex-as-api`](https://github.com/hongkongkiwi-ai-lab/codex-as-api).
