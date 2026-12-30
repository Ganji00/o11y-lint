# Roadmap

## Done

- Wrapper, image, test suite, GitHub Action
- CI on amd64 and arm64, Dependabot, release automation to GHCR

## Next

1. Merge the first release PR, then check that the GHCR package is public and `docker run` works logged out
2. Publish the Action to the GitHub Marketplace (manual step in the release page)
3. LogQL rule validation for the Loki ruler with `lokitool`
4. `pre-commit` hooks
5. Docker Hub mirror (needs a token stored as a repository secret)

## Maybe

- Grafana Alloy config validation, Mimir, OpenTelemetry Collector
- GitLab CI component
- `pint` for deeper rule linting
