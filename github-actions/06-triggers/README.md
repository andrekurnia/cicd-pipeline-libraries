# GitHub Actions - 06 Triggers

## Index

| File | Trigger | Typical use |
|------|---------|-------------|
| `schedule-cron.yml` | `schedule` (cron, UTC) + `workflow_dispatch` | Nightly regression, reports |
| `tags-paths-filters.yml` | `push.tags`, `push.branches`, `paths-ignore`, `if:` on `github.ref_type` | Release on tag, skip docs-only changes |
| `workflow-chaining.yml` | `workflow_run` | Deploy workflow after build workflow succeeds |

---

## schedule-cron.yml

**Syntax:** `cron: 'MIN HOUR DAY-OF-MONTH MONTH DAY-OF-WEEK'` - 5 fields, **UTC only**.

| Field | Values |
|-------|--------|
| Minute | 0-59 |
| Hour | 0-23 |
| Day of month | 1-31 |
| Month | 1-12 |
| Day of week | 0-7 (0 and 7 = Sunday) |

**Convert your local time to UTC.** Jakarta (UTC+7): 02:00 WIB = 19:00 UTC
the previous day, so Mon-Fri Jakarta = `0 19 * * 0-4` (Sun-Thu UTC).

**Facts people forget:**

- Schedules run on the latest commit of the **default branch**.
- GitHub disables scheduled workflows after **60 days** of repo inactivity.
- Peak-hour runs can be delayed; never build time-critical logic on exact minutes.
- Always add `workflow_dispatch:` so you can trigger the same workflow by hand.

---

## tags-paths-filters.yml

- `on.push` may mix `branches:`, `tags:` and `paths-ignore:`; the workflow
  runs when **any** of branches/tags matches (and paths filters allow it).
- `paths` / `paths-ignore` are ignored for tag pushes - tags always pass.
- `paths-ignore: ['docs/**', '**/*.md']` = do not run for docs-only commits.
- The `release` job uses `if: github.ref_type == 'tag' && startsWith(github.ref_name, 'v')`
  so it runs only for `v*` tags.
- `permissions: contents: write` is needed on the job that creates a release;
  keep the workflow default at `read`.

**Useful `github` context values:**

| Expression | Example value |
|------------|---------------|
| `github.ref` | `refs/heads/main` or `refs/tags/v1.2.3` |
| `github.ref_type` | `branch` or `tag` |
| `github.ref_name` | `main` or `v1.2.3` |
| `github.event_name` | `push`, `pull_request`, `workflow_dispatch`, ... |
| `github.event.pull_request.number` | PR number on PR events |

---

## workflow-chaining.yml

**How it works:** the upstream workflow (`name: Build Test Package`) finishes;
this workflow starts with the `workflow_run` event that includes a summary of
the triggering run (`github.event.workflow_run`).

- Guard with `if: github.event.workflow_run.conclusion == 'success'` -
  `workflow_run` fires for every conclusion (failure, cancelled, ...).
- `download-artifact@v4` can fetch artifacts of another run using
  `run-id: ${{ github.event.workflow_run.id }}` and `github-token`; the job
  needs `actions: read`.
- Check out `workflow_run.head_sha` to get the code that was actually built.
- **Prefer `workflow_call`** (see `09-advanced/`) when both workflows live in
  the same repo: it is a direct call in one run, with explicit inputs/secrets.
  Use `workflow_run` mainly for separation of concerns or third-party workflows.
