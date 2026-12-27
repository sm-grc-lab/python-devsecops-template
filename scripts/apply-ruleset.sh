#!/usr/bin/env bash
# Apply the branch ruleset (as code) and merge settings to the current repo.
#
# Usage (from the repo root, AFTER the first push and a green CI run):
#   bash scripts/apply-ruleset.sh                         # rulesets/main-protection.json
#   bash scripts/apply-ruleset.sh rulesets/other.json     # or another ruleset file
#
# Creates the ruleset if it doesn't exist, or updates it to match the file if it does,
# so running it again is safe. Then sets squash-only merges and branch auto-delete.
# Why after first CI run: required status checks refer to CI job names, which GitHub
# only knows once CI has run.
set -euo pipefail

FILE="${1:-rulesets/main-protection.json}"
command -v jq >/dev/null || { echo "jq is required: brew install jq" >&2; exit 2; }
[[ -f "$FILE" ]] || { echo "Ruleset file not found: $FILE" >&2; exit 2; }

REPO=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
NAME=$(jq -r .name "$FILE")
EXISTING_ID=$(gh api "repos/$REPO/rulesets" --jq ".[] | select(.name==\"$NAME\") | .id")

if [[ -n "$EXISTING_ID" ]]; then
  echo "Updating ruleset '$NAME' (ID $EXISTING_ID) on $REPO"
  gh api -X PUT "repos/$REPO/rulesets/$EXISTING_ID" --input "$FILE" --jq '{id, name, enforcement}'
else
  echo "Creating ruleset '$NAME' on $REPO"
  gh api -X POST "repos/$REPO/rulesets" --input "$FILE" --jq '{id, name, enforcement}'
fi

echo "Setting merge options: squash only, delete branch on merge"
gh repo edit "$REPO" \
  --enable-squash-merge --enable-merge-commit=false --enable-rebase-merge=false \
  --delete-branch-on-merge

echo
echo "Rulesets now on $REPO:"
gh api "repos/$REPO/rulesets" --jq '.[] | {id, name, enforcement}'
