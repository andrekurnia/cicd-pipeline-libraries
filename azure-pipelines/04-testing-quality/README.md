# Azure Pipelines - 04 Testing & Quality

Parallel test matrices and quality gates.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `matrix-tests.yml` | `strategy: matrix` | run unit tests on Node 18/20/22 in parallel with per-cell JUnit results |
| `sonarqube-quality.yml` | SonarQube tasks (`@6`) | analyze with full git history and fail on a red Quality Gate |

---

## matrix-tests.yml

- `matrix:` cells are named (`node18`, `node20`, `node22`); the keys under
  each cell become variables in that job copy - `$(nodeVersion)` is read by
  `NodeTool@0` and in the test step.
- `failFast: false` keeps the other cells running when one fails (Azure's
  default is `true`).
- `maxParallel: 3` caps how many cells run at once (useful for licensed
  parallel jobs).
- Each cell writes `junit-<version>.xml`, so `PublishTestResults@2` with
  `junit/junit-*.xml` picks up every copy's results with `condition: always()`.
- `testRunTitle` includes the version so runs are distinguishable in the
  Tests tab.

**Gotchas:**

- Matrix variables are plain strings - quote `'18.x'` style values in YAML.
- Matrix copies count against your parallel jobs: 3 cells = 3 parallel jobs
  while they run.
- If you need OS x version, add `vmImage` to each cell and use
  `pool: vmImage: $(vmImage)` at job level instead of pipeline level.

---

## sonarqube-quality.yml

**Three tasks from the SonarSource extension:**

1. `SonarQubePrepare@6` - downloads the scanner, generates config from the
   service connection (`sonar-service-connection`) + `extraProperties`.
2. `SonarQubeAnalyze@6` - runs the scan.
3. `SonarQubePublish@6` - polls the Quality Gate (`pollingTimeoutSec: 300`);
   a failed gate marks the pipeline failed.

**Why `fetchDepth: 0`:** the default checkout is a shallow clone; Sonar needs
full history/blame to calculate "new code" metrics correctly.

**Coverage:** the test step writes `coverage/lcov.info` and
`sonar.javascript.lcov.reportPaths` points Sonar at it - swap for
`sonar.coverage.jacoco.xmlReportPaths` / `sonar.python.coverage.reportPaths`
for Java / Python.

**Gotchas:**

- `sonarOrganization` is only needed on SonarQube Cloud (SaaS); omit it for
  SonarQube Server.
- The project key must match the project in SonarQube (`my-group_my-project`
  in Cloud auto-keys).
- If the gate should warn instead of failing, set `continueOnError: true` on
  `SonarQubePublish@6` (or `sonar.qualitygate.ignoreFailures`).
- Create the SonarQube service connection from a token (SonarQube Server:
  *Administration -> Security -> Users -> Tokens*; Cloud: *My Account ->
  Security*).
