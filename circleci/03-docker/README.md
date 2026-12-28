# CircleCI - 03 Docker

Building and pushing container images.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `build-push.yml` | `machine` executor + Docker CLI | test -> build image -> push SHA/branch tags (and `latest` on main); PRs build only |

---

## build-push.yml

**Why `machine: image: ubuntu-2204:current`:** it is a full VM with the
Docker daemon running, so plain `docker build` / `docker push` work. The
alternative on the `docker` executor is the `setup_remote_docker` step
(older, slower to spin up; still supported but CircleCI recommends `machine`
for newer Docker features like BuildKit).

**Tagging logic:**

| Situation | Tags pushed |
|-----------|-------------|
| Any branch (not PR, not main) | `:<short-sha>` + `:branch-<branch>` |
| main | `:<short-sha>` + `:branch-main` + `:latest` |
| Pull request | nothing (build only) |

- Credentials come from project/context env vars: `REGISTRY_USER`,
  `REGISTRY_PASSWORD`, `REGISTRY_HOST`, `IMAGE_NAME` (include the registry
  host in `IMAGE_NAME` if your registry expects it, e.g.
  `ghcr.io/myorg/my-service`).
- `--password-stdin` keeps the password out of the process list.
- `CIRCLE_SHA1` is the full commit SHA; `CIRCLE_BRANCH` the branch;
  `CIRCLE_PULL_REQUEST` is set (URL) in PR builds.

**Gotchas:**

- Filters: `tags: ignore: /.*/` keeps tag pushes from running this workflow
  (add a tags `only:` regex if you want releases on tags).
- `machine` executors are billed differently than Docker executors
  (they use more minutes per job) - use the `docker` executor with
  `setup_remote_docker` if the org plans prefer that.
- For multi-arch images, enable BuildKit (`docker buildx build --push`
  with `docker/setup-qemu`-style setup) inside the machine executor.
