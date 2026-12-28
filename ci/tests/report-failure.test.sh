#!/usr/bin/env bash
# report-failure.yml - 'Open, update or close the issue'
#
# What this has to get right is mostly what it does not do: no second issue for a
# failure that already has one, no message a night for a job that stays red, and no
# issue closed by a run that looked at nothing.

# shellcheck source=ci/tests/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

BLOCK=$(extract_run report-failure.yml report-failure 'Open, update or close the issue')

MARKER='<!-- report-failure: .github/workflows/scan.yml -->'

# The needs context as Actions serialises it, from job=result pairs.
report_env() {
  local out="{" first=1 pair
  for pair in "$@"; do
    [ "$first" -eq 1 ] || out+=","
    first=0
    out+="\"${pair%%=*}\":{\"result\":\"${pair#*=}\",\"outputs\":{}}"
  done
  export NEEDS="$out}"
  export GH_TOKEN="token" REPO="acme/app" WORKFLOW="Scan"
  export WORKFLOW_REF="acme/app/.github/workflows/scan.yml@refs/heads/main"
  export RUN_URL="https://github.com/acme/app/actions/runs/7"
}

# An open issue that lists the given jobs as failing.
open_issue() {
  local number="$1" body="$2" job
  shift 2
  for job in "$@"; do
    body+=$'\n'"- \`$job\` (failure)"
  done
  STUB_GH_ISSUES_JSON=$(jq -n --argjson number "$number" --arg body "$body" '[{number: $number, body: $body}]')
  export STUB_GH_ISSUES_JSON
}

test_a_failure_opens_an_issue_that_names_the_job_and_the_run() {
  report_env deps=success fuzz=failure image=skipped

  run_block "$BLOCK"

  assert_status 0
  assert_called "issue create -R acme/app --title Scan fails on its schedule"
  assert_called "$MARKER"
  assert_called "- \`fuzz\` (failure)"
  assert_called "https://github.com/acme/app/actions/runs/7"
  assert_not_called "\`deps\`"
  assert_not_called "\`image\`"
}

test_only_the_issues_of_the_app_itself_are_looked_at() {
  report_env fuzz=failure

  run_block "$BLOCK"

  assert_status 0
  # Anybody can open an issue with the marker in it on a public repository.
  assert_called "issue list -R acme/app --state open --app github-actions"
}

test_a_job_that_ran_out_of_time_is_a_failure() {
  report_env deps=success fuzz=cancelled

  run_block "$BLOCK"

  assert_status 0
  assert_called "- \`fuzz\` (cancelled)"
}

test_a_failure_that_has_an_issue_updates_it_and_tells_nobody() {
  report_env deps=success fuzz=failure
  open_issue 12 "$MARKER" fuzz

  run_block "$BLOCK"

  assert_status 0
  assert_called "issue edit 12 -R acme/app"
  assert_not_called "issue create"
  assert_not_called "issue comment"
}

test_another_job_that_starts_to_fail_is_said() {
  report_env deps=failure fuzz=failure
  open_issue 12 "$MARKER" fuzz

  run_block "$BLOCK"

  assert_status 0
  assert_called "issue edit 12 -R acme/app"
  assert_called "issue comment 12 -R acme/app --body Fails now, and did not before: \`deps\`. https"
}

test_a_job_whose_name_ends_as_another_ones_is_not_taken_for_it() {
  report_env image=failure scan-image=failure
  open_issue 12 "$MARKER" scan-image

  run_block "$BLOCK"

  assert_status 0
  assert_called "did not before: \`image\`."
}

test_the_run_that_passes_closes_the_issue() {
  report_env deps=success fuzz=success image=skipped
  open_issue 12 "$MARKER" fuzz

  run_block "$BLOCK"

  assert_status 0
  assert_called "issue close 12 -R acme/app --comment Every job passes again: https"
}

test_a_run_where_no_job_ran_closes_nothing() {
  report_env deps=skipped fuzz=skipped
  open_issue 12 "$MARKER" fuzz

  run_block "$BLOCK"

  assert_status 0
  assert_not_called "issue close"
  assert_output_contains "issue #12 stays open"
}

test_a_run_that_passes_with_no_issue_open_writes_nothing() {
  report_env deps=success fuzz=success

  run_block "$BLOCK"

  assert_status 0
  assert_not_called "issue create"
  assert_not_called "issue close"
}

test_the_issue_of_another_workflow_is_left_alone() {
  report_env fuzz=failure
  open_issue 12 '<!-- report-failure: .github/workflows/race.yml -->' test

  run_block "$BLOCK"

  assert_status 0
  assert_called "issue create"
  assert_not_called "issue edit"
}

test_an_empty_context_fails_instead_of_never_reporting() {
  report_env
  run_block "$BLOCK"

  assert_status 1
  assert_output_contains "there are no jobs to report on"
  assert_not_called "issue"
}

test_an_issue_that_cannot_be_written_fails_the_job() {
  report_env fuzz=failure
  export STUB_GH_FAIL_ON="issue create"

  run_block "$BLOCK"

  assert_status 1
}

run_tests
