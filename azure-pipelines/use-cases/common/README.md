# Azure Pipelines Use Cases - COMMON tier

Everyday pipelines that cover the most frequent needs. Each file is a
complete pipeline: copy it to the repo root as `azure-pipelines.yml`.

| File | What it does |
|------|--------------|
| `01-webapp-cicd.yml` | Lint -> test -> build a Node web app -> publish the `dist` artifact -> a Deploy stage on `main` downloads the same artifact and runs in the `staging` environment. Pull requests and feature branches test + build only. |
| `02-docker-image-ci.yml` | Test -> `Docker@2` builds the image (commit-SHA tag, no push) -> Trivy scans it (fails on HIGH/CRITICAL fixable CVEs) -> `Docker@2` pushes the already-built image to ACR (skipped on pull requests). |

## Prerequisites

None for build/test. For the deploy stage, create an Environment named
`staging` (Pipelines -> Environments -> New environment) and replace the
example deploy step with your real deployment. For `02-docker-image-ci.yml`
create the service connection `acr-service-connection` (Docker Registry ->
ACR) and replace the registry/repository names.

## Reuse

1. Copy the file to `azure-pipelines.yml`.
2. Replace every `CHANGE ME` / `<PLACEHOLDER>` value, the npm scripts and
   the deploy command.
3. Create the Environment named in the file header.

For the full tier overview (and what the next tier adds) read
`../README.md`.
