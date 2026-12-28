# 07 - Security

Credential handling patterns and automated security gates.

> **Rule zero:** secrets never live in a Jenkinsfile, in the repo, or in build
> logs. They live in Jenkins Credentials and are bound at runtime.

## Index

| File | What it does | Fails the build? | Extra plugins |
|------|--------------|------------------|---------------|
| `Jenkinsfile.credentials-patterns` | Reference of `credentials()` and every `withCredentials` binding type. | n/a (reference) | None (built in) |
| `Jenkinsfile.trivy-scan` | Scans repo for vulnerable deps, committed secrets, misconfigs. | Yes, on HIGH/CRITICAL | Warnings Next Generation |
| `Jenkinsfile.dependency-audit` | `npm audit` gate for high/critical dependency vulns. | Yes, on high/critical | Docker Pipeline |

---

## Jenkinsfile.credentials-patterns

### Two ways to bind credentials

| Way | Scope | Use when |
|-----|-------|----------|
| `environment { X = credentials('id') }` | Whole pipeline (all stages) | A value many stages need, e.g. registry login |
| `withCredentials([...]) { ... }` | Only inside the block | Preferred - least exposure |

### Variable naming cheat sheet

| Credential type in Jenkins | Binding in Jenkinsfile | Variables created |
|----------------------------|------------------------|-------------------|
| Secret text | `string(credentialsId: 'id', variable: 'VAR')` | `VAR` |
| Username with password | `usernamePassword(credentialsId: 'id', usernameVariable: 'U', passwordVariable: 'P')` | `U`, `P` |
| Username with password via `credentials()` helper | `CRED = credentials('id')` | `CRED`, `CRED_USR`, `CRED_PSW` |
| Secret file | `file(credentialsId: 'id', variable: 'VAR')` | `VAR` = **path** to temp file |
| SSH Username with private key | `sshUserPrivateKey(credentialsId: 'id', keyFileVariable: 'K', usernameVariable: 'U')` | `K` = path to key file, `U` |

### Masking rules (important)

- Jenkins replaces the **exact** secret string with `****` in the console log.
- **Derived** values are NOT masked: `base64(secret)`, a token inside a URL,
  a sliced substring. Never print, `echo $SECRET`, or dump `env`.
- `sh '...'` with **single** quotes passes `$VAR` to the shell, which reads the
  env var - the log still gets masked by Jenkins.
- Avoid double quotes around secrets in `sh` commands you echo; let masking
  do its job and do not pass secrets as command-line arguments (visible in
  `ps`). Pipe via stdin where possible (`--password-stdin`).

### Creating credentials

*Manage Jenkins -> Credentials -> System -> Global credentials -> Add Credentials*.
Choose the kind, set the **ID** (that is the string used in the Jenkinsfile),
and a description.

---

## Jenkinsfile.trivy-scan

**What Trivy checks (`--scanners vuln,secret`):**

- `vuln` - known CVEs in OS packages and language dependencies
  (`package-lock.json`, `pom.xml`, `requirements.txt`, ...).
- `secret` - accidentally committed credentials/keys.
  (Add `misconfig` to also flag insecure IaC like Dockerfiles/K8s YAML.)

**Flow:** one `docker run` of the pinned `aquasec/trivy` image:

- `-v "$WORKSPACE:/src"` gives Trivy access to the repo and lets it write the
  SARIF report back into the workspace.
- `--severity HIGH,CRITICAL` limits findings to serious ones.
- `--exit-code 1` makes the step (and build) fail when anything matches.
- `--format sarif --output /src/trivy-fs.sarif` writes the machine-readable
  report **before** the non-zero exit, so the report always exists.

**After the build:** Warnings NG shows the SARIF findings on the build page
(recorded via `post { always }`, even for failed builds because of
`enabledForFailure: true`).

**Tuning:** loosen to `--severity CRITICAL` while cleaning up an existing
backlog; add `--ignore-unfixed` to only fail on fixable issues.

---

## Jenkinsfile.dependency-audit

**Flow:** `npm ci` -> `npm audit --audit-level=high --json > audit-report.json`.

- Exit code 0 = no high/critical issues; 1 = found some.
- The `|| { cat audit-report.json; exit 1; }` prints the JSON to the log on
  failure (otherwise the redirect would hide it) and still fails the step.
- The JSON report is archived for every build as a record.
- Other ecosystems: see the header of the Jenkinsfile for the equivalent
  `pip-audit`, `govulncheck`, `bundle audit`, `composer audit`, OWASP
  dependency-check commands.
