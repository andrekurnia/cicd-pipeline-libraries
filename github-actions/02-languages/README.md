# GitHub Actions - 02 Languages

Per-language CI workflows. All run on `ubuntu-latest` GitHub-hosted runners
with official `setup-*` actions that also handle dependency caching.

## Index

| File | Stack | Setup action | Cache | Artifacts |
|------|-------|--------------|-------|-----------|
| `nodejs.yml` | Node.js 20 | `actions/setup-node@v4` | `cache: npm` | `dist/`, JUnit XML |
| `java-maven.yml` | Java 17 + Maven | `actions/setup-java@v4` | `cache: maven` | `target/*.jar`, Surefire XML |
| `python.yml` | Python 3.12 | `actions/setup-python@v5` | `cache: pip` | `dist/*.whl`, JUnit XML |
| `go.yml` | Go (go.mod) | `actions/setup-go@v5` | `cache: true` | `bin/app`, coverage.out |

## Common flow

```
checkout -> setup-<lang> (with cache) -> install -> lint -> test -> build -> upload artifacts
```

## Things to remember

- **Caching is free with setup actions**: `cache: npm` / `cache: maven` /
  `cache: pip` / `cache: true` (Go) is enough; you rarely need
  `actions/cache@v4` manually.
- **`if: always()`** on the test-report upload step: steps after a failed
  step are skipped unless their `if` says otherwise.
- **Unique artifact names** are mandatory in `upload-artifact@v4`. With a
  matrix, use `name: junit-node-${{ matrix.node }}`.
- **Version pinning**: `go-version-file: go.mod` avoids maintaining a second
  version number for Go. For Node/Java/Python the version is in the workflow.
- `npm ci` needs a committed `package-lock.json`; `npm test` must be
  configured to emit JUnit XML if you want the report artifact.
