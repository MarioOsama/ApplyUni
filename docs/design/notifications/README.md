# Notifications screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Notifications Screens.dc.html`.
Built for spec 008 (in-app list + push). N.1 was spec 005's placeholder; spec 008 replaced it with N.2 (the frame stays here for the record only).

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| N.1 | Notifications · placeholder (signed in) — replaced by N.2 | en/N1-notifications-placeholder.png | ar/N1-notifications-placeholder.png | new, from 5.4 (2026-11-07) |
| N.2 | Notifications (list) | en/N2-notifications-list.png | ar/N2-notifications-list.png | new, from 5.4 / 7.6 |
| N.3 | Notifications · opened from a push (highlighted) | en/N3-notifications-highlighted.png | ar/N3-notifications-highlighted.png | new, from 5.4 |
| N.4 | Notifications · empty | en/N4-notifications-empty.png | ar/N4-notifications-empty.png | new, from S.5 |
| N.5 | Unread badge on the bell (Explore) | en/N5-unread-badge.png | ar/N5-unread-badge.png | new, over U.1 |
| N.6 | Permission pre-prompt (sheet) | en/N6-permission-pre-prompt.png | ar/N6-permission-pre-prompt.png | new, 4.3's card + A.12's sheet |
| N.7 | Notifications · turned off (banner) | en/N7-notifications-off.png | ar/N7-notifications-off.png | new |
| N.8 | Push while the app is open (banner) | en/N8-in-app-banner.png | ar/N8-in-app-banner.png | new, from 5.5 |
| N.9 | Push on the lock screen | en/N9-lock-screen-push.png | ar/N9-lock-screen-push.png | UI v2 · 5.5, recopied |
| N.10 | Notifications · loading | en/N10-notifications-loading.png | ar/N10-notifications-loading.png | new, from S.1 |
| N.11 | Notifications · error | en/N11-notifications-error.png | ar/N11-notifications-error.png | new |
| N.12 | Notifications · offline | en/N12-notifications-offline.png | ar/N12-notifications-offline.png | new |
| N.13 | Mark as read refused (rolled back) | en/N13-mark-read-failed.png | ar/N13-mark-read-failed.png | new |

N.2–N.13 were built by Claude on 2026-12-03 from UI v2 · 1a (5.4, 5.5, 7.6, 4.3's notifications
card), A.12's sheet and the design tokens. They are not Claude Design exports: review them, or
redraw them in Claude Design.

Notes
- N.2: newest first, in "New" (unread) and "Earlier" groups. Unread rows have the blush
  background, bold title and the raspberry dot; tapping a row marks it read (the look and the
  badge change at once; N.13 if the server refuses, with Retry). Relative times through `intl`
  ("1h", "3h", then the date). Pull to refresh.
- No "Mark all read": 5.4 and 7.6 have it, but the API has no endpoint for it.
- One icon per row from what the notification says is not possible yet (the payload has no
  type); the frames' icons are illustrative. Until the API carries a type, use one bell icon.
- Notification titles and texts come from the server as written (either language); the app
  doesn't translate them. The frames show Arabic texts in the AR set for readability.
- N.3: a push tap opens the list and outlines the tapped notification (raspberry 2 pt ring),
  marking it read once the list has loaded.
- N.5: the badge sits on Explore's bell (the only notifications entry point), white-bordered,
  raspberry-deep, the unread count ("9+" above 9). No badge at 0; guests get no badge (G.6).
- N.6: shown once, after the first successful sign-in or sign-up, before the system prompt;
  "Turn on notifications" opens the system prompt, "Not now" closes it. N.7's banner then shows
  on the list while permission is off; its "Turn on" asks again, or opens Settings when the
  system won't ask a second time.
- N.8: while the app is open a push shows as this banner over the current screen for a few
  seconds; tapping it opens N.3. The badge updates. N.9 is the closed / background case.
- N.10–N.12: loading, error with retry, offline. Guests see G.6 ([`../guest/`](../guest/README.md)).
- Wording and digits as in the other folders: "Sign in", Western digits in both languages.

## Implemented by (spec 008)

The files that build each frame, EN and AR alike. Dev tools (dev flavor) → "Notifications screens"
opens N.2, N.4, N.7, N.10–N.13 as the real list over a stub server, N.6 as the real sheet and N.8
as the real banner host with a button that sends a push; none of them needs an account or the
server. Dev tools' "Notifications" section holds the address and pre-prompt checks.

| # | Files |
|---|---|
| N.1 | removed by spec 008 (T028): a signed-in student gets the list. G.6 is `lib/app/router/notifications_guest_page.dart` |
| N.2 | `lib/features/notifications/presentation/pages/notifications_page.dart`, `widgets/notifications_list.dart`, `lib/core/widgets/app_notification_row.dart`; state in `bloc/notifications_list_cubit.dart`; opened by the route in `lib/app/router/catalogue_routes.dart` |
| N.3 | the outline: `lib/core/widgets/app_notification_row.dart` (`highlighted`), `widgets/notifications_list.dart`; the flow: `bloc/notifications_list_cubit.dart` (`open(highlight:)`), `lib/app/push_tap_router.dart`, `lib/app/push_highlight_channel.dart` |
| N.4, N.11, N.12 | `widgets/notifications_status_view.dart` (N.12's bar is the page's) |
| N.5 | `bloc/unread_badge_cubit.dart`; the bell: `lib/core/widgets/src/nav_bell_button.dart`, `lib/core/widgets/src/app_bar_root.dart`, `lib/features/catalogue/presentation/widgets/explore_header.dart`; bound to Explore by `lib/app/router/catalogue_slot_builders.dart` |
| N.6 | `widgets/pre_prompt_sheet.dart`, `widgets/notifications_pre_prompt_host.dart`, `bloc/pre_prompt_cubit.dart` |
| N.7 | `widgets/notifications_off_banner.dart` (placed by `pages/notifications_page.dart`; the state is `notificationsOff` in `bloc/notifications_list_cubit.dart`) |
| N.8 | `lib/core/widgets/app_push_banner.dart`, `widgets/push_banner_host.dart`, mounted over every route by `lib/app/app.dart` and `lib/app/bootstrap.dart` |
| N.9 | not drawn by the app: the system shows it. The Android channel (`lib/features/notifications/domain/usecases/ensure_notification_channel_usecase.dart`) and the push service (`lib/features/notifications/data/datasources/firebase_push_messaging_data_source.dart`) set it up |
| N.10 | `widgets/notifications_skeleton.dart` |
| N.13 | the note: `pages/notifications_page.dart` with `lib/core/widgets/app_snackbar.dart`; the rollback and Retry: `bloc/notifications_list_cubit.dart` |

Previews (dev flavor): `lib/app/dev/notifications_preview_page.dart` and `lib/app/dev/notifications/`
(`notifications_preview_entry.dart` lists the states; `notifications_push_banner_preview.dart` is
N.8's). Dev tools' address and pre-prompt checks are `lib/app/dev/notifications/push_address_tools.dart`.
