# Use Cases (common -> intermediate -> advanced)

End-to-end configs you can copy as a **starting point for a real project**.
Each tier builds on the previous one and adds what teams usually need next.

> Every file here is a complete `.circleci/config.yml`: copy it to that
> path in your repo.

## Tiers

| Tier | File | What you get |
|------|------|--------------|
| **common** | `common/01-webapp-cicd.yml` | Web app lint -> test -> build -> workspace -> deploy staging on main via a context. |
| **common** | `common/02-docker-image-ci.yml` | Container image CI: test -> `machine` executor builds the image (commit-SHA tag) -> Trivy scan (blocking on HIGH/CRITICAL) -> push on main only. |
| **common** | `common/03-scheduled-e2e.yml` | Nightly schedule (`triggers: - schedule:`) or manual run: `cimg/node` + `cimg/postgres` sidecar -> `dockerize` waits for the port -> migrate/seed -> E2E suite -> always-stored JUnit + artifacts -> `notify-failure` job (`when: on_fail`) posts to Slack. |
| **intermediate** | `intermediate/01-microservice-release.yml` | Full release: test -> push image -> staging deploy + smoke test -> `hold` approval -> production deploy with auto-rollback -> Slack success/failure. |
| **intermediate** | `intermediate/02-monorepo-changes.yml` | Monorepo: a `detect` job diffs the commit/PR, writes flags to the workspace; each service job calls `circleci step halt` when its area is unchanged. |
| **intermediate** | `intermediate/03-terraform-plan-apply.yml` | Every branch: `install-terraform` -> fmt/init/validate/plan -> `plan.txt` artifact, persist `tfplan` + `.terraform` to the workspace. On `main`: `hold` approval job -> `apply` job attaches the workspace and runs `terraform apply tfplan`. |
| **advanced** | `advanced/01-gitops-release.yml` | GitOps: CI commits the new image tag into Kustomize overlays in a separate repo (parameterised `bump-overlay` job); Argo CD syncs the cluster. |
| **advanced** | `advanced/02-cross-platform-release.yml` | Tag-driven release: `v1.4.0` tag -> workflow matrix cross-compiles 6 Go binaries -> sha256 checksums -> `gh release create` with all assets. |
| **advanced** | `advanced/03-supply-chain-release.yml` | Tag-driven supply chain release on the `machine` executor: buildx multi-arch (amd64 + arm64) build + push -> digest exported via `$BASH_ENV` -> Trivy scan by digest -> Syft SPDX SBOM -> cosign sign + attest + verify -> SBOM and build metadata as artifacts. |

## How to reuse a use case

1. Copy the file to `.circleci/config.yml` in your repo.
2. Replace every `CHANGE ME` value / placeholder (namespaces, image names,
   URLs) and adjust the `filters:` to your branch model.
3. Create the contexts named in each file header and restrict them
   (Org Settings -> Contexts -> Security):

| File | Contexts / config |
|------|-------------------|
| `01-webapp-cicd.yml` | context `deploy-staging` |
| `02-docker-image-ci.yml` | context `registry` (`IMAGE_NAME`, `REGISTRY_USER`, `REGISTRY_PASSWORD`, `REGISTRY_HOST`) |
| `03-scheduled-e2e.yml` | context `notify` (`SLACK_WEBHOOK_URL`, optional - the notify job skips itself when empty) |
| `01-microservice-release.yml` | `kube-staging`, `kube-production`, `notify` (see file header for keys) |
| `02-monorepo-changes.yml` | none |
| `03-terraform-plan-apply.yml` | context `terraform` (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`, `TF_STATE_BUCKET`, `TF_STATE_KEY`, `TF_LOCK_TABLE`) |
| `01-gitops-release.yml` | context `gitops` (`GITOPS_TOKEN`, `GITOPS_USER`, `GITOPS_REPO`, registry + image vars) |
| `02-cross-platform-release.yml` | context `release` (`GITHUB_TOKEN`); replace `<OWNER>/<REPO>` |
| `03-supply-chain-release.yml` | contexts `registry` (same as `02-docker-image-ci.yml`) and `release` (`COSIGN_PRIVATE_KEY_B64`, `COSIGN_PUBLIC_KEY_B64`, `COSIGN_PASSWORD`) |

4. Validate locally: `circleci config validate`.

## What changes between tiers

```
COMMON
  cache + workspace        npm cache keyed by lockfile; dist passed via workspace
  context-scoped deploy    deploy job only on main, secrets from context
  image CI (02)            machine executor: docker build -> trivy scan -> push
  scheduled e2e (03)       schedule trigger -> postgres sidecar -> dockerize wait
                           -> E2E -> store_test_results always -> notify-failure on_fail

INTERMEDIATE
  + machine executor       docker build/push of the image (short-SHA tag)
  + staging gate           kubectl rollout status + /health smoke test
  + approval gate          `hold` job (type: approval) in the workflow
  + production context     separate restricted context for prod secrets
  + auto-rollback          rollout status fails -> kubectl rollout undo
  + notifications          notify-success / notify-failure with when: on_success / on_fail
  + monorepo (02)          detect job diffs + workspace flags + circleci step halt
  + terraform (03)         install-terraform command, workspace tfplan + .terraform,
                           hold approval -> apply the saved plan on main

ADVANCED
  + parameterised job      bump-overlay with overlay: staging|production
  + GitOps handoff         clone gitops repo, kustomize edit set image, push
  + pinned kustomize       release tarball v5.4.3 installed in the job
  + approval before prod   hold job between staging and production bumps
  + cross-platform (02)    tag-only filters, workflow matrix (goos x goarch),
                           per-job workspace paths, checksums, gh release
  + supply chain (03)      binfmt + buildx amd64/arm64 -> BASH_ENV digest ->
                           trivy -> syft -> cosign sign/attest/verify
```

## Which use case should I start from?

| Situation | Start with |
|-----------|------------|
| Ordinary web/app repo | `common/01-webapp-cicd.yml` |
| Container image pipeline | `common/02-docker-image-ci.yml` |
| Nightly end-to-end test suite against real services | `common/03-scheduled-e2e.yml` |
| Microservice on Kubernetes | `intermediate/01-microservice-release.yml` |
| Monorepo with several services | `intermediate/02-monorepo-changes.yml` |
| Infrastructure as code (Terraform) repo | `intermediate/03-terraform-plan-apply.yml` |
| GitOps shop (Argo CD / Flux) | `advanced/01-gitops-release.yml` |
| Go CLI / cross-platform binaries | `advanced/02-cross-platform-release.yml` |
| Hardened container release (SBOM + signature) | `advanced/03-supply-chain-release.yml` |
| Multi-version library tests | `04-testing-quality/matrix-tests.yml` |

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
- CircleCI has no path-based change filter: `filters:` only match branch/tag
  names, so monorepo change detection is a job that diffs the commit and
  writes flags to the workspace (`circleci step halt` skips unchanged jobs).
- Matrix jobs run in parallel: persist each one to its own workspace folder,
  otherwise concurrent `persist_to_workspace` calls can collide.
- A config can define only one `triggers:` block (in its single workflow), so
  the scheduled E2E config cannot also watch branches.
- `schedule` triggers use cron in UTC and only run on the listed branch;
  re-run on demand with the "Trigger Pipeline" button or API.
- Values exported in one `run:` step reach later steps only through
  `$BASH_ENV` (the multi-arch digest is passed that way).
- Signing keys live base64-encoded in the context (single-line safe);
  decode them for the signing step only and delete them afterwards.

