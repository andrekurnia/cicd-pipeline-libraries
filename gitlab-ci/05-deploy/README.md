# GitLab CI - 05 Deploy

Deployment targets: Kubernetes, a plain SSH server, AWS (S3 + CloudFront), and
staging -> production promotion with a manual gate.

## Index

| File | Target | Gate |
|------|--------|------|
| `k8s-deploy.yml` | Kubernetes via kubectl + auto-rollback | automatic on default branch |
| `ssh-deploy.yml` | Any Linux server via ssh + rsync (symlink switch) | manual on default branch |
| `aws-s3-cloudfront.yml` | S3 static site + CloudFront invalidation (OIDC, no keys) | manual on default branch |
| `environment-promotion.yml` | Kubernetes: staging then production | manual + `resource_group` |

---

## k8s-deploy.yml

- Builds and pushes the image tagged with `$CI_COMMIT_SHORT_SHA`, then the
  deploy job writes `~/.kube/config` from base64 `$KUBE_CONFIG_STAGING`.
- `kubectl set image deployment/<name> <container>=<image>:<sha>` changes only
  the image. `kubectl rollout status ... --timeout=180s` waits for readiness;
  on failure the `if ! ...; then kubectl rollout undo; exit 1` block rolls back.
- `resource_group: staging` serialises deploys to staging.
- `environment: url:` puts a link to the running app in the pipeline view.

**Gotchas:**

- Make the deployment strategy's `progressDeadlineSeconds` shorter than your
  `--timeout` so rollout status fails fast instead of hanging.
- The health check (`curl https://staging.example.com/health`) runs after the
  rollout; if it fails, the deploy job is red even though kubectl succeeded.
- For multiple environments, copy `deploy-staging` and swap the `KUBE_CONFIG`
  and `NAMESPACE` variables (or use `environment-promotion.yml`).

---

## ssh-deploy.yml

**Release layout on the server:**

```
/srv/myapp/
  releases/
    3f2a9c1/      <- rsync'ed build
    91b0d2e/
  current -> releases/3f2a9c1
```

- The key is added to `ssh-agent` in `before_script`; `tr -d '\r'` strips
  CRLF in case the variable was pasted on Windows.
- `known_hosts`: set `SSH_KNOWN_HOSTS` from `ssh-keyscan -H <host>` for strict
  checking; without it the job scans on the fly.
- `ln -sfn` + `mv -Tf` replaces the `current` symlink atomically so the web
  server never sees a missing directory.
- Old releases are pruned to the last 5; roll back by pointing `current` at a
  previous folder.

**Gotchas:**

- `DEPLOY_PATH`, `SSH_HOST` are not secrets; `SSH_PRIVATE_KEY` must be masked.
- If the job hangs on "Host key verification failed", `SSH_KNOWN_HOSTS` is
  stale or missing.

---

## aws-s3-cloudfront.yml

- `id_tokens: AWS_ID_TOKEN: aud: https://gitlab.example.com` gives the job a
  signed OIDC JWT. The `aud` value MUST match the audience on the AWS IAM
  OIDC identity provider.
- The script exchanges the JWT for temporary credentials with
  `aws sts assume-role-with-web-identity` and exports them for the following
  `aws s3 sync` / `aws cloudfront create-invalidation` commands.
- `aws s3 sync dist/ s3://$S3_BUCKET/ --delete` removes files that no longer
  exist locally; `--paths "/*"` invalidates everything (use fewer paths for
  cheaper invalidation, e.g. `/index.html` and `/assets/*`).

**Gotchas:**

- The IAM role's trust policy should restrict `token.actions.githubusercontent.com`
  style claims for GitLab: `gitlab.com:sub` like
  `project_path:<group>/<project>:ref_type:branch:ref:main`.
- If `get-caller-identity` fails, the audience or trust conditions are wrong.
- On alpine the package is `aws-cli`; the command is `aws`.

---

## environment-promotion.yml

- `build-image` -> `deploy-staging` (auto on default branch, environment
  `staging`) -> `deploy-production` (`when: manual`, `allow_failure: false`,
  environment `production`, `resource_group: production`).
- The pipeline status shows **blocked** until someone clicks play on
  `deploy-production`; the same SHA image is deployed to both.
- Free tier: manual play + Protected variables + Protected branches.
  Premium/Ultimate: Protected environments and "Deployment approvals" add
  role-based approval gates and restrict who can deploy.

**Gotchas:**

- `needs: [deploy-staging]` means production only becomes playable after
  staging succeeded - that is the staging gate.
- Protected variables (like `KUBE_CONFIG_PRODUCTION`) are only available to
  pipelines on protected branches - keep the default branch protected.
- `resource_group` makes a second production pipeline *wait* (not cancel),
  which is what you want for deploys.
- Environments view (Operate -> Environments) lets you re-deploy or roll back
  to a previous job when a bad release slips through.
