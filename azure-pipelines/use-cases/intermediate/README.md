# Azure Pipelines Use Cases - INTERMEDIATE tier

Pipelines that add the day-to-day needs of a real team. Builds on the
patterns in `../common/`.

| File | What it does |
|------|--------------|
| `01-microservice-release.yml` | Test -> build & push the image to ACR tagged with the commit SHA (`Docker@2`) -> deploy to staging with kubeconfig + rollout check -> production `deployment` job behind the `production` environment approvals (auto-rollback on failure) -> Slack notification stage that reports the release result. |
| `02-monorepo-changes.yml` | A `changes` job diffs the PR against its target branch (or the push against the previous commit) and sets `shared` / `api` / `web` job output variables; each build job's `condition:` reads those outputs so only affected areas run. A `force: true` parameter builds everything. |

## Prerequisites

- Service connection `acr-service-connection` (Docker Registry -> ACR).
- Secret variables `KUBE_CONFIG_STAGING` (base64 kubeconfig) and
  `SLACK_WEBHOOK_URL`.
- Environments `staging` and `production`; add **Approvals** on
  `production` (portal configuration - approvals are not YAML).

See the file header for the exact key names.

## Reuse

1. Copy the file to `azure-pipelines.yml`.
2. Replace registry, repository, namespaces and URLs.
3. Create the service connection, variables and environments above.

For the full tier overview (and what the advanced tier adds) read
`../README.md`.
