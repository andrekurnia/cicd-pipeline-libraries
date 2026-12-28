# Changelog

All notable changes to this project are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.0.0] - 2026-12-28

### Added

- **Jenkins library** (`jenkins/`): 01-basics through 09-advanced, a
  `10-shared-library/` with `vars/notifySlack.groovy`, and `11-use-cases/`
  with 6 tiered Jenkinsfiles.
- **GitHub Actions library** (`github-actions/`): 01-basics through
  09-advanced plus 6 use-case workflows (2 per tier).
- **GitLab CI library** (`gitlab-ci/`): 01-basics through 09-advanced plus
  6 use-case pipelines (2 per tier).
- **Azure Pipelines library** (`azure-pipelines/`): 01-basics through
  09-advanced (Node.js, Java, Python, Go, Docker/ACR, tests, deploys,
  triggers, secrets, notifications, templates) plus 6 use-case pipelines.
- **CircleCI library** (`circleci/`): 01-basics through 09-advanced (Node.js,
  Java, Python, Go, Docker, matrix tests, deploys, triggers, contexts,
  notifications, reusable config) plus 6 use-case configs.
- **Use-case tiers** shared by all five tools: web app CI/CD, container image
  CI, microservice release, monorepo change-based builds, GitOps release
  (Kustomize + Argo CD) and cross-platform tag release with checksums.
- **Documentation**: master `README.md` with decision tables and a
  cross-tool concept map, tool-level READMEs, and a plain-language
  `README.md` in every folder.
- **Repository docs**: MIT `LICENSE`, `CONTRIBUTING.md` (conventions,
  header template, documentation checklist), this `CHANGELOG.md`.
- **Validation automation**: `.github/workflows/validate.yml` runs structure
  checks (`scripts/check-library.sh`), YAML syntax checks
  (`scripts/validate_yaml.py`), `actionlint` on the GitHub Actions templates
  and `markdownlint-cli2` on Markdown; `.github/dependabot.yml` keeps the
  workflow's own actions up to date.

### Fixed

- `github-actions/09-advanced/caller-workflow.yml` and
  `github-actions/09-advanced/matrix-build.yml` had unquoted colons inside
  plain YAML scalars, which made them invalid YAML.
