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
| **intermediate** | `intermediate/01-microservice-release.yml` | Full release: test -> push image -> deploy staging + smoke test -> manual approval -> deploy production with auto-rollback -> Slack result. |
| **intermediate** | `intermediate/02-monorepo-path-filters.yml` | Monorepo: detect changed folders with `dorny/paths-filter` and build only affected services (+ services that depend on shared libs). |
| **advanced** | `advanced/01-gitops-argocd-release.yml` | GitOps: CI commits the new image tag into a Kustomize overlay in a separate repo; Argo CD syncs the cluster. |
| **advanced** | `advanced/02-cross-platform-release.yml` | Push a `v*` tag -> matrix build on linux/windows/macOS -> checksums -> GitHub Release with assets. |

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
4. Adjust `permissions:` to stay least-privilege, and enable the features a
   file depends on (e.g. GitHub Pages source = "GitHub Actions").

## What changes between tiers

```
COMMON
  webapp-pages-cicd        lint -> test -> build -> Pages deploy (OIDC artifact)
  docker-image-ci          test -> buildx push to GHCR (metadata-action tags)

INTERMEDIATE
  + docker build/push      image tagged with the commit SHA (traceable)
  + environment gate       staging deploy + smoke test (curl /health)
  + manual approval        workflow_dispatch input + production Environment reviewers
  + auto-rollback          `if: failure()` -> kubectl rollout undo
  + notifications          notify job with `if: always()` -> Slack webhook
  + monorepo detection     paths-filter outputs feed each job's `if:`

ADVANCED
  + GitOps handoff         kustomize edit set image committed to gitops repo
  + separate repo auth     fine-grained token instead of GITHUB_TOKEN
  + multi-OS matrix        os goos/goarch include entries, bash on Windows
  + artifact merge         download-artifact pattern + merge-multiple
  + GitHub Release         gh release create with checksums.txt
```

## Which use case should I start from?

| Situation | Start with |
|-----------|------------|
| Ordinary web/app repo | `common/01-webapp-pages-cicd.yml` |
| Service that ships a container image | `common/02-docker-image-ci.yml` -> `intermediate/01-microservice-release.yml` |
| Monorepo with several apps/services | `intermediate/02-monorepo-path-filters.yml` |
| GitOps shop (Argo CD / Flux) | `intermediate/01-microservice-release.yml` build stage + `advanced/01-gitops-argocd-release.yml` |
| CLI / library with multi-OS binaries | `advanced/02-cross-platform-release.yml` |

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
  security pin to a full commit SHA.
