# GitHub Actions - 07 Security

## Index

| File | What it does | Key features |
|------|--------------|--------------|
| `secrets-oidc-permissions.yml` | Reference: OIDC cloud auth, step-scoped secrets, least-privilege permissions. | `id-token: write`, `configure-aws-credentials@v4`, env mapping |
| `trivy-sarif-scan.yml` | Trivy repo scan -> SARIF upload to code scanning -> fail on HIGH/CRITICAL. | `github/codeql-action/upload-sarif@v3`, `security-events: write` |

---

## secrets-oidc-permissions.yml

**The three rules demonstrated:**

1. **Prefer OIDC over stored cloud keys.** With `permissions: id-token: write`
   the job gets a short-lived token from GitHub; `configure-aws-credentials@v4`
   exchanges it for temporary AWS credentials for `vars.AWS_ROLE_ARN`.
   Nothing long-lived to store or rotate (same idea works for GCP and Azure
   with their official login actions).
2. **Scope secrets to the step that needs them** via `env:`.
   Never paste `${{ secrets.X }}` directly into a `run:` script - the
   interpolation mechanism can leak values into logs or command lines.
3. **Least-privilege permissions.** Workflow-level `permissions: contents: read`
   for everything; add `id-token: write`, `packages: write`, `contents: write`
   etc. only on the specific job that needs them.

**Secrets in `if:`:** `secrets` cannot be referenced in `if:` expressions.
Map to `env:` first and test `if: env.X != ''` (or, on a job, check in a step).

**Where to store what:**

- *Settings -> Secrets and variables -> Actions*: repo secrets + variables.
- *Settings -> Environments*: secrets limited to jobs targeting that environment.
- `GITHUB_TOKEN`: automatic, scoped per job by `permissions:`; expires after the run.

---

## trivy-sarif-scan.yml

**Flow:**

1. `docker run aquasec/trivy fs` scans code, deps and committed secrets;
   writes `trivy.sarif`. `set +e` keeps the step alive on findings and the
   exit code is stored in a step output.
2. `upload-sarif@v3` publishes the report to
   *Security -> Code scanning alerts* (runs even on failure, `if: always()`).
3. The final step fails the job when Trivy signalled findings, so the PR
   check turns red.

**Permissions:** `security-events: write` is required for the SARIF upload.
Private repos need GitHub Advanced Security to use code scanning; public
repos can use it for free.

**Tuning:** change `--severity` (`CRITICAL` only while burning down an
existing backlog); add `--ignore-unfixed` to fail only on fixable issues.
