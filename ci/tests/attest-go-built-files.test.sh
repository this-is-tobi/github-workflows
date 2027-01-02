#!/usr/bin/env bash
# attest-go.yml and release-go.yml together: the checksums file comes from the
# job that built the files and never from the release, with nothing for a caller
# to name, and the release is held to it - every asset, before anything is
# published.

# shellcheck source=ci/tests/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

WORKFLOW="$WORKFLOWS_DIR/attest-go.yml"
NAME=$(extract_run attest-go.yml attest "Name the artifact of the build")
READ=$(extract_run attest-go.yml attest "Check the checksums file of the build")
HOLDS=$(extract_run attest-go.yml attest "Check the release holds what was built")
FIND=$(extract_run release-go.yml release "Find the checksums file")

output() { # name, as the step that ran last wrote it
  sed -n "s/^$1=//p" "$GITHUB_OUTPUT"
}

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
  export RUNNER_TEMP="$SANDBOX/temp"
  SUMS="$RUNNER_TEMP/built"
  mkdir -p "$SANDBOX/work" "$SUMS"
  cd "$SANDBOX/work" || exit 1

  printf 'linux archive' >linux.tar.gz
  printf 'darwin archive' >darwin.tar.gz
  LINUX=$(sha linux.tar.gz)
  DARWIN=$(sha darwin.tar.gz)
  printf '%s  %s\n' "$LINUX" app_linux.tar.gz "$DARWIN" app_darwin.tar.gz >"$SUMS/checksums.txt"
  printf 'bundle' >checksums.txt.cosign.bundle
  printf 'sbom' >sbom.spdx.json

  export GH_TOKEN="test-token"
  export GH_REPO="my-org/my-repo"
  export TAG="v1.2.3"
  export CHECKSUMS_FILE="checksums.txt"
  export ARTIFACT="checksums-v1.2.3"
  export SIGN="true"
  export SBOM="true"
}

# The release as GitHub states it, every file the one that was built. A filter
# given as an argument changes it.
released() {
  STUB_GH_RELEASE_VIEW_JSON=$(jq -cn \
    --arg linux "$LINUX" \
    --arg darwin "$DARWIN" \
    --arg sums "$(sha "$SUMS/checksums.txt")" \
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
  printf '%s *%s\n' "$LINUX" app_linux.tar.gz "$DARWIN" app_darwin.tar.gz >"$SUMS/checksums.txt"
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
  if [ "$condition" != "null" ]; then
    printf 'FAIL: every release is held to its build; got the condition %q\n' "$condition" >&2
    return 1
  fi
}

# --- Check the checksums file of the build ---------------------------------

test_read_names_the_build_s_checksums_file() {
  built

  run_block "$READ"

  assert_status 0
  [ "$(output file)" = "checksums.txt" ] || {
    printf 'FAIL: unexpected file %q\n' "$(output file)" >&2
    exit 1
  }
}

# GoReleaser's own default holds the version, so no caller could name it once.
test_read_takes_whatever_name_the_build_gave_it() {
  built
  mv "$SUMS/checksums.txt" "$SUMS/app_1.2.3_checksums.txt"

  run_block "$READ"

  assert_status 0
  [ "$(output file)" = "app_1.2.3_checksums.txt" ] || {
    printf 'FAIL: unexpected file %q\n' "$(output file)" >&2
    exit 1
  }
}

test_read_refuses_an_artifact_of_several_files() {
  built
  cp "$SUMS/checksums.txt" "$SUMS/other.txt"

  run_block "$READ"

  assert_status 1
  assert_output_contains "checksums-v1.2.3"
  assert_output_contains "other.txt"
}

test_read_refuses_an_empty_artifact() {
  built
  rm "$SUMS/checksums.txt"

  run_block "$READ"

  assert_status 1
  assert_output_contains "checksums-v1.2.3"
}

test_read_refuses_a_directory_in_the_place_of_the_file() {
  built
  rm "$SUMS/checksums.txt"
  mkdir "$SUMS/dist"
  printf 'x' >"$SUMS/dist/checksums.txt"

  run_block "$READ"

  assert_status 1
  assert_output_contains "must hold one file"
}

# It becomes an argument of cosign and gh, and the name of a release asset.
test_read_refuses_a_name_that_reads_as_an_option() {
  built
  mv "$SUMS/checksums.txt" "$SUMS/--clobber"

  run_block "$READ"

  assert_status 1
}

# GitHub states sha256 and nothing else, so no other algorithm can be compared.
test_read_refuses_checksums_that_are_not_sha256() {
  built
  printf '%s  app_linux.tar.gz\n' "$(sha512sum linux.tar.gz | cut -d' ' -f1)" >"$SUMS/checksums.txt"

  run_block "$READ"

  assert_status 1
  assert_output_contains "sha256"
}

test_read_refuses_an_empty_checksums_file() {
  built
  : >"$SUMS/checksums.txt"

  run_block "$READ"

  assert_status 1
}

# --- Where the checksums file comes from -----------------------------------

# Read back from the release, the list is whatever the release holds by then.
test_nothing_is_read_back_from_the_release() {
  if grep -q 'release download' "$WORKFLOW"; then
    printf 'FAIL: attest-go.yml downloads from the release it attests\n' >&2
    return 1
  fi
}

# No run id and no token: another run's artifact is out of reach, which is what
# makes this copy the build's own. A name and not a pattern, which would succeed
# on nothing, and nothing that would let the run go on without the file.
test_the_artifact_is_read_from_this_run_alone_and_has_to_be_there() {
  local step with name carry_on
  step="Download the checksums file of the build"
  with=$(step_field "$step" '.with | keys | join(",")')
  name=$(step_field "$step" .with.name)
  carry_on=$(step_field "$step" '."continue-on-error"')
  if [ "$with" != "name,path" ] || [ "$name" != "\${{ steps.artifact.outputs.name }}" ]; then
    printf 'FAIL: expected only the name and a path, got %q (%q)\n' "$with" "$name" >&2
    return 1
  fi
  if [ "$carry_on" != "null" ] || [ "$(step_field "$step" .if)" != "null" ]; then
    printf 'FAIL: the run must not go on without the file\n' >&2
    return 1
  fi
}

test_provenance_waits_for_the_checksums_file_and_for_nothing_else() {
  local condition
  condition=$(step_field "Attest build provenance" .if)
  if [ "$condition" != "\${{ !cancelled() && inputs.PROVENANCE && steps.built.outcome == 'success' }}" ]; then
    printf 'FAIL: unexpected condition %q\n' "$condition" >&2
    return 1
  fi
}

# --- release-go.yml, the other end -----------------------------------------

# GoReleaser's own record of a build, cut to the fields that are read.
goreleaser_wrote() { # tag, checksums file...
  local tag=$1
  shift
  mkdir -p "$SANDBOX/module/dist"
  cd "$SANDBOX" || exit 1
  export WORKING_DIRECTORY="module"
  jq -cn --arg tag "$tag" '{project_name: "app", tag: $tag, version: "1.2.3"}' >module/dist/metadata.json
  jq -cn '[{name: "app_linux.tar.gz", path: "dist/app_linux.tar.gz", type: "Archive"}]
    + [$ARGS.positional[] | {name: ., path: ("dist/" + .), type: "Checksum"}]' \
    --args "$@" >module/dist/artifacts.json
}

test_find_names_the_file_goreleaser_wrote() {
  goreleaser_wrote v1.2.3 app_1.2.3_checksums.txt

  run_block "$FIND"

  assert_status 0
  if [ "$(output path)" != "module/dist/app_1.2.3_checksums.txt" ] || [ "$(output name)" != "checksums-v1.2.3" ]; then
    printf 'FAIL: unexpected outputs:\n%s\n' "$(cat "$GITHUB_OUTPUT")" >&2
    exit 1
  fi
}

# Nothing to hand over is attest-go's to refuse. The release is out by now, and a
# caller that attests nothing has done nothing wrong.
test_find_lets_a_build_without_one_checksums_file_pass() {
  goreleaser_wrote v1.2.3
  run_block "$FIND"
  assert_status 0
  assert_output_contains "::notice::"
  [ -z "$(output name)" ] || exit 1

  goreleaser_wrote v1.2.3 app_linux.tar.gz.sha256 app_darwin.tar.gz.sha256
  run_block "$FIND"
  assert_status 0
  assert_output_contains "::notice::"
  [ -z "$(output name)" ] || exit 1

  rm -r "$SANDBOX/module/dist"
  run_block "$FIND"
  assert_status 0
  assert_output_contains "::notice::"
  [ -z "$(output name)" ] || exit 1
}

# The release is out when these run, so neither may turn its job red. The other
# end is the one that has to stop.
test_handing_the_file_over_never_fails_the_release() {
  local name carry_on
  for name in "Find the checksums file" "Upload the checksums file"; do
    carry_on=$(yq -r ".jobs.release.steps[] | select(.name == \"$name\") | .\"continue-on-error\"" "$WORKFLOWS_DIR/release-go.yml")
    if [ "$carry_on" != "true" ]; then
      printf 'FAIL: %q fails a release that is out\n' "$name" >&2
      return 1
    fi
  done
}

# The one thing the two workflows have to agree on, for every shape of tag.
test_both_ends_give_the_artifact_the_same_name() {
  local tag here there
  for tag in v1.2.3 v1.2.3-rc.1 1.2.3+build.5 plugins/pg/v1.2.3 cli-v1.2.3 'odd"tag|v1'; do
    goreleaser_wrote "$tag" checksums.txt
    : >"$GITHUB_OUTPUT"
    run_block "$FIND"
    assert_status 0
    there=$(output name)

    : >"$GITHUB_OUTPUT"
    TAG="$tag" run_block "$NAME"
    assert_status 0
    here=$(output name)

    if [ -z "$here" ] || [ "$here" != "$there" ] || [[ ! "$here" =~ ^checksums-[A-Za-z0-9._+-]+$ ]]; then
      printf 'FAIL: %q is %q in attest-go and %q in release-go\n' "$tag" "$here" "$there" >&2
      exit 1
    fi
  done
}

test_release_go_uploads_what_it_found() {
  local step condition missing path name
  step='.jobs.release.steps[] | select(.name == "Upload the checksums file")'
  condition=$(yq -r "$step | .if" "$WORKFLOWS_DIR/release-go.yml")
  missing=$(yq -r "$step | .with.\"if-no-files-found\"" "$WORKFLOWS_DIR/release-go.yml")
  path=$(yq -r "$step | .with.path" "$WORKFLOWS_DIR/release-go.yml")
  name=$(yq -r "$step | .with.name" "$WORKFLOWS_DIR/release-go.yml")

  if [ "$condition" != "\${{ steps.checksums.outputs.name != '' }}" ] || [ "$missing" != "error" ]; then
    printf 'FAIL: unexpected condition %q, or a missing file is let through (%q)\n' "$condition" "$missing" >&2
    return 1
  fi
  if [ "$path" != "\${{ steps.checksums.outputs.path }}" ] || [ "$name" != "\${{ steps.checksums.outputs.name }}" ]; then
    printf 'FAIL: unexpected path %q or name %q\n' "$path" "$name" >&2
    return 1
  fi
}

run_tests
