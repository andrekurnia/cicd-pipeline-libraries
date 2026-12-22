# CircleCI Use Cases - INTERMEDIATE tier

Configs that add the day-to-day needs of a real team. Builds on the
patterns in `../common/`.

| File | What it does |
|------|--------------|
| `01-microservice-release.yml` | Test -> build & push image with the short-SHA tag (machine executor) -> deploy staging + rollout status + smoke test -> `hold` approval job -> deploy production with auto-rollback -> Slack notifications (`notify-success` on `on_success`, `notify-failure` on `on_fail`). |

## Prerequisites

Three org contexts (Org Settings -> Contexts), each restricted to this
project under the context's Security tab:

| Context | Keys |
|---------|------|
| `kube-staging` | `IMAGE_NAME`, `REGISTRY_USER`, `REGISTRY_PASSWORD`, `REGISTRY_HOST`, `KUBE_CONFIG_STAGING`, `NAMESPACE`, `K8S_DEPLOYMENT`, `K8S_CONTAINER` |
| `kube-production` | same keys with `KUBE_CONFIG_PRODUCTION` and the production `NAMESPACE` |
| `notify` | `SLACK_WEBHOOK_URL` |

## Reuse

1. Copy the file to `.circleci/config.yml`.
2. Replace namespaces, deployment names and URLs.
3. Create the contexts above.

For the full tier overview (and what the advanced tier adds) read
`../README.md`.
