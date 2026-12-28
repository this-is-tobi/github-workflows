# `test-go.yml`

Runs a Go module's test suite, across an optional operating-system matrix and an optional set of build tags. Detects the module and its test files first, and reports rather than passes when either is missing.

The defaults are the flags that make a green run mean something: `-count=1` (so the result cache cannot answer for a suite that never ran), `-race`, and `-shuffle=on`. Each can be turned off; none is off by default.

## Inputs

| Input                  | Type    | Description                                                                                        | Required | Default             |
| ---------------------- | ------- | -------------------------------------------------------------------------------------------------- | -------- | ------------------- |
| GO_VERSION             | string  | Go version to use. Empty reads it from `go.mod`                                                    | No       | ""                  |
| WORKING_DIRECTORY      | string  | Working directory for the module under test                                                        | No       | "."                 |
| PACKAGES               | string  | Package pattern to test                                                                            | No       | "./..."             |
| BUILD_TAGS             | string  | Build tag sets as a JSON array of strings; one pass each, `""` meaning no tags                     | No       | '[""]'              |
| RUNNERS                | string  | Runner label sets to test across, as a JSON array of JSON arrays. Empty uses `RUNS_ON` alone       | No       | ""                  |
| RUNS_ON                | string  | Runner labels as JSON array                                                                        | No       | '["ubuntu-26.04"]'  |
| RACE                   | boolean | Whether to run with the race detector                                                              | No       | true                |
| SHUFFLE                | boolean | Whether to randomise test order                                                                    | No       | true                |
| COUNT                  | string  | Value for `-count`. "1" disables the test result cache                                             | No       | "1"                 |
| TIMEOUT                | string  | Value for `-timeout`                                                                               | No       | "10m"               |
| TEST_COMMAND           | string  | Custom command, replacing the assembled `go test` invocation entirely                              | No       | ""                  |
| TEST_PRECOMMAND        | string  | Command to run before the tests                                                                    | No       | ""                  |
| COVERAGE               | boolean | Whether to collect coverage                                                                        | No       | false               |
| COVERAGE_PACKAGES      | string  | Value for `-coverpkg`                                                                              | No       | ""                  |
| COVERAGE_ARTIFACT_NAME | string  | Artifact name for the coverage profile                                                             | No       | go-tests-coverage   |
| COVERAGE_ARTIFACT_PATH | string  | Path of the coverage profile                                                                       | No       | ./coverage.out      |
| CACHE                  | boolean | Whether to cache the module and build caches                                                       | No       | true                |
| CACHE_DEPENDENCY_PATH  | string  | Files the cache is named after, one per line, from the root of the repository                      | No       | `go.sum`            |
| FAIL_ON_ERROR          | boolean | Whether to fail the workflow on test failures                                                      | No       | true                |

## Permissions

| Scope    | Access | Description                 |
| -------- | ------ | --------------------------- |
| contents | read   | Read source files for tests |

## Notes

- **The Go version comes from `go.mod` by default.** The module already declares the version it is meant to build with, and a default pinned in this workflow would silently disagree with it. `GO_VERSION` overrides.
- **Two silent negatives are detected rather than assumed.** `go test ./...` over a module with no `_test.go` files exits 0 without testing anything, and a `WORKING_DIRECTORY` pointing somewhere without a `go.mod` fails in a way that reads like a toolchain problem. Both get their own job saying so. Test files under `vendor/` do not count — a dependency's tests are not this module's.
- **`BUILD_TAGS` is a list because a build tag produces a second binary.** A change that compiles under one tag set and not another is exactly what a tagged tree makes easy to miss, so `'["", "ai"]'` runs the suite both ways.
- **`RUNNERS` keeps `RUNS_ON`'s meaning.** `RUNS_ON` is the label set for one runner, as everywhere else in this repository; `RUNNERS` is a list of such label sets. Leaving `RUNNERS` empty wraps `RUNS_ON` into a one-entry matrix, so both paths run through the same job rather than through two that drift.
- **`fail-fast` is off.** One operating system failing is a result about that operating system, and cancelling the others throws away the comparison that makes it readable.
- **The coverage profile is uploaded once**, from the first matrix entry: identical artifact names across a matrix collide, and the profiles are the same measurement taken on different machines.
- **Pull requests share a Go cache only if the default branch saved it.** A run restores the caches of its own pull request and of the default branch, nothing else. `setup-go` keys them by runner image, Go version and `go.sum`, and saves only when nothing holds the key yet, so the first job to finish decides what every later one finds. [Filling the cache pull requests start from](#filling-the-cache-pull-requests-start-from) puts the right content there.
- **`TEST_PRECOMMAND` runs in the test step's own shell**, so it can export a variable or change directory for the tests that follow. A pre-command calling `exit` directly therefore ends the step there, with its own status and without the workflow's own message — it still fails, just more quietly.

## Usage

### Basic

```yaml
jobs:
  test:
    uses: this-is-tobi/github-workflows/.github/workflows/test-go.yml@v0
    permissions:
      contents: read
```

### Across two operating systems

A suite reads the machine it runs on — data directories, `$PATH`, `/etc` — and a bug in that isolation looks exactly like a passing test until somebody else's machine is different. A second operating system is what notices.

```yaml
jobs:
  test:
    uses: this-is-tobi/github-workflows/.github/workflows/test-go.yml@v0
    permissions:
      contents: read
    with:
      RUNNERS: '[["ubuntu-26.04"], ["macos-15"]]'
```

### With a build tag

Runs the suite twice: once untagged, once with `-tags ai`.

```yaml
jobs:
  test:
    uses: this-is-tobi/github-workflows/.github/workflows/test-go.yml@v0
    permissions:
      contents: read
    with:
      BUILD_TAGS: '["", "ai"]'
```

### With coverage

`COVERAGE_PACKAGES` is worth setting where most of a module is exercised from other packages' tests, which otherwise reads as untested when it is not.

```yaml
jobs:
  test:
    uses: this-is-tobi/github-workflows/.github/workflows/test-go.yml@v0
    permissions:
      contents: read
    with:
      COVERAGE: true
      COVERAGE_PACKAGES: "./..."
```

### A Makefile instead of the assembled command

`TEST_COMMAND` replaces the `go test` invocation entirely, for a project whose gate already lives in a Makefile.

```yaml
jobs:
  test:
    uses: this-is-tobi/github-workflows/.github/workflows/test-go.yml@v0
    permissions:
      contents: read
    with:
      TEST_COMMAND: "make hard"
      RUNNERS: '[["ubuntu-26.04"], ["macos-15"]]'
```

### Filling the cache pull requests start from

Where CI runs on pull requests alone, nothing is ever saved on the default branch: every pull request compiles all of its dependencies again, then saves a cache that no other one can read. This workflow compiles on the default branch what the pull requests' Go jobs compile, and runs none of it.

```yaml
name: Cache

on:
  push:
    branches:
    - main
  workflow_dispatch:

concurrency:
  group: cache-${{ github.ref }}
  cancel-in-progress: true

permissions:
  contents: read

jobs:
  go:
    uses: this-is-tobi/github-workflows/.github/workflows/test-go.yml@v0
    permissions:
      contents: read
    with:
      TEST_COMMAND: go vet ./... && go test -exec=true ./... && go test -race -exec=true ./...
      RUNNERS: '[["ubuntu-26.04"], ["macos-15"]]'
```

`-exec=true` builds each test binary and hands it to `true`, which runs nothing. Go never records that as a test result, so no later run can take it for a pass.

- **Compile with the flags the jobs use.** Go keeps a separate build for each set of them: `-race`, `-trimpath`, another `GOOS`. A job whose flags are missing here still compiles everything, after a restore that reports a hit.
- **Name every runner image the jobs run on.** The image is part of the key, so a cache saved on `ubuntu-26.04` is never found on `ubuntu-latest` once that label means a newer release. The same goes for `GO_VERSION` and `WORKING_DIRECTORY`.
- **Leave the key to this workflow.** Any other job that runs on the default branch with `CACHE` on, a scheduled [`scan-govulncheck.yml`](./43-scan-govulncheck.md) for instance, can save first, and its content then stays until `go.sum`, Go or the image changes. Pass it `CACHE: false`.
- **Give the tests a cache of their own when they compile something else.** The linter, the builds and the tests share one cache on the same image, and `-race` makes it about twice as large for jobs that read half of it. Name the tests' cache after one more file, here and in the job that runs them:

  ```yaml
  with:
    CACHE_DEPENDENCY_PATH: |
      go.sum
      go.mod
  ```
- **A key that already holds the wrong content is not replaced.** Delete it once with `gh cache delete <key>`, then run this workflow again.
- **Keep it away from what you publish.** Every job of the default branch can restore this cache. [`release-go.yml`](./58-release-go.md) never does.

### A module in a subdirectory

```yaml
jobs:
  test:
    uses: this-is-tobi/github-workflows/.github/workflows/test-go.yml@v0
    permissions:
      contents: read
    with:
      WORKING_DIRECTORY: services/api
```

### Non-blocking tests

The job succeeds even when tests fail. Useful while a suite is being introduced into an existing project with known failures.

```yaml
jobs:
  test:
    uses: this-is-tobi/github-workflows/.github/workflows/test-go.yml@v0
    permissions:
      contents: read
    with:
      FAIL_ON_ERROR: false
```
