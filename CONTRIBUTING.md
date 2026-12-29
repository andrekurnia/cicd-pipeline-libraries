# Contributing to the CI/CD Pipeline Library

This repo is a **reference library**: a change is only "done" when the
pipeline files AND the documentation around them are updated together.

---

## Ground rules

| Rule | Why |
|------|-----|
| Every folder has a `README.md` | People browse folders first - each one must explain its files in plain language |
| Every pipeline file starts with a header comment block | Readers decide "is this the file I need?" from the top of the file |
| No secrets in YAML / Groovy, ever | Reference secrets by name only; create them in the tool's settings |
| Placeholders in `<UPPERCASE>` or marked `CHANGE ME` | Makes it obvious what must be replaced before use |
| Pin tool / image / action versions | Reproducible builds; no `latest` tags |
| Linux runners unless the file says otherwise | Matches the default of every tool in this library |
| LF line endings, spaces only (no tabs) | YAML forbids tabs; LF keeps files identical on every OS |
| No emoji in files | Plain ASCII renders cleanly everywhere (terminals, diffs, PDFs) |

---

## Header block template

**YAML-based tools** (GitHub Actions, GitLab CI, Azure Pipelines, CircleCI):

```yaml
# =============================================================================
# FILE     : <folder>/<file>.yml
# PURPOSE  : one sentence - what the pipeline does
# USE FOR  : when to pick this file over its neighbours
# HOW TO   : copy to <standard path>; replace every CHANGE ME / <PLACEHOLDER>
# PREREQUISITES:
#   - credentials / secrets / contexts / environments to create
# KEY IDEAS:
#   - 3-5 bullets explaining what makes it work
# =============================================================================
```

**Jenkinsfiles** use the same fields with `// ===` comment lines.

---

## Adding one pipeline file

1. Pick the tool folder, then the numbered folder that matches the function
   (use cases go in `use-cases/<tier>/`; Jenkins use cases live in
   `jenkins/11-use-cases/<tier>/`).
2. Name the file for what it does (e.g. `ssh-deploy.yml`,
   `Jenkinsfile.tag-release`).
3. Write the file with the header block above, placeholders, and pinned
   versions.
4. **Folder `README.md`**: add a table row and a plain-language explanation
   (what it does, gotchas).
5. **Tool `README.md`**: add a row to the decision table.
6. **If it is a use case**: update `use-cases/README.md`, the tier
   `README.md`, and the master `README.md` "Use cases by tier" table.
7. **If it introduces a concept not yet in the master concept map**: add a
   row to `README.md` at the repo root.
8. Add a line under `## [Unreleased]` in [`CHANGELOG.md`](CHANGELOG.md).
9. Run the checklist below.

## Adding a new tool folder

1. Mirror the layout: `01-basics` ... `09-advanced` (only the folders that
   fit the tool) plus `use-cases/` with `common/`, `intermediate/`,
   `advanced/` and a README in every folder.
2. Write a tool-level `README.md`: how to use, decision table, folder map,
   quick-reference anatomy, tool/image checklist, accuracy notes.
3. Use the same 9 use-case scenarios where they make sense (web app CI/CD,
   container image CI, scheduled E2E regression, microservice release,
   monorepo changes, Terraform plan/apply, GitOps release, cross-platform
   release, supply-chain hardened image release).
4. Update the master `README.md`: folder tree, "Which tool folder do I
   need?", "Library layout" extras, "Use cases by tier", concept map, and
   accuracy notes.

## Adding a new documentation file

Keep documentation skimmable: tables over prose, one idea per bullet,
plain language over jargon, and a link back to the related pipeline files.

---

## Documentation checklist (before you commit / open a PR)

- [ ] File starts with the header comment block
- [ ] Folder `README.md` lists the file and explains it in plain language
- [ ] Tool `README.md` decision table points to it
- [ ] Master `README.md` tables updated if tiers, tools or concepts changed
- [ ] No real secrets, account IDs, tokens or internal hostnames
- [ ] Every value the user must change is `<UPPERCASE>` or marked `CHANGE ME`
- [ ] Versions pinned (images, actions, tools)
- [ ] YAML / Groovy is valid (e.g. `circleci config validate`; GitHub Actions
      can be checked with `actionlint`)
- [ ] No tabs; LF line endings; no emoji
- [ ] `bash scripts/check-library.sh` passes
- [ ] `CHANGELOG.md` has an entry (or one already covers the change)

The same checks run automatically in CI (`.github/workflows/validate.yml`)
on every push to `main` and every pull request.

---

## Version maintenance

- The actions used by `.github/workflows/validate.yml` are updated weekly by
  Dependabot (`.github/dependabot.yml`) - merge those PRs when they are green.
- Actions, images and tool versions pinned inside the `github-actions/`,
  `gitlab-ci/`, `azure-pipelines/`, `circleci/` and `jenkins/` templates are
  bumped manually in a dedicated PR so the README notes stay in sync.

---

## License

By contributing you agree that your contributions are licensed under the
MIT License - see [`LICENSE`](LICENSE).
