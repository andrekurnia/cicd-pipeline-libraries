# GitLab CI - 02 Languages

Ready-made pipelines for Node.js, Java (Maven), Python and Go. Each one uses
the same shape - lint -> test (with reports) -> build (with artifact) - so once
you know one, you can read the others.

## Index

| File | Image | Test command | Report | Build artifact |
|------|-------|--------------|--------|----------------|
| `nodejs.yml` | `node:20-alpine` | `npm test` (+ jest-junit) | JUnit + coverage regex | `dist/` |
| `java-maven.yml` | `maven:3.9-eclipse-temurin-21` | `mvn -B test` | surefire JUnit XML | `target/*.jar` (+ optional Maven registry publish) |
| `python.yml` | `python:3.12-slim` | `pytest` | JUnit + Cobertura | wheel in `dist/` |
| `go.yml` | `golang:1.23-alpine` | `go test ./... -coverprofile` | Cobertura via gocover-cobertura | `bin/app` |

---

## Common pattern in all four

```yaml
default:
  image: <toolchain image>
  before_script:
    - <version check>
cache:                       # keyed on the lock file
  key: { files: [<lockfile>] }
  paths: [...]
<lint job>   stage: test -> rules: MR + default branch
<test job>   stage: test -> needs: [lint] -> artifacts: reports: junit/coverage
<build job>  stage: build -> needs: [test] -> artifacts: paths: [dist/...]
```

**Why cache the package manager folder, not the installed packages?**
`npm ci`, `pip install` and `mvn` are all reliable when they can reuse
downloaded artifacts. Caching the download location (`.npm/`, `PIP_CACHE_DIR`,
`.m2/repository/`) is safer than caching `node_modules` or a virtualenv.

---

## File-by-file notes

### nodejs.yml

- `jest-junit` is assumed as a dev dependency; the env vars
  `JEST_JUNIT_OUTPUT_DIR/NAME` tell the reporter where to write.
- `coverage:` regex parses the istanbul "All files" line from the log.

### java-maven.yml

- `MAVEN_OPTS` moves the local repo inside the project dir so it can be cached.
- `mvn-test` uses surefire's XML directly - no extra plugin needed.
- `mvn-deploy` is optional and runs only on tags; it writes a minimal
  `settings.xml` using `CI_JOB_TOKEN` as a `Job-Token` header (GitLab's
  documented way to publish Maven packages with the job token).

### python.yml

- Lint (`ruff`) is `allow_failure: true` so style issues do not block merges
  until the team is ready - remove that line to make it blocking.
- Coverage is uploaded as **Cobertura** for the MR diff view
  (`coverage_report.coverage_format: cobertura`).
- `python -m build` produces sdist + wheel in `dist/`.

### go.yml

- `GOMODCACHE` and `GOCACHE` point inside the project dir so the cache works.
- `gocover-cobertura` converts Go's coverage profile to Cobertura (GitLab
  cannot read `coverage.out` directly).
- `CGO_ENABLED: "0"` gives a static binary; `-X main.version=...` stamps the
  commit SHA into the binary if your `main` has a `version` var.

---

## Gotchas

- All four set `when: always` on test artifacts so reports survive a failing
  test job (GitLab still shows JUnit results and failures in the MR).
- `needs: [lint]` means a failing lint blocks test. If lint is meant to be
  advisory, keep `allow_failure: true` on lint (as in `python.yml`).
- Build jobs run only on the default branch / tags in the Node.js, Python and
  Go files - change the `rules:` if you want build results on MRs too.
- Image versions are pinned on purpose; bump them deliberately.
