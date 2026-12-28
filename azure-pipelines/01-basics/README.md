# Azure Pipelines - 01 Basics

The building blocks: a minimal CI pipeline, then parameters, triggers,
schedules and conditions.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `ci-minimal.yml` | trigger, pool, steps, publish | lint -> test -> build -> publish artifact for any Node.js repo |
| `parameters-and-triggers.yml` | typed `parameters:`, branch/path/schedule triggers, `condition:` | let a human choose options and control when stages run |

---

## ci-minimal.yml

- `trigger:` runs CI on pushes to `main`; `pr:` validates pull requests.
- `pool: vmImage: ubuntu-latest` = Microsoft-hosted Linux runner (fresh VM
  each run - nothing persists between runs unless published).
- `NodeTool@0` installs Node from `versionSpec: $(nodeVersion)`.
- Steps use the `bash:` shortcut instead of a full task block.
- `publish:` (short form of `PublishPipelineArtifact@1`) stores `dist/` as
  the `webapp` artifact - downloadable from the run page, and consumable by
  later stages with `download:` / `DownloadPipelineArtifact@2`.

**Gotchas:**

- `$(var)` is a macro replaced before the script runs; use `$ENV_VAR` inside
  a script only after mapping it via `env:` (required for secrets).
- `$(Build.SourcesDirectory)` is where the repo is checked out.
- Artifact names must be unique within a pipeline run.

---

## parameters-and-triggers.yml

**Parameters** (picked before the run in the UI / API):

- `type: string` with `values:` -> dropdown.
- `type: boolean` -> checkbox; in template expressions a boolean renders as
  the literal `True` / `False` (capitalised) - the file compares against
  `"True"` and against `'true'` with case-insensitive `eq()`, both correct.
- Read compile-time with `${{ parameters.x }}` (resolved when the pipeline
  is compiled, so it works in `displayName`, `condition`, scripts...).

**Triggers:**

| Trigger | Key | Notes |
|---------|-----|-------|
| CI | `trigger: branches: include/exclude`, `paths:` | path filters: include or exclude, not both in the same file |
| PR | `pr: branches:` | use `pr: none` to disable PR validation |
| Schedule | `schedules:` | cron in **UTC**, per-branch; `always: false` means only when code changed since the last successful scheduled run |

**Conditions:**

- Stage without `condition:` runs when all `dependsOn` stages succeeded.
- `failed()` job inside a stage with `dependsOn: deploy` is the
  "cleanup on failure" pattern.
- `and(...)`, `or(...)`, `not(...)` combine status and value checks.

**Gotchas:**

- `Build.SourceBranch` includes the `refs/heads/` prefix: compare with
  `'refs/heads/main'`, or use the `variables.isMain` runtime variable shown.
- `condition:` on a stage overrides the default `succeeded()` check - always
  include `succeeded()` in your custom condition unless you mean "even if
  previous failed".
- Cron time is UTC regardless of org timezone. `0 19 * * 0-4` = 19:00 UTC
  Sunday-Thursday = 02:00 WIB Monday-Friday.
- Scheduled pipelines only trigger on the branch listed under `branches:`.
- Parameterised pipelines cannot be triggered via `schedules`/`trigger` with
  custom parameters - parameters apply to manual/API runs and template reuse.
