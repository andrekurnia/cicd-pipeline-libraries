# GitHub Actions Workflow Library

A curated, copy-paste-ready collection of **GitHub Actions workflows**
(`.yml`) organized by use case. Every file is heavily commented, and every
folder has a README explaining each file in plain language.

> In a real repo, workflows live in `.github/workflows/<name>.yml`.
> Files here are named after their purpose - rename them when copying.

---

## How to use this library

1. **Find** the file matching your need (decision table below).
2. **Copy** it to `<your-repo>/.github/workflows/<your-name>.yml`.
3. **Replace** every `CHANGE ME` value and `<PLACEHOLDER>` (org, repo,
   image, namespaces, URLs, scripts).
4. **Add secrets / Environments / permissions** named in the file header
   (*Settings -> Secrets and variables -> Actions* and *Settings ->
   Environments*).
5. **Push** - or run manually from the *Actions* tab when the workflow has
   `workflow_dispatch`.

> Every workflow starts with a header comment:
> `USE CASE / WORKFLOW | PURPOSE / WHAT | REUSE | NEEDS / PREREQUISITES | TRIGGER`.
> Read that header first - it tells you what the file needs.

---

## Where to start - decision table

| I want to... | Open this file |
|--------------|----------------|
| Confirm Actions works in my repo | `01-basics/ci-minimal.yml` |
| Build, test and archive any project | `01-basics/build-test-package.yml` |
| Let a human choose inputs before running | `01-basics/manual-inputs.yml` |
| CI for Node.js / Java / Python / Go | `02-languages/*.yml` |
| Build and push an image to GHCR | `03-docker/build-push-ghcr.yml` |
| Integration tests with Postgres + Redis | `03-docker/services-integration-test.yml` |
| Run tests across many versions in parallel | `04-testing-quality/matrix-sharded-tests.yml` |
| Enforce a SonarQube quality gate | `04-testing-quality/sonarqube-quality.yml` |
| Deploy to Kubernetes (kubectl + rollback) | `05-deploy/k8s-deploy.yml` |
| Deploy to a VPS over SSH | `05-deploy/ssh-deploy.yml` |
| Sync a static site to S3 + invalidate CloudFront | `05-deploy/aws-s3-cloudfront.yml` |
| Stage -> approval -> production | `05-deploy/environment-promotion.yml` |
| Run nightly on a schedule | `06-triggers/schedule-cron.yml` |
| Release on tag push / filter by paths | `06-triggers/tags-paths-filters.yml` |
| Run workflow B after workflow A succeeds | `06-triggers/workflow-chaining.yml` |
| Use OIDC (no static cloud keys) + least-privilege tokens | `07-security/secrets-oidc-permissions.yml` |
| Scan for CVEs and upload SARIF to code scanning | `07-security/trivy-sarif-scan.yml` |
| Post a Slack message + job summary | `08-notifications/slack-and-summary.yml` |
| Reuse one workflow from many repos | `09-advanced/reusable-workflow.yml` + `caller-workflow.yml` |
| Understand matrix `include` / `exclude` | `09-advanced/matrix-build.yml` |
| Terraform plan/apply with an approval gate | `use-cases/intermediate/03-terraform-plan-apply.yml` |
| Nightly scheduled regression run | `use-cases/common/03-scheduled-e2e.yml` |
| Supply-chain hardened image release (SBOM + signature) | `use-cases/advanced/03-supply-chain-release.yml` |
| Full real-world workflows (common -> intermediate -> advanced) | `use-cases/` (start with its README) |

---

## Folder map

```
github-actions/
├── README.md                         <- you are here
├── 01-basics/                        triggers, steps, inputs, outputs
│   ├── ci-minimal.yml
│   ├── build-test-package.yml
│   └── manual-inputs.yml
├── 02-languages/                     per-language CI workflows
│   ├── nodejs.yml
│   ├── java-maven.yml
│   ├── python.yml
│   └── go.yml
├── 03-docker/                        build / push / integration with services
│   ├── build-push-ghcr.yml
│   └── services-integration-test.yml
├── 04-testing-quality/               matrices, sharding, quality gates
│   ├── matrix-sharded-tests.yml
│   └── sonarqube-quality.yml
├── 05-deploy/                        deployment targets + promotion
│   ├── k8s-deploy.yml
│   ├── ssh-deploy.yml
│   ├── aws-s3-cloudfront.yml
│   └── environment-promotion.yml
├── 06-triggers/                      schedule, tags, paths, chaining
│   ├── schedule-cron.yml
│   ├── tags-paths-filters.yml
│   └── workflow-chaining.yml
├── 07-security/                      permissions, OIDC, SARIF scanning
│   ├── secrets-oidc-permissions.yml
│   └── trivy-sarif-scan.yml
├── 08-notifications/                 Slack + GITHUB_STEP_SUMMARY
│   └── slack-and-summary.yml
├── 09-advanced/                      reusable workflows + matrix rules
│   ├── reusable-workflow.yml
│   ├── caller-workflow.yml
│   └── matrix-build.yml
└── use-cases/                        end-to-end pipelines by tier
    ├── README.md
    ├── common/                       01-webapp-pages-cicd.yml
    │                                 02-docker-image-ci.yml
    │                                 03-scheduled-e2e.yml
    ├── intermediate/                 01-microservice-release.yml
    │                                 02-monorepo-path-filters.yml
    │                                 03-terraform-plan-apply.yml
    └── advanced/                     01-gitops-argocd-release.yml
                                      02-cross-platform-release.yml
                                      03-supply-chain-release.yml
```

Each numbered folder has its own `README.md` with a per-file explanation.

---

## Conventions used in every file

| Convention | Meaning |
|------------|---------|
| `<SOMETHING>` | Placeholder you MUST replace (org, repo, image, namespace...) |
| `CHANGE ME` comment | Same idea where `<>` is awkward |
| `ubuntu-latest` | Runner - change only if you need another OS or self-hosted |
| `actions/checkout@v4` (etc.) | Pinned action versions - bump deliberately |
| Header comment | Purpose, reuse notes, prerequisites, triggers |
| `permissions:` | Always present, least privilege at workflow level |

---

## Workflow anatomy (quick reference)

```yaml
name: My Workflow

on:                                 # TRIGGER
  push:
    branches: [main]
  pull_request:
  workflow_dispatch:                # manual "Run workflow" button
    inputs:
      env:
        type: choice
        options: [staging, production]

permissions:                        # token scopes: default to read-only
  contents: read

concurrency:                        # cancel superseded runs on same ref
  group: ci-${{ github.ref }}
  cancel-in-progress: true

env:                                # available to every job/step
  NODE_ENV: test

jobs:
  build:
    runs-on: ubuntu-latest          # WHERE (runner)
    timeout-minutes: 20
    outputs:
      version: ${{ steps.ver.outputs.version }}   # passed to `needs` consumers
    steps:
      - uses: actions/checkout@v4
      - run: npm ci
      - id: ver
        run: echo "version=$(cat package.json ...)" >> "$GITHUB_OUTPUT"

  deploy:
    needs: build                    # runs after `build` succeeds
    if: github.ref == 'refs/heads/main'
    environment: production         # approvals / protection rules live here
    runs-on: ubuntu-latest
    steps:
      - run: echo "deploy ${{ needs.build.outputs.version }}"
```

### Common trigger events

| Event | Fires when |
|-------|-----------|
| `push` (branches / tags / paths) | Commit pushed, tag pushed, matching paths changed |
| `pull_request` | PR opened / synchronised / reopened |
| `workflow_dispatch` | Manual run; supports typed `inputs:` |
| `schedule` | Cron in **UTC**; runs on the default branch only |
| `workflow_call` | Called by another workflow (reusable workflow) |
| `workflow_run` | Another named workflow completes (chaining) |
| `release` | A GitHub Release is published |

### Passing data between steps and jobs

| Mechanism | Scope | Notes |
|-----------|-------|-------|
| `$GITHUB_OUTPUT` | step -> later steps, via `steps.<id>.outputs.x` | one `key=value` per line |
| `$GITHUB_ENV` | step -> later steps as env vars | visible to `env` lookups |
| `jobs.<id>.outputs` | job -> `needs.<id>.outputs.x` | must map a step output |
| `actions/upload-artifact` + `download-artifact` | job -> job (files) | v4 requires unique artifact names |
| `$GITHUB_STEP_SUMMARY` | Markdown shown on the run page | append with `>>` |

### Expressions you will use constantly

| Expression | True when |
|------------|-----------|
| `success()`, `failure()`, `always()`, `cancelled()` | Status checks (in `if:`) |
| `github.event_name == 'push'` | Trigger type |
| `github.ref == 'refs/heads/main'` | Branch ref |
| `github.ref_type == 'tag'` / `startsWith(github.ref_name, 'v')` | Tag push |
| `needs.<job>.result == 'success'` | Upstream job outcome |
| `contains(fromJSON('["a","b"]'), x)` | Membership test |
| `inputs.promote` (boolean input) | Manual input value |

Note: `secrets.*` **cannot** be used in `if:` - map them to `env:` in a step
and test the env var in the shell instead.

### Built-in environment variables

| Variable | Meaning |
|----------|---------|
| `GITHUB_SHA`, `GITHUB_REF`, `GITHUB_REF_NAME` | Commit, ref, short ref name |
| `GITHUB_REPOSITORY` | `owner/repo` |
| `GITHUB_RUN_ID`, `GITHUB_RUN_NUMBER` | Run identifiers |
| `GITHUB_SERVER_URL` | `https://github.com` |
| `GITHUB_ACTOR` | User who triggered the run |
| `GITHUB_OUTPUT`, `GITHUB_ENV`, `GITHUB_STEP_SUMMARY` | File paths to append to |
| `RUNNER_OS`, `RUNNER_TEMP` | Runner details |

---

## Action checklist

Pin these (`@vN`); "preinstalled" needs no action.

| Action / tool | Used by |
|---------------|---------|
| `actions/checkout@v4` | everything |
| `actions/setup-node@v4`, `setup-java@v4`, `setup-python@v5`, `setup-go@v5` | `02-languages/` |
| `actions/upload-artifact@v4`, `download-artifact@v4` | `01-basics`, `09-advanced`, use cases |
| `docker/setup-buildx-action@v3`, `login-action@v3`, `metadata-action@v5`, `build-push-action@v6` | `03-docker/` |
| `SonarSource/sonarqube-scan-action@v5`, `sonarqube-quality-gate-action@v1` | `04-testing-quality/` |
| `webfactory/ssh-agent@v0.9.0` | `05-deploy/ssh-deploy.yml` |
| `aws-actions/configure-aws-credentials@v4` | `05-deploy/aws-s3-cloudfront.yml` |
| `github/codeql-action/upload-sarif@v3` | `07-security/trivy-sarif-scan.yml` |
| `actions/upload-pages-artifact@v3`, `deploy-pages@v4` | `use-cases/common/01-webapp-pages-cicd.yml` |
| `dorny/paths-filter@v3` | `use-cases/intermediate/02-monorepo-path-filters.yml` |
| `hashicorp/setup-terraform@v3` | `use-cases/intermediate/03-terraform-plan-apply.yml` |
| `imranismail/setup-kustomize@v2` | `use-cases/advanced/01-gitops-argocd-release.yml` |
| `docker/setup-qemu-action@v3` | `use-cases/advanced/03-supply-chain-release.yml` |
| `aquasecurity/trivy-action@0.28.0`, `anchore/sbom-action@v0`, `sigstore/cosign-installer@v3` | `use-cases/advanced/03-supply-chain-release.yml` |
| `kubectl`, `gh`, `curl`, `docker`, `aws` CLI | preinstalled on `ubuntu-latest` runners |

---

## Accuracy notes & assumptions

- Workflows use only syntax supported by GitHub Actions for GitHub.com
  (and current GitHub Enterprise Cloud), including v4 artifact actions.
- Permissions follow least privilege: top-level `contents: read`, with
  `packages: write`, `pages: write`, `id-token: write`, `security-events: write`,
  `actions: read` or `contents: write` granted per job only where needed.
- Third-party actions are pinned to major tags (`@v4`, `@v3`...). For stricter
  supply-chain security, replace them with full commit SHAs.
- Manual npm/python/go/java commands (`npm test`, `go build`...) and paths
  (`dist/`, `reports/`) assume conventional project layouts - adjust to yours.
- Secrets in examples are names only (`KUBE_CONFIG_STAGING`,
  `SLACK_WEBHOOK_URL`...); create them in repo settings - never hardcode.
- Cron expressions are UTC; `06-triggers/schedule-cron.yml` explains the
  conversion to Asia/Jakarta (WIB).

---

## Suggested next steps

- Copy this folder into a Git repo so you can version your own edits.
- Start with `01-basics/ci-minimal.yml`, then grow by pasting stages from
  the other folders.
- Once two repos share the same CI, move it into `09-advanced/`-style
  reusable workflows instead of copy-pasting.
