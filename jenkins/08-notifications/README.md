# 08 - Notifications & Post Actions

Telling humans what happened after a build finishes.

## Index

| File | What it does | Extra plugins |
|------|--------------|---------------|
| `Jenkinsfile.slack-notify` | Colored Slack message per result (success/failure/unstable/aborted). | Slack Notification |
| `Jenkinsfile.email-notify` | HTML email on success; failure email adds commit authors + culprits. | Email Extension |
| `Jenkinsfile.post-conditions` | Reference: every `post` condition and when it fires. | None |

---

## Jenkinsfile.slack-notify

**Flow:** `post { success/failure/unstable/aborted }` -> `script { sendSlackResult(color, status) }`
-> `slackSend(channel:, color:, message:)`.

**Color mapping used:**

| Result | Color | Slack appearance |
|--------|-------|------------------|
| SUCCESS | `good` | green |
| UNSTABLE | `warning` | yellow |
| FAILURE | `danger` | red |
| ABORTED | `#808080` | grey (hex colors are allowed too) |

**Why a helper function:** the same `slackSend` call is needed in four post
blocks, so `sendSlackResult(...)` is defined **outside** the `pipeline { }` block
(at the bottom of the file). Jenkinsfiles are Groovy scripts, so top-level
methods are allowed; call them from a `script { }` block.

**Setup checklist:**

1. Install *Slack Notification* plugin.
2. *Manage Jenkins -> System -> Slack*: set workspace, default channel, and
   the bot token credential.
3. Invite the bot into the channel (`/invite @your-bot`).

---

## Jenkinsfile.email-notify

**Two rules that make or break email-ext:**

1. **Single-quote the `body`** (`''' ... '''`). The body is a template
   expanded by the Email Extension plugin using its own tokens
   (`${BUILD_URL}`, `${JOB_NAME}`, `${BUILD_NUMBER}`, `${BUILD_STATUS}`,
   `${CHANGES}`, ...). Double quotes would make Groovy try to resolve those
   variables itself -> `MissingPropertyException`.
2. **`subject` may use double quotes** because it uses Groovy's own
   `${env.JOB_NAME}` values, which Groovy resolves fine.

**`recipientProviders` on failure:**

| Provider | Who it adds |
|----------|-------------|
| `developers()` | Commit authors since the last successful build |
| `requestor()` | The user who triggered the build |
| `culprits()` | Authors of commits suspected of breaking the build |

`to:` recipients are always included, providers are added on top.

**Setup:** SMTP in *Manage Jenkins -> System -> Extended E-mail Notification*
and a valid default sender address.

---

## Jenkinsfile.post-conditions

Reference table (all conditions in one file, each one echoes its name):

| Condition | Runs when | Typical content |
|-----------|-----------|-----------------|
| `always` | Every build, any result | Archive artifacts, publish reports, notify |
| `success` | Result = SUCCESS | Deploy, tag, notify |
| `unstable` | Result = UNSTABLE | Warning notification |
| `failure` | Result = FAILURE | Alert, rollback, save logs |
| `aborted` | Cancelled / input rejected | Cleanup notification |
| `changed` | Result differs from previous build | Status-change notification |
| `fixed` | Previous failed/unstable, now SUCCESS | "Back to green" message |
| `regression` | Previous SUCCESS, now FAILURE/UNSTABLE | "It broke" message |
| `cleanup` | Always, **after all other** post blocks | `cleanWs()` |

**Ordering rules of thumb:**

- `cleanup` is guaranteed to be last.
- `always` runs in addition to whichever result-specific block matches.
- `changed`, `fixed`, `regression` compare this build to the previous build
  of the same job; they can fire together with result-specific blocks.

**About UNSTABLE:** a build becomes UNSTABLE when a step calls
`unstable('message')`, or when `catchError(buildResult: 'UNSTABLE')` /
`warnError` catches a failure.
