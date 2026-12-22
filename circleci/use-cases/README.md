# Use Cases (common -> intermediate -> advanced)

End-to-end configs you can copy as a **starting point for a real project**.
Each tier builds on the previous one and adds what teams usually need next.

> Every file here is a complete `.circleci/config.yml`: copy it to that
> path in your repo.

## Tiers

| Tier | File | What you get |
|------|------|--------------|
| **common** | `common/01-webapp-cicd.yml` | Web app lint -> test -> build -> workspace -> deploy staging on main via a context. |
| **intermediate** | `intermediate/01-microservice-release.yml` | Full release: test -> push image -> staging deploy + smoke test -> `hold` approval -> production deploy with auto-rollback -> Slack success/failure. |
| **advanced** | `advanced/01-gitops-release.yml` | GitOps: CI commits the new image tag into Kustomize overlays in a separate repo (parameterised `bump-overlay` job); Argo CD syncs the cluster. |

## How to reuse a use case

1. Copy the file to `.circleci/config.yml` in your repo.
2. Replace every `CHANGE ME` value / placeholder (namespaces, image names,
   URLs) and adjust the `filters:` to your branch model.
3. Create the contexts named in each file header and restrict them
   (Org Settings -> Contexts -> Security):

| File | Contexts / config |
|------|-------------------|
| `01-webapp-cicd.yml` | context `deploy-staging` |
| `01-microservice-release.yml` | `kube-staging`, `kube-production`, `notify` (see file header for keys) |
| `01-gitops-release.yml` | context `gitops` (`GITOPS_TOKEN`, `GITOPS_USER`, `GITOPS_REPO`, registry + image vars) |

4. Validate locally: `circleci config validate`.

## What changes between tiers

```
COMMON
  cache + workspace        npm cache keyed by lockfile; dist passed via workspace
  context-scoped deploy    deploy job only on main, secrets from context

INTERMEDIATE
  + machine executor       docker build/push of the image (short-SHA tag)
  + staging gate           kubectl rollout status + /health smoke test
  + approval gate          `hold` job (type: approval) in the workflow
  + production context     separate restricted context for prod secrets
  + auto-rollback          rollout status fails -> kubectl rollout undo
  + notifications          notify-success / notify-failure with when: on_success / on_fail

ADVANCED
  + parameterised job      bump-overlay with overlay: staging|production
  + GitOps handoff         clone gitops repo, kustomize edit set image, push
  + pinned kustomize       release tarball v5.4.3 installed in the job
  + approval before prod   hold job between staging and production bumps
```

## Which use case should I start from?

| Situation | Start with |
|-----------|------------|
| Ordinary web/app repo | `common/01-webapp-cicd.yml` |
| Microservice on Kubernetes | `intermediate/01-microservice-release.yml` |
| GitOps shop (Argo CD / Flux) | `advanced/01-gitops-release.yml` |
| Multi-version library tests | `03-testing-quality/matrix-tests.yml` |

## Gotchas that apply to all of these

- A job that is not referenced by any workflow never runs; `requires:` is the
  dependency graph, `filters:` decide which runs include the job.
- `branches:` and `tags:` filters are independent - set both explicitly so a
  tag push does not accidentally trigger a branch-only job (and vice versa).
- `hold` (type: approval) pauses the workflow; approvals happen in the
  CircleCI UI/API.
- Contexts must exist before the workflow runs, or you get "context not found".
- `<< parameters.x >>` is CircleCI parameter syntax; `$VAR` is shell env;
  there is no `${{ }}` in CircleCI config.
- The machine executor bills more credits than Docker executors - use it for
  jobs that really need Docker/build tools.
