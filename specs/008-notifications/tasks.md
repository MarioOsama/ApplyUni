---

description: "Task list for spec 008: notifications (in-app list + push)"
---

# Tasks: Notifications (in-app list + push)

**Input**: Design documents from `specs/008-notifications/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md),
[data-model.md](data-model.md), [contracts/notifications-api.md](contracts/notifications-api.md),
[contracts/push-and-routing.md](contracts/push-and-routing.md), [quickstart.md](quickstart.md),
[api-samples-2026-12-03.json](api-samples-2026-12-03.json), [backend-note.md](backend-note.md)

**Tests**: required (CLAUDE.md §10). Each task names its source file **and** its test file; the
test is part of the task.

**Organization**: by user story. The P1 stories come first: US1 (see my notifications), US2 (mark
read), US3 (badge). US8 (push address, P2) comes next because US7, US5 and US6 can't work without
it. Then US7 (pushes follow my account), US5 (receive), US6 (tap), and last US4 (asked at the right
moment, P2). Each story ends with a checkpoint.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel with the other [P] tasks of its phase (different file, no
  dependency on an unfinished task).
- **[Story]**: the user story (US1–US8, as numbered in spec.md).
- Paths are relative to the repo root; `features/notifications/` means
  `lib/features/notifications/`. Tests mirror `lib/` under `test/`.
- References: `R<n>` → research.md, `DM §<n>` → data-model.md, `API` → contracts/notifications-api.md,
  `PR §<n>` → contracts/push-and-routing.md, `QS <n>` → quickstart.md's device check n.

## Rules every task must meet (definition of a finished task)

A task is checked off only when all of these hold. They are not repeated per task.

1. `fvm flutter analyze --fatal-infos --fatal-warnings` is clean (`very_good_analysis`, doc
   comments on public members, comments that explain *why*).
2. `fvm dart format --output=none --set-exit-if-changed lib test tool` passes.
3. `fvm dart run tool/check_design_tokens.dart` reports `0 violations`.
4. `fvm flutter test --exclude-tags golden` is green on the whole suite.
5. Structure and imports:
   - One public widget per file, ~300 lines max.
   - Domain files import no Flutter, `dio`, `json_*`, Firebase or `data/`.
   - Repositories never throw.
   - **No feature imports another feature's `data/` or `presentation/`**: `notifications` may
     import `features/auth/domain/` (to implement `PushAddressSource`); `auth` imports nothing from
     `notifications`; `catalogue` imports nothing from `notifications`. Only `app/` composes them.
   - **Firebase and `flutter_local_notifications` are imported only by**
     `features/notifications/data/datasources/firebase_push_messaging_data_source.dart` and
     `app/bootstrap.dart`. Tests never load either plugin.
6. Layout and text: RTL-safe; all app text from `context.l10n`; notification titles and texts shown
   as sent in their own direction (`core/utils/bidi.dart`); Western digits; dates via `intl`.
7. **No personal data in logs, `toString`, locations or Sentry** (FR-033, R18): the push address,
   notification titles, texts and payloads are never logged; entities and states that hold them
   override `toString`.
8. Generated files (`*.g.dart`, `*.freezed.dart`, `lib/l10n/app_localizations*.dart`) are
   regenerated and left in the working tree.
9. **No request to a real server and no real push** from tests or tools: use
   `test/helpers/fake_http_client_adapter.dart`, the fixtures, and the fake push data source
   (T020). Real requests happen only in T059 and T060 (captures) and T063 (device checks), each
   after Maro approves; test pushes only to the dev Firebase project (R21).
10. **PROVISIONAL code and fixtures carry `PROVISIONAL (spec 008 R<n>)`** in a comment or a
    `_provisional` key, so `grep -rn PROVISIONAL lib test` lists every release blocker.
11. No package beyond the three Maro approved (plan, Complexity Tracking). Nothing committed unless
    Maro asks.

## Page test standard (PTS)

005's PTS applies to every page, sheet and banner test here: `en` and `ar` at 360 × 640 and text
scale 1.3; long texts (a 400-character English body, a 400-character Arabic body, an English title
inside the Arabic app and the reverse); every state the frames draw; semantics labels on icons and
the badge; every target ≥ `AppSizes.minTapTarget`; bloc tests with `bloc_test` and `mocktail` mocks
of the use cases.

---

## Phase 1: Setup (packages, native setup, strings, fixtures)

**Purpose**: check in the approved packages, the per-flavor Firebase setup, every 008 string and
every 2026-12-03 capture. Nothing uses them yet.

- [X] T001 Add the three approved packages to `pubspec.yaml` with `fvm flutter pub add`
  (Maro, 2026-12-03; R5): `firebase_core: ^5.1.0`, `firebase_messaging: ^17.0.1`,
  `flutter_local_notifications: ^20.1.0`, and commit `pubspec.lock`.
  - If resolution needs a newer Dart/Flutter (a transitive package), **stop and ask Maro**; don't
    change the constraints.
  - Record the resolved versions in plan.md's Technical Context ("Resolved on …").
  - Check: `fvm flutter pub get`, `fvm flutter analyze`.
  *Notes (implement)*: resolved versions firebase_core 5.1.0, firebase_messaging 17.0.1, flutter_local_notifications 20.1.0 (plus 8 transitives: _flutterfire_internals, firebase_*_platform_interface/web, flutter_local_notifications_linux/platform_interface/windows; and timezone 0.10.1); `pub get` clean, `flutter analyze --fatal-infos --fatal-warnings` clean.

- [X] T002 [P] Android build setup (R5, R6, PR §7):
  - `android/settings.gradle.kts`: the Google services plugin (`com.google.gms.google-services`,
    latest version compatible with the current AGP) in `plugins { … apply false }`;
    `android/app/build.gradle.kts`: apply it; enable core-library desugaring
    (`compileOptions { isCoreLibraryDesugaringEnabled = true }` and
    `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:<latest 2.x>")`).
  - Copy `~/Projects/apply_uni/firebase-config/dev/google-services.json` to
    `android/app/src/dev/google-services.json` and the prod one to `android/app/src/prod/`.
    Check each file's `package_name` (`com.abeereducation.applyuni.dev` / `com.abeereducation.applyuni`).
  - Check: `fvm flutter build apk --flavor dev -t lib/main_dev.dart --debug
    --dart-define-from-file=env/dev.json` builds (slow Gradle downloads: use the mirror in memory
    `slow-gradle-downloads`).

  *Notes (implement)*: Google services plugin 4.4.4 (`apply false` in settings, applied in app); core-library desugaring on with `desugar_jdk_libs` 2.1.5; `android/app/src/{dev,prod}/google-services.json` (dev → `abeer-applyuni-dev` / `com.abeereducation.applyuni.dev`, prod → `abeer-applyuni` / `com.abeereducation.applyuni`). Lead check (2026-12-03): `flutter build apk --debug` for both flavors (x64) passes; each APK's `project_id` is its own project; the dev manifest carries T004's channel id, `ic_notification` and `notification_accent`. The agent's first builds ran out of memory beside the test run; the lead reran them alone.
- [X] T003 [P] iOS setup (R6, R17; Maro approved 2026-12-03; can't be built on Linux):
  - `ios/config/dev/GoogleService-Info.plist`, `ios/config/prod/GoogleService-Info.plist` from
    `~/Projects/apply_uni/firebase-config/` (check `BUNDLE_ID` in each).
  - A Run Script build phase on Runner ("Copy GoogleService-Info.plist") before "Copy Bundle
    Resources" that copies `ios/config/dev/…` for `*-dev` configurations and `ios/config/prod/…`
    for `*-prod` into `${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/`, and `exit 1` when the file is
    missing; edit `ios/Runner.xcodeproj/project.pbxproj` by hand, keeping its format.
  - `ios/Runner/RunnerDebug.entitlements` (`aps-environment` = `development`) and
    `ios/Runner/RunnerRelease.entitlements` (`production`); `CODE_SIGN_ENTITLEMENTS` set per
    configuration (Debug-* → Debug, Release-*/Profile → Release).
  - `ios/Runner/Info.plist`: `UIBackgroundModes` = [`remote-notification`].
  - Do **not** set `UNUserNotificationCenter.current().delegate` in `AppDelegate.swift`:
    `firebase_messaging` handles taps; `flutter_local_notifications` is used only to clear
    delivered notifications (R16).
  - Check: `python3 -I -c "import plistlib; …"` parses the two entitlements and Info.plist; the
    pbxproj diff touches only the new phase, files and settings. The iOS build is part of T064.
  *Notes (implement)*: added `ios/config/{dev,prod}/GoogleService-Info.plist` (BUNDLE_ID checked: `com.abeereducation.applyuni.dev` / `com.abeereducation.applyuni`); a `/bin/bash` Run Script phase "Copy GoogleService-Info.plist" (id `0D640B6B0B097D47BD41CE49`, `alwaysOutOfDate = 1`) between Frameworks and Resources in Runner's `buildPhases` (`*-dev` → dev, `*-prod` → prod, else `exit 1`; `exit 1` too when the source is missing; tested with bash against a fake build dir); `ios/Runner/RunnerDebug.entitlements` (`development`) and `RunnerRelease.entitlements` (`production`), referenced in the Runner group only (ids `4716C7C5247FCBA219E5D4CC`, `DF99BEB2BD0374828099266C`; in no build phase); `CODE_SIGN_ENTITLEMENTS` on Runner's Debug-dev/Debug-prod (Debug file) and Release-dev/Profile-dev/Release-prod/Profile-prod (Release file); the legacy plain Debug/Release/Profile Runner configs were left untouched (the phase fails them by design); `UIBackgroundModes` = `remote-notification` in `Info.plist`; `AppDelegate.swift` untouched. Checked with plistlib, a quote-aware brace/paren balance, a duplicate/undefined-id scan. iOS build not run: no Xcode on Linux — part of T064. Lead review: keeping the plain configs failing is deliberate — they have no Firebase config, every documented command and CI pass `--flavor`, so a flavorless iOS build stops at this phase with a clear message instead of crashing at Firebase start.

- [X] T004 [P] Android notification look (R16, PR §7):
  - `android/app/src/main/res/drawable/ic_notification.xml`: a white single-colour vector drawn
    from `docs/design/notifications/assets/applyuni-mark.png` (silhouette only; 24 dp).
  - `android/app/src/main/res/values/colors.xml`: `notification_accent` = the Raspberry token's
    value (`lib/core/theme/app_colors.dart`), with a comment naming the token.
  - `android/app/src/main/AndroidManifest.xml` (inside `<application>`): meta-data
    `com.google.firebase.messaging.default_notification_channel_id` = `notifications`,
    `…default_notification_icon` = `@drawable/ic_notification`,
    `…default_notification_color` = `@color/notification_accent`.
  - Check: the T002 build; QS 10 shows the icon.

  *Notes (implement)*: drew `ic_notification.xml` by hand (24 dp, viewport 24, white `#FFFFFFFF`, one path): the curved quill of the mark, upper blade split from the main blade by a slit, serrated green barbs on the inner edge and a pointed tip; no gradient. Added `notification_accent` (#DF416A) to colors.xml and the three FCM meta-data entries to the manifest; all three XML files parse. Gradle build check pending the lead's run.
- [X] T005 [P] Add every 008 string to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, then
  `fvm flutter gen-l10n`.
  - Copy source: `docs/design/notifications/Notifications Screens.dc.html` with its EN/AR PNGs
    (N.2–N.13); "Sign in" wording; Western digits.
  - Key groups (`notifications*`): the title; group labels "New" / "Earlier"; times (R4:
    `notificationsTimeNow`, `notificationsTimeMinutes {count}`, `notificationsTimeHours {count}`);
    N.4 empty title and body; N.10 none; N.11 / N.12 copy and "Try again"; N.13 "Couldn't mark it as
    read. Try again." + "Retry", and the offline variant; N.7 title, body, "Turn on"; N.6 title,
    body, the three bullets, "Turn on notifications", "Not now"; N.8 semantics ("New notification:
    {title}"); the badge label `notificationsUnreadLabel {count}` ("{count} unread notifications",
    ICU plural) and "Notifications" for the bell with none; the row's "Unread" (exists in
    `AppNotificationRow`? reuse); the Android channel name "Notifications" / "الإشعارات".
  - Dev-only strings stay English and outside the ARB (as 007's dev tools).
  - **No-frame copy** (offline variant of N.13, badge label, channel name, N.8 semantics, the time
    abbreviations in Arabic) goes into a new `specs/008-notifications/strings-for-review.md` (key,
    EN, AR, where it shows), for Maro's review (T062).
  *Notes (implement)*: 25 new `notifications…` keys in both ARBs (EN has `@key` descriptions) and `fvm flutter gen-l10n` run; reused, no new string: `notificationsLabel` (title and bell with none), `notificationsUnreadCount` (badge plural; already existed, so no new `notificationsUnreadLabel {count}`, that name is the dot's label), `notificationUnreadLabel` (row "Unread"), `catalogueErrorTitle`, `catalogueTryAgain`, `catalogueBackToExplore`, `offlineBanner` (frame N.12's "You’re offline." differs slightly; flagged in the review file); own key instead of `actionRetry`: `notificationsMarkReadRetry` (AR frame is "إعادة", `actionRetry` is longer); no-frame or changed: `notificationsMarkReadOffline`, `notificationsChannelName`, `notificationsBannerLabel`, `notificationsTimeNow/Minutes/Hours` (AR frames say "منذ ساعة"; R4's short form used), all in `strings-for-review.md`. `arb_parity_test` and `test/l10n/` green, analyze clean.
  - Test: `test/l10n/arb_parity_test.dart` stays green.

- [X] T006 [P] Check in the notifications fixtures (API §3) under `test/fixtures/api/notifications/`,
  in `test/fixtures/api/core/`'s shape `{status, headers, body}`, from
  `~/Projects/apply_uni/api-captures/2026-12-03/dev-notif/raw/`:
  - captured: `list_empty_200.json`, `list_no_token_401.json`, `list_prod_no_token_401.json`,
    `read_not_found_400.json`, `read_no_token_401.json`;
  - **PROVISIONAL** (hand-made, `"_provisional": "spec 008 R2 — replace with a capture"`):
    `list_provisional_200.json` (6 items: 2 unread, 3 read, ids 101–106; a 400-character English
    body; a 400-character Arabic body; one item with no `createdDate`; one with an offset
    `+02:00`, one without; one item with no `id` and one with blank title and body, both to be
    skipped) and `read_provisional_200.json` (`{success:true, message:"", data:null}`, R3);
  - `README.md`: capture date, throwaway #31 (masked), redactions, file → capture → case table,
    the PROVISIONAL note.
  - Auth: `test/fixtures/api/auth/login_device_token_200.json` (user fields masked as in
    `login_success_200.json`) and `logout_device_token_body_302.json` (`location` host
    `https://dev.example`); rows in `test/fixtures/api/auth/README.md`.
  - Push: `test/fixtures/push/push_provisional.json` (R11: `{"notification": {"title": …, "body":
    …}, "data": {"notificationId": "102"}}` plus a second case with no `data`) and its README.
  - Test: `test/features/notifications/notifications_fixtures_test.dart` loads each file with
    `test/helpers/fixture.dart`; `test/features/auth/data/models/response_models_test.dart` gains
    the two auth fixtures.
  *Notes (implement)*: done 2026-12-03. Five captured files under `test/fixtures/api/notifications/` plus the two PROVISIONAL ones (`list_provisional_200`: 7 items, ids 101-105 valid and 106 plus an item with no `id` to be skipped; `read_provisional_200`); README with the file → capture → case table and the PROVISIONAL note (replaced by T059). Auth: `login_device_token_200` (token, expiration and user identical to `login_success_200`'s fakes) and `logout_device_token_body_302` (`https://dev.example`), with rows in the auth README. Push: `test/fixtures/push/push_provisional.json` (three cases: `with_id`, `no_data`, `bad_id`) and README (PROVISIONAL, T060). Tests: `notifications_fixtures_test.dart` (12 tests) and a `login_device_token_200` group in `response_models_test.dart`; analyze, format and both test files green.

---

## Phase 2: Foundational (core, domain, data, store, DI)

**Purpose**: everything every story reads. Blocks all stories.

### Core

- [X] T007 [P] `lib/core/network/api_endpoints.dart`: `notificationsList =
  '/api/Notifications/GetNotifications'`, `notificationsRead =
  '/api/Notifications/ReadNotification'` (API §1). Test: `test/core/network/api_endpoints_test.dart`.

  *Notes (implement)*: Already in place from an earlier commit: both constants exist in `api_endpoints.dart` and `test/core/network/api_endpoints_test.dart` already pins their paths. Nothing to change; the test passes.

- [X] T008 [P] Logging (R8, API §4) in `lib/core/network/interceptors/logging_interceptor.dart`:
  - a request whose `options.extra['logBody'] == false` logs its body as `<hidden>`;
  - a response whose `extra['logResponse'] == 'count'` logs `<n items>` for a list `data` and
    nothing but the status otherwise;
  - constants for both keys in `lib/core/network/request_extras.dart` (doc comments).
  - Tests in `test/core/network/interceptors/logging_interceptor_test.dart`: the hidden body; the
    count summary; `{"deviceToken": "abc"}` in a login body is redacted by key (pins R8).

  *Notes (implement)*: `lib/core/network/request_extras.dart` (`RequestExtras.logBody`, `logResponse`, `logResponseCount`); `LoggingInterceptor` prints `body: <hidden>` for `logBody == false`, and for `logResponse == 'count'` prints `body: <n items>` (a bare list, or the envelope's `data` list) or only the status line. Differs from the task text: the tests went into the existing `test/core/network/logging_interceptor_test.dart` (there is no `interceptors/` test folder), in a new group "spec 008 summaries (R8)", with a plain Dio + the fake adapter. 7 new tests (hidden body, unflagged body still logged, count for envelope and bare list, status only for a non-list, unflagged reply still logged, `deviceToken` redacted by key).

- [X] T009 [P] Preferences (DM §6): `lib/core/storage/preferences_service.dart` and
  `preferences_service_impl.dart` gain `isNotificationsPrePromptShown` / `markNotificationsPrePromptShown`,
  `isNotificationsAskedBefore` / `markNotificationsAskedBefore`, `isPushAddressInUse` /
  `setPushAddressInUse({required bool value})`, with keys `notifications.prePromptShown`,
  `notifications.askedBefore`, `notifications.addressInUse`. They are not cleared at sign-out
  (per install; the address flag has its own rule, R7). Test:
  `test/core/storage/preferences_service_impl_test.dart`.

  *Notes (implement)*: Three flags added to `PreferencesService` and `PreferencesServiceImpl` with public key constants (`notificationsPrePromptShownKey`, `notificationsAskedBeforeKey`, `pushAddressInUseKey`); wrong-typed values read as `false`; writes throw `CacheException` like the others. Nothing clears them (no change to `UserDataCleaner`). 5 new tests in `preferences_service_impl_test.dart`.

- [X] T010 [P] Notification settings (R15, PR §6):
  - `android/app/src/main/kotlin/com/abeereducation/applyuni/MainActivity.kt`: a second channel
    `applyuni/notifications` with `canAskAgain` (`shouldShowRequestPermissionRationale(
    Manifest.permission.POST_NOTIFICATIONS)` on API 33+, `false` below) and `openSettings`
    (`Settings.ACTION_APP_NOTIFICATION_SETTINGS` with `EXTRA_APP_PACKAGE`; falls back to
    `ACTION_APPLICATION_DETAILS_SETTINGS`).
  - `lib/core/utils/app_settings_opener.dart`: `Future<bool> canAskNotificationsAgain()` (Android:
    the channel; iOS: `false`, the decision uses the permission status) and
    `Future<void> openNotificationSettings()` (Android: the channel; iOS: `app-settings:`). Never
    throws; failures logged by type.
  - Test: `test/core/utils/app_settings_opener_test.dart` with a mocked `MethodChannel` and
    `debugDefaultTargetPlatformOverride`.

  *Notes (implement)*: `MainActivity.kt`: second `MethodChannel` `applyuni/notifications` with `canAskAgain` (API 33+ `shouldShowRequestPermissionRationale(POST_NOTIFICATIONS)`, `false` below) and `openSettings` (`ACTION_APP_NOTIFICATION_SETTINGS` + `EXTRA_APP_PACKAGE`, falls back to `ACTION_APPLICATION_DETAILS_SETTINGS`, replies an error only if both fail). Not built (the lead builds Android). `AppSettingsOpener` got an optional `channel` constructor argument (still `const`), `canAskNotificationsAgain()` and `openNotificationSettings()`; failures are logged by exception type only. The test fake in `test/features/documents/upload_flow_test.dart` (`implements AppSettingsOpener`) got the two new members so it compiles. 10 new tests in `app_settings_opener_test.dart`. Note: the channel is named `applyuni/notifications` as the task says, while 007's is `apply_uni/screen_privacy`; push-and-routing.md §6 lists the methods as `notifications.canAskAgain` / `notifications.openSettings`, the code uses the task's `canAskAgain` / `openSettings`.

- [X] T011 [P] `lib/core/widgets/app_notification_row.dart`: `highlighted` (bool, default false):
  a 2 pt Raspberry ring inside the row's bounds (N.3), from tokens. Screen readers still read title,
  time, body, "Unread". Test: `test/core/widgets/app_notification_row_test.dart` + a golden
  (`highlighted`, EN/AR); add the state to the component gallery
  (`lib/app/dev/gallery/sections/notifications_section.dart`).
  *Notes (implement)*: `highlighted` draws the ring as a foreground `DecoratedBox` border (`context.appColors.primary`, width new token `AppStrokes.highlightRing` = 2.w), so it sits inside the row and adds no height; the semantics are untouched. Tests added to `app_notification_row_test.dart` (ring colour/width, inside the bounds, no height change, taps, no `onTap`, same announcement; en/ar, six layouts) and `goldens/app_notification_row_golden_test.dart` (EN/AR baselines in `goldens/goldens/notification_row_highlighted_*.png`, Linux). Gallery: two highlighted specimens.

- [X] T012 [P] New `lib/core/widgets/app_push_banner.dart` (`AppPushBanner`, N.8; PR §4): the app
  mark, title (1 line), body (2 lines, ellipsis), card surface and shadow from tokens, full-width
  tap target, swipe up to dismiss (`onDismissed`), `onTap`; semantics "New notification: {title}"
  passed in by the caller. Export it from `lib/core/widgets/widgets.dart`. Tests:
  `test/core/widgets/app_push_banner_test.dart` (PTS, tap, swipe) + golden; gallery entry in
  `lib/app/dev/gallery/sections/notifications_section.dart`.

  *Notes (implement)*: `AppPushBanner` uses `Dismissible(direction: up, resizeDuration: null)` around an `InteractiveSurface` (full-width tap, 48 floor); the host must remove it when `onDismissed` fires. Title and body are `ContentText` (own direction, 1 and 2 lines, ellipsis); the title is excluded from semantics so the label plus the body read once. The frame's "now" time is not drawn (the task lists no time). New tokens, because none fit: `AppColors.pushBannerSurface` (white 96%), `AppShadows.pushBanner` (0 10 30, ink 22%; a new elevation exception, for Maro's review), `AppRadii.pushBanner` (22), `AppSizes.pushBannerMark` (38). Exported from `widgets.dart`. Tests: `app_push_banner_test.dart` (PTS layouts, 400-character bodies, cross-script titles, tap, swipe up/sideways/down, semantics) and `goldens/app_push_banner_golden_test.dart` (EN/AR). Gallery: two specimens wrapped in `IgnorePointer` (a swipe would dismiss them and eat the list's scroll drag).

- [X] T013 [P] `lib/core/widgets/src/app_bar_large.dart` (and `AppAppBar` if it forwards the
  count): `maxCount` (int, default 99: the cap Maro set on 2026-10-26); above it the badge prints
  `"{maxCount}+"`. Test: extend `test/core/widgets/app_app_bar_test.dart` (9 → "9", 12 with
  `maxCount: 9` → "9+", default 120 → "99+"; the label keeps the real count).
  *Notes (implement)*: `AppBarLarge.maxShownCount` became `defaultMaxCount` (99) with an instance `maxCount`; `AppAppBar.large` forwards `maxCount` (other constructors keep the default). Tests added to `app_app_bar_test.dart` (maxCount 9: 9 → "9", 12 and 120 → "9+", label keeps the real count; default: 120 → "99+").


### Notifications domain

- [X] T014 Entities in `lib/features/notifications/domain/entities/` (DM §1, §4, §5):
  - `app_notification.dart`: `AppNotification {int id; String title; String body; DateTime? sentAt;
    bool isRead}` — "`id` required, positive; the key for mark-read and highlight"; "`title`/`body`
    may be empty"; "`sentAt` null → no time, sorts last"; "`isRead` unknown → `false`"; Equatable;
    `toString()` prints id and isRead only; plus `copyWith(isRead:)`.
  - `notification_order.dart`: `List<AppNotification> unreadFirst(List<AppNotification>)` —
    "unread group then read group; inside each, `sentAt` descending (nulls last), then `id`
    descending".
  - `push_message.dart`: `PushMessage {int? notificationId; String? title; String? body}`;
    `toString()` prints `hasId` only.
  - `push_tap_intent.dart`: `PushTapIntent {int? notificationId}`.
  - `notification_permission.dart`: enum `granted, notDetermined, deniedCanAsk, deniedSettingsOnly`.
  - Tests: `test/features/notifications/domain/entities/*_test.dart` (ordering cases, toString has
    no title/body).
  *Notes (implement)*: `AppNotification` (const constructor asserts `id > 0`; `copyWith(isRead:)`; `toString` prints id and read flag), `unreadFirst` (returns a new list; unread then read, `sentAt` descending with nulls last, then `id` descending), `PushMessage` (adds a `hasId` getter; `toString` prints it only), `PushTapIntent`, `NotificationPermission` (the four values as listed; DM §5's `notRequired` is not a case, as the task says Android < 13 reports `granted`). Tests: `notification_entities_test.dart` and `notification_order_test.dart` (22 cases, green); `toString` tests check the title and text never appear.

- [X] T015 [P] Times (R4) in `lib/features/notifications/domain/notification_age.dart`:
  `NotificationAge ageOf(DateTime sentAt, DateTime now)` → `now` (< 1 min or future) /
  `minutes(n)` (< 60) / `hours(n)` (< 24 h) / `date(sentAt, withYear: sentAt.year != now.year)`.
  Pure Dart. Test: `test/features/notifications/domain/notification_age_test.dart` (30 s, 59 s,
  5 min, 59 min, 3 h, 23 h 59, 24 h, 30 h, 3 weeks, last year, future).
  *Notes (implement)*: Sealed `NotificationAge` with `AgeNow`, `AgeMinutes(minutes)`, `AgeHours(hours)` and `AgeDate(date, {withYear})` (Equatable, pure Dart); `ageOf` uses the elapsed duration (< 1 min or negative → `AgeNow`; the year flag compares calendar years, so a day ago across New Year gets the year). Test `notification_age_test.dart`: 15 cases incl. every one in the task, green.

- [X] T016 Contracts:
  - `lib/features/notifications/domain/repositories/notifications_repository.dart`:
    `Future<Either<Failure, List<AppNotification>>> load()`,
    `Future<Either<Failure, Unit>> markRead(int id)`.
  - `lib/features/notifications/domain/repositories/push_repository.dart`: permission
    (`status()`, `request()`), `Stream<PushMessage> foregroundMessages`,
    `Stream<PushTapIntent> taps`, `Future<PushTapIntent?> launchTap()`, `clearDelivered()`,
    `ensureChannel(String name)`, `prefetchAddress()`, `cancelPendingAddress()` (R7 retries),
    `bool get hasPendingCancel`.
  - `lib/features/auth/domain/repositories/push_address_source.dart` (PR §5):
    `Future<String?> addressForSignIn({required Duration timeout})`,
    `Future<void> markAddressInUse()`, `String? currentAddress()`, and
    `Future<void> releaseAddress()` (start the cancel; never throws). Doc comments cite R7.
  - No tests (interfaces); compile check via analyze.
  *Notes (implement)*: Interfaces only: `NotificationsRepository` and `PushRepository` in notifications' domain, `PushAddressSource` in `lib/features/auth/domain/repositories/push_address_source.dart` (no other auth file touched). `PushRepository.hasPendingCancel` is a getter. `launchTap()` is documented as returning the tap once; that is a contract note for T021 to confirm. `flutter analyze --fatal-infos --fatal-warnings` on the new paths is clean.

### Notifications data

- [X] T017 `lib/features/notifications/data/models/notification_model.dart` — **PROVISIONAL
  (spec 008 R2)**: parses one list item from `id`, `title`, `body`, `isRead`, `createdDate` with
  R2's rules ("an item that isn't an object, or has no integer `id`, is skipped"; "missing or blank
  title or text is an empty string; an item with neither is skipped"; "a missing or unreadable read
  flag counts as unread"; "a missing or unreadable time leaves `sentAt` null"); times per R4 (offset
  → `toLocal()`; no offset → the wall-clock time as written, as 007 reads `createdDate`). A
  `parseList(Object? data)` returns the kept items and the number skipped. Test:
  `test/features/notifications/data/models/notification_model_test.dart` against
  `list_provisional_200.json` and `list_empty_200.json`.
  *Notes (implement)*: Hand-written parser, no codegen: R2 says a bad item is skipped and a wrong type counts as missing, and generated `fromJson` throws on the first wrong type. `NotificationModel.tryParse(item)` (null = skip) and `parseList(data)` → `NotificationListModel {items, skipped}` with `toEntities()`; `data` that is not a list throws `FormatException` (→ `ParseException`, so an error with Retry rather than a false empty). `id` must be a positive `int` (matches the entity's assert); title/body not text or blank → `''`; `isRead` not a bool → unread. Time: `writtenDay` check first (Dart's `DateTime.parse` rolls month 13 over), then `DateTime.tryParse`: UTC result (offset or `Z`) → `toLocal()`, no offset → wall-clock as written (R4, PROVISIONAL). `toString` has no content. Test: 23 cases against `list_provisional_200` and `list_empty_200`.

- [X] T018 `lib/features/notifications/data/datasources/notifications_remote_data_source.dart`:
  `list()` (`GET notificationsList`, `extra['logResponse'] = 'count'`) and `markRead(int id)`
  (`POST notificationsRead` with `queryParameters: {'id': id}`, no body; 2xx with `success:true` or
  an empty body = done — **PROVISIONAL (R3)**). Test:
  `test/features/notifications/data/datasources/notifications_remote_data_source_test.dart` with
  the fake adapter and every fixture (401 → `UnauthorizedException`, 400 → `ServerException(400)`).
  *Notes (implement)*: `ApiClient.get` and `post` gained an optional `extra` map (passed to dio's `Options.extra`; `DioApiClient` forwards it): the data source had no way to set `RequestExtras`, and T039 (`logBody`) needs it too. `list()` sets `logResponse: count`. `markRead(id)` posts `?id=` with no body, `unwrap: false`, because the shared parser throws on an empty 2xx body: an empty body or `{success: true}` is done, any other 2xx (including `success:false` or a non-envelope) throws `ServerException(200)` so the row rolls back (PROVISIONAL R3, commented). It also sets `logResponse: count`, which prints nothing for a non-list reply, so only the status is logged. Test: 20 cases with the real API stack over the fake adapter and every fixture.

- [X] T019 `lib/features/notifications/data/repositories/notifications_repository_impl.dart`:
  exceptions → `Failure`s as in 001's mapper; logs the skipped-item count (number only). Test:
  `test/features/notifications/data/repositories/notifications_repository_impl_test.dart` (ok,
  empty, 401, 400, 500, network, timeout).
  *Notes (implement)*: `load()` returns the entities in the server's order and logs `Notifications: skipped N items` (a number only) when N > 0; failures log `runtimeType` only. Exceptions map through `mapExceptionToFailure`; a cancel or any non-`AppException` is `UnknownFailure` (copied from `DocumentsRepositoryImpl`). `markRead` → `Right(unit)`. Test: ok, empty, 401, 400, 500, network, timeout, parse, cancel/other, for both methods, plus log content.

- [X] T020 Push data source (R10, PR §1):
  - `lib/features/notifications/data/datasources/push_messaging_data_source.dart`: the interface
    (`getAddress()`, `deleteAddress()`, `onAddressRefresh`, `permissionStatus()`,
    `requestPermission()`, `onForegroundMessage`, `onMessageOpened`, `initialMessage()`,
    `cancelAllDelivered()`, `createChannel(id, name)`, `setForegroundPresentationNone()`), with
    raw maps (`Map<String, Object?>`) for messages so tests need no Firebase types.
  - `firebase_push_messaging_data_source.dart`: the only file importing `firebase_messaging` and
    `flutter_local_notifications`; Android 13+ permission through `requestPermission()`; iOS
    foreground presentation none (FR-023); no background handler (R10).
  - `unavailable_push_messaging_data_source.dart`: used when `Firebase.initializeApp` failed —
    every call returns null/empty, never throws (R6).
  - `lib/features/notifications/data/models/push_message_mapper.dart` — **PROVISIONAL (spec 008
    R11)**: map → `PushMessage` (`data.notificationId` string → positive int, else null).
  - `test/helpers/fake_push_messaging_data_source.dart`: controllable streams, address, delays and
    failures. Test: `test/features/notifications/data/models/push_message_mapper_test.dart`
    against `push_provisional.json`.
  *Notes (implement)*: added `data/datasources/{push_messaging,firebase_push_messaging,unavailable_push_messaging}_data_source.dart` and `push_permission_status.dart` (data-layer enum mirroring the SDK: authorized, provisional, notDetermined, denied, deniedPermanently; the repository, T036, maps it to `NotificationPermission`), `data/models/push_message_mapper.dart` (`pushMessageFromMap`, PROVISIONAL R11; id = trimmed ASCII digits, > 0, else null; blank title/body = null), `test/helpers/fake_push_messaging_data_source.dart`, and tests `push_message_mapper_test.dart` and `fake_and_unavailable_push_messaging_data_source_test.dart` (27 tests green); analyze clean on those paths. Facts checked in the sources: firebase_messaging 17.0.1 deprecates `getToken`/`deleteToken`/`onTokenRefresh` for the Firebase Installation ID calls (`register`/`unregister`), kept here with `ignore: deprecated_member_use` because the backend sends to the FCM token; its Android `getNotificationSettings` already tells `denied` (system can ask again) from `deniedPermanently`; `FlutterLocalNotificationsPlugin.cancelAll` and `createNotificationChannel` need no `initialize` (which on iOS would take over the notification delegate); `setForegroundNotificationPresentationOptions()` with no arguments = none. The Firebase data source takes an `AppLogger`, logs stream errors by type only and lets method errors through for the repository to catch; the unavailable one reports `authorized` so no pre-prompt or off-banner appears. Timing tests with the fake use `testWidgets` + `tester.pump` (no `fake_async` package).

- [X] T021 `lib/features/notifications/data/notifications_store.dart` (R9, DM §2): app-lifetime;
  `Stream<NotificationsSnapshot>` + `current`; `refresh({bool force = false})` — shared in-flight
  request, skipped "within 30 s of the last success unless forced"; `markReadOptimistic(id)` /
  `confirmRead(id)` / `rollbackRead(id)`; `unreadCount` "= items not read and not in
  `pendingReads` (null when `items` is null)"; `clear()`; a failed refresh keeps the previous
  items. `NotificationsSnapshot` in `lib/features/notifications/domain/entities/notifications_snapshot.dart`
  (freezed or Equatable; `toString` without content). Test:
  `test/features/notifications/data/notifications_store_test.dart` (throttle with a fake clock,
  shared refresh, optimistic + confirm + rollback, count, clear).
  *Notes (implement)*: `NotificationsSnapshot` (Equatable; `NotificationsLoadStatus {idle, loading, failure}`; `copyWith` with `clearFailure`; `toString` = counts and the failure's type). Store: `current`, broadcast `changes` (no replay), `refresh({force})`, `markReadOptimistic` / `confirmRead` / `rollbackRead`, `clear()`, `dispose()` (tests); clock and the 30 s throttle are constructor arguments. A failed refresh keeps the items and `loadedAt` and puts the failure in the snapshot (`status: failure`), so cubits read N.11/N.12 from `current.failure` (a `NetworkFailure` is offline); the next refresh clears it. A forced refresh during an in-flight one shares it (R9). `clear()` bumps a generation so a load in flight is ignored when it ends. A refresh keeps `pendingReads`. The store does not call the repository's `markRead` and is not a `UserDataScope`: cubits and T-wiring do. Test: 22 cases.

### Routes and DI

- [X] T022 `lib/app/di/notifications_dependencies.dart` (`registerNotificationsDependencies`),
  called from `lib/app/di/injection.dart`: data sources, repositories, store, use cases as lazy
  singletons; cubits as factories. `lib/app/bootstrap.dart`: `Firebase.initializeApp()` after
  Sentry and before DI, in a try/catch → on failure register
  `UnavailablePushMessagingDataSource` and log a warning by type (R6); after DI, create the Android
  channel with the start language's name (`ensureChannel`). Tests: new `test/app/di/notifications_dependencies_test.dart` and `test/app/di/injection_test.dart`
  (the graph resolves with the unavailable data source); `test/app/app_boot_test.dart` stays green
  (tests never initialize Firebase: DI takes an override).
  *Notes (implement)*: `configureDependencies(env, {pushDataSource})` defaults to
  `UnavailablePushMessagingDataSource`, so tests never load a plugin; bootstrap passes the Firebase one.
  `registerNotificationsDependencies(sl, {required pushDataSource})` registers the push data source, the
  remote data source, the repository and the store (lazy singletons); use cases, `PushRepository` and
  cubits come with T024+ and T036. Bootstrap runs `Firebase.initializeApp()` (no options) after Sentry
  and before DI (warning by type on failure), then, after the start language is known, calls
  `createChannel(notificationsChannelId, ...)` and `setForegroundPresentationNone()`, each guarded; T036's
  `ensureChannel` takes the channel over. Id constant in `data/datasources/notification_channel.dart`.

- [X] T023 `lib/app/router/app_routes.dart`: `notificationsLocation({int? highlight})` →
  `/notifications` or `/notifications?highlight={id}`, and `int? highlightOf(GoRouterState)`
  ("positive int, else ignored", PR §2). Test: `test/app/router/app_routes_test.dart`.

  *Notes (implement)*: `AppRoutes.highlightQuery`, `notificationsLocation({int? highlight})` and `highlightOf(GoRouterState)` (reads `state.uri.queryParameters`; positive int, else `null`). `app_routes.dart` now imports `go_router` (it had no imports before). 3 new tests in `app_routes_test.dart` with a mocked `GoRouterState`.

**Checkpoint**: core, domain, data, store and DI compile and are tested; nothing visible changed.

---

## Phase 3: User Story 1 — See my notifications (Priority: P1) 🎯 MVP

**Goal**: the bell opens the real list (N.2) with loading, empty, error, offline and pull to
refresh; guests keep G.6.

**Independent Test**: with the PROVISIONAL fixture behind a fake server (dev preview) and later with
#31 on dev: N.10 → N.2, unread under "New", read under "Earlier"; pull to refresh; empty account →
N.4; offline → N.12 (QS 6, QS 8).

- [X] T024 [P] [US1] Use cases in `lib/features/notifications/domain/usecases/`:
  `load_notifications_usecase.dart` (`store.refresh(force:)` → result),
  `watch_notifications_usecase.dart` (the store's stream). Tests in
  `test/features/notifications/domain/usecases/`.
  *Notes (implement)*: lead's layering decision: the use cases reach the store through the new domain contract `domain/repositories/notifications_feed.dart` (`NotificationsFeed`: `current`, `changes`, `refresh`, the three read methods, `clear`); `NotificationsStore implements NotificationsFeed`; DI registers the same instance as both. `LoadNotificationsUseCase(LoadNotificationsParams{force})` calls `feed.refresh(force:)`, then returns `Either<Failure, NotificationsSnapshot>`: `Left` when the snapshot's status is `failure` (even with stale items; unknown failure if none is set) or when `items` is null (cleared during the load), else `Right(snapshot)`; the cubit needs `loadedAt` and `items`. `WatchNotificationsUseCase` is a `StreamUseCase<NotificationsSnapshot, NoParams>` over `feed.changes`. plan.md's structure notes mention the contract. 8 tests.

- [X] T025 [US1] `lib/features/notifications/presentation/bloc/notifications_list_cubit.dart` +
  `notifications_list_state.dart` (freezed, DM §3): `open({int? highlight})`, `refresh()`; views
  `loading / content / empty / error / offline` ("N.10 / N.2 / N.4 / N.11 / N.12"); `newItems` and
  `earlierItems` "frozen at load (FR-011)"; `refreshing`. (`highlightId`, `readDuringVisit`,
  `message`, `notificationsOff` are added by US2, US6, US4.) Test:
  `test/features/notifications/presentation/bloc/notifications_list_cubit_test.dart`.
  *Notes (implement)*: one freezed `NotificationsListState` (`view`, `newItems`, `earlierItems`, `refreshing`, `failure`; own `toString` with the view and counts only). `readDuringVisit`, `message`, `highlightId` and `notificationsOff` are NOT declared yet (they are added by T031, T048, T051). `open({highlight})` always asks the server (forced) through the loading view; `highlight` is ignored with `TODO(T048)`. `refresh()` keeps the rows (`refreshing`) and, with no rows showing, acts like `open`. Failures: `NetworkFailure` → offline, other → error (with `failure`), `UnauthorizedFailure` → nothing (the shimmer stays; the session handler takes over), as 007's list. A failed pull keeps the rows silently: spec 008 is silent on it (FR-005 only covers the views), so no message was invented. The cubit also listens to `WatchNotificationsUseCase`: a snapshot with a new `loadedAt` and status `idle` (a push refresh) regroups; read marks, failed or in-flight loads and clears do not (FR-011). Stale answers are dropped by a generation number. 23 tests.

- [X] T026 [P] [US1] `lib/features/notifications/presentation/notification_time_text.dart`:
  `String formatNotificationTime(NotificationAge, AppLocalizations, String locale)` — R4's table:
  "Now", "5m", "3h", `d MMM`, `d MMM y` with `intl` in the active locale and Western digits
  (`core/utils/digits.dart`). Test: `test/features/notifications/presentation/notification_time_text_test.dart`
  (EN and AR rows of R4).
  *Notes (implement)*: `formatNotificationTime` switches on the sealed `NotificationAge`; now/minutes/hours come from the ARB strings (their `$count` is a Dart int, so digits are already Western in `ar`), dates from `DateFormat('d MMM' / 'd MMM y', locale)` through `westernDigits`. The test pins EN `Now`, `5m`, `59m`, `3h`, `23h`, `12 Oct`, `12 Oct 2025` and AR `الآن`, `5 د`, `59 د`, `3 س`, `23 س`, `12 أكتوبر`, `12 أكتوبر 2025` (no Arabic-Indic digits). The test loads `intl` data with `initializeDateFormatting` like 007's long-day test.

- [X] T027 [US1] The page: `lib/features/notifications/presentation/pages/notifications_page.dart`
  (back app bar "Notifications"; `RefreshIndicator`) and widgets in
  `lib/features/notifications/presentation/widgets/`: `notifications_list.dart` (group labels,
  `AppNotificationRow` with `AppIcons.bell`, info tone, server text in its own direction),
  `notifications_skeleton.dart` (N.10, `AppShimmer`), and the existing empty / error / offline
  states for N.4, N.11, N.12 with "Try again". Test:
  `test/features/notifications/presentation/pages/notifications_page_test.dart` (PTS, every view,
  pull to refresh, long texts both directions).
  *Notes (implement)*: the page is a `Scaffold` + `Column` (as 007's Applications), not `AppScaffold`, because the rows run edge to edge and `AppScaffold` insets its body; `AppAppBar.modal` ("Notifications", centred as N.2–N.12), then, in the offline view only, `AppBanner.offline(offlineBanner)` (N.12; no `ConnectivityCubit`: the route is outside the shell), then the body in a `SafeArea(top: false)`. White background for loading and rows, Ghost for the status views, as the frames. `NotificationsPage({onBack, onExplore, now = DateTime.now})`: the route supplies the callbacks (so the page tests need no router) and the clock is injected (R4: times are worked out on each build, no timer; a null `sentAt` gives an empty `time`). `RefreshIndicator(onRefresh: cubit.refresh)` over the list and the three status views (they always scroll); none over the skeleton. Try again = `cubit.open()`. Widgets: `notifications_list.dart` (flat `ListView.builder` of group label + rows; label only when its group has rows; hairline between rows of one group: white between Blush rows, `AppColors.line` between read rows, as the frame's `border-top`; `AppIcons.bell`, `AppNotificationTone.plain`, `onTap` null, `highlighted` left false), `notifications_skeleton.dart` (N.10: four rows, bubble + three bars under one `AppShimmer`, label `notificationsLabel`; new tokens `AppSkeletonFractions.notificationTitle/LineLong/LineShort`), `notifications_status_view.dart` (N.4 bell/blush, N.11 `circleAlert`/neutral, N.12 `cloudOff`/neutral, as 007's status view, scrolling for the pull). `AppNotificationRow` now draws title and body with `ContentText` (own direction, FR-006; the row had plain `Text`, so an English title in the Arabic app was laid out RTL): no other change, its tests are green (its goldens, tag `golden`, were not run). Deviations from the frames: the group label uses `type.label` (14/600) where the frame has 14/700 (no 14/700 role); "Try again" has no refresh glyph and N.4's "Back to Explore" is the filled primary button, not the outline one (`AppEmptyState` offers neither; same as 007's states); N.12's bar says "You're offline" (shared banner string, strings-for-review.md). 30 tests in `notifications_page_test.dart` (PTS: en/ar at 360 x 640 x 1.3, long EN/AR bodies and titles, cross-script titles, every view, pull, semantics header and unread label, tap targets, injected clock) on a mocked cubit (`test/features/notifications/notifications_mocks.dart`).

- [X] T028 [US1] Route: `lib/app/router/catalogue_routes.dart`'s `/notifications` builds, for a
  signed-in student, `BlocProvider(create: getIt<NotificationsListCubit>()..open(highlight:
  highlightOf(state)))` + `NotificationsPage`; guests keep G.6. Remove the signed-in N.1 branch from
  `lib/app/router/notifications_placeholder_page.dart` (rename to `notifications_guest_page.dart`
  if it now only holds G.6; update imports). Tests: `test/app/router/catalogue_routes_test.dart`
  (guest → G.6, signed in → N.10/N.2) and `test/app/router/notifications_placeholder_page_test.dart`
  (renamed with the page if it is).
  *Notes (implement)*: `CatalogueRoutes._notifications` is a `BlocBuilder<AuthBloc, AuthState>` (`buildWhen` on `isSignedIn`): guest or signed out gives `NotificationsGuestPage` (G.6), signed in gives `BlocProvider(create: sl<NotificationsListCubit>()..open(highlight: highlightOf(state)))` + `NotificationsPage` with the same back as G.6 (pop, else Explore) and N.4's button `go(explore)`. A sign-out on the page removes the provider, so the cubit is closed; in the real app the auth guard also leaves the route. The placeholder was renamed with `git mv` to `notifications_guest_page.dart` (`NotificationsGuestPage`, N.1 branch and the `AuthBloc` read removed) and its test to `notifications_guest_page_test.dart` (N.1 tests removed; the guest-signs-in test now ends on `NotificationsPage`, with a mocked cubit registered in `sl`). `catalogue_routes_test.dart` gains 8 tests (guest G.6 and no cubit made, signed-in list opened, `highlight=42`, a bad highlight is null, back pops, back opens Explore when first, N.4 button, sign-out closes the cubit). Known limit, for T048: a second `go('/notifications?highlight=…')` while the page is open rebuilds the page but does not re-create the cubit, so the highlight is not re-sent. `notificationsSoonTitle` / `notificationsSoonBody` had no other user: removed from both ARBs, `gen-l10n` run, `catalogueBackToExplore`'s description now names N.4. Other files touched: `test/audit/catalogue_audit_screens.dart` (the signed-in N.1 entry removed, 35 to 34 screens in `catalogue_screens_audit_test.dart` and `tap_target_guideline_test.dart`), `guest_tabs_flow_test.dart` (rename), comments in `app_router.dart`, `app_routes.dart`, `explore_page.dart`, and `docs/design/{guest,notifications}/README.md`.

- [X] T029 [P] [US1] Dev preview: `lib/app/dev/notifications_preview_page.dart` and
  `lib/app/dev/notifications/` stubs (as `documents_preview_page.dart`): every list state with the
  PROVISIONAL fixture, no server; listed in Dev tools → "Catalogue screens". Test:
  `test/app/dev/notifications_preview_page_test.dart` (opens each state).
  *Notes (implement)*: new dev route `/dev/notifications` (`AppRoutes.devNotifications`, `createDevRoutes`) and a "Notifications screens" row in Dev tools' list, beside "Catalogue screens" and the other previews (Dev tools has one list, no section of that name). `NotificationsPreviewPage` lists seven entries: N.2, N.4, N.10, N.11, N.12 and "error / offline, then Try again works". Each opens `NotificationsPreviewHost`: the real `NotificationsPage`, `NotificationsListCubit`, use cases and `NotificationsStore` (own instance, not the app's) over `NotificationsPreviewRepository`, a stub `NotificationsRepository` (reply `list / empty / never / serverError / noConnection`; `recovers` fails once, then lists). The list is `notifications_preview_fixture.dart`, a copy of the `data` of `list_provisional_200.json` marked PROVISIONAL (R2), read through the app's `NotificationModel.parseList`, so the blank and id-less items are skipped as in the app (5 rows). The clock is fixed at 3 Dec 2026 12:00, a day after the newest item. Back and "Back to Explore" both close the entry. 24 tests in `test/app/dev/notifications_preview_page_test.dart` (the copy equals the fixture file; each entry in en/ar with back and the app's `AuthBloc` unchanged; Arabic at 1.3; N.2 groups; both Try again paths; the Dev tools link). Audit: `catalogue_audit_screens.dart` registers the real `NotificationsListCubit` over the same stub in its scope and lists N.2, N.4, N.10, N.11 and N.12 through the real route (signed in); counts 34 -> 39 in `catalogue_screens_audit_test.dart` and `tap_target_guideline_test.dart`.

**Checkpoint**: US1 works against fakes; QS 6 / QS 8 run once #31 has notifications (T061).

---

## Phase 4: User Story 2 — Mark a notification as read (Priority: P1)

**Goal**: tapping an unread row marks it read at once; refusals and offline roll back with N.13.

**Independent Test**: tap an unread row → read look + badge −1; refused / offline → rollback +
message + Retry (QS 7, QS 8).

- [X] T030 [P] [US2] `lib/features/notifications/domain/usecases/mark_notification_read_usecase.dart`:
  `store.markReadOptimistic(id)` → repository → `confirmRead` or `rollbackRead`; returns the
  `Failure`. Test: `test/features/notifications/domain/usecases/mark_notification_read_usecase_test.dart`.
  *Notes (implement)*: `MarkNotificationReadUseCase(feed:, repository:)` with `MarkNotificationReadParams(id)`: `feed.markReadOptimistic(id)`, then `repository.markRead(id)`, then `confirmRead(id)` on `Right` or `rollbackRead(id)` on `Left`; it returns the repository's result untouched (the `Failure` is worded by the cubit). Registered as a lazy singleton in `notifications_dependencies.dart` and passed to the cubit factory (`markNotificationRead:`); the DI test checks it is one instance. The dev preview host and the catalogue audit build the cubit with it too (over `NotificationsPreviewRepository`, whose mark is always accepted). 7 use-case tests (params equality, order of calls, success, five failure kinds with a rollback and no confirm).

- [X] T031 [US2] Cubit (DM §3): `tapRow(id)` — unread only (FR-010: a read row sends nothing);
  one request per id at a time (a second tap does nothing, R3); `readDuringVisit` keeps the row in
  place (FR-011); `message: markReadFailed(id)` or `markReadOffline(id)` (`NetworkFailure`) on
  rollback; `retry(id)`. Extend `notifications_list_cubit_test.dart` (ok, 400, 500, offline, retry,
  double tap, read row).
  *Notes (implement)*: state gains `readDuringVisit` (`Set<int>`) and `message` (freezed union `NotificationsMessage`: `none`, `markReadFailed(id)`, `markReadOffline(id)`); `toString` prints counts and the message type only. `tapRow(id)`: only a row in `newItems` that is unread, not in `readDuringVisit` and not in `_sending` sends; the read look is emitted before the request; failure rolls the id out of `readDuringVisit` and sets `message` (`NetworkFailure` offline; 401 none; everything else, timeout included, failed; no message when the view is no longer content). `retry(id)` is `tapRow(id)`. `messageShown()` clears the message (no emit when already none); a new tap also clears it. Regroup rule: a pull or open regroups everything (the spec's "until the list next loads"), keeping the read look only for ids still being sent; a list loaded elsewhere (push, resume) regroups the others but rows in `readDuringVisit` that were in New stay in New, newest first (`newestFirst` added to `notification_order.dart`), and a read id the new list no longer holds is dropped. `_show` keeps `message` across a regroup. Tests: 25 new in `notifications_list_cubit_test.dart` (ok, 400, 500, timeout, unknown, offline, 401, retry, double tap, read row, unknown id, two rows at once, close, empty after pull, pull regroup, push keeps New, dropped id, in-flight through pull and push, message kept, Retry after close does nothing). `tapRow` and `messageShown` return at once on a closed cubit, because N.13 floats on the root messenger and its Retry can outlive the page plus 3 for `newestFirst`.

- [X] T032 [US2] Page: rows tappable when unread; N.13 via `AppSnackbar` with "Retry" (offline
  wording when offline); the message is consumed once. Extend `notifications_page_test.dart` (PTS:
  N.13 in EN/AR at 1.3).
  *Notes (implement)*: `NotificationsList` takes `readDuringVisit` and `onTap`; a row is unread (and tappable) unless the server says read or it is in `readDuringVisit`; hairline colour follows the same look. `NotificationsPage` wraps the builder in a `BlocListener` (`listenWhen`: message changed and not `none`) that calls `showAppSnackbar` (tone `failed`, the raspberry alert icon of N.13, `notificationsMarkReadFailed` or `notificationsMarkReadOffline`, action `notificationsMarkReadRetry` calling `cubit.retry(id)`) and then `cubit.messageShown()`. 12 new page tests: tap sends unread only, read look and no second tap, no "Unread" label on it, N.13 in EN and AR at 360 x 640 @1.3 for refused and offline (no overflow, Retry at least 48), Retry, consumed once, shown again for a new refusal. The old "rows not tappable" assertion now reads "tappable only when unread". N.13 must not outlive the page: `showAppSnackbar` now returns its `ScaffoldFeatureController` (backwards compatible; other callers ignore it), the page is a `StatefulWidget` that keeps the controller of the note it showed and closes it in `dispose` (cleared when the note's `closed` completes, so another page's note is never closed). 4 more page tests (note gone on leaving, another page's note left alone, quiet with no note and after a timeout).

**Checkpoint**: US1 + US2 = a usable in-app list.

---

## Phase 5: User Story 3 — Unread badge on the bell (Priority: P1)

**Goal**: Explore's bell shows the unread count ("9+" above 9), refreshed on open, resume, sign-in,
push and read; never for guests.

**Independent Test**: 3 unread → "3"; read one → "2"; 12 → "9+"; guest → none (QS 9).

- [ ] T033 [P] [US3] `lib/features/notifications/domain/usecases/watch_unread_count_usecase.dart`
  and `lib/features/notifications/presentation/bloc/unread_badge_cubit.dart` (`int? count`; "null or
  0 → no badge"; a failed refresh keeps the last count, FR-015). Tests in the mirrored folders.

- [ ] T034 [US3] Slot (R14, PR §3): `lib/features/catalogue/presentation/catalogue_slots.dart` gains
  `bellBadge` (`Widget Function(BuildContext, Widget Function(int? count) buildHeader)`);
  `lib/features/catalogue/presentation/pages/explore_page.dart` builds its header through it and
  passes `unreadCount` with `maxCount: 9` (T013); without the slot the count is null.
  `lib/app/router/catalogue_slot_builders.dart` fills it with a `BlocProvider<UnreadBadgeCubit>` +
  `BlocBuilder`, signed-in only. Tests: `test/features/catalogue/presentation/catalogue_slots_test.dart`,
  the Explore page test (badge "3", "9+", none), `test/app/router/catalogue_slot_builders_test.dart`.

- [ ] T035 [US3] `lib/app/notifications_lifecycle_binding.dart` (R19): a widget above the router
  (in `lib/app/app.dart`) that, for a signed-in student, calls `store.refresh()` on app start,
  `AppLifecycleState.resumed` (throttled by the store), AuthBloc → authenticated (forced), and
  connectivity regained (`WatchConnectivityUseCase`). Test:
  `test/app/notifications_lifecycle_binding_test.dart` (each trigger; none for guests).

**Checkpoint**: the P1 in-app part (US1–US3) is complete.

---

## Phase 6: User Story 8 — Keep my push address current (Priority: P2, needed by US5–US7)

**Goal**: every sign-in carries a fresh push address when one is ready within 3 s, without ever
slowing sign-in beyond that.

**Independent Test**: fresh install → sign-in carries `deviceToken` (Dev tools "address sent: yes");
push service blocked → sign-in ≤ 3 s slower, no address (QS 2, QS 17).

- [ ] T036 [US8] `lib/features/notifications/data/repositories/push_repository_impl.dart`
  implementing `PushRepository` **and** auth's `PushAddressSource` (R7's table):
  - `prefetchAddress()` caches the address in memory (no send);
  - `addressForSignIn(timeout)`: one overall deadline; if `isPushAddressInUse` → delete then get
    (a failed delete → `null`, never the old address, FR-030); else the cached or a fresh
    `getAddress()`; timeout → `null`;
  - `markAddressInUse()` sets the flag; `currentAddress()` returns the in-memory value;
  - `releaseAddress()` / `cancelPendingAddress()`: delete; on success clear the flag and prefetch a
    new one; on failure keep the flag (retried by T042);
  - logs only "address present: yes/no" and failure types.
  - Test: `test/features/notifications/data/repositories/push_repository_impl_test.dart` with the
    fake data source and a fake clock (flag unset/set, delete failure, 3 s timeout, refresh event).

- [ ] T037 [US8] Auth sign-in (PR §5): `lib/features/auth/data/repositories/auth_repository_impl.dart`
  takes a `PushAddressSource?` and, in `signIn` (also used after account creation), gets
  `addressForSignIn(timeout: const Duration(seconds: 3))` and puts it in
  `LoginRequestModel.deviceToken` (omitted from JSON when null — check `login_request_model.dart`);
  after a successful sign-in with an address → `markAddressInUse()`. Guests never reach this.
  `lib/app/di/auth_dependencies.dart` passes `getIt<PushRepositoryImpl>()`. Tests: extend
  `test/features/auth/data/repositories/` sign-in tests (address sent, null, timeout ≤ 3 s with a
  fake clock, not marked on 400) and `test/features/auth/sign_up_flow_test.dart` (create → sign-in
  carries it).

- [ ] T038 [US8] Early fetch (R7): `notifications_lifecycle_binding.dart` calls
  `prefetchAddress()` on start, resume and when Explore shows (any session state; fetching sends
  nothing); `PushRepository.onAddressRefresh` updates the cache only (no endpoint, FR-027). Extend
  `notifications_lifecycle_binding_test.dart`.

**Checkpoint**: sign-in sends the address; nothing visible changes.

---

## Phase 7: User Story 7 — Pushes follow my account (Priority: P1)

**Goal**: sign-out stops this phone's pushes (cancel retried until it succeeds), clears the
notification area and tells the server; expiry keeps the address; guests get nothing.

**Independent Test**: QS 13, QS 14, QS 15 (gcloud pushes to the old address show nothing); guest
→ G.6, no badge (QS 1).

- [ ] T039 [P] [US7] `lib/features/auth/data/datasources/auth_remote_data_source.dart`:
  `logout(String token, String? pushAddress)` sends `jsonEncode(pushAddress ?? '')` with
  `extra['logBody'] = false` (R8). Test: extend
  `test/features/auth/data/datasources/auth_remote_data_source_test.dart` (body, extra flag, reply
  ignored with `logout_device_token_body_302.json`).

- [ ] T040 [US7] `AuthRepositoryImpl.signOut` (PR §5): read the session token **and**
  `pushAddressSource.currentAddress()` before clearing; then clear, run `UserDataCleaner.signedOut()`
  (which releases the address, T041), then `logout(token, address)` fire-and-forget. Tests: extend
  `test/features/auth/sign_out_flow_test.dart` and the repository test (order; address in the body;
  offline sign-out still completes).

- [ ] T041 [US7] `lib/features/notifications/data/notifications_user_data_scope.dart`, registered
  with `UserDataCleaner` in `notifications_dependencies.dart`: `onSignedOut` → `clearDelivered()`,
  `store.clear()`, `releaseAddress()` (not awaited past a short bound; never throws);
  `onSessionExpired` → `store.clear()` only (FR-031: the address and the notification area stay).
  Test: `test/features/notifications/data/notifications_user_data_scope_test.dart`.

- [ ] T042 [US7] Pending cancel and foreground drop (FR-028, R7): in
  `notifications_lifecycle_binding.dart`, while nobody is signed in and `hasPendingCancel`, call
  `cancelPendingAddress()` on start, resume and connectivity regained; the foreground message
  handler (T044) drops messages when not signed in. Extend the binding test (retries until success,
  stops after; no retry while signed in).

- [ ] T043 [P] [US7] Guests (FR-032, US7-4): tests only, in
  `test/app/router/catalogue_routes_test.dart` and the Explore page test: guest → G.6, no badge,
  no pre-prompt slot content, `addressForSignIn` never called for "Continue as guest".

**Checkpoint**: account safety holds on the phone side (the server side waits for the backend,
backend-note item 5).

---

## Phase 8: User Story 5 — Receive a push (Priority: P1)

**Goal**: pushes show in the background (OS) and as N.8 in the app; the list and badge update; the
notification area clears when the list opens.

**Independent Test**: QS 10 and QS 12 with gcloud test pushes (dev project).

- [ ] T044 [US5] Foreground handling in `push_repository_impl.dart`: `foregroundMessages` maps raw
  messages with `push_message_mapper.dart` (PROVISIONAL R11); `setForegroundPresentationNone()`
  at start (iOS: no system banner while open, FR-023); Android shows nothing itself for foreground
  messages. Extend `push_repository_impl_test.dart`.

- [ ] T045 [US5] `lib/features/notifications/presentation/widgets/push_banner_host.dart` (R13),
  placed in `MaterialApp.router`'s `builder` in `lib/app/app.dart` above every route: signed-in
  only; on a foreground message → `store.refresh(force: true)`; if the current location isn't
  `/notifications`, show `AppPushBanner` for 4 s (newest replaces the current one; swipe dismisses);
  `onTap` → the tap router (T047). It reads the location through a callback the app layer passes
  in (no router import in the feature). Test:
  `test/features/notifications/presentation/widgets/push_banner_host_test.dart` (fake clock: 4 s,
  replace, swipe, skipped on the list, dropped when signed out).

- [ ] T046 [US5] List side (FR-007a, FR-023): `NotificationsListCubit.open` calls
  `clearDeliveredNotifications` (new use case in `domain/usecases/`); while the list is open, a
  store update from a push refreshes the groups (new unread items go to the top of "New"; rows read
  during the visit keep their place). Extend the cubit test.

**Checkpoint**: pushes arrive and show (Android checks via gcloud; iOS waits for T064).

---

## Phase 9: User Story 6 — Tap a push (Priority: P1)

**Goal**: any tap opens the list with that notification outlined and read when it is the signed-in
student's; signed-out taps go through sign-in.

**Independent Test**: QS 11 and QS 16.

- [ ] T047 [US6] `lib/app/push_tap_router.dart` (R12, PR §2): listens to `PushRepository.taps`, the
  banner's taps, and `launchTap()` once after the first frame; holds a pending intent until the
  router is ready. Signed in → `push(notificationsLocation(highlight:))` on the root navigator
  (launched by the tap: `go(explore)` then push, so back → Explore); signed out (not guest) → the
  sign-in route with `from` = that location (003's return path); guest → `/notifications` (G.6).
  Test: `test/app/push_tap_router_test.dart` (every row, invalid ids, pending intent).

- [ ] T048 [US6] Highlight (DM §3 "Highlight flow", FR-025, FR-026a): `open(highlight: id)` → forced
  load → found? `highlightId = id` + mark read : forced reload once → found? same : nothing outlined
  and nothing marked. The page scrolls the outlined row into view and passes `highlighted: true`
  (T011). Extend the cubit test (found, found after reload, never found → no request) and the page
  test (N.3 in EN/AR).

**Checkpoint**: the push loop is complete on Android.

---

## Phase 10: User Story 4 — Asked at the right moment (Priority: P2)

**Goal**: N.6 once per install on Explore after the first sign-in; N.7 on the list while off; "Turn
on" asks or opens Settings.

**Independent Test**: QS 1–5.

- [ ] T049 [P] [US4] Use cases in `lib/features/notifications/domain/usecases/`:
  `get_notification_permission_usecase.dart`, `request_notification_permission_usecase.dart`
  (marks "asked before"), `turn_on_notifications_usecase.dart` (R15: iOS `notDetermined` → ask,
  `denied` → settings; Android never asked or `canAskAgain` → ask, else settings),
  `should_show_pre_prompt_usecase.dart` (signed in, flag unset, permission not `granted`),
  `mark_pre_prompt_shown_usecase.dart`. `PushRepositoryImpl` maps statuses to
  `NotificationPermission` (Android < 13 reports granted). Tests for every status × platform.

- [ ] T050 [US4] N.6: `lib/features/notifications/presentation/bloc/pre_prompt_cubit.dart`,
  `lib/features/notifications/presentation/widgets/pre_prompt_sheet.dart` (A.12's sheet parts, the
  bell bubble, three bullets, "Turn on notifications" primary, "Not now" text button) and
  `notifications_pre_prompt_host.dart`; `CatalogueSlots.explorePrompts` (PR §3) placed once in
  `explore_page.dart`, filled in `catalogue_slot_builders.dart`. The sheet opens only while Explore
  is the visible route (spec clarification: never over another screen) and marks the flag on any
  answer or dismissal. Tests: cubit, sheet (PTS), host (shown once; not for guests; not when
  granted; a guest who signs in from the apply form sees it on the next Explore, US4-2a).

- [ ] T051 [US4] N.7: `NotificationsListState.notificationsOff` (re-read on `open` and on resume);
  `lib/features/notifications/presentation/widgets/notifications_off_banner.dart` (`AppBanner`,
  bell-off icon, "Turn on" → `TurnOnNotificationsUseCase`). Tests: cubit (status changes) and page
  (N.7 in EN/AR at 1.3; hidden when granted).

**Checkpoint**: all eight stories are built.

---

## Phase 11: Polish & cross-cutting

- [ ] T052 [P] Dev tools (R20), dev flavor only, in `lib/app/dev/dev_tools_page.dart` (+ a small
  `lib/app/dev/notifications/push_address_tools.dart`): "Address sent: yes/no" (last sign-in),
  "Copy push address" (clipboard; never logged or shown), "Show N.6 again" (clears the flag), and
  N.6 / N.7 / N.8 / N.13 previews in the notifications preview page. Test:
  `test/app/dev/push_address_tools_test.dart` (copy writes the clipboard; nothing logged).

- [ ] T053 [P] Privacy audit (FR-033, R18): `test/features/notifications/privacy_test.dart` — every
  entity/state `toString` without title/body/address; the logging interceptor and
  `SentryScrubber` on a list reply, a login with `deviceToken`, a logout body; `grep -rn
  "print(\|debugPrint(" lib` stays empty.

- [ ] T054 [P] Goldens and PTS sweep: N.2, N.3, N.4, N.6, N.7, N.8, N.10–N.13 and the Explore badge
  in EN/AR, 1.0 and 1.3, 360 × 640 and 402 × 874 (`test/goldens/notifications/`); run
  `fvm flutter test --tags golden`.

- [ ] T055 [P] `docs/design/notifications/README.md`: replace "Implemented by (spec 005)" with the
  008 table (frame → files); N.1 marked replaced; `docs/design/guest/README.md`'s G.6 line names the
  new guest page file.

- [ ] T056 Coverage: `fvm flutter test --coverage` then `fvm dart run tool/check_coverage.dart`;
  domain + data ≥ 80%, blocs ≥ 80% for `features/notifications/` and the changed auth files.

- [ ] T057 Full checks (rules 1–4) + `grep -rn PROVISIONAL lib test` → the list matches plan.md's
  PROVISIONAL table; update the table if it doesn't.

- [ ] T058 [P] Update `specs/008-notifications/plan.md` and research.md with anything implementation
  changed (CLAUDE.md §2.7), and quickstart.md's Results.

### Waiting on Maro or the backend

- [ ] T059 **Notifications on #31** (blocked: Maro or the backend adds them, backend-note item 1).
  Capture with `/home/mario-osama/Projects/apply_uni/test-accounts/cred008.json` (never printed):
  the list, and mark-read of one own unread and one own read id (≤ 7 mark-reads left of 8). Replace
  `list_provisional_200.json` / `read_provisional_200.json` with captures, fix
  `notification_model.dart` / R2 / R3 / R4 to the real fields and remove their PROVISIONAL marks;
  then `shred -u` both credential files and update memory `dev-check-test-account`.

- [ ] T060 **Real push payload** (blocked: the backend sends pushes, backend-note item 4): record one
  dev push on the emulator in a debug build (in memory, fields copied by hand with fake values),
  replace `push_provisional.json`, adjust `push_message_mapper.dart`, remove its PROVISIONAL mark.

- [ ] T061 Captures and approvals log: every real request of T059/T060/T063 is listed with its count
  in research.md R1 (as 007 did); stop and ask if a count would exceed what Maro approved.

- [ ] T062 Maro's review (blocked on Maro): N.2–N.13 frames as built, `strings-for-review.md`, the
  "9+" cap, the time abbreviations; record his answer in plan.md's Complexity Tracking.

- [ ] T063 Android device run (Maro approves the account and the push count first): quickstart QS 1–19
  on the Medium_Phone_API_37.0 AVD (+ an API 32 image for QS 4), gcloud test pushes to the **dev**
  project only (R21); masked UI dumps where the email shows; record results in quickstart.md;
  close the emulator after (memory `emulator-lifecycle`).

- [ ] T064 iOS (blocked: Mac + iPhone + APNs key): build with the T003 setup, QS 1–19 on a real
  iPhone; until then listed as a release blocker in the PR.

- [ ] T065 CLAUDE.md §15: row 008 → 🟡 with what it waits on (T059, T060, T062, T064, the backend's
  logout fix), status-only, after Maro approves the wording; regenerate
  `.specify/memory/constitution.md`'s version line if CLAUDE.md's changes.

---

## Dependencies & execution order

### Phases

- **Phase 1 (Setup)**: T001 first (packages); T002–T006 together after it.
- **Phase 2 (Foundational)**: after Phase 1. T007–T013 together; T014 → T015/T016 → T017 → T018 →
  T019; T020 after T016; T021 after T019; T022 after T020 and T021; T023 any time.
- **US1 (Phase 3)** → **US2 (Phase 4)** → **US3 (Phase 5)**: the in-app MVP.
- **US8 (Phase 6)**: after Phase 2 (T036 needs T020); independent of US1–US3.
- **US7 (Phase 7)**: after US8 (T040 needs T036/T037; T041 needs T021 and T036).
- **US5 (Phase 8)**: after US1 (list refresh) and US8 (the address must be sent for pushes to
  arrive); T045 after T012.
- **US6 (Phase 9)**: after US5 (banner taps) and US1; T048 after T011.
- **US4 (Phase 10)**: after Phase 2 and US1 (N.7 on the list); independent of US5–US8.
- **Polish (Phase 11)**: after the stories it covers; T059–T065 wait on Maro or the backend.

### Within a story

Entities → data sources → repositories → use cases → store → cubits → widgets / pages → routes and
slots → app-layer bindings → DI.

### Task-level ordering worth knowing

- T013 before T034 (`maxCount`).
- T036 before T037, T040 and T041 (`PushAddressSource` implementation).
- T035 creates `notifications_lifecycle_binding.dart`; T038 and T042 extend it — run them in order.
- T025 creates the cubit; T031, T046, T048 and T051 extend it — one at a time.

## Parallel examples

- **Phase 1**: after T001, T002, T003, T004, T005 and T006 together.
- **Phase 2**: T007, T008, T009, T010, T011, T012 and T013 together; T015 beside T016.
- **Across stories**: once Phase 2 ends, US1 (pages, `features/notifications/presentation/`) and
  US8 (`push_repository_impl.dart`, auth's sign-in) touch different files and can run side by side;
  US4's use cases (T049) can start any time after Phase 2.
- **US7**: T039 and T043 beside T040–T042.

## Implementation strategy

### MVP: the in-app list (US1 + US2 + US3)

Phases 1–5. The bell, the list, mark-as-read and the badge, built against the PROVISIONAL fixture
and checked on dev as soon as #31 has notifications (T059). No push needed.

### Next increment: push (US8 → US7 → US5 → US6)

Phases 6–9. Send the address, make sign-out safe, receive and tap. Checked on Android with gcloud
test pushes to the dev project (T063); the backend's real payload replaces the PROVISIONAL mapping
(T060).

### Last: permission (US4)

Phase 10, then Polish. Release waits for the PROVISIONAL items (T059, T060), Maro's review (T062),
iOS (T064) and prod captures (plan's blocker table).

## Notes

- Implementation goes to Sonnet 5.5 sub-agents at high effort (memory
  `delegate-implementation-to-subagents`); Claude reviews each diff, runs the checks and ticks tasks.
- Questions for Maro go through Claude, in chat; nothing is committed unless Maro asks.
