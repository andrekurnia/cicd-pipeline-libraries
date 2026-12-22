# 10 - Shared Library (example)

The **library side** of the shared-library pattern: reusable code stored in
its own Git repository and loaded by many Jenkinsfiles.

> To *use* this library from a pipeline, see
> `../09-advanced/Jenkinsfile.using-shared-library`.

## Repository layout

```
company-ci-lib/                 <- its own Git repo
├── vars/                       <- GLOBAL VARIABLES (callable like steps)
│   └── notifySlack.groovy      <- callable as notifySlack(...)
├── src/                        <- Groovy classes (helper code, optional)
│   └── org/example/Utils.groovy
└── resources/                  <- static files (templates, scripts, optional)
```

| Folder | What goes in it | How it is used from a Jenkinsfile |
|--------|-----------------|-----------------------------------|
| `vars/` | One `.groovy` file per global variable; file name = variable name | `notifySlack(...)` / `notifySlack.call(...)` |
| `src/` | Standard Groovy classes (packages) | `import org.example.Utils` or `Utils.method()` |
| `resources/` | Non-Groovy files (JSON, shell snippets) | `libraryResource('org/example/template.json')` |

## vars/notifySlack.groovy

**Convention:** `vars/<name>.groovy` becomes a global variable named `<name>`.
Calling it runs its `def call(...)` method.

**Signature:** `notifySlack(Map config = [:])`

| Key | Default | Meaning |
|-----|---------|---------|
| `channel` | `#ci-builds` | Slack channel |
| `status` | `INFO` | Text prefix of the message |
| `color` | derived from status | `good` / `danger` / `warning`, or explicit hex |

**Usage from any Jenkinsfile after `@Library('company-ci-lib') _`:**

```groovy
notifySlack channel: '#releases', status: 'SUCCESS'
notifySlack()                                          // all defaults
notifySlack status: 'FAILURE', color: '#ff00ff'        // override color
```

**Why `statusColor(status)` is a separate method:** keeps `call()` short;
it is a plain helper in the same script file.

## Registering the library in Jenkins

*Manage Jenkins -> System -> Global Pipeline Libraries -> Add*:

| Field | Value |
|-------|-------|
| Name | `company-ci-lib` (must match `@Library('company-ci-lib')`) |
| Default version | branch/tag to use when none is pinned, e.g. `main` |
| Retrieval method | Modern SCM -> Git -> repository URL + credentials |

Check **"Allow default version to be overridden"** to use `@Library('company-ci-lib@v1.2.0') _`.

## Best practices

- **Version your library**: pin a tag in Jenkinsfiles (`@Library('company-ci-lib@v1.2.0') _`)
  so a library change cannot silently alter every pipeline at once.
- **Keep `vars/` small**: put real logic in `src/` classes and call them from `vars/`.
- **No secrets in the library**: bind credentials in the Jenkinsfile, pass
  values in, or use `withCredentials` inside the library code.
- **Test changes**: add a "library unit test" folder job that runs the vars
  against a throwaway pipeline before merging.
