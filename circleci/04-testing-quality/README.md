# CircleCI - 04 Testing & Quality

Parallel matrices and service-backed integration tests.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `matrix-tests.yml` | job `parameters:` + workflow `matrix` + secondary containers | run tests on Node 18/20/22 in parallel and integration tests against Postgres |

---

## matrix-tests.yml

**Workflow matrix:**

```yaml
- test:
    matrix:
      parameters:
        node-version: ["18.20", "20.11", "22.4"]
```

- The job declares `parameters:` (with type/default); the `matrix` block
  expands one job into N in the workflow graph, each with a different value.
- Inside the job use `<< parameters.node-version >>` - it even works in
  `image: cimg/node:<< parameters.node-version >>` and in cache keys.
- CircleCI's "parallelism" (splitting one job's tests across containers via
  `parallelism: N` + `circleci tests split`) is a different feature for
  sharding a single test suite - not used here.

**Service containers (integration job):**

- The second entry under `docker:` (`cimg/postgres:16.4`) starts alongside
  the primary container; the primary reaches it at `localhost:5432`.
- `environment:` under the service configures the official Postgres image
  (DB/user/password). Job-level `environment:` sets `DATABASE_URL`.
- `nc -z localhost 5432` waits for the DB to accept connections; container
  start != DB ready.

**Gotchas:**

- A matrix cell that fails marks the whole workflow failed, but sibling cells
  keep running (there is no fail-fast toggle like some other tools).
- Service containers add startup time to every job - keep heavy services on
  the integration job only (filtered to `main` here).
- `store_test_results` requires JUnit XML files; `store_artifacts` keeps the
  raw coverage folder viewable in the UI.
- Cache keys include the Node version, so each matrix cell keeps its own npm
  cache (`npm-deps-<version>-<checksum>`).
