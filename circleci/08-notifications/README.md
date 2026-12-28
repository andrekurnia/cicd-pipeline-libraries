# CircleCI - 08 Notifications

Send Slack messages when a workflow succeeds or fails, driven by `when:` on
workflow jobs.

## Index

| File | What it does |
|------|--------------|
| `slack-notify.yml` | `test` job + `notify-success` (`when: on_success`) and `notify-failure` (`when: on_fail`) jobs that POST a message to a Slack incoming webhook with `curl`. |

---

## How the `when:` status works

`when:` on a workflow job looks at the result of the jobs listed in its
`requires:`.

| `when:` value | The job runs when |
|---------------|-------------------|
| `on_success` (default) | all required jobs succeeded |
| `on_fail` | any required job failed |
| `always` | always, regardless of required job results |
| a logic statement | e.g. `when: << pipeline.parameters.run_e2e >>` (see `01-basics/parameters-and-triggers.yml`) |

---

## Gotchas

- Create the context `notify` (Org Settings -> Contexts) with
  `SLACK_WEBHOOK_URL`, or set it as a project environment variable. Referring
  to a context that does not exist fails the workflow with "context not found".
- `notify-failure` must `requires: [test]` as well - otherwise it has nothing
  to fail on and would never run.
- The payload is built with `printf` instead of hand-written JSON so quotes
  and shell expansion cannot break the JSON.
- `CIRCLE_SHA1` is the full commit SHA; `${CIRCLE_SHA1:0:7}` is the short
  form used in the message. `CIRCLE_BUILD_URL` links back to the run.
- Treat the webhook URL as a secret: never print it or echo the payload with
  `set -x`.
