# CircleCI Use Cases - INTERMEDIATE tier

Configs that add the day-to-day needs of a real team. Builds on the
patterns in `../common/`.

| File | What it does |
|------|--------------|
| `01-microservice-release.yml` | Test -> build & push image with the short-SHA tag (machine executor) -> deploy staging + rollout status + smoke test -> `hold` approval job -> deploy production with auto-rollback -> Slack notifications (`notify-success` on `on_success`, `notify-failure` on `on_fail`). |
| `02-monorepo-changes.yml` | A `detect` job diffs the PR against `origin/main` (or the push against the previous commit) and writes `shared` / `api` / `web` flags to the workspace; each service job attaches the workspace and calls `circleci step halt` when its flag is false, so unchanged areas are skipped. |
| `03-terraform-plan-apply.yml` | Every branch: a `install-terraform` command installs Terraform 1.9.8, `plan` runs fmt/init/validate/plan in `infra/envs/prod`, stores `plan.txt` as an artifact and persists `tfplan` + `.terraform` to the workspace. On `main`: a `hold` approval job gates the `apply` job, which attaches the workspace and runs `terraform apply tfplan`. |

## Prerequisites

`01-microservice-release.yml` needs three org contexts (Org Settings ->
Contexts), each restricted to this project under the context's Security tab:

| Context | Keys |
|---------|------|
| `kube-staging` | `IMAGE_NAME`, `REGISTRY_USER`, `REGISTRY_PASSWORD`, `REGISTRY_HOST`, `KUBE_CONFIG_STAGING`, `NAMESPACE`, `K8S_DEPLOYMENT`, `K8S_CONTAINER` |
| `kube-production` | same keys with `KUBE_CONFIG_PRODUCTION` and the production `NAMESPACE` |
| `notify` | `SLACK_WEBHOOK_URL` |

`02-monorepo-changes.yml` needs no contexts; change `main` in the detect
step if your default branch is named differently.

`03-terraform-plan-apply.yml` needs the context `terraform` with
`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`,
`TF_STATE_BUCKET`, `TF_STATE_KEY`, `TF_LOCK_TABLE` (prefer OIDC in
production - see `07-security/`).

## Reuse

1. Copy the file to `.circleci/config.yml`.
2. Replace namespaces, deployment names and URLs.
3. Create the contexts above.

For the full tier overview (and what the advanced tier adds) read
`../README.md`.
