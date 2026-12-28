# GitLab CI - 01 Basics

The building blocks: a complete minimal pipeline, then how pipelines and jobs
are triggered, then variables and manual runs.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `base-pipeline.yml` | stages, default, cache, artifacts, reports | lint -> test -> build with caching and JUnit/coverage output |
| `rules-triggers.yml` | `workflow:rules` + job `rules:` | branch, MR, tag, schedule and manual pipelines without duplicates |
| `pipeline-variables.yml` | predefined + custom variables, manual input | how values reach the shell scripts, and how a human supplies them |

---

## base-pipeline.yml

**What you get:** a working Node.js pipeline in 70 lines.

**Walkthrough:**

- `stages: [lint, test, build]` - jobs in earlier stages finish before later
  stages start. Jobs in the SAME stage run in parallel (runner permitting).
- `default:` - `image`, `before_script` and `retry` applied to all jobs.
  Per-job keys override it.
- `cache:` with `key: files: [package-lock.json]` - cache is keyed on the
  lockfile, so dependency changes bust the cache automatically. `node_modules/`
  and `.npm/` are kept under the project dir.
- `needs: [lint]` - makes the job start as soon as `lint` passes instead of
  waiting for the whole stage (a mini-DAG).
- `artifacts: reports: junit:` - GitLab parses the JUnit XML and shows
  pass/fail tests in the MR widget. `coverage:` is a regex that extracts the
  coverage number from job logs.
- `rules:` - `test` and `lint` run on MRs and default branch; `build` only
  on default branch and tags.

**Gotchas:**

- `npm ci` deletes `node_modules/` and reinstalls from the lockfile - that is
  why the cache is on `.npm/` (the download cache), not just `node_modules/`.
- `artifacts: when: always` keeps reports even when the test job fails - you
  want that.
- `needs:` referencing a job that `rules:` excluded will make the pipeline
  invalid unless you use `needs: optional: true` (not needed here because the
  rules align).

---

## rules-triggers.yml

**What you get:** the canonical `workflow:rules` block, and the most common
per-job `rules:` patterns.

**Why `workflow:rules`:**
If a branch has an open MR, every push would create two pipelines: one for
the branch (push event) and one for the MR event. Rule 2
(`if: $CI_COMMIT_BRANCH && $CI_OPEN_MERGE_REQUESTS -> when: never`) removes
the branch pipeline and keeps only the MR one.

**Per-job `rules:` cheat sheet:**

| Rule | Meaning |
|------|---------|
| `if: $CI_PIPELINE_SOURCE == "merge_request_event"` | MR pipelines |
| `if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH` | works on main/master |
| `if: $CI_COMMIT_BRANCH` | any branch (git push) |
| `if: $CI_COMMIT_TAG =~ /^v\d+\.\d+\.\d+$/` | tag matching a regex |
| `if: $CI_PIPELINE_SOURCE == "schedule"` | scheduled pipelines |
| `changes: [src/**/*]` | only if these paths changed (combine with `if`) |
| `when: manual` + `allow_failure: false` | pipeline blocks until clicked |
| `when: never` | never add this job |

**Gotchas:**

- `rules:` replaces the old `only/except` - do not mix them in one file.
- First matching rule wins; a rule with both `if` and `changes` needs BOTH.
- `changes:` is always true on tag pipelines and for new branches without a
  previous commit, so guard it with `if: $CI_COMMIT_BRANCH` if you use it.
- A job with `when: manual` inside a stage makes pipelines "blocked" only when
  `allow_failure: false`.

---

## pipeline-variables.yml

**What you get:** every useful predefined variable printed once, plus a manual
deploy job that reads `TARGET_ENV` and `DRY_RUN` from run-time variables.

**Variable types:**

- **Predefined** (`$CI_COMMIT_SHORT_SHA`, `$CI_DEFAULT_BRANCH`, ...) - set by
  GitLab, read-only.
- **Project/Group variables** - *Settings -> CI/CD -> Variables*; mark as
  Masked (hidden in logs) and/or Protected (only on protected branches).
- **Pipeline variables** - typed in the UI when clicking *Run pipeline*, or
  passed by the API. They override project variables with the same name.
- **Job variables** - the `variables:` block inside a job.

**Typed inputs (`spec: inputs`, GitLab 15.3+):** shown commented at the bottom.
`$[[ inputs.name ]]` is interpolated when the pipeline is created, so it works
in `script`, `image`, `rules` etc. - useful when you want a dropdown in the UI.

**Gotchas:**

- Variables containing `$` may be expanded by GitLab if they are in a YAML
  `variables:` block; quote `$$` to keep a literal dollar sign.
- Masked variables must be a single line, >= 8 chars, and use a limited
  character set.
- `CI_JOB_TOKEN` (per-job, short-lived) is not the same as a Project Access
  Token - see `07-security/secrets-and-oidc.yml`.
