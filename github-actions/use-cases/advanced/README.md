# GitHub Actions Use Cases - ADVANCED tier

Workflows for mature delivery setups. Builds on the patterns in
`../intermediate/`.

| File | What it does |
|------|--------------|
| `01-gitops-argocd-release.yml` | CI builds and pushes the image, then commits the new tag into Kustomize overlays in a separate GitOps repo (`bump-staging` automatically, `bump-production` behind the `production` environment + `promote` input). Argo CD syncs the cluster. |
| `02-cross-platform-release.yml` | On a `v*` tag push, builds Go binaries on a 4-entry OS/arch matrix, uploads them as artifacts, then a release job downloads all of them, writes `checksums.txt` and runs `gh release create --generate-notes`. |
| `03-supply-chain-release.yml` | On a `v*` tag push, builds and pushes a multi-arch (linux/amd64 + linux/arm64) image, scans it with Trivy by digest (fails on HIGH/CRITICAL), generates a Syft SPDX SBOM, signs + attests the image with cosign, verifies the signature and uploads the SBOM as a build artifact. |

## Prerequisites

See each file's header comment (`PREREQUISITES`) for secrets, environments,
the GitOps repo layout and permissions.

## Reuse

1. Copy the file to `.github/workflows/<name>.yml`.
2. Replace every `CHANGE ME` / `<PLACEHOLDER>` value and the example shell
   commands.
3. Create the secrets / environments described in the file header.

For the full tier overview read `../README.md`.
