# `release-app.yml`

Create releases using [`release-please`](https://github.com/googleapis/release-please), optionally tag major/minor versions, and support automerge of generated PRs.

> **References:** [googleapis/release-please-action](https://github.com/googleapis/release-please-action) · [googleapis/release-please](https://github.com/googleapis/release-please)

## Inputs

| Input                    | Type    | Description                                                                                                                                                                                      | Required | Default                          |
| ------------------------ | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------- | -------------------------------- |
| ENABLE_PRERELEASE        | boolean | Enable prerelease functionality                                                                                                                                                                  | No       | false                            |
| TAG_MAJOR_AND_MINOR      | boolean | Tag major and minor versions                                                                                                                                                                     | No       | false                            |
| TAG_MAJOR_AND_MINOR_AS_APP | boolean | Push those tags with the App credentials, or `GH_PAT`, instead of `GITHUB_TOKEN`. For a repository whose tag ruleset lets only that App move them: see [Protecting the tags](#protecting-the-tags) | No | false |
| AUTOMERGE_PRERELEASE     | boolean | Automatically merge the prerelease PR                                                                                                                                                            | No       | false                            |
| AUTOMERGE_RELEASE        | boolean | Automatically merge the release PR                                                                                                                                                               | No       | false                            |
| AUTOMERGE_METHOD         | string  | How the PR is merged when automerge is enabled: `auto` (queue until required checks pass, needs **Allow auto-merge** on the repo) or `admin` (merge now, bypassing branch protection)            | No       | auto                             |
| RELEASE_PR_AUTHOR        | string  | Optional hardening: only act on release pull requests opened by this login — see [Which pull requests are eligible](#which-pull-requests-are-eligible)                                            | No       | ""                               |
| PRERELEASE_BRANCH        | string  | Branch to create the prerelease on                                                                                                                                                               | No       | develop                          |
| RELEASE_BRANCH           | string  | Branch to create the release on                                                                                                                                                                  | No       | main                             |
| RELEASE_CONFIG_FILE      | string  | Release-please config file for release branch                                                                                                                                                    | No       | release-please-config.json       |
| RELEASE_MANIFEST_FILE    | string  | Release-please manifest file for release branch                                                                                                                                                  | No       | .release-please-manifest.json    |
| PRERELEASE_CONFIG_FILE   | string  | Release-please config file for prerelease branch                                                                                                                                                 | No       | release-please-config-rc.json    |
| PRERELEASE_MANIFEST_FILE | string  | Release-please manifest file for prerelease branch                                                                                                                                               | No       | .release-please-manifest-rc.json |
| RELEASE_ASSET_PATHS      | string  | Comma-separated list of local file paths to upload as release assets (e.g., `dist/app-linux-amd64,dist/app-darwin-amd64`)                                                                        | No       | -                                |
| RELEASE_ARTIFACT_NAMES   | string  | Artifact name or glob pattern matching one or more artifacts (uploaded by previous jobs via `actions/upload-artifact`) to download and attach to the release (e.g., `my-binaries` or `my-app-*`) | No       | -                                |
| PUBLISH_DRAFT_RELEASE    | boolean | Publish the GitHub Release once the assets have been attached. Enable together with `"draft": true` and `"force-tag-creation": true` in the release-please config to stay compatible with [immutable releases](#immutable-releases)                | No       | false                            |
| RUNS_ON                  | string  | Runner labels as JSON array (e.g., `'["ubuntu-26.04"]'` or `'["self-hosted", "linux"]'`)                                                                                                         | No       | ["ubuntu-26.04"]                 |

## Secrets

| Secret          | Description                                                                                                                                              | Required | Default |
| --------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- | ------- |
| APP_CLIENT_ID   | GitHub App **Client ID** (not the numeric App ID). With `APP_PRIVATE_KEY`, authenticates as a GitHub App — takes precedence over `GH_PAT`. See [Authentication](./05-authentication.md) | No       | -       |
| APP_PRIVATE_KEY | GitHub App private key (PEM). Required alongside `APP_CLIENT_ID`                                                                                          | No       | -       |
| GH_PAT          | GitHub Personal Access Token. Legacy alternative, still supported (see [Token setup](#token-setup))                                                       | No       | -       |

> Supplying App credentials makes the release pull request trigger `pull_request` workflows, so its CI actually runs — `GITHUB_TOKEN` cannot. It also makes the release **tag** and **GitHub Release** created by release-please fire `push: tags:` and `release:` triggers, which `GITHUB_TOKEN` never did. Check what your pipeline triggers on before switching. See [Loop safety](./05-authentication.md#loop-safety).

> `APP_CLIENT_ID` and `APP_PRIVATE_KEY` must be supplied **together**. Setting only one fails the job rather than falling back to `GH_PAT` or `GITHUB_TOKEN`.

> **Automerge is gated on the `AUTOMERGE_*` inputs, not on credentials.** Adding App credentials never enables merging by itself. If automerge is enabled and no credential is supplied, the job fails rather than silently skipping.

## Outputs

| Output          | Description                               |
| --------------- | ----------------------------------------- |
| release-created | Whether a release was created in this run |
| version         | Full semver value (e.g., `1.2.3`)         |
| major-tag       | Major version tag (e.g., `1`)             |
| minor-tag       | Minor version tag (e.g., `2`)             |
| patch-tag       | Patch version tag (e.g., `3`)             |
| tag-name        | The full tag that was created (e.g., `v1.2.3`) - for a downstream job that needs to name the release explicitly rather than reconstruct the tag prefix, such as [`attest-go.yml`](./33-attest-go.md)'s `TAG` input |
| releases-created | Whether any release was created - set in manifest (monorepo) mode too, where `release-created` above stays unset for a repository without a root package |
| paths-released  | JSON array of the package paths that had a release created (`[]` when nothing was released) - feed it to a matrix with `fromJSON` |
| release-outputs | The release-please outputs as one JSON object, for the per-path values (`<path>--tag_name`, `<path>--version`, ...): `fromJSON(needs.release.outputs.release-outputs)[format('{0}--tag_name', matrix.path)]`. The release notes and the pull request bodies are left out: GitHub drops a whole job output when any text in it is shaped like a secret, such as an example address with a password in it |

**Monorepo callers.** With a manifest config holding one package per directory and no root package, the six single-package outputs are unset - release-please names every output after the path it belongs to. Use `releases-created` as the gate, `paths-released` as the matrix, and `release-outputs` for each leg's tag and version:

```yaml
  binaries:
    needs: [release]
    if: ${{ needs.release.outputs.releases-created == 'true' }}
    strategy:
      matrix:
        path: ${{ fromJSON(needs.release.outputs.paths-released) }}
    steps:
    - env:
        TAG: ${{ fromJSON(needs.release.outputs.release-outputs)[format('{0}--tag_name', matrix.path)] }}
      run: gh release upload "$TAG" dist/*
```

## Permissions

| Scope         | Access | Description                                       |
| ------------- | ------ | ------------------------------------------------- |
| contents      | write  | Create tags/commits and update manifest files     |
| issues        | write  | Create or update issues opened by release tooling |
| pull-requests | write  | Create, update, and optionally merge release PRs  |

## Token setup

A credential is only required when `AUTOMERGE_PRERELEASE` or `AUTOMERGE_RELEASE` is enabled. Use either a **GitHub App** (preferred) or a **Personal Access Token**, stored as repository secrets in the repository that runs this workflow.

### GitHub App (recommended)

Set `APP_CLIENT_ID` and `APP_PRIVATE_KEY`. Beyond automerge this also makes the release pull request trigger `pull_request` workflows, which `GITHUB_TOKEN` cannot — see [Authentication](./05-authentication.md) for the full setup.

Required App repository permissions: **Contents: Read & Write**, **Pull requests: Read & Write**, **Issues: Read & Write**, **Metadata: Read**.

### Which pull requests are eligible

A head branch name is chosen by whoever opened the pull request — on a fork PR it is just a branch inside their own repository — so it identifies a pull request but authorizes nothing. Three filters decide what this workflow will amend or merge:

1. **Fork pull requests are rejected outright.** Without this, any GitHub user could open a PR from a branch named `release-please--branches--main` and have it merged into your release branch — under `AUTOMERGE_METHOD: admin`, past branch protection and every required check.
2. **The branch must match exactly**, either `release-please--branches--<base>` or `release-please--branches--<base>--components--<name>` — the only two shapes release-please produces. A prefix match alone also accepted `release-please--branches--main-anything`.
3. **The pull request author must match**, which closes the remaining case the fork check cannot: someone with push access crafting a release-please-shaped branch in your own repository.

All three are on by default and need no configuration. The author is **derived from whichever credential opened the pull request**:

| Credential | Author the workflow expects | Derived from |
| ---------- | --------------------------- | ------------ |
| GitHub App | `app/<app-slug>` | the token action's own `app-slug` output |
| `GITHUB_TOKEN` | `app/github-actions` | fixed — this is always the author |
| `GH_PAT` | *(check skipped)* | the author is the token owner, which cannot be derived |

> Note the `app/` prefix. That is how the API reports a bot author — **not** `github-actions[bot]`. Setting `RELEASE_PR_AUTHOR: github-actions[bot]` would match nothing and silently stop every merge.

Set `RELEASE_PR_AUTHOR` only to override the derivation — pin your PAT owner's login under `GH_PAT`, or pass `*` to disable the author check while keeping the fork and branch guards.

**Can an outsider forge the author?** No. `author.login` is set by GitHub from the identity that opened the pull request; it is not attacker-supplied. A fork's `GITHUB_TOKEN` is an installation token scoped to that fork, so it cannot open a pull request in your repository at all — and the fork check rejects cross-repository pull requests before the author is even examined. The two guards are independent, and the fork check fails closed: a pull request whose fork status cannot be determined is refused rather than allowed.

**What remains.** Someone who *already has push access* could add a workflow that has your own `github-actions` bot open a pull request on a release-please-shaped branch. That passes all three filters. `RELEASE_PR_AUTHOR` does not help — they would match it. This is the trust boundary of push access rather than something the workflow can close: anyone who can push a workflow can already run arbitrary code in CI. If that matters for your repository, require review on `.github/workflows/**` via CODEOWNERS, and prefer `AUTOMERGE_METHOD: auto` so branch protection still applies.

### How the merge happens

The automerge step uses `gh pr merge --rebase`, with the method chosen by `AUTOMERGE_METHOD`:

- `auto` (default) queues the PR and lets GitHub merge it once all required status checks pass. This requires **Settings > General > Allow auto-merge** to be enabled on the repository.
- `admin` force-merges immediately, bypassing branch protection and required status checks.

There is **no automatic fallback between them**. If `auto` is selected and auto-merge is not enabled on the repository, the job fails with a message naming the setting to enable. This is deliberate: falling back to `--admin` would merge past the very checks App authentication makes run.

The step merges **every** open release-please pull request targeting the current branch, so monorepos using `separate-pull-requests` (one pull request per component) are handled — not just the first one found.

### Fine-grained PAT

Create a [fine-grained personal access token](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens#creating-a-fine-grained-personal-access-token) scoped to the **current repository** with the following permissions:

| Permission    | Access       | Reason                                            |
| ------------- | ------------ | ------------------------------------------------- |
| Contents      | Read & Write | Push commits (manifest sync, rebase branch)       |
| Pull requests | Read & Write | Enable auto-merge on release PRs                  |

> With `AUTOMERGE_METHOD: admin` the PAT owner must be a **repository admin** for the force-merge to succeed.

### Classic PAT

Alternatively, create a [classic token](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens#creating-a-personal-access-token-classic) with the **`repo`** scope.

### Where to store it

Add the credential as **repository secrets** (`APP_CLIENT_ID` + `APP_PRIVATE_KEY`, or `GH_PAT`):  
**Settings > Secrets and variables > Actions > New repository secret**

If both are set, the App takes precedence — useful for verifying the switch before removing the PAT.

## Notes

- Set `ENABLE_PRERELEASE: false` to disable all prerelease functionality and work only with release branches.
- Config and manifest files are configurable via inputs, with sensible defaults for both release and prerelease workflows.
- On `RELEASE_BRANCH` (default `main`), uses the files specified by `RELEASE_CONFIG_FILE` and `RELEASE_MANIFEST_FILE`.
- On `PRERELEASE_BRANCH` (default `develop`), uses the files specified by `PRERELEASE_CONFIG_FILE` and `PRERELEASE_MANIFEST_FILE` (only when `ENABLE_PRERELEASE: true`).
- If `TAG_MAJOR_AND_MINOR: true`, tags `v<major>` and `v<major>.<minor>` after a release is created. Both move in one push, and neither is ever deleted first: whoever follows `v1` gets the last release or the new one, never nothing.
- If `AUTOMERGE_*` is enabled and a PAT is provided, attempts to automerge the release PR.
- **Asserts** that `PRERELEASE_BRANCH` holds everything published on `RELEASE_BRANCH`, before any version is computed — see [Prerelease sync assertion](#prerelease-sync-assertion). The rebase itself belongs to [`sync-prerelease-branch.yml`](./57-sync-prerelease-branch.md).
- **Asserts** that release-please's starting point on `PRERELEASE_BRANCH` is in the branch — see [Release anchor assertion](#release-anchor-assertion).
- **Does not run release-please** when `PRERELEASE_BRANCH` is identical to `RELEASE_BRANCH` — see [Prerelease branch identical to the release branch](#prerelease-branch-identical-to-the-release-branch).
- **Asserts** that a merged release pull request becomes a tag and a release, and refuses to start while an abandoned one can prevent that — see [Release assertions](#release-assertions). Nothing to configure.
- `RELEASE_ASSET_PATHS` uploads files that are already present on the runner filesystem. `RELEASE_ARTIFACT_NAMES` accepts a name or glob pattern — the matching artifacts are downloaded via `actions/download-artifact` before being attached to the release; both inputs can be used together.
- `PUBLISH_DRAFT_RELEASE: true` publishes the release after the assets have been attached. It is a no-op when the release is not a draft, so the step is safe to re-run. See [immutable releases](#immutable-releases).

## Prerelease sync assertion

On a `PRERELEASE_BRANCH` run (and only with `ENABLE_PRERELEASE: true`), the workflow checks **before computing any version** that the prerelease branch holds everything the release branch published. Nothing to configure: both branch names are already inputs.

This is the invariant every version computed here depends on: *the prerelease branch is the release branch plus only the unreleased work*. When it holds, release-please and any chart bump start from the released state. When it does not, they start from wherever the branch was frozen, and emit versions **below** the ones already published — silently.

What keeps the invariant true is a job the **caller** schedules ([`sync-prerelease-branch.yml`](./57-sync-prerelease-branch.md)), and no workflow can verify it was wired up. The assertion therefore catches every way it can break: job missing, incomplete `needs:`, a failed sync, a force-push, or a pipeline shape nobody anticipated.

On failure the run stops with the number of missing commits and what to do. Two possible causes:

- **The sync job is missing, or its `needs:` does not cover the whole pipeline.** This is the case to fix.
- **A release pipeline is still running on the release branch.** The default `concurrency` group is keyed on the branch, so a prerelease run can start during a release: re-running once it completes is enough.

> The assertion uses a GitHub API `compare` call rather than `git merge-base --is-ancestor`: ancestry needs real history, and `actions/checkout` leaves the clone shallow — the git form would have to unshallow the repository on every prerelease run.

> A repository that has not created `RELEASE_BRANCH` yet has nothing to compare against: the assertion does nothing rather than blocking its first prereleases.

## Release anchor assertion

On the prerelease branch, release-please starts from the release named after the version in the prerelease manifest, found by its tag, and reads the branch history down to that tag's commit. After a rebase (typically a hotfix on the release branch, then [`sync-prerelease-branch.yml`](./57-sync-prerelease-branch.md)), the commits are replayed under new SHAs: the tag still points to the old commit, which is no longer in the branch. release-please never finds its stop, reads the 500 most recent commits and proposes a wrong version — a major bump from an old breaking commit, `4.0.0-rc.4` instead of `3.5.0-rc.5` — with a changelog repeating everything already released. It says nothing before the pull request exists.

Before release-please, the workflow therefore checks that **one of two** is in the history of the branch:

- the tag of the version in the prerelease manifest;
- the `last-release-sha` commit of `PRERELEASE_CONFIG_FILE`, which [`sync-prerelease-branch.yml`](./57-sync-prerelease-branch.md#release-anchor-after-a-rebase) sets after each rebase.

Otherwise the run fails, naming the tag and the config file. There are two ways out: check that the caller's `sync-prerelease-branch` job receives the same `PRERELEASE_CONFIG_FILE` and `PRERELEASE_MANIFEST_FILE` as this workflow and that it ran since the rebase, or set `last-release-sha` by hand to the replayed release commit. Never merge the release pull request a run without this assertion would have opened, and do not move the tag: registries and mirrors build versions from tags.

Nothing to configure — `PRERELEASE_CONFIG_FILE` and `PRERELEASE_MANIFEST_FILE` are already inputs. The assertion does nothing when:

- the prerelease manifest does not exist yet;
- the manifest tracks several packages (`last-release-sha` is one commit for the whole repository): a warning says so, because the problem remains for them;
- no tag matches its version, or several are candidates (lockstep chart and application versions): a warning, release-please then has its own lookup;
- the branch is identical to the release branch (see below).

The commit is checked through the API (`compare`), for the same reason as the synchronisation: the clone is shallow. The tag is `v<version>` or `<version>`, else the one tag ending in the version (a component prefix), as in the sync job. When the API does not answer (5xx, rate limit), the run fails with a distinct message instead of blaming the rebase: re-run it.

## Prerelease branch identical to the release branch

When `PRERELEASE_BRANCH` is identical to `RELEASE_BRANCH`, it holds no work of its own: there is no prerelease to cut, and the release-please step is skipped (its outputs are empty, so "no release created").

That is the state right after a synchronisation that had no anchor commit to add (see [the anchor](#release-anchor-assertion)). With an App token, the sync job's push starts a CD run on the branch; without this rule, release-please counts as unreleased on the prerelease line every commit that reached the release branch directly (a hotfix, a hand-carried fix) and opens a `chore(develop): release X.Y.Z-rc` pull request for code that is already out — one nobody should merge, which turns stale and conflicting at the next stable release. As soon as the prerelease branch gets its first commit of its own, the computation resumes normally. The automerge step is skipped as well: it would queue a stale release pull request this run did not refresh.

## Release assertions

Two checks bracket release-please, both unconditional and neither needing configuration. They exist because release-please can push a release commit to the branch and then fail to tag it, and because nothing else in a release pipeline notices.

### Before: no abandoned release pull request

release-please keeps one branch per target — `release-please--branches--<branch>`, plus a `--components--<name>` suffix per package in a monorepo — and reuses it for every release pull request it opens. A pull request **closed on one of those branches while still carrying an `autorelease:` label** stays in release-please's bookkeeping as *the* release pull request for that branch. The next run pushes the new release commit, opens a new pull request, then tries to move the closed one back to open — which GitHub refuses, because the new pull request already occupies that head/base pair:

```
updated code for <new>, but update requested for <closed>
state cannot be changed. There is already an open pull request from
release-please--branches--main to main.
```

Where release-please exits is the damage: **after** pushing the release commit, **before** labelling the pull request it just opened. `autorelease: pending` is the queue the release phase reads, so an unlabelled release pull request is invisible to it — merge it and nothing tags it.

The assertion fails the run and names the pull request to clean up. Remove every `autorelease:` label from it; the fix is one label removal, and nothing else about the closed pull request matters.

> This is [googleapis/release-please#2566](https://github.com/googleapis/release-please/issues/2566). The `autorelease: snooze` label that produces the state is undocumented, and the crash lands before any tag is written.

> A closed release pull request carrying **no** `autorelease:` label is release-please's own start-fresh state and passes: it opens a new pull request and never looks at the old one again.

### After: a merged release pull request was released

The invariant the whole workflow exists to uphold: when a release pull request merges, the version it wrote becomes a tag and a release.

Nothing else asserts it. release-please reports `release-created` false for an ordinary commit and for a release commit it failed to tag **alike**, and downstream jobs gated on that output read the two the same way — they skip. The binaries, the image, the chart and their attestations are then quietly not published, while the changelog and the manifest on the branch say the version shipped.

It also leaves the *next* release unable to compute. release-please looks for the tag the manifest names; with no floor to measure from it walks the branch to its first commit and proposes **a changelog covering the entire history**. That symptom usually surfaces days later, on an unrelated run, and reads as a different bug entirely.

Recovery is the [upstream procedure](https://github.com/googleapis/release-please/blob/main/docs/troubleshooting.md): add `autorelease: pending` back to the merged release pull request and re-run the workflow. release-please then tags it, relabels it `autorelease: tagged`, and the downstream jobs run.

> Keyed on the commit being built, not on "is any merged pull request still labelled pending": the label is exactly what goes missing in the failure above, and a concurrent run's merge would make a label scan flap. A release pull request whose merge commit **is** this run's commit is unambiguous under rebase, squash and merge-commit alike.

> A run on a release commit that an earlier run already released - a re-run, or a manual dispatch of the caller's CD on that commit - passes: release-please finds the release in place and creates nothing, and the merged release pull request carries `autorelease: tagged`, which is only ever set once the release exists. A pull request left `pending` or unlabelled still fails.
>
> One case of it fails too: a re-run while that release is still a draft. Every job gated on `release-created` skips then, and the run would be green over a release nobody can see. The error names the draft and the ways on. A manual dispatch passes, since that is how a caller finishes a draft.

> Runs under `!cancelled()`, so it also reports on a run where release-please crashed and set no outputs at all — the most likely way to get here, and where a raw API validation error is otherwise the only clue.

## Configuration

Release-please requires a config file and a manifest file in the repository root. The manifest tracks the current version and is updated automatically on each release.

### Release config (`release-please-config.json`)

Minimal config for a single-package repository using the `node` release type (adjusts `package.json` version). See the [release-please docs](https://github.com/googleapis/release-please/blob/main/docs/manifest-releaser.md) for all available options and release types.

```json
{
  "$schema": "https://raw.githubusercontent.com/googleapis/release-please/main/schemas/config.json",
  "packages": {
    ".": {
      "release-type": "node",
      "initial-version": "0.0.1",
      "include-component-in-tag": false,
      "versioning": "prerelease",
      "prerelease": false,
      "prerelease-type": "",
      "extra-files": []
    }
  }
}
```

### Release manifest (`.release-please-manifest.json`)

Tracks the current version for each package path. Release-please updates this file automatically — set the initial version to your current release.

```json
{
  ".": "0.0.1"
}
```

### Prerelease config (`release-please-config-rc.json`)

Used when `ENABLE_PRERELEASE: true`. Identical structure to the release config but adds `prerelease-type` to control the prerelease identifier appended to the version.

```json
{
  "$schema": "https://raw.githubusercontent.com/googleapis/release-please/main/schemas/config.json",
  "release-type": "node",
  "prerelease-type": "rc",
  "packages": {
    ".": {
      "release-type": "node",
      "initial-version": "0.0.1",
      "include-component-in-tag": false,
      "versioning": "prerelease",
      "prerelease": true,
      "prerelease-type": "rc",
      "extra-files": []
    }
  }
}
```

### Prerelease manifest (`.release-please-manifest-rc.json`)

```json
{
  ".": "0.0.1"
}
```

## Immutable releases

[Immutable releases](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases) freeze a GitHub Release the moment it is published: assets can no longer be added, changed or removed, and the associated tag can no longer be moved or deleted. The only ordering GitHub supports is therefore **create as a draft → attach the assets → publish**.

This only matters if you attach assets, through `RELEASE_ASSET_PATHS` or `RELEASE_ARTIFACT_NAMES`. Without assets the workflow is already compatible and there is nothing to change.

Three changes are needed, two of them in your own release-please config:

```jsonc
{
  "packages": {
    ".": {
      // Create the release as a draft, so assets can still be attached to it.
      "draft": true,
      // GitHub does not create the git tag until a draft is published, and
      // release-please needs the tag to resolve the previous release.
      "force-tag-creation": true
    }
  }
}
```

```yaml
jobs:
  release:
    uses: this-is-tobi/github-workflows/.github/workflows/release-app.yml@v0
    permissions:
      contents: write
      issues: write
      pull-requests: write
    with:
      RELEASE_ARTIFACT_NAMES: my-app-binaries
      PUBLISH_DRAFT_RELEASE: true
```

Worth knowing:

- **`PUBLISH_DRAFT_RELEASE` is an explicit opt-in.** release-please's `draft` option is also the documented way to hold a release back for manual publication, so this workflow never publishes a draft unless asked to.
- **Leave it off when a later job attaches assets.** It publishes at the end of this job, before a `needs:` job such as [`release-go.yml`](./58-release-go.md#immutable-releases) or [`attest-go.yml`](./33-attest-go.md#immutable-releases) runs; the last of them publishes instead.
- **The step is idempotent.** An already-published release is left untouched, so the step is safe to re-run.
- **`release:` events fire later.** A draft fires nothing; `release: published`/`released` comes from the publish step, once the assets are attached. Check the triggers of any workflow that reacts to your releases.
- **If release-please itself fails between two releases, its next attempt creates the first ones again.** GitHub accepts several drafts for one tag, where a published release would be recognised. Delete the empty duplicate before going on.
- **A mid-run failure leaves a draft**, which you can publish with `gh release edit <tag> --draft=false` or by re-running the failed jobs. That is exactly what this setup buys you: without it, on a repository with immutable releases, a failed asset upload leaves a published, incomplete release that is **unrecoverable** — the tag name stays burned even after deleting the release.
- **The floating `v<major>`/`v<major>.<minor>` tags from `TAG_MAJOR_AND_MINOR` are unaffected.** Immutability locks only tags carrying a published release, and release-please only ever creates releases on `v<major>.<minor>.<patch>`.

> [!NOTE]
> [`release-helm.yml`](./51-release-helm.md) with `CREATE_GITHUB_RELEASE: true` is compatible too, and needs no draft configuration: chart-releaser goes through the same draft → attach → publish ordering on its own. Turn on its `SKIP_EXISTING` — see its [Immutable releases](./51-release-helm.md#immutable-releases) section.

## Protecting the tags

A tag decides what its users run, and by default every credential with `contents: write` can move one - the `GITHUB_TOKEN` of any job that was granted it included. A [tag ruleset](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets) that restricts creations, updates and deletions, with the release App as its only bypass, leaves that to this workflow.

release-please creates the release tag with the App's token, so it passes such a ruleset as it is. The `v<major>` and `v<major>.<minor>` tags are pushed with `GITHUB_TOKEN`, which cannot be a bypass, so they need `TAG_MAJOR_AND_MINOR_AS_APP: true`:

```yaml
jobs:
  release:
    uses: this-is-tobi/github-workflows/.github/workflows/release-app.yml@v0
    permissions:
      contents: write
      issues: write
      pull-requests: write
    with:
      TAG_MAJOR_AND_MINOR: true
      TAG_MAJOR_AND_MINOR_AS_APP: true
    secrets:
      APP_CLIENT_ID: ${{ secrets.APP_CLIENT_ID }}
      APP_PRIVATE_KEY: ${{ secrets.APP_PRIVATE_KEY }}
```

- **It is an opt-in because those pushes then trigger workflows.** Under `GITHUB_TOKEN` they start nothing; under the App, a workflow on `push: tags: ["v*"]` runs for `v1` and `v1.2` as well as for `v1.2.3`.
- **Without the App credentials or `GH_PAT` it fails before releasing anything**, rather than after, with a release out and the tags still on the one before.
- **Turn the ruleset on after the input**, or the first release in between cannot move its tags.

## Examples

The examples cover the main release scenarios: a full setup with prerelease support, a release-only flow, and a build that attaches compiled binaries to the GitHub Release.

> They use GitHub App credentials, the recommended mode. To use a personal access token instead, replace the two `APP_*` lines with <span v-pre>`GH_PAT: ${{ secrets.GH_PAT }}`</span> — nothing else changes. Both can be passed together during a migration; the App wins. See [Authentication](./05-authentication.md) for end-to-end setup of either.

### Simple example

Full two-branch setup with `develop` for prereleases and `main` for stable releases. `AUTOMERGE_*: true` requires a PAT with sufficient permissions to bypass branch protection rules. Keeping `develop` rebased onto `main` after each stable release is [`sync-prerelease-branch.yml`](./57-sync-prerelease-branch.md)'s job.

```yaml
jobs:
  release:
    uses: this-is-tobi/github-workflows/.github/workflows/release-app.yml@v0
    permissions:
      contents: write
      issues: write
      pull-requests: write
    with:
      ENABLE_PRERELEASE: true
      TAG_MAJOR_AND_MINOR: true
      AUTOMERGE_PRERELEASE: true
      AUTOMERGE_RELEASE: true
      # Optional: customize config and manifest files
      RELEASE_CONFIG_FILE: custom-release-config.json
      PRERELEASE_CONFIG_FILE: custom-prerelease-config.json
    secrets:
      APP_CLIENT_ID: ${{ secrets.APP_CLIENT_ID }}
      APP_PRIVATE_KEY: ${{ secrets.APP_PRIVATE_KEY }}
```

### Release-only workflow

Single-branch workflow targeting only `main`. No prerelease config files are required. `TAG_MAJOR_AND_MINOR: true` adds convenience aliases (`v1`, `v1.2`) to each stable release tag.

```yaml
jobs:
  release:
    uses: this-is-tobi/github-workflows/.github/workflows/release-app.yml@v0
    permissions:
      contents: write
      issues: write
      pull-requests: write
    with:
      ENABLE_PRERELEASE: false
      TAG_MAJOR_AND_MINOR: true
      AUTOMERGE_RELEASE: true
    secrets:
      APP_CLIENT_ID: ${{ secrets.APP_CLIENT_ID }}
      APP_PRIVATE_KEY: ${{ secrets.APP_PRIVATE_KEY }}
```

### Attach build artifacts to the release

Two options are available depending on where the artifacts live.

**Option 1 — files on the runner filesystem** (`RELEASE_ASSET_PATHS`): use this when the files are produced in the same job (or already present on the runner).

```yaml
jobs:
  release:
    uses: this-is-tobi/github-workflows/.github/workflows/release-app.yml@v0
    permissions:
      contents: write
      issues: write
      pull-requests: write
    with:
      ENABLE_PRERELEASE: false
      RELEASE_ASSET_PATHS: "dist/my-app-linux-amd64,dist/my-app-darwin-amd64"
    secrets:
      APP_CLIENT_ID: ${{ secrets.APP_CLIENT_ID }}
      APP_PRIVATE_KEY: ${{ secrets.APP_PRIVATE_KEY }}
```

**Option 2 — artifacts from a previous job** (`RELEASE_ARTIFACT_NAMES`): accepts a name or glob pattern — matching artifacts uploaded via `actions/upload-artifact` in the same run are downloaded automatically before being attached to the release.

```yaml
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v6
    - name: Build
      run: make build
    - uses: actions/upload-artifact@v7
      with:
        name: my-app-binaries
        path: dist/

  release:
    needs: build
    uses: this-is-tobi/github-workflows/.github/workflows/release-app.yml@v0
    permissions:
      contents: write
      issues: write
      pull-requests: write
    with:
      ENABLE_PRERELEASE: false
      RELEASE_ARTIFACT_NAMES: "my-app-binaries"  # or a glob like "my-app-*"
    secrets:
      APP_CLIENT_ID: ${{ secrets.APP_CLIENT_ID }}
      APP_PRIVATE_KEY: ${{ secrets.APP_PRIVATE_KEY }}
```

Both inputs can be combined when some files are local and others come from previous jobs.
