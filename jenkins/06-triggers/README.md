# 06 - Triggers

How builds start without a human clicking *Build Now*.

## Index

| File | Trigger mechanism | Typical use |
|------|-------------------|-------------|
| `Jenkinsfile.cron-nightly` | `triggers { cron(...) }` on a clock | Nightly regression, reports, cleanups |
| `Jenkinsfile.poll-scm` | `triggers { pollSCM(...) }` | Auto-build without webhooks |
| `Jenkinsfile.upstream-downstream` | `triggers { upstream(...) }` + `build job:` | Job A builds, Job B deploys |
| `Jenkinsfile.tag-release` | Multibranch + tag build (`buildingTag()`) | Release on `git push --tags` |

---

## Jenkinsfile.cron-nightly

**Syntax:** `cron('MIN HOUR DAY-OF-MONTH MONTH DAY-OF-WEEK')`

| Field | Values | Example |
|-------|--------|---------|
| Minute | 0-59 | `H` (hashed) |
| Hour | 0-23 | `2` |
| Day of month | 1-31 | `*` |
| Month | 1-12 | `*` |
| Day of week | 0-7 (0 and 7 = Sunday) | `1-5` (Mon-Fri) |

**`H` (hash):** Jenkins picks a stable value for your job, e.g. minute 37.
This prevents every job from starting at `:00`. `H/15` means every 15 minutes
at a hashed offset (`H(0-14)/15` style spread). Avoid mixing `H` and fixed
ranges unless you understand the ranges.

**Timezone:** `cron('TZ=Asia/Jakarta\nH 2 * * 1-5')` runs in WIB regardless
of the controller's timezone. `\n` separates the timezone line from the
schedule line (inside the Groovy string it is a real newline).

**Common schedules:**

| Expression | Meaning |
|------------|---------|
| `H 2 * * 1-5` | Weekday nights around 02:00 |
| `H 4 * * 0` | Every Sunday around 04:00 |
| `H/30 * * * *` | About every 30 minutes |
| `H H * * *` | Once a day, hashed minute and hour |

---

## Jenkinsfile.poll-scm

**Syntax:** `triggers { pollSCM('H/15 * * * *') }`

- Every 15 minutes Jenkins asks the SCM whether the configured branch has
  new commits; if yes, a build is queued.
- Requires the job to have **Pipeline script from SCM** set up (the Poll SCM
  option must be able to find the repo config).
- Not for Multibranch jobs - they scan automatically.
- Up to 15 minutes latency and extra git traffic. Prefer webhooks when you
  have them; keep polling only as a fallback.

---

## Jenkinsfile.upstream-downstream (the downstream job)

There are two ways to chain jobs - use **one**, not both.

**PUSH - upstream job adds this step** (can pass parameters, wait or not):

```groovy
stage('Trigger Deploy') {
    steps {
        build job: 'app-deploy',
              wait: false,
              parameters: [
                  string(name: 'VERSION', value: "${env.BUILD_NUMBER}"),
                  booleanParam(name: 'RUN_SMOKE_TESTS', value: true)
              ]
    }
}
```

- `wait: false` -> upstream finishes immediately; `wait: true` (default)
  blocks until the downstream job finishes.
- `propagate: true` (default, only matters when `wait: true`) -> if the
  downstream fails, the upstream also fails. Set `propagate: false` to only
  record it.

**PULL - downstream job (the file in this folder)** declares:

```groovy
triggers { upstream(upstreamProjects: 'app-build', threshold: hudson.model.Result.SUCCESS) }
```

- `threshold: SUCCESS` = only trigger when upstream succeeds.
  `UNSTABLE` would also trigger on unstable builds, etc.
- This form cannot pass parameters on its own; the downstream uses defaults
  unless the upstream pushes them with `build job: ...` (or the Parameterized
  Trigger plugin is installed).

**Choosing:** if you need to pass `VERSION` from upstream, use PUSH only.

---

## Jenkinsfile.tag-release

Not a `triggers {}` example - it relies on a **Multibranch Pipeline** seeing
a tag ref. Push a tag and Jenkins builds it with `TAG_NAME` set.

**Conditions used:**

| Condition | True when |
|-----------|-----------|
| `buildingTag()` | Build is from any tag |
| `tag "v*"` | Build is from a tag matching glob `v*` |

**Flow:** every branch build runs `Test`; only `v*` tags run `Publish Release`
(and get a nicer build display name like `v1.2.3 (#57)`).

**Setup:** Multibranch job + webhook (GitHub/GitLab). Make sure tag builds
are discovered - Multibranch scans tags by default when "Discover tags" is
enabled in the branch source behaviour (on by default in GitHub Branch Source).
