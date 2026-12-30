# Contributing

Bug reports and pull requests are welcome.

## Reporting a bug

Open an issue with:

- the command you ran
- the smallest config that shows the problem, without secrets
- the output, and what you expected
- the output of `o11y-lint versions`

If `o11y-lint` and the real server disagree about a config, say so. That's the most useful kind of report.

If the upstream tool itself gives the wrong answer, report it upstream. `o11y-lint` only runs it.

## Sending a pull request

1. For a new tool or option, open an issue first. Every tool makes the image bigger.
2. Make the change. Commands, layout and rules are in [AGENTS.md](AGENTS.md).
3. Add or update a test. A bug fix needs a fixture that fails without it.
4. Run the test suite. You only need Docker:

   ```sh
   docker build --progress=plain --target test .
   ```

5. Open the pull request against `main`. Lint and tests on amd64 and arm64 must pass.

## Commit messages

[Conventional Commits](https://www.conventionalcommits.org). They decide the next version and end up in the changelog.

- `feat:` new command or option
- `fix:` bug fix
- `docs:`, `test:`, `ci:`, `chore:` everything else

## License

Contributions are licensed under [Apache-2.0](LICENSE), like the rest of the code.
