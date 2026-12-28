# CircleCI Use Cases - COMMON tier

Everyday configs that cover the most frequent needs. Each file is a
complete config: copy it to `.circleci/config.yml`.

| File | What it does |
|------|--------------|
| `01-webapp-cicd.yml` | Lint -> test -> build a Node web app (npm cache keyed by `package-lock.json`) -> persist `dist/` to the workspace -> a deploy job on `main` that attaches the workspace and runs using the `deploy-staging` context. |
| `02-docker-image-ci.yml` | Test -> a `machine` executor job builds the image tagged with the full commit SHA -> Trivy scans it (fails on HIGH/CRITICAL fixable CVEs) -> pushes to the registry with `latest` on `main` (pull requests build + scan only). |

## Prerequisites

`01-webapp-cicd.yml` needs the context `deploy-staging` (Org Settings ->
Contexts) with the deploy credentials your deploy script needs.
`02-docker-image-ci.yml` needs the context `registry` with `IMAGE_NAME`,
`REGISTRY_USER`, `REGISTRY_PASSWORD`, `REGISTRY_HOST`.

## Reuse

1. Copy the file to `.circleci/config.yml`.
2. Replace npm scripts, artifact paths and the deploy step
   (`./scripts/deploy.sh`).
3. Create the context named in the file header.

For the full tier overview (and what the next tier adds) read
`../README.md`.
