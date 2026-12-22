# Use Cases (common -> intermediate -> advanced)

End-to-end pipelines you can copy as a **starting point for a real project**.
Each tier builds on the previous one and adds what teams usually need next.

> Every file here is a complete `azure-pipelines.yml`: copy it to the repo
> root with that exact name.

## Tiers

| Tier | File | What you get |
|------|------|--------------|
| **common** | `common/01-webapp-cicd.yml` | Web app lint -> test -> build -> publish `dist` artifact -> deploy to `staging` environment on main. |
| **intermediate** | `intermediate/01-microservice-release.yml` | Full release: test -> push image to ACR -> kubectl deploy staging + smoke test -> production deployment job behind environment approvals (auto-rollback) -> Slack result. |
| **advanced** | `advanced/01-gitops-release.yml` | GitOps: CI commits the new image tag into Kustomize overlays in a separate repo; Argo CD syncs the cluster. |

## How to reuse a use case

1. Copy the file to your repo root as `azure-pipelines.yml`.
2. Replace every `CHANGE ME` value (registry, repo, URLs, namespaces).
3. Create the prerequisites listed in each file header:

| File | Prerequisites |
|------|---------------|
| `01-webapp-cicd.yml` | Environment `staging` (Pipelines -> Environments) |
| `01-microservice-release.yml` | Service connection `acr-service-connection`; secret variables `KUBE_CONFIG_STAGING`, `SLACK_WEBHOOK_URL`; Environments `staging` + `production` (add Approvals on `production`); map a production kubeconfig in the production deploy step |
| `01-gitops-release.yml` | Service connection `acr-service-connection`; secret `GITOPS_TOKEN` + `GITOPS_USER`; Environment `production` approvals; GitOps repo with `overlays/staging` and `overlays/production` |

4. Adjust `trigger:`/`pr:` to your branch model.

## What changes between tiers

```
COMMON
  build+test+publish      artifact `dist` via `publish:`
  deployment job          environment: staging (history, hooks)

INTERMEDIATE
  + Docker@2 buildAndPush image tagged with Build.SourceVersion
  + kubectl deploy        KubectlInstaller@0 + kubeconfig secret via env
  + auto-rollback         rollout status || (rollout undo; exit 1)
  + production gate       deployment job + environment `production` approvals
  + smoke test            curl /health after staging rollout
  + notifications         stage with condition: always() + dependencies.*.result

ADVANCED
  + GitOps handoff        git clone gitops repo, kustomize edit set image, push
  + kustomize install     pinned release tarball in the job
  + token via env         GITOPS_TOKEN mapped into the bash step
  + overlay gating        staging auto, production behind environment approval
```

## Which use case should I start from?

| Situation | Start with |
|-----------|------------|
| Ordinary web/app repo | `common/01-webapp-cicd.yml` |
| Microservice on Kubernetes | `intermediate/01-microservice-release.yml` |
| GitOps shop (Argo CD / Flux) | `advanced/01-gitops-release.yml` |
| Static site to Azure Blob `$web` | `common/01-webapp-cicd.yml` + replace the deploy step with `az storage blob upload-batch` |

## Gotchas that apply to all of these

- Secrets must be mapped via `env:` in the step; `$(secret)` is not
  automatically an environment variable.
- `condition: always()` on a stage overrides dependencies - spell out
  `and(succeeded(), ...)` when you want the default AND extra checks.
- Environment approvals (production) are configured on the Environment in
  the portal, not in YAML; first deployment may need "Permit" from an admin.
- `$(Build.SourceVersion)` is the full commit SHA - use it as the image tag.
- YAML files here use `ubuntu-latest` agents; bash syntax is assumed.
