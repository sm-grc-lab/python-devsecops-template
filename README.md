# python-devsecops-template

Template for new Python projects in the `sm-grc-lab` organisation, with the
**minimal-tier DevSecOps pipeline** built in and tested.

## What you get

| Layer | What | Where |
|---|---|---|
| Local gates (every commit) | Ruff lint/format, Gitleaks, actionlint, zizmor | `.pre-commit-config.yaml` |
| CI gates (every PR) | `lint`, `test`, `sast` (Bandit), `sca` (pip-audit), `workflow-security` (zizmor) | `.github/workflows/ci.yml` |
| Supply chain | Actions pinned to commit SHAs; tool versions pinned in `uv.lock`; weekly Dependabot updates with a 7-day cooldown | `ci.yml`, `uv.lock`, `.github/dependabot.yml` |
| Change control on `main` | PR required, 5 checks required, signed commits, no force-push, linear history, no bypass | `rulesets/main-protection.json` |

## Start a new project from this template

```bash
cd ~/code
gh repo create sm-grc-lab/<new-repo> --template sm-grc-lab/python-devsecops-template --public --clone
cd <new-repo>
bash scripts/rename-project.sh
pre-commit install
git add -A && git commit -m "chore: initialise from python-devsecops-template"
git push
# wait for CI to pass, then:
bash scripts/apply-ruleset.sh
```

Full instructions: *Guide 3 – New repo with the DevSecOps pipeline* (Obsidian vault).

## Scripts

| Script | Purpose |
|---|---|
| `scripts/rename-project.sh` | Rename the placeholder package to the repo's name; re-lock and test |
| `scripts/apply-ruleset.sh` | Apply `rulesets/main-protection.json` and merge settings (safe to re-run) |
| `scripts/pin-actions.sh` | Pin new actions to the commit SHA of their latest release |
