# `report-failure.yml`

Keep one issue open while a scheduled workflow fails, and close it when the workflow passes again.

## Inputs

| Input   | Type   | Description                                                     | Required | Default              |
| ------- | ------ | --------------------------------------------------------------- | -------- | -------------------- |
| NEEDS   | string | The calling job's own `needs` context, serialised with `toJson` | Yes      | -                    |
| RUNS_ON | string | Runner labels as JSON array                                     | No       | `'["ubuntu-26.04"]'` |

## Permissions

| Scope  | Access | Description                               |
| ------ | ------ | ----------------------------------------- |
| issues | write  | Open, update, comment on and close the issue |

## Notes

- **Why this exists.** A scheduled run is on no pull request and blocks nobody, so one that fails is seen by whoever goes and looks. A weekly scan can fail for a month that way.
- **One issue per workflow file.** It names the jobs that fail and links the last run, and every later run updates that text. An update notifies nobody. A job that starts to fail beside the ones already listed adds a comment, which does.
- **It closes itself** at the first run where every job passes. A run where every job was skipped closes nothing.
- **The calling job keeps the two halves only it can know**: `if: ${{ !cancelled() }}`, so that it runs when something failed, and a `needs` list naming every job. A job left out of the list can fail unreported.
- **`!cancelled()` and not `always()`.** A run cancelled by hand, or by a newer one of its `concurrency` group, is no failure, and `always()` would report it as one.
- **Only the default branch is reported**: scheduled runs, and runs started by hand there, so starting the workflow again after a fix closes the issue. A run of any other event or branch skips the job.
- **A job that ran into its `timeout-minutes` is reported as `cancelled`**, which is the word GitHub has for it. Only that job was cancelled and not the run, so `!cancelled()` still holds.
- **The issue is as public as the repository.** It says which jobs failed and links the run, both of which anybody can already read on a public repository, and nothing of what the jobs found. Think of it before reporting a job whose failure alone tells too much.
- Issues have to be enabled on the repository, and are written as `github-actions`, with the run's own `GITHUB_TOKEN`: no secret is needed. The issue is recognised by a comment hidden at the top of its text, so its title can be changed.

## Example

```yaml
name: Scan

on:
  schedule:
  - cron: "23 6 * * 1"
  workflow_dispatch:

permissions:
  contents: read

jobs:
  scan-deps:
    # ...
  scan-image:
    # ...

  report:
    name: Report a failure
    if: ${{ !cancelled() }}
    needs:
    - scan-deps
    - scan-image
    uses: this-is-tobi/github-workflows/.github/workflows/report-failure.yml@v0
    permissions:
      issues: write
    with:
      NEEDS: ${{ toJson(needs) }}
```
