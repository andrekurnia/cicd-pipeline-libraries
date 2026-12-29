# GitLab CI Use Cases - ADVANCED tier

Pipelines for mature delivery setups. Builds on the patterns in
`../intermediate/`.

| File | What it does |
|------|--------------|
| `01-gitops-argocd-release.yml` | CI builds and pushes the image, then a hidden `.gitops_update` template clones the GitOps repo, runs `kustomize edit set image` on the overlay and pushes the commit (`bump-staging` automatic, `bump-production` manual). Argo CD syncs the cluster. |
| `02-cross-platform-release.yml` | On a `v*` tag, builds Go binaries with a `parallel: matrix:` (3 OS x 2 arch), then a release job writes `sha256sums.txt` and creates a GitLab Release with `release:` + 7 asset links. |
| `03-supply-chain-release.yml` | On a `vX.Y.Z` tag: `docker:27` + DinD builds and pushes a multi-arch (amd64 + arm64) image with buildx, publishes the digest as a dotenv artifact, Trivy scans it by digest, Syft writes an SPDX SBOM, and cosign signs, attests and verifies the image. |

## Prerequisites

See each file's header comment (`PREREQUISITES`) for the GitOps project
token, GitLab Release CLI / `release-cli` image and protected variables.

## Reuse

1. Copy the file to `.gitlab-ci.yml`.
2. Replace every `CHANGE ME` / `<PLACEHOLDER>` value and the example shell
   commands.
3. Create the CI/CD variables described in the file header.

For the full tier overview read `../README.md`.
