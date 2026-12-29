# GitLab CI/CD Pipeline Library

A curated, copy-paste-ready collection of **GitLab CI/CD configs** (`.gitlab-ci.yml`)
organized by use case. Every file is heavily commented, and every folder has
a README explaining each file in plain language.

> In a real repo the pipeline file lives at the repo root and is named
> `.gitlab-ci.yml`. Files here are named after their purpose - rename them
> when copying.

---

## How to use this library

1. **Find** the file matching your need (decision table below).
2. **Copy** it to `<your-repo>/.gitlab-ci.yml`.
3. **Replace** every `CHANGE ME` value and `<PLACEHOLDER>` (group, repo,
   image, namespaces, URLs, scripts).
4. **Add CI/CD variables** in *Settings -> CI/CD -> Variables* (tick
   **Masked** for secrets, **Protected** for anything used in deploys) and
   **protect the default branch**.
5. **Commit and push** - a pipeline starts immediately; manual jobs show a
   play button in *Build -> Pipelines*.

> Every file starts with a header comment:
> `FILE | PURPOSE | USE FOR | HOW TO | PREREQUISITES | KEY IDEAS`.
> Read that header first - it tells you what the file needs.

---

## Where to start - decision table

| I want to... | Open this file |
|--------------|----------------|
| Smallest complete lint/test/build pipeline | `01-basics/base-pipeline.yml` |
| Understand rules / MR vs branch vs tag pipelines | `01-basics/rules-triggers.yml` |
| Use predefined vars, custom vars, manual runs | `01-basics/pipeline-variables.yml` |
| CI for Node.js / Java / Python / Go | `02-languages/*.yml` |
| Build and push an image to the GitLab registry | `03-docker/build-push-registry.yml` |
| Integration tests with Postgres + Redis | `03-docker/services-integration-test.yml` |
| Run tests across many versions in parallel | `04-testing-quality/parallel-matrix-tests.yml` |
| Enforce a SonarQube quality gate | `04-testing-quality/sonarqube-quality.yml` |
| Deploy to Kubernetes (kubectl + rollback) | `05-deploy/k8s-deploy.yml` |
| Deploy to a VPS over SSH | `05-deploy/ssh-deploy.yml` |
| Deploy a static site to S3 + CloudFront (OIDC) | `05-deploy/aws-s3-cloudfront.yml` |
| Stage -> manual play -> production | `05-deploy/environment-promotion.yml` |
| Run nightly on a schedule | `06-triggers/schedule-cron.yml` |
| Create a GitLab Release on tag push | `06-triggers/tag-release.yml` |
| Handle secrets safely / OIDC tokens | `07-security/secrets-and-oidc.yml` |
| Scan code and images for CVEs | `07-security/trivy-scan.yml` |
| Send Slack notifications | `08-notifications/slack-notify.yml` |
| Split a big pipeline into child pipelines | `09-advanced/parent-pipeline.yml` + `child-pipeline.yml` |
| Reuse templates (`extends` / `include`) | `09-advanced/extends-and-include.yml` |
| Terraform plan/apply with an approval gate | `use-cases/intermediate/03-terraform-plan-apply.yml` |
| Nightly scheduled regression run | `use-cases/common/03-scheduled-e2e.yml` |
| Supply-chain hardened image release (SBOM + signature) | `use-cases/advanced/03-supply-chain-release.yml` |
| Full real-world pipelines (common -> intermediate -> advanced) | `use-cases/` (start with its README) |

---

## Folder map

```
gitlab-ci/
├── README.md                         <- you are here
├── 01-basics/                        stages, rules, variables
│   ├── base-pipeline.yml
│   ├── rules-triggers.yml
│   └── pipeline-variables.yml
├── 02-languages/                     per-language pipelines
│   ├── nodejs.yml
│   ├── java-maven.yml
│   ├── python.yml
│   └── go.yml
├── 03-docker/                        dind builds + service containers
│   ├── build-push-registry.yml
│   └── services-integration-test.yml
├── 04-testing-quality/               parallel matrices, SonarQube
│   ├── parallel-matrix-tests.yml
│   └── sonarqube-quality.yml
├── 05-deploy/                        deployment targets + promotion
│   ├── k8s-deploy.yml
│   ├── ssh-deploy.yml
│   ├── aws-s3-cloudfront.yml
│   └── environment-promotion.yml
├── 06-triggers/                      schedules and releases
│   ├── schedule-cron.yml
│   └── tag-release.yml
├── 07-security/                      variables, job tokens, OIDC, Trivy
│   ├── secrets-and-oidc.yml
│   └── trivy-scan.yml
├── 08-notifications/                 Slack via .post jobs
│   └── slack-notify.yml
├── 09-advanced/                      child pipelines, extends/include
│   ├── parent-pipeline.yml
│   ├── child-pipeline.yml
│   └── extends-and-include.yml
└── use-cases/                        end-to-end pipelines by tier
    ├── README.md
    ├── common/                       01-webapp-pages.yml
    │                                 02-docker-image-ci.yml
    │                                 03-scheduled-e2e.yml
    ├── intermediate/                 01-microservice-release.yml
    │                                 02-monorepo-changes.yml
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
| `<PLACEHOLDER>` | Value you MUST replace (group/repo, namespace, URL...) |
| `CHANGE ME` comment | Same idea where `<>` is awkward |
| `main` / `$CI_DEFAULT_BRANCH` | Rules use `$CI_DEFAULT_BRANCH` so main or master both work |
| `rules:` only (never `only:`/`except:`) | Modern syntax; the two styles cannot be mixed |
| Header comment | Purpose, how to use, prerequisites, key ideas |
| Pinned image versions | e.g. `node:20-alpine`, `docker:27`, `alpine:3.20` |

---

## Pipeline anatomy (quick reference)

```yaml
workflow:                            # should a PIPELINE be created at all?
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS
      when: never                    # avoid duplicate branch + MR pipelines
    - if: $CI_COMMIT_BRANCH
    - if: $CI_COMMIT_TAG

stages: [test, build, deploy]        # order; same-stage jobs run in parallel

default:                             # inherited by every job
  image: node:20-alpine
  before_script: [npm ci]
  retry:
    max: 1
    when: [runner_system_failure]

variables:                           # pipeline-wide env vars
  NPM_CONFIG_CACHE: "$CI_PROJECT_DIR/.npm"

cache:
  key:
    files: [package-lock.json]
  paths: [.npm/]

my-job:
  stage: test
  needs: [other-job]                 # DAG: start as soon as other-job passes
  script: [npm test]
  artifacts:
    when: always
    expire_in: 1 week
    paths: [reports/]
    reports:
      junit: reports/junit.xml
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
```

### Common rules conditions

| Condition | True when |
|-----------|-----------|
| `$CI_PIPELINE_SOURCE == "merge_request_event"` | MR pipeline |
| `$CI_PIPELINE_SOURCE == "schedule"` | scheduled pipeline |
| `$CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH` | default branch (works for main/master) |
| `$CI_COMMIT_BRANCH` | any branch push |
| `$CI_COMMIT_TAG =~ /^v\d+\.\d+\.\d+$/` | tag matching regex |
| `changes: [path/**/*]` | files changed (combine with `if:`; ANDed) |
| `when: manual` | play button; add `allow_failure: false` to block the pipeline |
| `when: never` | never add the job |

First matching rule wins. `rules` replaces the legacy `only`/`except`.

### Job outcomes (`when:`)

| Value | Job runs when |
|-------|---------------|
| `on_success` (default) | all previous jobs succeeded |
| `on_failure` | any previous job failed |
| `always` | always |
| `manual` | only when a user clicks play |
| `delayed` | after `start_in:` (e.g. `start_in: 30 minutes`) |
| `never` | never |

### Built-in variables you will use constantly

| Variable | Meaning |
|----------|---------|
| `CI_PROJECT_PATH`, `CI_PROJECT_ID`, `CI_PROJECT_URL` | Project identity |
| `CI_COMMIT_SHA`, `CI_COMMIT_SHORT_SHA`, `CI_COMMIT_REF_SLUG` | Commit identifiers |
| `CI_COMMIT_BRANCH`, `CI_COMMIT_TAG`, `CI_DEFAULT_BRANCH` | Ref info |
| `CI_PIPELINE_SOURCE`, `CI_PIPELINE_ID`, `CI_PIPELINE_URL` | Pipeline info |
| `CI_MERGE_REQUEST_IID` | MR number (MR pipelines only) |
| `CI_REGISTRY`, `CI_REGISTRY_IMAGE`, `CI_REGISTRY_USER`, `CI_REGISTRY_PASSWORD` | Container registry |
| `CI_JOB_TOKEN`, `CI_JOB_ID` | Per-job token / id |
| `CI_ENVIRONMENT_NAME`, `CI_ENVIRONMENT_URL` | Environment info |

### Passing data between jobs

| Mechanism | Scope | Notes |
|-----------|-------|-------|
| `artifacts: paths:` | job -> later stages / `needs` jobs | files; `expire_in` controls retention |
| `artifacts: reports: junit:` | MR test widget + pipeline tests tab | parsed by GitLab |
| `artifacts: reports: coverage_report:` | MR diff coverage | Cobertura or JaCoCo XML |
| `cache:` | same job across pipelines | keyed by `key:`; not for passing results |
| `dotenv` report | job -> later jobs as env vars | `artifacts: reports: dotenv: build.env` |
| `trigger:` child pipeline | parent -> child | variables from the trigger job |

---

## Image / tool checklist

| Image / command | Used by |
|-----------------|---------|
| `node:20-alpine`, `maven:3.9-eclipse-temurin-21`, `python:3.12-slim`, `golang:1.23-alpine` | `02-languages/` |
| `docker:27` + `docker:27-dind` service (`DOCKER_TLS_CERTDIR: "/certs"`) | `03-docker/`, `05-deploy/`, `use-cases/` |
| `postgres:16-alpine`, `redis:7-alpine` services | `03-docker/services-integration-test.yml` |
| `sonarsource/sonar-scanner-cli:11` | `04-testing-quality/sonarqube-quality.yml` |
| `alpine:3.20` + kubectl downloaded from `dl.k8s.io` | `05-deploy/k8s-deploy.yml`, `environment-promotion.yml` |
| `alpine:3.20` + `aws-cli` | `05-deploy/aws-s3-cloudfront.yml` |
| `registry.gitlab.com/gitlab-org/release-cli:latest` | `06-triggers/tag-release.yml`, `use-cases/advanced/02-*` |
| `aquasec/trivy:0.55.0` (with `entrypoint: [""]`) | `07-security/trivy-scan.yml`, `use-cases/common/02-*`, `use-cases/advanced/03-*` |
| `hashicorp/terraform:1.9.8` (with `entrypoint: [""]`) | `use-cases/intermediate/03-terraform-plan-apply.yml` |
| `anchore/syft:v1.10.0` (via `docker run`) + `cosign` binary | `use-cases/advanced/03-supply-chain-release.yml` |
| `kustomize` release tarball from GitHub | `use-cases/advanced/01-gitops-argocd-release.yml` |

---

## Accuracy notes & assumptions

- Syntax targets **GitLab 16+** (GitLab.com and recent self-managed releases):
  `rules:`, `needs:`, `parallel: matrix`, `id_tokens:`, `spec: inputs` (15.3+).
- `only:` / `except:` are intentionally not used anywhere - they are legacy.
- Secrets are never embedded: every file expects variables in
  *Settings -> CI/CD -> Variables*. `CI_REGISTRY_*` and `CI_JOB_TOKEN` are
  predefined, so registry workflows need no setup.
- Shell commands (`npm test`, `go build ./cmd/app`, artifact paths `dist/`,
  `reports/`) assume conventional project layouts - adjust to yours.
- Image tags are pinned on purpose; bump them deliberately.
- Protected environments and deployment approvals are **Premium** features;
  all files use the Free-tier pattern (manual play + protected variables).
- dind (`docker:27-dind`) works on GitLab.com SaaS runners out of the box; a
  self-hosted runner needs a privileged executor or a daemon-capable setup.

---

## Suggested next steps

- Copy this folder into a Git repo so you can version your own edits.
- Start with `01-basics/base-pipeline.yml`, then grow by pasting jobs from
  the other folders.
- Once two projects share the same YAML, move the templates into a central
  repo and use `include: project:` (see `09-advanced/extends-and-include.yml`).
