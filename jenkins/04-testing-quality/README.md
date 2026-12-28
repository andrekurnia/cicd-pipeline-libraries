# 04 - Testing & Quality

Pipelines focused on running tests fast, reporting results, and enforcing
quality gates.

## Index

| File | What it does | Key plugins |
|------|--------------|-------------|
| `Jenkinsfile.parallel-tests` | Build once, then run unit / API / UI / lint suites **in parallel** with fail-fast. | JUnit |
| `Jenkinsfile.coverage-reports` | JUnit + JaCoCo coverage trend + HTML coverage report link on the build page. | JaCoCo, HTML Publisher |
| `Jenkinsfile.sonarqube-quality-gate` | Runs SonarQube analysis and **fails the build** when the quality gate fails. | SonarQube Scanner |

---

## Jenkinsfile.parallel-tests

**Concept:** after a single Build stage, independent test suites run at the
same time in separate workspaces.

**How the pieces fit:**

- `stash name: 'app'` in Build saves the built output (+ scripts) so other
  workspaces can read it.
- Each parallel stage calls `unstash 'app'` first. Parallel branches get
  **separate workspaces**, so anything not stashed is missing there.
- `failFast true` (inside the stage) + `parallelsAlwaysFailFast()` (option)
  abort remaining branches when any branch fails.
- A stage inside `parallel` can override `agent` (the UI Tests stage uses
  `linux-chrome`).

**When to use:** large suites where sequential runs take too long.
**When not to use:** suites that need the same database/port - they will
collide; run those sequentially or give each its own isolated service.

---

## Jenkinsfile.coverage-reports

**What appears in Jenkins after a build:**

1. **Tests** trend - from `junit` (parses Surefire XML).
2. **Coverage** trend and chart - from `jacoco` (needs `target/jacoco.exec`).
3. **JaCoCo Coverage Report** link in the sidebar - from `publishHTML`.

**Maven goals explained:**

- `mvn test` runs unit tests.
- `jacoco:report` converts `jacoco.exec` into an HTML report under
  `target/site/jacoco`.
- To get `jacoco.exec` produced during tests, configure
  `jacoco-maven-plugin` with `prepare-agent` in `pom.xml`.

**Notes:**

- `fileExists(...)` before `jacoco` avoids a broken build when tests produced
  no exec file (e.g. compile failure).
- `publishHTML` reportDir is relative to the workspace.
- If the HTML report looks unstyled, relax Jenkins CSP (see header comment).
- For Gradle switch commands to `./gradlew test jacocoTestReport` and use
  `build/...` paths.
- Monorepo warning: if coverage is not the main goal of this pipeline, combine
  `junit` + `jacoco` only and drop the `publishHTML` stage.

---

## Jenkinsfile.sonarqube-quality-gate

**Flow:** `mvn verify` -> `withSonarQubeEnv('SonarQube') { mvn sonar:sonar }`
-> `waitForQualityGate abortPipeline: true`.

**Two-way setup (easy to miss):**

1. **Jenkins -> SonarQube:** the server named `SonarQube` with URL + token in
   *Manage Jenkins -> System -> SonarQube servers* (the name must match the
   argument of `withSonarQubeEnv`).
2. **SonarQube -> Jenkins:** a webhook pointing to
   `http://<your-jenkins>/sonarqube-webhook/`. Without it the Quality Gate
   stage waits until timeout and fails.

**Why `abortPipeline: true`:** turns the wait step into a real gate - a red
SonarQube gate stops the pipeline instead of merely logging a warning.

**Tuning:** the gate timeout is 5 minutes; raise it for very large projects.
Keep the `-Dsonar.projectKey` in sync with the key defined in SonarQube.
