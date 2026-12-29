# Use Cases (common -> intermediate -> advanced)

End-to-end workflows you can copy as a **starting point for a real project**.
Each tier builds on the previous one and adds what teams usually need next.

> All files here are workflows: in the real repo they live under
> `.github/workflows/<your-name>.yml`.

## Tiers

| Tier | File | What you get |
|------|------|--------------|
| **common** | `common/01-webapp-pages-cicd.yml` | Web app lint -> test -> build -> deploy to GitHub Pages (main only). |
| **common** | `common/02-docker-image-ci.yml` | Test -> build container -> push to GHCR with SHA/branch/semver tags. PRs build but never push. |
| **common** | `common/03-scheduled-e2e.yml` | Nightly cron (or manual) E2E run against a Postgres service container: migrate/seed -> E2E suite -> always-uploaded reports -> Slack alert on failure. |
| **intermediate** | `intermediate/01-microservice-release.yml` | Full release: test -> push image -> deploy staging + smoke test -> manual approval -> deploy production with auto-rollback -> Slack result. |
| **intermediate** | `intermediate/02-monorepo-path-filters.yml` | Monorepo: detect changed folders with `dorny/paths-filter` and build only affected services (+ services that depend on shared libs). |
| **intermediate** | `intermediate/03-terraform-plan-apply.yml` | Terraform on `infra/**` changes: fmt/init/validate/plan, upload the saved plan, then on `main` a `production` environment gate releases `terraform apply tfplan`. |
| **advanced** | `advanced/01-gitops-argocd-release.yml` | GitOps: CI commits the new image tag into a Kustomize overlay in a separate repo; Argo CD syncs the cluster. |
| **advanced** | `advanced/02-cross-platform-release.yml` | Push a `v*` tag -> matrix build on linux/windows/macOS -> checksums -> GitHub Release with assets. |
| **advanced** | `advanced/03-supply-chain-release.yml` | Push a `v*` tag -> multi-arch (amd64 + arm64) image -> Trivy scan -> Syft SPDX SBOM -> cosign sign + attest + verify, all addressed by digest. |

## How to reuse a use case

1. Copy the file to `<your-repo>/.github/workflows/<your-name>.yml`.
2. Replace every `CHANGE ME` value and `<PLACEHOLDER>` (org, repo, image,
   namespaces, URLs, scripts).
3. Create the repository secrets / Environments listed in the file header:
   - `01-microservice-release.yml`: `KUBE_CONFIG_STAGING`,
     `KUBE_CONFIG_PRODUCTION`, `SLACK_WEBHOOK_URL`; Environments `staging`
     and `production` (add Required reviewers on `production`).
   - `01-gitops-argocd-release.yml`: `GITOPS_TOKEN` (contents: write on the
     GitOps repo).
   - `03-scheduled-e2e.yml`: optional `SLACK_WEBHOOK_URL` secret (the Slack
     step skips itself when the secret is empty).
   - `03-terraform-plan-apply.yml`: secrets `AWS_ACCESS_KEY_ID`,
     `AWS_SECRET_ACCESS_KEY`; repository variables `AWS_REGION`,
     `TF_STATE_BUCKET`, `TF_STATE_KEY`, `TF_LOCK_TABLE`; Environment
     `production` with Required reviewers (the approval gate).
   - `03-supply-chain-release.yml`: secrets `COSIGN_PRIVATE_KEY`,
     `COSIGN_PASSWORD`, `COSIGN_PUBLIC_KEY` (from
     `cosign generate-key-pair`). Prefer keyless OIDC signing in production.
4. Adjust `permissions:` to stay least-privilege, and enable the features a
   file depends on (e.g. GitHub Pages source = "GitHub Actions").

## What changes between tiers

```
COMMON
  webapp-pages-cicd        lint -> test -> build -> Pages deploy (OIDC artifact)
  docker-image-ci          test -> buildx push to GHCR (metadata-action tags)
  scheduled-e2e            cron + postgres service -> migrate/seed -> E2E -> artifacts, Slack on failure

INTERMEDIATE
  + docker build/push      image tagged with the commit SHA (traceable)
  + environment gate       staging deploy + smoke test (curl /health)
  + manual approval        workflow_dispatch input + production Environment reviewers
  + auto-rollback          `if: failure()` -> kubectl rollout undo
  + notifications          notify job with `if: always()` -> Slack webhook
  + monorepo detection     paths-filter outputs feed each job's `if:`
  + terraform plan/apply   plan uploaded per run; main + environment gate applies the saved tfplan

ADVANCED
  + GitOps handoff         kustomize edit set image committed to gitops repo
  + separate repo auth     fine-grained token instead of GITHUB_TOKEN
  + multi-OS matrix        os goos/goarch include entries, bash on Windows
  + artifact merge         download-artifact pattern + merge-multiple
  + GitHub Release         gh release create with checksums.txt
  + supply-chain release   buildx amd64/arm64 -> trivy -> syft SBOM -> cosign sign/attest/verify
```

## Which use case should I start from?

| Situation | Start with |
|-----------|------------|
| Ordinary web/app repo | `common/01-webapp-pages-cicd.yml` |
| Service that ships a container image | `common/02-docker-image-ci.yml` -> `intermediate/01-microservice-release.yml` |
| Nightly end-to-end test suite against real services | `common/03-scheduled-e2e.yml` |
| Monorepo with several apps/services | `intermediate/02-monorepo-path-filters.yml` |
| Infrastructure as code (Terraform) repo | `intermediate/03-terraform-plan-apply.yml` |
| GitOps shop (Argo CD / Flux) | `intermediate/01-microservice-release.yml` build stage + `advanced/01-gitops-argocd-release.yml` |
| CLI / library with multi-OS binaries | `advanced/02-cross-platform-release.yml` |
| Hardened container release (SBOM + signature) | `advanced/03-supply-chain-release.yml` |

## Gotchas that apply to all of these

- `secrets` cannot be used in `if:`; compare `github.event_name`,
  `inputs.*` or `needs.*.result` instead.
- `GITHUB_TOKEN` permissions are capped by the workflow-level `permissions:`;
  a job can only narrow them unless its own block grants more.
- Artifact names must be unique per run when using `upload-artifact@v4`;
  use something like `bin-${{ matrix.os }}`.
- Environments with required reviewers pause the job (and show "Waiting")
  until someone approves - that is the approval gate, no extra action needed.
- Actions referencing a tag like `v4` are mutable; for stricter supply-chain
  security pin to a full commit SHA. The cosign key secrets are multiline
  PEM text - paste the whole file, do not escape the newlines.
- `on: schedule:` only runs on the default branch, and GitHub may delay the
  run during busy periods; use `workflow_dispatch` for an on-demand run.
- A Terraform plan artifact contains every value the plan will write
  (including secrets). Keep retention short and the repo private.

