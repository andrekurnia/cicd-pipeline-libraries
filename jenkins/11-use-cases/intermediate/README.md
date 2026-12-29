# Jenkins Use Cases - INTERMEDIATE tier

Pipelines that add the day-to-day needs of a real team. Builds on the
patterns in `../common/`.

| File | What it does |
|------|--------------|
| `Jenkinsfile.intermediate-microservice-release` | Test -> build & push image -> deploy staging (rollout status + smoke test) -> manual approval -> deploy production with automatic rollback -> Slack notification on success/failure. |
| `Jenkinsfile.intermediate-monorepo-changes` | Detects which part of a monorepo changed (shared libs / API / web) and only runs the matching build, test and deploy stages. |
| `Jenkinsfile.intermediate-terraform-plan-apply` | Every branch / PR runs `terraform fmt`/`init`/`validate`/`plan` and archives `plan.txt`. Only `main` continues: a manual `input` (release-managers) approves, then the saved `tfplan` is applied byte-for-byte. |

## Prerequisites

See each file's header comment (`PREREQUISITES`) for the credentials,
environments and agents to create.

## Reuse

1. Copy the file to your repo as `Jenkinsfile`.
2. Replace every `CHANGE ME` / `<PLACEHOLDER>` value and the example shell
   commands.
3. Create the credentials / agents named in the file header.

For the full tier overview (and what the advanced tier adds) read
`../README.md`.
