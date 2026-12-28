# GitHub Actions - 09 Advanced

## Index

| File | Feature | Notes |
|------|---------|-------|
| `reusable-workflow.yml` | `on: workflow_call` reusable workflow (the library side). | Typed inputs, optional secrets, job outputs |
| `caller-workflow.yml` | Calls the reusable workflow from another workflow. | `uses: ./.github/workflows/...`, `with:`, `secrets:` |
| `matrix-build.yml` | Matrix `include` / `exclude` rules. | Exact computation explained in header |

---

## Reusable workflows (`reusable-workflow.yml` + `caller-workflow.yml`)

**Why:** stop duplicating CI YAML across repos - keep one workflow in a
central repo (or `.github/workflows/` of the same repo) and call it.

**Library side (`workflow_call`):**

- `inputs:` with `type:` (`string`, `boolean`, `number`) and `default:`.
- `secrets:` declared with `required: false/true` (they are NOT inherited
  automatically).
- `outputs:` map to `jobs.<id>.outputs.<name>`, which come from step outputs.
- Inside jobs, read inputs with `${{ inputs.x }}` (same `inputs` context as
  `workflow_dispatch`).

**Caller side:**

```yaml
jobs:
  ci:
    uses: ./.github/workflows/reusable-workflow.yml     # same repo
    # uses: my-org/ci-workflows/.github/workflows/node.yml@v1   # other repo
    with:
      node-version: '20'
    secrets:
      NPM_TOKEN: ${{ secrets.NPM_TOKEN }}
    # or: secrets: inherit
```

- A calling job has **no** `runs-on`, `steps` or `strategy` - only
  `uses`, `with`, `secrets`, `needs`, `if`, `permissions`.
- Max nesting depth: 4 levels of workflows.
- Outputs are read upstream with `${{ needs.<caller-job>.outputs.<name> }}`.

**Reusable workflow vs composite action:**

| | Reusable workflow | Composite action |
|---|---|---|
| Unit | Whole workflow (jobs) | Sequence of steps |
| Lives in | `.github/workflows/*.yml` | `action.yml` in any repo |
| Called from | `jobs.<id>.uses` | `steps[].uses` |
| Gets its own runner | Yes | No (runs in caller's job) |

---

## matrix-build.yml

**Computation order:** base grid -> `exclude` removes combos -> `include`
either *adds keys* to a matching combo or *creates a new combo*.
Result of the example: `ubuntu + node 20 (coverage=true)`, `ubuntu + node 22`,
`windows + node 20`.

**Other useful matrix controls:**

- `fail-fast: false` - keep siblings running.
- `max-parallel: N` - limit concurrent jobs.
- `continue-on-error: true` on a step/job - do not fail the run.
- Dynamic matrix: `matrix: ${{ fromJson(needs.prepare.outputs.matrix) }}`
  (a previous job emits JSON with `include` entries).
