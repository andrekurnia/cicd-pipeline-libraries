# GitLab CI - 04 Testing & Quality

Parallel test matrices, report collection and quality gates.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `parallel-matrix-tests.yml` | `parallel: matrix` | run one test job as a grid of versions/suites in parallel and collect all JUnit files |
| `sonarqube-quality.yml` | SonarQube scanner + quality gate | fail the pipeline when the Quality Gate does not pass |

---

## parallel-matrix-tests.yml

**How it works:**

- `parallel: matrix:` expands one job into several. The example creates
  4 jobs: `unit` on Node 18, 20, 22 and `integration` on Node 20.
- Each copy receives the matrix values as environment variables -
  `image: node:${NODE_VERSION}-alpine` uses it before the job starts.
- Parallel copies show up as `test: [18, unit]`, `test: [20, unit]`, ...
  in the pipeline view.

**Matrix syntax:**

```yaml
parallel:
  matrix:
    - NODE_VERSION: ["18", "20", "22"]    # list 1
      SUITE: ["unit", "lint"]             # list 2 -> 3 x 2 = 6 jobs
    - NODE_VERSION: ["20"]                # second entry = extra combos
      SUITE: ["integration"]              # only 1 job
```

**Gotchas:**

- Jobs created by `parallel: matrix` are independent - a failure in one does
  not stop the others.
- Artifact file names must not collide across copies only if you merge them
  yourself; GitLab stores each parallel job's artifacts separately.
- `reports: junit:` accepts a glob (`reports/*-junit.xml`) so each copy can
  write its own file.

---

## sonarqube-quality.yml

**How it works:**

1. `image: sonarsource/sonar-scanner-cli:11` with `entrypoint: [""]` - the
   image's default entrypoint is not a shell, so GitLab needs an empty
   entrypoint to run `script`.
2. `GIT_DEPTH: "0"` fetches the full git history. SonarQube uses blame data
   to decide what is "new code" - with a shallow clone the gate numbers are
   wrong.
3. `sonar-scanner -Dsonar.qualitygate.wait=true` runs the analysis and then
   waits for the gate result; non-green gate -> job fails.
4. `SONAR_TOKEN` and `SONAR_HOST_URL` come from *Settings -> CI/CD -> Variables*
   (mark them Masked + Protected). Do not put them in the YAML.
5. `sonar-project.properties` (in the repo) holds `sonar.projectKey`,
   `sonar.sources`, coverage report paths, etc.

**Gotchas:**

- Without `-Dsonar.qualitygate.wait=true` the scanner exits as soon as the
  analysis is submitted, so the pipeline passes before the gate is evaluated.
- If the Quality Gate should be advisory at first, set
  `allow_failure: true` instead of deleting the job.
- For MR decoration (comments on the MR) the token needs the "Pull Requests"
  permission in SonarQube Cloud; for Server set
  `sonar.pullrequest.*` or use the GitLab ALM integration.
- The scan job does not depend on test reports here - add `needs:` and make
  sure coverage files (e.g. `cobertura-coverage.xml`, JaCoCo XML) exist, or
  point Sonar at the right report paths in the properties file.
