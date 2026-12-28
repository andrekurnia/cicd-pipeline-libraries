# GitHub Actions - 03 Docker

Building images and running tests with containers.

## Index

| File | What it does | Key actions |
|------|--------------|-------------|
| `build-push-ghcr.yml` | Buildx build -> push to `ghcr.io` with metadata tags; PRs build only. | `docker/setup-buildx-action@v3`, `docker/login-action@v3`, `docker/metadata-action@v5`, `docker/build-push-action@v6` |
| `services-integration-test.yml` | Starts Postgres + Redis as runner `services:` with health checks, then runs integration tests. | `actions/checkout@v4`, `actions/setup-node@v4` |

---

## build-push-ghcr.yml

**Why GHCR needs no extra secrets:** GitHub injects `GITHUB_TOKEN`
(`${{ secrets.GITHUB_TOKEN }}`) into every run. With `packages: write` it can
push to `ghcr.io/<owner>/<repo>`. Login uses `github.actor` + that token.

**The tag matrix from metadata-action:**

| `type=` entry | What it produces | When |
|---------------|------------------|------|
| `sha` | `sha-<short sha>` | every build (immutable) |
| `ref,event=branch` | branch name, e.g. `main` | branch pushes |
| `ref,event=pr` | `pr-123` | pull requests |
| `semver,pattern={{version}}` | `1.2.3` | on tag `v1.2.3` |
| `raw,value=latest` + `enable={{is_default_branch}}` | `latest` | default branch only |

**PR behaviour:** `push:` is false on `pull_request`, and the login step is
skipped - so PRs validate the Dockerfile without touching the registry.

**Caching:** `cache-from: type=gha` / `cache-to: type=gha,mode=max` reuses
build layers via GitHub Actions cache (no registry cache needed).

**Other registries:** change the login `registry`, the `images:` value in
metadata-action, and add the registry credentials as secrets.

---

## services-integration-test.yml

**How services work:**

1. Runner starts each `services` container before the job's steps.
2. `ports: ["5432:5432"]` publishes the port on the runner's `localhost`.
3. `options: --health-cmd ...` makes the runner wait until health checks pass
   (without it, steps may start before the DB is ready).
4. Your test step connects to `localhost:5432` using the URL in `env:`.

**Two `env:` blocks - don't confuse them:**

- `services.postgres.env` = variables inside the Postgres container
  (`POSTGRES_DB`, ...).
- `jobs.<id>.env` = variables for your own steps (`DATABASE_URL`, ...).

**When to use something else:**

- Multiple apps + a shared network -> use `docker compose` in a step.
- Tests that should run *inside* a built image -> job-level `container:`.
