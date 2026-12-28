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
| **intermediate** | `intermediate/01-microservice-release.yml` | Full release: test -> push image to ACR -> kubectl deploy staging + smoke test -> production deployment job behind environment approvals (auto-rollback) -> Slack result. |
| **intermediate** | `intermediate/02-monorepo-changes.yml` | Monorepo: a `changes` job diffs the commit/PR and sets job output variables; shared / api / web jobs run only when their paths (or shared libs) changed. `force: true` builds everything. |
| **advanced** | `advanced/01-gitops-release.yml` | GitOps: CI commits the new image tag into Kustomize overlays in a separate repo; Argo CD syncs the cluster. |
| **advanced** | `advanced/02-cross-platform-release.yml` | Tag-driven release: `v*` tag -> GOOS/GOARCH matrix builds 4 Go binaries -> sha256 checksums -> `gh release create` with all assets. |

## How to reuse a use case

1. Copy the file to your repo root as `azure-pipelines.yml`.
2. Replace every `CHANGE ME` value (registry, repo, URLs, namespaces).
3. Create the prerequisites listed in each file header:

| File | Prerequisites |
|------|---------------|
| `01-webapp-cicd.yml` | Environment `staging` (Pipelines -> Environments) |
| `02-docker-image-ci.yml` | Service connection `acr-service-connection` |
| `01-microservice-release.yml` | Service connection `acr-service-connection`; secret variables `KUBE_CONFIG_STAGING`, `SLACK_WEBHOOK_URL`; Environments `staging` + `production` (add Approvals on `production`); map a production kubeconfig in the production deploy step |
| `02-monorepo-changes.yml` | None (optional: run manually with `force: true` to build everything) |
| `01-gitops-release.yml` | Service connection `acr-service-connection`; secret `GITOPS_TOKEN` + `GITOPS_USER`; Environment `production` approvals; GitOps repo with `overlays/staging` and `overlays/production` |
| `02-cross-platform-release.yml` | Secret variable `GITHUB_TOKEN` (repo scope on the GitHub repo that receives the release); replace `<OWNER>/<REPO>` |

4. Adjust `trigger:`/`pr:` to your branch model.

## What changes between tiers

```
COMMON
  build+test+publish      artifact `dist` via `publish:`
  deployment job          environment: staging (history, hooks)
  image CI (02)           Docker@2 build -> Trivy scan -> Docker@2 push, no rebuild

INTERMEDIATE
  + Docker@2 buildAndPush image tagged with Build.SourceVersion
  + kubectl deploy        KubectlInstaller@0 + kubeconfig secret via env
  + auto-rollback         rollout status || (rollout undo; exit 1)
  + production gate       deployment job + environment `production` approvals
  + smoke test            curl /health after staging rollout
  + notifications         stage with condition: always() + dependencies.*.result
  + monorepo (02)         bash diff -> ##vso[task.setvariable ...;isOutput=true]
                          -> job conditions reading dependencies.<job>.outputs

ADVANCED
  + GitOps handoff        git clone gitops repo, kustomize edit set image, push
  + kustomize install     pinned release tarball in the job
  + token via env         GITOPS_TOKEN mapped into the bash step
  + overlay gating        staging auto, production behind environment approval
  + cross-platform (02)   branches: exclude ['*'] tag-only trigger, GOOS/GOARCH
                          matrix, download: current (all artifacts), checksums,
                          gh release create --generate-notes
```

## Which use case should I start from?

| Situation | Start with |
|-----------|------------|
| Ordinary web/app repo | `common/01-webapp-cicd.yml` |
| Container image pipeline | `common/02-docker-image-ci.yml` |
| Microservice on Kubernetes | `intermediate/01-microservice-release.yml` |
| Monorepo with several services | `intermediate/02-monorepo-changes.yml` |
| GitOps shop (Argo CD / Flux) | `advanced/01-gitops-release.yml` |
| Go CLI / cross-platform binaries | `advanced/02-cross-platform-release.yml` |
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
- YAML files here use `ubuntu-latest` agents; bash syntax is assumed.
