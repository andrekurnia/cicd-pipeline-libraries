# Use Cases (common -> intermediate -> advanced)

End-to-end pipelines you can copy as a **starting point for a real project**.
Each tier builds on the previous one and adds what teams usually need next.

> Every file here is a complete `azure-pipelines.yml`: copy it to the repo
> root with that exact name.

## Tiers

| Tier | File | What you get |
|------|------|--------------|
| **common** | `common/01-webapp-cicd.yml` | Web app lint -> test -> build -> publish `dist` artifact -> deploy to `staging` environment on main. |
| **common** | `common/02-docker-image-ci.yml` | Container image CI: test -> `Docker@2` build -> Trivy scan (blocking on HIGH/CRITICAL) -> push to ACR (skipped on PRs). |
| **common** | `common/03-scheduled-e2e.yml` | Nightly schedule (or manual run): Node setup -> `postgres:16` service container -> wait for port -> migrate/seed -> E2E suite -> always-published JUnit + report artifact -> Slack alert on failure. |
| **intermediate** | `intermediate/01-microservice-release.yml` | Full release: test -> push image to ACR -> kubectl deploy staging + smoke test -> production deployment job behind environment approvals (auto-rollback) -> Slack result. |
| **intermediate** | `intermediate/02-monorepo-changes.yml` | Monorepo: a `changes` job diffs the commit/PR and sets job output variables; shared / api / web jobs run only when their paths (or shared libs) changed. `force: true` builds everything. |
| **intermediate** | `intermediate/03-terraform-plan-apply.yml` | On `infra/**` changes (PR or main): `TerraformInstaller@1` -> fmt/init/validate/plan -> publish the `terraform-plan` artifact. On `main`, a `deployment` job bound to the `production` environment downloads the plan and applies `tfplan` after approval. |
| **advanced** | `advanced/01-gitops-release.yml` | GitOps: CI commits the new image tag into Kustomize overlays in a separate repo; Argo CD syncs the cluster. |
| **advanced** | `advanced/02-cross-platform-release.yml` | Tag-driven release: `v*` tag -> GOOS/GOARCH matrix builds 4 Go binaries -> sha256 checksums -> `gh release create` with all assets. |
| **advanced** | `advanced/03-supply-chain-release.yml` | Tag-driven supply chain release: `Docker@2` login -> buildx multi-arch (amd64 + arm64) build + push -> digest captured as a job variable -> Trivy scan by digest -> Syft SPDX SBOM -> cosign sign + attest + verify -> publish SBOM and build metadata. |

## How to reuse a use case

1. Copy the file to your repo root as `azure-pipelines.yml`.
2. Replace every `CHANGE ME` value (registry, repo, URLs, namespaces).
3. Create the prerequisites listed in each file header:

| File | Prerequisites |
|------|---------------|
| `01-webapp-cicd.yml` | Environment `staging` (Pipelines -> Environments) |
| `02-docker-image-ci.yml` | Service connection `acr-service-connection` |
| `03-scheduled-e2e.yml` | Variable `SLACK_WEBHOOK_URL` (mark it secret, optional - the Slack step skips itself when empty) |
| `01-microservice-release.yml` | Service connection `acr-service-connection`; secret variables `KUBE_CONFIG_STAGING`, `SLACK_WEBHOOK_URL`; Environments `staging` + `production` (add Approvals on `production`); map a production kubeconfig in the production deploy step |
| `02-monorepo-changes.yml` | None (optional: run manually with `force: true` to build everything) |
| `03-terraform-plan-apply.yml` | Variable group `terraform-prod` (`AWS_REGION`, `TF_STATE_BUCKET`, `TF_STATE_KEY`, `TF_LOCK_TABLE`, secret `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`); Environment `production` with Approvals |
| `01-gitops-release.yml` | Service connection `acr-service-connection`; secret `GITOPS_TOKEN` + `GITOPS_USER`; Environment `production` approvals; GitOps repo with `overlays/staging` and `overlays/production` |
| `02-cross-platform-release.yml` | Secret variable `GITHUB_TOKEN` (repo scope on the GitHub repo that receives the release); replace `<OWNER>/<REPO>` |
| `03-supply-chain-release.yml` | Service connection `acr-service-connection`; secret variables `COSIGN_PRIVATE_KEY_B64`, `COSIGN_PUBLIC_KEY_B64` (base64 of `cosign.key` / `cosign.pub`) and `COSIGN_PASSWORD` |

4. Adjust `trigger:`/`pr:` to your branch model.

## What changes between tiers

```
COMMON
  build+test+publish      artifact `dist` via `publish:`
  deployment job          environment: staging (history, hooks)
  image CI (02)           Docker@2 build -> Trivy scan -> Docker@2 push, no rebuild
  scheduled e2e (03)      schedules: cron -> services: postgres -> migrate/seed -> E2E
                          -> PublishTestResults always -> artifact -> Slack on failed()

INTERMEDIATE
  + Docker@2 buildAndPush image tagged with Build.SourceVersion
  + kubectl deploy        KubectlInstaller@0 + kubeconfig secret via env
  + auto-rollback         rollout status || (rollout undo; exit 1)
  + production gate       deployment job + environment `production` approvals
  + smoke test            curl /health after staging rollout
  + notifications         stage with condition: always() + dependencies.*.result
  + monorepo (02)         bash diff -> ##vso[task.setvariable ...;isOutput=true]
                          -> job conditions reading dependencies.<job>.outputs
  + terraform (03)        TerraformInstaller@1 -> plan artifact -> deployment job
                          with environment `production`, apply the saved tfplan

ADVANCED
  + GitOps handoff        git clone gitops repo, kustomize edit set image, push
  + kustomize install     pinned release tarball in the job
  + token via env         GITOPS_TOKEN mapped into the bash step
  + overlay gating        staging auto, production behind environment approval
  + cross-platform (02)   branches: exclude ['*'] tag-only trigger, GOOS/GOARCH
                          matrix, download: current (all artifacts), checksums,
                          gh release create --generate-notes
  + supply chain (03)     buildx amd64/arm64 -> ##vso[task.setvariable imageDigest]
                          -> trivy -> syft -> cosign sign/attest/verify (base64 keys)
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
| Static site to Azure Blob `$web` | `common/01-webapp-cicd.yml` + replace the deploy step with `az storage blob upload-batch` |

## Gotchas that apply to all of these

- Secrets must be mapped via `env:` in the step; `$(secret)` is not
  automatically an environment variable.
- `condition: always()` on a stage overrides dependencies - spell out
  `and(succeeded(), ...)` when you want the default AND extra checks.
- Environment approvals (production) are configured on the Environment in
  the portal, not in YAML; first deployment may need "Permit" from an admin.
- `$(Build.SourceVersion)` is the full commit SHA - use it as the image tag.
- A tag-only pipeline needs `trigger: branches: exclude: ['*']` **and**
  `tags: include: ['v*']`; otherwise pushes to branches still trigger it.
- `download: current` with no `artifact:` name downloads every artifact of
  the run into `$(Pipeline.Workspace)/<artifactName>/`.
- Job output variables set with `isOutput=true` are read in a later job's
  condition as `dependencies.<job>.outputs['<stepName>.<varName>']`.
- `services:` containers are not health-checked by Azure Pipelines; poll the
  port (the scheduled E2E file uses bash `/dev/tcp`) before running tests.
- `schedules:` only fires on the listed branch and can be delayed under
  load; `always: true` runs even when no code changed since the last run.
- Signing keys must be base64 (single line) to live in pipeline variables;
  decode them inside the step and `rm` them when the step ends.
- YAML files here use `ubuntu-latest` agents; bash syntax is assumed.
