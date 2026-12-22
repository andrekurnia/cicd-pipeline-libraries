# Use Cases (common -> intermediate -> advanced)

End-to-end pipelines you can copy as a **starting point for a real project**.
Each tier builds on the previous one and adds what teams usually need next.

> Every file here is a complete `.gitlab-ci.yml`: copy it to the repo root
> with that exact name.

## Tiers

| Tier | File | What you get |
|------|------|--------------|
| **common** | `common/01-webapp-pages.yml` | Web app lint -> test -> build -> deploy to GitLab Pages (default branch only). |
| **common** | `common/02-docker-image-ci.yml` | Test -> build image -> Trivy scan -> push to GitLab Container Registry with SHA/latest tags. MRs build but never push. |
| **intermediate** | `intermediate/01-microservice-release.yml` | Full release: test -> push image -> staging deploy + smoke test -> manual play -> production deploy with auto-rollback -> Slack result. |
| **intermediate** | `intermediate/02-monorepo-changes.yml` | Monorepo: per-service jobs with `rules: changes:` that also trigger when shared libs changed. |
| **advanced** | `advanced/01-gitops-argocd-release.yml` | GitOps: CI commits the new image tag into Kustomize overlays in a separate repo; Argo CD syncs the cluster. |
| **advanced** | `advanced/02-cross-platform-release.yml` | Push a `v1.2.3` tag -> cross-compile matrix -> sha256sums -> GitLab Release with download links. |

## How to reuse a use case

1. Copy the file to your repo root as `.gitlab-ci.yml`.
2. Replace every `CHANGE ME` value and `<PLACEHOLDER>` (group, repo, image,
   namespaces, URLs, scripts).
3. Create the CI/CD variables listed in the file header
   (*Settings -> CI/CD -> Variables*, Masked + Protected) and protect the
   default branch.
4. Adjust the `rules:` to your branch model (feature branches, MRs, tags).

| File | Variables / setup needed |
|------|--------------------------|
| `01-webapp-pages.yml` | none (Pages enabled) |
| `02-docker-image-ci.yml` | none (registry credentials are predefined) |
| `01-microservice-release.yml` | `KUBE_CONFIG_STAGING`, `KUBE_CONFIG_PRODUCTION`, `SLACK_WEBHOOK_URL` |
| `02-monorepo-changes.yml` | none |
| `01-gitops-argocd-release.yml` | `GITOPS_TOKEN` (write_repository on GitOps project), `GITOPS_PROJECT_PATH` |
| `02-cross-platform-release.yml` | none (tag push is the trigger) |

## What changes between tiers

```
COMMON
  webapp-pages             lint -> test -> build -> `pages` artifact in public/
  docker-image-ci          test -> dind build -> trivy scan -> registry push

INTERMEDIATE
  + reusable .kubectl_base hidden job (downloads kubectl, writes kubeconfig)
  + environment + resource_group (staging auto, production serialised)
  + manual play gate       when: manual + allow_failure: false = blocked pipeline
  + auto-rollback          rollout status || (rollout undo; exit 1)
  + notifications          .post jobs with when: on_success / on_failure
  + monorepo changes       rules: changes: per service + shared libs

ADVANCED
  + GitOps handoff         kustomize edit set image committed to the gitops repo
  + token + repo separation OAuth2 token in the clone URL, overlays only
  + cross-compile matrix   parallel: matrix GOOS x GOARCH, CGO_ENABLED=0
  + Release object         release: keyword + release-cli + asset links
```

## Which use case should I start from?

| Situation | Start with |
|-----------|------------|
| Ordinary web/app repo, published with Pages | `common/01-webapp-pages.yml` |
| Service that ships a container image | `common/02-docker-image-ci.yml` -> `intermediate/01-microservice-release.yml` |
| Monorepo with several services | `intermediate/02-monorepo-changes.yml` |
| GitOps shop (Argo CD / Flux) | `intermediate/01-microservice-release.yml` build stage + `advanced/01-gitops-argocd-release.yml` |
| CLI / library with multi-platform binaries | `advanced/02-cross-platform-release.yml` |

## Gotchas that apply to all of these

- `rules:` replaces `only/except`; keep the `workflow:rules` block from
  `intermediate/02-monorepo-changes.yml` to avoid duplicate MR + branch
  pipelines.
- `when: manual` jobs default to `allow_failure: true`; add
  `allow_failure: false` when the pipeline must wait (approval gate).
- Protected variables only exist on protected branches/tags - a deploy job
  on a feature branch will see them as empty.
- `KUBE_CONFIG` is base64 single-line so it can be stored as a masked
  variable; `printf '%s'` avoids adding a newline.
- In `script:` blocks, shell variables (`VERSION=...`) persist across the
  list items because GitLab runs them in one shell.
- GitLab Premium adds Protected environments + Deployment approvals; the
  Free-tier equivalent is manual play + protected variables.
