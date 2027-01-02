#!/usr/bin/env bash
# release-app.yml - 'Tag major and minor versions', against real repositories.
#
# Callers run these workflows at the major tag, so what matters is what the
# remote goes through while the tags move: one push, in which neither tag is
# ever absent and both move or neither does. A stub that records calls cannot
# tell that from a deletion followed by a creation.

# shellcheck source=ci/tests/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

WORKFLOW="$WORKFLOWS_DIR/release-app.yml"
BLOCK=$(extract_run release-app.yml release "Tag major and minor versions")

ZEROS="0000000000000000000000000000000000000000"

# A bare repository that writes down every ref change it is asked for, as
# `<push> <old> <new> <ref>`, and a clone of it standing on a first commit.
remote_and_clone() {
  rm -f "$SANDBOX/bin/git"
  export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
  export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null

  REMOTE="$SANDBOX/remote.git"
  export CHANGES="$SANDBOX/changes"
  : >"$CHANGES"
  git init -q --bare "$REMOTE"
  cat >"$REMOTE/hooks/pre-receive" <<'HOOK'
#!/usr/bin/env bash
while read -r old new ref; do
  printf '%s %s %s %s\n' "$$" "$old" "$new" "$ref" >>"$CHANGES"
done
HOOK
  chmod +x "$REMOTE/hooks/pre-receive"

  git clone -q "$REMOTE" "$SANDBOX/clone" 2>/dev/null
  cd "$SANDBOX/clone" || exit 1
  git commit -q --allow-empty -m "first"
  git push -q origin HEAD:main
  : >"$CHANGES"

  export MAJOR=1 MINOR=2 PUSH_TOKEN=""
  export GITHUB_SERVER_URL="https://github.com"
}

commit_of() { # tag
  git -C "$REMOTE" rev-parse --verify --quiet "refs/tags/$1^{commit}"
}

assert_points_at_head() { # tag
  if [ "$(commit_of "$1")" != "$(git rev-parse HEAD)" ]; then
    printf 'FAIL: %s is at %q, expected HEAD\n' "$1" "$(commit_of "$1")" >&2
    exit 1
  fi
}

test_the_first_release_creates_both_tags() {
  remote_and_clone

  run_block "$BLOCK"

  assert_status 0
  assert_points_at_head v1
  assert_points_at_head v1.2
}

test_the_next_release_moves_both_in_one_push_and_deletes_neither() {
  remote_and_clone
  run_block "$BLOCK"
  git commit -q --allow-empty -m "second"
  : >"$CHANGES"

  run_block "$BLOCK"

  assert_status 0
  assert_points_at_head v1
  assert_points_at_head v1.2
  if [ "$(cut -d' ' -f1 "$CHANGES" | sort -u | wc -l)" -ne 1 ] || [ "$(wc -l <"$CHANGES")" -ne 2 ]; then
    printf 'FAIL: expected both tags in one push, got:\n%s\n' "$(cat "$CHANGES")" >&2
    exit 1
  fi
  if grep -q " $ZEROS refs/" "$CHANGES"; then
    printf 'FAIL: a tag was deleted on the way:\n%s\n' "$(cat "$CHANGES")" >&2
    exit 1
  fi
}

test_a_new_minor_leaves_the_tag_of_the_last_one() {
  remote_and_clone
  run_block "$BLOCK"
  local first
  first=$(git rev-parse HEAD)
  git commit -q --allow-empty -m "second"
  export MINOR=3

  run_block "$BLOCK"

  assert_status 0
  assert_points_at_head v1
  assert_points_at_head v1.3
  if [ "$(commit_of v1.2)" != "$first" ]; then
    printf 'FAIL: v1.2 moved\n' >&2
    exit 1
  fi
}

# A push that is refused leaves callers on the release they were on.
test_a_refused_tag_leaves_both_where_they_were() {
  remote_and_clone
  run_block "$BLOCK"
  local first
  first=$(git rev-parse HEAD)
  git commit -q --allow-empty -m "second"
  cat >"$REMOTE/hooks/update" <<'HOOK'
#!/usr/bin/env bash
[ "$1" != refs/tags/v1.2 ]
HOOK
  chmod +x "$REMOTE/hooks/update"

  run_block "$BLOCK"

  if [ "$RUN_STATUS" -eq 0 ]; then
    printf 'FAIL: a refused push must fail the step\n' >&2
    exit 1
  fi
  if [ "$(commit_of v1)" != "$first" ] || [ "$(commit_of v1.2)" != "$first" ]; then
    printf 'FAIL: a tag moved although the push was refused\n' >&2
    exit 1
  fi
}

test_a_version_that_is_no_number_is_refused() {
  remote_and_clone
  export MINOR='2 --delete'

  run_block "$BLOCK"

  assert_status 1
  assert_output_contains "Expected numeric"
}

# --- The credential ---------------------------------------------------------

# The Authorization headers git would send, the way it reads them: an empty
# value clears every one before it. What git does with the list is its own
# documented behaviour; what is checked here is the list at the push.
headers_at_the_push() {
  git config --local "http.https://github.com/.extraheader" "AUTHORIZATION: basic checkout"
  local real
  real=$(command -v git)
  cat >"$SANDBOX/bin/git" <<WRAPPER
#!/usr/bin/env bash
if [ "\$1" = push ]; then
  printf '%s\n' "\$*" >"$SANDBOX/push_argv"
  "$real" config --get-all "http.https://github.com/.extraheader" |
    awk '/^\$/ { n = 0; next } { h[++n] = \$0 } END { for (i = 1; i <= n; i++) print h[i] }' >"$SANDBOX/headers"
fi
exec "$real" "\$@"
WRAPPER
  chmod +x "$SANDBOX/bin/git"
  hash -r
}

test_the_push_keeps_the_checkout_credential_without_another() {
  remote_and_clone
  headers_at_the_push

  run_block "$BLOCK"

  assert_status 0
  if [ "$(cat "$SANDBOX/headers")" != "AUTHORIZATION: basic checkout" ]; then
    printf 'FAIL: unexpected headers:\n%s\n' "$(cat "$SANDBOX/headers")" >&2
    exit 1
  fi
}

test_the_push_sends_the_app_credential_alone_when_given_one() {
  remote_and_clone
  headers_at_the_push
  export PUSH_TOKEN="app-token"
  local expected
  expected="AUTHORIZATION: basic $(printf 'x-access-token:app-token' | base64)"

  run_block "$BLOCK"

  assert_status 0
  if [ "$(cat "$SANDBOX/headers")" != "$expected" ]; then
    printf 'FAIL: expected only the App credential, got:\n%s\n' "$(cat "$SANDBOX/headers")" >&2
    exit 1
  fi
  assert_output_contains "::add-mask::"
  if grep -q "app-token\|basic" "$SANDBOX/push_argv"; then
    printf 'FAIL: the credential is on the command line\n' >&2
    exit 1
  fi
}

# Later steps push with what the checkout left.
test_the_app_credential_does_not_outlive_the_step() {
  remote_and_clone
  headers_at_the_push
  export PUSH_TOKEN="app-token"

  run_block "$BLOCK"

  assert_status 0
  if [ "$(git config --local --get-all "http.https://github.com/.extraheader")" != "AUTHORIZATION: basic checkout" ]; then
    printf 'FAIL: the checkout credential was changed\n' >&2
    exit 1
  fi
}

# The credential the caller supplied is the one that moves the tags, with nothing
# to switch on: the one release-please was given for the release tag itself.
test_the_tags_are_pushed_with_the_credential_of_the_release() {
  local release tags
  release=$(yq -r '.jobs.release.steps[] | select(.id == "release") | .with.token' "$WORKFLOW")
  tags=$(yq -r '.jobs.release.steps[] | select(.name == "Tag major and minor versions") | .env.PUSH_TOKEN' "$WORKFLOW")
  if [ "$tags" != "\${{ steps.app-token.outputs.token || secrets.GH_PAT }}" ]; then
    printf 'FAIL: unexpected credential expression: %q\n' "$tags" >&2
    exit 1
  fi
  if [ "$release" != "${tags% \}\}} || github.token }}" ]; then
    printf 'FAIL: the release tag and the others are not pushed alike: %q and %q\n' "$release" "$tags" >&2
    exit 1
  fi
}

run_tests
