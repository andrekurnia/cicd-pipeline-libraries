# GitHub Actions - 08 Notifications

GitHub Actions has no `post` block. The equivalents are:

- `if: always()` / `if: failure()` / `if: success()` on **steps** and **jobs**
- `$GITHUB_STEP_SUMMARY` - Markdown shown on the workflow run page
- a separate job with `needs:` + `if: always()` for external notifications

## Index

| File | What it does |
|------|--------------|
| `slack-and-summary.yml` | Writes a Markdown summary table on the run page and sends a Slack webhook message from a `notify` job that runs even when CI fails. |

---

## slack-and-summary.yml

**Flow:**

```
ci      : install -> test -> build -> always: write $GITHUB_STEP_SUMMARY
notify  : needs: ci, if: always() -> curl Slack Incoming Webhook with needs.ci.result
```

**How the result is passed around:**

- A job with `needs: ci` is skipped if `ci` fails - unless it has
  `if: always()`.
- `${{ needs.ci.result }}` = `success`, `failure`, `cancelled` or `skipped`.
- `${{ job.status }}` inside the job = current status so far (useful in an
  `if: always()` summary step).

**Step summary:** anything you append to the file at `$GITHUB_STEP_SUMMARY`
is rendered as Markdown on the run's summary page. No plugin, no artifact -
great for test tables, coverage numbers, links.

**Slack:** the `curl` call posts an Incoming Webhook payload
(`{"attachments":[{"color":..., "text":...}]}`). Keep the webhook URL in the
`SLACK_WEBHOOK_URL` secret and map it via `env:` in the step. For richer
messages use the official `slackapi/slack-github-action@v2` with a bot token.

**Auth note:** `GITHUB_TOKEN` is already available as `${{ secrets.GITHUB_TOKEN }}`;
only external services need their own secrets.
