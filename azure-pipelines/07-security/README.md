# Azure Pipelines - 07 Security

Where credentials live and how they reach your steps safely.

## Index

| File | Feature | In one sentence |
|------|---------|-----------------|
| `secrets-and-service-connections.yml` | variable groups, env mapping, `DownloadSecureFile@1`, federated service connections | secret variables are explicit, secure files are downloadable, cloud auth uses service connections |

---

## secrets-and-service-connections.yml

**The four ways credentials reach a pipeline:**

| Mechanism | Where defined | How used | Best for |
|-----------|---------------|----------|----------|
| Secret variable / variable group | Library -> Variable groups | `env: X: $(SECRET)` in a step | API keys, webhook URLs |
| Secure file | Library -> Secure files | `DownloadSecureFile@1` -> `$(task.secureFilePath)` | kubeconfig, certificates, keystores |
| Service connection | Project Settings -> Service connections | referenced by tasks (`Docker@2`, `AzureCLI@2`...) | cloud/registry auth, federated OIDC |
| `System.AccessToken` | automatic per run | `env: TOKEN: $(System.AccessToken)` | git push / REST API calls within the org |

**Rules the file demonstrates:**

- Secret variables are NOT automatically exposed as environment variables
  (non-secret ones are). Always map them with `env:` inside the step.
- Never print a secret. Azure masks the literal value in logs, but derived
  strings (base64, slices) are not masked - test with `[ -z ]` / `${#VAR}`.
- `DownloadSecureFile@1` needs `name:` so the output variable is
  `$(<name>.secureFilePath)`; the file is deleted after the job.
- Service connections with **workload identity federation (OIDC)** avoid
  storing any cloud secret at all: Azure DevOps exchanges a short-lived
  token with your cloud provider (shown commented with `AzureCLI@2`).

**Gotchas:**

- Variable groups can be linked to Azure Key Vault (Library -> + Variable
  group -> Link secrets from an Azure key vault); then secrets are synced
  from the vault instead of typed in the portal.
- A secret marked in a variable group is still `$(name)` in YAML - the
  "secret" flag only affects masking/logging and auto-export.
- `$(kubeconfigFile.secureFilePath)` is a macro available after the task ran
  (in a later step, not inside the same task).
- Protect production secrets with environment approvals/checks and restrict
  which pipelines may use the variable group (*Pipeline permissions* in
  Library).
