# GitHub Actions Use Cases - INTERMEDIATE tier

Workflows that add the day-to-day needs of a real team. Builds on the
patterns in `../common/`.

| File | What it does |
|------|--------------|
| `01-microservice-release.yml` | Test -> build & push image tagged with the commit SHA -> deploy staging (rollout status, smoke test, auto-rollback on failure) -> production deploy behind the `production` environment (manual `workflow_dispatch` with `promote: true`) -> Slack success/failure notification. |
| `02-monorepo-path-filters.yml` | A `changes` job using `dorny/paths-filter@v3` detects which area changed (shared / api / web); each build/test job then runs only when its paths changed (or when forced by `workflow_dispatch`). |
| `03-terraform-plan-apply.yml` | Runs on `infra/**` changes: `terraform fmt`/`init`/`validate`/`plan` with a saved `tfplan` artifact and a plan summary. On `main`, the `apply` job waits for the `production` environment reviewers, then downloads the plan and runs `terraform apply tfplan`. |

## Prerequisites

See each file's header comment (`PREREQUISITES`) for secrets, environments
and repository settings.

## Reuse

1. Copy the file to `.github/workflows/<name>.yml`.
2. Replace every `CHANGE ME` / `<PLACEHOLDER>` value and the example shell
   commands.
3. Create the secrets / environments described in the file header.

For the full tier overview (and what the advanced tier adds) read
`../README.md`.
