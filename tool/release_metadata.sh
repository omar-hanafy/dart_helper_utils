#!/usr/bin/env bash
# Validate the release lane and its changelog entry, then print the version.
# Pass a second argument to write the entry used for the GitHub Release.
set -euo pipefail

lane=${1:?Pass main or dev}
version=$(awk '/^version:/ {print $2; exit}' pubspec.yaml | tr -d "\"'")
case "$lane" in
  main) pattern='^[0-9]+\.[0-9]+\.[0-9]+(\+[0-9A-Za-z.-]+)?$' ;;
  dev)  pattern='^[0-9]+\.[0-9]+\.[0-9]+-[0-9A-Za-z.-]+(\+[0-9A-Za-z.-]+)?$' ;;
  *)    echo "Unknown release branch: $lane" >&2; exit 1 ;;
esac
if [[ ! "$version" =~ $pattern ]]; then
  echo "Version '$version' is invalid for the $lane release branch." >&2
  exit 1
fi

if ! awk -v heading="## $version" '
  /^## / {
    if (in_entry) exit
    sub(/[[:space:]]+$/, "")
    in_entry = ($0 == heading)
    next
  }
  in_entry {
    print
    if ($0 ~ /[^[:space:]]/) has_notes = 1
  }
  END { if (!has_notes) exit 1 }
' CHANGELOG.md > "${2:-/dev/null}"; then
  echo "Missing changelog notes for $version." >&2
  exit 1
fi
printf '%s\n' "$version"
