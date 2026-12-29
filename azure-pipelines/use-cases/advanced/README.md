# Azure Pipelines Use Cases - ADVANCED tier

Pipelines for mature delivery setups. Builds on the patterns in
`../intermediate/`.

| File | What it does |
|------|--------------|
| `01-gitops-release.yml` | Test -> build & push the image to ACR (commit SHA tag) -> a bash step clones the separate GitOps repo, runs `kustomize edit set image` on an overlay and pushes the commit. Staging bumps automatically on `main`; production is a `deployment` job behind the `production` environment so it waits for approval. Argo CD / Flux syncs the cluster. |
| `02-cross-platform-release.yml` | Tag-only trigger (`v*`) -> a matrix job cross-compiles 4 Go binaries (GOOS/GOARCH) and publishes one artifact per target -> a release job runs `download: current`, writes `checksums.txt` and calls `gh release create --generate-notes` with every binary. |
| `03-supply-chain-release.yml` | Tag-only trigger (`v*`) -> `Docker@2` login -> `docker buildx` builds and pushes a multi-arch (amd64 + arm64) image, captures the digest into a job variable -> Trivy scans the image by digest -> Syft writes an SPDX SBOM -> cosign signs, attaches the SBOM as an attestation and verifies the signature -> SBOM and build metadata are published as artifacts. |

## Prerequisites

- Service connection `acr-service-connection`.
- Secret variable `GITOPS_TOKEN` (token with push rights on the GitOps
  repo), mapped via `env:`.
- GitOps repo layout: `overlays/staging/kustomization.yml` and
  `overlays/production/kustomization.yml` with an `images:` entry named
  like your image.
- An Argo CD Application with auto-sync on the GitOps repo.
- For `03-supply-chain-release.yml`: secret pipeline variables
  `COSIGN_PRIVATE_KEY_B64`, `COSIGN_PUBLIC_KEY_B64` (base64 of `cosign.key`
  and `cosign.pub`) and `COSIGN_PASSWORD`; set the registry/repository
  variables at the top of the file.

See the file header for the exact details.

## Reuse

1. Copy the file to `azure-pipelines.yml`.
2. Replace registry, repository, `GITOPS_REPO_URL` and overlay folders.
3. Create the service connection, variables and environment above.

For the full tier overview read `../README.md`.
