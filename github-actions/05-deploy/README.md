# GitHub Actions - 05 Deploy

## Index

| File | Target | Auth mechanism | Approval gate |
|------|--------|----------------|---------------|
| `k8s-deploy.yml` | Kubernetes (`kubectl set image` + rollout, auto-rollback) | `KUBE_CONFIG` secret (base64 kubeconfig) | `environment` protection rules |
| `ssh-deploy.yml` | VPS over SSH (rsync + atomic `current` symlink) | SSH deploy key via ssh-agent | none (branch-gated) |
| `aws-s3-cloudfront.yml` | Static site on S3 + CloudFront | **OIDC role** - no static keys | none (branch-gated) |
| `environment-promotion.yml` | Staging -> production promotion | your deploy script | `production` environment reviewers |

---

## k8s-deploy.yml

**Flow:** `build-push` job (GHCR image tagged with `github.sha`) ->
`deploy` job (kubectl).

- `environment: name: ${{ inputs.environment }}` makes the deploy job wait
  if that environment has required reviewers configured.
- Kubeconfig arrives as a base64 secret, decoded to `~/.kube/config`; the
  decoding step reads it through `env:` (never inline `${{ secrets }}` in
  `run:` scripts - that is how secrets leak into logs).
- `kubectl set image` + `kubectl rollout status --timeout=180s`: the job only
  succeeds when the new pods become Ready.
- `if: failure()` step runs `kubectl rollout undo` automatically.

**Commands to prepare the secret:**

```bash
base64 -w0 ~/.kube/config     # paste output into secret KUBE_CONFIG
```

---

## ssh-deploy.yml

**Flow:** build -> ssh-agent -> known_hosts -> `mkdir` release dir ->
`rsync -az --delete` -> atomic symlink swap.

- `webfactory/ssh-agent@v0.9.0` loads `SSH_PRIVATE_KEY` into a per-job agent;
  `ssh`/`rsync` pick it up through `SSH_AUTH_SOCK`.
- Writing `SSH_KNOWN_HOSTS` (output of `ssh-keyscan -H host`) prevents
  man-in-the-middle: host keys are verified strictly.
- Server layout: `$TARGET_DIR/releases/<run>-<sha>/` + `$TARGET_DIR/current`.
- `mv -T` needs GNU coreutils (Linux servers).

**Secrets vs variables:** private key and known_hosts are **secrets**;
host, user and path are **variables** (`vars.*`).

---

## aws-s3-cloudfront.yml

**Why OIDC:** instead of storing long-lived AWS keys as secrets,
`permissions: id-token: write` lets the job request a short-lived OIDC token
that AWS IAM exchanges for temporary credentials for `AWS_ROLE_ARN`. Nothing
to rotate, nothing to leak.

**Two halves of the setup:**

1. **AWS side:** IAM Identity Provider for
   `token.actions.githubusercontent.com` + an IAM role whose trust policy
   restricts `sub` to `repo:<owner>/<repo>:ref:refs/heads/main` (or an
   environment), with least-privilege S3/CloudFront permissions.
2. **GitHub side:** variable `AWS_ROLE_ARN`; `id-token: write` in the job.

`aws-actions/configure-aws-credentials@v4` handles the exchange; the AWS CLI
(v2, preinstalled on runners) then just works.

---

## environment-promotion.yml

**The pattern:** one `build` job uploads `release-artifact`; every deploy
job downloads that exact artifact instead of rebuilding.

```
build -> deploy-staging (env: staging) -> deploy-production (env: production, needs approval)
```

- `needs:` chains the jobs and skips downstream jobs if an upstream fails.
- `environment:` on a job does three things: pauses for protection rules
  (required reviewers), exposes environment secrets/variables, and records
  deployments in the repo's Environments/deployments view.
- **Secrets per environment:** environment-level secrets (e.g.
  `STAGING_DEPLOY_KEY`) are only visible to jobs targeting that environment.
- Configure reviewers in *Settings -> Environments -> production*; no YAML
  keyword exists for approvals in GitHub Actions.
