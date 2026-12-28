# Azure Pipelines - 05 Deploy

Deployment jobs, Kubernetes deploys with rollback, and staging -> production
promotion with approvals.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `k8s-deploy.yml` | `Docker@2` -> `KubectlInstaller@0` + kubectl in a `deployment` job | build & push to ACR, deploy to staging, auto-rollback on failed rollout |
| `environment-promotion.yml` | `deployment` jobs + `environment:` approvals | build once, deploy staging automatically, production waits for an approver |

---

## k8s-deploy.yml

**Flow:** Stage `Build` (test -> `Docker@2` buildAndPush tagged with
`$(Build.SourceVersion)`) -> Stage `Deploy` (deployment job, environment
`staging`):

1. `KubectlInstaller@0` installs a pinned kubectl.
2. The kubeconfig secret is mapped via `env: KUBE_CONFIG: $(KUBE_CONFIG_STAGING)`
   (secrets are NOT auto-exposed as env vars - the `env:` mapping is required)
   and decoded to `~/.kube/config`.
3. `kubectl set image ...` then `kubectl rollout status --timeout=180s`; on
   failure `kubectl rollout undo` and `exit 1`.

**Gotchas:**

- Secret variables must be marked "Keep this value secret" in the pipeline
  UI/Library; `$(secret)` works as a macro, but inside bash you need the env
  mapping shown.
- `environment: staging` on a deployment job records deployment history in
  *Pipelines -> Environments -> staging* and unlocks approvals/checks.
- For multiple clusters, copy the deploy job and change the kubeconfig
  variable / namespace (or use `environment-promotion.yml`).

---

## environment-promotion.yml

- `Build` stage publishes the `dist` artifact once.
- `DeployStaging` / `DeployProduction` are **deployment jobs**; each
  downloads the same artifact with `download: current` (the default alias
  for artifacts of the current run) - no rebuild.
- **Approvals:** open *Pipelines -> Environments -> production -> Approvals
  and checks -> Approvals*, add approvers (users/groups). When the pipeline
  reaches `DeployProduction`, it pauses and the approver gets a notification.
  Approvals (and branch-control checks) are configured on the environment,
  not in YAML.
- `condition: succeeded()` on the production stage keeps it from running if
  staging failed (it is also the default, written explicitly for clarity).
- `- deployment:` vs `- job:`: deployment jobs add deployment history,
  strategy (`runOnce`, `rolling`, `canary`), and environment hooks like
  auto-redeploy of previous deployments.

**Gotchas:**

- Deployment jobs need an `environment:` - without it Azure treats it as a
  plain job.
- `Pipeline.Workspace` is where `download: current` puts artifacts
  (`$(Pipeline.Workspace)/dist`).
- Approvers must have permission on the environment; the pipeline's
  "Approvals and checks" flow is independent of Azure DevOps user roles.
- Older orgs may have "Pipelines -> Releases (classic)" with manual approval
  gates; deployment jobs are the YAML equivalent.
