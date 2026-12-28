# CircleCI - 02 Languages

Ready-made CI configs for Node.js, Java (Maven), Python and Go. Each file is
a complete `.circleci/config.yml` following the same shape - restore cache
-> install -> lint -> test (results stored) -> build -> persist workspace.

## Index

| File | Image | Cache | Test results | Artifact |
|------|-------|-------|--------------|----------|
| `nodejs.yml` | `cimg/node:20.11` | `package-lock.json` -> `~/.npm`, `node_modules` | `reports/` (JUnit) | `dist/` |
| `java-maven.yml` | `cimg/openjdk:21.0.5` | `pom.xml` -> `~/.m2/repository` | `target/surefire-reports` | `target/` (jar) |
| `python.yml` | `cimg/python:3.12.5` | `requirements-dev.txt` -> `~/.cache/pip` | `reports/` (JUnit) | `reports/` |
| `go.yml` | `cimg/go:1.23.1` | `go.sum` -> `$GOPATH/pkg/mod` | coverage profile artifact | `dist/` binary |

---

## Patterns to notice

- **Cache keys from a file checksum**: `{{ checksum "package-lock.json" }}`
  changes whenever dependencies change, so stale caches are never restored.
  The second, shorter key (`npm-deps-`) is a prefix fallback for a partial hit.
- **`store_test_results` needs JUnit XML** in the folder you point it at
  (`npm test` must emit `reports/*.xml` via jest-junit, `pytest` needs
  `--junitxml=reports/junit.xml`, Maven writes surefire reports by default).
- **`persist_to_workspace` / `attach_workspace`** pass build output to later
  jobs (e.g. a deploy job); `store_artifacts` is for humans downloading files
  from the run in the UI.
- **`go.yml` sets `GOPATH` explicitly** so the module cache lives at a known
  path (`/home/circleci/go/pkg/mod`) and can be cached by `save_cache`.
- **`cimg/*` images** are CircleCI's official, CI-optimised images.

---

## Gotchas

- `cimg/openjdk` has Maven preinstalled but not Gradle - swap the command
  and cache path (`~/.gradle`) if you use Gradle.
- `requirements-dev.txt` is assumed to list runtime deps + ruff + pytest +
  pytest-cov; rename it if your project uses `pyproject.toml` only.
- `go.yml` builds `./cmd/app` on linux/amd64; change the package path and
  set `GOOS`/`GOARCH` for other targets.
- `persist_to_workspace` refuses absolute paths and paths outside the working
  directory; keep paths relative to `root: .`.
