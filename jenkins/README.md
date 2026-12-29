# Jenkinsfile Library

A curated, copy-paste-ready collection of **Declarative Pipeline** Jenkinsfiles
organized by use case. Every file is heavily commented, and every folder has
a README explaining each file in plain language.

---

## How to use this library

1. **Find** the file matching your need (see the decision table below).
2. **Copy** it into your repo root as `Jenkinsfile` (or keep the name and set
   *Script Path* in the job configuration to e.g. `ci/Jenkinsfile.nodejs`).
3. **Replace everything in `<ANGLE_BRACKETS>`** and the `CHANGE ME` markers,
   plus any `./scripts/*.sh` commands, with your real values.
4. **Create the Jenkins job** of the type named in the file header
   (Pipeline / Multibranch Pipeline / Pipeline script from SCM).
5. **Install the plugins** listed in the file header (also in the table below).

> Every Jenkinsfile starts with a header comment:
> `FILE | PURPOSE | USE FOR | TRIGGER | PLUGINS | BEFORE YOU RUN`.
> Read that header first - it tells you what the file needs.

---

## Where to start - decision table

| I want to... | Open this file |
|--------------|----------------|
| Test that a job/agent works | `01-basics/Jenkinsfile.minimal` |
| Build, test and archive any project | `01-basics/Jenkinsfile.build-test-package` |
| Let a human pick options before running | `01-basics/Jenkinsfile.parameters` |
| Build branches, PRs and tags differently | `01-basics/Jenkinsfile.multibranch` |
| CI for Node.js / Java / Python / Go | `02-languages/Jenkinsfile.*` |
| Build and push a Docker image | `03-docker/Jenkinsfile.docker-build-push` |
| Run builds inside a repo Dockerfile | `03-docker/Jenkinsfile.docker-agent` |
| Run integration tests with DB/queue services | `03-docker/Jenkinsfile.docker-compose` |
| Run test suites in parallel | `04-testing-quality/Jenkinsfile.parallel-tests` |
| Publish JUnit + coverage reports | `04-testing-quality/Jenkinsfile.coverage-reports` |
| Enforce SonarQube quality gate | `04-testing-quality/Jenkinsfile.sonarqube-quality-gate` |
| Deploy to Kubernetes (kubectl) / Helm | `05-deploy/Jenkinsfile.k8s-deploy` / `Jenkinsfile.helm-deploy` |
| Deploy to a VPS over SSH | `05-deploy/Jenkinsfile.ssh-deploy` |
| Sync a static site to S3 / CloudFront | `05-deploy/Jenkinsfile.aws-s3-sync` |
| Stage -> manual approval -> production | `05-deploy/Jenkinsfile.environment-promotion` |
| Run nightly on a schedule | `06-triggers/Jenkinsfile.cron-nightly` |
| Build on new commits without webhooks | `06-triggers/Jenkinsfile.poll-scm` |
| Chain build job -> deploy job | `06-triggers/Jenkinsfile.upstream-downstream` |
| Release when a git tag is pushed | `06-triggers/Jenkinsfile.tag-release` |
| Use credentials safely | `07-security/Jenkinsfile.credentials-patterns` |
| Scan for CVEs / secrets / misconfigs | `07-security/Jenkinsfile.trivy-scan` |
| Fail on vulnerable npm dependencies | `07-security/Jenkinsfile.dependency-audit` |
| Send Slack / email notifications | `08-notifications/Jenkinsfile.slack-notify` / `Jenkinsfile.email-notify` |
| Understand all `post` conditions | `08-notifications/Jenkinsfile.post-conditions` |
| Build a test grid (OS x version) | `09-advanced/Jenkinsfile.matrix-build` |
| Run on ephemeral Kubernetes pods | `09-advanced/Jenkinsfile.kubernetes-agent` |
| Only one deploy/migration at a time | `09-advanced/Jenkinsfile.lockable-resource` |
| Retry flaky steps / tolerate failures | `09-advanced/Jenkinsfile.retry-timeout-catch-error` |
| Reuse logic across repos (shared library) | `09-advanced/Jenkinsfile.using-shared-library` + `10-shared-library/` |
| Terraform plan/apply with an approval gate | `11-use-cases/intermediate/Jenkinsfile.intermediate-terraform-plan-apply` |
| Nightly scheduled regression run | `11-use-cases/common/Jenkinsfile.common-scheduled-e2e` |
| Supply-chain hardened image release (SBOM + signature) | `11-use-cases/advanced/Jenkinsfile.advanced-supply-chain-release` |
| Full real-world pipelines (common -> intermediate -> advanced) | `11-use-cases/` (start with its README) |

---

## Folder map

```
jenkins/
├── README.md                         <- you are here
├── 01-basics/                        core Declarative Pipeline templates
│   ├── Jenkinsfile.minimal
│   ├── Jenkinsfile.build-test-package
│   ├── Jenkinsfile.parameters
│   └── Jenkinsfile.multibranch
├── 02-languages/                     per-language CI pipelines
│   ├── Jenkinsfile.nodejs
│   ├── Jenkinsfile.java-maven
│   ├── Jenkinsfile.python
│   └── Jenkinsfile.go
├── 03-docker/                        build / run / test with Docker
│   ├── Jenkinsfile.docker-build-push
│   ├── Jenkinsfile.docker-agent
│   └── Jenkinsfile.docker-compose
├── 04-testing-quality/               parallel tests, reports, quality gates
│   ├── Jenkinsfile.parallel-tests
│   ├── Jenkinsfile.coverage-reports
│   └── Jenkinsfile.sonarqube-quality-gate
├── 05-deploy/                        deployment targets
│   ├── Jenkinsfile.k8s-deploy
│   ├── Jenkinsfile.helm-deploy
│   ├── Jenkinsfile.ssh-deploy
│   ├── Jenkinsfile.aws-s3-sync
│   └── Jenkinsfile.environment-promotion
├── 06-triggers/                      how builds start automatically
│   ├── Jenkinsfile.cron-nightly
│   ├── Jenkinsfile.poll-scm
│   ├── Jenkinsfile.upstream-downstream
│   └── Jenkinsfile.tag-release
├── 07-security/                      credentials + security gates
│   ├── Jenkinsfile.credentials-patterns
│   ├── Jenkinsfile.trivy-scan
│   └── Jenkinsfile.dependency-audit
├── 08-notifications/                 Slack / email / post blocks
│   ├── Jenkinsfile.slack-notify
│   ├── Jenkinsfile.email-notify
│   └── Jenkinsfile.post-conditions
├── 09-advanced/                      matrix, k8s agents, locks, error control
│   ├── Jenkinsfile.matrix-build
│   ├── Jenkinsfile.kubernetes-agent
│   ├── Jenkinsfile.lockable-resource
│   ├── Jenkinsfile.retry-timeout-catch-error
│   └── Jenkinsfile.using-shared-library
├── 10-shared-library/                the library side of shared libraries
│   ├── vars/notifySlack.groovy
│   └── README.md
└── 11-use-cases/                     end-to-end pipelines by difficulty tier
    ├── README.md
    ├── common/                       Jenkinsfile.common-webapp-cicd
    │                                 Jenkinsfile.common-docker-image-ci
    │                                 Jenkinsfile.common-scheduled-e2e
    ├── intermediate/                 Jenkinsfile.intermediate-microservice-release
    │                                 Jenkinsfile.intermediate-monorepo-changes
    │                                 Jenkinsfile.intermediate-terraform-plan-apply
    └── advanced/                     Jenkinsfile.advanced-gitops-release
                                      Jenkinsfile.advanced-crossplatform-release
                                      Jenkinsfile.advanced-supply-chain-release
```

Each numbered folder has its own `README.md` with a per-file explanation.

---

## Conventions used in every file

| Convention | Meaning |
|------------|---------|
| `<SOMETHING>` | Placeholder you MUST replace (repo URL, credential ID, bucket...) |
| `CHANGE ME` comment | Same idea, used in Groovy maps/strings where `<>` is awkward |
| `./scripts/*.sh` | Example commands - replace with your project's real commands |
| `main` branch | Change to `master`/`develop` if your repo uses those |
| Header comment | Purpose, trigger type, plugin list, prerequisites |
| `options { timeout, buildDiscarder, timestamps }` | Present in almost every file on purpose |

---

## Jenkinsfile anatomy (quick reference)

```groovy
pipeline {                              // Declarative Pipeline root - must be top level
    agent any                           // WHERE it runs (see agent types below)

    options {                           // pipeline-level settings
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '20'))
        disableConcurrentBuilds()
        timestamps()
    }

    parameters { string(name: 'BRANCH', defaultValue: 'main', description: '...') }
    triggers   { cron('H 2 * * *') }
    environment { APP_ENV = 'staging' }

    stages {                            // ordered list of stages
        stage('Build') {
            when { branch 'main' }      // optional condition
            steps { sh './scripts/build.sh' }
        }
    }

    post {                              // runs after all stages
        always  { cleanWs() }
        failure { echo 'failed' }
    }
}
```

### Agent types

| Syntax | Meaning |
|--------|---------|
| `agent any` | Any available agent |
| `agent { label 'linux' }` | Agent with that label |
| `agent { docker { image 'node:20' } }` | Ephemeral Docker container (Docker Pipeline plugin) |
| `agent { dockerfile { dir 'docker'; filename 'Dockerfile.ci' } }` | Container built from repo Dockerfile |
| `agent { kubernetes { yaml '''...''' } }` | Ephemeral Kubernetes pod (Kubernetes plugin) |
| `agent none` | Opt out at top level; each stage declares its own |

### Common `when` conditions

| Condition | True when |
|-----------|-----------|
| `branch 'main'` | Multibranch: building branch `main` |
| `changeRequest()` | Building a pull/merge request |
| `buildingTag()` / `tag "v*"` | Building a tag / tag matching glob |
| `expression { return params.X }` | Your Groovy expression is true |
| `environment name: 'E', value: 'prod'` | Env var equals value |
| `allOf { ... }` / `anyOf { ... }` / `not { ... }` | Boolean combinations |

Add `beforeAgent true` inside `when` to skip agent allocation entirely when
the condition is false.

### Groovy string quoting (the #1 source of bugs)

| Style | Expands | Use for |
|-------|---------|---------|
| `'single'` | nothing | Shell commands where the SHELL reads `$VAR` |
| `"double"` | Groovy `${env.X}` / `${params.X}` | Building strings from Groovy values |
| `'''triple single'''` | nothing | Multi-line shell scripts, email-ext bodies |
| `"""triple double"""` | Groovy | Multi-line strings with interpolation |

Rule: `sh 'echo $FOO'` -> shell expands `FOO`; `sh "echo ${env.FOO}"` -> Groovy
expands before the shell runs. Backslashes inside triple-quoted Groovy
strings are passed through literally to the shell.

### Built-in control steps

| Step | Effect |
|------|--------|
| `error('msg')` | Abort the build as FAILURE |
| `unstable('msg')` | Mark build UNSTABLE and continue |
| `retry(3) { }` | Re-run block on failure, up to 3 attempts |
| `timeout(time: 5, unit: 'MINUTES') { }` | Abort block after duration |
| `catchError(buildResult: 'UNSTABLE') { }` | Continue pipeline, worsen result |
| `stash` / `unstash` | Share files between stages/workspaces |
| `archiveArtifacts` / `junit` | Persist artifacts / publish test results |

### Useful environment variables

| Variable | Meaning |
|----------|---------|
| `BUILD_NUMBER`, `BUILD_URL`, `JOB_NAME`, `WORKSPACE` | Always available |
| `NODE_NAME` | Agent the build runs on |
| `BRANCH_NAME`, `CHANGE_ID`, `CHANGE_TARGET`, `TAG_NAME` | Multibranch jobs only |
| `currentBuild.currentResult` | Result so far (`SUCCESS`/`UNSTABLE`/`FAILURE`/`ABORTED`) |
| `currentBuild.description` / `displayName` | Build page metadata (set inside `script { }`) |

---

## Plugin checklist

Install via *Manage Jenkins -> Plugins*. "Bundled" needs no action.

| Plugin | Needed by |
|--------|-----------|
| Pipeline (workflow-aggregator) | everything (usually preinstalled) |
| JUnit (bundled) | `junit` steps |
| Credentials Binding (bundled) | `withCredentials`, `credentials()` |
| Git | checkout, `pollSCM` |
| Docker Pipeline | `agent { docker }`, `docker.build/withRegistry` |
| GitHub / GitLab Branch Source | Multibranch pipelines |
| Timestamper | `options { timestamps() }` |
| Workspace Cleanup | `cleanWs()` |
| SSH Agent | `sshagent(...)` |
| Kubernetes | `agent { kubernetes { } }` |
| Lockable Resources | `lock(...)` |
| JaCoCo | `jacoco` step |
| HTML Publisher | `publishHTML` |
| SonarQube Scanner | `withSonarQubeEnv` / `waitForQualityGate` |
| Slack Notification | `slackSend` |
| Email Extension | `emailext` |
| AWS Credentials | `AmazonWebServicesCredentialsBinding` |
| Warnings Next Generation | `recordIssues` + `sarif(...)` |
| Shared library `company-ci-lib` | `09-advanced/Jenkinsfile.using-shared-library` |

---

## Accuracy notes & assumptions

- All files target **Declarative Pipeline** syntax valid on current Jenkins
  LTS releases (2.4xx+). Scripted-pipeline-only syntax is used only inside
  `script { }` blocks where unavoidable.
- Steps that come from plugins (`docker.*`, `slackSend`, `emailext`, `lock`,
  `recordIssues`, `jacoco`, `publishHTML`, `sshagent`, `waitForQualityGate`)
  require the plugin listed in each file's header - names and parameters match
  those plugins' documented pipeline steps.
- Deployment examples assume Linux agents with `kubectl`, `helm`, `aws`,
  `ssh`/`rsync` or `docker` installed where noted in each header.
- `./scripts/*.sh`, artifact paths (`dist/**`, `target/*.jar`) and branch
  name `main` are intentional placeholders for your project layout.
- Container image tags (e.g. `node:20-alpine`, `aquasec/trivy:0.55.0`) are
  pinned for reproducibility; bump them when you upgrade.

---

## Suggested next steps

- Copy this folder into a Git repo so you can version your own edits.
- Start by running `01-basics/Jenkinsfile.minimal`, then grow a pipeline by
  pasting in the stages you need from the other folders.
- Convert repeated logic into a shared library (see `10-shared-library/`).
