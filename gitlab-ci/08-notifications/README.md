# GitLab CI - 08 Notifications

Chat notification on pipeline success/failure, plus what GitLab does natively.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `slack-notify.yml` | `.post` stage + `when: on_success` / `when: on_failure` | send a Slack webhook message with the pipeline result and link |

---

## slack-notify.yml

**How it mimics Jenkins `post`:**
GitLab has no `post {}` block. Instead:

| Jenkins | GitLab CI equivalent |
|---------|----------------------|
| `post { success { } }` | job in stage `.post` with `when: on_success` |
| `post { failure { } }` | job in stage `.post` with `when: on_failure` |
| `post { always { } }` | job in stage `.post` with `when: always` |

- `.post` is a built-in stage that always runs last - you do not list it in
  `stages:`.
- `when: on_failure` on a job means: add this job only if an earlier job
  failed. `when: on_success` (the default) skips it on failure.
- Both jobs `extends: .notify`, which holds the shared image, `stage`,
  `before_script` and `rules`. Hidden jobs (starting with `.`) are never run
  themselves - they are only templates.

**The Slack payload:**

- `$SLACK_WEBHOOK_URL` comes from CI/CD variables (Masked).
- `printf` builds JSON with a colour attachment (`#36a64f` green, `#cf222e` red),
  the pipeline id, project, ref and a clickable link to `$CI_PIPELINE_URL`.
- `curl -fS` fails the notify job on HTTP errors - the pipeline status is not
  affected (notify jobs failing only turn the run into a warning-ish state,
  and the main result is already decided).

**Gotchas:**

- Escaping backticks/asterisks: Slack mrkdwn uses `*bold*` and `` `code` ``;
  in shell double quotes the backticks must be escaped (`\``) or the shell
  tries to run a command.
- To restrict notifications to the default branch, change the `.notify` rules
  to `- if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH`.
- `when: on_failure` jobs appear in the pipeline graph only when the pipeline
  has actually failed - that is expected.
- Email: GitLab sends pipeline failure emails based on each user's
  *User Settings -> Notifications*; for team addresses use the
  *Settings -> Integrations -> Pipeline status emails* style or a Slack
  email-to-channel bridge. No YAML is required for the built-in emails.
