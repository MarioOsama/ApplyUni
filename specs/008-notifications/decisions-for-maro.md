# Spec 008: decisions waiting for Maro

Collected while implementing (2026-12-03/04). Each item says what was built meanwhile (the default),
so nothing is blocked. Answer in chat; Claude updates the code and this file.

## Answers (Maro, 2026-12-14)

Maro answered one by one. Rows 1–32 and 34 are approved as built (row 11 was FYI only). The last
column holds his answer for each row.

- Row 22: approved. spec.md's Assumptions are corrected to match.
- Row 33 (`createdAt` time zone): keep as written, with no conversion. Ask the backend for the zone
  or an offset; the app converts once the backend confirms. (He first said "treat as UTC", then
  reversed: 20:08 read as UTC would be 1.5 h after the 20:39 Cairo capture.)
- Row 34 (`type`, `contentType`, `value`): ask the backend in the merged backend note
  (`docs/backend-note-2026-12-14.md`). Spec 009 reads `contentType` and `value` for status
  notifications only, PROVISIONAL (R16).
- Row 10: keep the token calls. The Installation-ID question goes into the merged backend note.

## From Phases 1–4

| # | Decision | Built meanwhile (default) | Maro's answer |
| --- | --- | --- | --- |
| 1 | N.8 push banner shadow: a third shadow beyond 002's two elevation tokens (`AppShadows.pushBanner`, from the frame) | Added, pending your approval with N.8 | Approved as built |
| 2 | N.8's "now" time on the banner (frame draws it, T012 didn't list it) | Not drawn | Approved as built |
| 3 | N.3's 1 px white top border on the highlighted row | Not drawn (ring + Blush fill only) | Approved as built |
| 4 | Group labels "New"/"Earlier": frame 14/700, no such type role | `type.label` 14/600 | Approved as built |
| 5 | N.11/N.12 "Try again" without the refresh glyph; N.4 "Back to Explore" filled, frame outline | As 007 (`AppEmptyState` limits) | Approved as built |
| 6 | N.12 strip wording "You're offline" (shared) vs frame "You're offline." | Shared wording (also in strings-for-review.md) | Approved as built |
| 7 | A failed pull to refresh while rows show | Rows stay, no message | Approved as built |
| 8 | FR-011 "until the list next loads": a list loaded elsewhere (badge, resume, push) | Rows read this visit stay in "New"; open/pull regroups | Approved as built |
| 9 | Arabic times "{n} س" / "{n} د" vs frames' "منذ 3 ساعات" (R4) | Short forms (strings-for-review.md) | Approved as built |
| 10 | firebase_messaging 17 deprecates `getToken`/`deleteToken`/`onTokenRefresh` for Installation-ID `register` | Kept the token calls (the backend sends to FCM tokens); switching needs the backend | Approved: keep the token calls. The Installation-ID question goes into the merged backend note (`docs/backend-note-2026-12-14.md`) |
| 11 | Android channel name after a language switch | Resolved in Phase 6: the channel is renamed when the app language changes (no decision needed; FYI) | Noted (FYI only, no decision needed) |
| 12 | iOS builds without a flavor fail at the "Copy GoogleService-Info.plist" phase | Fail fast on purpose | Approved as built |

## From Phases 5–8

| # | Decision | Built meanwhile (default) | Maro's answer |
| --- | --- | --- | --- |
| 13 | A push with text but no title / with neither | Text shown as the banner's title, no second line; neither → list refresh only, no banner | Approved as built |
| 14 | N.8 for screen readers: announced once with "New notification: {title}" where the platform supports announcements; no live region | Needs a TalkBack check during the device run (T063) | Approved as built |
| 15 | Sign-in, start, resume and reconnect refresh the list; only sign-in is forced (others respect the 30 s throttle) | As built (R19) | Approved as built |

## From Phase 9

| # | Decision | Built meanwhile (default) | Maro's answer |
| --- | --- | --- | --- |
| 16 | FR-026 says a signed-out tap leads to sign-in, "then the list". When a different student signs in after an expiry (`returnAllowed` false, spec 003 FR-028), the guard sends them to Explore, not the list | Kept 003's rule: Explore. The push is for the earlier student, so nothing of it is shown to the new one | Approved as built |
| 17 | Edge case "a push while a sheet or dialog is open: tapping N.8 closes it and opens the list" | The tap closes sheets and dialogs on the root navigator first, then opens the list. A sheet on a tab's own navigator would stay under the list (none exists yet; the N.6 sheet in T050 must use the root navigator) | Approved as built |
| 18 | A second tap while the list is open | No second list: the open list runs the highlight flow again (the shimmer, then the outline), so the last tap wins. It also clears the tray again | Approved as built |
| 19 | The outlined row's place on screen | Scrolled to the top edge of the list only when it is not fully on screen (a row taller than the screen, at 1.3 text scale, then still starts in view). A row already fully visible does not move the list | Approved as built |
| 20 | Try again after a failed first load that came from a push | Reapplies the highlight (the cubit remembers what the last open asked for) | Approved as built |
| 21 | Sign-in screen after a signed-out tap | Goes to Sign in with the list as the return location, without Welcome even if never seen (FR-027 over FR-031, as the guard does for account-only routes); an expired session also shows the "session expired" message | Approved as built |

## From Phase 10

| # | Decision | Built meanwhile (default) | Maro's answer |
| --- | --- | --- | --- |
| 22 | R15 says Android "never asked" (our `notificationsAskedBefore` flag) asks, and "asked and no rationale" opens Settings. `firebase_messaging` 17 already tells "never asked" (`notDetermined`), "refused, can ask again" (`denied`) and "refused for good" (`deniedPermanently`) on Android 13+ from its own record, and reports `denied` below Android 13 when notifications are switched off in Settings (a question that phone can't show) | The status comes from the plugin plus Kotlin's `canAskAgain` (false below 13): `denied` and still askable asks, `denied` and not askable, or `deniedPermanently`, opens Settings. Our flag is still written when the app asks (before the question shows) but decides nothing, so a pre-13 phone with the switch off gets Settings at the first "Turn on", not a silent question. Such a phone also gets N.6 (it is not "granted"), unlike a pre-13 phone with notifications on. This departs from spec.md's Assumptions ("where the phone shows notifications without asking, for example older Android versions, N.6 is skipped"), which assumed those phones always have them on | Approved as built; spec.md's Assumptions corrected to match |
| 23 | N.6's "Turn on notifications" (FR-019: "opens the system's question") for a student whose phone won't ask any more (refused before this version, or a pre-13 switch turned off) | It runs the same `TurnOnNotificationsUseCase` as N.7: the system question when it will still ask, otherwise the app's page in Settings. A bare question would show nothing there | Approved as built |
| 24 | N.7 can't be drawn by `AppBanner` (the title is inline, there is no action, and the card is one merged item for a screen reader, which would swallow "Turn on") | A feature-private card from the same tokens as `AppBanner.info` (Ghost fill, Line hairline border, card radius, bell-off icon, bold title, text) and `AppTextLink` for "Turn on" (48 tap target); title and text read as one item. If you want `AppBanner` extended with an action instead, say so | Approved as built |
| 25 | N.6's bell bubble: the frame draws 72 with a ~31 glyph; G.3's (`AppAccountPromptSheet`) is 44 | 72 bubble and a 36 glyph, from the existing `successBubble` and `empty` tokens (no new token); a bell-ring glyph, with `bell-off`, `bell-ring` and `file-up` added to `AppIcons` (same Lucide font, no new asset) | Approved as built |
| 26 | When N.6 is recorded as shown: "on any answer or dismissal" | At the moment the sheet opens, so back, swipe down, the barrier, a push banner tap that closes root sheets (decision 17) and a kill of the app with the sheet open all count the same; N.6 never comes back. The cost: a sheet closed by a banner tap is never offered again | Approved as built |
| 27 | "Explore is the visible route" for N.6 | `GoRouter.topLocation.path` is exactly `/explore`: the field results and other pages inside the Explore branch (`/explore/field/…`) don't count, nor does anything pushed over it (the list, a programme). The sheet waits for the student to be on the Explore page itself | Approved as built |
| 28 | Where N.7 shows | Fixed above the list (not scrolling with the rows, as N.12's bar), on the rows and on the empty state (N.4), not while loading, on the error view or offline (no list shows there). The frame draws it only above rows | Approved as built |

## From Phase 11

| # | Decision | Built meanwhile (default) | Maro's answer |
| --- | --- | --- | --- |
| 29 | R20's "Address sent: yes/no (last sign-in)" needs a record of whether the last sign-in carried the push address. The "address in use" flag (R7) is already that, set only after a 200 login that carried an address and cleared by a successful cancel at sign-out | No new record: Dev tools reads that flag. The row says "Yes: the last sign-in sent the push address" or "No: no push address is registered". After a sign-out that cancelled the address it reads No, and after an expired session (which keeps its address) it still reads Yes. A tap reads it again | Approved as built |
| 30 | "Show N.6 again" clears the stored flag, but the pre-prompt cubit remembers in memory that it showed the sheet, so a phone that showed N.6 in this run does not show it again until the next sign-in or app start | Left as is (no change to production code for a dev tool); the row's note says so. To show it at once the cubit would need a reset call that prod code never uses. Also adds `PreferencesService.clearNotificationsPrePromptShown` (a core interface method only the dev flavor calls) | Approved as built |
| 31 | The privacy audit found no leak, but the logging interceptor never printed the "`<n items>`" summary of a list reply on the real client: it asks for plain text, so the reply was a string and only the status line showed (safe, less than the contract said) | `_countOf` in `lib/core/network/interceptors/logging_interceptor.dart` now decodes a text reply (not JSON or not a list: nothing printed). Revert it if you prefer status-only lines | Approved as built |
| 32 | Dev tools needs the push service, but bootstrap's `DevServices` is compiled into prod (only `main_dev.dart` passes `dev`), so it cannot hold a dev-folder type | `DevServices` gains `push: DevPushServices` (three callbacks, a no-op default) in `lib/app/router/dev_routes.dart`; the clipboard code and all labels live in `lib/app/dev/`. The callbacks are built only inside `dev?.call(...)`, so a prod run builds none of them | Approved as built |

## Device test 2026-12-05

| # | Decision | Built meanwhile (default) | Maro's answer |
| --- | --- | --- | --- |
| 33 | The time zone of `createdAt`. It has no offset; it was written in the server's wall-clock time, which matched Cairo (+02:00) at capture (written 20:08, captured 20:39 local). Should a phone outside Egypt convert it? | Kept as written (R4, as spec 007 reads its offset-less dates): the row shows the Cairo clock time on any phone, so "3h" can be off by the zone difference elsewhere. Converting needs the backend to confirm the zone (or to send an offset) | Keep as written (no conversion). Ask the backend for the zone or an offset (merged backend note); the app converts once the backend confirms |
| 34 | The item's `type` (1 seen), `contentType` (6 seen) and `value` (a GUID) have unknown meanings | Not read (CLAUDE.md section 5: no undocumented enum mapped). Ask the backend what they mean: `value` may be the target of a tap (for example an application or a document), and `type`/`contentType` may choose an icon or a screen | Approved as built (not read). Ask the backend what the three fields mean (merged backend note); spec 009 reads `contentType` and `value` for status notifications only, PROVISIONAL (R16) |
