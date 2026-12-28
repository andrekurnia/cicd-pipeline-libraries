# Azure Pipelines - 06 Triggers

Schedules are covered in `01-basics/parameters-and-triggers.yml`. This folder
covers the remaining trigger types.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `tag-release-and-chaining.yml` | tag trigger (`v*`) + `resources: pipelines:` | tag push packages a release and creates a GitHub Release; also shows how to start after another pipeline finishes |

---

## tag-release-and-chaining.yml

**Tag trigger:**

- `trigger: tags: include: ['v*']` (alongside `branches: include: [main]`).
- In a tag run, `Build.SourceBranch` = `refs/tags/v1.4.0`. The file derives
  `tagName` with a runtime expression: `$[replace(variables['Build.SourceBranch'], 'refs/tags/', '')]`.
- `isTag` is a runtime boolean (`$[startsWith(...)]`); stages gate on it with
  `condition: and(succeeded(), eq(variables['isTag'], 'True'))`.
- To make tags ignore branch triggers and vice-versa you can use
  `trigger: branches: include:` / `tags: exclude: ['*']`.

**Pipeline completion trigger:**

```yaml
resources:
  pipelines:
    - pipeline: upstream          # alias used as $(resources.pipeline.upstream.*)
      source: 'Upstream Build'    # exact name of the other pipeline
      trigger:
        branches:
          include: [main]
```

The pipeline runs when `Upstream Build` completes successfully on `main`.
Remove the `resources:` block if you only want tag/branch triggers.

**GitHub Release step:**

- `gh` CLI is preinstalled on `ubuntu-latest`.
- `GITHUB_TOKEN` is a secret pipeline variable (PAT with `repo` scope, or a
  service-connection-derived token). Secrets MUST be mapped through `env:`;
  `$(GITHUB_TOKEN)` is not exposed to scripts automatically.

**Gotchas:**

- The tag must exist before the release step - here the pipeline is triggered
  by the tag push, so it does.
- `gh release create` fails with "already exists" if re-run for the same tag;
  add `|| gh release upload "$(tagName)" ... --clobber` if re-runs matter.
- Pipeline-completion triggers only fire when the upstream pipeline is on
  the same project (branch filters apply to the upstream's source branch).
- Classic UI "Build completion" triggers are the same feature configured in
  the portal; YAML `resources: pipelines` is the portable version.
