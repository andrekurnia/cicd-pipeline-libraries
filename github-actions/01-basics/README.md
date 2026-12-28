# GitHub Actions - 01 Basics

Workflow templates live anywhere in this library; **copy them into
`.github/workflows/<name>.yml`** to activate them.

## Index

| File | What it does | Trigger |
|------|--------------|---------|
| `ci-minimal.yml` | Checkout -> setup-node (with npm cache) -> `npm ci` -> `npm test`. | push main, PR |
| `build-test-package.yml` | Lint -> test -> upload JUnit report -> build -> upload `dist/` artifact. | push main, PR, manual |
| `manual-inputs.yml` | `workflow_dispatch` inputs (choice/string/boolean), env, step outputs, dry-run. | manual |

---

## ci-minimal.yml

The smallest workflow worth having. Concepts shown:

- `on:` = triggers. `pull_request:` with no config = all PR events.
- `permissions: contents: read` = least-privilege `GITHUB_TOKEN`.
- `jobs.<id>.runs-on` = runner image (`ubuntu-latest`, `windows-latest`, `macos-latest`).
- `actions/setup-node@v4` with `cache: npm` caches `~/.npm` keyed on `package-lock.json`.
- `steps` run top to bottom in the same workspace; a failed step fails the job.

## build-test-package.yml

Adds the reporting/artifact layer most CI needs:

- `if: always()` makes the report upload run even when the Test step failed
  (otherwise steps after a failure are skipped by default).
- `actions/upload-artifact@v4` requires a **unique name** per upload.
- `retention-days` controls how long artifacts are kept.

## manual-inputs.yml

- `workflow_dispatch.inputs` defines form fields in the "Run workflow" dialog.
- Input types: `string`, `choice`, `boolean`, `number`, `environment`.
- Read them as `${{ inputs.environment }}` (also exported as `INPUT_*`
  env vars automatically).
- Values are promoted to env vars at job level (`ENVIRONMENT`, ...) so shell
  steps can read `$ENVIRONMENT` without `${{ }}` inside `run:`.
- **Step outputs:** `echo "key=value" >> "$GITHUB_OUTPUT"` then
  `${{ steps.<id>.outputs.key }}` in a later step.
- A `dry_run` boolean as default makes manual runs safe.

## Gotchas to remember

- `GITHUB_ENV`: `echo "NAME=value" >> "$GITHUB_ENV"` sets env for **later steps**.
- `GITHUB_OUTPUT`: same idea but step outputs (`steps.<id>.outputs.<name>`).
- `secrets` cannot be used in `if:` conditionals; map them to `env:` first
  and test `env.X != ''`.
- `run:` uses bash with `-e` on Linux/macOS (a failing command fails the step);
  on Windows the default shell is `pwsh`.
