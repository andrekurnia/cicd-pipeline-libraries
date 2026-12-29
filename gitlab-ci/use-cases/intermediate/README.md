# GitLab CI Use Cases - INTERMEDIATE tier

Pipelines that add the day-to-day needs of a real team. Builds on the
patterns in `../common/`.

| File | What it does |
|------|--------------|
| `01-microservice-release.yml` | Test -> build & push image -> deploy staging (rollout status + smoke test) -> manual `deploy-production` job (`when: manual` + `allow_failure: false`) with automatic rollback on failure -> Slack success/failure jobs in a hidden `.notify` template. |
| `02-monorepo-changes.yml` | `workflow:rules` prevent duplicate branch/MR pipelines; each service's jobs use `rules: changes:` on its own folder, `libs/common/` and `.gitlab-ci.yml` so only affected services build. |
| `03-terraform-plan-apply.yml` | `terraform-fmt-validate` on MRs/default branch, `terraform-plan` on every branch (saves `tfplan` + `plan.txt` artifacts), and a `terraform-apply` job on the default branch with `when: manual` + `allow_failure: false` that applies the saved plan inside the `production` environment. |

## Prerequisites

See each file's header comment (`PREREQUISITES`) for CI/CD variables,
Kubernetes access and runner requirements.

## Reuse

1. Copy the file to `.gitlab-ci.yml`.
2. Replace every `CHANGE ME` / `<PLACEHOLDER>` value and the example shell
   commands.
3. Create the CI/CD variables described in the file header.

For the full tier overview (and what the advanced tier adds) read
`../README.md`.
