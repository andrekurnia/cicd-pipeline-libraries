# Jenkins Use Cases - ADVANCED tier

Pipelines for mature delivery setups. Builds on the patterns in
`../intermediate/`.

| File | What it does |
|------|--------------|
| `Jenkinsfile.advanced-gitops-release` | CI builds and pushes the image, commits the new tag into Kustomize overlays in a separate GitOps repo (staging automatically, production after approval). Argo CD syncs the cluster. |
| `Jenkinsfile.advanced-crossplatform-release` | Builds Go binaries on a matrix of OS/arch, computes SHA-256 checksums and creates a GitHub Release with all assets when a `v*` tag is pushed. |
| `Jenkinsfile.advanced-supply-chain-release` | On a `v*` tag: builds and pushes a multi-arch (amd64 + arm64) image with buildx, scans it with Trivy by digest, generates a Syft SPDX SBOM, signs + attests it with cosign, verifies the signature and archives the evidence. |

## Prerequisites

See each file's header comment (`PREREQUISITES`) for the credentials,
repos, agents and cluster access to create.

## Reuse

1. Copy the file to your repo as `Jenkinsfile`.
2. Replace every `CHANGE ME` / `<PLACEHOLDER>` value and the example shell
   commands.
3. Create the credentials / agents named in the file header.

For the full tier overview read `../README.md`.
