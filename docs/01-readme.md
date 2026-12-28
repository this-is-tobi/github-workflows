# Github workflows 🤖

This repository serves as a centralized location for reusable GitHub workflows. By defining shared workflows here, we streamline the process of maintaining consistency and quality across all repositories.

This repository contains reusable GitHub workflows intended to be referenced from other repositories via the `uses: owner/repo/.github/workflows/<file>@<ref>` mechanism.

## How to reference these workflows

In your repository, use a `uses:` reference under `jobs` to call a reusable workflow. 

__Example:__

```yaml
jobs:
  example:
    permissions:
      contents: read
      issues: write
      pull-requests: write
    uses: this-is-tobi/github-workflows/.github/workflows/scan-sonarqube.yml@v0
    with:
      SONAR_URL: "https://sonarqube.example.com"
    secrets:
      SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
      SONAR_PROJECT_KEY: ${{ secrets.SONAR_PROJECT_KEY }}
```

## Using Reusable Workflows from Private Repositories

You can use reusable workflows from a private repository, but there are important requirements and limitations:

- **Repository Access:** Both the caller and the reusable workflow repository must be internal to the same user / organization.
- **Reference Format:** Always reference the reusable workflow using the full path: `owner/repo/.github/workflows/workflow.yml@ref`.

For more details, see: 
- [GitHub Docs – Reusing workflows](https://docs.github.com/en/actions/how-tos/reuse-automations/reuse-workflows)
- [GitHub Docs – Share across private repositories](https://docs.github.com/en/actions/how-tos/reuse-automations/share-across-private-repositories)
- [GitHub Docs – Share with your organization](https://docs.github.com/en/actions/how-tos/reuse-automations/share-with-your-organization)

## Available workflows

**Lint**

- [Validate commit messages follow Conventional Commits (`lint-commits.yml`)](../.github/workflows/lint-commits.yml)
- [Lint Helm charts structure and validate documentation (`lint-helm.yml`)](../.github/workflows/lint-helm.yml)
- [Validate Helm chart values against a JSON schema (`lint-helm-schema.yml`)](../.github/workflows/lint-helm-schema.yml)
- [Lint JavaScript, JSON, Markdown and YAML files using ESLint (`lint-js.yml`)](../.github/workflows/lint-js.yml)
- [Lint dependency hygiene with knip and publint (`lint-deps.yml`)](../.github/workflows/lint-deps.yml)
- [Lint YAML files using yamllint (`lint-yaml.yml`)](../.github/workflows/lint-yaml.yml)
- [Lint a Go module with gofmt, go vet and golangci-lint (`lint-go.yml`)](../.github/workflows/lint-go.yml)
- [Lint Protocol Buffers with buf, including breaking-change detection (`lint-proto.yml`)](../.github/workflows/lint-proto.yml)
- [Lint GitHub Actions workflows with actionlint (`lint-actions.yml`)](../.github/workflows/lint-actions.yml)

**Test**

- [Test Helm charts installation with chart-testing (`test-helm.yml`)](../.github/workflows/test-helm.yml)
- [Test JavaScript/Typescript codebase using Vitest (`test-vitest.yml`)](../.github/workflows/test-vitest.yml)
- [Test Kubernetes deployments in an ephemeral Kind cluster (`test-kube-deployment.yml`)](../.github/workflows/test-kube-deployment.yml)
- [Run end-to-end Playwright tests across a browser matrix (`test-playwright.yml`)](../.github/workflows/test-playwright.yml)
- [Run a command inside a built Docker image (`test-docker.yml`)](../.github/workflows/test-docker.yml)
- [Test a Go module across operating systems and build tags (`test-go.yml`)](../.github/workflows/test-go.yml)

**Build**

- [Build docker images and optionally push it to a registry (`build-docker.yml`)](../.github/workflows/build-docker.yml)
- [Compile a Go project across its release matrix with GoReleaser (`build-go.yml`)](../.github/workflows/build-go.yml)
- [Build a tar archive and push it as an OCI artifact (`build-oci-artifact.yml`)](../.github/workflows/build-oci-artifact.yml)
- [Generate and attach security attestations to a Docker image (`attest-docker.yml`)](../.github/workflows/attest-docker.yml)
- [Sign and attest published Helm charts (`attest-helm.yml`)](../.github/workflows/attest-helm.yml)
- [Generate and attach security attestations to a Go release (`attest-go.yml`)](../.github/workflows/attest-go.yml)

**Scan**

- [Run SonarQube analysis and quality gate check (`scan-sonarqube.yml`)](../.github/workflows/scan-sonarqube.yml)
- [Run Trivy vulnerability scans on images and config (`scan-trivy.yml`)](../.github/workflows/scan-trivy.yml)
- [Scan git history for leaked secrets using gitleaks (`scan-gitleaks.yml`)](../.github/workflows/scan-gitleaks.yml)
- [Scan a Go module for known vulnerabilities using govulncheck (`scan-govulncheck.yml`)](../.github/workflows/scan-govulncheck.yml)
- [Audit supply-chain security practices using OpenSSF Scorecard (`scan-scorecard.yml`)](../.github/workflows/scan-scorecard.yml)
- [Audit GitHub Actions workflows for security issues using zizmor (`scan-zizmor.yml`)](../.github/workflows/scan-zizmor.yml)

**Release**

- [Release Apps using release-please and optional automerge (`release-app.yml`)](../.github/workflows/release-app.yml)
- [Release Helm charts using chart-releaser (`release-helm.yml`)](../.github/workflows/release-helm.yml)
- [Release a monorepo Helm chart to an OCI registry (`release-helm-local.yml`)](../.github/workflows/release-helm-local.yml)
- [Bump a Helm chart hosted in this repository (`update-helm-chart.yml`)](../.github/workflows/update-helm-chart.yml)
- [Trigger a Helm chart bump in a separate repository (`dispatch-helm-chart.yml`)](../.github/workflows/dispatch-helm-chart.yml)
- [Resynchronise the prerelease branch onto the release branch after a release (`sync-prerelease-branch.yml`)](../.github/workflows/sync-prerelease-branch.yml)
- [Publish packages to any NPM-compatible registry (`release-npm.yml`)](../.github/workflows/release-npm.yml)
- [Publish a Go project with GoReleaser (`release-go.yml`)](../.github/workflows/release-go.yml)

**Deploy**

- [Post preview links and optionally redeploy an ArgoCD preview app (`argocd-preview.yml`)](../.github/workflows/argocd-preview.yml)
- [Post or update a PR comment with preview environment URLs (`preview-comment.yml`)](../.github/workflows/preview-comment.yml)

**Utility**

- [Aggregate every job result into the one status check a ruleset requires (`check-jobs.yml`)](../.github/workflows/check-jobs.yml)
- [Classify a pull request's changed files into what each gate reads (`classify-changes.yml`)](../.github/workflows/classify-changes.yml)
- [Delete GitHub action caches belonging to a pull request or branch (`clean-cache.yml`)](../.github/workflows/clean-cache.yml)
- [Delete GHCR container images by tag, and collect orphaned ones (`clean-images.yml`)](../.github/workflows/clean-images.yml)
- [Add labels to PRs using a labeler configuration file (`label-pr.yml`)](../.github/workflows/label-pr.yml)
- [Keep an issue open while a scheduled workflow fails (`report-failure.yml`)](../.github/workflows/report-failure.yml)
