#!/usr/bin/env bash
set -euo pipefail

root=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo "Run this script from inside the project Git repository." >&2
  exit 2
}
cd "$root"

echo "Repository: $root"
git status --short --branch
echo

mapfile -d '' staged < <(git diff --cached --name-only -z)
if ((${#staged[@]} == 0)); then
  echo "No staged files. Nothing to preflight."
  exit 0
fi

failed=0
echo "Staged files:"
for path in "${staged[@]}"; do
  printf '  %s\n' "$path"
  lower=${path,,}
  case "$lower" in
    *.apk|*.xapk|*.apks|*.aab|*.pcap|*.pcapng|*.cap|*.har|*.jks|*.keystore)
      echo "BLOCKED: raw app, capture, or key artifact staged: $path" >&2
      failed=1
      ;;
    .env|.env.*)
      if [[ "$path" != ".env.example" ]]; then
        echo "BLOCKED: local environment file staged: $path" >&2
        failed=1
      fi
      ;;
    */jadx-output/*|jadx-output/*|*/apktool-output/*|apktool-output/*|\
    */captures/*|captures/*|*/evidence/*|evidence/*|*/analysis/*|analysis/*|\
    */inputs/*|inputs/*|*/secrets/*|secrets/*)
      echo "BLOCKED: private/raw analysis path staged: $path" >&2
      failed=1
      ;;
  esac
done

echo
echo "Staged summary:"
git diff --cached --stat
echo
git diff --cached --check || failed=1

if command -v gitleaks >/dev/null 2>&1; then
  echo
  echo "Running gitleaks on staged changes..."
  gitleaks protect --staged --redact || failed=1
else
  echo
  echo "NOTE: gitleaks is not installed; no automated secret scan was run."
fi

if ((failed)); then
  echo "Preflight FAILED. Do not commit or publish until every finding is resolved and reviewed." >&2
  exit 1
fi

echo "Preflight checks passed. Manually inspect the full staged diff and obtain owner approval before commit/push."
