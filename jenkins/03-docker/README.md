# 03 - Docker

Pipelines that build, run and test with Docker. Choose based on your goal:
build an image, define the build environment, or spin up test services.

## Index

| File | What it does | Needs |
|------|--------------|-------|
| `Jenkinsfile.docker-build-push` | Builds the repo's Dockerfile and pushes `<image>:<buildnumber>` and `:latest` to a registry. | Docker Pipeline plugin, registry credential |
| `Jenkinsfile.docker-agent` | Runs all stages inside an image **built from the repo's** `docker/Dockerfile.ci`. | `docker/Dockerfile.ci` in repo |
| `Jenkinsfile.docker-compose` | Starts services with `docker compose up --wait`, runs integration tests, tears down. | Compose v2.17+, `docker-compose.test.yml` |

---

## Jenkinsfile.docker-build-push

**Flow:** `docker.withRegistry(...) { docker.build(...); image.push(); image.push('latest') }`

**How the pieces work:**

- `docker.withRegistry(url, credentialsId)` logs into the registry for the
  duration of the block. `credentialsId` is a **Username with password**
  Jenkins credential.
- `docker.build("name:tag")` runs `docker build` on the workspace and returns
  an image handle (`./Dockerfile` is used by default).
- `image.push()` pushes the tag the image was built with.
- `image.push('latest')` pushes a second tag pointing at the same image.

**Default registry URLs:**

| Registry | `REGISTRY` value |
|----------|------------------|
| Docker Hub | `https://index.docker.io/v1/` |
| GitHub Container Registry | `https://ghcr.io` |
| Harbor / private | `https://harbor.example.com` |

**Tip:** pushing `latest` on every build is convenient for dev but risky for
production. In a real pipeline restrict it, e.g. with
`when { branch 'main' }` in a Multibranch job (see `01-basics/Jenkinsfile.multibranch`).

**Agent requirement:** Docker Engine on the agent, Jenkins user allowed to use it.

---

## Jenkinsfile.docker-agent

**Why use it:** guarantees every developer and the CI server build with the
exact same tool versions, and Jenkins agents stay clean (only Docker installed).

**How it works:**

1. On every build Jenkins runs `docker build` on `docker/Dockerfile.ci`
   (`dir` + `filename`).
2. All `stages` run inside a container started from that image, with the
   workspace mounted.
3. `args '-v /tmp:/tmp'` mounts the agent's `/tmp` into the container - remove
   it if you do not need it.
4. `additionalBuildArgs '--pull'` forces Docker to check for a newer base image.

**Dockerfile.ci usually looks like:**

```dockerfile
FROM node:20-alpine
RUN apk add --no-cache make git
WORKDIR /ws
```

(No `COPY`/`CMD` needed - Jenkins mounts the code and runs its own command.)

---

## Jenkinsfile.docker-compose

**Why use it:** integration tests against real Postgres/Redis/... instead of
mocks, while staying isolated per build.

**How it works:**

1. `docker compose -f docker-compose.test.yml up -d --wait` starts services in
   the background and blocks until health checks pass.
2. The test script talks to the services via `localhost:<published port>`
   (services must publish ports or use a shared network).
3. `post { always }` runs `docker compose down -v --remove-orphans`, which
   removes containers **and volumes** even if the tests failed.

**Gotchas:**

- `--wait` needs Docker Compose v2.17 or newer.
- Tests run on the agent host (not inside compose), so the agent needs the
  test runtime installed, or run this from a docker-agent stage instead.
- Two concurrent builds on the same agent would collide on published ports -
  use `disableConcurrentBuilds()` (already set in the example) or unique ports.
