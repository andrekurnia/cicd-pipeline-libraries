# CircleCI - 06 Triggers

Schedules and run-time parameters are covered in
`01-basics/parameters-and-triggers.yml`. This folder adds tag-driven releases.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `tag-release.yml` | tag filters (`tags: only: /^v.../`) + `gh release create` | pushing `v1.4.0` builds a tarball and creates a GitHub Release |

---

## tag-release.yml

**Tag filters (separate from branch filters):**

```yaml
filters:
  branches:
    ignore: /.*/                # do NOT run on branch pushes
  tags:
    only: /^v\d+\.\d+\.\d+$/
```

- Branch and tag filters are evaluated independently: `branches: ignore: /.*/`
  combined with `tags: only: /regex/` = tag pipelines only.
- In tag runs: `CIRCLE_TAG` = the tag name, `CIRCLE_BRANCH` is empty. Use
  `CIRCLE_TAG` in artifact names and `gh release create "$CIRCLE_TAG"`.
- Both jobs repeat the same filters - a required job without matching filters
  would prevent the dependent job from running on a tag pipeline.

**Release step:**

- `gh` CLI is installed from the pinned official release tarball
  (`gh_2.54.0_linux_amd64.tar.gz`); `gh --version` confirms it.
- `GH_TOKEN` is set on the step via `environment:` (per-step env var is valid
  CircleCI syntax) from the `GITHUB_TOKEN` secret - map it, don't hardcode.
- `--generate-notes` asks GitHub to auto-build release notes from commits/PRs.

**Gotchas:**

- The workspace passes `app-<tag>.tar.gz` from `build` to `release`;
  `persist_to_workspace` comes BEFORE the dependent job can `attach_workspace`.
- Re-running a tag pipeline when the release already exists fails with
  "already exists" - delete the release or make the step tolerant.
- Tags matching the regex but in another format (`v1.4`) are ignored by the
  filter; adjust the regex if your tags differ.
