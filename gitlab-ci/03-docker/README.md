# GitLab CI - 03 Docker

Container builds and container-backed integration tests.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `build-push-registry.yml` | dind service + registry tags | test, then build and push the image to GitLab Container Registry with SHA/branch/latest tags |
| `services-integration-test.yml` | `services:` sidecars | run integration tests against real Postgres and Redis started next to the job |

---

## build-push-registry.yml

**How the pieces fit:**

- `image: docker:27` = the job container (has the `docker` CLI).
- `services: [docker:27-dind]` = a Docker daemon sidecar on the same network.
- `DOCKER_TLS_CERTDIR: "/certs"` = both sides get TLS certs under `/certs`,
  and the client auto-connects to `tcp://docker:2376`. Without it you would
  need `DOCKER_HOST` and unencrypted TCP - don't.
- `CI_REGISTRY`, `CI_REGISTRY_USER`, `CI_REGISTRY_PASSWORD`,
  `CI_REGISTRY_IMAGE`, `CI_COMMIT_SHORT_SHA`, `CI_COMMIT_REF_SLUG`,
  `CI_COMMIT_TAG`, `CI_DEFAULT_BRANCH` - all predefined, nothing to configure.
- The registry path of a project is always
  `<CI_REGISTRY>/<group>/<project>`, which is what `CI_REGISTRY_IMAGE` is.

**Tags produced:**

| Tag | When | Example |
|-----|------|---------|
| `$CI_COMMIT_SHORT_SHA` | every non-MR pipeline | `ghcr-style:3f2a9c1` -> `registry.gitlab.com/acme/app:3f2a9c1` |
| `$CI_COMMIT_TAG` | tag pipelines (instead of SHA) | `registry.gitlab.com/acme/app:v1.4.0` |
| `$CI_COMMIT_REF_SLUG` | every non-MR pipeline | `registry.gitlab.com/acme/app:feature-login` |
| `latest` | default branch only | `registry.gitlab.com/acme/app:latest` |

**Gotchas:**

- MR pipelines build with `docker build` only (no login, no push).
- `--cache-from` reuses layers from the previous `latest` image; it still
  pulls `latest` first (`|| true` when it does not exist yet).
- If your runner is a shared GitLab.com SaaS runner, dind works out of the box.
  On self-hosted runners the runner must be privileged or use a dind-capable
  executor.
- Older alternatives: Kaniko / Buildah (build without a daemon). They are
  mentioned only for completeness - plain dind is the default choice here.

---

## services-integration-test.yml

**How the pieces fit:**

- `services:` with `name:` + `alias:` starts a container and gives it a DNS
  name on the job network (`postgres`, `redis`).
- The official `postgres` image reads `POSTGRES_DB`, `POSTGRES_USER`,
  `POSTGRES_PASSWORD` from the environment - so defining them as job
  `variables:` configures the database automatically.
- The job container talks to `postgres:5432` and `redis:6379` directly.
- `nc -z` loops wait for the ports; GitLab waits for the containers to start
  but not for the database inside to accept connections.

**Gotchas:**

- Service hostnames are NOT `localhost` unless you set
  `hostname:` on the service or use the alias - always use the alias.
- Do not put real secrets in job `variables:` in the YAML; use CI/CD settings
  (protected/masked) for anything that matters. The values here are for a
  throwaway test database only.
- If a service takes longer to initialise, increase the wait loop or add a
  retry - Postgres normally prints "ready" within 2-5 seconds.
