# 11 - Use Cases (common -> intermediate -> advanced)

End-to-end pipelines you can copy as a **starting point for a real project**.
Each tier builds on the previous one, adding the pieces teams usually need
next. Everything is self-contained and heavily commented.

## Tiers

| Tier | Files | What you learn / get |
|------|-------|----------------------|
| **common** | `common/Jenkinsfile.common-webapp-cicd`<br>`common/Jenkinsfile.common-docker-image-ci`<br>`common/Jenkinsfile.common-scheduled-e2e` | The three pipelines that cover most projects: app CI/CD to staging, a secure container-image pipeline, and a cron-scheduled E2E regression run. |
| **intermediate** | `intermediate/Jenkinsfile.intermediate-microservice-release`<br>`intermediate/Jenkinsfile.intermediate-monorepo-changes`<br>`intermediate/Jenkinsfile.intermediate-terraform-plan-apply` | Production-grade release flow (staging -> approval -> prod -> auto-rollback -> Slack), change-based builds for monorepos, and Terraform plan/apply behind a manual approval gate. |
| **advanced** | `advanced/Jenkinsfile.advanced-gitops-release`<br>`advanced/Jenkinsfile.advanced-crossplatform-release`<br>`advanced/Jenkinsfile.advanced-supply-chain-release` | GitOps release (CI commits manifests, Argo CD deploys), tag-driven multi-platform release with checksums, and a supply-chain hardened multi-arch image release (scan + SBOM + cosign signing). |

## How to reuse a use case

1. Copy the file into your repo as `Jenkinsfile` (keep the folder path only
   in this library).
2. Replace every `CHANGE ME` value and `<PLACEHOLDER>`.
3. Implement the `./scripts/*.sh` commands it calls with your real tooling.
4. Create the Jenkins job type named in the file header:
   - **Multibranch Pipeline** for webapp-cicd, monorepo-changes,
     crossplatform-release, terraform-plan-apply, supply-chain-release
     (they use `branch`, `changeset`, `buildingTag`). For
     supply-chain-release enable tag discovery; for scheduled-e2e see the
     next bullet.
   - **Pipeline** for docker-image-ci, microservice-release, gitops-release,
     scheduled-e2e (the cron trigger lives in the Jenkinsfile, so a plain
     Pipeline job is enough).
5. Create the credentials listed in each file header.

## What changes between tiers

```
COMMON
  webapp-cicd          lint -> test -> build -> deploy staging (main only)
  docker-image-ci      test -> trivy scan -> build -> push (sha tag + latest)
  scheduled-e2e        cron -> docker compose services -> migrate/seed -> E2E -> junit + Slack on failure

INTERMEDIATE
  + docker build/push        (image pipeline inside the release)
  + kubectl staging + smoke  (real environment gate)
  + manual approval          (input directive, release-managers group)
  + production deploy        (same artifact that passed staging)
  + auto-rollback            (rollout undo when production fails)
  + Slack notification       (post success/failure)
  + monorepo changesets      (only build what changed)
  + terraform plan/apply     (stash tfplan, apply the reviewed plan on main only)

ADVANCED
  + GitOps handoff           (kustomize bump committed by CI; Argo CD syncs)
  + multi-platform matrix    (three OS agents build in parallel)
  + tag-triggered release    (buildingTag(), stash-per-cell, checksums, gh release)
  + supply-chain release     (multi-arch buildx, trivy, syft SBOM, cosign sign/attest/verify)
```

## Which use case should I start from?

| Situation | Start with |
|-----------|------------|
| Ordinary web/app repo | `common-webapp-cicd` |
| Kubernetes service that needs image + release flow | `common-docker-image-ci` -> `intermediate-microservice-release` |
| Nightly end-to-end test suite against real services | `common-scheduled-e2e` |
| Monorepo with several services | `intermediate-monorepo-changes` |
| Infrastructure as code (Terraform) repo | `intermediate-terraform-plan-apply` |
| GitOps shop (Argo CD / Flux) | `intermediate-microservice-release` minus kubectl + `advanced-gitops-release` |
| Open-source style multi-OS releases | `advanced-crossplatform-release` |
| Hardened container release (SBOM + signature) | `advanced-supply-chain-release` |

The same tiers exist for the other tools in this library:
`github-actions/use-cases/`, `gitlab-ci/use-cases/`, `azure-pipelines/use-cases/`
and `circleci/use-cases/`.
