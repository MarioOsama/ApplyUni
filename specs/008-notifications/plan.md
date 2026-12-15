# Implementation Plan: Notifications (in-app list + push)

**Branch**: `008-notifications` | **Date**: 2026-12-03 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/008-notifications/spec.md`

## Summary

Signed-in students get an in-app notifications list behind Explore's bell (N.2–N.4, N.10–N.13),
unread first, with mark-as-read (optimistic, rolled back on refusal), an unread badge on the bell
(N.5), a once-per-install permission pre-prompt (N.6) and a "turned off" banner (N.7). Pushes arrive
through Firebase Cloud Messaging: the OS shows them in the background (N.9), the app shows N.8 while
open, and every tap opens the list with the notification outlined and marked read (N.3). The
phone's push address goes out with each sign-in and is cancelled at sign-out, retried until it
succeeds (accepted offline gap), and sent in the sign-out body so the server can forget it.

Approach:

- **New feature `notifications`**: list and mark-read (repository over the two endpoints), the
  app-lifetime `NotificationsStore` (list + unread count + optimistic reads; Maro's choice, R9),
  reached from the domain through the `NotificationsFeed` contract, the push data source over
  `firebase_messaging` + `flutter_local_notifications` (R10), permission (R15), and the push-address
  source auth uses (R7).
- **Auth (003) changes**: sign-in sends `deviceToken` (≤ 3 s to get it, never blocking); sign-out
  reads the address first, then the notifications cleaner scope clears the notification area and
  the store and starts the cancel; logout's body is the address (R7, R8).
- **App layer**: Firebase init per flavor (R6), the N.8 banner host above every route (R13), tap
  routing with `/notifications?highlight=` and the sign-in return path (R12), Explore's badge (on
  the root app bar) and pre-prompt through `CatalogueSlots` (R14), lifecycle/connectivity refresh,
  address prefetch and cancel retries (R19).
- **Native**: per-flavor Firebase files, iOS push entitlement and background mode, Android icon,
  default channel and a small Kotlin channel for notification settings (R15–R17).

**Captured on 2026-12-03** on dev with throwaway #31 (Maro: "Throwaway + 1 application send"): 18
requests — list (none, after a send: still none), 401s (dev and prod), mark-read of a nonexistent id
(400), sign-in with a push address, sign-out with an empty and an address body (both 302). Redacted
log: [api-samples-2026-12-03.json](api-samples-2026-12-03.json). **No notification exists for any
test student**, so one item's shape, the mark-read success reply, the time format and the push
payload are **PROVISIONAL** (table below) until Maro or the backend adds notifications to #31 and
the backend sends a push.

**Plan-time answers from Maro (2026-12-03)** (spec Clarifications, session "plan"; research R0):
all three packages; an app-lifetime store; throwaway + 1 send; all native setup; retry the cancel
and accept the offline gap (spec amended); keep #31's credentials until it has notifications;
§15 row 008 gains `Auth/logout` (CLAUDE.md status-only edit, applied; constitution 1.16.5); test
pushes by Claude with gcloud, dev project only.

**Baseline**: branched from `dev` after spec 007's merge (PR #8); the PR targets `dev`.

**Updated 2026-12-04 (T058), after T001–T057**: this plan, research.md, data-model.md, the
contracts and quickstart.md now describe what was built. Where the build departs from the first
plan, the section says so and points to the row in
[decisions-for-maro.md](decisions-for-maro.md) (34 rows, each with the default built meanwhile and Maro's answer) or
to Complexity Tracking below. The device runs (T063, T064) and the captures (T059, T060) are not done
yet. Maro approved the frames, strings and decisions on 2026-12-14 (T062), and the §15 edit is done
(T065).

**Noticed on 2026-12-03, for 007**: prod's Swagger now lists `Documents/upload`, `mine`, `{id}` and
`file/{id}`. Not captured on prod (no approval to); 007's blocker stays until Maro decides.

## Technical Context

**Language/Version**: Dart 3.9.2, Flutter 3.35.5 (FVM)

**Primary Dependencies**: the approved set in `pubspec.yaml`, plus (Maro, 2026-12-03):
`firebase_core ^5.1.0`, `firebase_messaging ^17.0.1`, `flutter_local_notifications ^20.1.0` (R5;
resolved and recorded by the first task). Android build gains the Google services plugin and
core-library desugaring. `connectivity_plus`, `url_launcher`, `shared_preferences` reused.
Resolved on 2026-12-03 (T001): firebase_core 5.1.0, firebase_messaging 17.0.1, flutter_local_notifications 20.1.0 (transitives: _flutterfire_internals 1.3.79, firebase_core_platform_interface 8.1.1, firebase_core_web 4.1.0, firebase_messaging_platform_interface 4.11.1, firebase_messaging_web 4.3.1, flutter_local_notifications_linux 7.0.0, flutter_local_notifications_platform_interface 10.0.0, flutter_local_notifications_windows 2.0.1, plus timezone 0.10.1).

**Storage**: four non-sensitive booleans in `PreferencesService` (data-model §6; the fourth,
`cancelOwed`, was added during implement, R7). The list and the count live in memory; the push
address is kept by the push SDK and in memory only.

**Testing**: `flutter_test`, `bloc_test`, `mocktail`; fixtures in `test/fixtures/api/notifications/`
and `test/fixtures/push/`; goldens for `AppNotificationRow` (highlighted) and `AppPushBanner`, and one
set for the screens (N.2–N.8, N.10–N.13: 12 frames × EN/AR × the two extremes, 402 × 874 @ 1.0 and
360 × 640 @ 1.3 = 48 PNGs in `test/goldens/notifications/goldens/`, Linux only, tag `golden`).
Firebase and the local-notifications plugin are behind interfaces; tests never load them.

**Target Platform**: Android (minSdk 24; permission question on 33+) and iOS 15+ phones (402 × 874
design; 360 × 640 checked).

**Project Type**: mobile app (Flutter), feature-first Clean Architecture.

**Performance Goals**: list within 3 s on a normal connection (SC-001); mark-read look and badge
within 0.5 s of the tap (SC-002, optimistic); sign-in ≤ 3 s slower when the push address is slow
(SC-006, hard timeout).

**Constraints**: CLAUDE.md v1.16 (constitution 1.16.5); no push address, title, text or payload in
logs or Sentry (FR-033); EN/AR RTL; text scale 1.3; dev builds can only reach the dev Firebase
project.

**Scale/Scope**: 12 N frames (N.2–N.13) + G.6 reused; 1 new feature, changes to auth, catalogue
(two slots), router, app shell, core (row highlight, push banner, root app bar's badge, three icons
and a few tokens, settings opener, logging interceptor, preferences); native Android/iOS setup; 25
new strings (all `notifications…` keys, strings-for-review.md).

## Constitution Check

*Gate: checked before Phase 0 and again after Phase 1 (this plan).*

**Scope & workflow**

- [x] Next spec in the roadmap (008, CLAUDE.md v1.16).
- [x] `spec.md` has no packages, classes or paths (Firebase named only in Dependencies, as 005–007
      name endpoints).
- [x] Nothing guessed: what exists is captured (R1); the item shape, mark-read success, time format
      and payload are **PROVISIONAL**, each a release blocker (below).
- [x] **Endpoints**: `Notifications/GetNotifications`, `ReadNotification`, `Auth/login`
      (`deviceToken`), `Auth/logout` (body: the push address) — all in §15 row 008 (status-only
      edit approved and applied 2026-12-03). No back-office endpoint.
- [x] Registration untouched (`userType: 2`).

**Stack & dependencies**

- [x] Three packages added, all on §3's list, approved by Maro (Complexity Tracking); none removed.
- [x] Added by the spec that first uses them; latest compatible versions, caret ranges, lock file
      committed.

**Architecture & state**

- [x] Feature-first: `features/notifications/`; `core/` gains files only in existing folders
      (`widgets/`, `utils/`, `network/`, `storage/`).
- [x] Domain pure Dart; DTOs in `data/`; repositories return `Future<Either<Failure, T>>`.
- [x] Cubits use use cases only. Cross-feature: auth owns the `PushAddressSource` contract,
      notifications' data layer implements it, the app layer wires it (§4 "domain contract");
      catalogue gets slots from the app layer.
- [x] Cubits (list, badge, pre-prompt); states `freezed`. Taps on a push reach an open list through
      the app layer's `PushHighlightChannel`, not a new global bloc.
- [x] Still exactly two global blocs: shared state is an app-lifetime store (Maro, R9).
- [x] DI: `app/di/notifications_dependencies.dart`; store, data sources, repositories, use cases
      lazy singletons; cubits factories.

**API contract & networking**

- [x] Captures first (R1); fixtures + parsing tests are the first data-layer tasks.
- [x] PROVISIONAL items marked in code and fixtures and listed as release blockers.
- [x] No integer enums.
- [x] Constants in `api_endpoints.dart`; envelope in `core/network/`; default timeouts.
- [x] 401 follows 003's flow; no retry loops (store throttle and single-flight).

**Security & privacy**

- [x] No new secure-storage data; prefs hold booleans only.
- [x] Logout body hidden in logs, `deviceToken` redacted, notification replies summarised (R8).
- [x] Permission asked at the moment of use (after sign-in, on Explore, with N.6's why).
- [x] Firebase config per flavor; no service-account key in the repo.
- [x] Sign-out clears the notification area, the store and cancels the address (FR-028).

**UI & localization**

- [x] Frames linked; N.2–N.13 Claude-drawn, approved by Maro on 2026-12-14 (Complexity Tracking).
- [x] List: loading, empty, error, offline; badge silent on failure.
- [x] Tokens and `core/widgets/`; new `AppPushBanner`; `AppNotificationRow` gains `highlighted`.
      N.7 is a feature-private card, not `AppBanner` (Complexity Tracking; decision 24).
- [x] ARB EN + AR; server texts in their own direction; `intl` dates; Western digits.
- [x] 48 × 48 targets; badge label "{n} unread notifications"; 1.3.

**Testing & delivery**

- [x] Tests per quickstart "Automated checks"; ≥ 80% domain/data/blocs.
- [x] Branch `008-notifications`, Conventional Commits, one PR into `dev`.

Re-check after Phase 1: **pass**, with the exceptions in Complexity Tracking (each approved).
Re-check at T058 (after T001–T057): **pass**; the rows added to Complexity Tracking for what the
build changed were approved by Maro on 2026-12-14 (T062).

## Project Structure

### Documentation (this feature)

```text
specs/008-notifications/
├── spec.md
├── plan.md                      # this file
├── research.md                  # R0–R21, captures
├── data-model.md
├── quickstart.md
├── backend-note.md              # for the backend team (follows the 2026-12-01 note)
├── strings-for-review.md        # strings no frame draws; approved by Maro 2026-12-14 (T062)
├── decisions-for-maro.md        # 34 defaults built while waiting on Maro, with his answers (T062)
├── api-samples-2026-12-03.json  # redacted capture log (18 requests)
├── contracts/
│   ├── notifications-api.md
│   └── push-and-routing.md
├── checklists/requirements.md
└── tasks.md                     # /speckit-tasks
```

### Source Code (repository root)

```text
lib/
  main_dev.dart, main_prod.dart              # unchanged (flavor picks the Firebase files natively)
  app/
    bootstrap.dart                           # Firebase.initializeApp (R6), push prepare + channel, PushTapRouter,
                                             #   lifecycle binding and banner host builders, DevServices.push
    app.dart                                 # lifecycleBinding wraps the app; builder: pushBannerHost (N.8)
    notifications_lifecycle_binding.dart     # refresh triggers, address prefetch, cancel retries, channel rename (R19)
    push_tap_router.dart                     # taps → routes, pending and launch intent (R12)
    push_highlight_channel.dart              # a tap while the list is open → its cubit runs the highlight again (R12)
    di/notifications_dependencies.dart       # new; injection.dart calls it; registers the cleaner scope
    di/auth_dependencies.dart                # PushAddressSource into AuthRepositoryImpl
    router/
      app_routes.dart                        # notificationsLocation, highlightOf
      router_location.dart                   # GoRouter.topLocation (the top of the stack, R12/R14)
      catalogue_routes.dart                  # /notifications → NotificationsPage (signed in) / G.6
      catalogue_slot_builders.dart           # unreadBellBadge, notificationsPrePrompt, wrapExplore
      notifications_guest_page.dart          # G.6 only (was notifications_placeholder_page.dart; N.1 removed)
      dev_routes.dart                        # DevServices gains `push` (DevPushServices, decision 32)
    dev/                                     # dev flavor only
      notifications_preview_page.dart        # /dev/notifications: N states over fakes
      notifications/                         # preview host, entry, fixture (copy of the PROVISIONAL list),
                                             #   stub repositories, N.8 preview, push_address_tools.dart
  core/
    network/api_endpoints.dart               # notificationsList, notificationsRead
    network/request_extras.dart              # logBody, logResponse, logResponseCount (R8)
    network/api_client.dart, dio_api_client.dart  # get/post take an optional `extra`
    network/interceptors/logging_interceptor.dart # <hidden> body, <n items> (also from a text reply, decision 31)
    storage/preferences_service*.dart        # four flags, clearNotificationsPrePromptShown (decision 30)
    theme/app_icons.dart                     # bellOff, bellRing, fileUp (decision 25)
    theme/ (tokens)                          # AppStrokes.highlightRing, AppColors.pushBannerSurface,
                                             #   AppShadows.pushBanner, AppRadii.pushBanner, AppSizes.pushBannerMark,
                                             #   AppSkeletonFractions.notification*
    utils/app_settings_opener.dart           # openNotificationSettings, canAskNotificationsAgain
    widgets/app_notification_row.dart        # highlighted; title and text in their own direction
    widgets/app_app_bar.dart, src/app_bar_root.dart,
      src/app_bar_large.dart, src/nav_bell_button.dart   # the ROOT bar gains unreadCount/maxCount;
                                             #   NavBellButton.counted shared with the large bar
    widgets/app_push_banner.dart             # new (N.8)
    widgets/app_snackbar.dart                # showAppSnackbar returns its controller (N.13 closes with the page)
  features/
    auth/
      domain/repositories/push_address_source.dart   # new contract (4 members)
      data/repositories/auth_repository_impl.dart    # sign-in address, sign-out order
      data/datasources/auth_remote_data_source.dart  # logout(token, pushAddress)
      data/models/login_request_model.dart           # deviceToken, omitted when null
    catalogue/presentation/                  # CatalogueSlots: bellBadge, explorePrompts; ExploreHeader takes unreadCount
    notifications/
      data/
        datasources/notifications_remote_data_source.dart
        datasources/push_messaging_data_source.dart   # interface; firebase_ and unavailable_ implementations
        datasources/push_permission_status.dart, notification_channel.dart
        models/notification_model.dart                # PROVISIONAL (R2), hand-written parser
        models/push_message_mapper.dart               # PROVISIONAL (R11)
        repositories/notifications_repository_impl.dart
        repositories/push_repository_impl.dart        # also implements auth's PushAddressSource
        notifications_store.dart                      # app-lifetime (R9); implements NotificationsFeed
        notifications_user_data_scope.dart            # sign-out / expiry
      domain/
        entities/ (app_notification, notification_order, notifications_snapshot, push_message,
                   push_tap_intent, notification_permission)
        repositories/ (notifications_repository, notifications_feed, push_repository)
        usecases/ (load_notifications, watch_notifications, mark_notification_read, watch_unread_count,
                   get_notification_permission, request_notification_permission, turn_on_notifications,
                   should_show_pre_prompt, mark_pre_prompt_shown, clear_delivered_notifications,
                   watch_foreground_push, prefetch_push_address, cancel_pending_push_address,
                   ensure_notification_channel)
        notification_age.dart                         # sealed NotificationAge (R4)
      presentation/
        notification_time_text.dart                   # formatNotificationTime (R4)
        bloc/ (notifications_list_cubit, unread_badge_cubit, pre_prompt_cubit + states)
        pages/notifications_page.dart
        widgets/ (notifications_list, notifications_skeleton, notifications_status_view,
                  notifications_off_banner, pre_prompt_sheet, notifications_pre_prompt_host,
                  push_banner_host)
  l10n/app_en.arb, app_ar.arb                 # 25 keys
android/
  app/build.gradle.kts, settings.gradle.kts   # Google services 4.4.4, desugaring
  app/src/{dev,prod}/google-services.json
  app/src/main/AndroidManifest.xml            # default channel, icon, colour
  app/src/main/res/drawable/ic_notification.xml
  app/src/main/kotlin/.../MainActivity.kt     # channel `applyuni/notifications`: canAskAgain, openSettings
ios/
  config/{dev,prod}/GoogleService-Info.plist + Runner build phase "Copy GoogleService-Info.plist"
  Runner/RunnerDebug.entitlements, RunnerRelease.entitlements, Info.plist (UIBackgroundModes)
                                              # AppDelegate.swift untouched: iOS foreground presentation is
                                              #   set from Dart (`PushRepository.prepare`)
test/
  fixtures/api/notifications/, fixtures/api/auth/ (2 new), fixtures/push/
  features/notifications/**, features/auth/** (sign-in/out changes), core/** (row, banner, root bar,
  interceptor, opener, preferences), app/** (tap router, lifecycle binding, banner wiring, dev tools),
  goldens/notifications/ (48 screen PNGs), core/widgets/goldens/ (row, banner)
```

**Structure Decision**: one new feature; shared state in its data layer as an app-lifetime store
(as 007's uploads); the app layer composes catalogue, auth and notifications.
The store is reached from the domain through the `NotificationsFeed` contract
(`domain/repositories/notifications_feed.dart`, implemented by `NotificationsStore`; CLAUDE.md §4,
"exposed through a domain contract"), decided by the lead during Phase 3 (T024). The push
repository is one object under three names (`PushRepositoryImpl`, `PushRepository`, auth's
`PushAddressSource`). "Where is the student" decisions (is the list open, is Explore showing) read
`GoRouter.topLocation`, because `push` leaves the router's own `uri` at the screen below (R12, R14).

## Complexity Tracking

| Exception | Why needed | Approved |
| --- | --- | --- |
| **`firebase_core ^5.1.0`, `firebase_messaging ^17.0.1`** | Push addresses, receiving and taps, the permission question; on CLAUDE.md §3's list. firebase.google.com (Google's official FlutterFire plugins), released monthly (5.2.0 / 17.1.0 on 2026-11-16 need Dart 3.12) | Maro, 2026-12-03 (plan): "All three" |
| **`flutter_local_notifications ^20.1.0`** | Android's named default channel; clearing delivered notifications on both platforms (FR-007a, FR-028); on §3's list. dexterx.dev, 150 pts, ~4.3M dl/30 d, last release 2026-11-23 (actively maintained). Brings core-library desugaring. 21+ needs a newer Dart | Maro, 2026-12-03 (plan): "All three" |
| **Firebase files and native setup**: per-flavor config files, Google services plugin, iOS `aps-environment` + Background Modes, Android icon/channel | Touches signing and Firebase projects (§14) | Maro, 2026-12-03 (plan): all four items |
| **`getToken`, `deleteToken` and `onTokenRefresh` kept although `firebase_messaging` 17 deprecates them** (`ignore: deprecated_member_use` in the Firebase data source) | The backend sends to FCM tokens; the replacement (`register`, Installation ID) needs the backend to change first | Decision 10; Approved by Maro, 2026-12-14 (T062) |
| **Own Kotlin for notification settings** | Android needs `ACTION_APP_NOTIFICATION_SETTINGS` and `shouldShowRequestPermissionRationale`; no permission package | Maro, 2026-12-03 (plan) |
| **App-lifetime `NotificationsStore`** (shared across routes, not a global bloc) | Badge, list and pushes must agree on any screen (R9) | Maro, 2026-12-03 (plan): "App-lifetime store" |
| **Accepted offline sign-out gap** | Cancelling the address needs a connection (R7) | Maro, 2026-12-03 (plan): "Retry, accept the gap"; spec FR-028/SC-005 amended |
| **PROVISIONAL item DTO, mark-read success, time format, payload** | No notification exists on dev; the backend sends no push yet (R1) | §5 rule (build against fakes, release blocker); captures approved for #31 once it has notifications |
| **Throwaway #31's credentials kept** (mode 600, `~/Projects/apply_uni/test-accounts/`, outside the repo) | To capture the list once notifications are added | Maro, 2026-12-03 (plan) |
| **Test pushes with gcloud to the dev Firebase project** | Device checks before the backend pushes (R21) | Maro, 2026-12-03 (plan): "gcloud on dev (me)" |
| **Frames drawn by Claude**: N.2–N.13; departures: one bell icon per row, no "Mark all read"; as built, the departures from the frames listed in decisions 2–6, 9 (no "now" on N.8, no white top border on N.3, `type.label` for the group labels, "Try again" without the glyph, shared offline wording, short Arabic times) | Built 2026-12-03, not Claude Design exports | §8 v1.12: Approved by Maro, 2026-12-14 (T062) |
| **Bell badge cap "9+"** instead of the "99+" Maro set for `AppBarLarge` on 2026-10-26: both bars gain `maxCount` (default 99), Explore passes 9 | N.5 | Frame (N.5); Approved by Maro, 2026-12-14 (T062) |
| **Explore's badge is on the ROOT app bar, not the large one** (plan-time text said `AppBarLarge`): Explore's header is `AppAppBar.root` (logo, "EN · ع", bell). `AppBarRoot` gains `unreadCount` and `maxCount` (a count wins over the `hasUnread` dot, which stays for the gallery); the count/"9+" logic moved to `NavBellButton.counted`, shared with the large bar (behaviour unchanged). Explore got no slots before, so `CatalogueSlotBuilders.wrapExplore` wraps it | N.5 draws the number on the root bar's bell (tasks T033) | Approved by Maro, 2026-12-14 (T062) |
| **Third shadow `AppShadows.pushBanner`** (0 10 30, ink 22%) and four more tokens (`AppColors.pushBannerSurface`, `AppRadii.pushBanner`, `AppSizes.pushBannerMark`, `AppStrokes.highlightRing`; the skeleton fractions are sizes only) | N.8 and N.3 draw values no existing token has; §8 forbids hardcoding | Decision 1; Approved by Maro, 2026-12-14 (T062) |
| **N.7 is a feature-private card, not `AppBanner`** (the contract said `AppBanner`): `AppBanner` has an inline title, no action, and merges to one screen-reader item, which would swallow "Turn on". The card uses `AppBanner.info`'s tokens and `AppTextLink` | N.7 | Decision 24; Approved by Maro, 2026-12-14 (T062) |
| **Three icons added to `AppIcons`** (`bellOff`, `bellRing`, `fileUp`; same Lucide font, no new asset) and N.6's bell bubble at 72 with a 36 glyph from the existing `successBubble`/`empty` tokens | N.6, N.7 | Decision 25; Approved by Maro, 2026-12-14 (T062) |
| **R15's "asked before" flag decides nothing**: the status comes from `firebase_messaging` plus Kotlin's `canAskAgain`; the flag is still written. A pre-13 Android phone with notifications switched off gets N.6 and, at "Turn on", Settings. Departs from spec.md's Assumptions (older Android: N.6 skipped) | The plugin already tells "never asked" from "refused for good" on Android 13+; the flag would make a pre-13 phone ask a question that shows nothing | Decisions 22, 23; Approved by Maro, 2026-12-14 (T062); spec.md's Assumptions corrected to match, so the departure is accepted |
| **A fourth preference flag, `notifications.cancelOwed`** (plan said three) | Keeps R7's retry apart from an expired session's "address in use" (FR-031), even after a restart | Lead's decision during implement (T042); Approved by Maro, 2026-12-14 (T062) |
| **`PreferencesService.clearNotificationsPrePromptShown`, `DevServices.push`, and the logging interceptor's text-reply count** | Dev tools' "Show N.6 again" and "Address sent" need them without a `sl` read in a widget; the interceptor never printed `<n items>` on the real client (it asks for plain text) | Decisions 29–32; Approved by Maro, 2026-12-14 (T062) |
| **Pre-prompt recorded on open, N.6 only on exactly `/explore`, N.7 fixed above the rows/empty state, banner tap closes root sheets** | Edge cases the spec left open; first-draft defaults | Decisions 17, 26, 27, 28; Approved by Maro, 2026-12-14 (T062) |

No other violations.

## PROVISIONAL items and release blockers

| Item | Why | Handling |
| --- | --- | --- |
| ~~**Notification item shape**~~ (`NotificationModel`, `list_dev_200`) | Captured 2026-12-05 from Maro's dev account (R1, R2): `content` and `createdAt`, not the guessed `body` and `createdDate` | Fixed; `type`, `contentType` and `value` not read (meanings unknown, decisions row 34); `list_provisional_200` stays as the hand-made edge-case fixture |
| **Mark-read success reply** | Same | Any 2xx success counts (R3); captured with the item; **blocks release** |
| **Time format / zone** | `createdAt` has no offset; written in server time that matched +02:00 on 2026-12-05 | Offset honoured; none → read as written, as 007 does (R4); Maro, 2026-12-14: kept as written until the backend confirms the zone or sends an offset (merged backend note, `docs/backend-note-2026-12-14.md`); the app converts then; **blocks release** until the backend answers |
| **Push payload** (`notificationId`) | The backend sends no push yet (backend note) | R11 shape; gcloud tests use it; captured from a backend push before release; **blocks release** |
| **Server forgets the address at sign-out** | `Auth/logout` 302'd until 2026-12-05; on 2026-12-14 it answered 200 `data: true` (R1); whether it forgets the address is unknown | Body sent anyway; the phone's cancel is what stops pushes; backend to confirm; not a blocker for the phone's behaviour, recorded in the PR |
| **Updating the address while signed in** | No endpoint (FR-027) | Next sign-in; endpoint when the backend adds it (§15 edit then) |
| **iOS**: APNs key, entitlements on a real iPhone, all QS on iOS | No Mac / iPhone; key with Maro | **Blocks release** (as 001–007) |
| **Prod** | `GetNotifications` exists on prod (401 without a session); nothing else checked | Capture on prod before release with Maro's approval |

T057 (2026-12-04) ran `grep -rn PROVISIONAL lib test` against this table: the notifications marks in
`lib/` are the item shape (R2: `notification_model.dart`, `app_notification.dart`, the skipped-items
count in `notifications_repository_impl.dart`), the mark-read reply (R3:
`notifications_remote_data_source.dart`), the time format (R4: `notification_model.dart`) and the
push payload (R11: `push_message_mapper.dart`, `push_message.dart`, `push_messaging_data_source.dart`).
The dev previews (`lib/app/dev/`, never in prod) carry marks too: their list is a copy of
`list_provisional_200.json` and goes with it at T059. The table is unchanged. The other marks (`api_response_parser`, saved, applications, documents)
belong to earlier specs.
