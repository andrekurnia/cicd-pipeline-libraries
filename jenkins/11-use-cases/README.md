# 11 - Use Cases (common -> intermediate -> advanced)

End-to-end pipelines you can copy as a **starting point for a real project**.
Each tier builds on the previous one, adding the pieces teams usually need
next. Everything is self-contained and heavily commented.

## Tiers

| Tier | Files | What you learn / get |
|------|-------|----------------------|
| **common** | `common/Jenkinsfile.common-webapp-cicd`<br>`common/Jenkinsfile.common-docker-image-ci` | The two pipelines that cover most projects: app CI/CD to staging, and a secure container-image pipeline. |
| **intermediate** | `intermediate/Jenkinsfile.intermediate-microservice-release`<br>`intermediate/Jenkinsfile.intermediate-monorepo-changes` | Production-grade release flow (staging -> approval -> prod -> auto-rollback -> Slack) and change-based builds for monorepos. |
| **advanced** | `advanced/Jenkinsfile.advanced-gitops-release`<br>`advanced/Jenkinsfile.advanced-crossplatform-release` | GitOps release (CI commits manifests, Argo CD deploys) and tag-driven multi-platform release with checksums. |

## How to reuse a use case

1. Copy the file into your repo as `Jenkinsfile` (keep the folder path only
   in this library).
2. Replace every `CHANGE ME` value and `<PLACEHOLDER>`.
3. Implement the `./scripts/*.sh` commands it calls with your real tooling.
4. Create the Jenkins job type named in the file header:
   - **Multibranch Pipeline** for webapp-cicd, monorepo-changes,
     crossplatform-release (they use `branch`, `changeset`, `buildingTag`).
   - **Pipeline** for docker-image-ci, microservice-release, gitops-release.
5. Create the credentials listed in each file header.

## What changes between tiers

```
COMMON
  webapp-cicd          lint -> test -> build -> deploy staging (main only)
  docker-image-ci      test -> trivy scan -> build -> push (sha tag + latest)

INTERMEDIATE
  + docker build/push        (image pipeline inside the release)
  + kubectl staging + smoke  (real environment gate)
  + manual approval          (input directive, release-managers group)
  + production deploy        (same artifact that passed staging)
  + auto-rollback            (rollout undo when production fails)
  + Slack notification       (post success/failure)
  + monorepo changesets      (only build what changed)

ADVANCED
  + GitOps handoff           (kustomize bump committed by CI; Argo CD syncs)
  + multi-platform matrix    (three OS agents build in parallel)
  + tag-triggered release    (buildingTag(), stash-per-cell, checksums, gh release)
```

## Which use case should I start from?

| Situation | Start with |
|-----------|------------|
| Ordinary web/app repo | `common-webapp-cicd` |
| Kubernetes service that needs image + release flow | `common-docker-image-ci` -> `intermediate-microservice-release` |
| Monorepo with several services | `intermediate-monorepo-changes` |
| GitOps shop (Argo CD / Flux) | `intermediate-microservice-release` minus kubectl + `advanced-gitops-release` |
| Open-source style multi-OS releases | `advanced-crossplatform-release` |

The same tiers exist for the other tools in this library:
`github-actions/use-cases/`, `gitlab-ci/use-cases/`, and the compact sets in
`azure-pipelines/` and `circleci/`.
