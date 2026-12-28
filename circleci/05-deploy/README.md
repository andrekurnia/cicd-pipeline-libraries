# CircleCI - 05 Deploy

Deployment pipeline with an approval gate and automatic rollback.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `k8s-deploy.yml` | `hold` approval job + contexts + kubectl | test -> push image -> deploy staging -> wait for approval -> deploy production with auto-rollback |

---

## k8s-deploy.yml

**The approval gate:**

```yaml
- hold:
    type: approval
    requires: [deploy-staging]
- deploy-production:
    requires: [hold]
    context: kube-production
```

- `type: approval` is a virtual job that pauses the workflow; someone with
  access clicks *Approve* in the CircleCI UI (or via API). Nothing to configure
  in the repo. For stricter gates, use a restricted context on
  `deploy-production` and restrict who can approve (see below).

**Contexts:**

- A context is an org-level set of env vars (Org Settings -> Contexts).
  `context: kube-staging` injects all of its variables into that job only.
- Put `KUBE_CONFIG_STAGING` (base64 kubeconfig), `KUBE_CONFIG_PRODUCTION`,
  `NAMESPACE`, `K8S_DEPLOYMENT`, `K8S_CONTAINER`, `IMAGE_NAME`,
  `REGISTRY_USER`, `REGISTRY_PASSWORD`, `REGISTRY_HOST` in the right context.
- **Context restrictions** (context -> Security): restrict a context to
  specific groups/projects, and restrict "Security Group" who may use it -
  this is how you stop feature-branch pipelines from touching production
  secrets. Combine with the `hold` job and the `branches: only: [main]` filter.

**Job flow:**

1. `test` -> `build-push` (machine executor builds + pushes, saves the
   short SHA to the workspace) -> `deploy-staging` (attach workspace, write
   kubeconfig, `kubectl set image`, wait for rollout, undo on failure, smoke
   test) -> `hold` -> `deploy-production` (same steps with the production
   context).

**Gotchas:**

- `persist_to_workspace` in `build-push` + `attach_workspace` in the deploy
  jobs is how one SHA flows through the pipeline.
- Secrets in contexts are masked in logs; do not echo them (`set -x` off).
- `hold` jobs need a user with workflow access; approval appears in the
  CircleCI UI and on the job page.
- Rollback only triggers on a failed `rollout status` (timeout or unhealthy
  pods); a failing smoke test after a successful rollout is red but does NOT
  auto-rollback - add an explicit `kubectl rollout undo` step if you want that.
- Context names in this file (`kube-staging`, `kube-production`) are
  placeholders - create them first or the workflow errors with "context not found".
