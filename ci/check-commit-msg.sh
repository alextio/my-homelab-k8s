#!/usr/bin/env bash
# Checks a commit message's summary line against the commit rules in the
# parent repo's docs/agents/git.md. Takes the message file: run as a
# commit-msg hook by pre-commit, and by CI on the PR title (squash merges
# use it as the commit summary).
set -euo pipefail

summary="$(grep -v '^#' "$1" | head -n1 || true)"

# Messages git writes itself.
case "$summary" in
  "Merge "* | "Revert "* | "fixup! "* | "squash! "* | "amend! "*) exit 0 ;;
esac

types='feat|fix|refactor|style|docs|test|perf|ci|chore'
pattern="^($types)(\([a-z0-9._/-]+\))?!?: [a-z0-9\`].*[^.]$"

if ! [[ "$summary" =~ $pattern ]]; then
  cat >&2 <<MSG
Commit summary doesn't follow the format:
  $summary

Expected: <type>(<scope>): <summary>
- type is one of: ${types//|/, }
- no emoji, lowercase after the colon, no period at the end
MSG
  exit 1
fi

length=${#summary}
if ((length > 72)); then
  echo "Commit summary is $length characters; the limit is 72:" >&2
  echo "  $summary" >&2
  exit 1
fi
if ((length > 50)); then
  echo "warning: commit summary is $length characters; aim for 50 or fewer." >&2
fi
