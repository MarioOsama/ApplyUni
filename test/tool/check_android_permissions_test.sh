#!/usr/bin/env bash
# Runs tool/check_android_permissions.sh on two small manifests and exits non-zero on a
# mismatch: the clean one must pass, the one with USE_BIOMETRIC must fail and name it.
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
script="$root/tool/check_android_permissions.sh"
fixtures="$root/test/tool/fixtures"
failures=0

fail() { echo "FAIL: $1" >&2; failures=$((failures + 1)); }

out="$("$script" "$fixtures/manifest_ok.xml" 2>&1)"
status=$?
[ "$status" -eq 0 ] || fail "manifest_ok.xml should pass, exit $status: $out"

out="$("$script" "$fixtures/manifest_biometric.xml" 2>&1)"
status=$?
[ "$status" -eq 1 ] || fail "manifest_biometric.xml should exit 1, got $status: $out"
case "$out" in
  *"new permission in the merged manifest: android.permission.USE_BIOMETRIC"*) ;;
  *) fail "manifest_biometric.xml: USE_BIOMETRIC not named in: $out" ;;
esac

# The application id changes the expected dynamic-receiver permission.
out="$("$script" --application-id com.example.other "$fixtures/manifest_ok.xml" 2>&1)"
status=$?
[ "$status" -eq 1 ] || fail "wrong application id should exit 1, got $status: $out"

out="$("$script" "$fixtures/does_not_exist.xml" 2>&1)"
status=$?
[ "$status" -eq 2 ] || fail "a missing manifest should exit 2, got $status"

if [ "$failures" -ne 0 ]; then
  echo "$failures check(s) failed" >&2
  exit 1
fi
echo "check_android_permissions: all checks passed"
