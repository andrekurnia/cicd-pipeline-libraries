# Azure Pipelines - 02 Languages

Ready-made CI pipelines for Node.js, Java (Maven), Python and Go. All
follow the same shape - tool setup -> cache -> install/lint/test -> build ->
publish artifact.

## Index

| File | Tooling | Test results | Artifact |
|------|---------|--------------|----------|
| `nodejs.yml` | `NodeTool@0` (`20.x`) + `Cache@2` (npm) | jest-junit via `PublishTestResults@2` + Cobertura via `PublishCodeCoverageResults@2` | `dist/` |
| `java-maven.yml` | `JavaToolInstaller@0` (JDK 21, preinstalled) + `Cache@2` (.m2) | `Maven@4` with `publishJUnitResults: true` (surefire) | `target/` jar |
| `python.yml` | `UsePythonVersion@0` (3.12) + `Cache@2` (pip) | pytest JUnit XML via `PublishTestResults@2` + coverage XML via `PublishCodeCoverageResults@2` | `dist/` wheel + sdist |
| `go.yml` | `GoTool@0` (1.23.1) + `Cache@2` (module cache) | `go test -race` + coverage profile artifact | `dist/` binary |

---

## Patterns to notice

- **`Cache@2`**: `key` is a string expression (`npm | "$(Agent.OS)" | package-lock.json`);
  `"$(Agent.OS)"` is expanded at runtime, the file name is hashed by the task.
  `restoreKeys` gives a partial-hit fallback. Path = where the tool caches.
- **`NodeTool@0` / `JavaToolInstaller@0`**: Microsoft-hosted images already
  contain many versions; `jdkSourceOption: PreInstalled` picks the bundled
  JDK instead of downloading one.
- **`UsePythonVersion@0` / `GoTool@0`**: add the requested version to PATH
  (downloading it when the image does not carry it). `GoTool@0` takes
  `version:`; `UsePythonVersion@0` takes `versionSpec:`.
- **Module caches for Go / pip**: cache the download folders
  (`GOMODCACHE`, `--cache-dir`) via `Cache@2` keyed on `go.sum` /
  `requirements-dev.txt`; `go env -w GOMODCACHE=...` points Go at the
  cached folder.
- **`Maven@4`** runs Maven and can publish JUnit results itself
  (`publishJUnitResults: true`) - no separate PublishTestResults task needed.
- **`PublishTestResults@2` / `PublishCodeCoverageResults@2`** with
  `condition: always()` - reports are published even when tests fail.
- **Stages with `dependsOn`**: `Test` -> `Build`; Build only runs when Test
  passes (default condition).

---

## Gotchas

- Jest must emit both a JUnit file (jest-junit reporter) and a Cobertura file
  (`coverageReporters: ['text', 'cobertura']`) for the two publish tasks to
  find them.
- `PublishCodeCoverageResults@2` accepts `summaryFileLocation` only (v2
  simplified the inputs vs v1); it supports Cobertura and JaCoCo formats.
- Maven's `-Dmaven.repo.local=` must point to the cached path or the cache
  has no effect.
- On Windows agents, switch `bash:` to `script:`/`pwsh:`; the files here
  target `ubuntu-latest`.
- `Maven@4` `jdkVersionOption` uses the short form (`1.21`); adjust for 17
  (`1.17`).
- `python.yml` assumes `requirements-dev.txt` (runtime + pytest/ruff/pytest-cov)
  and a `pyproject.toml` or `setup.py` that `python -m build` can package.
- `go.yml` builds `./cmd/app` on linux/amd64; change the package path and
  set `GOOS`/`GOARCH` for other targets.
