#!/usr/bin/env bash
# Exercise the same metadata check used before merge and before tagging.
set -euo pipefail

tool=$(cd "$(dirname "$0")" && pwd)/release_metadata.sh
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cd "$scratch"

printf 'version: 1.2.3\n' > pubspec.yaml
printf '## 1.2.3  \n\n- Fixed dates.\n\n## 1.2.2\nOlder notes.\n' > CHANGELOG.md
[[ "$(bash "$tool" main)" == 1.2.3 ]]
[[ "$(bash "$tool" main notes.md)" == 1.2.3 ]]
diff -u <(printf '\n- Fixed dates.\n\n') notes.md
if bash "$tool" dev >/dev/null 2>&1; then
  echo 'A stable version must be rejected on dev.' >&2
  exit 1
fi

for heading in '## 1.2.3' '## Unreleased'; do
  printf '%s\n \n## 1.2.2\nOlder notes.\n' "$heading" > CHANGELOG.md
  if bash "$tool" main >/dev/null 2>&1 || bash "$tool" main notes.md >/dev/null 2>&1; then
    echo 'Both checks must reject missing or empty notes.' >&2
    exit 1
  fi
done

printf 'version: 1.2.3-dev.1\n' > pubspec.yaml
printf '## 1.2.3-dev.1\n\n- Preview.\n' > CHANGELOG.md
[[ "$(bash "$tool" dev)" == 1.2.3-dev.1 ]]
if bash "$tool" main >/dev/null 2>&1; then
  echo 'A prerelease must be rejected on main.' >&2
  exit 1
fi
