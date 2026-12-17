# What the Apply Uni release still needs from the backend team

From: the Apply Uni mobile app team. Date: 2026-12-16.

We are preparing the first store release (version 1.0). This note lists what we still need from you
for it. It adds to our earlier notes and does not replace them: the merged note of 2026-12-14
(items 1 to 18, called "the merged note" below) and the documents note of 2026-11-25, updated
2026-11-29 (requests 1 to 12, called "the documents note"). The checks were made on the dev server
with throwaway student accounts and specimen files (no real documents). On prod we only sent
read-only requests without a session. No personal data, tokens or addresses are written here.

Each item says why we ask and what answer we need. Items marked **blocks release** must be answered
before the app goes to the stores.

| # | Topic | Blocks release |
| --- | --- | --- |
| 1 | Flag the prod demo and test accounts | yes |
| 2 | What `Auth/remove-account` removes and keeps | yes |
| 3 | Uploaded documents readable by anyone with the storage id | decided by the app owner |
| 4 | Merged note items 1, 5, 6, 11 and 12 | yes |
| 5 | Prod `Documents/*` and the application refusal | yes |
| 6 | Time zone of notification `createdAt` (merged note item 2) | yes |
| 7 | The sign-in user record that deletion does not remove | yes |

## 1. Flag the prod demo and test accounts

**Why.** The store reviewers (Apple and Google) need a working student account on prod to open the
app. We will create two review accounts, named "ApplyUni Review" and "ApplyUni Review Two", and one
throwaway account that we create and delete during our prod checks. They will hold specimen data
only (a specimen passport, one attachment, one application, two saved programmes). We do not want
these to be mistaken for real students in your back office or to reach a real university.

**What we need.** Before any of these accounts is used for a write, please mark all three as test
accounts on your side (and tell us how, so we know it worked), so that nobody in the back office
processes their application. We will send you the exact account names privately once they exist,
and will wait for your confirmation before we write anything on prod.

Blocks release: yes (nothing is written on prod until this is done).

## 2. What `Auth/remove-account` removes and keeps

**Why.** Apple and Google both require us to say, in the privacy policy and on a web page for
deletion requests, what is deleted when a student deletes their account, what is kept, and for how
long. We cannot write those pages without your answer. This is merged note item 14, which we first
marked as not blocking; it now blocks the store submission.

**What we need.** For a student who deletes their account, say for each of these whether it is
deleted at once, deleted later (and when), or kept (and for how long, and why):

- the student's profile (name, email, phone);
- applications already sent;
- uploaded documents, both the records and the stored files;
- saved programmes (wishlist);
- notifications;
- push addresses;
- anything else you keep (logs, back-office notes).

Please also confirm that for an account linked to Google or Apple you need nothing more from the app
when the account is deleted, and whether an email that was deleted can be used to register again.

Blocks release: yes.

## 3. Uploaded documents can be read by anyone who has the storage id

**What we checked (dev, 2026-12-16).** Two throwaway students, A and B. A uploaded one specimen
passport image.

- Through your own endpoint the file is private, as it should be: `GET Documents/file/{id}` answers
  401 without a session, 200 with the file's bytes for A, and 404 "Document not found." for B. B's
  `Documents/mine` does not list A's file.
- But `Documents/mine` also sends the phone the file's Google Drive id (`driveId`). With that id
  alone, **with no session and without signing in to Google**, Google Drive's public download link
  returned the exact bytes we uploaded, Drive's thumbnail link returned a picture of it, and Drive's
  view page opened and showed the stored file name. So the file is shared "anyone with the link" in
  Drive. The id is long and random (it cannot be guessed), but it is sent to every client in
  `Documents/mine` and it is held by the back office, so anyone who obtains it can read a passport.

This is the question from request 6 of the documents note ("who can open a file with that id"); this
is the answer for dev.

**What we need.**

1. Can the stored files be made private, for example shared only with the service account the API
   uses, and served to students only through `GET Documents/file/{id}` (which already checks the
   student)? Please tell us if that is planned and when.
2. Is prod's storage set up the same way, with files readable by anyone with the id? We have not
   uploaded anything on prod yet, so we do not know.
3. Can `Documents/mine` stop sending `driveId` to clients? The app never uses it.
4. Request 7 of the documents note is still open: when a new passport replaces the old one, is the
   old file deleted from storage?

Our app owner decides whether this blocks the release; we will tell you the decision. Please answer
this item first, because passports are sensitive.

## 4. Merged note items 1, 5, 6, 11 and 12 (still open)

These are the five items of the merged note of 2026-12-14 that we marked "Blocks release: yes", apart
from the time zone (item 6 below). Please answer them in your reply to that note; the short version
follows. The app can ship on its current reading of items 1, 5, 6 and 11 if they are late, but then
we would tell students that some notifications may not behave as designed, so a real answer is much
better. Item 12 cannot be accepted late.

- **Merged note 1: the success reply of `Notifications/ReadNotification`.** We have only seen the 400
  for an unknown id. We need the real reply for an own unread notification and for an own
  notification that is already read. Today the app treats any 2xx as success.
- **Merged note 5: the real push message.** We need the field names the backend really sends, whether
  `notification.title` and `notification.body` are in the student's language, and the notification
  id in `data`. We also need to know when dev can send a test push to a device token we give you.
- **Merged note 6: the application-status notification.** We need a real one (list item and push)
  with `contentType` 3 and `value` set to the application id, or the real meanings if different.
- **Merged note 11: the "students only" refusal.** We need the real reply (status and body) of
  `Auth/login`, `Auth/social-login` and `Auth/create` for an account that is not a student.
- **Merged note 12: prod behaves as dev.** Please confirm that prod behaves as dev for
  `Notifications/*`, `Auth/login` (`deviceToken`), `Auth/social-login`, `Auth/social-link`,
  `Auth/create` (`idToken`), `Auth/remove-account` and `ContactUs/PostContactUs`, and that prod
  accepts ID tokens from our prod Firebase project for Google and for Apple. We will capture the
  prod replies ourselves with the account from item 1, once it is flagged.

Blocks release: yes for item 12; items 1, 5, 6 and 11 are answered on our current reading if the
backend is late.

## 5. Prod `Documents/*`, and whether prod refuses an application without documents

**What we saw (prod, 2026-12-16, read-only, no session).** The routes `Documents/mine`,
`Documents/file/{id}`, `Application/mine` and `Application/{id}` exist on prod: each answers 401
without a session, not 404. Thank you. A made-up bearer token answers 401 `invalid_token`, as on dev.
We have not tried `Documents/upload` or `DELETE Documents/{id}` on prod, and nothing with an account.

**What we need.**

1. Please confirm that all four `Documents/*` endpoints (`upload`, `mine`, `DELETE {id}`,
   `file/{id}`) on prod behave as they do on dev: the same replies, the 15 MB limit, up to 10
   attachments, a single passport replaced in place, and 404 "Document not found." for another
   student's file.
2. Does prod refuse an application ("Required documents missing: Attachment, Passport. Upload them
   first.") until both documents are uploaded, as dev does? The app guides students through the
   documents step, so we need to know whether to expect it. This is request 3 of the documents note.
3. Please confirm that prod's `Application/apply` has the same contract as dev (one application per
   send, a department and one programme per university, `countryCode` from `Dropdowns/Countries`).
   `Dropdowns/Countries` also answers 401 without a session on prod; please confirm that is
   intended and that it lists the codes there as dev does.

Blocks release: yes (the release waits for the prod captures).

## 6. Time zone of notification `createdAt`

This is merged note item 2, repeated because it still blocks the release and the app cannot work
around it. `GET Notifications/GetNotifications` returns `createdAt` with no offset and no `Z`
(for example `2026-12-05T20:08:57.3674251`). At capture time it matched the server's Cairo clock
(+02:00).

**What we need.** In which time zone is it written? And can the API send an offset
(`2026-12-05T20:08:57+02:00`) or UTC with `Z`? Until we know, the app shows the time as written, and
a phone outside Egypt can show a wrong "3h ago". The same question applies to the application and
document dates (request 9 of the documents note).

Blocks release: yes.

## 7. The sign-in user record that deletion does not remove

**What we found.** The app uses Firebase Authentication only to get a Google or Apple ID token for
your endpoints. Signing in that way creates a user record in the Firebase Authentication project (the
sign-in provider, and the email and name the provider shared). Nothing deletes that record when the
student deletes their account with `Auth/remove-account`: the app signs out of Firebase on the phone,
but the record stays in the Firebase project.

**What we need.** Either:

1. confirm that the backend can delete the matching Firebase user when `Auth/remove-account` succeeds
   (we would then say in the privacy policy that it is removed with the account), or
2. tell us that you cannot or will not, and that it is acceptable to leave the record in place. In
   that case we must declare it in the privacy policy and the deletion page, and we need to know how
   long it stays and who can clean it up.

Blocks release: yes (the deletion page and the privacy answers depend on it).

## How to reply

Reply in this numbered list; one line per item is enough. For items 4 and 5, a real captured example
is the most useful; please remove any real user data from it. Thank you!
