# o11y-lint

Validate **Prometheus, Alertmanager, Loki, Tempo and Pyroscope** configuration in CI, with one Docker image and one command. Works offline and needs no running servers.

[![CI](https://github.com/Ganji00/o11y-lint/actions/workflows/ci.yml/badge.svg)](https://github.com/Ganji00/o11y-lint/actions/workflows/ci.yml)

```console
$ docker run --rm -v "$PWD:/work:ro" ghcr.io/ganji00/o11y-lint loki loki.yml
FAIL  loki  loki.yml
      failed parsing config: loki.yml: yaml: unmarshal errors:
        line 1: field auth_enabledd not found in type loki.ConfigWrapper
```

## Why

- Each tool validates config differently: `promtool check config`, `amtool check-config`, `loki -verify-config`, `tempo -config.verify`.
- Pyroscope has no validation flag at all. `o11y-lint` handles it.
- The Loki, Tempo and Pyroscope images have no shell, so many CI systems cannot use them as a job image.

`o11y-lint` runs the real upstream binaries, so results match what the servers accept at startup.

## GitHub Action

```yaml
- uses: actions/checkout@v7
- uses: Ganji00/o11y-lint@v0
  with:
    command: rules
    files: monitoring/rules/**/*.yml
    args: --strict
- uses: Ganji00/o11y-lint@v0
  with:
    command: loki
    files: monitoring/loki.yml
```

Failures show up as annotations on the pull request.

## Image

The same image is on both registries, for amd64 and arm64:

- `ghcr.io/ganji00/o11y-lint`
- `ganji00/o11y-lint` on [Docker Hub](https://hub.docker.com/r/ganji00/o11y-lint)

Tags: `0.1.0` (exact version), `0.1` (latest patch), `latest`.

## Commands

| Command | Validates | Runs |
|---|---|---|
| `prometheus` | Prometheus config | `promtool check config` |
| `rules` | Alerting and recording rules | `promtool check rules` |
| `rules-test` | Rule unit tests | `promtool test rules` |
| `alertmanager` | Alertmanager config | `amtool check-config` |
| `loki` | Loki config | `loki -verify-config` |
| `tempo` | Tempo config | `tempo -config.verify` |
| `pyroscope` | Pyroscope config | config parse and startup checks |
| `versions` | | prints bundled tool versions |

| Option | For | Effect |
|---|---|---|
| `--strict` | `prometheus`, `rules` | Lint warnings, such as duplicate rules, fail the run |
| `--syntax-only` | `prometheus` | Skips checking that referenced files exist |
| `--expand-env` | `loki`, `tempo`, `pyroscope` | Expands `${VAR}` in the config |

Exit codes: `0` valid, `1` invalid, `2` usage error. All files are checked even if one fails.

## Other CI systems

The image has a shell, so it can be a job image. Clear the entrypoint and call `o11y-lint` in the script.

## Limits

- Checks are as deep as the upstream tool. Tempo, for example, rejects unknown fields but accepts an unknown storage backend name.
- LogQL rules for the Loki ruler are not supported yet. `rules` is PromQL only.
- Config is checked against the bundled versions. Run `versions` and pin an image tag close to what you deploy.

## Alternatives

- Prometheus only: `promtool` from the official `prom/prometheus` image is enough.
- Deeper Prometheus rule linting, such as checks against a live server: [cloudflare/pint](https://github.com/cloudflare/pint).
- Grafana dashboards: [grafana/dashboard-linter](https://github.com/grafana/dashboard-linter).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Code is Apache-2.0. The image also contains upstream AGPL-3.0 (unmodified) and Apache-2.0 binaries, see [THIRD_PARTY.md](THIRD_PARTY.md). Not affiliated with Grafana Labs or the CNCF.
