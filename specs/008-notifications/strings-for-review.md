# Strings for review: spec 008

Frames N.2–N.13 (`docs/design/notifications/`) draw most of the 008 copy; it is copied word for
word, in both languages, from the PNGs and from `Notifications Screens.dc.html`. The strings below
are the ones **no frame draws** (or draws differently): they are written in the frames' tone. The
English is Claude's; the Arabic is proposed by Claude and must be checked by a native reader.

**Approved by Maro on 2026-12-14 (T062).** The Arabic still goes to a native reader, in one combined
review of 005–009's unchecked Arabic before spec 010.

Written by T005 on 2026-12-03. Added to `lib/l10n/app_en.arb` and `app_ar.arb`: **25 keys**, all
prefixed `notifications…`; EN and AR hold the same keys (`test/l10n/arb_parity_test.dart` is green).
Notification titles and texts themselves are server content, shown as sent: they have no keys.
Placeholders in `{braces}` are filled by the app; counts use Western digits (0-9) in both languages.
Dates ("12 Oct" / "12 أكتوبر") are formatted by `intl`, not by ARB.

## Written by Claude (no frame, or a frame that differs)

| Key | English | Arabic (proposed) | Where it shows |
|---|---|---|---|
| `notificationsMarkReadOffline` | You’re offline. Try again when you’re connected. | أنت غير متصل بالإنترنت. حاول مجدداً عند الاتصال. | N.13's snackbar when marking as read failed because the phone had no connection (no offline frame; the frame's refused-by-server text is `notificationsMarkReadFailed`) |
| `notificationsChannelName` | Notifications | الإشعارات | Android only: the app's notification channel in the system settings (R16). Same words as the screen's title, but a separate key because the channel is created at start, before any screen exists |
| `notificationsBannerLabel` | New notification: `{title}` | إشعار جديد: `{title}` | N.8, screen-reader label of the in-app banner. `{title}` is the server's title as sent, in either language; the app isolates it for direction |
| `notificationsTimeNow` | Now | الآن | N.2 row time, under a minute (R4). The frames' Arabic times read "منذ ساعة" / "منذ 3 ساعات" (a long form); R4 chose the short form below to keep both languages the same width |
| `notificationsTimeMinutes` | `{count}m` | `{count} د` | N.2 row time, 1–59 minutes (R4). No frame draws minutes; English follows the frame's "1h" |
| `notificationsTimeHours` | `{count}h` | `{count} س` | N.2 row time, 1–23 hours (R4). The English frame draws "1h", "3h"; the Arabic abbreviation is Claude's (the frame has "منذ ساعة") |

`notificationsMarkReadRetry` ("Retry" / "إعادة") is the frames' wording. It is a separate key
because the existing `actionRetry` reads "إعادة المحاولة" in Arabic, which is too long for the
snackbar's line; it matches `savedRetry`, the same word and Arabic on the Saved snackbars.

## Copied from the frames (EN and AR word for word)

| Key | Frame |
|---|---|
| `notificationsGroupNew`, `notificationsGroupEarlier` | N.2 |
| `notificationsEmptyTitle`, `notificationsEmptyBody` | N.4 |
| `notificationsLoadErrorBody` | N.11 (its title and "Try again" are reused, below) |
| `notificationsOfflineTitle`, `notificationsOfflineBody` | N.12 |
| `notificationsMarkReadFailed`, `notificationsMarkReadRetry` | N.13 |
| `notificationsOffTitle`, `notificationsOffBody`, `notificationsOffAction` | N.7 |
| `notificationsPromptTitle`, `notificationsPromptBody`, `notificationsPromptReplies`, `notificationsPromptDocuments`, `notificationsPromptCounsellor`, `notificationsPromptAllow`, `notificationsPromptLater` | N.6 |

## Existing keys reused (no new string)

| Key | EN / AR | Used for |
|---|---|---|
| `notificationsLabel` | Notifications / الإشعارات | N.2–N.4, N.10–N.13 screen title; the bell's label with no unread |
| `notificationsUnreadCount` | plural: "1 unread notification" / "{count} unread notifications" (AR =1, =2, few, many, other) | the badge's label (N.5); already built for the large bar |
| `notificationUnreadLabel` | Unread / غير مقروء | the unread row's screen-reader suffix |
| `catalogueErrorTitle` | Something went wrong / حدث خطأ ما | N.11 title |
| `catalogueTryAgain` | Try again / حاول مجدداً | N.11 and N.12 button |
| `catalogueBackToExplore` | Back to Explore / العودة إلى الاستكشاف | N.4's button (the key already names the N.1 placeholder) |
| `offlineBanner` | You're offline / أنت غير متصل بالإنترنت | N.12's strip. The frame draws "You’re offline." / "أنت غير متصل." (shorter, with a full stop); the shared banner keeps the app's one wording. Say if you want the frame's |

`notificationsUnreadLabel` (the bell's "Notifications, new unread", for the root bar's dot) also
exists already and is untouched.
