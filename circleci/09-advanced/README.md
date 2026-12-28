# CircleCI - 09 Advanced

Reusable config: executors, commands, and how orbs fit in.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `reusable-config.yml` | `executors:` + `commands:` with parameters | one executor and one dependency-install command reused by test and build jobs |

---

## reusable-config.yml

- **Executors** replace repeated `docker: - image: ...` blocks. They accept
  `parameters:` - call as `executor: { name: node, version: "20.11" }` or
  plain `executor: node` (default version).
- **Commands** replace repeated `steps:` sequences. A command can take
  parameters and is invoked like a built-in step (`- install_deps`). This is
  CircleCI's main composition primitive.
- `<< parameters.x >>` interpolation works inside executors and commands
  (including in `image:` and cache keys).
- `resource_class: medium` sets CPU/RAM for the executor (Docker executor
  default is `medium`; `large`/`xlarge` cost more credits).

**Orbs (how they fit):**

- An orb is a packaged, versioned bundle of executors/commands/jobs published
  by CircleCI or the community. Declared at the top level:

  ```yaml
  orbs:
    node: circleci/node@<version>     # pin an exact version from the registry
  ```

  then used as `<orb>/<command>` in steps (`node/install-packages`).
- Anything in this file can be published as a private/public orb and shared
  across an org - the CircleCI equivalent of a shared pipeline template repo.
- Orbs are pinned by semver; treat upgrades like dependency upgrades.

**Gotchas:**

- Command names must be unique within the config; jobs and commands live in
  different namespaces but avoid confusion.
- A command cannot `persist_to_workspace` usefully unless the calling job's
  step list also follows the root-path rules - keep workspace steps in jobs.
- Unpinned orb versions (`@volatile` / `@dev:...`) break reproducibility; pin.
- `circleci config validate` and `circleci config process` check/expand the
  config (including orbs) locally.
