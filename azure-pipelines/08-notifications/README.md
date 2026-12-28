# Azure Pipelines - 08 Notifications

Slack notification after a run, in both directions (success / failure).

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `slack-notify.yml` | `dependsOn` + `condition: always()` + `dependencies.<job>.result` | post the run result to Slack with a link to the run |

---

## slack-notify.yml

- `notify` job has `dependsOn: test` and `condition: always()` -> it runs
  whether `test` succeeded, failed or was cancelled.
- `variables: testResult: $[ dependencies.test.result ]` is a runtime
  expression evaluated when `notify` starts; valid values: `Succeeded`,
  `Failed`, `SucceededWithIssues`, `Skipped`, `Canceled`.
- The bash step picks a colour and builds the JSON payload with `printf`;
  `SLACK_WEBHOOK_URL` is a secret mapped via `env:`.
- The run link is built from predefined variables:
  `$(System.CollectionUri)$(System.TeamProject)/_build/results?buildId=$(Build.BuildId)`.

**Gotchas:**

- Without `condition: always()` the notify job would be skipped when `test`
  fails - which is exactly when you want the message.
- To notify only on failure, change the condition to `failed()` and drop the
  if/else in bash.
- Slack mrkdwn: `*bold*`, `` `code` ``; escape backticks in double-quoted
  bash strings (`\``).
- To post from a deployment stage, use the same job after the deployment
  job; `dependencies` keys are stage/job names.
- Microsoft Teams can replace Slack here: an Incoming Webhook + the same
  `curl` pattern (payload is a simple JSON `{"text": "..."}` card).
