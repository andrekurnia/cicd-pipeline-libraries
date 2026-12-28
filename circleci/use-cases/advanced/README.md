# CircleCI Use Cases - ADVANCED tier

Configs for mature delivery setups. Builds on the patterns in
`../intermediate/`.

| File | What it does |
|------|--------------|
| `01-gitops-release.yml` | Test -> build & push the image (short-SHA tag) -> a reusable, parameterised `bump-overlay` job clones the separate GitOps repo, runs `kustomize edit set image` on the overlay and pushes the commit. `bump-staging` runs automatically; `bump-production` waits behind a `hold` approval. Argo CD syncs the cluster. |
| `02-cross-platform-release.yml` | Tag-only workflow (`v1.4.0` style tags) -> a workflow matrix cross-compiles 6 Go binaries (linux/darwin/windows x amd64/arm64), each persisted to its own workspace folder -> the release job installs pinned `gh`, writes `checksums.txt` and creates the GitHub Release with every binary. |

## Prerequisites

- Context `gitops` with: `GITOPS_TOKEN` (write access to the GitOps repo),
  `GITOPS_USER`, `GITOPS_REPO` (https URL without credentials),
  `IMAGE_NAME`, `REGISTRY_USER`, `REGISTRY_PASSWORD`, `REGISTRY_HOST`.
- GitOps repo layout: `overlays/staging/kustomization.yml` and
  `overlays/production/kustomization.yml` with an `images:` entry named
  like `IMAGE_NAME`.
- An Argo CD Application on the GitOps repo with auto-sync.
- For `02-cross-platform-release.yml`: context `release` with
  `GITHUB_TOKEN` (repo scope on the target GitHub repo), and replace
  `<OWNER>/<REPO>` in the release step.

## Reuse

1. Copy the file to `.circleci/config.yml`.
2. Replace `IMAGE_NAME`, `GITOPS_REPO`, token/context and overlay folders.
3. Create the `gitops` context above.

For the full tier overview read `../README.md`.
