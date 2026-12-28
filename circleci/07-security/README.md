# CircleCI - 07 Security

Where secrets live in CircleCI and how to use them safely.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `secrets-and-contexts.yml` | project env vars, contexts, OIDC notes | check a secret without printing it, and see how contexts + OIDC work |

---

## secrets-and-contexts.yml

**Two secret stores:**

| Store | Where | Visible to | Use for |
|-------|-------|-----------|---------|
| Project Environment Variables | Project Settings -> Environment Variables | every job in the project | non-deploy settings, CI-only tokens |
| Contexts | Org Settings -> Contexts (injected with `context:`) | only jobs that name the context | deploy credentials, prod kubeconfig, cloud keys |

**Restricting contexts** (the important part):

- Context -> Security: limit which *groups* can use the context and which
  *projects* may attach it. Combine with `filters: branches: only: [main]`
  and the `hold` approval job (see `05-deploy/`) so feature branches never
  see production secrets.

**Rules the file demonstrates:**

- Check presence with `[ -z "$X" ]` / `${#X}`; never `echo $SECRET`.
  Masking hides only the literal value - `echo $SECRET | base64` would leak.
- Don't run steps with `set -x` when secrets are in the environment.
- **OIDC:** CircleCI can issue short-lived OIDC tokens (`CIRCLE_OIDC_TOKEN_V2`;
  audience configured in Org Settings -> OIDC). Exchange them with AWS/GCP/
  Vault (`assume-role-with-web-identity` etc.) instead of storing static keys -
  commented example in the file.

**Gotchas:**

- Referencing a context that does not exist fails the workflow with
  "context not found" - create `ci-secrets` (or rename) before pushing.
- Project env vars are available to PR builds from forks too (with
  restrictions depending on settings) - keep deploy secrets ONLY in
  restricted contexts.
- Changing a context value affects every project using it immediately.
- Env vars are injected as plain environment; inside `run` steps use
  `$VAR` / `"$VAR"` (shell), in `parameters`/`when` there is no access to
  env vars - use pipeline parameters instead.
