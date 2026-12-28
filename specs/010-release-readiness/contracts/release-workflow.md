# Contract: the release workflow

`.github/workflows/release.yml` (new) and `.github/workflows/submit-review.yml` (new). `ci.yml` keeps
its triggers and never references a release secret (FR-042).

## Triggers and inputs

| Trigger | Meaning |
|---|---|
| push tag `vX.Y.Z` | build, sign, upload: iOS → TestFlight + App Store listing (metadata, screenshots); Android → Play `internal` track, `status: draft`, + listing |
| push tag `vX.Y.Z-review` | same, then submit both for review (App Store `submit_for_review`, `automatic_release: false`; Play `production`, `completed`). A personal Play account before its closed test ends: the Android half targets the closed-test track instead, or refuses with a message |
| push tag `vX.Y.Z-play` | Android only: the Android half of `vX.Y.Z` (Play `internal` draft + listing). iOS is not built, nothing is sent to App Store Connect. Needs `PLAY_JSON_KEY`; no Apple secret |
| push tag `vX.Y.Z-play-review` | Android only: the Android half of `vX.Y.Z-review` (Play `production`, `completed`, same `PLAY_PRODUCTION_ALLOWED` guard) |
| `workflow_dispatch` `dry_run: true` (any branch) | build, sign (if secrets exist), all checks, **no upload**; artifacts kept (the first Play AAB comes from here, R4) |
| ~~temporary push to branch `010-release-readiness`~~ | removed in T062 before the merge; a branch push is refused by `prepare` |
| `submit-review.yml` `workflow_dispatch` `build_number` | App Store: submit an already uploaded build (`skip_binary_upload`); Play: promote the draft release |

Tag patterns: `v[0-9]+.[0-9]+.[0-9]+`, alone or with `-review`, `-testflight` (iOS only, research R29),
`-play` or `-play-review`; at most one of these suffixes. (The plain and `-review` patterns were tested
with a throwaway tag on a dry run; the `-play` ones have only been simulated locally.)
`concurrency: release`, `cancel-in-progress: false`. `permissions: contents: read,
actions: read` (`actions: read` so `prepare` can find the commit's CI run). `workflow_dispatch` works only
once the file is on `dev` (R26).
All actions pinned by full commit SHA.

## Jobs

1. **prepare** (ubuntu): parse version, review and play flags; **refuse** if
   - the tag's version ≠ `pubspec.yaml` version name;
   - the commit has no successful `CI` workflow run (FR-037); if that run is still in progress,
     `prepare` waits for it (polling, up to 90 min) instead of refusing;
   - any committed config contains `provisional` (xcconfigs, Info.plist, google-services.json,
     GoogleService-Info.plist) — refused for an upload, a warning on a dry run (R25);
   - `tool/check_provisional_audit.dart` or `tool/check_store_metadata.dart` fails (for a play tag,
     `--strict --play-only`: the Play texts and images and the privacy URL, nothing else of the App
     Store);
   - a play tag has no `PLAY_JSON_KEY`.
   Outputs: `version`, `review`, `play` (`true` for both play tags, which also set `build_ios` to
   `false`), `build_base` (the minutes since 2026-12-01 00:00 UTC at prepare time),
   `has_play` (from a step that maps `PLAY_JSON_KEY` to a boolean). The run's one build number is
   `build_base` plus `github.run_attempt` minus one, worked out in each platform job, so both platforms
   share it and a re-run gets a higher one (QS4.8).
2. **android** (ubuntu, JDK 17, needs prepare): write `env/prod.json` from `PROD_ENV_JSON` and assert
   `FLAVOR=prod`, `https` base URL, non-empty `SENTRY_DSN`; decode the keystore; compute the build
   number; `flutter build appbundle --release --flavor prod -t lib/main_prod.dart --obfuscate
   --split-debug-info … --save-obfuscation-map …`; verify the signer SHA-256 = `UPLOAD_CERT_SHA256`;
   16 KB alignment check; merged-manifest permission check; sentry_dart_plugin upload; guard build
   number > Play's latest; `bundle exec fastlane android release` unless `has_play` is false or
   `dry_run`. Keystore file deleted in `always()`.
3. **ios** (`macos-26`, Xcode 26.6 selected, needs prepare, `timeout-minutes: 90`): write env; import
   certificate and profile into a temporary keychain; **pre-flight**: certificate and profile expire in
   more than 14 days, profile has `aps-environment` and `com.apple.developer.applesignin`; compute
   the build number (the same one as Android: `prepare`'s minutes plus run attempt minus one);
   `flutter build ipa … --export-options-plist=ios/ExportOptions.plist`; privacy
   report check where available; sentry_dart_plugin upload (Dart symbols, map, dSYMs); guard build
   number > TestFlight's latest; write `review_information/demo_*.txt` from secrets;
   `bundle exec fastlane ios release` unless `dry_run`. Keychain and demo files deleted in `always()`.
4. **report** (ubuntu, `if: always()`): job summary: version, one build number for the run (both
   numbers, with a warning, if a re-run of one platform made them differ), then per platform
   destination, status, or the reason it was skipped ("Play skipped: no account yet", FR-043).

Android and iOS are independent: one failing doesn't stop the other. A play tag skips the **ios** job
and every step in it; **report** says so.

## Refusals (exit with a named reason, nothing uploaded)

| Condition | Message names |
|---|---|
| tag ≠ pubspec version | both versions |
| no green CI run on the commit | the commit |
| `provisional` in a config | the file |
| unlisted PROVISIONAL mark | the file and line |
| listing field over its limit | store, language, field, length |
| play tag without `PLAY_JSON_KEY` | the secret's name |
| empty DSN / non-prod env | the key |
| debug-signed AAB | the fingerprint seen |
| certificate/profile expiring or missing an entitlement | the item and its expiry date |
| build number not higher than the store's | both numbers |
| new permission in the merged manifest | the permission |

## Secrets and variables

As in [data-model.md](../data-model.md#release-secrets-github-repo-secrets). Never echoed; derived
values masked; only the steps that need a secret get it in `env:`.

## Outputs

TestFlight build (processing), App Store version 1.0 metadata and screenshots updated; Play release
(draft or submitted); Sentry release with symbols; run artifacts: symbols, merged manifest, (dry run)
the signed AAB and IPA.
