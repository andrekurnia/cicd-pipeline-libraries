# Azure Pipelines Use Cases - ADVANCED tier

Pipelines for mature delivery setups. Builds on the patterns in
`../intermediate/`.

| File | What it does |
|------|--------------|
| `01-gitops-release.yml` | Test -> build & push the image to ACR (commit SHA tag) -> a bash step clones the separate GitOps repo, runs `kustomize edit set image` on an overlay and pushes the commit. Staging bumps automatically on `main`; production is a `deployment` job behind the `production` environment so it waits for approval. Argo CD / Flux syncs the cluster. |

## Prerequisites

- Service connection `acr-service-connection`.
- Secret variable `GITOPS_TOKEN` (token with push rights on the GitOps
  repo), mapped via `env:`.
- GitOps repo layout: `overlays/staging/kustomization.yml` and
  `overlays/production/kustomization.yml` with an `images:` entry named
  like your image.
- An Argo CD Application with auto-sync on the GitOps repo.

See the file header for the exact details.

## Reuse

1. Copy the file to `azure-pipelines.yml`.
2. Replace registry, repository, `GITOPS_REPO_URL` and overlay folders.
3. Create the service connection, variables and environment above.

For the full tier overview read `../README.md`.
