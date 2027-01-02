#!/usr/bin/env bash
# attest-go.yml - 'Validate inputs': the guard against an unnamed release and
# against a run with no capability enabled. Where the checksums file comes from,
# which every capability reads, is attest-go-built-files.test.sh's.

# shellcheck source=ci/tests/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

VALIDATE=$(extract_run attest-go.yml attest "Validate inputs")

validate_env() {
  # Set by the job's own env in the workflow; covered in credential-validation.test.sh.
  export HAS_PARTIAL_APP_AUTH="false"
  export TAG="v1.2.3"
  export PROVENANCE="false"
  export SBOM="false"
  export SIGN="true"
}

test_validate_rejects_an_empty_tag() {
  validate_env
  export TAG=""

  run_block "$VALIDATE"

  assert_status 1
  assert_output_contains "TAG must name the release"
}

test_validate_rejects_no_capability_enabled() {
  validate_env
  export SIGN="false"

  run_block "$VALIDATE"

  # Would otherwise download the checksums file and do nothing with it -
  # green, and indistinguishable from a run that attested everything.
  assert_status 1
  assert_output_contains "Nothing to attest"
}

test_validate_accepts_sign_alone() {
  validate_env

  run_block "$VALIDATE"

  assert_status 0
}

test_validate_accepts_provenance_alone() {
  validate_env
  export SIGN="false"
  export PROVENANCE="true"

  run_block "$VALIDATE"

  assert_status 0
}

test_validate_accepts_every_capability_together() {
  validate_env
  export PROVENANCE="true"
  export SBOM="true"

  run_block "$VALIDATE"

  assert_status 0
}

run_tests
