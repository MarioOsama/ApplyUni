# Feature Specification: Notifications (in-app list + push)

**Feature Branch**: `008-notifications`

**Created**: 2026-12-03

**Status**: Draft

**Input**: User description: "Notifications for the Apply Uni student app: an in-app notifications
list with unread badge and mark-as-read, and push notifications through Firebase Cloud Messaging.
Use the designs in docs/design/notifications/ and the shell, guest states, auth/session flow and
App* components from specs 002–007." (Full description: why, eight user stories, edge cases, the
real-API-data rule, acceptance criteria and out-of-scope list, captured in the requirements below.)

## Clarifications

### Session 2026-12-03 (Maro, during specify)

- Q: The server takes this phone's push address only with a sign-in, and a session lasts 7 days.
  What happens when the address changes while signed in, or wasn't ready at sign-in? → A: **The
  app sends it with the next sign-in now, and uses an update endpoint once the backend adds one**
  (asked in the 2026-12-01 backend note). Until then a changed address can leave the phone without
  pushes for up to 7 days. Using the endpoint later needs CLAUDE.md §15 row 008 updated (FR-027).
- Q: The phone cancels its own push address at sign-out (that alone stops the pushes). How does the
  server also forget it, given spec 003 found the sign-out request redirected to the website's
  login with an empty text body? → A: **The app puts this phone's push address in the sign-out
  body** and still cancels it on the phone. It takes effect on the server once the backend reads
  that body and the request reaches the app's session; captured and confirmed with the backend
  before release (FR-029).
- Q: When a session expires without a sign-out, what happens to that student's pushes? → A: **They
  keep arriving** until someone signs out or another student signs in; a tap leads to sign-in,
  then the list. Every sign-in uses a fresh address (FR-030), so no other student can receive
  them (FR-031).

### Session 2026-12-03 (Maro, clarify)

- Q: Where does the pre-prompt (N.6) appear when a sign-in doesn't end on Explore (for example a
  guest who signs in from the apply form returns to that form)? → A: **The next time Explore
  shows.** N.6 never opens over another screen, so it never interrupts a form or a return path
  (FR-018).
- Q: Should the app's icon on the home screen show the unread count too, or only the bell? → A:
  **The bell only** (N.5). The app sets no number on its icon, and asks the server for none; the
  phone's own dot on Android while a push sits in the notification area is left as the phone
  shows it (FR-016a).
- Q: When the student opens the notifications list, what happens to the app's pushes still in the
  phone's notification area? → A: **All of them are cleared** when the list opens (signed in): the
  student now sees every notification in the list, where unread ones still stand out (FR-007a).
- Q: How does a notification's time read as it gets older? → A: **"Now" under a minute, then
  minutes ("5m"), then hours ("3h") up to 24 hours, then the date** ("12 Oct", with the year when it
  isn't this year), as N.2 shows; Arabic uses the same steps in Arabic words with Western digits
  (FR-004).

### Session 2026-12-03 (Maro, plan)

- Q: Cancelling the push address needs a connection; offline, the cancel fails and the old
  address stays valid. What does an offline sign-out promise? → A: **The app retries the cancel
  and the gap is accepted.** While signed out with a cancel still pending, the app retries it when
  it starts, returns from the background and gets its connection back, and drops any push that
  arrives while it is open. Pushes stop once the phone is back online and the app has run once;
  until then a push can still show while the app is in the background or closed (FR-028, SC-005).
- Q: May the plan use the sign-out request (body: the push address)? → A: **Yes**: CLAUDE.md §15
  row 008 lists `Auth/logout` (status-only edit, approved 2026-12-03).
- Captured on the dev server the same day (plan research R1): the list answers `data: []` for a
  new student and still does after an application is sent (sending one creates no notification);
  a nonexistent identifier is refused; sign-out still answers with the redirect, with either body.
  The shape of one notification is not captured yet (plan, PROVISIONAL).

### Resolved from the brief, the designs and earlier captures (2026-12-03)

- **The only entry point is the bell on Explore** (N.5; spec 005 FR-031). Notifications is not a
  tab. It opens over the tabs with a back arrow (N.2). 008 replaces the signed-in placeholder
  (N.1) and adds the unread badge to the bell, which spec 005 left without a dot. Guests keep G.6
  and never see a badge.
- **Times follow the design, not the brief's example.** The brief says "2 hours ago"; N.2 shows
  short relative times ("1h", "3h") and then the date ("12 Oct"). Where the spec and a frame
  disagree on a visual value, the frame wins (as in 007). The exact wording goes in the strings
  for Maro's review.
- **Grouping**: N.2 shows "New" (unread) then "Earlier" (read), each newest first. A row read
  during the visit keeps its place, with the read look, until the list next loads. It doesn't jump
  to "Earlier" under the student's finger.
- **No "Mark all as read"**: 5.4 and 7.6 had it, but the server has no endpoint for it (brief;
  notifications README).
- **One bell icon per row.** The frames' per-row icons are illustrative. Nothing in the reply or
  payload says what kind of notification it is, so every row uses the same bell until the server
  sends a type.
- **Texts are shown as the server sends them**, in whatever language they were written. The app
  doesn't translate them. A long text is shown in full, and the row grows.
- **The pre-prompt (N.6) follows the design**: once per phone, after the first successful sign-in
  **or account creation** (the brief says "after logging in"; account creation signs the student
  in, spec 003). A student who is already signed in when this version is installed sees it the
  next time Explore opens. On Android below 13 the phone has no question to ask: a phone with
  notifications on skips N.6, but one whose notifications are switched off in Settings gets N.6,
  and its "Turn on" opens the app's page in Settings (decision 22, Maro, 2026-12-14).
- **The system asks only once on some phones** (iOS, and Android after a second refusal). N.7's
  "Turn on" then opens the app's page in the phone's Settings, as 007's D.7 does for the camera.
- **Mark as read offline** isn't queued (007 queues nothing offline either). The row rolls back to
  unread and the offline message shows with Retry.
- **The badge** shows the unread count, "9+" above 9, and nothing at 0 (N.5).
- **A push while the app is open** shows N.8 over the current screen for a few seconds, except on
  the notifications list itself, which refreshes and shows the new row instead. When several
  arrive together, the newest banner replaces the one on screen; the list and badge count all of
  them. Pushes received in the background or while the app is closed each show on their own in
  the phone's notification area (N.9).
- **Pushes that arrive while the app is in the background or closed are shown by the phone, not
  the app**, so the app can't hide one afterwards. "No pushes after sign-out" and "no pushes for
  another student" therefore depend on this phone's push address being cancelled at sign-out (FR-028),
  not on filtering pushes as they arrive.

## Design Sources

The exports below are the source of truth for every screen in this spec. Where this spec and an
export disagree on a visual value, the export wins, except where CLAUDE.md, accessibility rules or a
decision above overrides it (the per-row icons, and N.2's frame drawn with "Mark all read" removed).

| Screen | Exports (EN and AR, 402 × 874) |
| --- | --- |
| Notes | `docs/design/notifications/README.md` |
| Source file | `docs/design/notifications/Notifications Screens.dc.html` |
| N.2 Notifications (list) | `docs/design/notifications/en/N2-notifications-list.png`, `ar/…` |
| N.3 Opened from a push (highlighted) | `docs/design/notifications/en/N3-notifications-highlighted.png`, `ar/…` |
| N.4 Empty | `docs/design/notifications/en/N4-notifications-empty.png`, `ar/…` |
| N.5 Unread badge on the Explore bell | `docs/design/notifications/en/N5-unread-badge.png`, `ar/…` |
| N.6 Permission pre-prompt (sheet) | `docs/design/notifications/en/N6-permission-pre-prompt.png`, `ar/…` |
| N.7 Notifications turned off (banner on the list) | `docs/design/notifications/en/N7-notifications-off.png`, `ar/…` |
| N.8 Push while the app is open (banner) | `docs/design/notifications/en/N8-in-app-banner.png`, `ar/…` |
| N.9 Push on the lock screen | `docs/design/notifications/en/N9-lock-screen-push.png`, `ar/…` |
| N.10 / N.11 / N.12 Loading / error / offline | `docs/design/notifications/en/N10-notifications-loading.png`, `N11-notifications-error.png`, `N12-notifications-offline.png`, `ar/…` |
| N.13 Mark as read refused (rolled back) | `docs/design/notifications/en/N13-mark-read-failed.png`, `ar/…` |
| G.6 Notifications · guest | `docs/design/guest/` (spec 005, reused) |
| A.10 Session expired | `docs/design/auth/` (spec 003, reused) |
| N.1 Placeholder (signed in) | replaced by N.2–N.4 and N.10–N.12 in this spec |

N.2–N.13 were drawn by Claude on 2026-12-03 from UI v2 · 1a (5.4, 5.5, 7.6, 4.3's notifications
card), A.12's sheet and the design tokens. They are not Claude Design exports, and Maro reviews
them before release (see Dependencies). Their titles, texts and times are illustrative.

## User Scenarios & Testing *(mandatory)*

A **notification** is a message Abeer Education sends to one student: a title, a text, the time it
was sent, and whether the student has read it. The list is read from the server each time; the
phone keeps no copy. A **push** is the same message delivered to the phone by the system, so it can
arrive while the app is closed. The phone's **push address** is what the server needs to send a
push to this phone.

### User Story 1 - See my notifications (Priority: P1)

A signed-in student taps the bell on Explore and sees their notifications (N.2), unread ones first
under "New", then the rest under "Earlier", each group newest first. Each row has a title, the
text, and a short time ("1h", then the date). Unread rows stand out: tinted background, bold title,
dot. Placeholders show while loading (N.10); pulling down refreshes; with none, N.4 shows; on error
N.11 and without a connection N.12 offer Try again.

**Why this priority**: The list is the history every other story depends on: pushes open it, the
badge counts it, and it still works when pushes are off.

**Independent Test**: With a test student who has notifications on the dev server (some read, some
unread), open the bell: unread under "New", read under "Earlier", newest first, times in the
active language. Pull down: the list reloads. With a student who has none: N.4. Turn off the
connection and reopen: N.12.

**Acceptance Scenarios**:

1. **Given** a signed-in student with notifications, **When** they tap the bell, **Then** N.10
   shows while loading and N.2 lists every notification: unread under "New", read under
   "Earlier", newest first in each group.
2. **Given** the list is open, **When** the student pulls down, **Then** the list reloads, and new
   notifications appear in their place.
2a. **Given** three of the app's pushes are in the phone's notification area, **When** the
   student opens the list, **Then** all three leave the notification area, and their
   notifications are still unread in the list.
3. **Given** a student with no notifications, **When** they open the list, **Then** N.4 shows.
4. **Given** the server fails, **When** the list loads, **Then** N.11 shows with Try again, which
   reloads.
5. **Given** no connection, **When** the list loads, **Then** N.12 shows with Try again.
6. **Given** notifications sent 30 seconds, 5 minutes, 3 hours, 30 hours and 3 weeks ago, **When**
   the list shows, **Then** they read "Now", "5m", "3h" and then the dates, in the active
   language, with Western digits in both languages.
7. **Given** a long Arabic text and the app in English (or the reverse), **When** the list shows,
   **Then** the full text shows in its own direction and the row grows to fit.

---

### User Story 2 - Mark a notification as read (Priority: P1)

Tapping an unread row marks it read on the server. Its unread look and the badge change at once.
If the server refuses, the row and the badge go back, and N.13's message offers Retry. Tapping a
read row does nothing. There is no "mark all as read".

**Why this priority**: Without it the badge never goes down and stops meaning anything.

**Independent Test**: Tap an unread row: its tint and dot go and the count drops by one; reopen the
list: still read. With the server refusing (or the connection off), tap one: it goes back to unread
and the message shows; Retry marks it read.

**Acceptance Scenarios**:

1. **Given** an unread row, **When** the student taps it, **Then** it shows as read and the badge
   drops by one at once, and the server records it as read.
2. **Given** the server refuses, **When** the student taps an unread row, **Then** the row and the
   badge return to unread and N.13's message shows with Retry.
3. **Given** no connection, **When** the student taps an unread row, **Then** the row stays (or
   returns to) unread and the offline message shows with Retry; nothing is sent later on its own.
4. **Given** a read row, **When** the student taps it, **Then** nothing is sent and nothing
   changes.
5. **Given** a row read during this visit, **When** it changes to read, **Then** it keeps its place
   until the list next loads, when it moves to "Earlier".

---

### User Story 3 - Unread badge on the bell (Priority: P1)

The bell on Explore shows how many unread notifications the student has (N.5): the number, "9+"
above 9, nothing at 0. It updates when the app opens, when the student comes back to it, when a
push arrives, and when they read a notification. Guests see no badge.

**Why this priority**: The badge is how a student without pushes (permission off, or a push
missed) learns something happened.

**Independent Test**: With 3 unread on the server, open the app: "3" on the bell. Read one: "2" on
the bell after going back. Send a new notification while the app is in the background, then
return: "3". As a guest: no badge.

**Acceptance Scenarios**:

1. **Given** a signed-in student with 3 unread, **When** the app opens, **Then** the bell shows
   "3".
2. **Given** 12 unread, **When** the badge shows, **Then** it reads "9+".
3. **Given** the student reads one, **When** they return to Explore, **Then** the badge shows one
   less.
4. **Given** the app was in the background and a notification arrived, **When** the student
   returns to the app, **Then** the badge counts it.
5. **Given** the count can't be loaded (offline, error), **When** Explore shows, **Then** the bell
   keeps its last known count, or none, and no error shows on Explore.
6. **Given** a guest, or a student who just signed out, **When** Explore shows, **Then** the bell has
   no badge.

---

### User Story 4 - Asked at the right moment (Priority: P2)

After their first successful sign-in or account creation on this phone, the student sees the
pre-prompt sheet on Explore (N.6), explaining what they'll be told about. "Turn on notifications"
opens the system's own question; "Not now" closes the sheet. N.6 shows once per phone. While
notifications are off, the list shows N.7's banner; its "Turn on" asks the system again, or opens
the app's page in Settings when the system won't ask again. The app works the same either way.

**Why this priority**: Without permission no push can be seen, but asking on first launch, before
the student has a reason, is refused more often and can't be asked again on some phones.

**Independent Test**: Fresh install, sign in: N.6 on Explore. "Not now": sheet closes, no system
question; open the list: N.7. "Turn on": system question; allow: N.7 is gone. Sign out and in
again: N.6 doesn't show again.

**Acceptance Scenarios**:

1. **Given** a fresh install, **When** the app first opens, **Then** no permission question
   shows, before or after onboarding, and not to a guest.
2. **Given** the first successful sign-in or account creation on this phone, **When** Explore
   shows, **Then** N.6 opens.
2a. **Given** a guest signs in from the apply form and returns to it, **When** they finish or leave
   the form, **Then** N.6 doesn't show over the form or the Sent screen, and opens the next time
   Explore shows.
3. **Given** N.6, **When** the student taps "Turn on notifications", **Then** the system question
   shows; whatever they answer, they stay on Explore.
4. **Given** N.6, **When** the student taps "Not now" or closes the sheet, **Then** no system
   question shows and N.6 doesn't show again on this phone.
5. **Given** notifications are off for the app, **When** the student opens the list, **Then** N.7's
   banner shows above the list; with them on, it doesn't.
6. **Given** N.7 and a phone that can still ask, **When** the student taps "Turn on", **Then** the
   system question shows; when it can't ask again, the app's page in Settings opens. On return,
   the banner shows or hides to match.
7. **Given** the student refused, **When** they use any part of the app, **Then** everything works
   as before, including the list and the badge.
8. **Given** a phone that shows notifications without asking, **When** the student signs in,
   **Then** N.6 doesn't show.

---

### User Story 5 - Receive a push (Priority: P1)

When Abeer Education sends the student a notification, it arrives as a push on their phone while
the app is in the background or closed (N.9), with its title and text. While the app is open, it
shows as N.8's banner over the current screen for a few seconds, and the badge (and the list, if
open) update.

**Why this priority**: Applications take weeks; the push is what brings the student back at the
right moment, without opening the app every day.

**Independent Test**: On a dev build signed in as a test student, send a notification from the
backend (or a test push): app closed → it shows in the phone's notification area; app in the
background → same; app open on Explore → N.8, then the badge counts it; app open on the list → the
new row appears at the top of "New".

**Acceptance Scenarios**:

1. **Given** the app is closed or in the background and permission is on, **When** a push is sent
   to the signed-in student, **Then** it shows in the phone's notification area with its title and
   text.
2. **Given** the app is open on any screen except the list, **When** a push arrives, **Then** N.8
   shows for about 4 seconds and the badge updates.
3. **Given** the list is open, **When** a push arrives, **Then** the list refreshes and the new
   notification appears under "New"; no banner shows.
4. **Given** several pushes arrive at once with the app closed, **When** the student looks,
   **Then** each shows in the notification area; with the app open, the newest banner shows and
   the badge counts all of them.
5. **Given** permission is off, **When** a push is sent, **Then** nothing shows outside the app,
   and the notification is still in the list and counted by the badge the next time the app
   opens.

---

### User Story 6 - Tap a push (Priority: P1)

Tapping a push (app closed, in the background, or N.8 while it's open) always opens the
notifications list. When the push says which notification it is, that row is outlined (N.3) and
marked read once the list has loaded; if it isn't in the list yet, the list reloads first. A
student whose session ended signs in first and then lands on the list.

**Why this priority**: The tap is where the push pays off; landing anywhere else breaks the
student's trust in it.

**Independent Test**: Send a notification; with the app closed tap it: the app opens on the list
with that row outlined and read. Repeat with the app in the background, and with N.8. Let the
session expire, then tap a push: sign-in, then the list.

**Acceptance Scenarios**:

1. **Given** the app is closed, **When** the student taps a push, **Then** the app opens on the
   list (back returns to Explore), the tapped notification is outlined and is marked read.
2. **Given** the app is in the background or open (N.8), **When** the student taps the push or the
   banner, **Then** the list opens with that notification outlined and marked read.
3. **Given** a push for a notification the list doesn't have yet, **When** it's tapped, **Then**
   the list reloads, then outlines it.
4. **Given** a push that doesn't say which notification it is, or one the reloaded list still
   doesn't have, **When** it's tapped, **Then** the list opens with nothing outlined and nothing
   marked read.
5. **Given** the student's session has ended, **When** they tap a push, **Then** sign-in shows
   first, and after signing in the list opens; the notification is outlined only if it belongs to
   the student who signed in.
6. **Given** the outlined notification is marked read and the server refuses, **When** the list
   shows, **Then** it follows User Story 2 (rollback, message, Retry).

---

### User Story 7 - Pushes follow my account (Priority: P1)

Pushes reach only the signed-in student's phone. After the student signs out, this phone stops
receiving their pushes, and their notifications already on screen are cleared. Guests receive no
pushes and see G.6 on the bell. When another student signs in on the same phone, they never receive
the previous student's pushes.

**Why this priority**: Notifications mention applications and documents; showing them to the wrong
person is a privacy failure.

**Independent Test**: Signed in as student A, send A a notification: it arrives. Sign out; send A
another: nothing shows on this phone. Sign in as B; send A one more: nothing shows; send B one: it
arrives. As a guest: no pushes; the bell opens G.6.

**Acceptance Scenarios**:

1. **Given** a signed-in student, **When** they sign out, **Then** pushes sent to them afterwards
   don't show on this phone. After a sign-out without a connection, this holds once the phone is
   back online and the app has been opened or brought back once (FR-028).
2. **Given** a student signs out, **When** the sign-out finishes, **Then** their notifications
   already in the phone's notification area are removed.
3. **Given** student A signed out and student B signs in on the same phone, **When** a push is sent
   to A, **Then** it doesn't show on this phone; pushes to B do.
4. **Given** a guest, **When** they tap the bell, **Then** G.6 shows, as in spec 005; no badge, no
   pre-prompt, no pushes.
5. **Given** the session expires while the list is open, **When** a request answers that it has
   expired, **Then** spec 003's flow runs (A.10, sign-in).

---

### User Story 8 - Keep my push address current (Priority: P2)

When a student signs in, the app sends this phone's push address to the server, so pushes can
reach it. When the address changes while they stay signed in, or wasn't ready at sign-in, the app
sends it with the next sign-in, and through the backend's update endpoint once one exists
(FR-027). If the address isn't ready or the server can't be reached, signing in still works.

**Why this priority**: The address is required for any push, but sending it is invisible to the
student and must never get in their way.

**Independent Test**: Sign in on a dev build: the sign-in request carries the push address (checked
without printing it); a backend test push then arrives. Sign in with the address unavailable (e.g.
the phone can't reach the push service): sign-in works; the address is sent at the next
opportunity (FR-027).

**Acceptance Scenarios**:

1. **Given** the phone has a push address, **When** the student signs in (including right after
   creating an account), **Then** the address goes to the server with the sign-in.
2. **Given** the address isn't available yet, **When** the student signs in, **Then** sign-in works
   as before, with no message and no more than 3 seconds' extra delay (SC-006).
3. **Given** the address changes while the student stays signed in, **When** the app learns of it,
   **Then** the app keeps it and sends it with the next sign-in (or through the backend's update
   endpoint, once one exists).

---

### Edge Cases

- **No connection**: the list shows N.12; mark as read rolls back with the offline message and
  Retry; the badge keeps its last count; signing out still works, and pushes stop once the
  phone is back online and the app has run once (FR-028). Nothing crashes.
- **A push for a notification not in the list yet**: the list reloads first, then outlines it
  (User Story 6).
- **Several pushes at once**: each shows in the notification area; in the app the newest banner
  replaces the current one; tapping any opens the list with that one outlined.
- **A push after sign-out, or meant for a previous student on a shared phone**: not shown, because
  this phone's push address was cancelled at sign-out (FR-028). A push that does arrive while no
  student is signed in (FR-031) and is tapped leads to sign-in; it is outlined and marked read only
  if it is in the list of the student who signed in (FR-026a), and the list never shows another
  student's notifications.
- **A push while the app is open on the pre-prompt, a sheet or a dialog**: N.8 shows above it, and
  tapping it closes the sheet and opens the list.
- **A tap on a push while a form has unsaved input** (apply form, sign-in): the list opens on top;
  back returns to the form as it was.
- **The session expires** on the list, while marking read, or between a push and its tap: spec
  003's flow (A.10, sign-in), then the list.
- **The badge and the list disagree** (a notification read on another phone): the next load of
  either corrects both.
- **A notification with an empty title or text**: the row shows what it has; a row with neither
  isn't shown.
- **A server time with no time zone** (seen in 007's replies): read as the plan decides from the
  captured reply; a time in the future reads "Now" (FR-004).
- **Very many notifications**: the list scrolls; loading more pages is in scope only if the
  captured reply is paged.
- **Text scale 1.3, Arabic (RTL) and a 360 × 640 phone**: every screen and the badge fit without
  overflow; the "9+" badge stays readable; English text inside an Arabic list keeps its own
  direction.
- **Permission changed in Settings while the app is in the background**: N.7 shows or hides when
  the list is next shown.
- **Release builds**: no push address, notification title, text or payload appears in a log line
  or crash report (CLAUDE.md §6–§7).
- **The app reinstalled or its data cleared**: N.6 shows again after the next sign-in (once per
  installation).

## Requirements *(mandatory)*

### Functional Requirements

**List**

- **FR-001**: For a signed-in student, the bell on Explore MUST open the notifications list (N.2),
  replacing spec 005's placeholder (N.1). For a guest it MUST keep opening G.6.
- **FR-002**: The list MUST show the student's notifications from the server in two groups:
  unread ("New") then read ("Earlier"), each newest first. A group with no rows is not shown.
- **FR-003**: Each row MUST show the title, the full text and the time; unread rows MUST have the
  tinted background, bold title and dot of N.2; every row uses the same bell icon.
- **FR-004**: Each row's time MUST read "Now" when under a minute old, then minutes ("5m"), then
  hours ("3h") until 24 hours, then the date ("12 Oct"; "12 Oct 2025" when not this year), in the
  active language with Western digits (N.2). A time in the future reads "Now". The Arabic words go
  in the strings for Maro's review.
- **FR-005**: The list MUST show N.10 while loading, N.4 when empty, N.11 on error and N.12
  without a connection, each with Try again where the frame has it, and MUST support pull to
  refresh.
- **FR-006**: Titles and texts MUST be shown as sent by the server, in their own direction; the
  app MUST NOT translate or cut them.
- **FR-007**: The list MUST be read from the server on each visit and pull; the phone MUST NOT keep
  a copy after the app closes or the student signs out.
- **FR-007a**: When a signed-in student opens the list (from the bell, a push or N.8), the app MUST
  remove all of its pushes from the phone's notification area. Their notifications stay unread
  in the list until tapped (or outlined from a push, FR-025). Pushes arriving while the list is
  open don't reach the notification area (FR-023).

**Mark as read**

- **FR-008**: Tapping an unread row MUST mark it read on the server, and MUST change the row's look
  and the badge immediately.
- **FR-009**: If the server refuses or can't be reached, the row and the badge MUST return to
  unread and N.13's message MUST show (the offline wording without a connection), with Retry
  marking it again. Nothing is queued for later.
- **FR-010**: Tapping a read row MUST NOT send anything.
- **FR-011**: A row read during a visit MUST keep its place until the list next loads.
- **FR-012**: The app MUST NOT offer "mark all as read".

**Badge**

- **FR-013**: For a signed-in student, the bell on Explore MUST show the number of unread
  notifications (N.5): "1"–"9", "9+" above 9, nothing at 0.
- **FR-014**: The count MUST be refreshed when the app opens, when it returns from the background,
  after a sign-in, when a push arrives, and when a notification is read in the app.
- **FR-015**: When the count can't be loaded, the bell MUST keep the last known count (or none)
  and Explore MUST NOT show an error.
- **FR-016**: Guests MUST see no badge; signing out MUST remove it at once.
- **FR-016a**: The unread count MUST show only on the bell. The app MUST NOT set a number on its
  home-screen icon; any dot the phone itself adds while a push is in the notification area is the
  phone's own behaviour.

**Permission**

- **FR-017**: The app MUST NOT ask for notification permission on first launch, during onboarding
  or as a guest.
- **FR-018**: After the first successful sign-in or account creation on this phone (or, for a
  student already signed in when this version is installed), the app MUST show N.6 the next time
  Explore shows, once per installation, before the system's question, unless the phone shows
  notifications without asking or permission is already on. N.6 MUST NOT open over any other
  screen: a sign-in that returns to another screen (the apply form, Saved, a programme) waits
  until the student reaches Explore.
- **FR-019**: "Turn on notifications" MUST open the system's question; "Not now" and closing the
  sheet MUST NOT. Either way N.6 MUST NOT show again on this phone.
- **FR-020**: While notifications are off for the app, the list MUST show N.7's banner. "Turn on"
  MUST ask the system again when it can, and otherwise open the app's page in the phone's
  Settings. The banner MUST reflect the current setting each time the list shows.
- **FR-021**: Refusing permission MUST NOT change any other part of the app.

**Receiving and tapping pushes**

- **FR-022**: With the app in the background or closed and permission on, a push sent to the
  signed-in student MUST show in the phone's notification area with its title and text (N.9).
- **FR-023**: With the app open, a push MUST NOT go to the phone's notification area; it MUST
  show N.8 over the current screen for about 4 seconds (or until swiped away)
  (the newest replacing an earlier one), update the badge, and refresh the list if it's open; on
  the list itself, no banner shows.
- **FR-024**: Tapping a push or N.8 MUST open the notifications list, from any app state (closed,
  background, open). Back MUST return to where the student was, or to Explore when the app was
  closed.
- **FR-025**: When the push says which notification it is, the list MUST outline it (N.3) and mark
  it read once loaded, reloading first if it isn't in the list. When it doesn't, or the
  notification still isn't found, the list opens with nothing outlined.
- **FR-026**: When no student is signed in, tapping a push MUST lead to sign-in, then to the list;
  the notification is outlined only if it belongs to the student who signed in.
- **FR-026a**: A notification "belongs to" the signed-in student when its identifier is in their
  list as loaded from the server. The app MUST NOT outline or mark read an identifier that isn't
  in the current list (a leftover push from another student must never change their
  notifications).

**Push address and account**

- **FR-027**: On every sign-in (including the one after account creation), the app MUST send this
  phone's push address with the sign-in when it has one. Sign-in MUST NOT wait more than a few
  seconds for it (SC-006) or fail without it. When the address changes while the student stays
  signed in, or wasn't ready at sign-in, the app MUST send it with the next sign-in. Once the
  backend provides a way to update it while signed in (and CLAUDE.md §15 lists it), the app MUST
  send a changed address that way too, without waiting for a sign-in, and MUST retry it later
  (at the next app open) when the server can't be reached. Until then, a changed address may
  leave the phone without pushes until the next sign-in (at most 7 days).
- **FR-028**: When a student signs out, the app MUST cancel this phone's push address on the phone
  itself, so pushes sent to it afterwards no longer reach this phone, whether or not the server
  is told. Without a connection the cancel can't finish: the app MUST keep it pending and retry
  it when it starts, returns from the background and gets its connection back, until it
  succeeds, and MUST drop any push that arrives while it is open and no student is signed in.
  The app MUST also remove that student's notifications from the phone's notification area.
- **FR-029**: At sign-out, the app MUST send this phone's push address (as it was before being
  cancelled) as the sign-out request's body, which spec 003 sends empty, so the server can forget
  it. The request stays fire-and-forget: its answer, or its failure, never delays or blocks the
  sign-out. Whether the server forgets the address is captured and confirmed with the backend
  before release (today the request is redirected to the website's login, spec 003).
- **FR-030**: Every sign-in MUST use a fresh push address (not one used by an earlier session),
  so pushes to any earlier student can't reach this phone, even if the server still holds the old
  address. The app doesn't need to remember who signed in before.
- **FR-031**: When a session expires (no sign-out), the app MUST NOT cancel the push address:
  that student's pushes keep arriving on this phone until someone signs out or another student
  signs in (FR-030). Tapping one leads to sign-in, then the list (FR-026).
- **FR-032**: The app MUST NOT send a push address for a guest, and guests MUST NOT see a
  pre-prompt or badge.

**Privacy, errors and quality**

- **FR-033**: Push addresses, notification titles, texts and push contents MUST NOT appear in any
  log line or crash report (CLAUDE.md §6–§7); only their absence or presence and failure kinds may
  be logged.
- **FR-034**: Server and network failures MUST show localized messages from the app; raw server
  text MUST NOT be shown (notification titles and texts are content, not error messages).
- **FR-035**: Every screen and state in this spec MUST match its frame in English and Arabic (RTL),
  fit at text scale 1.3 on a 360 × 640 phone, have 48 × 48 tap targets and screen-reader labels
  (the badge reads as "{n} unread notifications").
- **FR-036**: Every reply the app reads (the list, marking read, sign-in with the push address,
  sign-out, the push contents) MUST be built from a real captured reply (Dependencies); anything
  built before its capture MUST be marked provisional and blocks release.

### Key Entities

- **Notification**: one message to one student: an identifier, a title, a text, when it was sent,
  and read or unread. Belongs to the signed-in student; not kept on the phone.
- **Push**: the delivery of a notification to the phone: a title and a text to show, and, when the
  server sends it, the notification's identifier (to outline and mark it read).
- **Unread count**: the number of unread notifications for the signed-in student, shown on the
  bell. Derived from the list.
- **Push address**: what the server needs to reach this phone. Belongs to this installation, sent
  with a sign-in, cancelled at sign-out.
- **Pre-prompt shown**: whether N.6 has been shown on this installation (not personal data).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A signed-in student sees their notifications within 3 seconds of tapping the bell on
  a normal connection, and the badge on Explore matches the number of unread rows in 100% of
  checks.
- **SC-002**: In 100% of mark-as-read tests, the row and the badge change in under half a second
  of the tap, and every refused or offline attempt returns to unread with a message.
- **SC-003**: On real Android and iPhone devices (dev build), 100% of test pushes sent with the app
  closed, in the background and open are shown, and in 100% of taps the list opens with the
  notification outlined when the push identifies it.
- **SC-004**: 0 permission questions are shown before the student's first sign-in; declining
  leaves 100% of the app's features usable.
- **SC-005**: After sign-out, 0 of the test pushes sent to that student are shown on the phone,
  including after another student signs in. After a sign-out without a connection, 0 are shown
  once the phone is back online and the app has been opened (or brought back) once.
- **SC-006**: Signing in takes no more than 3 seconds longer than in spec 003 when the push address
  is slow or unavailable, and never fails because of it.
- **SC-007**: Every state in this spec (list, empty, loading, error, offline, highlighted, badge,
  pre-prompt, turned off, banner, mark-read failed, guest) can be reached and matches its frame
  in English and Arabic, at text scale 1.3 on a 360 × 640 phone.
- **SC-008**: No push address, notification title, text or push content appears in any log line or
  crash report in release builds.

## Assumptions

- The list comes from the student's notifications request and covers all of their notifications
  (not paged); the capture confirms it. There is no separate unread-count request, so the badge
  comes from the list.
- Marking one notification read uses its identifier from the list. Marking an already read one is
  harmless; the capture confirms.
- Notifications are created by Abeer Education's back office or by server events (which ones is
  asked in the backend note). The app never creates them, and doesn't use back-office endpoints.
- The push carries the title and text to show, already in the student's language, and the
  notification's identifier when the backend includes it (proposed in the 2026-12-01 backend note).
  Without the identifier, taps still open the list (FR-025).
- Server times may come without a time zone (as in 007); the plan decides how they are read from
  the capture.
- The phone can get a push address without notification permission, so the address is sent at
  sign-in even before N.6.
- The pre-prompt flag is per installation, not per student: the system permission is per app on the
  phone.
- Dev builds use the dev push project and prod builds the prod project, so a test push from the
  dev server never reaches a real student (set up 2026-12-01).
- The relative-time wording and the new strings (badge label, banner, offline and refused messages)
  are reviewed by Maro with the frames.

## Dependencies

- **Real API responses before building** (CLAUDE.md §5): captured on the dev server with a test
  account Maro approves (his or a new throwaway), with a write budget he sets:
  - the notifications list: empty, with read and unread items, without a session, and on prod
    without a session (read-only);
  - marking read: own unread, own already read, a nonexistent identifier, without a session (never
    another student's identifier unless Maro approves);
  - sign-in carrying a push address (and what it answers), and sign-out with a push address in its
    body;
  - a **real push payload** from the backend (the fields the app reads, the identifier, the
    language), on Android and iPhone.
- **Notifications on the dev server**: a throwaway student has none. Maro or the backend team must
  create some (read and unread, long English and Arabic texts) for the captures and device checks,
  or say which server event creates one.
- **Backend answers** to the 2026-12-01 note: how the push address is stored (per phone or per
  account), updating it while signed in (FR-027), forgetting it at sign-out (FR-029), the payload
  and its identifier, which events send a push, and when the dev server can send a test push.
- **iPhone pushes**: the Apple push key must be uploaded to both push projects (Maro, needs the
  Apple Developer account), and an iPhone check needs a Mac or a real iPhone; neither is available
  on Linux. The iPhone acceptance lines block release, as in specs 001–007.
- **Push projects**: dev and prod were created on 2026-12-01; their phone config files wait outside
  the repo and are added by this spec (CLAUDE.md §7, per flavor). Changing the projects needs Maro.
- **Packages** (plan, Maro's approval): the push and local notification packages listed in CLAUDE.md
  §3 enter `pubspec.yaml` with this spec; anything else (for example a permission or settings
  helper) is proposed in the plan.
- **Spec 003's sign-out sequence changes**: today it clears the session, then sends the sign-out
  request with an empty body, fire-and-forget. This spec adds cancelling the push address and
  clearing the notification area (FR-028), and puts the push address in the body (FR-029). The plan records it as
  a change to 003's flow and contract, as 007 did for its contract changes. Sign-in (003) also
  changes: a fresh push address with every sign-in (FR-027, FR-030).
- **App-wide state**: the badge and push handling live across screens, beyond the two global blocs
  CLAUDE.md §4 allows. The plan proposes how, for Maro's decision.
- **CLAUDE.md**: §15 row 008 lists `Notifications/GetNotifications`, `ReadNotification` and
  `Auth/login` (`deviceToken`). The row gains `Auth/logout` (the push address in its body,
  FR-029, decided 2026-12-03), and later the backend's update endpoint (FR-027) when it exists;
  each row change needs Maro's approval.
- **Frame review**: Maro reviews the Claude-drawn N.2–N.13 frames and the new strings before
  release, with the departures above (no per-row icons, no "Mark all read").
- **Specs 002–007**: Explore's bell and header, G.6, the sign-in flow and its return path, the
  session-expired flow (A.10), sign-out (003), the App* components and the permission-to-Settings
  pattern (007 D.7) are reused. Branched from `dev` after spec 007's merge.

## Out of Scope

- Opening a specific screen from a notification (always the list in V1).
- Notification settings per category, deleting notifications, "mark all as read".
- An unread number on the app's home-screen icon (the bell only; Clarifications).
- Rich media (images, buttons) in pushes; a type-specific icon per row.
- Marketing or any pushes to guests.
- Notifications kept on the phone for offline reading, or marking read offline for later.
- Translating notification texts.
- Social sign-in and agent users (V2).
