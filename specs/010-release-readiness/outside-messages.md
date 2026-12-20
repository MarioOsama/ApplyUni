# Outside messages for the Apply Uni 1.0 release (spec 010)

Drafted 2026-12-17 from [outside-requests.md](outside-requests.md), `store-answers.md`,
`release-audit.md` and `.github/workflows/README.md`, with Maro's decisions of 2026-12-17.

Three messages, ready to paste into email or chat. Each has a "Send to", a subject and a body. The
"Tracks" line under each is for Maro only: do not paste it. Fill the blanks (`____`, `<...>`) before
sending. Attach files only where the message says so. No secret, password, key or personal detail
goes into this file or into a reply pasted into the repo (see "Never send" in outside-requests.md).

Maro's notes before sending:

- Send message 2 first or together with message 1. Its first ask (Play account type) is the longest
  wait if the answer is "personal".
- Message 1 says "the CSR file Maro sends": attach the CSR (never its private key) when you send it.
- Message 3 covers what the backend team still owes. Attach the merged note of 2026-12-14, 007's
  note and the note of 2026-12-16 (`docs/backend-note-2026-12-16.md`), as outside-requests.md section
  5 says. **Those notes are partly stale** (see the end of this file): tell the backend that this
  message wins where they differ.


---

## Apple-first messages (2026-12-18)

Maro decided on 2026-12-18 that the iPhone app is published before Android. The two messages below
are the ones that matter for that: they ask only for what the iPhone and iPad app needs. Maro sends
them himself. They replace nothing in sections 1 to 3 (the Play items wait for the Android launch).
Fill the `<...>` blanks before sending. The "Tracks" line under each is for Maro only: do not paste it.

Two facts for the sender:

- The first TestFlight build (a `-testflight` tag) does not need the privacy policy or the review
  contact. They are needed before the app is sent to Apple's review.
- The Sign in with Apple private email relay is **after launch**. Message B mentions it only so the
  backend team is not surprised later.

### A. To Abeer (management and the store contact)

**Send to:** `<Abeer contact for the app>`.

**Subject:** Apply Uni on the App Store: six things we need from Abeer before review

Hello `<name>`,

The new Apply Uni app will be published on the App Store first, as the next version (2.0.0) of
Abeer's existing app, for iPhone and iPad. Android follows later. Six things need Abeer, and they
are the slowest ones, so please start them now. Our test builds do not wait for them, but Apple's
review does.

1. **A privacy policy for the app, in English and Arabic.**
   *What:* Abeer writes its own policy and publishes it on a public page on applyuni.com, one page
   per language. We attach a sheet (`privacy-facts.md`) that lists what the app collects, why, where
   it goes and how long it is kept. Please use it as the source, so the policy matches what the app
   really does.
   *Why:* Apple requires a privacy policy link. The App Store page today links to a general-purpose
   privacy page that does not say anything about this app (for example crash reports, Google and
   Apple sign-in, documents or universities). It must be replaced before the new version is reviewed.
   *Reply:* the two web addresses (English, Arabic).

2. **Two mailboxes for the review demo accounts.**
   *What:* two new mailboxes on an Abeer domain (for example `<demo-1>` and `<demo-2>` at Abeer's own
   domain), and let me read the mail sent to them.
   *Why:* Apple's reviewers sign in with a demo account, and password recovery needs a real mailbox.
   *Reply:* "created", and how I read them.

3. **A review contact that is a team, not a person.**
   *What:* a team name (for example "App Review"), Abeer's company phone number in international
   format, and a shared mailbox such as a support address.
   *Why:* Apple shows it to the reviewer, who may call or write during review. A shared contact
   keeps working when people change jobs.
   *Reply:* team name, phone number and mailbox.

4. **The colleague who tests on an iPhone (and an iPad, if there is one).**
   *What:* the name of one Abeer colleague with an iPhone, and an iPad if possible, and the email of
   the Apple Account they use on that phone. Please send the email to me privately, not in a group chat.
   *Why:* they install the test build through TestFlight and run the checks in English and Arabic.
   They join as an internal tester, so each build reaches them at once, without Apple's beta review.
   For that, whoever is Admin or Account Holder of Abeer's App Store Connect account invites them under
   Users and Access, with the lowest role and access to this app only; they accept the emailed
   invitation, then we add them to the TestFlight group.
   *Reply:* the name, and the Apple Account email privately. Say if there is no iPad, and who sends the
   App Store Connect invitation.

5. **Two written confirmations.**
   *What:* (a) the app uses only secure connections (HTTPS) and the encryption that comes with the
   phone, and nothing else; please confirm in writing, and tell us whether Abeer must file a yearly
   encryption report (that is Abeer's own legal call); (b) Abeer has the right to show the
   universities' names, logos and photos in the app and in the store screenshots. The App Store
   record already says "Yes" to this, so we only need it confirmed.
   *Why:* Apple asks both questions, and the answers must be true for Abeer.
   *Reply:* a short written "confirmed" for each, or what is different.

6. **English names for 18 universities in the catalogue.**
   *What:* in the catalogue that the app reads, 18 of the 28 universities have an Arabic name (for
   example "جامعة MMU", "TAYLOR’S جامعة تایلورز", "جامعات نيوكاسل", "جامعة مالايا (UM)"). Please
   give each its English name, as the other 10 have (for example "INTI International University").
   *Why:* the app shows the catalogue as it is, so students using the app in English see Arabic
   university names next to English programme names. This already affects the current app. Our store
   screenshots avoid these universities for now.
   *Reply:* "done", or who on Abeer's side edits the catalogue.

Could you tell me by `<date>` when I can expect them? The policy is the longest one.

Thank you,
`<sender>`, Apply Uni app team

**Tracks (Maro only):** OR-02 (A-111, A-167: Abeer writes the policy, replaces the live 1.0.0's
TermsFeed URL), OR-06 (A-116), OR-07 (A-117), OR-19 and OR-42 (A-118, the iPhone tester is an Abeer
colleague; internal tester, Maro 2026-12-20: an Admin or the Account Holder invites them, Claude then adds
them to the internal group "test"), OR-04 (A-113), OR-05 (A-114). Attach `privacy-facts.md`. Never send the tester's Apple
Account email in a shared channel. Item 6 is not a release blocker (A-100's 2026-12-18 note). Item 4 and 3 feed the Apple admin message (section 1, item 10).

### B. To the backend team

**Send to:** `<backend contact>`.

**Subject:** Apply Uni app: three confirmations we need from the production server

Hello `<name>`,

The Apply Uni app is going to the App Store first. We tested everything on the development server.
Before review we need to know that the production server behaves the same way. Three questions, and
one heads-up.

1. **Is production the same as development for these parts?**
   *What:* please confirm, for the production server, that these work the same as on development:
   (a) a student's documents: upload, list, open and delete, and that one student cannot open or
   delete another student's file; (b) sending an application and listing a student's applications,
   including the list of countries; (c) the notification list and marking a notification as read;
   (d) signing in with email and password, with Google and with Apple, linking a Google or Apple
   sign-in to a password account, and creating an account.
   *Why:* we will test these once on production with a test account, and any difference would show
   up as a failure in review.
   *Reply:* "same", or a list of what differs or is missing on production, and when it will be fixed.

2. **What does deleting an account remove, and what does it keep?**
   *What:* when a student deletes their account in the app, what happens to their applications,
   documents, saved programmes, notifications and push addresses: removed at once, removed later (when),
   or kept (for how long and why)?
   *Why:* Apple requires account deletion, and Abeer's privacy policy and deletion page must say
   exactly this.
   *Reply:* one line per item: removed / kept, and for how long.

3. **Which time zone do notification dates use?**
   *What:* the date and time of a notification arrives with no time zone. Is it UTC, the server's
   local time, or something else?
   *Why:* the app shows the time as it receives it, so a wrong guess shows students a time that is
   hours off.
   *Reply:* the time zone.

Heads-up, nothing to do now: after launch we will write to you about students who sign in with Apple
and choose to hide their email. Apple gives the app a private relay address, and Apple delivers the
server's emails to it only if the server's sending domain is registered with Apple. We will send the
details after launch.

Could you tell me by `<date>` when I can expect the answers?

Thank you,
`<sender>`, Apply Uni app team

**Tracks (Maro only):** A-020 to A-026 and A-004 (the prod checks; the prod writing budget is approved
separately), A-022 (documents; OR-34 for the access check, accepted), A-079 (account deletion; OR-33),
A-006 (time zone; OR-35). The email relay is A-168, accepted, after launch. Attach
`docs/backend-note-2026-12-14.md` only if the backend asks for details; the notes are partly stale,
see the end of this file.

---

## 1. Abeer's Apple account admin

> **Status 2026-12-17: items 1 to 9 are done by Claude with Maro's admin access (this message was not
> sent).** Abeer already has a live App Store app "Applyuni" (Apple ID 6757854719, bundle id
> `com.abeerEducation`); the new app ships as its version 2.0.0, so items 3 and 4 below were done on that
> App ID and record. Still open for people (the EU trader declaration, item 11, was filed on 2026-12-18): the iPhone
> tester (item 10), the Sign in with Apple private email relay registration (item 9, needs the backend's
> sending domain or address), and OR-30's dev half (the prod APNs upload was done by Maro on 2026-12-18).
> Details: [apple-admin-guide.md](apple-admin-guide.md), "Status".

**Send to:** `<Abeer Apple Developer account admin>` (the Admin or Account Holder of Abeer Education's
Apple Developer account).

**Subject:** Apply Uni app: items we need from Abeer's Apple Developer account

Hello `<Abeer admin>`,

Thank you for confirming that Abeer Education's Apple Developer account is active. We are preparing
the new Apply Uni app, which will be version 2.0.0 of Abeer's existing App Store app "Applyuni"
(bundle id `com.abeerEducation`). The app is published under Abeer's account, so a few steps can only
be done by someone with the Admin role (and one by the Account Holder). The list below is in the
order that works best, because some steps need an earlier one.

**How to send the files.** Please send anything marked "secret" to me by a secure channel (a password
manager share, an encrypted file, or hand to hand), not by plain email or chat. Ids marked "not
secret" are fine in email.

1. **Team ID.** Please send the Team ID (10 characters, shown under Membership details on
   developer.apple.com).
   *Why:* the build is signed for Abeer's team.
   *Reply:* the 10 characters. Not secret.

2. **App Store Connect role for me.** Please add me to App Store Connect with the **App Manager**
   role. I will do the console work myself (privacy label, age rating, review notes, submission).
   *Why:* so I can fill in the store pages without asking you for every step.
   *Reply:* "done" when I can sign in. Send my invitation to `<my Apple ID email, sent privately>`.

3. **App ID.** Please check the App ID `com.abeerEducation` (the live app's) and turn on
   two capabilities: **Push Notifications** and **Sign in with Apple**.
   *Why:* the app uses both, and the signed build is refused without them.
   *Reply:* "done".

4. **App Store Connect app record.** The record already exists ("Applyuni", bundle id
   `com.abeerEducation`, Apple ID 6757854719, primary language English (U.K.)); the new app is its
   version 2.0.0, so nothing is created. Please only confirm that we may update it.
   *Why:* our build upload needs the record, and the app's "Rate ApplyUni" link needs the number.
   *Reply:* "done".

5. **Apple Distribution certificate.** Please create an **Apple Distribution** certificate using the
   certificate signing request (CSR) file I send with this message. Download the `.cer` file and send
   it to me. Only the CSR comes to you; the private key stays with me.
   *Why:* it lets our automatic build sign the app. It lasts one year, and we will ask you for a new
   one a month before it ends.
   *Reply:* the `.cer` file. Not secret.

6. **App Store provisioning profile.** After steps 3 and 5, please create a provisioning profile of
   type **App Store Connect (distribution)** for the App ID above and the certificate from step 5.
   Name it exactly **ApplyUni AppStore**. Download it and send it to me.
   *Why:* the name is fixed in our build settings, so a different name breaks the build.
   *Reply:* the `.mobileprovision` file. Not secret.

7. **App Store Connect API key.** Please create an API key (Users and Access, Integrations) with the
   **App Manager** role, and no higher role. Send me the Key ID, the Issuer ID and the `.p8` file.
   Apple lets you download the `.p8` only once, so please keep a copy until I confirm I have it.
   *Why:* our build pipeline uploads builds and store texts with it. A key without higher rights is
   safer for Abeer.
   *Reply:* Key ID and Issuer ID (not secret) and the `.p8` file (**secret**).

8. **Push notification key (APNs).** Please create an Apple Push Notifications service key (`.p8`).
   Send me its Key ID and the file.
   *Why:* the app's iPhone notifications are delivered through it.
   *Reply:* Key ID (not secret) and the `.p8` file (**secret**).

9. **Sign in with Apple for the app's sign-in service.** Please create a Services ID and a key with
   "Sign in with Apple" enabled. I will send you the exact website and return address to enter.
   Send me the Services ID, the Key ID and the `.p8` file.
   *Why:* the app offers "Continue with Apple" on iPhone, and the same key is used to withdraw
   Apple's authorization when a student deletes their account.
   *Reply:* Services ID and Key ID (not secret) and the `.p8` file (**secret**).

10. **iPhone tester.** One Abeer colleague will test the app on an iPhone through TestFlight. When I
    send you their Apple ID email privately, please add them in App Store Connect (Users and Access)
    with the lowest role that allows TestFlight testing.
    *Why:* an internal TestFlight tester must be a member of the team.
    *Reply:* "added". If the lowest role does not work, tell me which role you used.

11. **EU trader declaration. Done 2026-12-18 by the Account Holder (Digital Services Act status Active).** To offer the app in the European Union, Apple
    asks the Account Holder to declare Abeer as a trader in App Store Connect. It needs a verified
    business phone number, a verified business email and a business document. Apple checks the phone
    and email with a code. Please ask your management for these, or forward this item to the Account
    Holder.
    *Why:* without trader status the app cannot be shown in EU countries.
    *Reply:* "done", or "we do not want to offer the app in the EU" (we would then switch it off).

Could you tell me by `____` when I can expect these? Steps 1 to 4 unblock the others, and the first
test build to an iPhone cannot start until steps 3 to 7 are done.

Thank you,
`<sender>`, Apply Uni app team

**Tracks (Maro only):** OR-10 (account active, answered 2026-12-17; access is now App Manager, not
Admin), OR-11, OR-12, OR-13, OR-14, OR-15, OR-16, OR-17, OR-18, OR-19, OR-09. Audit: A-104, A-105,
A-106, A-107, A-115, A-118 (iOS part). Later steps for Maro: OR-30, OR-31, OR-47. Unverified: whether
App Manager is enough for the admin to invite you, and which role an internal TestFlight tester needs;
confirm in App Store Connect.

---

## 2. Abeer management and staff

**Send to:** `<Abeer management contact>` (copy: whoever runs support and counselling, and whoever can
publish pages on Abeer's website).

**Subject:** Apply Uni app: decisions and items we need from Abeer before the store release

Hello `<Abeer contact>`,

The Apply Uni app is nearly ready for its first release on Google Play and the App Store. Most of what
is left needs Abeer: one decision, some web pages, a few written confirmations, and some staff time
for testing. Please answer each item in the format given. The first item is the most urgent.

1. **Decision: which type of Google Play developer account?** Two choices:
   - **Organization account.** Needs a D-U-N-S number for Abeer Education (a free business identifier
     from Dun & Bradstreet; it can take days to weeks to get if Abeer has none). No waiting period
     before the app can go live.
   - **Personal account.** No D-U-N-S number, but Google requires a closed test with 12 testers
     for 14 days in a row before the app can go to production, then about 7 days of Google review.
     That adds about three weeks.

   We recommend an organization account if Abeer has or can get a D-U-N-S number quickly.
   *Reply:* "organization" or "personal", and who will create it. Please answer by `____`.

2. **Create the Google Play Console account** of the type you chose, and add me as administrator (or
   release manager). If it is an organization account, please send the D-U-N-S number to the person
   creating it. After that I will send a short follow-up for one more setup step (a service account
   limited to this app).
   *Why:* nothing can be uploaded to Google Play without it.
   *Reply:* "done" when I have access.

3. **Privacy policy page, in English and Arabic, at public web addresses.** I will send a facts sheet
   with what the app collects and why, where it is stored and how it is deleted. Please write and
   publish the policy from it. It must say these things:
   - that **the universities a student applies to receive the student's details and documents for
     that application, and only for that purpose**;
   - that the service is **for people aged 16 and over**;
   - it must **not** say that uploaded documents are visible only to Abeer staff. That is not true
     today (the storage is being fixed after launch, see the message to the backend team).

   *Why:* both stores require a public policy link, and it must match what the stores' privacy
   forms say.
   *Reply:* the two public URLs (English, Arabic). Please send a draft to me first if you can, so I
   can check it against the facts sheet.

4. **Written confirmation about passing applications to universities.** Please confirm each of these
   with "yes" or "no":
   (a) Abeer staff send an application only to the universities the student chose in that
   application, not to any other university, partner, agent or advertiser.
   (b) Those universities use the student's details and documents only to handle that application.
   (c) The privacy policy (item 3) says so.
   *Why:* it decides how we answer Google's "data shared with third parties" question. A "no" to any
   line changes the answer.
   *Reply:* three lines, "yes" or "no" each, by email.

5. **Account-deletion web page, in English and Arabic, at public web addresses.** A page where anyone
   can ask for their account and data to be deleted without opening the app, naming "ApplyUni" and
   Abeer Education, and saying what is deleted, what is kept and for how long. I am waiting for the
   backend team's answer on what deletion removes, and I will send it to you as soon as I have it.
   You can prepare the page now and fill in that part afterwards.
   *Why:* Google Play requires a web deletion link in addition to deletion inside the app.
   *Reply:* the two public URLs.

6. **Encryption statement, in writing.** Please confirm: the app uses only HTTPS (the standard secure
   web connection) and the encryption that comes with the phone's operating system, and nothing of
   its own. Also tell us whether Abeer must file a yearly self-classification report for this under
   export rules (this is Abeer's legal decision).
   *Why:* Apple asks an export-compliance question at every release, and we answer "no special
   encryption" on your confirmation.
   *Reply:* "confirmed", or what differs, and "report needed / not needed".

7. **Rights to show university names, logos and photos.** Please confirm that Abeer has permission
   to show the universities' names, logos and photos in the app and in the store screenshots.
   *Why:* both stores ask about third-party content.
   *Reply:* "confirmed", or which universities are not covered.

8. **Review contact for the store reviewers.** Please give me a contact that belongs to a role, not
   to a person: a team name (for example "App Review"), Abeer's company phone number in international
   format (for example +20 ...), and a role mailbox (for example a support address).
   *Why:* Apple and Google may call or write to this contact during review. Please do not give a
   named employee, who may leave.
   *Reply:* team name, phone in international format, mailbox address.

9. **Email for Google's content-rating questionnaire.** The questionnaire asks for an email address.
   Please give a role mailbox on an Abeer domain (it can be the one from item 8).
   *Why:* Google sends rating certificates and questions to it.
   *Reply:* the mailbox address.

10. **Two mailboxes for the review demo accounts.** Please create two role mailboxes on a domain
    Abeer controls, for two demo student accounts named "ApplyUni Review" and "ApplyUni Review Two".
    I need to be able to read mail sent to them.
    *Why:* the store reviewers sign in with these accounts, and password recovery needs a real
    mailbox.
    *Reply:* the two addresses, and "done" when I can read them.

11. **Tell staff to ignore the demo accounts' applications.** The two demo accounts above will send
    specimen applications that look real. The backend has no "test account" switch, so please tell
    the counsellors and the back-office team: **any application from a student whose first name is
    "ApplyUni" is a test. Ignore it and never forward it to any university.** That covers "ApplyUni
    Review", "ApplyUni Review Two", and the few short-lived test accounts used for the final checks
    ("ApplyUni Test Android", "ApplyUni Test iPhone", "ApplyUni Test Capture"), which are deleted
    after use.
    *Why:* so that no university receives a test application.
    *Reply:* "staff told" and the date.

12. **Two testers for the final check.** Please name two colleagues who will run our written quality
    checklist on their own phones, in English and in Arabic: one with an **Android phone** (through
    Google Play internal testing) and one with an **iPhone** (through TestFlight). For each, send me
    their role, phone model and operating-system version. For the iPhone, a small-screen model would
    be very useful for one check, if someone has one. Each run takes one to two days, and we want two
    runs: a first run and a re-run after fixes. Please also send each tester's store-account email to
    me **privately** (the Google account email for Android, the Apple ID email for iPhone), so I can
    invite them. Please do not put these emails in a shared document.
    *Why:* we have never tested on a real iPhone, and a second pair of eyes on Android catches what
    emulators miss.
    *Reply:* the two roles, phone models, OS versions, and two dates each (first run `____`, re-run
    `____`).

13. **Re-check the public contact points** that the app and the store pages show: Abeer's legal name,
    address, support email, support phone and WhatsApp numbers, support web address and marketing web
    address.
    *Why:* the stores show these, and they must be right on release day.
    *Reply:* "all correct", or the corrections.

Could you answer items 1, 8 and 10 first? They take the longest to arrange. For the rest, please tell
me by `____` when I can expect them.

Thank you,
`<sender>`, Apply Uni app team

**Tracks (Maro only):** OR-01 (A-108), OR-20 and OR-22 (A-109; OR-21 and OR-27 to OR-29 are Maro's, OR-22
is the follow-up), OR-23 (A-110, only if "personal"), OR-02 (A-111), A-151 (written answer; no OR id),
OR-03 (A-112; waits on OR-33), OR-04 (A-113), OR-05 (A-114), OR-07 (A-117), A-160 (IARC mailbox, tied
to OR-07), OR-06 (A-116), OR-32 (replaced by item 11), OR-42 and OR-43 (A-118), OR-19 (iPhone tester,
also asked in message 1 item 10), OR-08 (A-066). Maro does these himself: attach the facts sheet
(`privacy-facts.md`, after T009) to item 3 and send the answer from the backend (OR-33) to item 5.

---

## 3. Backend team

**Send to:** `<Backend team contact>`.

**Subject:** Apply Uni 1.0 release: what we still need from the backend, and a fix request after launch

Hello `<Backend team>`,

We are about to send the Apply Uni app to the App Store and Google Play. Thank you for your help so
far. This message lists what we still need from you. It adds to our earlier notes (the merged note of
2026-12-14, the documents note and the note of 2026-12-16). **Where this message and those notes
differ, this message is the current one.** Items 1 to 6 block the release; items 7 and 8 are requests
for after launch and a courtesy list. We checked everything on dev with throwaway accounts. On prod we
only sent read-only requests with no session.

1. **Time zone of notification dates.** `GET Notifications/GetNotifications` returns `createdAt` with
   no time zone (for example `2026-12-05T20:08:57.3674251`). In which time zone is it written? Can the
   API send an offset (`+02:00`) or UTC with `Z`? The same question applies to the application and
   document dates.
   *Why:* until we know, a phone outside Egypt can show a wrong "3 hours ago".
   *Reply:* the time zone, and "yes" or "no" for adding an offset, with a date if yes.

2. **What account deletion removes and keeps.** For a student who deletes their account with
   `Auth/remove-account`, please say, for each item, whether it is deleted at once, deleted later
   (when), or kept (for how long, and why): profile (name, email, phone); applications already sent;
   uploaded documents (the records and the stored files); saved programmes; notifications; push
   addresses; contact-form messages; logs and back-office notes. Please also confirm that an account
   linked to Google or Apple needs nothing more from the app on deletion, and whether a deleted email
   can register again.
   *Why:* the stores require our privacy policy and deletion page to say this, and we cannot write
   them without your answer.
   *Reply:* one line per item, in the format above.

3. **The Firebase sign-in record that deletion leaves behind.** Signing in with Google or Apple
   creates a user record in our Firebase Authentication project (provider, email, name). Nothing
   removes it when `Auth/remove-account` succeeds. Can the backend delete the matching Firebase user
   when an account is removed? If not, is it acceptable to leave it, how long does it stay, and who
   can clean it up?
   *Why:* we must either say "removed" or "kept" in the privacy policy and on the deletion page.
   *Reply:* "yes, we will" (with a date), or "no" and who can clean up.

4. **Prod documents and applications.** We saw on 2026-12-16 that prod has the routes
   `Documents/mine`, `Documents/file/{id}`, `Application/mine` and `Application/{id}` (they answer
   401 without a session). We have not tried `Documents/upload` or `DELETE Documents/{id}` on prod.
   Please confirm that on prod:
   (a) all four `Documents/*` endpoints behave as on dev (same replies, 15 MB limit, up to 10
   attachments, a single passport replaced in place, 404 "Document not found." for another student's
   file);
   (b) an application is refused until a passport and an attachment are uploaded, as on dev;
   (c) `Application/apply` has the same contract as dev (one application per send, a department and
   one programme per university, `countryCode` from `Dropdowns/Countries`), and `Dropdowns/Countries`
   answers 401 without a session on purpose.
   *Why:* we capture the real prod replies before release, and we cannot ship a feature we have not
   seen working on prod.
   *Reply:* "same as dev" per line, or the differences.

5. **Prod behaves as dev for notifications and sign-in.** Please confirm that prod behaves as dev for
   `Notifications/*`, `Auth/login` (with `deviceToken`), `Auth/social-login`, `Auth/social-link`,
   `Auth/create` (with `idToken`), `Auth/remove-account` and `ContactUs/PostContactUs`, and that prod
   accepts ID tokens from our prod Firebase project for Google and for Apple.
   *Why:* we will run these on prod ourselves; a difference would stop the release.
   *Reply:* "confirmed", or the differences.

6. **A note about test accounts (no action needed, but please read).** Before the store reviewers
   come, we will create two demo student accounts named "ApplyUni Review" and "ApplyUni Review Two",
   and use a throwaway account during our own prod checks. They hold specimen data only. We asked
   earlier that you flag test accounts. Please **ignore that request**: Abeer staff will treat any
   application from these names as a test and will not forward it. If you can tell us in one line that
   nothing in the system sends such an application onward automatically, that would help.
   *Why:* so no university receives a test application.
   *Reply:* "ok", or "something sends applications automatically".

7. **After launch: please make uploaded files private.** On dev (2026-12-16) we found that uploaded
   files are also stored in Google Drive and shared "anyone with the link". `Documents/mine` returns
   each file's Drive id (`driveId`). With that id alone, with no session and no Google sign-in, Drive
   returned the exact file we uploaded, including a specimen passport image. The id is long and
   random, so it cannot be guessed, but anyone who gets it can read a passport. We have decided to
   launch version 1.0 with this open and we ask for a fix after launch:
   (a) make the stored files private (for example shared only with the service account your API uses)
   so students can reach them only through `GET Documents/file/{id}`, which already checks the
   student;
   (b) stop returning `driveId` from `Documents/mine` (the app never uses it);
   (c) when a new passport replaces the old one, delete the old file from storage;
   (d) **please tell us soon whether prod's storage is shared the same way** (we have not uploaded
   anything on prod yet). It changes what we can say to students.
   *Why:* passports are sensitive personal data.
   *Reply:* for (d) a quick yes or no now; for (a) to (c) whether you will do it, and a target date.

8. **Nice to have, not blocking.** If these are late we ship on our current reading and tell students
   that some notifications may not behave exactly as designed:
   (a) the real push message: its field names, whether the title and body are in the student's
   language, the notification id in `data`, and when dev can send a test push to a device token we
   give you;
   (b) a real application-status notification (list item and push), with `contentType` 3 and `value`
   set to the application id, or the real meanings if different;
   (c) the real success reply of `Notifications/ReadNotification` for an unread and for an already
   read notification of the student;
   (d) the real reply (status and body) of `Auth/login`, `Auth/social-login` and `Auth/create` for an
   account that is not a student.
   *Why:* the app is built on our best reading of these.
   *Reply:* the real examples (no personal data), or "same as you assume".

Could you tell us by `____` which items you can answer, and when? Items 1 to 5 are the ones the
release waits for.

Thank you,
`<sender>`, Apply Uni app team

**Tracks (Maro only):** OR-35 (A-006), OR-33 (A-079), OR-54 (A-150), OR-37 (A-022, A-020), OR-36
(A-023, A-025), OR-32 (A-078, replaced by item 6), OR-34 (A-080; Maro's 2026-12-17 decision: accepted
for 1.0, post-1.0 fix), OR-38, OR-39, OR-40, OR-41 (A-005, A-007, A-008, A-009). Not asked here, still
open as questions in the merged note: A-081, A-083, A-010 (no release block).

---

## What Maro records when replies come

In [outside-requests.md](outside-requests.md), set Status and the "Asked" and "Answered" dates. Record
only "done" and a date, never a secret, email, phone number or name.

After sending, set "Asked" on every row named in the three Tracks lines (and `asked` for OR-52).
After each reply:

**Message 1 (Apple admin)**

- [x] OR-10: account confirmed active (2026-12-17), access given (App Manager). Team ID received (OR-11):
  put it in the `APPLE_TEAM_ID` variable and the xcconfig and ExportOptions (T032); it is not secret.
  Done by Claude with Maro's admin access, 2026-12-17.
- [x] OR-12: App ID `com.abeerEducation` has Push and Sign in with Apple. Done 2026-12-17.
- [x] OR-13: the App Store Connect record exists (Apple ID 6757854719); the id is in the app (A-061,
  "Rate"). Done 2026-12-17.
- [x] OR-14, OR-15, OR-16: certificate (expires 2027-12-17), profile, API key done 2026-12-17. Renew a month
  before the expiry.
- [x] OR-47: the iOS secrets are in GitHub. Done 2026-12-17.
- [x] OR-17, OR-18 done 2026-12-17; OR-31 (Apple provider) is done on prod only; OR-30 (APNs key in the
  Firebase iOS app) is done on prod (Maro, 2026-12-18); dev is still open.
- [ ] OR-19: iPhone tester added (role used).
- [x] OR-09: EU trader declaration entered (Account Holder, 2026-12-18; Digital Services Act status Active).

**Message 2 (Abeer management)**

- [ ] OR-01: type chosen (organization or personal) and date. If personal: start the closed test (OR-23)
  as soon as the first AAB is in, and keep `PLAY_PRODUCTION_ALLOWED` false until it ends.
- [ ] OR-20: Play Console account exists, access given. Then OR-21, OR-22, OR-27 to OR-29, OR-48.
- [ ] OR-02: policy URLs (EN, AR) recorded in the store answers; check the three required statements
  (universities, 16+, no "only Abeer staff").
- [ ] A-151: Abeer's three yes/no answers recorded in `store-answers.md` section 2 (all yes keeps Data
  safety "not shared"; any no flips it).
- [ ] OR-03: deletion page URLs, after the backend's answer (OR-33, OR-54) has been sent to Abeer.
- [ ] OR-04: encryption confirmation and the report question; keep `ITSAppUsesNonExemptEncryption` as is.
- [ ] OR-05: content rights confirmed, or the list of universities not covered.
- [ ] OR-07: review contact received (role details may go in `fastlane/metadata/review_information/`;
  a person's details go to GitHub secrets). A-160: IARC mailbox recorded in `store-answers.md`.
- [ ] OR-06: both mailboxes work; then OR-49 (create the demo accounts) and the secrets.
- [ ] Staff told about test applications (item 11), with the date; this replaces OR-32.
- [ ] OR-42 and OR-43: testers' roles, devices, OS versions and the four dates; invite them privately.
- [ ] OR-08: contact points confirmed.

**Message 3 (backend)**

- [ ] OR-35: time zone, and whether an offset is coming; update A-006 and decide the app side (T015).
- [ ] OR-33 and OR-54: send the answers to Abeer (message 2, item 5) and record what is kept; update
  `privacy-facts.md` and `store-answers.md` (A-079, A-150).
- [ ] OR-37 and OR-36: prod confirmations received; then run the prod captures (T013, T014) under OR-50.
- [ ] OR-34: record Maro's decision (accepted for 1.0; post-1.0 fix requested) and the backend's answer
  on prod's storage, (a) to (d). If prod's files are shared "anyone with the link", tell Abeer and
  review item 3 of message 2 again.
- [ ] OR-38 to OR-41: real examples received (or "pre-accepted, late" stays).

---

## Stale or contradictory text found in the source files

(Reported for Maro; not fixed, because this task edits one file only.)

1. **OR-32, A-078, T046, T013 and `prod-capture-plan.md` (lines 30 to 69, 285) assume the backend flags
   test accounts, and that nothing is written on prod until it confirms.** There is no flag now. The
   gate should become "Abeer staff told to ignore applications from these names" (message 2, item 11).
   `docs/backend-note-2026-12-16.md` item 1 and its table row say the same and are stale.
2. **The prod writing budget still sends real applications.** The prod capture sends one application
   (B11) and the checklist's "journey account" and the capture throwaway send or create more. Only two
   names are covered by the staff instruction; decide whether to add the journey and throwaway names
   (the placeholder in message 2, item 11) or to avoid sending an application from them.
3. **OR-34, A-080 and note item 3 say "Maro decides whether this blocks".** Decided 2026-12-17:
   accepted for 1.0, post-1.0 fix requested. Also note 2026-12-16 says "we will tell you the decision":
   message 3 does.
4. **OR-10 asks for the release owner as Admin.** The decision is App Manager in App Store Connect.
   OR-10's "if not enrolled, enroll now" is answered (active).
5. **OR-19 and OR-42 ask for a colleague with "a Mac and an iPhone".** A Mac is not needed for
   TestFlight. Also OR-19 says Maro sends the tester's Apple ID to Abeer; the decision has staff send
   it to Maro first, who passes it to the Apple admin (message 1, item 10). Whether the admin can add
   an internal tester with a minimal role is unverified.
6. **OR-02 does not yet say** the policy must name the universities as recipients, state 16+, or avoid
   claiming that documents are only visible to Abeer staff. A-151 (applications to universities) is
   still `open-blocks` and has no OR id; message 2, item 4 now asks it. A-159 (16+ override: "Maro
   confirms") can be marked confirmed given the 2026-12-17 decision that the policy states 16+.
7. **OR-01 Blocks lists OR-20 to OR-24** but the decision "Play account type first" is for management;
   OR-20 to OR-22 are not split between Abeer and Maro (section 3 header: "Maro or Abeer creates").
8. **OR-17, OR-18, OR-12 and OR-09 are not in the 2026-12-17 Apple decision list.** They are still
   needed (push, Apple sign-in, capabilities, EU trader), so message 1 keeps them (items 3, 8, 9, 11).
9. **OR-07's fallback** (a person's details go to GitHub secrets) is kept as in the source, but the
   2026-12-17 decision is "never a named employee". Treat the fallback as a last resort.
