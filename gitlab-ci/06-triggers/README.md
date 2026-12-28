# GitLab CI - 06 Triggers

How pipelines and jobs start: schedules and tag-driven releases.
(Branch / MR / tag / manual rules are covered in `01-basics/rules-triggers.yml`.)

## Index

| File | Trigger | In one sentence |
|------|---------|-----------------|
| `schedule-cron.yml` | `$CI_PIPELINE_SOURCE == "schedule"` | nightly e2e + report jobs that only run from a Pipeline Schedule |
| `tag-release.yml` | `$CI_COMMIT_TAG` + `release:` keyword | push `v1.4.0` -> build -> GitLab Release with asset link |

---

## schedule-cron.yml

**Schedules live in the UI, not in YAML.** Create one under
*Build -> Pipeline schedules -> New schedule*: cron expression, timezone,
target branch, optional variables. The resulting pipeline has
`CI_PIPELINE_SOURCE == "schedule"`.

- Normal CI jobs add `- if: $CI_PIPELINE_SOURCE == "schedule"` +
  `when: never` first, so they do not re-run on the nightly trigger
  (or simply leave them - re-running tests at night is sometimes desired).
- Nightly jobs add `rules: - if: $CI_PIPELINE_SOURCE == "schedule"`.
- The schedule's Variables tab can pass values for that schedule only
  (e.g. `TEST_ENV: staging`); they are overridden by the job rules
  `variables:` here.
- `when: always` on `nightly-report` makes the report run even if the e2e
  job failed (`when: on_success` would skip it).

**Gotchas:**

- Cron is evaluated in the schedule's timezone. GitLab.com defaults to UTC;
  the file header shows the conversion to Asia/Jakarta (WIB).
- Scheduled pipelines run on whichever branch was configured; tags are not
  used. Schedules can be paused/deactivated in the UI.
- Schedules are only created on the project's default branch through the UI,
  but they can target any branch.

---

## tag-release.yml

**Flow:** `git tag v1.4.0 && git push origin v1.4.0` -> GitLab creates a
pipeline where `$CI_COMMIT_TAG = v1.4.0` and `$CI_COMMIT_BRANCH` is empty.

1. `build` runs only on tags, tars `dist/` into `app-v1.4.0.tar.gz`, keeps it
   for a year.
2. `release` uses `image: registry.gitlab.com/gitlab-org/release-cli:latest`
   and the `release:` keyword. GitLab creates a Release object attached to the
   tag, shown in *Deploy -> Releases*, with a download link to the artifact.
3. The link URL `${CI_PROJECT_URL}/-/jobs/${CI_JOB_ID}/artifacts/file/...`
   resolves to the release job's artifacts. Because the build artifact is
   passed to `release` via `needs: [build]`, the tarball exists in the
   release job's artifacts too.

**Gotchas:**

- The tag must already exist when the pipeline runs (a push of the tag) - the
  `release:` keyword can also create tags, but here the tag is the trigger.
- `release-assets` URLs need a public/project-member-accessible location;
  private project artifact links only work for logged-in members with access.
- Regex `^v\d+\.\d+\.\d+$` rejects `v1.4` and `test-tag` - adjust if you use
  other conventions.
- GitLab Premium has "Release evidence" and milestones automation; the Free
  tier supports everything shown here.
