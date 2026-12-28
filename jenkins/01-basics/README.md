# 01 - Basics

Foundational Declarative Pipelines. Start here if you are new to Jenkinsfiles
or want a clean template to copy into a new repository.

## Index

| File | What it does | Trigger | Extra plugins |
|------|--------------|---------|---------------|
| `Jenkinsfile.minimal` | Checkout + one `echo` + a `post` block. Smallest valid pipeline. | Manual | None |
| `Jenkinsfile.build-test-package` | Checkout -> Build -> Test -> Package -> archive artifact. | Manual | Timestamper, Workspace Cleanup |
| `Jenkinsfile.parameters` | Shows all common `parameters` types and how to use them. | Manual | None |
| `Jenkinsfile.multibranch` | Different behaviour for branches, PRs and tags. | Automatic (Multibranch job) | Branch Source plugin (GitHub/GitLab) |

---

## Jenkinsfile.minimal

**What it is:** The smallest pipeline that proves Jenkins can run your job.

**How it flows:**

1. `agent any` - run on any available agent.
2. One stage `Hello` prints job name, build number and agent name.
3. `post { always }` prints the final result.

**Key concept:** Declarative Pipelines automatically run `checkout scm` before
the first stage when `agent` is set (unless you add
`options { skipDefaultCheckout() }`). That is why there is no checkout stage.

---

## Jenkinsfile.build-test-package

**What it is:** The typical CI skeleton used by most teams.

**How it flows:**

1. `agent { label 'linux' }` - only runs on agents tagged `linux`.
2. `options` - 30-minute timeout, keep 20 builds, timestamped logs.
3. `parameters` - a `BRANCH` string parameter.
4. **Checkout** - `git` step clones the chosen branch with a credential.
5. **Build** - runs `./scripts/build.sh`.
6. **Test** - runs `./scripts/test.sh`; stage `post { always }` publishes JUnit
   XML so results show up even when the tests fail.
7. **Package** - runs `./scripts/package.sh` and archives `dist/**`.
8. `post` - prints status messages and runs `cleanWs()` to clean the agent.

**Before you run:** change `<ORG>/<REPO>`, `<GIT_CREDENTIALS_ID>`, the
`./scripts/*.sh` commands, and the report/artifact paths to match your project.

---

## Jenkinsfile.parameters

**What it is:** A reference for every common parameter type.

| Type | UI shows | Use for |
|------|----------|---------|
| `choice` | Dropdown | Fixed set of values (environments) |
| `string` | Text box | Versions, branch names, tags |
| `booleanParam` | Checkbox | On/off switches (`RUN_TESTS`) |
| `text` | Multi-line box | Release notes, commit messages |
| `password` | Password box | Ephemeral secrets only |

**How to read a parameter in a Jenkinsfile:**

- Inside `steps`/Groovy: `params.VERSION`
- Inside `sh '...'` (single quotes): `$VERSION` (Jenkins exposes params as env vars)

**Key gotchas:**

- The `parameters` block only applies **after** the first build; run the job
  once with defaults, then reload the page and you will see the inputs.
- `password` parameters are not a replacement for Jenkins Credentials. Use
  Credentials (`07-security/Jenkinsfile.credentials-patterns`) for real secrets.
- Use **single quotes** in `sh '...'` when you want the shell to expand `$VAR`;
  double quotes let Groovy expand `${...}` before the shell ever sees it.

---

## Jenkinsfile.multibranch

**What it is:** A single Jenkinsfile for a Multibranch Pipeline project that
detects branches, pull requests and tags automatically.

**Where each stage runs:**

| Stage | Condition (`when`) | Runs on |
|-------|--------------------|---------|
| Build | always | every branch, PR and tag |
| Test | always | every branch, PR and tag |
| PR Validation | `changeRequest()` | pull/merge requests only |
| Deploy to Staging | `branch 'main'` | the `main` branch only |
| Release | `buildingTag()` | builds triggered by a git tag |

**Environment variables used** (supplied by the Multibranch plugin):
`BRANCH_NAME`, `CHANGE_ID`, `CHANGE_BRANCH`, `CHANGE_TARGET`, `CHANGE_AUTHOR`,
`TAG_NAME`. The `?: 'none'` syntax is Groovy's Elvis operator (default value
when the variable is null/empty).

**Setup:**

1. Create a **Multibranch Pipeline** item, not a normal Pipeline.
2. Point it at your repo via GitHub/GitLab Branch Source.
3. Enable webhook notifications so scans happen immediately on push.
4. Do **not** add `triggers { pollSCM(...) }`; Multibranch handles scanning.
