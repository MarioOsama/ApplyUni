#!/usr/bin/env bash
# Installs the official Flutter SDK for the runner's OS and CPU, from Google's release
# metadata, and fails unless the archive's SHA-256 matches and the installed SDK reports
# the expected version.
#
# Why this exists (audit A-135): subosito/flutter-action is a composite action that calls
# actions/cache by a floating tag, which breaks the repository rule "Require actions to be
# pinned to a full-length commit SHA". This script needs no third-party action. The cache
# around it is `actions/cache` pinned by SHA in .github/actions/setup-flutter/action.yml.
#
# Usage: install-flutter.sh <version> <channel> <install-dir>
#   version      exact Flutter version, e.g. 3.35.5 (from .fvmrc)
#   channel      stable or beta (a version is only listed in the release metadata with one)
#   install-dir  parent folder; the SDK ends up in <install-dir>/flutter. A folder restored
#                from the cache is reused (it is still verified).
#
# Effects on a GitHub runner: adds the SDK, Dart and pub-cache bin folders to GITHUB_PATH and
# sets FLUTTER_ROOT in GITHUB_ENV. Outside a runner it only installs and verifies.
# Nothing secret is read or printed.

set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "usage: $0 <version> <channel> <install-dir>" >&2
  exit 2
fi

version="$1"
channel="$2"
install_dir="$3"

if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "error: unexpected Flutter version '$version' (want e.g. 3.35.5)" >&2
  exit 2
fi
if [[ "$channel" != "stable" && "$channel" != "beta" ]]; then
  echo "error: unsupported Flutter channel '$channel' (want stable or beta)" >&2
  exit 2
fi

# Which release list and archive: by the runner's OS and CPU.
case "$(uname -s)" in
  Linux) platform=linux ;;
  Darwin) platform=macos ;;
  *)
    echo "error: unsupported OS '$(uname -s)'" >&2
    exit 1
    ;;
esac
case "$(uname -m)" in
  x86_64 | amd64) arch=x64 ;;
  arm64 | aarch64) arch=arm64 ;;
  *)
    echo "error: unsupported CPU '$(uname -m)'" >&2
    exit 1
    ;;
esac
if [[ "$platform" == linux && "$arch" != x64 ]]; then
  echo "error: Flutter publishes no Linux $arch archive" >&2
  exit 1
fi

sdk="$install_dir/flutter"

sha256_of() {
  if command -v sha256sum > /dev/null 2>&1; then
    sha256sum "$1" | cut -d' ' -f1
  else
    shasum -a 256 "$1" | cut -d' ' -f1
  fi
}

# Prints the installed SDK's version and fails when the SDK is missing or reports another one.
# The first run also lets the SDK fetch its Dart engine, so its output goes to the log.
verify_sdk() {
  local reported
  "$sdk/bin/flutter" --version
  reported="$("$sdk/bin/flutter" --version --machine | jq -r '.frameworkVersion')"
  if [[ "$reported" != "$version" ]]; then
    echo "error: the SDK reports Flutter '$reported', expected '$version'" >&2
    return 1
  fi
}

install_sdk() {
  local metadata base entry archive expected work actual
  work="$(mktemp -d)"
  # shellcheck disable=SC2064 # expand now: $work is fixed
  trap "rm -rf '$work'" EXIT

  metadata="$work/releases.json"
  curl -fsSL --proto '=https' --tlsv1.2 --retry 3 --retry-delay 2 \
    -o "$metadata" \
    "https://storage.googleapis.com/flutter_infra_release/releases/releases_${platform}.json"

  base="$(jq -r '.base_url' "$metadata")"
  # Older entries have no dart_sdk_arch: they are x64.
  entry="$(jq -c --arg v "$version" --arg c "$channel" --arg a "$arch" \
    '[.releases[] | select(.version == $v and .channel == $c and ((.dart_sdk_arch // "x64") == $a))] | first // empty' \
    "$metadata")"
  if [[ -z "$entry" ]]; then
    echo "error: no Flutter $version ($channel, $platform $arch) in the release list" >&2
    exit 1
  fi
  archive="$(jq -r '.archive' <<< "$entry")"
  expected="$(jq -r '.sha256' <<< "$entry")"
  if [[ ! "$expected" =~ ^[0-9a-f]{64}$ || "$base" != https://storage.googleapis.com/* ]]; then
    echo "error: the release entry is malformed" >&2
    exit 1
  fi

  echo "Downloading Flutter $version ($channel, $platform $arch)"
  curl -fsSL --proto '=https' --tlsv1.2 --retry 3 --retry-delay 2 \
    -o "$work/sdk-archive" "$base/$archive"

  actual="$(sha256_of "$work/sdk-archive")"
  if [[ "$actual" != "$expected" ]]; then
    echo "error: SHA-256 mismatch for the Flutter archive" >&2
    echo "  expected $expected" >&2
    echo "  actual   $actual" >&2
    exit 1
  fi
  echo "SHA-256 verified"

  mkdir -p "$work/extract"
  case "$archive" in
    *.tar.xz) tar -xJf "$work/sdk-archive" -C "$work/extract" ;;
    *.zip) unzip -q "$work/sdk-archive" -d "$work/extract" ;;
    *)
      echo "error: unknown archive type '$archive'" >&2
      exit 1
      ;;
  esac
  if [[ ! -x "$work/extract/flutter/bin/flutter" ]]; then
    echo "error: the archive has no flutter/bin/flutter" >&2
    exit 1
  fi

  rm -rf "$sdk"
  mkdir -p "$install_dir"
  mv "$work/extract/flutter" "$sdk"
}

# A folder restored from the cache is reused only when it passes the same check.
if [[ -x "$sdk/bin/flutter" ]] && verify_sdk > /dev/null 2>&1; then
  echo "Reusing the cached Flutter SDK"
else
  install_sdk
fi

verify_sdk

if [[ -n "${GITHUB_PATH:-}" ]]; then
  {
    echo "$sdk/bin"
    echo "$sdk/bin/cache/dart-sdk/bin"
    echo "${PUB_CACHE:-$HOME/.pub-cache}/bin"
  } >> "$GITHUB_PATH"
fi
if [[ -n "${GITHUB_ENV:-}" ]]; then
  echo "FLUTTER_ROOT=$sdk" >> "$GITHUB_ENV"
fi
echo "Flutter $version is ready"
