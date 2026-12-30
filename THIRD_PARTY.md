# Third-party software in the container image

The code in this repository is licensed under Apache-2.0. The container image also
contains binaries copied from the official upstream images. `loki`, `tempo` and `pyroscope`
are unmodified. `promtool` and `amtool` have their debug symbols stripped to save space:

| Binary | License | Source |
|---|---|---|
| `promtool` | Apache-2.0 | https://github.com/prometheus/prometheus |
| `amtool` | Apache-2.0 | https://github.com/prometheus/alertmanager |
| `loki` | AGPL-3.0-only | https://github.com/grafana/loki |
| `tempo` | AGPL-3.0-only | https://github.com/grafana/tempo |
| `pyroscope` | AGPL-3.0-only | https://github.com/grafana/pyroscope |

Exact versions are in `/usr/share/doc/o11y-lint/VERSIONS` inside the image and in the
`FROM` lines of the `Dockerfile` for each release. The matching source code is at the
tag with the same version in each repository above. License texts and notices are in
`/usr/share/doc/o11y-lint/` in the image and in `licenses/` in this repository.

Prometheus and Alertmanager are projects of the Cloud Native Computing Foundation.
Grafana, Loki, Tempo and Pyroscope are trademarks of Grafana Labs. This project is
not affiliated with or endorsed by either of them.
