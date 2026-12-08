# Feature Specification: Profile, settings, contact us, account deletion & Google/Apple sign-in

**Feature Branch**: `009-profile-settings-account`

**Created**: 2026-12-08

**Status**: Draft

**Input**: User description: "Profile, settings, contact us, account deletion, and sign-in with
Google and Apple for the Apply Uni student app. Use the designs in docs/design/profile/, settings/,
contact/, account-deletion/ and the social parts of docs/design/auth/, plus the auth, guest mode,
password, notifications and App* components from specs 002–008." (Full description: why, fifteen
user stories, edge cases, the real-API-data rule and acceptance criteria, captured in the
requirements below.)

## Clarifications

### Session 2026-12-08 (Maro, during specify)

- Q: Where does 009 start? → A: **From `dev`, after 008 is merged** (008 merged as PR #9 the same
  day). The 009 designs come with this branch.
- Q: May CLAUDE.md move Google and Apple sign-in into V1? → A: **Yes, v1.17, wording approved**:
  Google (Android and iPhone) and Apple (iPhone) in V1; Facebook and Apple on Android out; §15 row
  009 lists the social sign-in, linking, account creation with a provider, account deletion,
  contact and "open an application" requests.
- Q: Where do the profile's details come from, given the server has no "my profile" request? →
  A: **From what the server sends at sign-in, kept securely on the phone**: name, email, phone and
  whether the account has a password. There is no loading or error state for the profile. A
  session saved before this version has no phone: it shows "—" until the next sign-in (FR-032).
- Q: The server lists no account's full set of sign-in methods. What do the profile and Connected
  accounts show? → A: **Only what this phone has seen**, for good: the password (when the account
  has one), the methods used to sign in, and providers connected on this phone (FR-038; kept
  across sign-outs, clarify session).
- Q: An account created with Google or Apple has no password, and connecting another provider
  needs one. What does Connected accounts offer it? → A: **No Connect button; a short note
  instead** (FR-042). No detour through "Forgot password".
- Q: Should "I already have an account" exist on Complete your account (for Apple's hidden email
  and other mismatched addresses)? → A: **Yes**: a new frame, A.23, drawn by Claude from the
  design tokens for Maro's review (FR-022).
- Q: What do WhatsApp and Call us open? → A: **A list of every contact point on the Apply Uni
  website's contact page, by country**, not one number (FR-054). The email is
  contact@applyuni.com. Privacy policy and Terms stay on Abeer Education's pages (spec 003).
- Q: What does each entry in the WhatsApp and call sheets show? → A: **The country and the
  number only**: no staff names in the app (FR-054).
- Q: Withdrawing Apple's authorization needs a fresh Apple sign-in. What about a password account
  linked to Apple? → A: **An extra "continue with Apple" step after the password, when this phone
  knows Apple is linked.** Otherwise the backend is asked to withdraw it (FR-030, AD.5b).
- Q: The link captures grew (A.23, already linked elsewhere, already linked to this account). →
  A: **Links ≤ 5 and provider sign-ins ≤ 8**. The "students only" reply stays provisional (no staff
  account).
- Q: Apple can't be captured yet (no Apple Developer access, no iPhone run). → A: **Built and
  marked provisional**; a release blocker until captured on an iPhone (Dependencies).
- Accepted defaults (Maro, same session):
  - The phone number is required on Complete your account, even though the server allows it
    empty.
  - Tapping an application-status notification opens that application (Maro's decision of
    2026-12-07).
  - Accounts signed in before this version count as password accounts.
  - Re-verifying before deletion sends the password, or a fresh provider sign-in, with the delete
    request itself. There is no separate sign-in first.
  - Deleting an Apple account also withdraws the app's Apple authorization.
  - AD.1's list stays a placeholder until the backend confirms what deletion removes.
  - A password reset disconnects every linked provider, and the spec says so.
  - The provider may refuse a second method that has the same email, and the spec says so.
  - The Claude-drawn 009 frames get a review by Maro.

### Session 2026-12-08 (Maro, clarify)

- Q: Should this phone remember which sign-in methods an account has after the student signs out?
  → A: **Yes, per account**, under an unreadable fingerprint of the account (no name, email or
  token). Deletion, a password reset on this phone, or the server asking to link again forgets it
  (FR-038).
- Q: On Complete your account, what does the student see when the phone number belongs to another
  account? → A: **A message under the field and "Link it instead"**, opening A.23 (FR-013).
- Q: Does a provider sign-up show Account created (A.4) before the destination? → A: **Yes**, as a
  password sign-up does (FR-012).
- Q: What happens after several wrong passwords on Link account, Connect and Delete account? →
  A: **Spec 003's wait on all four**: after 5 wrong passwords in a row, the button is disabled for
  30 seconds with a countdown (FR-020, FR-027, FR-041).
- Q: If the server refuses contact messages without a session, what do guests get? → A: **The
  direct contacts and Sign in / Create account**, with a note that the form needs an account. The
  backend is asked to accept guests; once it does, guests' sends just succeed (FR-052a, CT.9).

### Resolved from the brief, the designs and the backend's sign-in guide (2026-12-08)

- **The Profile tab is one screen** (PR.1/PR.2): the profile card, then the settings sections,
  Sign out and Delete account. It replaces spec 003's temporary Profile (A.11) and the guest
  prompt on the Profile tab (ST.2 replaces it for guests).
- **Profile is view only.** The details screen (PR.3) sends the student to Contact us to change
  anything.
- **Notifications in settings has no switch.** It shows whether the phone allows the app's
  notifications and opens the phone's settings (ST.1).
- **Disconnecting a sign-in method is not offered.** ST.4's note sends the student to Contact us.
- **Apple appears on iPhone only.** On Android every Apple button and row is hidden, and Google
  stays alone in the same place.
- **Button styles follow Apple's and Google's own rules.** Apple's button is black with the white
  logo and sits above Google, at the same size. Google's is white with the outline and the
  full-colour logo (auth README, "Button rules").
- **A first sign-in with a provider leads to Complete your account**, and creating the account
  there signs the student in at once.
- **A provider sign-in token is short-lived.** The app asks the provider again right before each
  request that needs it. Deletion needs one made a few minutes before.
- **The server's messages are English only.** The app shows its own localized message for each
  known outcome, as specs 003–008 do.

## Design Sources

The exports below are the source of truth for every screen in this spec. Where this spec and an
export disagree on a visual value, the export wins, except where CLAUDE.md, accessibility rules or a
decision above overrides it.

| Screen | Exports (EN and AR, 402 × 874) |
| --- | --- |
| Notes | `docs/design/profile/README.md`, `settings/README.md`, `contact/README.md`, `account-deletion/README.md`, `auth/README.md` ("Google and Apple sign-in") |
| Source files | `Profile screens.dc.html`, `Settings screens.dc.html`, `Contact screens.dc.html`, `Account deletion screens.dc.html`, `auth/Auth Screens.dc.html`, `auth/Auth Social.dc.html` |
| A.1 / A.3 / A.5 Welcome, Create account, Sign in with Apple and Google | `docs/design/auth/en/A1-welcome.png`, `A3-create-account.png`, `A5-sign-in.png`, `ar/…` |
| A.16 Signing in with Apple (busy) | `docs/design/auth/en/A16-signing-in-apple.png`, `ar/…` |
| A.17 / A.18 Complete your account (Google; Apple with hidden email, no name) | `docs/design/auth/en/A17-complete-account.png`, `A18-complete-account-apple.png`, `ar/…` |
| A.19 / A.20 Link account (password; wrong password) | `docs/design/auth/en/A19-link-account.png`, `A20-link-wrong-password.png`, `ar/…` |
| A.21 / A.22 Sign-in refused; offline | `docs/design/auth/en/A21-social-failed.png`, `A22-sign-in-offline.png`, `ar/…` |
| A.23 Link your existing account (email + password) | **to be drawn** (Claude, from the design tokens and A.19) |
| PR.1–PR.7 Profile tab, details, Apple-only details, loading, error, offline | `docs/design/profile/en/PR1…PR7`, `ar/…` (PR.5 and PR.6 are not used: FR-032) |
| ST.1–ST.8 Settings (Apple-only, guest), language sheet, connected accounts, connect, connected, refused, offline | `docs/design/settings/en/ST1…ST8`, `ar/…` |
| ST.9 / ST.10 WhatsApp numbers; call numbers (sheets) | **to be drawn** (Claude, from the design tokens and ST.3) |
| CT.1–CT.8 Contact us (student, guest, errors, sending, sent, failed, offline, app missing) | `docs/design/contact/en/CT1…CT8`, `ar/…` |
| CT.9 Contact us · guest, sending needs an account | **to be drawn** (Claude, from CT.2 and ST.2's sign-in card) |
| AD.1–AD.9 Delete account | `docs/design/account-deletion/en/AD1…AD9`, `ar/…` |
| AD.5b One more step: continue with Apple (password account linked to Apple) | **to be drawn** (Claude, AD.5 with its own text) |
| A.12 Sign-out confirmation; A.13 country codes; A.10 session expired | `docs/design/auth/` (spec 003, reused) |
| A.15 Change password | `docs/design/auth/forget-pass/` (spec 004, reused) |
| D.1 My documents; AL.2 application details | `docs/design/documents/`, `applications/` (spec 007, reused) |

Claude drew the 009 frames on 2026-12-08 from the existing exports and the design tokens. They are
not Claude Design exports, and Maro reviews them before release (Dependencies). Names, emails and
numbers in them are illustrative.

## User Scenarios & Testing *(mandatory)*

**Terms used.**

- **Provider**: Google or Apple.
- **Sign-in method**: one of three ways into the same ApplyUni account: email and password,
  Google, or Apple.
- **Linking**: connecting a provider to an account that has a password, so that either method
  opens the same account.
- **Password account**: an account that has a password, whatever providers are linked to it.
  **Provider-only account**: an account created with a provider and no password.
- **Reach us**: the direct contact points (WhatsApp, call, email) as opposed to the Contact us
  form.

### User Story 1 - Sign in with Google or Apple (Priority: P1)

On Welcome, Sign in and Create account, a student taps Continue with Google (Android and iPhone)
or Continue with Apple (iPhone only). The provider's own sheet opens. If the account already
exists (created with that provider, or linked to it), the student is signed in and lands where
they were going, exactly as with a password sign-in. That includes a guest's return path and
their apply selection.

**Why this priority**: It's the reason for the feature. It removes the password step, which is a
reason students give up before applying.

**Independent Test**: With an account already linked to Google, tap Continue with Google on Sign
in, pick the account, and land on Explore signed in. Repeat as a guest from the apply form, and
land back on the form with the selection kept.

**Acceptance Scenarios**:

1. **Given** an account linked to Google, **When** the student continues with Google and picks
   that Google account, **Then** they are signed in and land on Explore (or their return path).
2. **Given** a guest who started applying and was asked to sign in, **When** they continue with
   Google or Apple and are signed in, **Then** they return to the same screen with their selection
   kept (spec 003/006 return rules).
3. **Given** the provider sheet is open, **When** the student closes it, **Then** nothing
   happens: no message, the same screen, and every button usable again.
4. **Given** a tap on one provider button, **While** it is working, **Then** that button shows a
   spinner and every other sign-in button and field is disabled (A.16).
5. **Given** the provider sign-in succeeds but the server refuses it, **Then** the student stays
   signed out, sees the A.21 banner, and is signed out of the provider on this phone, so a retry
   starts clean.
6. **Given** no connection, **Then** the provider buttons are disabled with the offline banner
   (A.22). Nothing starts.
7. **Given** an Android phone, **Then** no Apple button appears on Welcome, Sign in or Create
   account, and Google sits where the pair was.
8. **Given** a staff or agent account's email, **When** the server says provider sign-in is for
   students only, **Then** the student sees a message asking them to use email and password
   instead.

---

### User Story 2 - First time with Google or Apple: complete your account (Priority: P1)

A student with no ApplyUni account continues with a provider. They see Complete your account
(A.17). First and last name are prefilled from the provider and editable. The email from the
provider is shown locked. The phone number is required, with the country code inside the field
(starting on +20). Continue creates the student account, signs them in and takes them where they
were going.

**Why this priority**: Without it a new student can't get in with a provider at all.

**Independent Test**: With a Google account that has no ApplyUni account, continue with Google,
type a phone number, tap Continue. The account is created, the student is signed in, and the next
Google sign-in goes straight in.

**Acceptance Scenarios**:

1. **Given** a new Google user, **When** Complete your account opens, **Then** first and last name
   are prefilled and editable, the Google email is shown locked with "From your Google account",
   and the phone is empty with +20 selected.
2. **Given** Apple shares no name and a hidden relay email (A.18), **Then** the names are empty and
   required, and the relay email is shown locked as is.
3. **Given** a missing name or an invalid phone, **When** the student taps Continue, **Then** the
   field messages from spec 003 show and nothing is sent.
4. **Given** a phone number that another account uses, **When** the server refuses it, **Then**
   the phone field says the number is already used by an ApplyUni account and asks whether it's
   theirs, with "Link it instead" opening A.23. The rest of the form is kept.
5. **Given** the server says the email already has an account, **Then** the student is taken to
   Link account (User Story 3) with nothing created.
6. **Given** a valid form, **When** the account is created, **Then** the student is signed in, sees
   Account created (A.4, as after a password sign-up), and then their destination.
7. **Given** "Not you? Use another account", **Then** the app signs out of the provider and opens
   the provider's sheet again, so another account can be picked. Nothing is created.
8. **Given** the back control, **Then** the student returns to the screen they started from,
   signed out of the provider, with nothing created.
9. **Given** "Already have an ApplyUni account? Link it instead", **Then** A.23 opens
   (User Story 3).

---

### User Story 3 - Email already registered: link the accounts (Priority: P1)

The provider's email already belongs to a password account. The app asks for that account's
password once (A.19). After that, either method opens the same account. A student whose provider
email differs from their account's email (for example Apple's hidden relay address) can choose
"Link it instead" on Complete your account and type their account's email and password (A.23).

**Why this priority**: Most existing students registered with a password. Without linking, the
provider buttons fail them, or they end up with a second account.

**Independent Test**: With a password account whose email is a Gmail address, continue with that
Google account, enter the password, and land signed in. Sign out, continue with Google again, and
go straight in.

**Acceptance Scenarios**:

1. **Given** the server says the email needs linking, **Then** A.19 shows both logos, the email
   locked, a password field with show/hide, Forgot password?, Link and sign in, and Cancel.
2. **Given** the right password, **When** the student taps Link and sign in, **Then** they are
   signed in and land on their destination, and later provider sign-ins go straight in.
3. **Given** a wrong password, **Then** A.20's message shows under the field, the typed email
   stays, the password field clears, and the student can retry. After 5 wrong tries in a row,
   spec 003's 30-second wait applies.
4. **Given** Cancel or back, **Then** the student returns to where they started, signed out of the
   provider, with nothing linked.
5. **Given** Forgot password?, **Then** spec 004's recovery opens with the email filled in. Once
   the password is reset, the student continues with the provider again to link.
6. **Given** A.23 with an email and password that match an account, **Then** the provider is
   linked to that account and the student is signed in.
7. **Given** the provider account is already linked to another ApplyUni account, **Then** a
   message says so and nothing changes.

---

### User Story 4 - Delete my account (Priority: P1)

From Profile, a signed-in student taps Delete account. They see what gets deleted (AD.1), confirm
in a sheet (AD.2), and prove it's them: their password if the account has one (AD.3), or else
signing in again with their provider (AD.5). The account is deleted. The student is signed out of
the app and of the provider on this phone, their data is removed from the phone, and pushes stop.
They land on Welcome with a confirmation (AD.8).

**Why this priority**: The App Store and Google Play require it for any app that allows sign-up.
010 can't ship without it.

**Independent Test**: With a throwaway password account, delete it. Welcome shows the
confirmation, signing in with the old credentials fails, and no data of that student remains on
the phone.

**Acceptance Scenarios**:

1. **Given** AD.1, **Then** it lists what gets deleted and notes that applications already sent
   to universities can't be withdrawn this way. Continue goes on; "Keep my account" goes back.
2. **Given** AD.2, **When** the student confirms, **Then** re-verification opens. Cancel closes
   the sheet with nothing changed.
3. **Given** a password account, **When** the student enters the right password, **Then** the
   deletion runs (AD.6, everything locked) and ends on Welcome with the confirmation (AD.8).
4. **Given** a wrong password, **Then** AD.4's message shows, nothing is deleted, and the student
   stays on the screen.
4a. **Given** a password account this phone knows is linked to Apple, **When** the right password
   is entered, **Then** AD.5b asks to continue with Apple once more. Completing it deletes the
   account and withdraws Apple's authorization. Closing it deletes nothing.
5. **Given** a provider-only account, **Then** AD.5 shows Continue with Apple or Continue with
   Google (the provider the account uses). A completed provider sign-in deletes the account. A
   closed sheet does nothing and stays on AD.5.
5a. **Given** AD.5, **When** the student signs in with a different Google or Apple account than
   the one this account uses, **Then** nothing is deleted, a message says it's not the account's
   sign-in, the app signs out of that provider, and the student stays on AD.5.
6. **Given** the deletion fails (server error, timeout), **Then** the student stays signed in,
   nothing changes, and AD.7's banner offers to try again.
7. **Given** no connection, **Then** Continue is disabled with the offline banner (AD.9). Nothing
   is sent.
8. **Given** a deleted account, **Then** on this phone:
   - the session and all of the student's saved data are removed (spec 008's sign-out cleanup)
   - the push address is cancelled
   - the app is signed out of the provider
   - for Apple, the app's Apple authorization is withdrawn
   
   Language and onboarding-seen stay.

---

### User Story 5 - Profile and settings in one place (Priority: P1)

The Profile tab shows the student's card (initials, name, email and sign-in method chips), then:

- **Account**: My documents, Connected accounts, and Change password (password accounts only).
- **Preferences**: Language, Notifications.
- **Reach us**: Contact us, WhatsApp, Call us, Email us.
- **Legal**: Privacy policy, Terms of use.
- **About**: Rate ApplyUni, Version.

Sign out and Delete account come last. The card opens Profile details: name, email, phone and
sign-in methods, all view only.

**Why this priority**: It is the home of every other story here, and it replaces 003's temporary
Profile.

**Independent Test**: Signed in, open the Profile tab and check every row is there and opens its
target. Open the card and see the details. On an account without a password, Change password is
missing.

**Acceptance Scenarios**:

1. **Given** a signed-in student, **Then** PR.1/PR.2 show their initials, name, email, method chips
   and every section. Long names and emails wrap without breaking the layout.
2. **Given** the card, **When** tapped, **Then** Profile details (PR.3) shows name, email, phone
   and sign-in methods, with a note and a button leading to Contact us to change details.
3. **Given** an Apple account with a hidden relay email (PR.4), **Then** the email shows as is and
   wraps.
4. **Given** a session saved before this version, **Then** the phone shows "—" until the next
   sign-in.
5. **Given** an account without a password, **Then** Change password is hidden.
6. **Given** Sign out, **Then** spec 003's confirmation (A.12) opens. Confirming also signs out of
   the provider on this phone (spec 008's push rules still apply).
7. **Given** offline, **Then** the profile and settings still show, with the offline banner
   (PR.7). Only rows that need the network are disabled or explain themselves when tapped.

---

### User Story 6 - Choose the language (Priority: P2)

Language opens a sheet (ST.3) with English and العربية. Picking one switches the whole app at
once (Arabic right to left) and remembers it across launches.

**Why this priority**: The language switch is otherwise only on Welcome and Sign in (spec 003),
which a signed-in student never sees.

**Independent Test**: On Profile, switch to Arabic, check the tabs, Profile and an Explore screen
are in Arabic and right to left, restart, and the app is still Arabic.

**Acceptance Scenarios**:

1. **Given** the sheet, **When** the student picks the other language, **Then** every screen
   switches right away without losing the current screen, and the row shows the new language.
2. **Given** the current language, **When** it is picked again, **Then** the sheet closes and
   nothing changes.

---

### User Story 7 - Contact form (Priority: P2)

From Contact us (Profile, Profile details or the guest settings), a student sends their name,
phone and a message of up to 500 characters. Signed-in students get name and phone prefilled.
Guests type them. A confirmation replaces the form after sending (CT.5), and the text is kept if
sending fails (CT.6).

**Why this priority**: It's the one way to ask for anything the app can't do (editing details,
disconnecting a method, withdrawing an application).

**Independent Test**: As a guest, fill the three fields and send, and see the confirmation. Turn
off the network, type a message, and see Send disabled with the text kept.

**Acceptance Scenarios**:

1. **Given** a signed-in student, **Then** name and phone are prefilled from the profile and
   editable (CT.1). An unknown phone (FR-032) leaves the phone field empty.
2. **Given** a guest, **Then** the fields start empty and Send stays disabled until all three are
   filled (CT.2).
3. **Given** a phone too short for its country, or a blank message, **When** Send is tapped,
   **Then** the field messages show (CT.3) and nothing is sent.
4. **Given** a send in progress, **Then** the button shows a spinner and the form is locked (CT.4).
5. **Given** success, **Then** CT.5 replaces the form, and Done closes it.
6. **Given** failure, **Then** the text stays and a banner says it wasn't sent (CT.6). Send works
   again.
7. **Given** no connection, **Then** Send is disabled with the offline banner, and the text stays
   (CT.7).

---

### User Story 8 - Reach Abeer Education directly (Priority: P2)

WhatsApp and Call us each open a list of the contact points published on the Apply Uni website,
by country (ST.9, ST.10). Picking one opens WhatsApp or the dialler on that number. Email us opens
the mail app addressed to contact@applyuni.com. If the app can't be opened, a clear message shows
(CT.8). The same three are offered under "Or reach us directly" on Contact us.

**Why this priority**: Many students prefer WhatsApp or a call to a form.

**Independent Test**: On a phone without WhatsApp, pick a WhatsApp number and see the "couldn't
open WhatsApp" message. Pick a call number and see the dialler open with it.

**Acceptance Scenarios**:

1. **Given** WhatsApp, **Then** a sheet lists each country with its WhatsApp contacts. Picking one
   opens a WhatsApp chat with that number.
2. **Given** Call us, **Then** a sheet lists the main number and each office's numbers. Picking one
   opens the dialler with it (nothing is dialled without the student's tap there).
3. **Given** Email us, **Then** the mail app opens a new message to contact@applyuni.com.
4. **Given** the target app is missing or can't open (no WhatsApp, no dialler, no mail account),
   **Then** the CT.8 toast shows and the student stays on the screen.

---

### User Story 9 - Connected accounts (Priority: P2)

Connected accounts (ST.4) lists Email and password, Google and Apple (Apple on iPhone only). Each
row shows either Connected or a Connect button. On a password account, Connect runs the provider's
sign-in and then asks for the ApplyUni password once in a sheet (ST.5). Success marks the row
Connected with a toast (ST.6). Disconnecting is not offered.

**Why this priority**: It lets existing password students add the faster sign-in. Students who
first link at sign-in (User Story 3) already have it.

**Independent Test**: On a password account, connect Google with the password, see Connected and
the toast, sign out, and sign in with Google straight in.

**Acceptance Scenarios**:

1. **Given** a password account, **Then** Email and password shows Connected with the account
   email. Each provider shows Connected (with its email when this phone has seen it) or Connect.
2. **Given** Connect, the provider sign-in, and the right password, **Then** the row turns
   Connected, the toast shows (ST.6), and the profile chips update.
3. **Given** a wrong password in the sheet, **Then** the sheet says so and stays open. Cancel
   closes it with nothing linked.
4. **Given** the provider account is linked to another ApplyUni account, **Then** ST.7's message
   shows and nothing changes.
5. **Given** a closed provider sheet, **Then** nothing happens.
6. **Given** offline, **Then** Connect is disabled with the offline banner (ST.8).
7. **Given** a provider-only account, **Then** its own provider shows Connected, the other shows no
   Connect button, and a note explains that connecting another method needs an ApplyUni password.

---

### User Story 10 - Notifications status, legal pages and app info (Priority: P3)

Notifications shows On or Off for this app's notifications on the phone. Off is highlighted with a
hint (ST.1), and tapping the row opens the phone's notification settings for the app. Privacy
policy and Terms of use open in the in-app browser. Version shows the app's version and build.
Rate ApplyUni opens the app's store page.

**Why this priority**: These are small, but the stores and students expect them.

**Independent Test**: Turn the app's notifications off in the phone's settings, return, and see
Off. Tap it and land in the app's notification settings.

**Acceptance Scenarios**:

1. **Given** the app's notifications are off on the phone, **Then** the row shows Off with its
   hint. On return from the phone's settings, the row shows the new state.
2. **Given** Privacy policy or Terms of use, **Then** the page opens in the in-app browser. If it
   can't open, spec 003's message shows.
3. **Given** Version, **Then** it shows "version (build)", for example "1.0.0 (12)", and does
   nothing when tapped.
4. **Given** no store page is configured yet, **Then** Rate ApplyUni is hidden. Once configured, it
   opens the App Store or Google Play page, and a failure shows the CT.8-style toast.

---

### User Story 11 - Guests in settings (Priority: P2)

A guest's Profile tab (ST.2) shows a "Sign in or create an account" card instead of the profile
card. It keeps Language, Reach us (Contact us, WhatsApp, Call us, Email us), Legal and About.
Account, Notifications, Sign out and Delete account are hidden.

**Why this priority**: Guests can't otherwise change the language or reach the team from inside
the app.

**Independent Test**: As a guest, open the Profile tab, switch the language, send a contact
message, then tap Sign in and land back on the Profile tab signed in.

**Acceptance Scenarios**:

1. **Given** a guest, **Then** ST.2 shows the sign-in card and only the allowed sections.
2. **Given** Sign in or Create an account, **Then** spec 003's screens open with the Profile tab
   as the return path.

---

### User Story 12 - Open an application from its status notification (Priority: P3)

When staff change an application's status, the student gets a notification about that application
(spec 008). Tapping it, in the list or as a push, opens that application's details (spec 007)
instead of only the notifications list.

**Why this priority**: It's the most useful notification a student gets. It is built on a meaning
the backend described but no capture has confirmed yet, so it may change.

**Independent Test**: With a status notification for one of the student's applications, tap it in
the list and land on that application's details, marked read.

**Acceptance Scenarios**:

1. **Given** an application-status notification in the list, **When** tapped, **Then** it is marked
   read (spec 008) and the application's details open.
2. **Given** such a push, **When** tapped from any app state, **Then** the details open, and back
   leads to the notifications list. A signed-out student signs in first.
3. **Given** the application can't be found (removed, or not this student's), **Then** spec 007's
   "not found" state shows.
4. **Given** any other kind of notification, **Then** spec 008's behaviour is unchanged.

---

### Edge Cases

- **No connection.** Provider sign-in, Complete your account, linking, Connect, the contact form
  and deletion are disabled with the offline message before anything starts. Nothing is ever half
  done.
- **The connection drops mid-request.** A sign-in, creation or link that gets no reply leaves the
  student signed out with the "couldn't sign in" message. Deletion with no reply leaves the student
  signed in with AD.7. If the account was in fact deleted, the next request is refused and spec
  003's session-expired flow signs them out. A contact message with no reply shows CT.6, and the
  student may send it twice.
- **The provider succeeds but the server refuses.** This covers an invalid token, a token from the
  wrong project, and a server error. The student stays signed out, sees A.21, and is signed out of
  the provider.
- **Waiting too long.** The provider's sign-in expires after a while (about an hour). A student who
  leaves Complete your account or Link account open too long is asked to continue with the
  provider again, and what they typed is kept.
- **Apple's hidden email and missing name.** A relay address is a valid email. A name shared only
  the first time is used then. Later, the names start empty and are required.
- **The same email with Google and Apple.** The provider may refuse the second method because the
  email already uses the other one. The student is told to continue with the method they used
  before, named when this phone knows it.
- **A password reset disconnects every linked provider.** The next provider sign-in asks for the
  password once (User Story 3). On this phone, a reset forgets the providers the phone knew for
  that account. Whether changing the password (spec 004) does the same is captured.
- **A provider-only account and Forgot password.** "Forgot password?" on Sign in works for any
  email (spec 004). A provider-only student who uses it gets a password and loses the provider
  link, which they then restore through User Story 3.
- **An Apple-only account on Android.** It can't sign in there, because Apple is hidden. The
  student uses an iPhone, or Contact us. Deletion for such a student goes through an iPhone or the
  web deletion request (Dependencies).
- **Session expiry** on any screen here follows spec 003: sign-in with "session expired", then back
  to the screen. A contact message being typed is lost.
- **Sign-out and deletion stop pushes** through spec 008's rules, and also sign out of the provider,
  so the next provider sign-in shows its account chooser.
- **Long values.** Long names, relay emails and translated labels wrap. Nothing overflows at text
  scale 1.3 or on a 360 × 640 phone.
- **No store page, WhatsApp, dialler or mail account.** The row is hidden (store page) or shows the
  CT.8 toast.
- **Personal data.** Provider tokens, passwords, emails, phone numbers, names and contact messages
  never appear in logs or crash reports.

## Requirements *(mandatory)*

### Functional Requirements

#### Provider sign-in (User Stories 1–3)

- **FR-001**: Welcome, Sign in and Create account MUST offer Continue with Google on Android and
  iPhone, and Continue with Apple on iPhone only. A.3 uses "Sign up with …".
- **FR-002**: Apple's and Google's buttons MUST follow each provider's branding rules as the auth
  README states (style, logo, approved titles in English and Arabic, Apple above Google at the same
  size, at least 44 pt tall).
- **FR-003**: Tapping a provider button MUST open the provider's own sign-in. While it runs, the
  tapped button shows a spinner and every other sign-in control is disabled (A.16).
- **FR-004**: Closing the provider's sign-in MUST do nothing: no message, no navigation, controls
  enabled again.
- **FR-005**: After the provider sign-in, the app MUST send it to the server, which answers
  signed-in, registration-needed or link-needed. Each outcome leads to FR-006, FR-010 or FR-018
  respectively.
- **FR-006**: Signed-in MUST save the session as spec 003 does and land on the return path (guest
  selection and `from` kept), as a password sign-in does.
- **FR-007**: Every provider sign-in, account creation and link MUST carry this phone's push
  address under spec 008's rules (address prefetched, 3-second limit, earlier address cancelled
  first).
- **FR-008**: Any refusal of a provider sign-in by the server MUST:
  - leave the student signed out
  - show A.21's banner
  - sign out of the provider on this phone
  
  A "students only" refusal shows its own message asking for email and password.
- **FR-009**: Without a connection, the provider buttons MUST be disabled with the offline banner
  (A.22).

#### Complete your account (User Story 2)

- **FR-010**: Registration-needed MUST open Complete your account (A.17/A.18), prefilled with what
  the provider shared:
  - first and last name: editable, and empty when nothing was shared
  - email: locked, labelled with the provider
  - phone: empty, with +20 selected
- **FR-011**: Names and phone MUST be validated as on spec 003's Create account. The phone is
  required.
- **FR-012**: Continue MUST create a student account from the provider sign-in, the names, the
  provider's email and the phone, with no password. The student is then signed in, sees Account
  created (A.4) and lands on the return path.
- **FR-013**: A "phone already used" refusal MUST show under the phone field, with "Link it
  instead" opening A.23. An "email already
  exists" refusal MUST lead to Link account. Any other refusal shows a general message, with the
  form kept.
- **FR-014**: The consent line (Terms and Privacy Policy, spec 003) MUST show above or below
  Continue, as in A.17.
- **FR-015**: "Not you? Use another account" MUST sign out of the provider and reopen its
  sign-in.
- **FR-016**: Back MUST return to the starting screen, signed out of the provider, with nothing
  created.
- **FR-017**: If the provider shared no email, the email field MUST be editable and required.

#### Linking (User Story 3)

- **FR-018**: Link-needed MUST open Link account (A.19): provider and ApplyUni logos, the email
  locked, a password field with show/hide, Forgot password?, Link and sign in, Cancel.
- **FR-019**: Link and sign in MUST link the provider to the account and sign the student in
  (FR-006).
- **FR-020**: A wrong password MUST show A.20's message, keep the student on the screen and clear
  the field. Spec 003's rule of 5 failures and a 30-second wait applies.
- **FR-021**: Cancel or back MUST return to the starting screen, signed out of the provider, with
  nothing linked. Forgot password? opens spec 004's recovery with the email filled in.
- **FR-022**: Complete your account MUST offer "Already have an ApplyUni account? Link it
  instead", opening A.23. A.23 has an editable email and a password, links the provider to that
  account and signs in. Wrong credentials behave as in FR-020.
- **FR-023**: "Already linked to another account" MUST show its own message (as ST.7), with
  nothing changed.

#### Account deletion (User Story 4)

- **FR-024**: Delete account MUST be reachable from the signed-in Profile tab in one tap, and lead
  to AD.1, then AD.2.
- **FR-025**: AD.1 MUST list what gets deleted and the note about applications already sent. The
  wording is final once the backend confirms what deletion removes (Dependencies).
- **FR-026**: After AD.2's confirmation, a password account MUST enter its password (AD.3). A
  provider-only account MUST sign in again with its provider (AD.5). The provider sign-in is made
  right before the deletion request, so it is fresh.
- **FR-027**: The deletion request MUST carry that proof. A wrong password shows AD.4 and nothing
  is deleted, and spec 003's wait applies (5 wrong in a row, then 30 seconds). A closed provider
  sheet does nothing. A provider sign-in with a different account
  than the one this account uses deletes nothing, shows a message and stays on AD.5.
- **FR-028**: While deleting, the screen MUST lock (AD.6). Leaving the screen or a second tap must
  not send a second request.
- **FR-029**: A failed deletion MUST leave everything as it was (session, data), with AD.7's
  banner and a retry.
- **FR-030**: A successful deletion MUST, on this phone:
  - clear the session and every per-student store (spec 008's cleanup)
  - cancel the push address (spec 008)
  - sign out of the provider
  - for Apple, withdraw the app's Apple authorization
  
  Then it opens Welcome with the AD.8 confirmation. Language and onboarding-seen stay.
  Withdrawing Apple's authorization needs a fresh Apple sign-in. A provider-only Apple account
  gives one at AD.5. A password account that this phone knows is linked to Apple (FR-038) MUST,
  after the right password, continue with Apple once more ("One more step", AD.5b). The account is
  then deleted and the authorization withdrawn. Closing that Apple sheet deletes nothing and stays
  on AD.5b. When the phone doesn't know about an Apple link, nothing is withdrawn on the phone, and
  the backend is asked to withdraw it on its side (Dependencies).
- **FR-031**: Without a connection, Continue on AD.1 and the re-verify actions MUST be disabled
  with the offline banner (AD.9).

#### Profile (User Story 5)

- **FR-032**: At every sign-in (password, provider, after creation or link), the app MUST keep the
  student's first and last name, email, phone and whether the account has a password, securely on
  the phone, and clear them with the session. A session from before this version has no phone
  ("—") and counts as a password account.
- **FR-033**: The Profile tab MUST show PR.1/PR.2 for a signed-in student, with the sections and
  rows of the settings README, in that order. There is no loading or error state, because the data
  is on the phone.
- **FR-034**: The card MUST show initials: two letters for Latin names, the first letter of each
  part for Arabic names. It also shows the name, the email and one chip per known sign-in method.
- **FR-035**: Profile details (PR.3/PR.4) MUST show name, email, phone and sign-in methods, view
  only, with the note and button leading to Contact us.
- **FR-036**: Change password MUST show only for password accounts and open spec 004's flow (A.15).
  My documents opens spec 007's D.1.
- **FR-037**: Sign out MUST keep spec 003's confirmation and spec 008's push rules, and also sign
  out of the provider on this phone.
- **FR-038**: Known sign-in methods are:
  - the password, when the account has one
  - the provider used for a sign-in on this phone
  - providers linked on this phone
  
  The phone keeps which providers each account has across sign-outs. They are stored only under an
  unreadable fingerprint of the account, with no name, email or token. They are forgotten when:
  - the account is deleted
  - a password reset for the signed-in account is done on this phone
  - the server asks to link that provider again
  
  The app MUST NOT claim a method it hasn't seen. A provider's email shows only while the session
  that saw it lasts.
- **FR-039**: Offline, the Profile tab and details MUST still show, with the offline banner (PR.7).

#### Connected accounts (User Story 9)

- **FR-040**: Connected accounts MUST list Email and password, Google and Apple (Apple on iPhone
  only). Each row shows Connected, with the email when known, or Connect. The note says
  disconnecting is done through Contact us (ST.4).
- **FR-041**: On a password account, Connect MUST run the provider sign-in, then ask for the
  ApplyUni password in a sheet (ST.5), then link. Success shows ST.6 and its toast and updates the
  known methods (FR-038). A wrong password keeps the sheet open with a message, and spec 003's wait
  applies (5 wrong in a row, then 30 seconds). Already linked to
  another account shows ST.7.
- **FR-042**: On a provider-only account, Connect MUST NOT be offered for the other provider. A
  note explains why.
- **FR-043**: If the server reports that the provider is already linked to this same account, the
  row MUST turn Connected without an error.
- **FR-044**: Offline, Connect MUST be disabled with the offline banner (ST.8).

#### Settings rows (User Stories 6, 10)

- **FR-045**: Language MUST open ST.3. The choice switches the app immediately in every screen
  (right to left for Arabic) and is kept across launches. It is the same setting as Welcome's
  switch (spec 003).
- **FR-046**: Notifications MUST show On or Off from the phone's permission for this app. Off is
  highlighted with a hint (ST.1). A tap opens the phone's notification settings for the app. The
  value refreshes when the app comes back to the front. There is no in-app switch.
- **FR-047**: Privacy policy and Terms of use MUST open spec 003's pages in the in-app browser, with
  spec 003's failure message.
- **FR-048**: Version MUST show "version (build)".
- **FR-049**: Rate ApplyUni MUST be hidden while the store page isn't configured. Once configured,
  it opens the store page, and a failure shows a toast.

#### Contact us (User Story 7)

- **FR-050**: The form MUST ask for name, phone (country code inside the field, starting on +20)
  and a message of at most 500 characters, with a counter. Send is disabled until all three are
  filled.
- **FR-051**: For a signed-in student, name and phone MUST be prefilled from the profile and stay
  editable. Guests type them.
- **FR-052**: Send MUST validate the phone for its country and a non-blank message (CT.3), lock the
  form while sending (CT.4), replace the form with CT.5 on success, and on failure keep every
  field and show CT.6. Offline, Send is disabled and the text kept (CT.7).
- **FR-052a**: If a guest's send is refused because it needs an account, the app MUST keep the
  text and show CT.9: a note that sending needs an account, WhatsApp / Call / Email, and Sign in /
  Create account. After signing in, the student returns to the form with their text, and name and
  phone prefilled. No app change is needed once the server accepts guests.
- **FR-053**: Contact us MUST be reachable from the signed-in and guest Profile tabs and from
  Profile details.

#### Reach us (User Story 8)

- **FR-054**: WhatsApp and Call us MUST open sheets (ST.9, ST.10) listing the Apply Uni website's
  published contact points by country:
  - WhatsApp: Saudi Arabia (2), United Arab Emirates, Egypt, Sudan, Malaysia (2)
  - Call: the main number, then the United Arab Emirates, Egypt, Saudi Arabia (2), Malaysia and
    Sudan offices
  
  Each entry shows the country and its number, never a staff member's name. A second number in
  the same country is a separate entry.
- **FR-055**: Picking an entry MUST open a WhatsApp chat with it, or the dialler with the number
  ready. Email us opens a new mail to contact@applyuni.com.
- **FR-056**: When the target can't be opened, the app MUST show the CT.8 toast and stay put.
- **FR-057**: The contact points and the email MUST be changeable without changing any screen.

#### Guests (User Story 11)

- **FR-058**: A guest's Profile tab MUST show ST.2:
  - the sign-in card, whose Sign in and Create an account return to the Profile tab
  - Language, Reach us, Legal and About
  
  It MUST NOT show the profile card, Account, Notifications, Sign out or Delete account.

#### Application-status notifications (User Story 12)

- **FR-059**: A notification the server marks as an application status change, naming an
  application, MUST open that application's details (spec 007) when tapped in the list or as a
  push. The list tap also marks it read (spec 008). Back from the details leads to the list. Any
  other notification keeps spec 008's behaviour. **PROVISIONAL**: built on the backend guide's
  description (an application-status kind, with the application as its value) until a real status
  notification is captured (Dependencies).

#### All screens

- **FR-060**: Every screen in this spec MUST match its frames in English and Arabic (right to
  left). Each MUST work at text scale 1.3 and on a 360 × 640 phone, have 48 × 48 tap targets and
  accessible labels, and show loading, error and offline states where it talks to the server.
- **FR-061**: Every message MUST be localized. Server text is never shown raw.
- **FR-062**: Provider tokens, passwords, names, emails, phone numbers and contact messages MUST
  NOT appear in logs or crash reports.
- **FR-063**: Session expiry on any screen here MUST follow spec 003.

### Key Entities

- **Student profile (on the phone)**: first and last name, email, phone (may be unknown), and
  whether the account has a password. Written at sign-in and cleared with the session.
- **Known sign-in methods (on the phone)**: which providers an account has, kept under an
  unreadable fingerprint of the account across sign-outs (FR-038). It holds no name, email or
  token.
- **Provider sign-in**: the provider (Google or Apple) and what it shared (name, email, maybe a
  relay address), plus a short-lived proof of the sign-in. It is used for one request and never
  kept.
- **Sign-in outcome**: signed in, registration needed (with what the server echoes of name and
  email), or link needed.
- **Contact message**: name, phone, message (≤ 500 characters). Sent once, never kept after
  success.
- **Contact point**: country, kind (WhatsApp or call), number. Plus the support email. Configured,
  not typed into screens.
- **Deletion request**: the proof (password or a fresh provider sign-in). Its result is deleted or
  refused.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A returning student with a linked provider signs in from Sign in in at most 3 taps,
  in under 10 seconds on a normal connection.
- **SC-002**: A first-time provider student completes their account (name check plus phone) in
  under 1 minute.
- **SC-003**: Closing the provider's sheet leaves the screen unchanged, with no message, in every
  try (10 of 10 on each platform).
- **SC-004**: An existing password student links Google with one password entry. Every later
  Google sign-in goes straight in, in every try.
- **SC-005**: A student reaches the deletion confirmation in 3 taps from the Profile tab and
  finishes deletion in under 1 minute. Afterwards:
  - the old credentials and provider no longer sign in to that account
  - no personal data of the student remains on the phone (checked in the app's storage)
  - no push arrives on the phone for them
- **SC-006**: Switching language changes every visible screen within 1 second and survives a
  restart.
- **SC-007**: Each Reach us entry opens its target app, or shows the "couldn't open" message,
  within 2 seconds, with no crash, on both platforms.
- **SC-008**: A failed or offline contact send keeps 100% of the typed text.
- **SC-009**: Every screen passes the English and Arabic checks at text scale 1.3 and 360 × 640
  with no overflow.
- **SC-010**: A privacy check of logs and crash reports during a full run of every story finds no
  token, password, name, email, phone number or message.
- **SC-011**: Apple's and Google Play's account-deletion requirements are met, checked against each
  store's current published rule before release (010):
  - deletion starts in the app
  - it deletes the account, not just deactivates it
  - Apple sign-in authorization is withdrawn
  - Play gets a web link for deletion requests

## Assumptions

- **Server replies are unknown until captured** (CLAUDE.md §5). Nothing in this spec is built on
  guessed replies unless it is marked provisional. The backend's guide describes three outcomes for
  a provider sign-in, and messages for the cases above. The exact shapes are captured on the dev
  server with the approved budget:
  - provider sign-ins ≤ 8
  - creations with a provider ≤ 2
  - links ≤ 5
  - deletions ≤ 3
  - password throwaways ≤ 2
  - password sign-ins ≤ 4
  - contact sends ≤ 2
  - sign-outs ≤ 3
  - account #31 excluded
- **Google captures use a throwaway Gmail** that Claude creates on the emulator. Claude turns on
  Google sign-in in the dev Firebase project only (Maro, 2026-12-08).
- **Apple is built to the same outcomes as Google and stays provisional** until it is captured on
  an iPhone.
- **The contact form takes no email**, because the server's form has name, phone and message only.
  Whether a guest can send without a session is captured. If the server requires a session,
  FR-052a applies, and the backend is asked to accept guests.
- **The contact points** come from https://applyuni.com/contact (read 2026-12-08). The website's
  Malaysia call link drops digits, so the number shown on the page is used. They are re-checked
  before release.
- **After a wrong password**, the password field clears and the email stays (as on spec 003's Sign
  in).
- **The account-deletion README is out of date.** AD.3 and AD.5 there say re-verification goes
  through a sign-in, while this spec sends the proof with the delete request (Clarifications). The
  plan updates the README.
- **If the captures show the server already sends an account's sign-in methods**, the plan asks
  Maro whether to use them instead of FR-038.

## Dependencies

- **Specs**:
  - 003: session, guest return paths, language switch, A.4, A.12, A.13, Terms/Privacy pages,
    attempt limits
  - 004: change password, recovery
  - 007: My documents, application details
  - 008: push address, sign-out cleanup, notifications
- **Firebase**: Google sign-in enabled in each project. Prod (`abeer-applyuni`) is set up before
  release, and the prod server accepts only prod's sign-ins (backend note, 2026-12-07).
- **Apple Developer account**: Sign in with Apple on both app ids, and the authorization-withdrawal
  setup. There is no access yet, so this is a release blocker.
- **Backend**:
  - what deletion removes, and what happens to applications already sent (AD.1)
  - withdrawing Apple's authorization for a deleted account whose Apple link this phone didn't
    know (FR-030)
  - the "students only" refusal stays provisional (no staff account to capture it)
  - the meaning of the notification kinds (FR-059). Capturing a real status notification needs
    someone with back-office access to change an application's status on a dev throwaway. That
    throwaway needs 2 uploads and 1 application send first, outside the approved budget, and Maro
    approves them. The push half also waits on spec 008's T060 (the backend sends no push yet).
  - sign-out still answers with the website's redirect (spec 008)
  - prod captures of every reply here
- **Store setup (010)**: Google Play's account-deletion web link (a page where a student can ask for
  deletion without the app), store ids for Rate ApplyUni.
- **Maro's review**: the Claude-drawn frames (A.16–A.23, PR.1–PR.7, ST.1–ST.10, CT.1–CT.8,
  AD.1–AD.9, AD.5b, CT.9), and the strings.

## Out of Scope

- Editing the profile (name, email, phone) in the app.
- Disconnecting a sign-in method, setting a password from settings, or changing the email.
- Facebook sign-in, and Apple sign-in on Android.
- Dark mode, an in-app notification switch, and per-type notification preferences.
- Showing application statuses beyond opening the application (no status in V1).
