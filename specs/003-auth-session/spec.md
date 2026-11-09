# Feature Specification: Authentication & Session

**Feature Branch**: `003-auth-session`

**Created**: 2026-10-26

**Status**: Draft

**Input**: User description: "Authentication and session for the Apply Uni student app:
registration, login, staying logged in, logout, and protecting the app behind login. Use the
designs in docs/design/auth/ and the shell from spec 002." (Full description: why, users, seven
user stories, field rules, edge cases, acceptance criteria, real-API-data rule and out-of-scope
list, captured in the requirements below.)

## Clarifications

### Session 2026-10-26 (Maro)

- Q: The designs offer "Continue as guest" on Create account and Sign in, but the brief allows only
  auth screens without a session. → A: Guest mode is in this spec. Guests browse Explore; anything
  that needs an account asks them to sign in or create one.
- Q: Phone number? → A: Required. The Create account design was updated with a "Phone" row: a
  country-code picker beside the number field.
- Q: Confirm password? → A: No. A single password field with a show/hide control, as designed.
- Q: Which code does the country-code picker start on? → A: Always +20 (Egypt).
- Q: Which countries does the picker list? → A: All countries with an international dialling code,
  searchable, with names in English and Arabic.
- Q: A guest closes the app and reopens it. What opens? → A: The shell, still as a guest, until
  they sign in or create an account.
- Q: What do Saved, Applications and Profile show to a guest? → A: A sign-in prompt built from the
  existing empty-state component: an icon, a short line (e.g. "Sign in to see your applications")
  and "Sign in" / "Create account" buttons. After signing in the student returns to that tab.
- Q: Guest mode isn't in CLAUDE.md. → A: Amend it. CLAUDE.md v1.10 adds guest browsing to V1 and
  to roadmap row 003.
- Q: Does the university list answer without a session? → A: Not yet: it answers `401` (checked
  2026-10-26). The backend will make it public; until then this blocks guest mode's release.
- Q: May a package supply the country list? → A: Yes, if needed.
- Q: Who designs the four missing frames? → A: Claude Code, from the app's design tokens (A.10–A.13).
- Q: Where do the Terms and Privacy Policy links point? → A: Abeer's existing pages,
  `https://abeereducation.com/terms` and `https://abeereducation.com/privacy-policy` (Arabic only
  today), for both app languages, opened in an in-app browser.
- Q: Should Sign in have a language switch when it's the first screen? → A: Yes. When Sign in is
  the first screen, Welcome's language pill sits in its top row (A.10). Create account keeps its
  step indicator and gets no pill.
- Q: After several wrong passwords in a row, should the app make the student wait? → A: Yes.
  After 5 wrong-credential failures in a row, Sign in is disabled for 30 seconds with a
  countdown. A lockout or rate-limit reply from the server also shows a localized "Too many
  attempts" message.
- Q: If the saved session has no readable expiry, should the app ever sign the student out on its
  own? → A: No. A session ends only at its own expiry time (if it has one), on sign-out, or when
  the server rejects it; there is no inactivity timer.

### Resolved from the designs (2026-10-26)

The brief left several questions open that the auth designs already answer. They are recorded
here as decisions so Maro can confirm or overturn them.

- Q: After registering, is the student signed in, sent to sign-in, or asked to verify their email?
  → A: Signed in. The design's "Account created" screen says "You're in, {first name}" and
  "Signed in as {email}", and the design notes say sign-up has no email verification step.
  Whether the server returns a session on account creation or the app signs in right after is
  a capture item (see Dependencies).
- Q: Is the welcome/onboarding flow in scope? → A: Yes. The designs have Welcome (step 1 of 3),
  How it works (2 of 3) and Create account (3 of 3), shown once.
- Q: Terms and privacy acceptance: a required checkbox? → A: No checkbox. The design shows a
  consent line under the button: "By creating an account you agree to our Terms and Privacy
  Policy", with both words as links.
- Q: Password rules? → A: At least 6 characters, as the design's helper text says ("At least 6
  characters"), and at most 100. The server's real rule must still be confirmed with a captured
  response, since the design notes list the minimum as open.
  **Updated 2026-10-27 (Maro, phase 4):** the captured replies showed the server's rules: at least
  6 characters, with an English capital letter (A–Z), an English small letter (a–z), a number
  (0–9) and a symbol (any other character, a space or an Arabic letter included). The app checks
  the same rules before sending, and while the student types the password it shows the rules as
  a checklist, each point ticked once it is met.
- Q: Is the username a field? → A: No. The design has no username field, so the app derives it
  from the email. "Email already in use" and "username already in use" therefore become one
  message to the student.
- Q: Name rules? → A: Required, at most 50 characters each, any script (Arabic letters allowed).
- Q: Which design screens belong to this spec? → A: Welcome, How it works, Create account,
  Account created and Sign in. The four password-reset screens belong to spec 004; until then
  "Forgot password?" opens a placeholder screen.

## Design Sources

The Claude Design exports below are the source of truth for every screen in this spec. Where this
spec and an export disagree on a visual value, the export wins, except where CLAUDE.md or
accessibility rules override it.

| Screen               | Exports (EN and AR, 402 × 874)                                        |
| -------------------- | --------------------------------------------------------------------- |
| All auth screens     | `docs/design/auth/Auth Screens.dc.html`, `docs/design/auth/README.md` |
| A.1 Welcome          | `docs/design/auth/en/A1-welcome.png`, `ar/A1-welcome.png`             |
| A.2 How it works     | `docs/design/auth/en/A2-how-it-works.png`, `ar/A2-how-it-works.png`   |
| A.3 Create account   | `docs/design/auth/en/A3-create-account.png`, `ar/…` (with Phone)      |
| A.4 Account created  | `docs/design/auth/en/A4-account-created.png`, `ar/…`                  |
| A.5 Sign in          | `docs/design/auth/en/A5-sign-in.png`, `ar/…`                          |
| A.10–A.13 additions  | `docs/design/auth/Auth Additions.dc.html`, `en/A10…A13`, `ar/A10…A13` |
| Brand marks          | `docs/design/auth/assets/`                                            |

A.3 includes the Phone row (updated by Maro, 2026-10-26). Its mockup shows +971; the app starts
on +20 (FR-006).

The additions were built by Claude Code from the design tokens and the existing exports, at
Maro's request (2026-10-26). They are not Claude Design exports, so Maro reviews them:

- **A.10 Sign in · session expired**: a first-screen Sign in, with the language pill instead of a
  back control, the tint banner under the title ("Your session has expired. Please sign in
  again.") and empty fields.
- **A.11 Profile · temporary sign-out**: the Profile tab root with the signed-in student's name and
  email and a "Sign out" row.
- **A.12 Sign-out confirmation**: a bottom sheet over A.11 with "Sign out" and "Cancel".
- **A.13 Country-code picker**: a tall bottom sheet over A.3 with a search field, the selected
  country and the full list.

The guest sign-in prompt has no frame: it uses the existing empty-state component (Maro,
2026-10-26).

## User Scenarios & Testing *(mandatory)*

The users of this spec are prospective university students (V1 has students only). Every later
feature — applying, my applications, documents, notifications, profile — belongs to one student
account, so this spec is what lets a student get in, stay in, and get out safely.

### User Story 1 - Create a student account (Priority: P1)

A new student creates an account on their phone with their first name, last name, email, phone
number and a password. Every account the app creates is a student account. Mistakes are pointed out next to
the field they belong to, and an email that already has an account gets a clear message. Once
the account exists the student is signed in, sees a short "You're in" confirmation, and goes on
to explore.

**Why this priority**: Without an account, a student can't save, apply or track anything. It is
the entry point for every new user.

**Independent Test**: On a fresh install, go through Welcome → How it works → Create account with
valid details, see the Account created screen with the student's first name and email, tap
"Start exploring" and land on the shell. Repeat with invalid values and with an email that
already has an account.

**Acceptance Scenarios**:

1. **Given** the Create account screen, **When** the student enters a valid first name, last
   name, email, phone number and password and taps "Create account", **Then** the button shows a loading state,
   a student account is created, the student is signed in, and the Account created screen shows
   "You're in, {first name}" and "Signed in as {email}".
2. **Given** the Account created screen, **When** the student taps "Start exploring", **Then** the
   shell opens on the Explore tab (or on the screen they were trying to open, see User Story 4)
   and the back button can't return to the auth screens.
3. **Given** a field the student has left, **When** its value is invalid (empty, bad email
   format, name over 50 characters, phone number of the wrong length or with letters, password
   under 6 characters), **Then** a localized message
   appears under that field; it updates as they type and disappears once the value is valid.
4. **Given** one or more invalid fields, **When** the student taps "Create account", **Then**
   nothing is sent, every invalid field shows its message, and focus moves to the first one.
5. **Given** an email that already has an account, **When** the student submits, **Then** a
   message under the email field says an account with this email already exists and points them
   to Sign in; the other values stay in the form.
6. **Given** the student types an email with spaces around it or capital letters, **When** they
   submit, **Then** the account is created with the trimmed, lower-case email, and the password
   is sent exactly as typed.
7. **Given** the consent line under the button, **When** the student taps "Terms" or "Privacy
   Policy", **Then** the matching page on Abeer's website opens in an in-app browser, and the form
   keeps its values when they close it.
8. **Given** the Create account screen, **When** the student taps "Already have an account? Sign
   in", **Then** the Sign in screen opens.
9. **Given** the Phone row, **When** the screen opens, **Then** the country code shows +20;
   **When** the student taps it, **Then** a searchable list of all countries (names in the app's
   language, with their codes) opens, and choosing one updates the code.
10. **Given** a phone number typed with spaces or a leading zero (e.g. "010 1234 5678" with +20),
    **When** the student submits, **Then** the server receives the full international number
    (+20 followed by the digits, without the leading zero).

---

### User Story 2 - Sign in (Priority: P1)

A returning student signs in with their email and password. A wrong email or password gets one
message that doesn't say which one was wrong or whether the email has an account. While the
request runs, the button shows loading and a second tap does nothing.

**Why this priority**: Every returning student (and every student whose session ended) needs it.
Together with User Story 1 it is the minimum viable auth.

**Independent Test**: With an existing test account, sign in from the Sign in screen and land on
the shell. Then try a wrong password and an unknown email and check both show the same message.

**Acceptance Scenarios**:

1. **Given** the Sign in screen, **When** the student enters a registered email and the right
   password and taps "Sign in", **Then** the button shows loading, the session is saved on the
   device, and the shell opens on the Explore tab (or on the screen they were trying to open).
2. **Given** a wrong password, or an email with no account, **When** the student taps "Sign in",
   **Then** the same single message appears (for example "Email or password is incorrect"), the
   email stays filled in, and the password field is cleared.
3. **Given** a sign-in request in progress, **When** the student taps "Sign in" again, **Then** no
   second request is sent.
4. **Given** an empty or badly formatted email, or an empty password, **When** the student taps
   "Sign in", **Then** nothing is sent and the field messages appear.
5. **Given** the Sign in screen, **When** the student taps "Forgot password?", **Then** a
   placeholder screen for password recovery opens (spec 004 replaces it), with a way back.
6. **Given** the Sign in screen, **When** the student taps "Create an account", **Then** the Create
   account screen opens.
7. **Given** the password field, **When** the student taps the eye icon, **Then** the password is
   shown or hidden, and the icon's accessible label says which action it performs.
8. **Given** 4 wrong-credential failures in a row, **When** the 5th attempt also fails, **Then**
   the Sign in button is disabled for 30 seconds and shows a countdown ("Try again in 30 s"); when
   it reaches zero the button works again.
9. **Given** Sign in is the first screen (no back control), **When** the student taps the language
   pill, **Then** the app switches language and direction immediately and keeps the choice; the
   typed values stay.

---

### User Story 3 - Stay signed in (Priority: P1)

A student who signed in earlier opens the app and goes straight to the shell, without the sign-in
screen. If their session has expired in the meantime, they land on Sign in with a short "Your
session has expired, please sign in again" message.

**Why this priority**: Signing in on every launch would make the app unusable day to day.

**Independent Test**: Sign in, kill the app, reopen it: the shell opens with no sign-in screen in
between. Then make the saved session expire and reopen: Sign in shows the session-expired message.

**Acceptance Scenarios**:

1. **Given** a saved session that hasn't expired, **When** the app is launched, **Then** the
   splash screen gives way directly to the shell; the sign-in screen is never shown, not even
   for a moment.
2. **Given** a saved session whose expiry time has passed, **When** the app is launched, **Then**
   the saved session is cleared and Sign in opens with the session-expired message.
3. **Given** no saved session, onboarding already seen and no guest mode, **When** the app is
   launched, **Then** Sign in opens without any message (a guest gets the shell, User Story 8).
4. **Given** a saved session that is unreadable or damaged, **When** the app is launched, **Then**
   it is treated as no session: it is cleared and Sign in (or Welcome on a first launch) opens.

---

### User Story 4 - Protected areas (Priority: P1)

Without a session, a student can reach the auth screens and, as a guest, the Explore area. Every
screen that holds or creates personal data (Saved, Applications, documents, notifications,
Profile, applying), including one opened from a link or a notification, needs an account: the
student is asked to sign in first and then goes on to that screen.

**Why this priority**: Applications, documents and profile hold personal data; none of it may be
reachable without a session.

**Independent Test**: While signed out, open a link to an application screen: Sign in opens. Sign
in: the requested screen opens. While signed in, open a link to Sign in: the shell stays.

**Acceptance Scenarios**:

1. **Given** no session and no guest mode, **When** a screen that needs an account is requested
   (by navigation, link or notification), **Then** Sign in opens instead and the requested screen
   is remembered.
2. **Given** a remembered screen, **When** the student signs in (or creates an account and taps
   "Start exploring"), **Then** the remembered screen opens instead of the default Explore tab.
3. **Given** a remembered screen that no longer exists or can't be opened, **When** the student
   signs in, **Then** the Explore tab opens.
4. **Given** a valid session, **When** a public auth screen is requested, **Then** the student
   stays in (or is sent to) the shell.
5. **Given** a guest, **When** a screen that needs an account is requested by a link or
   notification, **Then** Sign in opens with that screen remembered, as in scenario 1.

---

### User Story 5 - Session ends while using the app (Priority: P2)

If the server rejects the student's session at any point, the app signs them out once — not once
per failed request — removes their data from the device, and shows the session-expired message on
Sign in. After signing in again they come back to the screen they were on where possible.

**Why this priority**: There is no way to renew a session silently, so every long-lived install
will hit this. It must be calm and safe, but it is rarer than the flows above.

**Independent Test**: Signed in, invalidate the session on the server (or make several screens'
requests get rejected at once): exactly one sign-out happens and Sign in shows the message once.
Sign in again: the previous screen opens.

**Acceptance Scenarios**:

1. **Given** a signed-in student, **When** the server rejects the session on any request, **Then**
   the session and the student's data are removed from the device and Sign in opens with the
   session-expired message.
2. **Given** several requests rejected at about the same time, **When** the rejections arrive,
   **Then** the student is signed out exactly once and sees exactly one message.
3. **Given** a sign-out caused by an expired session, **When** the same student signs in again,
   **Then** the screen they were on opens again where possible, otherwise the Explore tab.
4. **Given** a sign-out caused by an expired session, **When** a different student signs in on
   the same device, **Then** the Explore tab opens, never the previous student's screen.
5. **Given** a wrong password on the Sign in screen, **When** the server rejects it, **Then** it is
   treated as wrong credentials (User Story 2), not as an expired session.

---

### User Story 6 - Sign out (Priority: P2)

From the Profile tab (a temporary entry until spec 010 builds the profile screen) the student
signs out after confirming. Signing out always works on the device, even offline or when the
server call fails: the session and all of the student's data are removed from the phone and Sign
in opens.

**Why this priority**: Students share and lose phones. Leaving must be reliable, but it is needed
less often than getting in.

**Independent Test**: Signed in, go to the Profile tab, tap "Sign out", confirm: Sign in opens and
reopening the app doesn't restore the session. Repeat in airplane mode.

**Acceptance Scenarios**:

1. **Given** the Profile tab, **When** the student taps "Sign out", **Then** a confirmation asks
   whether they want to sign out, with "Sign out" and "Cancel".
2. **Given** the confirmation, **When** the student taps "Cancel" (or dismisses it), **Then**
   nothing changes.
3. **Given** the confirmation, **When** the student confirms, **Then** the server is told about the
   sign-out if it can be reached, the session and the student's data are removed from the device,
   and Sign in opens with no message; back can't return to the shell.
4. **Given** no internet connection or a failing server, **When** the student confirms, **Then**
   the result on the device is the same as in scenario 3, with no error shown.
5. **Given** a signed-out device, **When** the app is reopened, **Then** Sign in opens; the
   language choice and "onboarding seen" are kept.

---

### User Story 7 - Welcome and how it works (Priority: P3)

On the first launch the student sees the Welcome screen (with a language switch) and a "How it
works" screen that lead into Create account. After that the app opens on Sign in or the shell.

**Why this priority**: It sets expectations and lets students pick Arabic before typing anything,
but the app works without it.

**Independent Test**: Fresh install: Welcome opens; "Start exploring" → How it works → Create
account. Kill and reopen: Sign in opens, not Welcome.

**Acceptance Scenarios**:

1. **Given** a first launch with no session, **When** the app opens, **Then** the Welcome screen
   shows, with its step indicator on step 1 of 3.
2. **Given** the Welcome screen, **When** the student taps the language button, **Then** the app
   switches language (English ⇄ العربية) immediately, flips direction for Arabic, and keeps the
   choice for later launches.
3. **Given** the Welcome screen, **When** the student taps "Start exploring", **Then** How it works
   (2 / 3) opens; its "Continue" opens Create account (3 / 3); back goes one step back.
4. **Given** the Welcome screen, **When** the student taps "I already have an account", **Then**
   Sign in opens.
5. **Given** the student has reached Create account or Sign in once, **When** the app is launched
   again without a session (and not as a guest), **Then** Sign in opens and Welcome is not shown
   again.

---

### User Story 8 - Browse as a guest (Priority: P2)

A student who isn't ready to sign up taps "Continue as guest" on Create account or Sign in and
browses Explore. Saved, Applications and Profile show a prompt to sign in or create an account.
The app remembers the guest choice, so it reopens in the shell, until the student signs in or
creates an account.

**Why this priority**: It lets curious students look around before giving their details, which
the design asks for, but every core flow works without it.

**Independent Test**: Fresh install → Sign in → "Continue as guest": the shell opens on Explore.
Open Saved, Applications and Profile: each shows the sign-in prompt. Kill and reopen: the shell
opens as a guest. Tap "Sign in" on a prompt and sign in: that tab opens with the student's data.

**Acceptance Scenarios**:

1. **Given** Create account or Sign in, **When** the student taps "Continue as guest", **Then**
   the shell opens on the Explore tab without any account, and the auth screens leave the back
   history.
2. **Given** a guest, **When** they open Saved, Applications or Profile, **Then** the tab shows an
   icon, a short line saying an account is needed for it, and "Sign in" and "Create account"
   buttons.
3. **Given** a guest on one of those prompts, **When** they tap "Sign in" or "Create account" and
   finish, **Then** they return to that tab, now signed in.
4. **Given** a guest on Sign in or Create account (opened from a prompt), **When** they go back,
   **Then** they return to the shell as a guest.
5. **Given** a guest, **When** the app is closed and reopened, **Then** the shell opens on
   Explore as a guest; Welcome and Sign in aren't shown.
6. **Given** a guest, **When** they sign in or create an account, **Then** guest mode ends; after
   a later sign-out the app opens on Sign in, not as a guest.
7. **Given** a guest, **When** any screen is shown, **Then** nothing personal is shown or stored,
   and no sign-out action is offered.

---

### Edge Cases

- **No internet on submit** (create account or sign in): nothing is sent, the entered values stay,
  and the offline message is shown. When the connection returns the student can submit again.
- **Server too slow or unreachable**: the loading state ends after the network time limit and a
  localized "couldn't reach the server, try again" message is shown; the values stay.
- **Account created but the reply was lost** (timeout after the server created it): a retry gets
  "an account with this email already exists", and the message points to Sign in, so the student
  isn't stuck.
- **Account created but the automatic sign-in fails**: the student is taken to Sign in with the
  email filled in and a message that the account was created and they can sign in.
- **Server validation errors**: when the server names the field, the message appears under that
  field; otherwise one message appears above the button. Raw server text is shown only once it is
  confirmed to be user-facing and localized.
- **Unexpected server error** (5xx or an unreadable reply): a generic localized error with the
  values kept.
- **Repeated taps** on any submit button: one request at most until it finishes.
- **Back during a request**: while create account or sign in is in progress, back is ignored, so
  the result can't land on a screen the student has left.
- **Switching between Create account and Sign in** repeatedly: back doesn't walk through a long
  chain of the two; each switch replaces the other screen.
- **Terms or Privacy page while offline**: the in-app browser shows its own error; closing it
  returns to the form with its values kept.
- **Small phones (360 × 640) with the keyboard open**: the focused field and the submit button stay
  visible by scrolling; nothing overflows at text scale 1.3 in either language.
- **Keyboard actions**: "next" moves to the next field; "done" on the last field submits.
- **Autofill**: email and password fields accept the system's saved-password suggestions, and the
  create-account password field accepts a suggested strong password.
- **Phone number in Arabic**: the code and the number stay left-to-right (as in the design); Arabic
  digits typed on an Arabic keyboard are accepted and sent as Western digits.
- **Phone number pasted with its code** (e.g. "+20 10 1234 5678" pasted into the number field):
  the code is recognised and not doubled.
- **Phone number already used by another account**: when the server's reply names the phone
  field, the message appears under it; otherwise the general "couldn't create your account"
  message appears above the button. (Whether the server checks this at all is unknown: a
  second account with the same number in another form was accepted on 2026-10-26.)
- **Guest whose browsing needs the server while it's unreachable**: Explore shows its usual
  offline or error state; guest mode doesn't change it.
- **A guest's request rejected by the server** (e.g. while the university list still needs a
  session): the screen shows its error state. There is no session to expire, so there's no
  sign-out and no session-expired message.
- **Guest opens a link to Sign in or Create account**: the screen opens; back returns to the shell
  as a guest.
- **Names in Arabic or with spaces, hyphens or apostrophes** (e.g. "Al-Sayed", "O'Brien", "ليلى"):
  accepted. Leading and trailing spaces are removed before sending.
- **Email shown inside Arabic text** (Account created, messages): the email stays left-to-right.
- **Language changed on Welcome, then the student moves on**: every following screen uses the new
  language and direction immediately.
- **App sent to background mid-form and brought back**: the values are still there; the password
  fields may be cleared if the system ended the app.
- **Different emails during the wait**: the 30-second wait applies to the Sign in button whatever
  email is typed; it is a device-level pause, not a per-account lock.
- **Session-expired message**: shown once on Sign in; it doesn't come back after a successful
  sign-in or after the student leaves the screen.
- **Two sign-outs at once** (the student confirms sign-out while a rejected request also signs them
  out): one sign-out, no error, one Sign in screen.
- **A notification or link arrives while the app is on an auth screen and signed out**: the target
  is remembered and opened after sign-in (User Story 4).
- **Logs and crash reports**: passwords, session tokens, names, emails and phone numbers never
  appear in them, in any build.

## Requirements *(mandatory)*

### Functional Requirements

**Create account**

- **FR-001**: The Create account screen MUST ask for first name, last name, email, phone number
  (country code + number) and password, in the design's layout, with a show/hide control on the
  password.
- **FR-002**: Every account created by the app MUST be a student account; the app MUST NOT offer
  any other account type.
- **FR-003**: The app MUST validate on the device before sending:
  - first name and last name: required after trimming, at most 50 characters, any script;
  - email: required, valid format, at most 254 characters;
  - phone number: required; digits only once spaces, dashes and brackets are removed; a valid
    length for the chosen country, and at most 15 digits including the country code;
  - password: at least 6 and at most 100 characters, never trimmed, with at least one English
    capital letter (A–Z), one English small letter (a–z), one number (0–9) and one symbol (any
    character that is not an English letter or a number). While the student enters the password,
    the app MUST show these rules as a checklist and tick each one as it is met (Maro,
    2026-10-27). A password the server still rejects MUST mark the password field, never show
    the server's text.
- **FR-004**: The app MUST derive the account's username from the email; the student never sees or
  types a username.
- **FR-005**: The app MUST send the email trimmed and lower-cased and the names trimmed, and MUST
  send the password exactly as typed.
- **FR-006**: The phone number MUST be required. The country code MUST start on +20 (Egypt) and be
  changeable from a searchable list of all countries, named in the app's language. The app MUST
  send the full international number: "+", the country code, then the national number without
  spaces or a leading zero.
- **FR-007**: The password MUST be entered once, in a single field with a show/hide control;
  there is no "confirm password" field.
- **FR-008**: Field messages MUST appear once the student leaves a field or taps the submit
  button, MUST update as they type after that, and MUST be localized.
- **FR-009**: When the email already has an account, the app MUST say so under the email field and
  offer a way to Sign in.
- **FR-010**: The Create account screen MUST show the consent line "By creating an account you
  agree to our Terms and Privacy Policy". "Terms" MUST open `https://abeereducation.com/terms` and
  "Privacy Policy" `https://abeereducation.com/privacy-policy`, in both app languages, in an in-app
  browser the student closes to return to the form with its values kept. The addresses MUST be
  changeable without touching the screens (English pages may come later).
- **FR-011**: After the account is created, the student MUST be signed in and see the Account
  created screen with their first name and email; its "Start exploring" MUST open the shell (or the
  remembered screen) and remove the auth screens from the back history.

**Sign in**

- **FR-012**: The Sign in screen MUST ask for email and password, with a show/hide control on the
  password, and validate both on the device (email required and well-formed, password required).
  The email MUST be sent trimmed and lower-cased and the password exactly as typed.
- **FR-013**: Wrong credentials and an unknown email MUST produce the same single message, which
  MUST NOT reveal whether the email has an account. The password field MUST be cleared after it.
- **FR-014**: "Forgot password?" MUST open a placeholder password-recovery screen until spec 004
  replaces it.
- **FR-015**: The sign-in request MUST leave room for the device's push token (spec 009 sends it);
  this spec sends none.

**Session**

- **FR-016**: On successful sign-in or account creation, the app MUST save the session securely on
  the device, together with the student's identity details needed by the app (name, email).
- **FR-017**: At launch, the app MUST decide between Welcome, Sign in, the shell (signed in) and the
  shell as a guest while the splash screen is still showing, so the wrong screen never flashes.
- **FR-018**: A saved session whose expiry time has passed MUST be cleared at launch, and Sign in
  MUST show the session-expired message.
- **FR-018a**: The first launch after the app is installed MUST NOT restore a session left by an
  earlier install (some phones keep the app's secure data after an uninstall); everything the
  app keeps securely MUST be cleared on that launch. Added 2026-10-27 (Maro, phase 5).
- **FR-019**: When the server rejects the session on any request, the app MUST sign the student
  out once, however many requests were rejected, and show the session-expired message once on
  Sign in.
- **FR-020**: A rejection of the sign-in request itself MUST be treated as wrong credentials, never
  as an expired session.
- **FR-021**: There is no way to renew a session; the app MUST NOT retry rejected requests. The
  app MUST NOT end a session for inactivity either: a session ends only at its own expiry time
  (when it carries one), on sign-out, or when the server rejects it.

**Sign out**

- **FR-022**: The Profile tab MUST offer a temporary "Sign out" action until spec 010 builds the
  profile screen.
- **FR-023**: Sign out MUST ask for confirmation first.
- **FR-024**: On confirmation, the app MUST tell the server when it can, and MUST — whatever the
  server's answer or the connection — remove the session, the student's identity details and any
  per-student cached data from the device, and open Sign in with no way back to the shell.
- **FR-025**: Sign out and session expiry MUST keep device-level preferences (language, onboarding
  seen).

**Protected app and navigation**

- **FR-026**: Without a valid session, only the auth screens (Welcome, How it works, Create
  account, Account created, Sign in, password recovery) MUST be reachable, plus, for a guest, the
  shell's Explore area and the sign-in prompts of FR-041.
- **FR-027**: A request for a screen that needs an account, made without a session — by
  navigation, link or notification — MUST open Sign in and remember the requested screen; after
  sign-in or account creation the remembered screen MUST open, or the Explore tab if it can't.
- **FR-028**: After a session expiry, the screen the student was on MUST be remembered and reopened
  after the same student signs in again; if a different student signs in, the Explore tab MUST
  open. Telling the two apart MUST NOT require keeping the previous student's personal details on
  the device after sign-out (how is a plan decision).
- **FR-029**: With a valid session, requests for public auth screens MUST lead to the shell.
- **FR-030**: "Continue as guest" on Create account and Sign in MUST open the shell on Explore in
  guest mode and remove the auth screens from the back history.

**Welcome and how it works**

- **FR-031**: On a launch with no session and onboarding not yet seen, the app MUST open Welcome.
  Welcome → "Start exploring" → How it works → "Continue" → Create account, with the design's step
  indicators (1 of 3, 2 / 3, 3 / 3); "I already have an account" MUST open Sign in.
- **FR-032**: Welcome MUST offer the language switch from the design, and so MUST Sign in when it
  is the first screen (its top row, where the hidden back control would be, as in A.10). Switching
  MUST apply at once, flip direction for Arabic, and persist. No other auth screen has the switch.
- **FR-033**: Onboarding MUST be marked as seen the first time the student reaches Create account
  or Sign in, and Welcome MUST NOT open by itself after that.

**All auth screens**

- **FR-034**: Every submit action MUST have a loading state that blocks repeat submission, an error
  state with the values kept, and an offline state that sends nothing.
- **FR-035**: All auth screens MUST match the designs in English and Arabic (right-to-left), stay
  usable with the keyboard open, and not overflow at text scale 1.3 on a 360 × 640 phone.
- **FR-036**: All text MUST be localized; messages from the server MUST NOT be shown raw unless
  they are confirmed to be user-facing and localized.
- **FR-037**: Passwords, session tokens, names, emails and phone numbers MUST NOT appear in logs or
  crash reports.
- **FR-038**: Each screen's controls MUST have accessible labels, meet the minimum tap target, and
  read in a sensible order in both directions.

**Guest mode**

- **FR-039**: Guest mode MUST be remembered on the device across launches until the student signs
  in or creates an account; it MUST end then, and MUST NOT return after a later sign-out.
- **FR-040**: A guest MUST be able to use the Explore area. What it contains is built by spec 005;
  until then it is 002's placeholder.
- **FR-041**: For a guest, the Saved, Applications and Profile tabs MUST show a sign-in prompt
  built from the existing empty-state component: an icon, a localized line saying an account is
  needed for that tab, and "Sign in" and "Create account" buttons. After signing in or creating an
  account from a prompt, the student MUST return to that tab.
- **FR-042**: A guest MUST NOT be offered sign-out, and no personal data MUST be stored for a
  guest.
- **FR-043**: Later specs MUST be able to ask a guest to sign in at the moment of an action (e.g.
  saving a programme or applying) and return them to it afterwards, using the same remembered
  destination as FR-027. Changed by spec 005 FR-026: a guest sees the account sheet first; see
  specs/005-university-discovery/contracts/catalogue-routing.md §3.

**Sign-in attempts**

- **FR-044**: After 5 wrong-credential failures in a row on the device, the Sign in button MUST be
  disabled for 30 seconds and show a localized countdown, announced to screen readers. Only
  wrong-credential replies count; offline, timeout and server errors don't. A successful sign-in
  resets the count. The wait MUST survive closing and reopening the app, and MUST NOT require
  storing the email typed.
- **FR-045**: When the server answers a sign-in with a lockout or rate-limit reply (shape to be
  captured), the app MUST show a localized "Too many attempts, try again later" message instead
  of the wrong-credentials message.

### Key Entities

- **Student account**: a person registered as a student. Has first name, last name, email (also
  the sign-in identifier), a username derived from the email, a password the app never stores,
  and a phone number in international form (country code + national number).
- **Session**: the proof that a student is signed in. Saved securely on the device, sent with
  every non-public request, has an expiry time if the server provides one, and ends on sign-out,
  expiry or server rejection.
- **Signed-in student**: the identity details the app keeps while a session exists (name, email),
  used on screens such as Account created; removed with the session.
- **Remembered destination**: the screen the student asked for (or was on) when they were sent to
  Sign in; used once after sign-in and tied to the student it belonged to.
- **Onboarding seen**: a device-level flag, not tied to any student, kept across sign-outs.
- **Guest mode**: a device-level flag meaning "browse without an account"; set by "Continue as
  guest", cleared by signing in or creating an account. Holds no personal data.
- **Sign-in attempts**: a device-level count of consecutive wrong-credential failures and, once it
  reaches 5, the time the 30-second wait ends. Holds no email or other personal data.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A new student can go from first launch to the shell, creating an account, in under
  2 minutes on a phone.
- **SC-002**: A returning student with a valid session reaches the shell from a cold start without
  seeing Sign in in 100% of attempts, within 3 seconds on a mid-range phone.
- **SC-003**: When 5 requests are rejected for an expired session at the same time, the student is
  signed out exactly once and sees exactly one session-expired message.
- **SC-004**: Signing out offline reaches Sign in within 1 second of confirming, and afterwards
  none of the student's session or personal data remains on the device.
- **SC-005**: Opening a protected screen while signed out leads, after signing in, to that screen
  in 100% of tested link and notification cases where the screen still exists.
- **SC-006**: Ten rapid taps on any submit button send exactly one request.
- **SC-007**: All five auth screens show no overflow and keep the focused field and submit button
  visible with the keyboard open, at text scale 1.3 on a 360 × 640 phone, in English and Arabic.
- **SC-008**: A review of logs and crash reports from a test session covering every flow finds no
  password, session token, name, email or phone number.
- **SC-009**: Wrong-password and unknown-email attempts show identical messages in 100% of cases.
- **SC-010**: Maro signs off every auth screen as matching the designs in both languages.
- **SC-011**: A first-time student can go from launch to browsing Explore as a guest in 3 taps or
  fewer, and a guest who reopens the app lands on Explore in 100% of launches.
- **SC-012**: After 5 wrong passwords in a row, a 6th sign-in can't be sent for 30 seconds, even
  after closing and reopening the app, in 100% of tests.

## Assumptions

- The designs are the source of truth for which fields and screens exist; the decisions in
  Clarifications follow from them.
- When Sign in is the first screen (onboarding already seen, cold start, after sign-out or expiry),
  its back control is hidden and the language pill takes the top row (FR-032); when Sign in was
  opened from another screen it shows the back control and no pill.
- When Create account is opened from Sign in (not from How it works), it shows a back control but
  not the "3 / 3" step indicator, which belongs to the onboarding path.
- The session-expired message uses the existing banner component on the Sign in screen, not a new
  pop-up.
- Whether a session carries a readable expiry time is confirmed when sign-in responses are
  captured; if it doesn't, a saved session is treated as valid until the server rejects it (User
  Story 5, FR-021).
- Back is ignored while a create-account or sign-in request is in progress; requests end within the
  network time limits.
- "Onboarding seen" is set on reaching Create account or Sign in, so a student who quits on How it
  works sees Welcome again next time.
- Phone validation uses each country's valid number lengths; the server's own phone rule (format
  expected, uniqueness) is confirmed when its responses are captured.
- Guests reach the shell from "Continue as guest" on Create account or Sign in; Welcome itself has
  no guest link in the design.
- The Account created screen's "Synced across your devices" line depends on where favourites are
  stored, which spec 005 decides; the copy may change there.

## Dependencies

- **Spec 001**: the network layer's single "session expired" signal, the public-request rule (no
  session sent to sign-in and create-account requests), secure storage, the launch decision point
  and the crash-report scrubbing.
- **Spec 002**: the shell, its Profile tab placeholder, the banner, buttons, text fields, nav bar,
  empty/offline states and localization.
- **Designs**: A.1–A.5 from Claude Design, and A.10–A.13 from Claude Code, which Maro reviews
  before the device checks. The password field with show/hide (A.3, A.5), the confirmation sheet
  (A.12) and the picker sheet (A.13) become shared components in this spec.
- **Country data**: the all-countries list (names in EN and AR, dialling codes, valid number
  lengths) has to come from somewhere. Maro has approved adding a dependency for it if needed
  (2026-10-26); the plan picks it.
- **Real server responses** (captured before building on them, and any request that creates data
  only with Maro's approval; anything not yet captured is marked provisional and blocks release):
  - account creation: success (does it return a session?), email already used, username already
    used, phone already used (if checked), each validation error, the real password rule
    (captured 2026-10-27; see the clarification "Password rules?") and the phone format the
    server expects;
  - the university list Explore needs: checked 2026-10-26, it answers `401` with an empty body
    without a session. The backend team will make it public (Maro, 2026-10-26); until then guests
    can't load Explore (a release blocker for guest mode, recorded in CLAUDE.md §15). Explore
    itself is built in spec 005;
  - sign in: success (session and its expiry, identity details returned), wrong password, unknown
    email, empty fields, and whether repeated failures get a lockout or rate-limit reply;
  - sign out: success, and the reply to an already-expired session;
  - whether the server accepts a username derived from the email (which characters are allowed).

## Out of Scope

- Forgot, reset and change password (spec 004); this spec only adds the "Forgot password?"
  placeholder.
- Google and Apple sign-in (V2).
- Sending the push token on sign-in (spec 009); FR-015 only leaves room for it.
- The full profile screen and account deletion (spec 010).
- Agent accounts and their features (V2).
- Biometric sign-in and "remember me" options.
- Email verification (the server has none for sign-up).
