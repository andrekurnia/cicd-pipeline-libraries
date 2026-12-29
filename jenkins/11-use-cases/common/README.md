# Jenkins Use Cases - COMMON tier

Simple, self-contained Jenkinsfiles for the most frequent needs. Each file
is a single `Jenkinsfile` that can be dropped into a repo at its root.

| File | What it does |
|------|--------------|
| `Jenkinsfile.common-webapp-cicd` | Lint -> test -> build a web app, then publish the build output (`dist/`) and deploy on the main branch. |
| `Jenkinsfile.common-docker-image-ci` | Test -> build the container image -> scan it for CVEs -> push to a registry on the main branch. |
| `Jenkinsfile.common-scheduled-e2e` | Cron-triggered (nightly) E2E run: `docker compose` brings up the backing services, migrates + seeds the database, runs the suite, archives JUnit/report artifacts and sends a Slack alert only when something fails. |

## Prerequisites

See each file's header comment (`PREREQUISITES`) for the credentials and
pipeline jobs to create.

## Reuse

1. Copy the file to your repo as `Jenkinsfile`.
2. Replace every `CHANGE ME` / `<PLACEHOLDER>` value and the example shell
   commands.
3. Create the credentials / agents named in the file header.

For the full tier overview (and what the next tier adds) read
`../README.md`.
