# Working on o11y-lint

One POSIX sh wrapper over upstream config validators, shipped as a Docker image and a composite GitHub Action. For people and coding agents. The contribution process is in [CONTRIBUTING.md](CONTRIBUTING.md).

## Layout

| Path | What it is |
|---|---|
| `bin/o11y-lint` | The wrapper. All logic lives here |
| `Dockerfile` | Copies upstream binaries into Alpine. The `test` stage runs the test suite |
| `action.yml` | GitHub Action. Expands globs, then runs the image |
| `tests/o11y-lint.bats`, `tests/fixtures/` | Tests and the configs they use |
| `THIRD_PARTY.md`, `licenses/` | License info for the bundled binaries |
| `llms.txt` | Short usage summary for LLMs |

## Commands

You only need Docker. The first build pulls all upstream images, so it takes a while.

```sh
# Full test suite, same as CI
docker build --progress=plain --target test .

# Fast loop: build once, then run your local wrapper and tests without a rebuild
# -f filters by test name, drop it to run everything
docker build --target test -t o11y-lint:test .
docker run --rm --entrypoint bats \
  -v "$PWD/bin/o11y-lint:/usr/local/bin/o11y-lint:ro" \
  -v "$PWD/tests:/work/tests:ro" \
  o11y-lint:test -f loki tests

# Lint
docker run --rm -v "$PWD:/mnt:ro" koalaman/shellcheck:stable bin/o11y-lint
docker run --rm -i hadolint/hadolint < Dockerfile
docker run --rm -v "$PWD:/repo:ro" -w /repo rhysd/actionlint:latest
```

## Rules

- Keep the wrapper POSIX sh. The image is Alpine and the logic is small. No bash features, no language runtime.
- Never reimplement validation. Upstream binaries decide what is valid.
- An option a command does not support is a usage error (exit 2), never silently ignored.
- Exit codes are a public contract: 0 valid, 1 invalid, 2 usage error.
- Every command has a good and a bad fixture. The test asserts that the error reason is shown, not only the exit code.
- Pin upstream images by tag and digest. Dependabot bumps them, tests catch behavior changes.
- Loki, Tempo and Pyroscope are AGPL and stay unmodified. Only `promtool` and `amtool` (Apache-2.0) are stripped.
- In `action.yml`, pass inputs through `env`, never into the script text. That prevents shell injection.
- Watch the image size. Almost all of it is the bundled binaries, so a new tool needs a good reason.

## Adding a tool

1. `Dockerfile`: a pinned `FROM` and a `COPY --from`.
2. `bin/o11y-lint`: the help text, `versions`, `check`, and the command and option `case` lists.
3. `tests/`: `<command>-good.yml`, `<command>-bad.yml`, a test, and the tool name in the `versions` test.
4. Docs: `README.md`, `llms.txt`, and the descriptions in `action.yml`.
5. Licensing: `THIRD_PARTY.md`, `licenses/`, and the license label in the `Dockerfile` if it changes.

## Tool quirks

- Pyroscope has no verify flag and exits 1 even for valid config. We pass an unknown `-target` and look for `unrecognised module name`, which is only reached after the config is accepted.
- Pyroscope logs a maxprocs line before its version output.
- Tempo `-config.verify` accepts unknown storage backend names.

## Releases

release-please keeps a release PR open, based on Conventional Commits. Merging it tags the version, pushes the image to GHCR, moves the `v0` tag and copies the image to Docker Hub. If only the copy fails, run the `Docker Hub` workflow by hand with the version. CI on that PR waits for a maintainer to approve the run. Don't edit `CHANGELOG.md` or the image version in `action.yml` by hand.
