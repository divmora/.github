# Organization Agent Guidelines for DIVMORA Technologies

Welcome to the **DIVMORA Technologies** organization-level agent guidelines. These instructions apply to all AI coding agents (Antigravity, Cursor, GitHub Copilot, Claude Code, etc.) and developers working on or scaffolding repositories within the `divmora` GitHub organization.

---

## 1. Core Engineering Standards

### Conventional Commits & Versioning
All commits and Pull Request titles **MUST** strictly follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:
- `feat:` for new features (bumps minor version in Release Please).
- `fix:` for bug fixes (bumps patch version).
- `docs:` for documentation updates.
- `refactor:` for refactoring without behavior changes.
- `test:` for test additions or updates.
- `chore:` for dependencies, tooling, or internal configuration.
- `feat!:` or `fix!:` (or `BREAKING CHANGE:` in commit footer) for breaking changes (bumps major version).

### Documentation & Examples Synchronization
- **Keep docs in sync:** When modifying code, tool schemas, CLI flags, or APIs, always update corresponding documentation in `docs/`, `README.md`, and `examples/`. Outdated documentation is treated as a bug.
- **Single Source of Truth Versioning:** For Go projects, maintain the version constant in source code as `0.0.0-dev` (e.g. `internal/config/config.go`) and let CI/CD inject the actual release version at build time via `-ldflags`.

### Living Product Roadmap Management
`ROADMAP.md` is the central living document tracking future capabilities, optimizations, and technical debt:
- **Adding Items**: Whenever you or the user identify a capability, optimization, or edge-case improvement for future work, add it to `ROADMAP.md` under the appropriate category.
- **Deduplication with GitHub Issues**: If an active GitHub Issue already exists or is explicitly created for a feature, bug fix, or task, **do not duplicate it in `ROADMAP.md`**. GitHub Issues track active, assigned, or triaged tasks, while `ROADMAP.md` captures high-level, unassigned architectural vision and backlog capabilities.
- **Removing Items**: Once a feature is fully implemented, verified with tests, and committed, **remove it from `ROADMAP.md`** immediately to keep the roadmap focused on active upcoming tasks.

---

## 2. Licensing Policy (Apache 2.0, BSL 1.1 & ELv2)

DIVMORA operates a three-tier licensing model:
1. **Tier 1: Permissive Open Source (Apache License 2.0)**: For developer utilities, relays/proxies (e.g. `cloudflare-smtp-relay`), client SDKs, CLIs, integrations, and GitHub Actions. Free for use in any environment without requiring a commercial license.
   - Badge: `[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)`
2. **Tier 2: Source-Available (Business Source License 1.1)**: Applied to core enterprise platforms, governance bots, security scanning engines, and proprietary cloud orchestrators:
   - Badge: `[![License: BSL 1.1](https://img.shields.io/badge/License-BSL_1.1-blue.svg)](https://github.com/divmora/.github/blob/main/LICENSING.md)`
   - Parameters:
     - `Licensor`: DIVMORA Technologies
     - `Licensed Work`: `<Project Name>`
     - `Additional Use Grant`: Free for non-production use (development, staging, QA, CI/CD, evaluation, proof-of-concept). Production deployments and commercial services require an enterprise commercial license (EULA) from DIVMORA Technologies (`licensing@divmora.com`).
     - `Change Date`: Three (3) years from the release date of the specific version.
     - `Change License`: Apache License, Version 2.0.
3. **Tier 3: Free core + license keys (Elastic License 2.0)**: For products sold by feature (e.g. `code-review-console`): the free core is free in every environment, production included, and paid features need a Divmora license key ([license-go](https://github.com/divmora/license-go)) in every environment, development and CI/CD included. Do not combine BSL with a separate proprietary license for paid code.
   - Badge: `[![License: ELv2](https://img.shields.io/badge/License-Elastic_2.0-blue.svg)](LICENSE)`
   - `LICENSE`: copy `license-templates/ELASTIC-LICENSE-2.0.txt` from this repo **unchanged**; put the copyright line in the README.
- **Reference:** See [LICENSING.md](https://github.com/divmora/.github/blob/main/LICENSING.md) for the authoritative license template and policy.

### Contributor License Agreements (CLA)

Every **public** repository enforces a CLA on pull requests. The tool depends on the license tier:

| Tier | CLA document | Tool | Status check |
|:---|:---|:---|:---|
| **Tier 1: Apache 2.0** | [`CLA-APACHE.md`](CLA-APACHE.md) (linked from a gist) | [cla-assistant.io](https://cla-assistant.io), linked per repository | `license/cla` |
| **Tier 2: BSL 1.1** | [`CLA-BSL.md`](CLA-BSL.md) (org-wide; one signature covers every BSL repo) | Repo-based: `cla-bsl.yml` reusable workflow, signatures in `divmora/cla-signatures` | `cla / CLA check` |
| **Tier 3: ELv2**, or any repo with its own CLA | The repository's own `CLA.md` (e.g. `code-review-console`) | Repo-based: `cla-bsl.yml` with `cla-document:`; signatures kept separately under `signatures/repos/<repo>/` | `cla / CLA check` |

**Repo-based CLA (Tier 2 & 3): the required check is MANDATORY.** A repo that uses the repo-based CLA must have all of the following, or it is not compliant:
1. `.github/workflows/cla.yml`, copied from [`workflow-templates/cla-bsl.yml`](workflow-templates/cla-bsl.yml). For a repo-specific CLA, add `with: cla-document: https://github.com/divmora/<repo>/blob/main/CLA.md`. The CLA must keep the signing phrase `I have read the CLA Document and I hereby sign the CLA`.
2. The repo added to the `CLA_PAT` org secret's repository access.
3. A branch ruleset named **`CLA required`** on the default branch:
   - required status check `cla / CLA check` from GitHub Actions (`integration_id` 15368)
   - bypass for the **Repository admin** role (`actor_id` 5, `RepositoryRole`), mode `always`. This is needed because release-please opens PRs with `GITHUB_TOKEN`, which triggers no workflows, so admins must merge release PRs (and push directly to `main`) via the bypass.

   See the standardizer skill (section 11) for the exact `gh api` command. Do not add the check to the `Default` ruleset; keep it separate.

Rules:
- Callers must use `pull_request_target` and `issue_comment` and must never check out PR code.
- Dependabot PRs are skipped automatically (the skip counts as a pass). Every other contributor, DIVMORA staff included, signs once.
- A material change to a repo-specific CLA means bumping its `signatures-path` to the next version (`v2.json`) so contributors sign again.
- **Private repositories** do not use a CLA. Outside contributors (contractors) sign a contractor agreement with IP assignment before they get access.

---

## 3. Standard Repository Structure Checklist

When creating or standardizing a repository in the `divmora` organization, ensure the following files and configurations exist:

### Essential Files
- [ ] **`LICENSE`**: Apache 2.0, the parameterized BSL 1.1 file, or the unchanged ELv2 text, per the tier (see section 2).
- [ ] **`README.md`**: Comprehensive overview, feature list, configuration parameters, IAM policies (if cloud-related), and License summary.
- [ ] **`AGENTS.md`**: Project-specific architecture, dry-run safety guarantees, and domain logic notes.
- [ ] **`ROADMAP.md`**: Living product roadmap tracking future capabilities, optimizations, and technical debt (pruned upon completion).
- [ ] **`CONTRIBUTING.md`**: Local developer prerequisites, make targets, and PR workflow.
- [ ] **`SECURITY.md`**: Vulnerability disclosure instructions pointing to `security@divmora.com`.
- [ ] **`Makefile`**: Standard build targets (`build`, `test`, `fmt`, `lint`, `clean`).
- [ ] **`.gitignore`**: Standard ignore rules for the language runtime (Go, TypeScript, Python, Rust, etc.).
- [ ] **`.dockerignore`**: Docker build context exclusions (mandatory for containerized repositories).

### Release & CI/CD Automation
- [ ] **`.release-please-config.json`**: Package configuration for Google Release Please.
- [ ] **`.release-please-manifest.json`**: Baseline version tracker (initialized at `"0.1.0"`).
- [ ] **`.goreleaser.yaml`**: Multi-architecture binary compilation and checksum generation (for Go projects).
- [ ] **`.github/workflows/release-please.yml`**: Integrated Release Please automation (calling org reusable workflow).
- [ ] **`.github/workflows/semantic-pull-request.yml`**: Semantic PR title linting (calling org reusable workflow).
- [ ] **CLA enforcement** (public repos, see section 2): Tier 1 → cla-assistant.io linked with the Apache gist. Tier 2/3 → `.github/workflows/cla.yml` **plus the mandatory `CLA required` ruleset** requiring `cla / CLA check`, and the repo added to `CLA_PAT`.
- [ ] **`.github/workflows/ci.yml`**: Continuous Integration (calling `go-ci.yml`, `node-ci.yml`, or `python-ci.yml`).
- [ ] **`.github/workflows/docker-publish.yml`**: Container image compilation and GHCR publishing (if containerized).
- [ ] **`.github/dependabot.yml`**: Scheduled weekly dependency updates (mandatory per repository; version updates are not inherited from the org `.github` repo).
- [ ] **Security, Dependency Graph, Vulnerability Reporting, CodeQL & Secret Scanning**: Ensure Dependency Graph, Vulnerability Alerts, and Dependabot automated security fixes are enabled (mandatory explicit activation for private repos via `gh api -X PUT /repos/divmora/<repo-name>/vulnerability-alerts` and `gh api -X PUT /repos/divmora/<repo-name>/automated-security-fixes`), and Private Vulnerability Reporting (`gh api -X PUT /repos/divmora/<repo-name>/private-vulnerability-reporting`), CodeQL analysis with default setup (`gh api -X PATCH /repos/divmora/<repo-name>/code-scanning/default-setup -f state=configured -f query_suite=default`), and Secret Scanning with Push Protection (`gh api -X PATCH repos/divmora/<repo-name> -f security_and_analysis[secret_scanning][status]=enabled -f security_and_analysis[secret_scanning_push_protection][status]=enabled`) are enabled for all public repos.

### README Standards & Badges
Every repository `README.md` must feature standard status badges right below the `# <Project Title>` header:
- **Latest Release:** `[![Latest Release](https://img.shields.io/github/v/release/divmora/<repo-name>?logo=github)](https://github.com/divmora/<repo-name>/releases)`
- **License:**
  - BSL 1.1 (Tier 2): `[![License: BSL 1.1](https://img.shields.io/badge/License-BSL_1.1-blue.svg)](https://github.com/divmora/.github/blob/main/LICENSING.md)`
  - Apache 2.0 (Tier 1): `[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)`
  - ELv2 (Tier 3): `[![License: ELv2](https://img.shields.io/badge/License-Elastic_2.0-blue.svg)](LICENSE)`
- **CI/CD Status:** `[![CI/CD](https://github.com/divmora/<repo-name>/actions/workflows/ci.yml/badge.svg)](https://github.com/divmora/<repo-name>/actions)`
- **Language Version:**
  - Go: `[![Go Version](https://img.shields.io/github/go-mod/go-version/divmora/<repo-name>)](go.mod)`
  - Node: `[![Node Version](https://img.shields.io/node/v/divmora/<package-name>)](package.json)`
  - Python: `[![Python Version](https://img.shields.io/pypi/pyversions/<package-name>)](pyproject.toml)`
- **Documentation (if available):** `[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/divmora/<repo-name>)`
- **Security Policy:** `[![Security Policy](https://img.shields.io/badge/Security-Policy-green.svg)](SECURITY.md)`

### Organization Profile Maintenance
- [ ] **`profile/README.md` (`divmora/.github`)**: Whenever a new repository is created, open-sourced, or decommissioned, update the project list under **🛠️ Open & Source-Available Tools** in `divmora/.github/profile/README.md` within its respective category with its title, repository link, and a concise 1-line description. Maintain strict alphabetical order (A–Z by repository/project name within each category).

---

## 4. Multi-Ecosystem Guidelines

### 4.1 Go Services & Lambda Bots
1. **Structured Logging (`log/slog`)**: Use Go standard library `log/slog` with JSON output. Avoid unstructured `fmt.Println` or `log.Printf`.
2. **Safety & Dry-Run Guarantee**: Every destructive, cleanup, or mutating function **MUST** support a dry-run mode (e.g. `approve bool`). Write operations against AWS or third-party cloud resources must only execute when `approve == true`.
3. **AWS SDK v2 Patterns**:
   - Always propagate `context.Context`.
   - Initialize region-specific clients explicitly (`awsConfig.WithRegion(region)`).
   - Handle API pagination properly to prevent silent truncation.
4. **Error Handling**: Always wrap errors with context using `fmt.Errorf("action failed: %w", err)`.
5. **Embedded Assets**: Embed frontend distributions or static templates directly into the Go binary using `embed.FS` (e.g., `//go:embed dist/*`).
6. **Live Reloading**: Support live reload during local development using `air` (`.air.toml`).

### 4.2 Node.js, TypeScript & Modern Frontend
1. **Runtime & Package Management**: Standardize on Node.js 24+. Prefer `pnpm` (version 9/10) with frozen lockfiles (`pnpm-lock.yaml`) in CI.
2. **Module System**: Maintain clean module boundaries. Use pure ES Modules (`import`/`export`) for modern Vite/React/Next.js projects, or CommonJS (`require`/`module.exports`) only when required by legacy runtimes. Do not mix module syntaxes within the same package.
3. **Strict TypeScript**: Enable `strict: true` in `tsconfig.json`. Avoid `any` types; prefer explicit interfaces and zod/valibot schemas for API boundaries.
4. **UI Styling & Theming**: Standardize on Tailwind CSS with dark-mode first design tokens. Use Lucide icons and headless accessible primitives (Radix UI / Shadcn).
5. **Testing**: Use Node's built-in `node:test` or `vitest` with explicit test isolation.

### 4.3 Python Projects & Agent Tooling
1. **Packaging**: Standardize on `pyproject.toml` (PEP 621) with modern build backends (e.g., Hatch, Flit, or Poetry).
2. **Linting & Formatting**: Use `ruff` for ultra-fast linting and code formatting.
3. **Testing**: Write unit tests using `pytest` with fixtures in `tests/conftest.py`.
4. **Typing**: Use static type annotations and verify with `mypy` or `pyright`.

### 4.4 AWS Serverless & Cloud Infrastructure
1. **Functionless Service Integration**: Prefer direct AWS API Gateway VTL request/response mapping templates to DynamoDB or SQS over Lambda functions when compute is unnecessary.
2. **Least Privilege IAM**: Maintain least-privilege IAM policies and document all required actions in `README.md`.
3. **Non-Destructive Deployments**: Always validate templates and execute changesets (`sam deploy --no-execute-changeset`).

### 4.5 Protocol Buffers & gRPC
1. **Schema-Driven Development**: Maintain `.proto` definitions in `proto/` managed by Buf (`buf.yaml`, `buf.gen.yaml`).
2. **Protected Code Generation**: Code in `gen/` is strictly machine-generated. **NEVER** edit generated files directly; always run `make proto`.

### 4.6 AI Agent Skills & Extensions (`agentskills.io`)
1. **Specification Conformity**: All agent skills must reside in `.agents/skills/<skill-name>/` or `skills/<skill-name>/` with a valid `SKILL.md` containing YAML frontmatter (`name`, `description`) and standardized markdown sections.
2. **Automated Verification**: Run skill validation (`python3 scripts/validate_skills.py`) and catalog synchronization (`python3 scripts/generate_catalog.py`) after adding or editing skills.
3. **Link Integrity**: All relative markdown links within `references/` or `scripts/` must resolve to existing files.

### 4.7 AI Code Review & Multi-VCS Standards
1. **AST Scope Slicing**: When reviewing large PRs/MRs, slice syntax trees to analyze only enclosing scopes around changed lines. Replace untouched code blocks with `# ... skipped N lines ...`.
2. **Anti-Hallucination Directives**: Instruct models that enclosing context lines are read-only reference lines. Evaluate only lines modified by the author.
3. **Comment Budgeting**: Cap inline PR review comments to the top 10–15 highest-priority findings (High > Medium > Low) to prevent reviewer fatigue. Skip lockfiles (`go.sum`, `pnpm-lock.yaml`) and generated code (`*.pb.go`).
4. **Duplicate Prevention**: Include review tracking markers (e.g., `<!-- review_sha: <sha> -->`) to prevent duplicate bot comments on re-runs.

### 4.8 Docker & Multi-Architecture Containerization
1. **Multi-Architecture Support**: All production container images **MUST** build for both `linux/amd64` and `linux/arm64` architectures using Docker Buildx and QEMU.
2. **Minimal Base Images**: Standardize on minimal, secure base images (e.g., `distroless`, `alpine`, or official slim images). For Go, use multi-stage builds targeting `scratch` or `gcr.io/distroless/static-debian12`. For Node.js/Python, use `-alpine` or `-slim` variants.
3. **Reproducible Layer Caching**: Leverage GitHub Actions cache backend (`type=gha`) and optimize `Dockerfile` layer ordering (copy dependency manifests `go.mod`/`package.json`/`pyproject.toml` before source code).
4. **Non-Root User Execution**: Ensure containers execute as an unprivileged non-root user (e.g., `USER 10001:10001` or `USER node`).
5. **Local Multi-Arch Verification**: Provide `docker-build` and `docker-build-multiarch` Makefile targets using `docker buildx build --platform linux/amd64,linux/arm64`.
6. **Build Context Optimization (`.dockerignore`)**: Every repository containing a `Dockerfile` **MUST** maintain a root `.dockerignore` file. It must explicitly exclude unnecessary files and directories from the Docker build context (e.g., `.git/`, `.github/`, `*.md`, test files/suites, local build artifacts `bin/`, temporary caches, local credentials/`.env*`, and IDE configs) to ensure fast build transfer speeds, avoid cache busts, and prevent accidental secret/credential leakage.

---

## 5. Organization Reusable Workflows Index

All repositories in `divmora` should call the centralized reusable workflows hosted in `divmora/.github/.github/workflows/`:

| Reusable Workflow | Purpose | Caller Example |
|:---|:---|:---|
| **`go-ci.yml`** | Go linting (`golangci-lint`), unit testing and a vulnerability check (`govulncheck`). | `uses: divmora/.github/.github/workflows/go-ci.yml@main` |
| **`node-ci.yml`** | Node.js / TypeScript testing, linting, and building with pnpm/npm caching. | `uses: divmora/.github/.github/workflows/node-ci.yml@main` |
| **`python-ci.yml`** | Python testing (`pytest`) and linting (`ruff`). | `uses: divmora/.github/.github/workflows/python-ci.yml@main` |
| **`cfn-ci.yml`** | AWS CloudFormation & StackSet template linting (`cfn-lint`, `yamllint`). | `uses: divmora/.github/.github/workflows/cfn-ci.yml@main` |
| **`helm-ci.yml`** | Helm chart linting (`helm lint --strict`), rendering per `ci/*-values.yaml` and schema validation (`kubeconform`), plus an optional repo-specific check. | `uses: divmora/.github/.github/workflows/helm-ci.yml@main` |
| **`helm-publish.yml`** | Helm chart packaging and OCI publishing to GHCR (`oci://ghcr.io/divmora/charts`) on release tags; with `image-repository` it waits for the release image and pins its digest in the packaged values.yaml. | `uses: divmora/.github/.github/workflows/helm-publish.yml@main` |
| **`docker-publish.yml`** | Multi-arch Docker image build, CVE scan (Trivy) and GHCR publishing. | `uses: divmora/.github/.github/workflows/docker-publish.yml@main` |
| **`pages-deploy.yml`** | Static documentation and web app deployment to GitHub Pages. | `uses: divmora/.github/.github/workflows/pages-deploy.yml@main` |
| **`go-release.yml`** | Release Please + GoReleaser binary release automation for Go. | `uses: divmora/.github/.github/workflows/go-release.yml@main` |
| **`release-please.yml`** | General Release Please versioning and changelog generator. | `uses: divmora/.github/.github/workflows/release-please.yml@main` |
| **`semantic-pr.yml`** | PR title validation against Conventional Commits. | `uses: divmora/.github/.github/workflows/semantic-pr.yml@main` |
| **`cla-bsl.yml`** | Repo-based CLA (CLA Assistant Lite, [DIVMORA fork](https://github.com/divmora/cla-assistant-action)) for Tier 2/3 repos; optional `cla-document` for a repo-specific CLA. Requires the `CLA required` ruleset. | `uses: divmora/.github/.github/workflows/cla-bsl.yml@main` |

### Release PRs: DIVMORA Release GitHub App

`go-release.yml` and `release-please.yml` create release tags, GitHub releases and release PRs with a short-lived token from the **`divmora-release`** GitHub App. Anything created with `GITHUB_TOKEN` triggers no workflows, so with the app token:

- **Release tags start tag-triggered workflows.** A repo's `docker-publish.yml` (`on: push: tags: v*`) builds and pushes the `X.Y.Z` and `latest` images on its own; no manual `workflow_dispatch` on the tag.
- **Release PRs run CI and the CLA check.** Otherwise the required `cla / CLA check` would never report.

Without the app secrets the workflows fall back to `GITHUB_TOKEN`, and tag-triggered workflows must be started by hand (`gh workflow run docker-publish.yml --ref vX.Y.Z`). A repo whose tag-triggered workflow should *not* run on every release must change its trigger.

- **App (org-owned, private):** webhook off; repository permissions **Contents: Read and write** and **Pull requests: Read and write** only; installed on selected repositories only (repos using release-please). Org owners manage it.
- **Config:** org secrets `RELEASE_APP_CLIENT_ID` and `RELEASE_APP_PRIVATE_KEY`, scoped to the repositories that use release-please. Never paste the key anywhere else; rotate it yearly and delete downloaded `.pem` files.
- **Token:** minted per run by `actions/create-github-app-token` (pinned by SHA), limited to the current repository and those two permissions, revoked at job end. Used only in the release job (push to `main`), never in PR-triggered workflows.
- **Enable for a repo:** install the app on it, add it to both secrets' repository access, and make sure its caller passes `secrets: inherit`. Without both secrets, the workflow falls back to `GITHUB_TOKEN` (release PRs then need the admin bypass to merge in CLA repos).
- `divmora-release[bot]` is on the CLA allowlist.

### `go-ci.yml` and `docker-publish.yml`: a build step before the Go checks

A repo whose Go build needs files that aren't committed (for example a web UI the binary embeds with `go:embed`) passes `node-version` (with `node-cache-dependency-path` for the npm cache) and `pre-build-command`, e.g. `node-version: '24'`, `node-cache-dependency-path: web/package-lock.json`, `pre-build-command: make web`. They run after Go is set up, before lint and tests, in `go-ci.yml` and in `docker-publish.yml`'s quality job. All three default to empty: nothing changes for other repos.

### `go-ci.yml`: pinned golangci-lint

`go-ci.yml` installs a **pinned** golangci-lint release (input `golangci-lint-version`, default set in the workflow), never `latest`. A floating `latest` lets an upstream release break every Go repo's CI with no code change.

- **Upgrades** come as Renovate PRs against this repo (`renovate.json`, regex manager on the `# renovate:` comment in `go-ci.yml`). Before merging one, run the new version against the org's Go repos and fix or override the ones that fail.
- **Manual bump** (if Renovate is not running): edit the `golangci-lint-version` default in `.github/workflows/go-ci.yml` and open a `ci:` PR.
- **Per-repo override**: a repo that needs time to migrate can pin its own version:
  ```yaml
  jobs:
    ci:
      uses: divmora/.github/.github/workflows/go-ci.yml@main
      with:
        golangci-lint-version: 'v2.14.0'
  ```
- golangci-lint v2 needs a v2-format `.golangci.yml` (`version: "2"`). A v1 config fails with `unsupported version of the configuration`. Because the workflow uses `install-mode: goinstall`, the caller's `go-version` must also meet the release's minimum Go version (v2.15.0 needs Go >= 1.26).

### `go-ci.yml`: vulnerability check (govulncheck)

`go-ci.yml` has a **Vulnerability check** job that runs [govulncheck](https://go.dev/doc/security/vuln/) on the module. It reports only vulnerabilities in code the program actually calls, in its modules or the Go standard library, so findings are real.

- **Input `govulncheck`**: `fail` (default) fails the job on a finding; `warn` reports it (a warning plus the full report in the job summary) without failing; `off` skips the job. Use `warn` only while a fix is on its way, and go back to `fail` once it lands.
- **Same build as the tests**: the job uses the caller's `go-version`, `node-version` and `pre-build-command`, and builds govulncheck with that Go. Standard-library findings depend on that Go version: `go-version: '1.26'` installs the latest 1.26 patch. A `go-version` older than `go.mod`'s `go` line makes Go switch to exactly that `go.mod` version, an old patch, so keep `go-version` at least the `go.mod` minor.
- **Pinned release**: input `govulncheck-version` (golang.org/x/vuln), bumped by Renovate like golangci-lint.
- **Fixing a finding**: the report names the module and the fixed version. Run `go get <module>@<fixed version> && go mod tidy`, or raise `go-version` for a standard-library fix. To check locally: `go run golang.org/x/vuln/cmd/govulncheck@latest ./...`.

### `docker-publish.yml`: image CVE scan (Trivy)

`docker-publish.yml` scans every image, on each platform, with [Trivy](https://trivy.dev) **before** pushing it (action `.github/actions/image-scan`). It reports high and critical CVEs that have a fix, in OS packages and in the binaries and libraries the image ships.

- **Input `image-scan`**: `fail` stops the build, so no image is published; `warn` (default) reports the findings (a warning plus a table in the job summary) and publishes anyway; `off` skips the scan. Set `fail` in every repo whose image is clean. `warn` is the default only until the images released before the scan existed are fixed.
- **Fixing a finding**: for an OS package, use a newer base image or upgrade packages in the runtime stage (`apk upgrade --no-cache`, `apt-get upgrade -y`); for a Go or npm module, bump it; for `stdlib`, build with a newer Go. A file that is in the base image but in no package has to be removed.
- **Exceptions**: a CVE that does not apply goes in the repo's root `.trivyignore`, one ID per line, with a `#` comment that says why.
- **Daily scan**: `image-scan.yml` in this repo scans the published `latest` images every day and fails when one has a finding, because CVEs are announced after a release too. Fix it by releasing a new version. Add each new image to the matrix with its first release. GitHub turns the schedule off after 60 days without activity in this repo.
- **Trivy itself** is pinned by version and SHA-256 in the action, not taken from `aquasecurity/trivy-action`, whose tags were hijacked in March 2026. Bump both values by hand.
- Clients may use another scanner (Amazon Inspector, for example), whose database can differ.

---

## 6. Standard Verification Commands Matrix

Always verify code changes before finalizing tasks:

| Ecosystem | Format | Lint | Test | Build / Validate |
|:---|:---|:---|:---|:---|
| **Go** | `make fmt` (`go fmt ./...`) | `make lint` (`golangci-lint run`) | `make test` (`go test -v ./...`) | `make build` (`go build ./cmd/...`) |
| **Node / TS** | `pnpm format` | `pnpm lint` | `pnpm test` | `pnpm build` |
| **Python** | `ruff format .` | `ruff check .` | `pytest -v` | `pip install -e .` |
| **AWS SAM** | - | `sam validate` | `make test` | `sam build` |
| **Protobuf** | `buf format -w` | `buf lint` | - | `make proto` (`buf generate`) |
