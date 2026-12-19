# Note for the backend team: notifications and push (Apply Uni app)

> 2026-12-14: merged with the other spec's note into `docs/backend-note-2026-12-14.md`, which is the one to send. This file stays as the spec's record.

Written on 2026-12-03 while planning the app's notifications. It follows our note of 2026-12-01
("push notifications with Firebase"), whose questions are still open. We tested the dev server with
one throwaway student (specimen files, one application sent).

## What we found on dev (2026-12-03)

- `GET Notifications/GetNotifications` answers `{success:true, message:"", data:[]}` for a new
  student — and still `[]` after the student uploads both documents and sends an application. So
  sending an application creates no notification today.
- `POST Notifications/ReadNotification?id=…` with an id that doesn't exist answers **400**
  `"Notification not found"`. Both endpoints answer 401 without a session (prod's list too).
- `POST Auth/login` accepts `deviceToken` (same reply as without). We sent one dummy value,
  `devcheck-dummy-device-token-008`; it is **not** a real push address, so please ignore or delete
  it if your side stores it.
- `POST Auth/logout` still answers **302** to the website's login page, with an empty body and with
  a push address as its body: the request never reaches the API's session (we reported this on
  2026-10-26).

## What we need

1. **Test notifications on dev.** Please create 4–5 notifications for our test student (Maro sends
   you its email): some read and some unread, one long English text and one long Arabic text, and
   tell us how they are created (back office, an event). We capture one list reply and two
   mark-as-read replies from them; without them, the app's list is built on our guess of the fields.
2. **The fields of one notification** (if you can answer before item 1): names and types of the id,
   title, text, time and read flag; whether the time has a time zone.
3. **The reply to marking one read** (own unread, own already read).
4. **The push payload** (2026-12-01 note, §4): please include `data.notificationId` (the id in the
   list, as a string) in every push, and the title and text in the student's language in
   `notification`. Tell us when the dev server can send a test push.
5. **Forgetting a phone at sign-out**: the app now sends this phone's push address as the body of
   `Auth/logout` (a JSON string). Please make `Auth/logout` accept the app's bearer token (no
   redirect) and remove that address for the student. Until then, the app cancels the address on
   the phone itself, which already stops pushes to it.
6. **Updating the push address while signed in** (2026-12-01 note, §3 question 2): an endpoint such as
   `POST Notifications/device-token` with `{ deviceToken, platform }`. Until it exists, the app sends
   a changed address only with the next sign-in (up to 7 days later).
7. **One address per phone, not per account** (2026-12-01 note, §3): a new sign-in on a phone gets a
   new address from the app; please replace that phone's old one, and drop addresses FCM rejects
   (`UNREGISTERED`).

Thank you!
