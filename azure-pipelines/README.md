# Azure Pipelines Library

A curated, copy-paste-ready collection of **Azure Pipelines configs**
(`azure-pipelines.yml`) organized by use case. Every file is heavily
commented, and every folder has a README explaining each file in plain
language.

> In a real repo the pipeline file lives at the repo root and is named
> `azure-pipelines.yml` (set as the pipeline's YAML path in the portal).

---

## How to use this library

1. **Find** the file matching your need (decision table below).
2. **Copy** it to `<your-repo>/azure-pipelines.yml`.
3. **Replace** every `CHANGE ME` value and `<PLACEHOLDER>` (registry, repo,
   service connection names, URLs, scripts).
4. **Create prerequisites in Azure DevOps**: service connections
   (Project Settings), variable groups / secret variables (Pipelines ->
   Library), Environments + approvals (Pipelines -> Environments).
5. **Push** - the pipeline runs on push/PR; manual runs with parameters are
   available via *Run pipeline*.

> Every file starts with a header comment: `FILE | PURPOSE | USE FOR |
> HOW TO | PREREQUISITES | KEY IDEAS`. Read that header first.

---

## Where to start - decision table

| I want to... | Open this file |
|--------------|----------------|
| Smallest complete lint/test/build pipeline | `01-basics/ci-minimal.yml` |
| Typed parameters, schedules (UTC), conditions | `01-basics/parameters-and-triggers.yml` |
| CI for Node.js / Java / Python / Go | `02-languages/nodejs.yml`, `java-maven.yml`, `python.yml`, `go.yml` |
| Build and push an image to ACR | `03-docker/build-push-acr.yml` |
| Integration tests with Postgres + Redis | `03-docker/services-integration-test.yml` |
| Run tests across many versions in parallel | `04-testing-quality/matrix-tests.yml` |
| Enforce a SonarQube quality gate | `04-testing-quality/sonarqube-quality.yml` |
| Deploy to Kubernetes (kubectl + rollback) | `05-deploy/k8s-deploy.yml` |
| Stage -> approval -> production | `05-deploy/environment-promotion.yml` |
| Release on tag push / chain pipelines | `06-triggers/tag-release-and-chaining.yml` |
| Handle secrets, secure files, OIDC | `07-security/secrets-and-service-connections.yml` |
| Send Slack notifications | `08-notifications/slack-notify.yml` |
| Reuse steps across pipelines | `09-advanced/pipeline-with-templates.yml` + `build-steps-template.yml` |
| Only build what changed in a monorepo | `use-cases/intermediate/02-monorepo-changes.yml` |
| Terraform plan/apply with an approval gate | `use-cases/intermediate/03-terraform-plan-apply.yml` |
| Nightly scheduled regression run | `use-cases/common/03-scheduled-e2e.yml` |
| Tag-driven cross-platform release | `use-cases/advanced/02-cross-platform-release.yml` |
| Supply-chain hardened image release (SBOM + signature) | `use-cases/advanced/03-supply-chain-release.yml` |
| Full real-world pipelines (common -> intermediate -> advanced) | `use-cases/` (start with its README) |

---

## Folder map

```
azure-pipelines/
├── README.md                          <- you are here
├── 01-basics/                         trigger, pool, steps, parameters
│   ├── ci-minimal.yml
│   └── parameters-and-triggers.yml
├── 02-languages/                      Node.js, Java (Maven), Python, Go
│   ├── nodejs.yml
│   ├── java-maven.yml
│   ├── python.yml
│   └── go.yml
├── 03-docker/                         ACR build/push + service containers
│   ├── build-push-acr.yml
│   └── services-integration-test.yml
├── 04-testing-quality/                matrix tests + SonarQube gate
│   ├── matrix-tests.yml
│   └── sonarqube-quality.yml
├── 05-deploy/                         kubernetes + environment promotion
│   ├── k8s-deploy.yml
│   └── environment-promotion.yml
├── 06-triggers/                       tag trigger + pipeline chaining
│   └── tag-release-and-chaining.yml
├── 07-security/                       secrets, secure files, service connections
│   └── secrets-and-service-connections.yml
├── 08-notifications/                  Slack after a run
│   └── slack-notify.yml
├── 09-advanced/                       templates
│   ├── build-steps-template.yml
│   └── pipeline-with-templates.yml
└── use-cases/                         end-to-end pipelines by tier
    ├── README.md
    ├── common/                        01-webapp-cicd.yml, 02-docker-image-ci.yml,
    │                                  03-scheduled-e2e.yml
    ├── intermediate/                  01-microservice-release.yml, 02-monorepo-changes.yml,
    │                                  03-terraform-plan-apply.yml
    └── advanced/                      01-gitops-release.yml, 02-cross-platform-release.yml,
                                       03-supply-chain-release.yml
```

---

## Pipeline anatomy (quick reference)

```yaml
name: My Pipeline

trigger:                     # CI: branch/path/tag includes & excludes
  branches: { include: [main] }
  tags: { include: ['v*'] }
pr:                          # PR validation (use `pr: none` to disable)
  branches: { include: [main] }
schedules:                   # cron in UTC
  - cron: '0 19 * * 0-4'

parameters:                  # typed UI inputs; ${{ parameters.x }}
  - name: env
    type: string
    default: staging
    values: [staging, production]

pool:
  vmImage: ubuntu-latest     # Microsoft-hosted agent

variables:                   # $(name) macros + $[ runtime ] expressions
  - group: my-secret-group   # variable group from Library
  nodeVersion: '20.x'

stages:
  - stage: Build
    jobs:
      - job: build
        steps:
          - task: NodeTool@0
            inputs: { versionSpec: $(nodeVersion) }
          - bash: npm ci && npm test
          - publish: $(Build.SourcesDirectory)/dist
            artifact: dist

  - stage: Deploy
    dependsOn: Build
    condition: succeeded()
    jobs:
      - deployment: deploy_staging
        environment: staging            # approvals live on the environment
        strategy:
          runOnce:
            deploy:
              steps:
                - download: current
                  artifact: dist
                - bash: ./scripts/deploy.sh staging
```

### Expression syntax (three kinds)

| Syntax | When evaluated | Example | Use for |
|--------|----------------|---------|---------|
| `${{ ... }}` | compile time (template) | `${{ parameters.env }}` | parameters, template expressions |
| `$(name)` | before the step runs (macro) | `$(Build.BuildId)` | variables in inputs/scripts |
| `$[ ... ]` | runtime (expression) | `$[ eq(variables['Build.SourceBranch'], 'refs/heads/main') ]` | conditions, dynamic values |

### Common conditions

| Condition | True when |
|-----------|-----------|
| `succeeded()` | all dependencies succeeded |
| `failed()` | any dependency failed |
| `always()` | always |
| `eq(variables['Build.Reason'], 'PullRequest')` | PR validation run |
| `eq(variables['Build.SourceBranch'], 'refs/heads/main')` | main branch |
| `startsWith(variables['Build.SourceBranch'], 'refs/tags/')` | tag push |
| `eq(variables['isTag'], 'True')` | runtime boolean variable |

### Built-in variables

| Variable | Meaning |
|----------|---------|
| `Build.SourceVersion` | commit SHA |
| `Build.SourceBranch` / `Build.SourceBranchName` | `refs/heads/main` / `main` |
| `Build.BuildId` / `Build.BuildNumber` | run id / display number |
| `Build.Reason` | `IndividualCI`, `PullRequest`, `Manual`, `Schedule`... |
| `Build.SourcesDirectory` | checkout folder |
| `Pipeline.Workspace` | where `download: current` puts artifacts |
| `System.TeamProject`, `System.CollectionUri` | org/project names for URLs |
| `System.AccessToken` | token for REST/git within the org (must be mapped via env) |

---

## Key tasks / setup checklist

| Task / resource | Used by |
|-----------------|---------|
| `NodeTool@0`, `GoTool@0`, `UsePythonVersion@0`, `JavaToolInstaller@0`, `Cache@2` | `02-languages/` |
| `Docker@2` (needs a Docker Registry service connection) | `03-docker/`, use cases |
| `resources: containers` + job `services:` | `03-docker/services-integration-test.yml` |
| `PublishTestResults@2`, `PublishCodeCoverageResults@2` | `02-languages/nodejs.yml` |
| `Maven@4`, `SonarQubePrepare/Analyze/Publish@6` | `02-languages/`, `04-testing-quality/` |
| `KubectlInstaller@0`, `deployment` jobs + Environments | `05-deploy/`, use cases |
| `DownloadSecureFile@1` | `07-security/` |
| Incoming webhook URL secret variable | `08-notifications/` |
| `- template:` / `extends:` | `09-advanced/` |

---

## Accuracy notes & assumptions

- Syntax targets current Azure DevOps Services (YAML pipelines). Some tasks
  (`SonarQube*@6`, `KubectlInstaller@0`, `Docker@2`) are built-in or come
  from the SonarSource extension (marketplace).
- Secrets are never hardcoded: the files read variables from variable
  groups / pipeline variables and map them into steps via `env:`.
- Service connections are named placeholders (`acr-service-connection`,
  `sonar-service-connection`) - create them with those names or update the
  variables.
- `ubuntu-latest` agents are assumed (bash steps). On Windows agents swap
  `bash:` for `pwsh:`/`script:`.
- Approvals are portal configuration (Environment -> Approvals and checks),
  not YAML - noted wherever an environment gate is used.
- Image/tool versions are pinned on purpose; bump deliberately.

---

## Suggested next steps

- Copy this folder into a Git repo so you can version your own edits.
- Start with `01-basics/ci-minimal.yml`, then grow by pasting in stages.
- When several pipelines share the same steps, move them into a template
  (`09-advanced/`) or a central template repo with `resources: repositories:`.
