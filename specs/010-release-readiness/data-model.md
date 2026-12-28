# Data model: Release readiness (spec 010)

This spec adds no app data. The "entities" are the release's own records: documents in the spec
folder, files in `fastlane/`, and GitHub secrets. Each has an owner and a check.

## Release audit item (`release-audit.md`, one table row)

| Field | Values / rule |
|---|---|
| `id` | `A-NNN`, stable once assigned |
| `source` | spec number(s) + task or FR (e.g. `008 T059`, `001 FR-015`, `010 FR-016`) |
| `area` | provisional reply · prod capture · iOS line · Android line · review by Maro · hand-off · backend · store · Abeer · pipeline · known limitation |
| `description` | one sentence, no personal data |
| `owner` | Maro · backend · Abeer · iOS tester · Android tester · Claude |
| `platform` | `ios` · `android` · `both` (Maro, 2026-12-18, Apple first). `ios`: only the iPhone and iPad app or Apple's store (App Store Connect, TestFlight, Apple sign-in, Apple signing). `android`: only the Android app or Google Play (keystore, Play Console, 16 KB pages, Android devices). `both`: app code, prod captures, backend, crash reports, policies, listings for both stores, and any row that names both. A row that bundles an iOS half and an Android half is `both` until it is split |
| `status` | `resolved` · `accepted` · `open-blocks` · `open-no-block` |
| `evidence` | link to fixture, commit, CI run, quality line or store screen; required for `resolved` |
| `signoff` | `Maro, YYYY-MM-DD` — required for `accepted`, and for `open-no-block` |
| `limitation` | the plain sentence for "Known limitations in 1.0" when `accepted` (FR-007) |

**Rules**: `accepted` without `signoff` is invalid (FR-002). Submission requires zero `open-blocks`
(FR-002, SC-001) **on the platform being submitted**: the iOS line needs zero `open-blocks` among rows with
`platform` `ios` or `both`, the Android line among `android` or `both` (FR-009, Maro, 2026-12-18). A row
with `platform` `android` can stay open while iOS is signed and submitted. Every `PROVISIONAL` mark in `lib/`, `ios/`, `android/`, `test/fixtures/` maps to an
item whose `description` or `evidence` names its file (checked by `tool/check_provisional_audit.dart`).
Pre-accepted push items (FR-002a) are `accepted` with Maro's clarify date, and move to `resolved` if
a capture arrives.

**State transitions**: `open-blocks` → `resolved` (evidence) or → `accepted` (sign-off);
`open-no-block` → `resolved` or stays (listed); nothing goes back to open without a note.

## Known limitation

A subset of audit items (`status = accepted`, `limitation` set), rendered as the "Known limitations in
1.0" section: one sentence each, readable by support staff.

## Privacy facts sheet (`privacy-facts.md`)

| Field | Rule |
|---|---|
| `data` | one kind of data (name, email, phone, document, push address, crash data, …) |
| `purpose` | why the app needs it |
| `destination` | Abeer's server, its file storage, Firebase, Sentry, phone only |
| `linked` | yes/no (Apple's definition) |
| `retention` | from the backend's answer, or "until deletion" |
| `deletion` | how it is deleted (in app, web request) |
| `store_mapping` | App Store category + Play Data safety type |

Source for Abeer's policy and deletion pages, the App Privacy label and Play's Data safety. All four
must agree (FR-022); a change to one row means re-checking all four.

## Store listing (`fastlane/metadata/…`)

Per store × language (`en-GB`, `ar-SA` for Apple; `en-US`, `ar` for Play). Fields and limits in
[contracts/store-metadata.md](contracts/store-metadata.md). Validation: `tool/check_store_metadata.dart`
(limits, keywords in bytes, required files present, images without alpha and at accepted sizes).
State: `draft` → `approved by Maro (date)` → `uploaded (build/run)`.

## Store answers (`store-answers.md`)

Answers entered by hand: App Privacy label, Data safety, age rating (incl. Shared Location and Dating),
Play target audience, content rating, ads / government / financial / health declarations, encryption,
EU trader status, App access, review notes. Each answer: question, answer, source (facts sheet row or
decision), date entered, by whom.

## Release candidate

| Field | Rule |
|---|---|
| `commit` | the tagged commit; must have a successful `CI` run |
| `version` | `X.Y.Z` from the tag = pubspec version name |
| `build_number` | one per run: `prepare`'s minutes since 2026-12-01 UTC plus run attempt minus one, shared by both platforms; higher than the store's latest |
| `ios_ipa`, `android_aab` | signed (distribution profile / upload key, fingerprint checked) |
| `symbols` | uploaded to Sentry with `release = com.abeereducation.applyuni@X.Y.Z+N`, `dist = N`; kept as a private run artifact 90 days |
| `destinations` | TestFlight + App Store version; Play track + status (`draft` / `completed`) |
| `review` | `true` when the tag ends in `-review` |
| `testflight` | `true` when the tag ends in `-testflight` (Maro, 2026-12-18): iOS only, App Store texts and screenshots, no privacy URL and no App Review information, never submitted; never `true` together with `review` |
| `play` | `true` when the tag ends in `-play` or `-play-review` (Maro, 2026-12-28): Android only, no iOS build and nothing sent to App Store Connect; needs `PLAY_JSON_KEY`; `-play-review` also sets `review` |

## Quality checklist run (`quality-results.md`)

| Field | Rule |
|---|---|
| `line` | id from `quality-checklist.md` (e.g. `Q-AUTH-03`) |
| `platform` | Android / iOS |
| `device` | model or emulator profile; OS version |
| `build` | version + build number |
| `server` | prod / dev (FR-049) |
| `language` | EN / AR |
| `tester`, `date` | who and when |
| `result` | pass · fail (→ audit item) · n/a (why) |
| `note` | described, never a screenshot of personal data |

## Demo accounts

Two prod student accounts (R23): `main` (specimen passport, one attachment, one application, two saved
programmes) and `disposable` (for the deletion walk-through; recreated after each review if used).
Both flagged as test accounts by the backend. Credentials: GitHub secrets + Maro's password manager
only. State: `requested flag` → `flagged` → `seeded` → `checked before each submission`.

## Release secrets (GitHub repo secrets)

`PROD_ENV_JSON`, `ANDROID_KEYSTORE_B64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
`ANDROID_KEY_PASSWORD`, `PLAY_JSON_KEY`, `IOS_DIST_CERT_P12`, `IOS_DIST_CERT_PASSWORD`, `IOS_PROFILE`,
`ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`, `SENTRY_AUTH_TOKEN`, `REVIEW_DEMO_USER`,
`REVIEW_DEMO_PASSWORD`. Repo variables (not secret): `SENTRY_ORG`, `SENTRY_PROJECT`,
`UPLOAD_CERT_SHA256`, `APPLE_TEAM_ID`. Each secret: owner, created, expires (certificate and profile:
one year), how to rotate — in the workflow README (FR-045).
