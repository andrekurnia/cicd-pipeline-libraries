# 02 - Languages

Ready-to-adapt CI pipelines per language. All four use an **ephemeral Docker
agent** (`agent { docker { image ... } }`), so the Jenkins agent only needs
Docker - no language runtime has to be installed on the host.

## Index

| File | Stack | Image | Reports | Artifact |
|------|-------|-------|---------|----------|
| `Jenkinsfile.nodejs` | Node.js (npm) | `node:20-alpine` | JUnit via test reporter | `dist/**` |
| `Jenkinsfile.java-maven` | Java 17 + Maven | `maven:3.9-eclipse-temurin-17` | Surefire JUnit XML | `target/*.jar` |
| `Jenkinsfile.python` | Python 3.12 | `python:3.12-slim` | pytest `--junitxml` | `dist/*.whl` |
| `Jenkinsfile.go` | Go 1.22 | `golang:1.22` | coverage summary in log | `bin/app` |

## Common shape of all four

```
Install/Deps -> Lint (or Vet) -> Test (publish JUnit) -> Build/Package (archive artifact)
```

Every file includes:

- `options` with timeout, build rotation and timestamps.
- `post { always { cleanWs() } }` so nothing leaks onto the agent.
- A header comment listing placeholders you must change.

## Things that differ per language

**Node.js**

- `npm ci` needs a committed `package-lock.json`.
- Default `npm test` output is not JUnit XML. Configure your reporter
  (for example `jest-junit`) to write `reports/junit.xml`, or the `junit`
  step will find nothing (`allowEmptyResults: true` keeps the build green).

**Java / Maven**

- `args '-v /root/.m2:/root/.m2'` reuses the Maven cache between builds.
  Remove it if the agent's `/root/.m2` does not exist or you want isolation.
- `-B` runs Maven in batch mode, which keeps logs clean.
- If Maven/JDK are installed directly on agents instead, swap the docker agent
  for `agent { label 'linux' }` + `tools { maven 'Maven-3.9'; jdk 'JDK-17' }`.
  Tool names must match **Manage Jenkins -> Tools** exactly.

**Python**

- Packages are installed inside the throwaway container, so there is no venv
  step to clean up.
- `python -m build --wheel` requires a `pyproject.toml` (or `setup.py`).

**Go**

- `go test` cannot produce JUnit XML by itself; use `gotestsum` if you need
  Jenkins test trends.
- `-race` needs cgo, so it is intentionally not used with `CGO_ENABLED=0`.
- `GOFLAGS=-mod=readonly` fails the build if `go.mod`/`go.sum` are stale.

## Docker agent requirements (all files in this folder)

- Plugin: **Docker Pipeline** (`docker-workflow`).
- Agents need Docker Engine and the Jenkins user in the `docker` group.
- The `junit` step comes from the bundled **JUnit** plugin.
- `timestamps()` comes from the **Timestamper** plugin.
