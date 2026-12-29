# GitHub Actions Use Cases - COMMON tier

Everyday workflows that cover the most frequent needs. Each file is a
complete workflow: copy it to `.github/workflows/<name>.yml`.

| File | What it does |
|------|--------------|
| `01-webapp-pages-cicd.yml` | Lint -> test -> build a web app, upload the Pages artifact and deploy it to GitHub Pages on `main`. |
| `02-docker-image-ci.yml` | Test -> compute image tags with `docker/metadata-action` -> build and push the image to GitHub Container Registry (or your registry), pushing only outside pull requests. |
| `03-scheduled-e2e.yml` | Cron-triggered (02:00 UTC nightly) or manual E2E run against a `postgres:16` service container: migrate + seed -> E2E suite -> always-uploaded reports -> Slack alert on failure (skipped if no webhook secret is set). |

## Prerequisites

See each file's header comment (`PREREQUISITES`) for permissions, secrets
and repository settings.

## Reuse

1. Copy the file to `.github/workflows/<name>.yml`.
2. Replace every `CHANGE ME` / `<PLACEHOLDER>` value and the example shell
   commands.
3. Enable Pages / create secrets as described in the file header.

For the full tier overview (and what the next tier adds) read
`../README.md`.
