#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <APK-or-XAPK-path>" >&2
  exit 2
}

[[ $# -eq 1 ]] || usage
input=$1
[[ -f "$input" ]] || { echo "Input file not found: $input" >&2; exit 1; }

echo "Input: $input"
echo "SHA-256:"
sha256sum -- "$input"
echo "File type:"
file -- "$input"

if command -v unzip >/dev/null 2>&1 && unzip -tq "$input" >/dev/null 2>&1; then
  echo "Archive members:"
  unzip -Z1 "$input"
  if unzip -Z1 "$input" | grep -Fxq 'manifest.json'; then
    echo "XAPK metadata (selected fields):"
    unzip -p "$input" manifest.json | python3 -c '
import json, sys
data = json.load(sys.stdin)
for key in ("package_name", "name", "version_name", "version_code", "min_sdk_version", "target_sdk_version"):
    print("{}: {}".format(key, data.get(key, "unknown")))
print("split_apks:")
for split in data.get("split_apks", []):
    print("  {}: {}".format(split.get("id", "unknown"), split.get("file", "unknown")))
'
  fi
else
  echo "No readable ZIP archive listing available; no files were extracted."
fi

echo "This report is read-only; it does not extract, install, or execute the input."
