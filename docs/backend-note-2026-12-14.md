# Questions for the backend team: notifications, push, sign-in and account (Apply Uni app)

From: the Apply Uni mobile app team. Date: 2026-12-14.

This note replaces our two earlier notes of 2026-12-03 (notifications and push) and 2026-12-10
(sign-in, account and status notifications), and it keeps the questions of our 2026-12-01 push note
that are still open. All the questions are here once, numbered, so you can answer in one go. All
checks were made on the dev server with throwaway student accounts. All example values below are
fake. Each item says what we saw, what we need, and whether it **blocks the store release** of the
app (yes/no). The API contract: https://system.abeereducation.com/swagger/index.html

| # | Topic | Blocks release |
| --- | --- | --- |
| 1 | Mark-read success reply | yes |
| 2 | Time zone of `createdAt` | yes |
| 3 | Meaning of `type`, `contentType`, `value` | no |
| 4 | Test notifications on dev (unread, long text, status) | no |
| 5 | Real push payload | yes |
| 6 | Application-status notification (list and push) | yes |
| 7 | `Auth/logout` and the push address | no |
| 8 | Updating the push address while signed in | no |
| 9 | One push address per phone; FCM `UNREGISTERED` | no |
| 10 | FCM tokens or Firebase Installation IDs | no |
| 11 | "Students only" refusal text | yes |
| 12 | Prod: same endpoints, captured with a prod account (incl. Apple, Google) | yes |
| 13 | `Auth/create` and `Auth/login` taking over 30 s | no |
| 14 | What `Auth/remove-account` deletes | no |
| 15 | `Auth/remove-account` with a refused token | no |
| 16 | `Auth/social-link` with a bearer token | no |
| 17 | `ContactUs/PostContactUs` for guests | no |
| 18 | The "Welcome" notification on each sign-in | no |

## Notifications

**1. Reply of `POST Notifications/ReadNotification?id=…` on success.**
We saw: with an id that does not exist it answers 400 `{"success":false,"message":"Notification not found","data":null}`.
We have not captured a success reply yet (we only have the 400 above). We assume a 200 like `{"success":true,"message":"","data":null}`.
We need: the real reply for (a) an own unread notification and (b) an own notification that is
already read. Please also confirm another student's id answers 400 or 404 and changes nothing.
Blocks release: yes (the app treats any 2xx as success until it sees the real reply).

**2. Time zone of `createdAt`.**
We saw: `GET Notifications/GetNotifications` returns `"createdAt": "2026-12-05T20:08:57.3674251"`.
It has no offset and no `Z`. At capture time the value matched the server's local clock in Cairo
(+02:00).
We need: (a) in which time zone is it written, and (b) can the API send an offset (ISO 8601 such as
`2026-12-05T20:08:57+02:00`) or UTC with `Z`? Until we know, the app shows the time as written, so
a phone outside Egypt can show a wrong "3h ago".
Blocks release: yes.

**3. Meaning of the item fields `type`, `contentType` and `value`.**
We saw, in one item:
`{"id":2,"title":"Welcome","content":"Example text","isRead":false,"type":1,"contentType":6,"value":"3f2a…-GUID","createdAt":"…"}`.
`value` looks like a GUID.
We need: the meaning of each field, the list of values for `type` and `contentType`, and what
`value` points to (for example the target to open when the student taps the item). Until we have it,
the app does not read these fields (it does not guess enum meanings).
Blocks release: no (item 6 is the one that blocks).

**4. Test notifications on dev.**
We saw: our one capture (2026-12-05) came from a "Welcome" notification created on sign-in. We have
no unread notification to test item 1, no long text, and no application-status notification.
We need, on a test student that we will name to you privately: 4 or 5 notifications, some read and
some unread, one with a long English text and one with a long Arabic text, and one application-status
notification as in item 6. Please also tell us how they are created (back office, an event).
Blocks release: no (it unblocks items 1 and 6).

## Push

**5. The real push payload.**
We saw: the backend sends no push yet, as far as we can tell. The app is built on our guess, tested
with pushes we sent ourselves from Firebase to the dev app:
`notification: { title, body }` and `data: { "notificationId": "2" }` (all `data` values are strings).
We need: the push the backend really sends, for any notification: the field names, whether
`notification.title` and `notification.body` are in the student's language, and the id of the
notification in `data` (we use `notificationId`, the same id as in the list, as a string). A push
with `data` only is not shown by the phone when the app is closed, so a `notification` block is
needed. Please tell us when the dev server can send a test push to a device token we give you.
Blocks release: yes.

**6. Application-status notification (list item and push).**
We saw: nothing yet. We built the tap target from the backend guide: when an application's status
changes, the app should open that application.
We need: for a status change, a push with a `notification` block (title and text in the student's
language) and these `data` values, all strings: `notificationId`, `contentType` = `"3"`, `value` =
the application id (an integer as text, for example `"123"`). The same `contentType` (3) and `value`
should be on the item in `Notifications/GetNotifications`. Please confirm these meanings, or send us
the real ones, and a real example on dev.
Blocks release: yes.

**7. `Auth/logout` and the push address.**
We saw: until 2026-12-05, `POST Auth/logout` with the bearer token answered **302** to the website's
login page, with an empty body (reported first on 2026-10-26). On 2026-12-14 it answered **200**
`{"success":true,"message":"…","data":true}`, so the redirect looks fixed, thank you. The app sends
this phone's push address as the body (a JSON string, for example `"<push address>"`). During tests
we also sent a dummy value in `Auth/login`'s `deviceToken` field; it is not a real address, please
ignore or delete it.
We need: confirm that `Auth/logout` now removes that address for the student (and what `data: true`
means). The app also cancels the address on the phone itself, which already stops pushes to that
phone.
Blocks release: no.

**8. Updating the push address while signed in.**
We saw: no endpoint. The address is sent only in `Auth/login`'s `deviceToken`, so a changed address
reaches the server at the next sign-in (the session lasts up to 7 days).
We need: tell us if you plan an endpoint such as `POST Notifications/device-token` with
`{ "deviceToken": "…", "platform": "android" }`, and its name when it exists.
Blocks release: no.

**9. One address per phone, not per account.**
We need: a new sign-in on a phone sends a new address; please replace that phone's old one for that
student and drop addresses that FCM rejects as `UNREGISTERED`. Please confirm how the server stores
addresses (per student, per phone, or both).
Blocks release: no.

**10. FCM registration tokens or Firebase Installation IDs.**
We saw: the new `firebase_messaging` (v17) deprecates FCM registration tokens (`getToken`) in
favour of Firebase Installation IDs with `register`. We keep sending the FCM token for now.
We need: confirm that the backend sends to FCM registration tokens (what we send today), and whether
it will, or can, accept the new Installation IDs. If it will change, tell us when.
Blocks release: no.

## Sign-in and account

**11. "Students only" refusal text for staff accounts.**
We saw: we have no staff account to test with. The app is for students only; it expects a refusal
when a staff (non-student) account signs in or registers, with the text from the backend guide.
We need: the real reply (status and body) of `Auth/login`, `Auth/social-login` and `Auth/create`
when the account is not a student, for example `{"success":false,"message":"…","data":null}`.
Blocks release: yes.

**12. Prod: the same endpoints, captured with a prod account.**
We saw: on prod, `GET Notifications/GetNotifications` answers 401 without a session; we checked
nothing else there. The Google/Apple sign-in, `Auth/remove-account`, `ContactUs/PostContactUs` and
the notification endpoints were captured on dev only.
We need: confirm that prod runs the same behaviour as dev for `Notifications/*`, `Auth/login`
(`deviceToken`), `Auth/social-login`, `Auth/social-link`, `Auth/create` (`idToken`),
`Auth/remove-account` and `ContactUs/PostContactUs`; that prod accepts ID tokens from our prod
Firebase project for Google and for Apple (iPhone); and a prod test account (or a date) so we can
capture the replies there. Apple sign-in could not be tested end to end yet (no iPhone run), so
please tell us if anything is needed on your side for it.
Blocks release: yes.

**13. `Auth/create` and `Auth/login` sometimes take over 30 seconds.**
We saw: both sometimes answer after more than 30 s (seen twice on `Auth/create`, and on login). The
app stopped waiting at 30 s and showed "taking too long", although the account was already created;
a retry is then refused as already registered. The app now waits up to 60 s for these requests. (`Auth/forgot-password` took 52 s earlier, and we
already wait 90 s there.)
We need: why it is slow (for example an email sent before the reply), and the longest time we
should plan for. Ideally the reply would not wait for the email.
Blocks release: no.

**14. What `Auth/remove-account` deletes.**
We need: confirm what is deleted or kept for the student: applications, uploaded documents, saved
items (wishlist), notifications, push addresses. Also confirm that for an account linked to Apple
the backend needs nothing from us (the app withdraws Apple's authorization on the phone).
Blocks release: no (the app's wording follows your answer).

**15. `Auth/remove-account` with a refused token.**
We saw: with a Google token of another account the reply is 400 `"Please sign in again to confirm
the deletion."` and nothing is deleted.
We need: confirm that every refused token (another account's, or one older than 5 minutes) answers
400, and whether the message differs between the two cases.
Blocks release: no.

**16. `Auth/social-link` with the student's bearer token.**
We saw: with a bearer and a free Google account it answers 200; with a Google account that belongs
to another user it answers 400 `"This social account is already linked to another user."`
We need: confirm the success reply is the same `LoggedIn` reply as without a session, and what it
answers when the account is already linked to the same student (without a session that is a 200
`LoggedIn`).
Blocks release: no (the owner ruled this not a blocker on 2026-12-12).

**17. `ContactUs/PostContactUs` for guests.**
We saw: it answers 401 without a session. The app shows a fallback for guests.
We need: tell us if guests may use it. If not, no change is needed.
Blocks release: no.

**18. The "Welcome" notification on each sign-in.**
We saw: since 2026-12-10 dev creates a notification titled "Welcome …" for each sign-in. We did not
ask for it.
We need: tell us if it stays, and if it will also exist on prod.
Blocks release: no.

## How to reply

Reply in this numbered list; one line per item is enough. For example:
`1. 200 {"success":true,"message":"","data":null} (also for an already read one)`;
`2. Cairo time, UTC+02:00, we will add the offset from <date>`;
`5/6. sample push JSON from dev`;
`11. 400 "Only students can use this app" (the exact text)`.
For items 3, 5, 6 and 11 a real captured example is the most useful; please remove any real user
data from it. Items marked "Blocks release: yes" (1, 2, 5, 6, 11, 12) are the ones we need before the
app goes to the stores. Thank you!
