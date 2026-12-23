#!/usr/bin/env bash
# release-app.yml - 'Keep the prose out of the release outputs'

# shellcheck source=ci/tests/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

BLOCK=$(extract_run release-app.yml release "Keep the prose out of the release outputs")

# The value the caller would index, read back the way fromJSON reads it.
released_value() {
  sed -n 's/^release-outputs=//p' "$GITHUB_OUTPUT" | jq -r --arg key "$1" '.[$key] // "absent"'
}

assert_released() {
  local key="$1" want="$2" got
  got=$(released_value "$key")
  if [ "$got" != "$want" ]; then
    printf 'FAIL: release-outputs[%s] is %q, want %q\n' "$key" "$got" "$want" >&2
    exit 1
  fi
}

test_a_monorepo_keeps_every_value_but_the_notes() {
  export OUTPUTS='{
    "releases_created": "true",
    "paths_released": "[\"plugins/etcd\"]",
    "plugins/etcd--release_created": "true",
    "plugins/etcd--tag_name": "plugins/etcd/v0.15.0",
    "plugins/etcd--version": "0.15.0",
    "plugins/etcd--sha": "45897b8b",
    "plugins/etcd--body": "* an address such as https://root:secret@etcd.internal:2379 is refused\n",
    "prs_created": "true",
    "pr": "{\"title\":\"chore: release main\",\"body\":\"https://root:secret@etcd.internal\"}",
    "prs": "[{\"body\":\"https://root:secret@etcd.internal\"}]"
  }'

  run_block "$BLOCK"

  assert_status 0
  assert_released "plugins/etcd--tag_name" "plugins/etcd/v0.15.0"
  assert_released "plugins/etcd--version" "0.15.0"
  assert_released "plugins/etcd--sha" "45897b8b"
  assert_released "paths_released" '["plugins/etcd"]'
  assert_released "prs_created" "true"
  assert_released "plugins/etcd--body" "absent"
  assert_released "pr" "absent"
  assert_released "prs" "absent"
  if grep -q "secret@" "$GITHUB_OUTPUT"; then
    printf 'FAIL: the notes reached the job output\n' >&2
    exit 1
  fi
}

test_a_root_package_loses_its_notes_too() {
  export OUTPUTS='{"release_created": "true", "tag_name": "v1.2.3", "body": "https://root:secret@db"}'

  run_block "$BLOCK"

  assert_status 0
  assert_released "tag_name" "v1.2.3"
  assert_released "body" "absent"
}

# A package is free to be named after what the filter looks for.
test_a_path_that_reads_like_prose_is_kept() {
  export OUTPUTS='{"body--tag_name": "body/v1.0.0", "libs/pr--version": "2.0.0", "prs--sha": "abc"}'

  run_block "$BLOCK"

  assert_status 0
  assert_released "body--tag_name" "body/v1.0.0"
  assert_released "libs/pr--version" "2.0.0"
  assert_released "prs--sha" "abc"
}

test_the_output_is_one_line() {
  export OUTPUTS='{
    "releases_created": "false",
    "paths_released": "[]"
  }'

  run_block "$BLOCK"

  assert_status 0
  if [ "$(wc -l <"$GITHUB_OUTPUT" | tr -d ' ')" != 1 ]; then
    printf 'FAIL: GITHUB_OUTPUT takes one line per value\n' >&2
    exit 1
  fi
  assert_released "releases_created" "false"
}

run_tests
