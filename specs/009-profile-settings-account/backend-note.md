# Note for the backend team: sign-in, account and status notifications (Apply Uni app)

> 2026-12-14: merged with the other spec's note into `docs/backend-note-2026-12-14.md`, which is the one to send. This file stays as the spec's record.

Written on 2026-12-10 after building the app's profile, settings, Google/Apple sign-in and account
deletion (spec 009). It follows our notes on notifications (`specs/008-notifications/backend-note.md`).
All checks were made on the dev server with throwaway students.

## What we found on dev (2026-12-10)

- `Auth/create` and `Auth/login` sometimes take **over 30 seconds** to answer. The app gives up
  after 30 s and shows "taking too long", although the account may already have been created (a
  retry is then refused as already registered). Seen twice on `Auth/create`, and on login too.
- `Auth/social-login`, `Auth/social-link`, `Auth/create` with `idToken` and `Auth/remove-account`
  with a token work as in the backend guide for Google. We captured their replies
  (`RegistrationRequired`, `LinkRequired`, `LoggedIn`, wrong password, phone already used).
- `Auth/social-link` with the student's bearer token and a Google account that belongs to another
  user answers **400 "This social account is already linked to another user."** The app reads that
  as "linked to another account". With a bearer and a free Google account it answers 200.
- Dev now posts a notification titled "Welcome ..." for each sign-in (seen 2026-12-10). We did not
  ask for it; please tell us if it stays.

## What we need

1. **`Auth/remove-account` with a token of another account.** We saw 400 "Please sign in again to
   confirm the deletion." when the signed-in student sent another Google account's token, and
   nothing was deleted. Please confirm that every refused token (another account's, or one that is
   too old) answers 400, and tell us if the message is meant to differ between the two.
2. **`Auth/social-link` with a bearer.** Please confirm that the reply on success is the same
   `LoggedIn` reply as without a session, and what it answers when the Google account is already
   linked to the same student (without a session that is a 200 `LoggedIn`).
3. **Status notifications.** For an application status change, please send a push with a
   `notification` block (title and text in the student's language) and these `data` values, all as
   strings: `notificationId`, `contentType` = `"3"`, and `value` = the application id. The same
   `contentType` and `value` should be on the item in `Notifications/GetNotifications`. Without them
   the app opens the list only. A push with `data` only is not shown when the app is closed.
4. **Time limit.** Please look at why `Auth/create` and `Auth/login` can take over 30 s. If it is
   expected (for example an email being sent first), tell us the longest time to plan for.
5. **Still open from before:** the "students only" refusal text for staff accounts, what
   `remove-account` deletes (applications, documents, saved items, notifications), withdrawing
   Apple's authorization for deleted accounts linked to Apple, guest access to
   `ContactUs/PostContactUs`, and `Auth/logout` answering 302 (see the 008 note).

Thank you!
