# 05 - Deploy

Deployment pipelines for the most common targets. Each one is self-contained
and stops on failure; pick the one matching your infrastructure.

## Index

| File | Target | Rollback strategy | Needs on agent / Jenkins |
|------|--------|-------------------|--------------------------|
| `Jenkinsfile.k8s-deploy` | Kubernetes Deployment via `kubectl` | Auto `rollout undo` on failure | `kubectl`; secret-file cred `kubeconfig-<env>` |
| `Jenkinsfile.helm-deploy` | Kubernetes via Helm chart | `--atomic` reverts failed release | `helm` v3; secret-file cred `kubeconfig-<env>` |
| `Jenkinsfile.ssh-deploy` | Plain Linux server over SSH | Previous release folders kept; flip `current` symlink back | `ssh`, `rsync`; SSH-key credential |
| `Jenkinsfile.aws-s3-sync` | S3 static site + optional CloudFront invalidation | Re-run pipeline with older build | `aws` CLI v2; AWS credential |
| `Jenkinsfile.environment-promotion` | Staging -> manual approval -> Production | Do not promote; previous prod artifact stays live | Deploy scripts in repo |

---

## Jenkinsfile.k8s-deploy

**Flow:** `kubectl set image` -> `kubectl rollout status` (blocks up to 180s).

- `kubectl set image deployment/<name> <container>=<image>:<tag>` starts a new
  rollout; `rollout status` exits non-zero if the new pods never become ready.
- **Auto rollback:** `post { failure }` runs `kubectl rollout undo`, returning
  to the previous ReplicaSet revision.
- `IMAGE_TAG` empty -> deploys `${BUILD_NUMBER}` as the tag.
- The kubeconfig is injected as a temporary file and exposed as `$KUBECONFIG`
  via a Jenkins **Secret file** credential; nothing is written to the repo.

**To adapt:** `IMAGE_REPO`, `DEPLOYMENT`, `CONTAINER`, and the namespace
pattern (`my-app-${ENVIRONMENT}`). Create one Secret-file credential per
environment named `kubeconfig-staging`, `kubeconfig-production`, etc.

---

## Jenkinsfile.helm-deploy

**Flow:** `helm lint` -> `helm upgrade --install ... --atomic --wait`.

| Flag | Meaning |
|------|---------|
| `upgrade --install` | Install if the release does not exist, otherwise upgrade - idempotent |
| `-f values-<env>.yaml` | Per-environment values file on top of `values.yaml` |
| `--set image.tag=<tag>` | Overrides the image tag (chart must use `.Values.image.tag`) |
| `--atomic` | If the release fails to become ready, automatically roll back |
| `--wait --timeout 5m` | Block until all resources are ready, max 5 minutes |
| `--namespace X --create-namespace` | Create the namespace if missing |

**Chart assumptions:** `charts/my-app` contains `values-<env>.yaml` per
environment, and the deployment template references `.Values.image.repository`
and `.Values.image.tag`.

---

## Jenkinsfile.ssh-deploy

**Layout on the server:**

```
/var/www/my-app/
  releases/
    41/  <- files rsynced by build #41
    42/  <- files rsynced by build #42
  current -> releases/42   (symlink served by nginx/app)
```

**How it works:**

1. `sshagent(credentials: [...])` loads the deploy key into a temporary agent.
2. `mkdir -p releases/$BUILD_NUMBER` on the server.
3. `rsync -az --delete dist/ host:releases/$BUILD_NUMBER/` uploads the build.
4. `ln -sfn` to `current.tmp` then `mv -T` renames it onto `current` - an
   **atomic** swap, so the server never serves a half-written release.

**Rollback:** point `current` back at the previous release folder (or just
re-run an older build's deploy stage).

**Notes:**

- `StrictHostKeyChecking=accept-new` trusts the host key on first contact
  (OpenSSH 7.6+). For stricter security pre-populate `~/.ssh/known_hosts`.
- `mv -T` is GNU coreutils (Linux). On BSD/macOS servers drop `-T`.
- `disableConcurrentBuilds()` prevents two builds racing on the symlink.

---

## Jenkinsfile.aws-s3-sync

**Flow:** build -> `aws s3 sync dist/ s3://bucket/prefix/ --delete` ->
`aws cloudfront create-invalidation --paths "/*"`.

- `--delete` removes bucket objects that no longer exist locally (true sync).
- `--exclude "*.map"` keeps source maps private.
- The AWS credential is injected by the AWS Credentials plugin binding and
  only exists as env vars inside the `withCredentials` block.
- CloudFront invalidation is behind a `booleanParam` and a `when` guard, so
  you can sync without busting cache.

**IAM permissions needed (least privilege):** `s3:ListBucket`,
`s3:PutObject`, `s3:DeleteObject` on the bucket/prefix, and
`cloudfront:CreateInvalidation` on the distribution.

---

## Jenkinsfile.environment-promotion

**Pattern:** *Build once, deploy many.* The exact same artifact that passed
staging is promoted to production - no rebuild between environments.

**Flow:**

1. **Build** - produces `dist/`, `stash`es it, archives it.
2. **Deploy Staging** - `unstash`, deploy, hit `/health` to smoke test.
3. **Approve Production** - `input` directive pauses the build until a member
   of the `release-managers` group clicks *Promote to production*.
   Rejecting the input aborts the build (`post { aborted }`).
4. **Deploy Production** - `unstash` the SAME stash and deploy.

**Why no pipeline-level `timeout`:** a global timeout also counts time spent
waiting for a human. If you need an approval deadline, use the `input` **step**
inside `script { timeout(time: 1, unit: 'HOURS') { input ... } }` or have
someone abort the paused build.

**Customizing the approver:** `submitter 'release-managers'` accepts a comma
separated list of users/groups. Uncomment `submitterParameter` to record the
approver's name in a variable.
