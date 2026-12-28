# Azure Pipelines - 09 Advanced

Reusable templates - Azure Pipelines' answer to reusing CI logic.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `build-steps-template.yml` | steps template with typed `parameters:` | the shared build/lint/test steps |
| `pipeline-with-templates.yml` | `- template:` with `parameters:` | a pipeline that inserts the template and passes values |

Place `build-steps-template.yml` at `templates/build-steps.yml` in your repo
(the caller references it by relative path). Keep the files here as the
reference copy.

---

## How templates work

```yaml
# templates/build-steps.yml
parameters:
  - name: nodeVersion
    type: string
    default: '20.x'
steps:
  - task: NodeTool@0
    inputs:
      versionSpec: ${{ parameters.nodeVersion }}
```

```yaml
# azure-pipelines.yml
steps:
  - checkout: self
  - template: templates/build-steps.yml
    parameters:
      nodeVersion: '20.x'
```

- Templates are expanded **at compile time** - before any job runs. `${{ }}`
  is the template expression syntax; `$( )` is runtime macro; `$[ ]` is a
  runtime expression.
- Parameter types: `string`, `boolean`, `number`, `stepList`, `jobList`,
  `stageList`, `object`. A `boolean` renders as `True`/`False` when
  interpolated into a string.
- A template can contain `steps:`, `jobs:`, `stages:`, `variables:` or
  `resources:` - whichever section the caller includes it into expects.
- **Templates in another repo:** declare `resources: repositories:` and use
  `- template: templates/build-steps.yml@ci-templates`. Pin `ref:` to a tag
  so the shared template cannot change under you.
- **`extends:`** composes a whole pipeline from a template that declares
  `stages:` (the common org pattern: a "golden pipeline" template with
  required stages + caller-supplied `stageList` parameters).

---

## Gotchas

- Parameter values passed to `parameters:` in the caller must match the
  declared type - a string `'20.x'` not `20.x` (number) for `string` params.
- `${{ parameters.x }}` is literal substitution; to use a value as an env
  var in bash, assign it under `env:` (as the template does) - otherwise
  quote it carefully in the script.
- Include paths are relative to the file that contains the `- template:`
  line; a template including another template resolves relative to itself.
- Changes to shared templates affect every caller on the next run - review
  them like production code and version them (tags/branches) in a template repo.
- Compile-time loops (`${{ each x in parameters.items }}`) generate steps
  statically; they cannot depend on runtime values.
