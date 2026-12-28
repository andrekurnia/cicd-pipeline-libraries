# Scripts

Helper checks used by `.github/workflows/validate.yml` and runnable locally.

| Script | What it checks |
| ------ | -------------- |
| `check-library.sh` | Every folder has a `README.md`; every pipeline/config file has the header comment block; no tabs, no CRLF, trailing newline present |
| `validate_yaml.py` | Every `*.yml` / `*.yaml` file parses as valid YAML (needs PyYAML) |

## Run locally

```bash
bash scripts/check-library.sh
python3 scripts/validate_yaml.py
```

Both scripts exit non-zero and print the offending file when a check fails.
