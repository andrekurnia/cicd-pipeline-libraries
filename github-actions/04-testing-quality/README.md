# GitHub Actions - 04 Testing & Quality

## Index

| File | What it does | Key features |
|------|--------------|--------------|
| `matrix-sharded-tests.yml` | Same tests on Node 18/20/22 in parallel. | `strategy.matrix`, `fail-fast: false`, `max-parallel`, unique artifact names |
| `sonarqube-quality.yml` | Tests with coverage -> Sonar scan -> Quality Gate enforced. | `SonarSource/sonarqube-scan-action@v5`, `SonarSource/sonarqube-quality-gate-action@v1`, `fetch-depth: 0` |

---

## matrix-sharded-tests.yml

- `strategy.matrix.node: ['18','20','22']` creates **3 parallel jobs**; each
  gets its own runner and workspace.
- `fail-fast: false` keeps the other versions running when one fails (the
  default `true` cancels them).
- `max-parallel: 3` caps concurrency (useful for paid runner limits).
- Inside the job, reference values as `${{ matrix.node }}`.
- **Artifact names must be unique** with `upload-artifact@v4`; without the
  matrix value, three jobs uploading `junit-report` collide and fail.

**Sharding large suites** (split tests into N groups) uses the same idea:
add an axis like `shard: [1, 2, 3, 4]` and pass it to your test runner
(e.g. Jest `--shard=${{ matrix.shard }}/4`).

---

## sonarqube-quality.yml

**Setup checklist:**

1. Settings -> Secrets and variables -> Actions:
   - **Variable** `SONAR_HOST_URL` (`https://sonarcloud.io` or your server)
   - **Secret** `SONAR_TOKEN`
2. `sonar-project.properties` in the repo root with `sonar.projectKey`,
   `sonar.organization` (SonarCloud) and `sonar.sources`.
3. The coverage report must be where Sonar expects it (e.g.
   `sonar.javascript.lcov.reportPaths=coverage/lcov.info`).

**Why `fetch-depth: 0`:** the default checkout is shallow (depth 1); Sonar
needs full history to assign issues to the right author/commit.

**Why the extra quality-gate step:** the scan action only *submits* analysis.
`sonarqube-quality-gate-action` polls the server for the task result and
fails the job when the gate is not `OK` - that is what turns Sonar into a
real gate.

**Versions:** action major versions are pinned (`@v5`, `@v1`); check their
GitHub release pages when upgrading.
