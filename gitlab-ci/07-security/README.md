# GitLab CI - 07 Security

Secrets done right, short-lived tokens, and vulnerability scanning.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `secrets-and-oidc.yml` | CI/CD variables + `CI_JOB_TOKEN` + `id_tokens:` | how to check, pass and federate secrets without leaking or storing long-lived keys |
| `trivy-scan.yml` | Trivy fs + image scan | fail (or warn) on HIGH/CRITICAL vulnerabilities in dependencies, secrets, IaC and the container image |

---

## secrets-and-oidc.yml

**The three kinds of credentials in GitLab CI:**

| Kind | Lifetime | Where it comes from | Use for |
|------|----------|---------------------|---------|
| CI/CD variable | Static until rotated | *Settings -> CI/CD -> Variables* | deploy tokens, API keys, kubeconfig (File type) |
| `CI_JOB_TOKEN` | Per job, automatic | GitLab | this project's registry, API calls, allowed projects |
| OIDC `id_tokens` | Minutes, per job | `id_tokens:` block + IdP trust | AWS / GCP / Vault / Azure federation - no stored key |

**Rules the file demonstrates:**

- Never `echo` a secret; test presence with `[ -n "$X" ]` or print `${#X}`.
  Masking only hides the literal value - `echo $SECRET | base64` would leak.
- **Masked** variables are hidden in logs; **Protected** ones only exist on
  protected branches/tags; **File** variables give you a path to the value
  (ideal for kubeconfig/ssh keys/service-account JSON).
- `oidc-token-demo` requests a JWT with a specific audience. The same pattern
  in production is in `05-deploy/aws-s3-cloudfront.yml`
  (`aws sts assume-role-with-web-identity`).

**Gotchas:**

- A masked variable must be a single line, at least 8 characters, with a
  restricted character set - otherwise GitLab refuses to save it as masked.
- File variables: `$FILE_DEPLOY_KEY` is a path, so read the content with
  `cat "$FILE_DEPLOY_KEY"` or pass the path to tools (`kubectl --kubeconfig`).
- Cross-project `CI_JOB_TOKEN` access must be allowed by the TARGET project
  (*Settings -> CI/CD -> Job token permissions*), and token scope can be
  restricted in the same place (GitLab 16+).
- Protected variables are simply missing (empty) on unprotected branches -
  that is usually why a job "cannot find" a secret on feature branches.

---

## trivy-scan.yml

**Two scans:**

1. `trivy-fs` - scans the source tree in the `security` stage: dependency
   advisories (`vuln`), hardcoded secrets (`secret`), IaC/Dockerfile
   misconfigurations (`misconfig`).
2. `build-image` + `trivy-image` - builds the image with dind, saves it to
   `image.tar`, and scans the tar with `trivy image --input`. The scan does
   not need a registry login.

**Output & gate:**

- First trivy call writes JSON (artifact) and exits 1 on HIGH/CRITICAL
  (`--exit-code 1`); the second prints a table to the job log for humans.
  Note the JSON call is first so the artifact exists even when the gate fails.
- `allow_failure: true` keeps the pipeline green while you work through the
  backlog. Remove it (or set false) to make the scan blocking.
- `--severity HIGH,CRITICAL` is the usual starting point; add `MEDIUM` when
  the team wants it.

**Gotchas:**

- Trivy's DB downloads on every cache miss; the `.trivycache/` cache key
  keeps most jobs fast. If a job cannot write there, the image is running as
  non-root - set `TRIVY_CACHE_DIR=/tmp/trivy` instead.
- `--ignore-unfixed` (not enabled here) hides vulnerabilities with no fix
  available - often useful to make the gate actionable.
- `entrypoint: [""]` is required because the trivy image entrypoint is
  `trivy` itself, not a shell.
- A `.trivyignore` file in the repo can accept specific CVEs with a comment;
  review it like code.
