# GitLab CI Use Cases - COMMON tier

Everyday pipelines that cover the most frequent needs. Each file is a
complete config: copy it to `.gitlab-ci.yml`.

| File | What it does |
|------|--------------|
| `01-webapp-pages.yml` | Lint -> test -> build a web app, then a `pages` job copies `dist/` to `public/` so GitLab serves it with GitLab Pages. |
| `02-docker-image-ci.yml` | Test -> build the image (saved as `image.tar`) -> scan it with Trivy -> push to the GitLab Container Registry (no push/scan on merge request pipelines). |
| `03-scheduled-e2e.yml` | Pipeline-schedule (or web) triggered E2E run against a `postgres:16-alpine` service: migrate + seed -> E2E suite -> always-uploaded `reports/` artifacts with JUnit parsing -> a `notify-failure` job that posts to Slack only on failure (skipped when the webhook is empty). |

## Prerequisites

See each file's header comment (`PREREQUISITES`) for CI/CD variables,
runner requirements and project settings.

## Reuse

1. Copy the file to `.gitlab-ci.yml`.
2. Replace every `CHANGE ME` / `<PLACEHOLDER>` value and the example shell
   commands.
3. Create the CI/CD variables described in the file header.

For the full tier overview (and what the next tier adds) read
`../README.md`.
