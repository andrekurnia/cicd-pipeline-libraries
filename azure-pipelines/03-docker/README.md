# Azure Pipelines - 03 Docker

Container image builds and container-backed integration tests.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `build-push-acr.yml` | `Docker@2` + service connection | build image for PRs; build and push SHA (+ `latest` on main) to ACR |
| `services-integration-test.yml` | `resources: containers` + job `services:` | run tests against real Postgres and Redis containers |

---

## build-push-acr.yml

- **Prerequisite:** a Docker Registry service connection named
  `acr-service-connection` (Project Settings -> Service connections).
  The connection stores the ACR credentials, so no secrets appear in YAML.
- `Docker@2` commands used:
  - `build` - builds only (used for PR validation).
  - `buildAndPush` - logs in via the service connection, builds, pushes.
- Tagging: every branch push pushes `$(Build.SourceVersion)` (the commit
  SHA); a push to `main` pushes the SHA **and** `latest` in one build.
- The `condition:` expressions keep PR builds from pushing.

**Gotchas:**

- Do not hardcode registry passwords; the service connection is the secret store.
- `Dockerfile: '**/Dockerfile'` finds a Dockerfile anywhere in the repo - set
  an explicit path if you have several.
- For AWS ECR / GCR / Docker Hub, create the matching service connection type;
  `Docker@2` is registry-agnostic.
- Each `Docker@2` task rebuilds; the conditions are mutually exclusive so
  only one build task runs per pipeline.

---

## services-integration-test.yml

- `resources: containers:` declares Postgres and Redis once, with `env:` and
  port mappings (`5432:5432`, `6379:6379`).
- `services:` under the job starts them alongside the job and maps the ports
  to `localhost` on the agent - the test step connects to `localhost:5432`.
- The `nc -z` wait loops make sure the database inside the container is
  actually accepting connections before tests run.
- Credentials for the official images are passed through `env:` - values here
  are for a throwaway test database only.

**Gotchas:**

- Container services require a Linux agent (`ubuntu-latest`).
- Service containers share the agent network: if you run several jobs on the
  same agent concurrently, ports can clash - Microsoft-hosted agents run one
  job per VM, so this is safe by default.
- If tests are flaky on startup, raise the wait loop timeout or add a small
  `sleep 1` between retries (already in the loop).
