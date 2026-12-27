#!/usr/bin/env bash
# Rename the template's placeholder project to this repo's own name.
#
# Usage (run once, from the repo root, right after creating a repo from the template):
#   bash scripts/rename-project.sh            # uses the repo folder name
#   bash scripts/rename-project.sh my-tool    # or give a name explicitly
#
# What it changes:
#   src/python_devsecops_template/  ->  src/<new_name>/
#   "python-devsecops-template" / "python_devsecops_template" in pyproject.toml
#   README.md  ->  a fresh starter README for the new project
# Then it re-locks, syncs and runs the tests to prove the renamed project works.
set -euo pipefail

OLD_DIST="python-devsecops-template"
OLD_PKG="python_devsecops_template"

NEW_DIST="${1:-$(basename "$(git rev-parse --show-toplevel)")}"
NEW_PKG="${NEW_DIST//-/_}"

# Project names: lower-case letters, digits and hyphens, starting with a letter.
if [[ ! "$NEW_DIST" =~ ^[a-z][a-z0-9-]*$ ]]; then
  echo "Invalid name '$NEW_DIST': use lower-case letters, digits and hyphens (e.g. entra-mfa-audit)." >&2
  exit 2
fi
if [[ "$NEW_DIST" == "$OLD_DIST" ]]; then
  echo "This is the template itself; nothing to rename." >&2
  exit 2
fi
if [[ ! -d "src/$OLD_PKG" ]]; then
  echo "src/$OLD_PKG not found: already renamed, or not run from the repo root." >&2
  exit 1
fi

echo "Renaming $OLD_DIST -> $NEW_DIST (package $NEW_PKG)"
git mv "src/$OLD_PKG" "src/$NEW_PKG"
perl -pi -e "s/\Q$OLD_DIST\E/$NEW_DIST/g; s/\Q$OLD_PKG\E/$NEW_PKG/g" pyproject.toml

# Replace the template's README with a starter README for this project.
cat > README.md <<EOF
# $NEW_DIST

TODO: one paragraph on what this tool does and which control(s) it provides evidence for.

Created from [python-devsecops-template](https://github.com/sm-grc-lab/python-devsecops-template):
local pre-commit gates, five CI gates (\`lint\`, \`test\`, \`sast\`, \`sca\`, \`workflow-security\`)
and the \`main-protection\` ruleset.

## Development

\`\`\`bash
uv sync
pre-commit install
uv run pytest
\`\`\`
EOF

echo "Re-locking and syncing..."
uv lock
uv sync

echo "Running tests..."
uv run pytest -q

echo
echo "Done. Review with:  git status && git diff"
