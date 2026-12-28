# 09 - Advanced Patterns

Declarative Pipeline features beyond the basics: matrices, dynamic agents,
locking, failure control, and shared libraries.

## Index

| File | Feature | Extra plugins |
|------|---------|---------------|
| `Jenkinsfile.matrix-build` | Matrix expansion: every axis combination becomes a parallel cell; `excludes` removes some. | None |
| `Jenkinsfile.kubernetes-agent` | Ephemeral Kubernetes pod as the build agent, one container per tool. | Kubernetes |
| `Jenkinsfile.lockable-resource` | Cross-job mutual exclusion around a critical section (`lock`). | Lockable Resources |
| `Jenkinsfile.retry-timeout-catch-error` | Failure control: `retry`, `timeout`, `catchError`, `warnError`, `try/catch`. | None |
| `Jenkinsfile.using-shared-library` | `@Library` annotation + calling a shared-library global variable. | Shared library configured |

---

## Jenkinsfile.matrix-build

**Axes:** `PLATFORM` (linux, windows) x `BROWSER` (chrome, firefox) = 4 cells.
**Excludes:** `windows` + `firefox` -> **3 cells** run in parallel.

**How it works:**

- `agent none` at the top: nothing is allocated until cells are created.
- `agent { label "${PLATFORM}-agent" }` inside `matrix`: each cell goes to an
  agent with that label (you need `linux-agent` and `windows-agent` labels).
- Axis values are available inside the cell as Groovy vars (`${PLATFORM}`)
  and as env vars (`$PLATFORM` for shell).
- `failFast true`: when one cell fails, the remaining cells are aborted.
- Excluded combinations: both `axis` blocks in `exclude` must match.

**When to use:** cross-platform or multi-version test grids.
**When not to use:** more than ~10-15 cells - queue time explodes.

---

## Jenkinsfile.kubernetes-agent

**How it works:**

1. The Kubernetes plugin creates a pod for the build.
2. `yaml` adds two containers: `maven` and `docker` (simple `sleep infinity`
   keep-alive commands).
3. Jenkins automatically injects a `jnlp` container that runs the agent.
4. `container('maven') { sh 'mvn ...' }` executes steps in that container,
   with the shared workspace mounted.
5. The pod is deleted when the build finishes (no cleanup needed).

**Optional simplification:** add `defaultContainer 'maven'` inside the
`kubernetes { }` block and drop every `container('maven') { }` wrapper.

**Troubleshooting tips:**

- Pods stuck in `Pending` -> check namespace quota/RBAC and scheduler events.
- `mvn: command not found` -> the step did not run inside `container(...)`.
- Container names in YAML must match the `container('...')` argument.

---

## Jenkinsfile.lockable-resource

**What `lock('production-db-migration') { ... }` guarantees:** at most one
build (from ANY job that uses the same resource name) is inside the block at
a time. Others queue (blue). The lock is released when the block exits, even
on failure.

**Setup:** *Manage Jenkins -> System -> Lockable Resources Manager -> Add*:
name `production-db-migration`, quantity 1. The names in the manager and in
the Jenkinsfile must match exactly.

**Difference vs `disableConcurrentBuilds()`:**

| Mechanism | Scope |
|-----------|-------|
| `disableConcurrentBuilds()` | Only THIS job cannot run twice at once |
| `lock('resource')` | ALL jobs locking the same resource |

---

## Jenkinsfile.retry-timeout-catch-error

| Construct | Scope | What happens on failure |
|-----------|-------|-------------------------|
| `options { timeout(...) }` | Whole pipeline | Build aborted |
| `timeout(time: 5, unit: 'MINUTES') { ... }` | One block | Block aborted, stage fails |
| `retry(3) { ... }` | One block | Block re-run up to 3 attempts total |
| `catchError(buildResult: 'UNSTABLE', stageResult: 'FAILURE') { ... }` | One block | Stage marked FAILURE, build UNSTABLE, pipeline **continues** |
| `warnError('msg') { ... }` | One block | Block fails -> build UNSTABLE + message; pipeline continues |
| `try { } catch (e) { } finally { }` in `script { }` | Scripted code | You decide: `currentBuild.result = 'UNSTABLE'` etc. |

**Which buildResult values exist:** `SUCCESS`, `UNSTABLE`, `FAILURE`,
`NOT_BUILT`, `ABORTED`. `catchError` and `warnError` only *worsen* a result
(they never turn FAILURE back into SUCCESS).

**Rule of thumb:** use `retry` for genuinely flaky I/O (network downloads,
browser tests), not to hide real bugs.

---

## Jenkinsfile.using-shared-library

```groovy
@Library('company-ci-lib') _
```

- The annotation must sit **above** `pipeline {}` and needs a target; `_`
  is the conventional throwaway.
- The library must be registered in *Manage Jenkins -> System -> Global
  Pipeline Libraries* with the name `company-ci-lib`.
- Pin a version for reproducible builds: `@Library('company-ci-lib@v1.2.0') _`.

**Calling library code:** files in `vars/` become global variables callable
like steps. `vars/notifySlack.groovy` defines `call(Map)`, so:

```groovy
notifySlack channel: '#releases', status: 'SUCCESS'
```

See `../10-shared-library/` for the library-side layout and code.
