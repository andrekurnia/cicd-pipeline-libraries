# GitLab CI - 09 Advanced

Child pipelines, reusable templates and includes.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `parent-pipeline.yml` | `trigger: include: local:` + `strategy: depend` | parent pipeline starts a child pipeline from another file and waits for its result |
| `child-pipeline.yml` | child pipeline config | one service's test -> build -> deploy, driven by variables from the parent |
| `extends-and-include.yml` | hidden jobs + `extends:` + `include:` | templates that remove duplication, plus how to pull YAML from other projects/templates |

---

## Parent / child pipelines (`parent-pipeline.yml` + `child-pipeline.yml`)

**Why:** a monorepo pipeline with 20 services in one graph is hard to read
and slow to reason about. With child pipelines the parent graph has one
"bridge" job per service, and each bridge has its own mini-pipeline.

**Parent side:**

```yaml
trigger-api:
  stage: triggers
  trigger:
    include:
      - local: ci/child-pipeline.yml
    strategy: depend
  variables:
    SERVICE: api
    SERVICE_DIR: services/api
```

- `trigger:` cannot be combined with `script:` in the same job.
- `strategy: depend` makes the parent wait and mirror the child's status.
  Without it the bridge turns green as soon as the child starts.
- Jobs in the trigger job's `variables:` block are passed to the child.
- `rules: changes:` on the trigger job is the monorepo selector: only run the
  child for services whose files changed.

**Child side (`child-pipeline.yml`, placed under `ci/`):**

- A normal pipeline file with its own `stages:`.
- `before_script: cd "$SERVICE_DIR"` moves every job into the service folder.
- Artifact paths are written relative to the repo root with a glob
  (`services/*/reports/`) because artifact paths are resolved from the
  project directory, not the script's working directory.
- Dynamic children: `trigger: include: artifact: generate-config` starts a
  pipeline whose YAML is produced by an earlier job - not shown here, but it
  is the usual next step when the list of services is generated.

**Gotchas:**

- Child pipelines do not share artifacts or stages with the parent.
- A failing child with `strategy: depend` fails the parent's bridge job.
- Variables defined at the parent's top level are NOT automatically passed
  to the child - define them in the trigger job or in the child.
- Child pipeline files must be inside the same project and commit.

---

## extends-and-include.yml

**`extends:` rules:**

- Deep-merges hashes (`image`, `cache`, `artifacts` keys combine).
- Replaces arrays (`script`, `rules`, `tags` are taken from the job, not
  merged) - so a job that sets `script:` fully overrides the template's.
- Multiple parents `extends: [.base, .test]`: later entries override earlier.
- Maximum nesting depth is 11 levels (GitLab docs); keep it shallow.

**`include:` variants:**

| Variant | Use for | Notes |
|---------|---------|-------|
| `local:` | Split long config into files in the same repo | path relative to repo root |
| `project:` + `ref:` + `file:` | Templates from a central repo | pin `ref:` to a tag/SHA - `main` can break you unexpectedly |
| `remote:` | Public URL | must be plain HTTP(S), no auth |
| `template:` | GitLab-maintained templates (eg. `Security/SAST.gitlab-ci.yml`) | versioned with GitLab |

**Gotchas:**

- Includes are evaluated before the pipeline is created; a broken included
  file fails the whole pipeline with a config error.
- Included templates often define their own jobs and stages - check the
  `stages:` merge (jobs whose stage is missing from `stages:` cause errors).
- With `include:` from another project, the variable `$CI_JOB_TOKEN` access
  rules apply for private projects (the template project must allow the
  calling project to fetch it).
- Hidden jobs with the same name in two included files: later includes
  override earlier ones (merge order matters).
