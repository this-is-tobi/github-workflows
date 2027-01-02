#!/usr/bin/env bash
# attest-go.yml with CHECKSUMS_ARTIFACT: the checksums file comes from the job
# that built the files rather than from the release, and the release is held to
# it - every asset, before anything is published.

# shellcheck source=ci/tests/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

WORKFLOW="$WORKFLOWS_DIR/attest-go.yml"
READ=$(extract_run attest-go.yml attest "Check the checksums file of the build")
HOLDS=$(extract_run attest-go.yml attest "Check the release holds what was built")

step_names() {
  yq '.jobs.attest.steps[].name' "$WORKFLOW"
}

step_field() { # step name, yq path under the step
  yq -r ".jobs.attest.steps[] | select(.name == \"$1\") | $2" "$WORKFLOW"
}

position() { # step name
  step_names | grep -n -x -- "$1" | cut -d: -f1
}

sha() { # file
  sha256sum "$1" | cut -d' ' -f1
}

# What the job holds once every step before the check has run: the build's
# checksums file, and the two files this workflow made and attached itself.
built() {
  mkdir -p "$SANDBOX/work/release-assets"
  cd "$SANDBOX/work" || exit 1

  printf 'linux archive' >linux.tar.gz
  printf 'darwin archive' >darwin.tar.gz
  LINUX=$(sha linux.tar.gz)
  DARWIN=$(sha darwin.tar.gz)
  printf '%s  %s\n' "$LINUX" app_linux.tar.gz "$DARWIN" app_darwin.tar.gz >release-assets/checksums.txt
  printf 'bundle' >checksums.txt.cosign.bundle
  printf 'sbom' >sbom.spdx.json

  export GH_TOKEN="test-token"
  export GH_REPO="my-org/my-repo"
  export TAG="v1.2.3"
  export CHECKSUMS_FILE="checksums.txt"
  export CHECKSUMS_ARTIFACT="checksums"
  export SIGN="true"
  export SBOM="true"
}

# The release as GitHub states it, every file the one that was built. A filter
# given as an argument changes it.
released() {
  STUB_GH_RELEASE_VIEW_JSON=$(jq -cn \
    --arg linux "$LINUX" \
    --arg darwin "$DARWIN" \
    --arg sums "$(sha release-assets/checksums.txt)" \
    --arg bundle "$(sha checksums.txt.cosign.bundle)" \
    --arg sbom "$(sha sbom.spdx.json)" \
    "{assets: [
      {name: \"app_darwin.tar.gz\", digest: \"sha256:\(\$darwin)\"},
      {name: \"app_linux.tar.gz\", digest: \"sha256:\(\$linux)\"},
      {name: \"checksums.txt\", digest: \"sha256:\(\$sums)\"},
      {name: \"checksums.txt.cosign.bundle\", digest: \"sha256:\(\$bundle)\"},
      {name: \"sbom.spdx.json\", digest: \"sha256:\(\$sbom)\"}
    ]} | ${1:-.}")
  export STUB_GH_RELEASE_VIEW_JSON
}

OTHER="sha256:$(printf 'another file' | sha256sum | cut -d' ' -f1)"

# --- Check the release holds what was built --------------------------------

test_holds_accepts_a_release_of_exactly_what_was_built() {
  built
  released

  run_block "$HOLDS"

  assert_status 0
  assert_output_contains "5 files"
}

test_holds_refuses_an_archive_that_was_replaced() {
  built
  released ".assets[1].digest = \"$OTHER\""

  run_block "$HOLDS"

  assert_status 1
  assert_output_contains "sha256:$LINUX  app_linux.tar.gz"
  assert_output_contains "$OTHER  app_linux.tar.gz"
  assert_output_lacks "app_darwin.tar.gz"
}

# An archive and the checksums file replaced together agree with each other,
# which is the case reading the checksums back from the release cannot see.
test_holds_refuses_a_checksums_file_that_was_replaced_with_its_archive() {
  built
  released ".assets[1].digest = \"$OTHER\" | .assets[2].digest = \"$OTHER\""

  run_block "$HOLDS"

  assert_status 1
  assert_output_contains "$OTHER  checksums.txt"
  assert_output_contains "$OTHER  app_linux.tar.gz"
}

test_holds_refuses_a_release_that_lacks_an_archive() {
  built
  released "del(.assets[0])"

  run_block "$HOLDS"

  assert_status 1
  assert_output_contains "sha256:$DARWIN  app_darwin.tar.gz"
}

test_holds_refuses_a_file_nothing_here_made() {
  built
  released ".assets += [{name: \"app_linux_v2.tar.gz\", digest: \"$OTHER\"}]"

  run_block "$HOLDS"

  assert_status 1
  assert_output_contains "$OTHER  app_linux_v2.tar.gz"
}

# The names of this workflow's own two files are no way in: each is compared
# like the rest, and expected only when this run made it.
test_holds_refuses_a_replaced_sbom() {
  built
  released ".assets[4].digest = \"$OTHER\""

  run_block "$HOLDS"

  assert_status 1
  assert_output_contains "$OTHER  sbom.spdx.json"
}

test_holds_refuses_a_signature_bundle_this_run_did_not_make() {
  built
  released
  export SIGN="false"

  run_block "$HOLDS"

  assert_status 1
  assert_output_contains "checksums.txt.cosign.bundle"
}

test_holds_expects_neither_file_when_neither_was_made() {
  built
  released "del(.assets[3,4])"
  export SIGN="false"
  export SBOM="false"

  run_block "$HOLDS"

  assert_status 0
}

# An upload that never finished has a name and no digest.
test_holds_refuses_an_asset_github_states_no_digest_for() {
  built
  released ".assets[1].digest = null"

  run_block "$HOLDS"

  assert_status 1
  assert_output_contains "app_linux.tar.gz"
}

test_holds_reads_a_checksums_file_written_in_binary_mode() {
  built
  printf '%s *%s\n' "$LINUX" app_linux.tar.gz "$DARWIN" app_darwin.tar.gz >release-assets/checksums.txt
  released

  run_block "$HOLDS"

  assert_status 0
}

test_holds_fails_when_the_release_cannot_be_read() {
  built
  released
  export STUB_GH_FAIL_ON="release view"

  run_block "$HOLDS"

  assert_status 1
}

# The lists being compared are nobody else's to write: a repository can hold
# files of any name, links among them, and a self-hosted runner can hold the
# ones of an earlier run.
test_holds_compares_nothing_it_finds_in_the_workspace() {
  built
  released ".assets[1].digest = \"$OTHER\""
  ln -s released.txt built.txt
  ln -s built released

  run_block "$HOLDS"

  assert_status 1
  assert_output_contains "$OTHER  app_linux.tar.gz"
}

# A branch may carry the name of a tag, and checkout prefers it to the tag
# unless the ref says which is meant. In a directory of its own, what the
# repository holds cannot stand where this job keeps its files.
test_the_source_is_the_tag_s_and_stays_apart() {
  local ref path scanned
  ref=$(step_field "Checks-out repository" .with.ref)
  path=$(step_field "Checks-out repository" .with.path)
  scanned=$(step_field "Generate SBOM" .with.path)

  if [ "$ref" != "refs/tags/\${{ inputs.TAG }}" ]; then
    printf 'FAIL: the ref must be the tag and nothing else of that name, got %q\n' "$ref" >&2
    return 1
  fi
  if [ "$path" != "source" ] || [ "$scanned" != "source/\${{ inputs.WORKING_DIRECTORY }}" ]; then
    printf 'FAIL: checked out in %q, scanned in %q\n' "$path" "$scanned" >&2
    return 1
  fi
}

# syft is started beside the source and not in it, so it has to be told.
test_the_source_s_own_syft_configuration_is_used() {
  local config
  config=$(step_field "Generate SBOM" .with.config)

  if [ "$config" != "\${{ hashFiles('source/.syft.yaml') != '' && 'source/.syft.yaml' || '' }}" ]; then
    printf 'FAIL: the configuration of the source is not passed on, got %q\n' "$config" >&2
    return 1
  fi
}

# After everything that attaches a file, and before the credential that
# publishes exists in the job.
test_holds_runs_between_the_last_upload_and_the_publication() {
  local here earlier later condition
  here=$(position "Check the release holds what was built")

  for earlier in "Sign the checksums file" "Upload the SBOM as a release asset" "Attest build provenance"; do
    if [ "$(position "$earlier")" -gt "$here" ]; then
      printf 'FAIL: %q must come before the check\n' "$earlier" >&2
      return 1
    fi
  done
  for later in "Generate GitHub App token" "Publish draft release"; do
    if [ "$(position "$later")" -lt "$here" ]; then
      printf 'FAIL: %q must come after the check\n' "$later" >&2
      return 1
    fi
  done

  condition=$(step_field "Check the release holds what was built" .if)
  if [ "$condition" != "\${{ inputs.CHECKSUMS_ARTIFACT != '' }}" ]; then
    printf 'FAIL: the check must run exactly when CHECKSUMS_ARTIFACT is set; got %q\n' "$condition" >&2
    return 1
  fi
}

# --- Check the checksums file of the build ---------------------------------

test_read_accepts_the_build_s_checksums_file() {
  built

  run_block "$READ"

  assert_status 0
}

test_read_refuses_an_artifact_without_the_file() {
  built
  export CHECKSUMS_FILE="app_checksums.txt"

  run_block "$READ"

  assert_status 1
  assert_output_contains "app_checksums.txt"
  assert_output_contains "CHECKSUMS_ARTIFACT"
}

# GitHub states sha256 and nothing else, so no other algorithm can be compared.
test_read_refuses_checksums_that_are_not_sha256() {
  built
  printf '%s  app_linux.tar.gz\n' "$(sha512sum linux.tar.gz | cut -d' ' -f1)" >release-assets/checksums.txt

  run_block "$READ"

  assert_status 1
  assert_output_contains "sha256"
}

test_read_refuses_an_empty_checksums_file() {
  built
  : >release-assets/checksums.txt

  run_block "$READ"

  assert_status 1
}

# --- Where the checksums file comes from -----------------------------------

# One source or the other, never the release's copy on top of the build's.
test_exactly_one_source_is_read() {
  local release artifact
  release=$(step_field "Download the checksums file" .if)
  artifact=$(step_field "Download the checksums file of the build" .if)

  if [ "$release" != "\${{ inputs.CHECKSUMS_ARTIFACT == '' }}" ] ||
     [ "$artifact" != "\${{ inputs.CHECKSUMS_ARTIFACT != '' }}" ]; then
    printf 'FAIL: unexpected conditions: release %q, artifact %q\n' "$release" "$artifact" >&2
    return 1
  fi
}

# No run id and no token: another run's artifact is out of reach, which is what
# makes this copy the build's own.
test_the_artifact_is_read_from_this_run_alone() {
  local with
  with=$(step_field "Download the checksums file of the build" '.with | keys | join(",")')
  if [ "$with" != "name,path" ]; then
    printf 'FAIL: expected only a name and a path, got %q\n' "$with" >&2
    return 1
  fi
}

# --- release-go.yml, the other end -----------------------------------------

test_release_go_uploads_the_checksums_file_and_fails_without_one() {
  local step condition missing path
  step='.jobs.release.steps[] | select(.name == "Upload the checksums file")'
  condition=$(yq -r "$step | .if" "$WORKFLOWS_DIR/release-go.yml")
  missing=$(yq -r "$step | .with.\"if-no-files-found\"" "$WORKFLOWS_DIR/release-go.yml")
  path=$(yq -r "$step | .with.path" "$WORKFLOWS_DIR/release-go.yml")

  if [ "$condition" != "\${{ inputs.CHECKSUMS_ARTIFACT != '' }}" ]; then
    printf 'FAIL: unexpected condition %q\n' "$condition" >&2
    return 1
  fi
  if [ "$missing" != "error" ]; then
    printf 'FAIL: a missing checksums file must fail the build job, got %q\n' "$missing" >&2
    return 1
  fi
  if [ "$path" != "\${{ format('{0}/dist/{1}', inputs.WORKING_DIRECTORY, inputs.CHECKSUMS_FILE) }}" ]; then
    printf 'FAIL: unexpected path %q\n' "$path" >&2
    return 1
  fi
}

run_tests
