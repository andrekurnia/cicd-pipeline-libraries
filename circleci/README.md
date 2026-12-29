# CircleCI Config Library

A curated, copy-paste-ready collection of **CircleCI configs**
(`.circleci/config.yml`) organized by use case. Every file is heavily
commented, and every folder has a README explaining each file in plain
language.

> In a real repo the config lives at `.circleci/config.yml`.

---

## How to use this library

1. **Find** the file matching your need (decision table below).
2. **Copy** it to `<your-repo>/.circleci/config.yml`.
3. **Replace** every `CHANGE ME` value and `<PLACEHOLDER>` (registry, repo,
   image, namespaces, context names, URLs, scripts).
4. **Create contexts / env vars** (Org Settings -> Contexts, Project
   Settings -> Environment Variables) named in each file header; restrict
   contexts under each context's Security tab.
5. **Push** and watch the workflow; validate locally with
   `circleci config validate` (needs the CircleCI CLI).

> Every file starts with a header comment: `FILE | PURPOSE | USE FOR |
> HOW TO | PREREQUISITES | KEY IDEAS`. Read that header first.

---

## Where to start - decision table

| I want to... | Open this file |
|--------------|----------------|
| Smallest complete lint/test/build pipeline | `01-basics/config-minimal.yml` |
| Parameters, conditional jobs, filters, schedules | `01-basics/parameters-and-triggers.yml` |
| CI for Node.js / Java / Python / Go | `02-languages/nodejs.yml`, `java-maven.yml`, `python.yml`, `go.yml` |
| Build and push a Docker image | `03-docker/build-push.yml` |
| Run tests on several Node versions + Postgres | `04-testing-quality/matrix-tests.yml` |
| Deploy to Kubernetes with approval gate | `05-deploy/k8s-deploy.yml` |
| Understand contexts and secrets | `07-security/secrets-and-contexts.yml` |
| Create a GitHub Release on tag push | `06-triggers/tag-release.yml` |
| Send Slack notifications | `08-notifications/slack-notify.yml` |
| Reuse executors and commands | `09-advanced/reusable-config.yml` |
| Only build what changed in a monorepo | `use-cases/intermediate/02-monorepo-changes.yml` |
| Terraform plan/apply with an approval gate | `use-cases/intermediate/03-terraform-plan-apply.yml` |
| Nightly scheduled regression run | `use-cases/common/03-scheduled-e2e.yml` |
| Tag-driven cross-platform release | `use-cases/advanced/02-cross-platform-release.yml` |
| Supply-chain hardened image release (SBOM + signature) | `use-cases/advanced/03-supply-chain-release.yml` |
| Full real-world pipelines (common -> intermediate -> advanced) | `use-cases/` (start with its README) |

---

## Folder map

```
circleci/
├── README.md                           <- you are here
├── 01-basics/                          jobs, workflows, parameters, schedules
│   ├── config-minimal.yml
│   └── parameters-and-triggers.yml
├── 02-languages/                       Node.js, Java (Maven), Python, Go
│   ├── nodejs.yml
│   ├── java-maven.yml
│   ├── python.yml
│   └── go.yml
├── 03-docker/                          docker build/push (machine executor)
│   └── build-push.yml
├── 04-testing-quality/                 matrix + service containers
│   └── matrix-tests.yml
├── 05-deploy/                          k8s deploy + hold approval gate
│   └── k8s-deploy.yml
├── 06-triggers/                        tag-driven release
│   └── tag-release.yml
├── 07-security/                        contexts, env vars, OIDC notes
│   └── secrets-and-contexts.yml
├── 08-notifications/                   Slack on success / failure
│   └── slack-notify.yml
├── 09-advanced/                        executors, commands, orbs
│   └── reusable-config.yml
└── use-cases/                          end-to-end configs by tier
    ├── README.md
    ├── common/                         01-webapp-cicd.yml, 02-docker-image-ci.yml,
    │                                   03-scheduled-e2e.yml
    ├── intermediate/                   01-microservice-release.yml, 02-monorepo-changes.yml,
    │                                   03-terraform-plan-apply.yml
    └── advanced/                       01-gitops-release.yml, 02-cross-platform-release.yml,
                                        03-supply-chain-release.yml
```

---

## Config anatomy (quick reference)

```yaml
version: 2.1

parameters:                        # pipeline params, read with << pipeline.parameters.x >>
  env:
    type: enum
    enum: [staging, production]
    default: staging

executors:                         # reusable containers/VM definitions
  node:
    docker:
      - image: cimg/node:20.11

commands:                          # reusable step sequences
  install_deps:
    steps:
      - restore_cache:
          keys: [deps-{{ checksum "package-lock.json" }}]
      - run: npm ci
      - save_cache:
          key: deps-{{ checksum "package-lock.json" }}
          paths: [~/.npm, node_modules]

jobs:                              # WHAT runs
  test:
    parameters:
      node-version: { type: string, default: "20.11" }
    executor: node
    steps:
      - checkout
      - install_deps
      - run: npm test
      - store_test_results: { path: reports/ }

workflows:                         # ORDER + triggers; jobs not listed never run
  ci:
    jobs:
      - test:
          matrix:                  # expand one job into many
            parameters:
              node-version: ["18.20", "20.11", "22.4"]
      - hold:
          type: approval           # manual approval gate
          requires: [test]
      - deploy:
          requires: [hold]
          context: deploy-staging  # inject context env vars
          filters:
            branches: { only: [main] }
            tags: { ignore: /.*/ }
    triggers:
      - schedule:
          cron: "0 19 * * 0-4"     # UTC
          filters:
            branches: { only: [main] }
```

### Syntax cheat sheet

| Construct | Meaning |
|-----------|---------|
| `<< pipeline.parameters.x >>` | pipeline parameter (chosen at run start) |
| `<< parameters.x >>` | job/command/executor parameter |
| `{{ checksum "file" }}` | cache key from a file's checksum |
| `requires: [job]` | run after `job` succeeded |
| `type: approval` job | pause workflow for manual approval |
| `when: << pipeline.parameters.x >>` / `always` / `on_success` / `on_fail` | condition / status on a workflow job |
| `filters: branches/tags: only/ignore` | regex include/exclude per job |
| `context: name` | attach an org context's env vars to the job |
| `machine: image: ubuntu-2204:current` | full VM executor (Docker available) |

### Environment variables you will use constantly

| Variable | Meaning |
|----------|---------|
| `CIRCLE_SHA1` | full commit SHA |
| `CIRCLE_BRANCH` / `CIRCLE_TAG` | branch or tag name (empty when not applicable) |
| `CIRCLE_BUILD_NUM` / `CIRCLE_WORKFLOW_ID` / `CIRCLE_BUILD_URL` | run identifiers |
| `CIRCLE_JOB` / `CIRCLE_JOB_ID` | current job name / id |
| `CIRCLE_PULL_REQUEST` | PR URL when running for a PR |
| `CIRCLE_WORKING_DIRECTORY`, `CIRCLE_WORKFLOW_WORKSPACE_ID` | paths/ids |
| `CIRCLE_OIDC_TOKEN_V2` | short-lived OIDC token (when OIDC enabled) |

---

## Executor / image checklist

| Image / tool | Used by |
|--------------|---------|
| `cimg/node:20.11` (and `18.20`, `22.4` in matrix) | `01-basics/`, `02-languages/nodejs.yml`, `04-testing-quality/`, use cases |
| `cimg/openjdk:21.0.5` | `02-languages/java-maven.yml` |
| `cimg/python:3.12.5` | `02-languages/python.yml` |
| `cimg/go:1.23.1` | `02-languages/go.yml`, `use-cases/advanced/02-cross-platform-release.yml` |
| `cimg/base:current` | deploy / notify / release / detect jobs |
| `cimg/postgres:16.4` (secondary container) | `04-testing-quality/matrix-tests.yml` |
| `machine: image: ubuntu-2204:current` | `03-docker/build-push.yml`, `use-cases/common/02-docker-image-ci.yml`, use-case image/first jobs |
| `mcr.microsoft.com/playwright:v1.47.0-jammy` | `01-basics/parameters-and-triggers.yml` (e2e example) |
| `aquasec/trivy:0.55.0` (docker run) | `use-cases/common/02-docker-image-ci.yml`, `use-cases/advanced/03-supply-chain-release.yml` |
| `anchore/syft:v1.10.0` (docker run) | `use-cases/advanced/03-supply-chain-release.yml` |
| Terraform 1.9.8, `cosign` v2.4.1 (pinned binaries installed in the job) | `use-cases/intermediate/03-terraform-plan-apply.yml`, `use-cases/advanced/03-supply-chain-release.yml` |
| `kubectl` v1.30.4, `kustomize` v5.4.3, `gh` v2.54.0 | deploy / gitops / tag-release / cross-platform jobs (installed pinned) |

---

## Accuracy notes & assumptions

- Config is `version: 2.1`; no orbs are required anywhere (a few orbs are
  mentioned in comments only, with placeholder versions so files stay
  self-contained).
- No deprecated `setup_remote_docker`: Docker builds use the `machine`
  executor (`ubuntu-2204:current`). `cimg/*` images are CircleCI's current
  official images.
- Secrets are never embedded: files read env vars from contexts/project
  settings, and the context names (`deploy-staging`, `registry`, `release`,
  `kube-staging`, `kube-production`, `notify`, `gitops`, `terraform`,
  `ci-secrets`) are placeholders to create in the org.
- Context-defined variables like `NAMESPACE`, `K8S_DEPLOYMENT`, `IMAGE_NAME`
  must exist in the relevant context - listed in each file header.
- Shell commands (`npm test`, `./scripts/deploy.sh`, artifact paths `dist/`,
  `reports/`) assume conventional layouts.
- Schedules use config-level `triggers: - schedule:` (UTC cron); the older
  UI/API scheduled pipelines still work and produce the same runs.
- `when: on_fail` / `on_success` are workflow status strings; `when:` with a
  logic statement is the conditional form - not to be confused.

---

## Suggested next steps

- Copy this folder into a Git repo so you can version your own edits.
- Start with `01-basics/config-minimal.yml`, then grow with the building
  blocks from the other folders.
- When several projects share jobs, promote `commands:`/`executors:` into a
  private orb (see `09-advanced/README.md`).
