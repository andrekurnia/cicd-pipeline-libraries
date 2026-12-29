# CI/CD Pipeline Library

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A curated, copy-paste-ready library of CI/CD pipeline definitions for the
five most common tools - **Jenkins, GitHub Actions, GitLab CI, Azure
Pipelines and CircleCI** - organized the same way for every tool so you can
find what you need and jump between tools without re-learning the layout.

```
cicd-pipeline-libraries/
├── README.md            <- you are here (tool comparison + concept mapping)
├── LICENSE              MIT license
├── CONTRIBUTING.md      conventions + checklist for extending the library
├── CHANGELOG.md         release history (Keep a Changelog format)
├── .github/             validation workflow + dependabot + actionlint config
├── scripts/             structure checks + YAML syntax check (local or CI)
├── jenkins/             Declarative Pipeline (Jenkinsfile) + shared library
├── github-actions/      workflows (.github/workflows/*.yml)
├── gitlab-ci/           pipelines (.gitlab-ci.yml)
├── azure-pipelines/     pipelines (azure-pipelines.yml)
└── circleci/            configs (.circleci/config.yml)
```

Each tool folder has its own `README.md` (decision table, folder map,
quick-reference cheat sheet) and **every subfolder has a README explaining
each file in plain language**.

---

## Which tool folder do I need?

| Tool | Use this folder | File name in your repo |
|------|-----------------|------------------------|
| Jenkins | `jenkins/` | `Jenkinsfile` |
| GitHub Actions | `github-actions/` | `.github/workflows/<name>.yml` |
| GitLab CI/CD | `gitlab-ci/` | `.gitlab-ci.yml` |
| Azure Pipelines | `azure-pipelines/` | `azure-pipelines.yml` |
| CircleCI | `circleci/` | `.circleci/config.yml` |

---

## Library layout (same idea in every tool folder)

| Folder | What is inside |
|--------|----------------|
| `01-basics` (Jenkins) / `01-basics` | minimal pipeline, build-test-package, parameters/manual inputs, triggers |
| `02-languages` | Node.js, Java/Maven, Python, Go pipelines |
| `03-docker` | build & push image, integration tests with DB/queue services |
| `04-testing-quality` | matrix / parallel tests, coverage reports, SonarQube quality gate |
| `05-deploy` | Kubernetes, SSH, AWS S3/CloudFront, staging -> production promotion |
| `06-triggers` | schedules (cron), tag releases, path/change filters, chaining |
| `07-security` | credentials / OIDC / least-privilege tokens, vulnerability scanning |
| `08-notifications` | Slack and report/summary notifications |
| `09-advanced` | matrix rules, reusable pipelines/templates, child pipelines, shared libs |
| `use-cases` | **end-to-end pipelines in three tiers: common -> intermediate -> advanced** |

Tool-specific extras:

| Tool | Extra folders | What they are |
|------|---------------|---------------|
| Jenkins | `10-shared-library/` | the library side (`vars/notifySlack.groovy`) |
| Jenkins | `11-use-cases/` | the use-case tiers for Jenkins (same 9 scenarios as the other tools) |
| GitHub Actions | `use-cases/` | 9 scenarios (3 per tier) |
| GitLab CI | `use-cases/` | 9 scenarios (3 per tier) |
| Azure Pipelines | `use-cases/` | 9 scenarios (3 per tier) |
| CircleCI | `use-cases/` | 9 scenarios (3 per tier) |

---

## Use cases by tier (what "common / intermediate / advanced" means)

| Tier | Scenario | Jenkins | GitHub Actions | GitLab CI | Azure Pipelines | CircleCI |
|------|----------|---------|----------------|-----------|-----------------|----------|
| common | Web app CI/CD (lint/test/build -> publish/deploy) | `common-webapp-cicd` | `common/01-webapp-pages-cicd` | `common/01-webapp-pages` | `common/01-webapp-cicd` | `common/01-webapp-cicd` |
| common | Container image CI (test -> scan -> push) | `common-docker-image-ci` | `common/02-docker-image-ci` | `common/02-docker-image-ci` | `common/02-docker-image-ci` | `common/02-docker-image-ci` |
| common | Scheduled nightly E2E regression (cron -> services -> reports -> Slack on failure) | `common-scheduled-e2e` | `common/03-scheduled-e2e` | `common/03-scheduled-e2e` | `common/03-scheduled-e2e` | `common/03-scheduled-e2e` |
| intermediate | Microservice release (staging -> approval -> prod -> rollback -> Slack) | `intermediate-microservice-release` | `intermediate/01-microservice-release` | `intermediate/01-microservice-release` | `intermediate/01-microservice-release` | `intermediate/01-microservice-release` |
| intermediate | Monorepo change-based builds | `intermediate-monorepo-changes` | `intermediate/02-monorepo-path-filters` | `intermediate/02-monorepo-changes` | `intermediate/02-monorepo-changes` | `intermediate/02-monorepo-changes` |
| intermediate | Terraform plan/apply (IaC with saved plan + approval gate) | `intermediate-terraform-plan-apply` | `intermediate/03-terraform-plan-apply` | `intermediate/03-terraform-plan-apply` | `intermediate/03-terraform-plan-apply` | `intermediate/03-terraform-plan-apply` |
| advanced | GitOps release (CI commits manifests; Argo CD deploys) | `advanced-gitops-release` | `advanced/01-gitops-argocd-release` | `advanced/01-gitops-argocd-release` | `advanced/01-gitops-release` | `advanced/01-gitops-release` |
| advanced | Cross-platform tag release with checksums | `advanced-crossplatform-release` | `advanced/02-cross-platform-release` | `advanced/02-cross-platform-release` | `advanced/02-cross-platform-release` | `advanced/02-cross-platform-release` |
| advanced | Supply-chain hardened image release (multi-arch, scan, SBOM, sign) | `advanced-supply-chain-release` | `advanced/03-supply-chain-release` | `advanced/03-supply-chain-release` | `advanced/03-supply-chain-release` | `advanced/03-supply-chain-release` |

Each `use-cases/README.md` explains reuse steps, prerequisites and what each
tier adds over the previous one.

---

## Concept map: the same idea in all five tools

Use this table when you know one tool and need to find the equivalent in
another.

| Concept | Jenkins | GitHub Actions | GitLab CI | Azure Pipelines | CircleCI |
|---------|---------|----------------|-----------|-----------------|----------|
| Config file | `Jenkinsfile` | `.github/workflows/*.yml` | `.gitlab-ci.yml` | `azure-pipelines.yml` | `.circleci/config.yml` |
| Top-level unit | `pipeline { stages }` | `jobs:` | jobs + `stages:` | `stages: -> jobs:` | `jobs:` + `workflows:` |
| Sequential phases | `stages` | `needs:` chain | `stages` | `stages` + `dependsOn` | `requires:` chain |
| Parallelism helper | `parallel` stage / `matrix` | `strategy.matrix` | `parallel: matrix` | `strategy: matrix` | workflow `matrix:` |
| Where it runs | `agent { docker/kubernetes/label }` | `runs-on: ubuntu-latest` | `image:` (+ runners/tags) | `pool: vmImage:` | `docker:` / `machine:` executor |
| Step | `steps { sh ... }` | `steps: - run:` | `script:` | `steps: - bash:` | `steps: - run:` |
| Pre-steps | `options` / stage steps | steps before the main one | `default: before_script` | steps in the job | steps before the main one |
| Env vars | `environment {}` | `env:` | `variables:` | `variables:` | `environment:` |
| Read env in shell | `$VAR` / `${env.VAR}` | `$VAR` | `$VAR` | `$VAR` (mapped via `env:`) | `$VAR` |
| Conditions | `when { branch/expression }` | `if:` / `jobs.<id>.if` | `rules:` / `when:` | `condition:` | `when:` / `filters:` |
| Trigger: branch push | multibranch + `when { branch }` | `on: push: branches:` | `rules: if: $CI_COMMIT_BRANCH` | `trigger: branches:` | `filters: branches: only:` |
| Trigger: pull request | multibranch + `changeRequest()` | `on: pull_request` | `rules: if: $CI_PIPELINE_SOURCE == "merge_request_event"` | `pr:` | automatic PR workflow + `CIRCLE_PULL_REQUEST` |
| Trigger: tag | `when { buildingTag() }` | `on: push: tags:` | `rules: if: $CI_COMMIT_TAG` | `trigger: tags:` | `filters: tags: only:` |
| Trigger: schedule | `triggers { cron }` | `on: schedule: - cron` | Pipeline Schedules UI + `$CI_PIPELINE_SOURCE == "schedule"` | `schedules:` | `triggers: - schedule:` (or UI) |
| Manual run with inputs | `parameters {}` + `input {}` | `workflow_dispatch: inputs:` | UI variables / `spec: inputs` | `parameters:` | pipeline `parameters:` |
| Only build what changed | `when { changeset '...' }` | `dorny/paths-filter` | `rules: changes:` | path filters / conditions | `filters:` + logic (manual/dorny-style) |
| Cache | `cache`/stash or tool cache | `actions/cache` / setup-* `cache:` | `cache:` | `Cache@2` | `restore_cache` / `save_cache` |
| Pass files between jobs | `stash` / `unstash`, `archiveArtifacts` | `upload-artifact` / `download-artifact` | `artifacts:` + `needs:` | `publish:` / `download:` | `persist_to_workspace` / `attach_workspace` |
| Test reports | `junit` step | upload step summary / artifacts (or test-reporter action) | `artifacts: reports: junit:` | `PublishTestResults@2` | `store_test_results` |
| Secrets | Credentials + `credentials()` / `withCredentials` | `secrets.*` (repo settings) | CI/CD Variables (Masked/Protected) | Variable groups / secret vars (env-mapped) | Contexts / project env vars |
| Short-lived cloud auth | plugin / IAM roles | OIDC `id-token: write` + configure-aws-credentials | OIDC `id_tokens:` + STS | Service connection w/ workload identity | OIDC `CIRCLE_OIDC_TOKEN_V2` |
| Approval gate | `input { submitter '...' }` | `environment:` required reviewers | `when: manual` + `allow_failure: false` (Premium: protected env approvals) | Environment approvals | `type: approval` hold job |
| Serialise deploys | `lock(resourceName)` | `concurrency:` group | `resource_group:` | Environment / lock | single workflow + `hold` |
| Deploy env tracking | - (job history) | `environment:` (deployments view) | `environment:` (Operate view) | `deployment` job + environment | contexts + approvals (no env view) |
| Run on failure / always | `post { failure {} always {} }` | `if: failure()` / `if: always()` | `when: on_failure` / `when: always` | `condition: failed()` / `always()` | `when: on_fail` / `always` on workflow job |
| Notify Slack | `slackSend` (plugin) | step with `curl` webhook | `.post` job with `curl` webhook | step with `curl` webhook | step with `curl` webhook |
| Reuse logic | `10-shared-library/` (`vars/*.groovy`) | reusable workflow (`workflow_call`) | `extends:` + hidden jobs + `include:` | templates (`- template:`) + `extends:` | `commands:` / `executors:` / orbs |
| Pipeline chaining | `build job:` / upstream-downstream | `workflow_run:` trigger | child pipeline `trigger: include:` | `resources: pipelines:` | job `requires:` in same workflow |
| Release creation | `gh release create` in step | `gh release create` in step | `release:` keyword (+ release-cli) | `gh release create` in step | `gh release create` in step |
| Container build | `docker.build` / `docker.withRegistry` | `docker/build-push-action` | `docker:27-dind` service | `Docker@2` | `machine` executor + docker CLI |
| Scan for CVEs | Trivy plugin / `docker run aquasec/trivy` | Trivy action / `trivy fs` + SARIF upload | `aquasec/trivy` image | script step (`docker run aquasec/trivy`) | script step |
| Quality gate (Sonar) | `waitForQualityGate` | `sonarqube-quality-gate-action` | `sonar-scanner -Dsonar.qualitygate.wait=true` | `SonarQubePrepare/Analyze/Publish@6` | script step (`sonar-scanner`) |
| Infra-as-code plan/apply (Terraform) | stash `tfplan` + `input` approval | Environment reviewers + `apply tfplan` | `when: manual` + `allow_failure: false` + `apply tfplan` | `environment:` approvals + `apply tfplan` | `type: approval` hold + `apply tfplan` |
| SBOM + image signing | `cosign` via `sh` (keys from credentials) | `anchore/sbom-action` + `cosign-installer` | `syft` + `cosign` binaries loaded in jobs | `syft` + `cosign` in bash steps | `syft` + `cosign` on machine executor |
| Least-privilege token | plugin-based auth | `permissions:` block | `CI_JOB_TOKEN` scopes + masked/protected vars | service connection scopes | context restrictions |

---

## How to reuse any file in this library

1. **Pick the tool folder** for your platform.
2. **Open its `README.md`** -> use the decision table to find the file.
3. **Copy the file** into your repo at the tool's standard path
   (`Jenkinsfile`, `.github/workflows/...`, `.gitlab-ci.yml`,
   `azure-pipelines.yml`, `.circleci/config.yml`).
4. **Replace every `CHANGE ME` / `<PLACEHOLDER>`** (org, repo, images,
   namespaces, URLs) and the example shell commands.
5. **Create the prerequisites** stated in the file header: credentials /
   secrets / contexts / service connections / environments.
6. **Start minimal, then grow**: use the tier progression in `use-cases/`
   (common -> intermediate -> advanced) instead of jumping straight to the
   most complex file.

---

## Conventions used across the whole library

| Convention | Meaning |
|------------|---------|
| `<UPPERCASE>` placeholder | Value you MUST replace |
| `CHANGE ME` comment | Same idea where angle brackets are awkward |
| `./scripts/*.sh`, `npm test`, `dist/`, `reports/` | Example commands/paths for a conventional project - replace with yours |
| Header comment block at the top of every file | Purpose, how to use, prerequisites, key ideas |
| `README.md` in every folder | Index table + plain-language explanation + gotchas per file |
| Pinned tool/image versions | Reproducible; bump deliberately |
| No secrets in YAML, ever | Secrets are referenced by name only and created in the tool's settings |
| Least privilege | Tokens/permissions are scoped to just what each job needs |

---

## Accuracy notes

- **Jenkins:** Declarative Pipeline syntax valid on current Jenkins LTS
  (2.4xx+); plugin steps match their documented parameters (plugin list in
  `jenkins/README.md`).
- **GitHub Actions:** syntax for GitHub.com / current GHES; actions pinned to
  major tags (`checkout@v4`, `build-push-action@v6`, ...); artifact actions
  use v4 semantics (unique names, merge-multiple).
- **GitLab CI:** syntax for GitLab 16+ (`rules:`, `id_tokens:`, `parallel:
  matrix`, `spec: inputs`); legacy `only/except` is not used; Premium-only
  approval features are called out where relevant.
- **Azure Pipelines:** current Azure DevOps Services YAML; tasks are built-in
  or from the SonarSource/standard extensions; approvals are documented as
  portal configuration (they are not YAML).
- **CircleCI:** `version: 2.1`; no orbs are required (comments explain where
  orbs fit); Docker builds use the `machine` executor instead of the older
  `setup_remote_docker`; contexts are named placeholders to create.
- All files target Linux runners (`ubuntu-latest` / `alpine` / `cimg`) unless
  the file says otherwise (e.g. the cross-platform matrices use OS runners
  or cross-compilation).

---

## Suggested next steps

- If you mainly use one tool: start from that folder's README and the
  `use-cases/README.md` inside it.
- If you are migrating between tools: read the concept map above, then open
  the same numbered folder in both tool folders - the file names and READMEs
  mirror each other on purpose.
- Keep your customized copies in your own git repo so improvements are
  versioned like code.

---

## Validation and automation

Every push to `main` and every pull request runs
[`.github/workflows/validate.yml`](.github/workflows/validate.yml):

| Check | How | What it catches |
|-------|-----|-----------------|
| Structure and hygiene | `scripts/check-library.sh` | missing folder README, missing header block, tabs, CRLF, missing final newline |
| YAML syntax | `scripts/validate_yaml.py` (PyYAML) | invalid YAML in any `*.yml` file |
| GitHub Actions semantics | `actionlint` | bad expressions, unknown keys, `needs` typos in `github-actions/` |
| Markdown style | `markdownlint-cli2` | heading / list / fence spacing in `*.md` |

Run the repository checks locally before opening a pull request:

```bash
bash scripts/check-library.sh
python3 scripts/validate_yaml.py
```

`.github/dependabot.yml` keeps the workflow's own actions up to date weekly.
Actions pinned inside the `github-actions/` templates are bumped manually on
purpose (see `CONTRIBUTING.md`). Release history is in
[`CHANGELOG.md`](CHANGELOG.md).

---

## Contributing

Want to add a pipeline file or a whole new tool folder? Read
[`CONTRIBUTING.md`](CONTRIBUTING.md) - it defines the header format,
naming, ground rules, the documentation checklist, and which index tables
need a new row when you add something. The validation workflow above runs
automatically on your pull request.

## License

MIT - see [`LICENSE`](LICENSE). Free to use, modify and share, including
commercially; just keep the copyright notice.
