#!/usr/bin/env bats

setup() {
  cd "$BATS_TEST_DIRNAME/fixtures"
  unset GITHUB_ACTIONS
}

assert_good_and_bad() {
  run o11y-lint "$1" "$1-good.yml"
  echo "$output"
  [ "$status" -eq 0 ]
  [ "$output" = "ok    $1  $1-good.yml" ]

  run o11y-lint "$1" "$1-bad.yml"
  echo "$output"
  [ "$status" -eq 1 ]
  # The reason must reach the user, not only the exit code.
  [[ "$output" == *"$2"* ]]
}

@test "prometheus" { assert_good_and_bad prometheus scrape_intervall; }
@test "rules" { assert_good_and_bad rules "parse error"; }
@test "rules-test" { assert_good_and_bad rules-test FAILED; }
@test "alertmanager" { assert_good_and_bad alertmanager missing; }
@test "loki" { assert_good_and_bad loki auth_enabledd; }
@test "tempo" { assert_good_and_bad tempo backendd; }
@test "pyroscope" { assert_good_and_bad pyroscope backendd; }

@test "one bad file fails the run, remaining files are still checked" {
  run o11y-lint loki loki-bad.yml loki-good.yml
  [ "$status" -eq 1 ]
  [[ "$output" == *"FAIL  loki  loki-bad.yml"* ]]
  [[ "$output" == *"ok    loki  loki-good.yml"* ]]
}

@test "missing file fails" {
  run o11y-lint loki nope.yml
  [ "$status" -eq 1 ]
  [[ "$output" == *"file not found"* ]]
}

@test "--syntax-only skips referenced files" {
  run o11y-lint prometheus prometheus-missing-file.yml
  [ "$status" -eq 1 ]
  run o11y-lint prometheus --syntax-only prometheus-missing-file.yml
  [ "$status" -eq 0 ]
}

@test "--strict turns duplicate rules into an error" {
  run o11y-lint rules rules-duplicate.yml
  [ "$status" -eq 0 ]
  run o11y-lint rules --strict rules-duplicate.yml
  [ "$status" -eq 1 ]
}

@test "--expand-env expands variables" {
  run o11y-lint loki loki-env.yml
  [ "$status" -eq 1 ]
  LOKI_PORT=3100 run o11y-lint loki --expand-env loki-env.yml
  [ "$status" -eq 0 ]
}

@test "usage errors exit 2" {
  run o11y-lint
  [ "$status" -eq 2 ]
  run o11y-lint nope file.yml
  [ "$status" -eq 2 ]
  run o11y-lint loki
  [ "$status" -eq 2 ]
  run o11y-lint loki --strict loki-good.yml
  [ "$status" -eq 2 ]
}

@test "GitHub annotations are single line and only emitted in Actions" {
  run o11y-lint loki loki-bad.yml
  [[ "$output" != *"::error"* ]]
  GITHUB_ACTIONS=true run o11y-lint loki loki-bad.yml
  [ "$status" -eq 1 ]
  [[ "$output" == *"::error file=loki-bad.yml,title=o11y-lint loki::"*"%0A"* ]]
}

@test "versions lists every bundled tool" {
  run o11y-lint versions
  echo "$output"
  [ "$status" -eq 0 ]
  for tool in promtool amtool loki tempo pyroscope; do
    [[ "$output" == *"$tool"* ]]
  done
}
