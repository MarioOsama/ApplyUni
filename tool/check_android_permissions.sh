#!/usr/bin/env bash
# Checks the <uses-permission> entries of a merged Android manifest against
# tool/android_permissions_allowed.txt (spec 010, research R9).
#
# Usage:
#   tool/check_android_permissions.sh [--application-id ID] [--allowed FILE] [MANIFEST]
#
# MANIFEST is a merged manifest XML file. Default: the prod release one under build/ (made by
# `flutter build apk|appbundle --flavor prod --release`). Use --application-id
# com.abeereducation.applyuni.dev for the dev flavor.
#
# Exit 0: nothing unexpected. Exit 1: a permission not on the list (each is named). Exit 2: bad
# input. Allowed permissions that are missing from the manifest are reported, not an error.
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
application_id="com.abeereducation.applyuni"
allowed_file="$script_dir/android_permissions_allowed.txt"
manifest="build/app/intermediates/merged_manifests/prodRelease/processProdReleaseManifest/AndroidManifest.xml"

while [ $# -gt 0 ]; do
  case "$1" in
    --application-id) application_id="${2:?--application-id needs a value}"; shift 2 ;;
    --allowed) allowed_file="${2:?--allowed needs a value}"; shift 2 ;;
    -h|--help) sed -n '2,13p' "${BASH_SOURCE[0]}"; exit 0 ;;
    -*) echo "unknown option: $1" >&2; exit 2 ;;
    *) manifest="$1"; shift ;;
  esac
done

if [ ! -f "$manifest" ]; then
  echo "merged manifest not found: $manifest" >&2
  exit 2
fi
if [ ! -f "$allowed_file" ]; then
  echo "allowed list not found: $allowed_file" >&2
  exit 2
fi

# python3 -I: isolated mode, so nothing next to the manifest or the cwd is imported.
found="$(python3 -I - "$manifest" <<'PY'
import sys
import xml.etree.ElementTree as ET

android = "{http://schemas.android.com/apk/res/android}name"
root = ET.parse(sys.argv[1]).getroot()
names = {e.get(android) for e in root.iter("uses-permission") if e.get(android)}
print("\n".join(sorted(names)))
PY
)"

allowed="$(sed -e 's/#.*$//' -e 's/[[:space:]]*$//' -e 's/^[[:space:]]*//' "$allowed_file" \
  | grep -v '^$' \
  | sed "s/\\\${applicationId}/$application_id/g" | sort -u || true)"

unexpected="$(comm -23 <(printf '%s\n' "$found" | grep -v '^$' | sort -u) <(printf '%s\n' "$allowed") || true)"
absent="$(comm -13 <(printf '%s\n' "$found" | grep -v '^$' | sort -u) <(printf '%s\n' "$allowed") || true)"

if [ -n "$absent" ]; then
  while IFS= read -r name; do
    echo "note: allowed permission not in the merged manifest: $name"
  done <<<"$absent"
fi

if [ -n "$unexpected" ]; then
  while IFS= read -r name; do
    echo "new permission in the merged manifest: $name"
  done <<<"$unexpected"
  exit 1
fi

count="$(printf '%s\n' "$found" | grep -c . || true)"
echo "ok: $count permissions, all on the allowed list ($manifest)"
