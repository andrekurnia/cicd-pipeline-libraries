# CircleCI - 01 Basics

The building blocks: a minimal config, then parameters, conditional jobs,
filters and schedules.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `config-minimal.yml` | jobs + workflow, cache, artifacts, workspace | lint -> test -> build for Node.js with caching and stored output |
| `parameters-and-triggers.yml` | pipeline parameters + `when:` + filters + `triggers: schedule` | let a human choose options and control when jobs run |

---

## config-minimal.yml

- **jobs vs workflows:** `jobs:` describe what happens; `workflows:` list
  which jobs run and in what order (`requires:`). A job missing from all
  workflows never executes.
- `docker: - image: cimg/node:20.11` - primary container; commands run inside it.
- `restore_cache` uses a list of keys: the exact checksum key first, then a
  fallback (`npm-deps-`) for partial cache hits. `save_cache` runs after install.
- `store_test_results` shows JUnit results in the CircleCI UI (needs JUnit XML
  files in `reports/`).
- `persist_to_workspace` + (in another job) `attach_workspace` pass `dist/`
  to later jobs. Note: the workspace is per pipeline, not a permanent artifact.

**Gotchas:**

- Cache is immutable once written for a key - a changed lockfile makes a new key.
- Workspaces are cleaned after the workflow ends; artifacts (`store_artifacts`)
  are kept for the project's retention period.
- Image tags must be concrete (`cimg/node:20.11`, not `:latest`) - deterministic.
- Validate configs locally: `circleci config validate`.

---

## parameters-and-triggers.yml

**Pipeline parameters:**

- Declared at the top level of the config, types `string`, `boolean`, `enum`
  (dropdown), `integer`.
- Used with `<< pipeline.parameters.name >>` - CircleCI's `<< >>` syntax,
  NOT `${{ }}`.
- Boolean parameters work directly in `when:`; enum compares with string
  values (`when: { equal: [<< pipeline.parameters.env >>, production] }`
  style logic is also available).

**Job-level controls:**

- `when:` with a logic statement (example: `<< pipeline.parameters.run_e2e >>`)
  decides whether the job is added to the workflow.
- `when: always | on_success | on_fail` (strings) are status controls for
  "run even when dependencies failed" - used for notification jobs.
- `filters:` with `branches: only/ignore` and `tags: only: /^v.*/` - regex
  allowed. Tags and branches filter independently.
- `requires:` is the dependency graph; add `requires: [test]` to chain.

**Schedules:**

- Config-defined: `triggers: - schedule: cron: "0 19 * * 0-4"` under a
  workflow (evaluated in UTC; 19:00 UTC = 02:00 WIB next day).
- Older approach: project *Triggers* page or API v2 scheduled pipelines with
  "Schedule" trigger. Both produce a normal workflow run.

**Gotchas:**

- Filters on a job with `requires` still apply to that job's own triggers.
- A branch like `main` that also matches a tag regex needs both filters set;
  remember tags use `filters: tags:` not `branches:`.
- Changing pipeline parameters in the config changes what the UI shows next run.
