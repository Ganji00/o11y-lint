# Working on o11y-lint

One POSIX sh wrapper (`bin/o11y-lint`) over upstream validators, shipped as an image and a composite GitHub Action (`action.yml`). See `ROADMAP.md` for status and next steps.

## Commands

- Test: `docker build --progress=plain --target test .` (bats runs inside the real image)
- Lint: `shellcheck bin/o11y-lint && hadolint Dockerfile`

## Decisions

- The wrapper is POSIX sh because the image is Alpine and logic is small. Do not add a language runtime.
- Never reimplement validation. Upstream binaries decide what is valid.
- An option a command does not support is a usage error (exit 2), never silently ignored.
- Upstream images are pinned by tag and digest. Dependabot bumps them, tests catch behavior changes.
- Every command needs a good and a bad fixture, and the test must assert the error reason is shown.
- The AGPL binaries stay unmodified. Keep `THIRD_PARTY.md` and `licenses/` correct when adding a tool.

## Tool quirks

- Pyroscope has no verify flag and exits 1 even for valid config. We pass an unknown `-target` and look for `unrecognised module name`, which is only reached after the config is accepted.
- Pyroscope logs a maxprocs line before its version output.
- Tempo `-config.verify` accepts unknown storage backend names.

## Releases

Conventional Commits. release-please maintains a release PR. Merging it tags the version, pushes the image to GHCR and moves the `v0` tag.
