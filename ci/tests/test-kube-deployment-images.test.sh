#!/usr/bin/env bash
# How test-kube-deployment.yml brings the images of IMAGES into the cluster.
#
# Docker 29 keeps the index of a multi-platform image with the content of one
# platform, and `kind load` imports every platform the index names. Pulled by
# its name, an image that is published for two architectures cannot be loaded.

set -uo pipefail
# shellcheck source=ci/tests/lib.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

WORKFLOW="test-kube-deployment.yml"

INDEX='{"manifests":[
  {"digest":"sha256:arm","platform":{"os":"linux","architecture":"arm64"}},
  {"digest":"sha256:windows","platform":{"os":"windows","architecture":"amd64"}},
  {"digest":"sha256:amd","platform":{"os":"linux","architecture":"amd64"}},
  {"digest":"sha256:attestation","platform":{"os":"unknown","architecture":"unknown"}}]}'

install_stubs() {
  cat >"$SANDBOX/bin/docker" <<'STUB'
#!/usr/bin/env bash
args="$*"
printf 'docker|%s\n' "$args" >>"$CALL_LOG"
case "$args" in
  version*) printf '%s\n' "${STUB_ARCH:-amd64}" ;;
  "buildx imagetools inspect"*)
    if [ -z "${STUB_MANIFEST:-}" ]; then
      printf 'stub docker: no such manifest\n' >&2
      exit 1
    fi
    printf '%s' "$STUB_MANIFEST"
    ;;
  pull*) exit "${STUB_PULL_STATUS:-0}" ;;
esac
exit 0
STUB
  cat >"$SANDBOX/bin/kind" <<'STUB'
#!/usr/bin/env bash
args="$*"
printf 'kind|%s\n' "$args" >>"$CALL_LOG"
STUB
  chmod +x "$SANDBOX/bin/docker" "$SANDBOX/bin/kind"
}

load_images() {
  install_stubs
  export IMAGES="$1" CLUSTER_NAME="chart-testing"
  run_block "$(extract_run "$WORKFLOW" test-kind 'Pull and load images into Kind')"
}

test_the_manifest_of_the_platform_is_pulled_and_not_the_index() {
  export STUB_MANIFEST="$INDEX"
  load_images "ghcr.io/org/api:1.2"
  assert_status 0
  assert_called "docker|pull ghcr.io/org/api@sha256:amd"
  assert_not_called "docker|pull ghcr.io/org/api:1.2"
  assert_called "docker|tag ghcr.io/org/api@sha256:amd ghcr.io/org/api:1.2"
  assert_called "kind|load docker-image --name chart-testing ghcr.io/org/api:1.2"
}

test_the_platform_is_that_of_the_docker_that_runs_the_cluster() {
  export STUB_MANIFEST="$INDEX" STUB_ARCH="arm64"
  load_images "ghcr.io/org/api:1.2"
  assert_status 0
  assert_called "docker|pull ghcr.io/org/api@sha256:arm"
}

test_an_image_of_one_platform_is_pulled_by_its_name() {
  export STUB_MANIFEST='{"config":{"digest":"sha256:config"},"layers":[]}'
  load_images "ghcr.io/org/api:1.2"
  assert_status 0
  assert_called "docker|pull ghcr.io/org/api:1.2"
  assert_called "kind|load docker-image --name chart-testing ghcr.io/org/api:1.2"
}

test_an_image_that_cannot_be_looked_up_is_pulled_by_its_name() {
  load_images "ghcr.io/org/api:1.2"
  assert_status 0
  assert_called "docker|pull ghcr.io/org/api:1.2"
}

test_the_port_of_a_registry_is_not_a_tag() {
  export STUB_MANIFEST="$INDEX"
  load_images "registry.local:5000/org/api"
  assert_status 0
  assert_called "docker|pull registry.local:5000/org/api@sha256:amd"
  assert_called "docker|tag registry.local:5000/org/api@sha256:amd registry.local:5000/org/api"
}

test_an_image_named_by_its_digest_is_loaded_under_its_tag() {
  export STUB_MANIFEST="$INDEX"
  load_images "ghcr.io/org/api:1.2@sha256:index"
  assert_status 0
  assert_called "imagetools inspect --raw ghcr.io/org/api:1.2@sha256:index"
  assert_called "docker|pull ghcr.io/org/api@sha256:amd"
  assert_called "docker|tag ghcr.io/org/api@sha256:amd ghcr.io/org/api:1.2"
  grep -qx 'kind|load docker-image --name chart-testing ghcr.io/org/api:1.2' "$CALL_LOG" || {
    printf 'FAIL: the image is not loaded under its tag\n%s\n' "$(cat "$CALL_LOG")" >&2
    exit 1
  }
}

test_every_line_is_an_image_and_an_empty_one_is_none() {
  export STUB_MANIFEST="$INDEX"
  load_images $'  ghcr.io/org/api:1.2\n\nghcr.io/org/worker:3\n'
  assert_status 0
  assert_call_count "kind|load docker-image" 2
  assert_called "kind|load docker-image --name chart-testing ghcr.io/org/worker:3"
}

test_an_image_that_cannot_be_pulled_fails_the_step() {
  export STUB_MANIFEST="$INDEX" STUB_PULL_STATUS=1
  load_images $'ghcr.io/org/api:1.2\nghcr.io/org/worker:3'
  assert_status 1
  assert_not_called "kind|load"
}

test_the_cluster_that_is_deleted_is_the_one_that_was_created() {
  install_stubs
  export CLUSTER_NAME="chart-testing"
  run_block "$(extract_run "$WORKFLOW" test-kind 'Cleanup Kind cluster')"
  assert_status 0
  assert_called "kind|delete cluster --name chart-testing"
}

run_tests
