# `vars/` - global pipeline variables

Each `.groovy` file here lives at `vars/<name>.groovy` in your shared
library repo (`company-ci-lib/`). The FILE NAME becomes a global variable
that any Jenkinsfile loading the library can call as a step.

| File | Global step | What it does |
|------|-------------|--------------|
| `notifySlack.groovy` | `notifySlack` | Sends a Slack message via the Slack Notification plugin (`slackSend`). Call it as `notifySlack channel: '#releases', status: 'SUCCESS'`. Colour is picked from status: `SUCCESS` -> green (`good`), `FAILURE` -> red (`danger`), anything else -> `warning`. Defaults: channel `#ci-builds`, status `INFO`. |

## How to use it

```groovy
// In your Jenkinsfile header:
@Library('company-ci-lib') _

// In a post block or stage:
notifySlack channel: '#releases', status: currentBuild.currentResult
```

Or configure it globally and just call `notifySlack()`.

## Notes

- Only the file name (`notifySlack`) becomes the global variable; the
  helper method `statusColor` inside is reachable as
  `notifySlack.statusColor(...)` but is not meant to be called directly.
- Requires the **Slack Notification** plugin on the Jenkins controller and
  a Slack config/credential already set up in Manage Jenkins.
- See `../README.md` for how to register the library in Jenkins
  (Manage Jenkins -> System -> Global Pipeline Libraries).
