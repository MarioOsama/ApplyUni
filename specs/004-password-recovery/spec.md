# Feature Specification: Password Recovery & Change Password

**Feature Branch**: `004-password-recovery`

**Created**: 2026-10-28

**Status**: Draft

**Input**: User description: "Password recovery (forgot password with an emailed one-time code) and
change password for the Apply Uni student app. Use the designs in docs/design/auth/forget-pass and
the components and auth flow from specs 002 and 003." (Full description: why, four user stories,
field rules, edge cases, real-API-data rule, acceptance criteria and out-of-scope list, captured in
the requirements below.)

## Clarifications

### Session 2026-10-28 (Maro)

- Q: After a reset, is the student signed in automatically (A.8 "Save and sign in", A.9) or sent
  to Sign in with the email filled in? → A: Signed in automatically, as designed (FR-018). If that
  sign-in fails, Sign in opens with the email filled in (FR-019).
- Q: Which inbox do the real-reply captures use? → A: Maro provides a test email address when the
  capture task starts; ask him then.
- Q: Where does the spec's branch start? → A: From `003-auth-session`, since 004 builds on it;
  rebased onto `dev` once 003 merges.
- Q: How long does the code screen wait before a new code can be requested? → A: 60 seconds,
  every time a code is sent (FR-009).
- Q: Does the app limit wrong codes itself, on top of the server? → A: No, the server only. The
  app shows "Too many attempts" when the server says so (FR-034). If the capture shows the server
  doesn't limit guesses, it goes to the backend team (see Dependencies).
- Q: Does the app make a student wait after several wrong current passwords on Change password?
  → A: Yes, like Sign in: after 5 in a row, "Update password" is disabled for 30 seconds with a
  countdown (FR-024a).
- Q: When "Forgot your current password?" opens the reset flow for a signed-in student, is the
  email locked to their account? → A: Yes. It is shown but can't be edited, so the reset always
  applies to the signed-in account (FR-027).
- Q (plan): The plan brief said "after a reset, go to Sign in with the email filled in". Which
  wins over FR-018? → A: The spec: automatic sign-in and A.9.
- Q (plan): Requesting a code took up to 52 s on the real server, which sends the email before
  it replies. How does the app handle it? → A: It waits up to 90 s for that request only. If
  there is still no reply, it moves to the code screen as if the code was sent; resend recovers
  (plan research R4).
- Q (analyze): The server refuses a new code within 60 s ("Please wait N seconds…") and locks a
  code after about five wrong tries ("Too many attempts. Please request a new code."). Which
  messages does the app show? → A: A code asked for too soon opens the code screen with the
  server's countdown and no message; a locked code shows "Too many wrong codes. Try again
  later."; any other limit shows "Too many attempts. Please try again later." (FR-034, amended).
- Q (analyze): After a reset from Change password, if the sign-in with the new password fails,
  how does the old session end? → A: Spec 003's sign-out, unchanged: the device is cleared
  first, then the logout request goes out without waiting (FR-027).

### Resolved from the designs (2026-10-28)

The brief left several questions open that the designs in `docs/design/auth/forget-pass/` already
answer. They are recorded here as decisions so Maro can confirm or overturn them.

- Q: If the email has no account, show a neutral message or say the account wasn't found? → A:
  Neutral. A.7 says "If {email} has an account, we've sent it a code.", and the design notes say
  the A.6/A.7 copy is identical whether or not the email has an account. Sign in (spec 003) already
  hides which emails are registered; this flow does the same.
- Q: Code length? → A: 6 digits. A.6 says "we'll send you a 6-digit code" and A.7 has six boxes.
  The digits stay left-to-right in Arabic. A real emailed code must confirm the length (see
  Dependencies). Confirmed on 2026-10-28: all three emailed codes had 6 digits (plan research
  R1).
- Q: How long is a code valid, and how many wrong tries are allowed? → A: The server decides both.
  The app doesn't add limits of its own; it shows the right message when the server says a code
  has expired or there have been too many tries. Both are capture items (see Dependencies).
- Q: Resend countdown? → A: A.7 shows "Resend in 0:42", a countdown in minutes and seconds. It
  starts at 60 seconds (Maro, 2026-10-28).
- Q: After the student changes their password while signed in, do they stay signed in or sign in
  again? → A: They stay signed in. A.15 (the change-password frame, see Design Sources) says "You'll stay signed in on this device." The design notes say
  there is no success screen: the student returns to Profile and a "Password updated" message
  appears.
- Q: Password rules for the new password? → A: Spec 003's rules, with its rule checklist under
  the field (Maro, 2026-10-27): at least 6 characters, at most 100, with an English capital
  letter, an English small letter, a number and a symbol. The design's "At least 6 characters"
  line on A.8 and A.15 predates that decision; the checklist replaces it.
- Q: Confirm password? → A: Yes, unlike Create account. A.8 and A.15 both have a confirm field
  with a "Passwords match" line once the two agree.
- Q: Is there a submit button on the code screen? → A: No. A.7 has none, so the code is checked
  as soon as the sixth digit is entered.
- Q: What does "Forgot your current password?" on A.15 do? → A: It opens the reset flow (A.6),
  as the design notes say.

## Design Sources

The Claude Design exports below are the source of truth for every screen in this spec. Where this
spec and an export disagree on a visual value, the export wins, except where CLAUDE.md,
accessibility rules or a decision above override it.

| Screen               | Exports (EN and AR, 402 × 874)                                                    |
| -------------------- | --------------------------------------------------------------------------------- |
| Notes and endpoints  | `docs/design/auth/forget-pass/README.md`, `docs/design/auth/README.md`            |
| Source file          | `docs/design/auth/Auth Screens.dc.html`                                           |
| A.6 Reset · email    | `docs/design/auth/forget-pass/en/A6-reset-email.png`, `ar/A6-reset-email.png`     |
| A.7 Reset · code     | `docs/design/auth/forget-pass/en/A7-reset-code.png`, `ar/A7-reset-code.png`       |
| A.8 Reset · new password | `docs/design/auth/forget-pass/en/A8-new-password.png`, `ar/A8-new-password.png` |
| A.9 Password updated | `docs/design/auth/forget-pass/en/A9-password-updated.png`, `ar/…`                 |
| A.15 Change password | `docs/design/auth/forget-pass/en/A15-change-password.png`, `ar/…`                 |

A.6–A.9 in `forget-pass/` are identical to the copies in `docs/design/auth/en|ar/` (checked
2026-10-28). The change-password frame was exported as `A10-change-password.png`, but A.10 is
already spec 003's "Sign in · session expired" and A.14 its password checklist, so this spec
calls it **A.15**, and the files were renamed to `A15-change-password.png` (Maro, 2026-10-28).

Parts of this spec have no frame yet. Under CLAUDE.md §8 each needs a frame drawn from the design
tokens and approved by Maro (recorded in the plan), or a Claude Design export:

- the "Password updated" message shown on Profile after a change (the shared snackbar component
  no spec has built yet);
- the "Change password" row added to spec 003's temporary Profile page (A.11);
- the loading state of the code screen while a code is checked, and the "Resend code" link once
  the countdown ends;
- the "Sending can take up to a minute" line under "Send code" while a code is requested (added
  at plan time, plan research R4);
- the message shown on Sign in when a reset succeeded but the automatic sign-in didn't (FR-019).

## User Scenarios & Testing *(mandatory)*

The users of this spec are students (V1 has students only). A student who can't get into their
account loses access to their applications and documents, and support can't reset passwords for
them on the phone. A signed-in student needs to be able to change their password whenever they
think it may be known to someone else.

### User Story 1 - Request a reset code (Priority: P1)

From Sign in, a student who has forgotten their password taps "Forgot password?", enters their
email and asks for a code. They're told that if the email has an account, a 6-digit code was sent
to it. The screen looks the same whether or not the email has an account.

**Why this priority**: It is the first step of the only way back into a locked-out account.

**Independent Test**: From Sign in, tap "Forgot password?", enter the test account's email, tap
"Send code": the code screen opens and the email arrives. Repeat with an email that has no account:
the same code screen and the same words appear.

**Acceptance Scenarios**:

1. **Given** Sign in, **When** the student taps "Forgot password?", **Then** the Reset email screen
   (A.6, step 1 / 3) opens; the spec 003 placeholder screen no longer exists.
2. **Given** an email typed on Sign in, **When** the Reset email screen opens, **Then** the email
   field starts with that email; otherwise it starts empty.
3. **Given** a valid email, **When** the student taps "Send code", **Then** the button shows a
   loading state, a code is requested for the trimmed, lower-cased email, and the code screen
   (A.7, step 2 / 3) opens with "If {email} has an account, we've sent it a code."
4. **Given** an email with no account, **When** the student taps "Send code", **Then** exactly the
   same code screen and copy appear as for a registered email.
5. **Given** an empty or badly formatted email, **When** the student taps "Send code", **Then**
   nothing is sent and a localized message appears under the field.
6. **Given** the Reset email screen, **When** the student taps "Remembered it? Sign in" or back,
   **Then** Sign in opens and the reset flow's values are discarded.

---

### User Story 2 - Enter the code (Priority: P1)

The student types the 6-digit code from the email, or pastes it, or lets the phone fill it in where
the platform offers that. The code is checked as soon as all six digits are in. A wrong or expired
code says so and lets them try again. After a short countdown they can ask for a new code, and they
can go back to fix the email.

**Why this priority**: Without it, a code can't be turned into a new password.

**Independent Test**: With a code from the test account's email: paste it and land on the new
password screen. Enter a wrong code: the wrong-code message shows and the boxes clear. Wait for the
countdown, tap "Resend code": a second email arrives and the countdown starts again.

**Acceptance Scenarios**:

1. **Given** the code screen, **When** it opens, **Then** the first box has focus, the keyboard
   shows digits, "Didn't get it? Check your spam folder." is shown, and "Resend in 1:00" counts
   down.
2. **Given** the code screen, **When** the student types a digit, **Then** it fills the box and
   focus moves to the next; deleting from an empty box moves focus back and clears the previous
   one.
3. **Given** a copied code (with or without spaces or dashes), **When** the student pastes it into
   any box, **Then** all six boxes fill at once; a pasted value that doesn't contain exactly six
   digits fills nothing.
4. **Given** the platform offers the code from the email or a suggestion, **When** the student
   accepts it, **Then** all six boxes fill.
5. **Given** five digits entered, **When** the sixth is entered, **Then** the code is checked
   right away, the boxes can't be edited, and a loading state shows until the answer arrives.
6. **Given** a right code, **When** the check succeeds, **Then** the new password screen (A.8, step
   3 / 3) opens.
7. **Given** a wrong code, **When** the check fails, **Then** the banner says "That code didn't
   work. Check it, or request a new one.", the boxes clear and focus returns to the first box.
8. **Given** an expired code, **When** the check fails for that reason, **Then** a message says the
   code has expired and asks the student to request a new one; if the server doesn't tell expired
   and wrong codes apart, the wrong-code message is shown instead.
9. **Given** the countdown has reached zero, **When** the student taps "Resend code", **Then** a
   new code is requested for the same email, the boxes clear, a short confirmation says a new code
   was sent, and the countdown starts again; while that request runs the link can't be tapped.
10. **Given** the countdown is running, **When** the student looks at the resend line, **Then** it
    can't be tapped and screen readers hear that it is not available yet.
11. **Given** the code screen, **When** the student goes back, **Then** the Reset email screen opens
    with the email still filled in so they can correct it.

---

### User Story 3 - Choose a new password and get back in (Priority: P1)

After the code is accepted, the student enters a new password twice, following the same rules as
registration. On success they see the "Password updated" screen and are back in the app.

**Why this priority**: It completes the recovery; the first two stories deliver nothing without it.

**Independent Test**: Finish stories 1 and 2 with the test account, enter a valid new password
twice, tap the button: the Password updated screen appears. Sign out and sign in with the new
password: it works; the old one doesn't.

**Acceptance Scenarios**:

1. **Given** the new password screen, **When** the student types a new password, **Then** spec
   003's rule checklist under the field ticks each rule as it is met, and the field has a
   show/hide control.
2. **Given** both fields filled with the same value, **When** the student finishes typing the
   confirm field, **Then** a tick and "Passwords match" appear; with different values a localized
   "Passwords don't match" message appears instead.
3. **Given** a new password that breaks a rule or a confirm that doesn't match, **When** the
   student taps the button, **Then** nothing is sent and the field messages appear.
4. **Given** a valid new password, **When** the student taps the button, **Then** it shows a
   loading state, the password is reset, and what happens next follows FR-018.
5. **Given** the code expired while the student was on this screen, **When** they submit, **Then**
   the code screen opens with the expired-code message, the boxes empty and the password fields
   cleared.
6. **Given** the server rejects the new password for a rule, **When** the reply arrives, **Then**
   the new password field is marked with a localized message; the server's own text isn't shown.
7. **Given** the new password screen, **When** the student goes back, **Then** the code screen
   opens with empty boxes; the countdown carries on where it was.

---

### User Story 4 - Change password while signed in (Priority: P2)

A signed-in student opens the Profile tab (spec 003's temporary page until spec 010 builds the full
profile) and taps "Change password". They enter their current password and a new one twice. A wrong
current password gets a clear message. On success they're back on Profile, still signed in, with a
"Password updated" message. If they can't remember the current password, "Forgot your current
password?" takes them through the reset flow for their own account.

**Why this priority**: Important for keeping an account safe, but used less often than recovery,
and a student can already recover their account through stories 1–3.

**Independent Test**: Signed in with the test account, open Profile → Change password, enter the
current password and a new valid one twice: Profile shows "Password updated" and the student is
still signed in. Sign out and in with the new password: it works. Try again with a wrong current
password: the field message shows and the student stays signed in.

**Acceptance Scenarios**:

1. **Given** a signed-in student on the Profile tab, **When** they tap "Change password", **Then**
   the Change password screen (A.15) opens with "You'll stay signed in on this device."
2. **Given** a guest or a signed-out student, **When** Change password is requested (by
   navigation or link), **Then** it doesn't open: a guest sees spec 003's sign-in prompt on
   Profile, and a signed-out student gets Sign in with the screen remembered.
3. **Given** the three fields, **When** the student types, **Then** current and new passwords
   have show/hide controls, the new password shows the rule checklist, and the confirm field shows
   "Passwords match" once it matches.
4. **Given** a new password equal to the current one, **When** the student taps "Update password",
   **Then** nothing is sent and a localized message under the new password field says it must be
   different.
5. **Given** an empty current password, a new password that breaks a rule, or a confirm that
   doesn't match, **When** the student taps "Update password", **Then** nothing is sent and the
   field messages appear.
6. **Given** valid fields, **When** the student taps "Update password", **Then** the button shows
   loading, the password is changed, the student returns to Profile still signed in, and a
   "Password updated" message appears briefly and is announced to screen readers.
7. **Given** a wrong current password, **When** the server rejects it, **Then** a localized
   message appears under the current password field, that field is cleared, the other two keep
   their values, and the student stays signed in.
8. **Given** 4 wrong current passwords in a row, **When** the 5th is also rejected, **Then**
   "Update password" is disabled for 30 seconds and shows a countdown; at zero it works again.
9. **Given** the server rejects the session itself during the request, **When** the reply
   arrives, **Then** spec 003's session-expired flow applies.
10. **Given** the Change password screen, **When** the student taps "Forgot your current
    password?", **Then** the reset flow opens with their own account's email filled in and not
    editable, and back on its first step returns to Change password; after it succeeds they
    return to Profile, signed in with the new password, with the "Password updated" message.

---

### Edge Cases

- **No internet at any step**: nothing is sent, the entered values stay, and the offline message
  is shown. When the connection returns the student can try again. A code typed offline isn't
  cleared; the offline message offers "Try again", which checks the same code.
- **Server too slow or unreachable**: the loading state ends after the network time limit and a
  localized "couldn't reach the server, try again" message is shown; the values stay.
- **Unexpected server error** (5xx or an unreadable reply): a generic localized error, values kept.
- **Repeated taps** on "Send code", "Resend code", the new password button or "Update password":
  one request at most until it finishes, so no duplicate emails.
- **Back during a request**: ignored while a request runs, so the result can't land on a screen
  the student has left (as in spec 003).
- **Going back to fix the email while the countdown runs**: if the student sends again with the
  same email before the countdown ends, no new code is sent; the code screen opens again with the
  countdown where it was. With a different email, a new code is sent and the countdown restarts.
- **Too many requests or attempts** (FR-034): a code requested too soon after the last one opens
  the code screen with the server's countdown; too many wrong codes (on the check or the reset)
  show "Too many wrong codes. Try again later." on the code screen; any other limit shows
  "Too many attempts. Please try again later." and the values stay.
- **A newer code was sent**: whether the older code still works is the server's choice; the app
  doesn't keep or compare codes.
- **Code expires between the check and the reset**: User Story 3, scenario 5.
- **Leaving the flow** (back to Sign in, closing the app, the system ending it): the email, code
  and passwords are discarded. They are never written to the device, and reopening the app never
  lands on step 2 or 3.
- **Opening step 2 or 3 directly** (link, restored navigation): not possible; the Reset email
  screen opens instead.
- **Reset of an account that is signed in on another phone**: whether that other session keeps
  working is the server's choice; the app does nothing about it.
- **Reset succeeds but the automatic sign-in fails** (network, server): Sign in opens with the
  email filled in and a message that the password was updated and they can sign in with it.
- **Session rejected during change password**: spec 003's session-expired flow applies. A wrong
  current password is never treated as an expired session, and neither is any reply to the reset
  steps.
- **Server ends the current session after a password change**: the student is kept signed in on
  this phone as the design promises (how is a plan decision, based on the captured reply). If that
  isn't possible, Sign in opens with the email filled in and a message that the password was
  changed.
- **Arabic**: the code boxes, the code and every email stay left-to-right; Arabic digits typed on
  an Arabic keyboard are accepted and treated as Western digits; the back chevron points right.
- **Small phones (360 × 640) with the keyboard open**: the focused field (or the code boxes) and
  the main button stay visible by scrolling; nothing overflows at text scale 1.3 in either
  language.
- **Keyboard actions**: "next" moves between password fields; "done" on the last field submits.
- **Autofill**: the new password fields accept the system's suggested strong password and offer
  to save it; the current password field accepts saved passwords.
- **App sent to background on the code screen** (to open the email app) **and brought back**: the
  screen, the entered digits and the countdown are still there; the countdown has kept running.
- **Guest uses the reset flow**: after it succeeds and they are signed in, guest mode ends (as
  after any sign-in in spec 003).
- **Logs and crash reports**: emails, codes and passwords never appear in them, in any build.

## Requirements *(mandatory)*

### Functional Requirements

**Request a code (A.6)**

- **FR-001**: "Forgot password?" on Sign in MUST open the Reset email screen. The spec 003
  placeholder screen MUST be removed.
- **FR-002**: The Reset email screen MUST start with the email typed on Sign in, if any, and MUST
  validate the email on the device before sending: required, valid format, at most 254
  characters. The email MUST be sent trimmed and lower-cased.
- **FR-003**: After a code is requested, the app MUST show the same code screen and copy whether or
  not the email has an account, and MUST NOT reveal in any message whether an email is registered.
- **FR-004**: The three reset screens MUST show the design's step indicator and progress bar (1 / 3,
  2 / 3, 3 / 3). "Remembered it? Sign in" and back on step 1 MUST return to Sign in, except on
  the FR-027 path.

**Enter the code (A.7)**

- **FR-005**: The code screen MUST show six single-digit boxes that accept digits only, move focus
  forward as digits are typed and back on delete, and stay left-to-right in Arabic. Arabic-Indic
  digits MUST be accepted as their Western equivalents.
- **FR-006**: Pasting a value that contains exactly six digits (spaces and dashes ignored) MUST
  fill all six boxes at once, and the platform's one-time-code autofill MUST be supported where the
  platform offers it.
- **FR-007**: The code MUST be checked with the server as soon as the sixth digit is entered, with
  a loading state during which the boxes can't be edited. A right code MUST open step 3.
- **FR-008**: A wrong code MUST show the design's message ("That code didn't work. Check it, or
  request a new one.") in the banner, clear the boxes and put focus on the first. An expired code
  MUST show a localized "code expired, request a new one" message when the server's reply tells it
  apart, otherwise the wrong-code message.
- **FR-009**: A resend countdown MUST start at 60 seconds whenever a code is sent, shown as
  "Resend in m:ss". While it runs, and while any code request runs, resending MUST NOT be
  possible. At zero, a "Resend code" action MUST request a new code for the same email, clear the
  boxes, confirm that a new code was sent, and restart the countdown.
- **FR-010**: Back on the code screen MUST return to the Reset email screen with the email kept.
  Sending again with the same email while the countdown runs MUST NOT request a new code; with a
  different email it MUST request one and restart the countdown.

**Choose a new password (A.8, A.9)**

- **FR-011**: Step 3 MUST ask for the new password and its confirmation, with a show/hide control
  on the new password, spec 003's password rules (FR-003 of spec 003) checked on the device, and
  its rule checklist under the field. The password MUST never be trimmed and MUST be sent exactly as
  typed.
- **FR-012**: The confirmation MUST match the new password; the app MUST show "Passwords match"
  with a tick once it does, and a localized message when it doesn't.
- **FR-013**: Submitting MUST send the email, the code accepted in step 2 and the new password.
- **FR-014**: When the reset is rejected because the code is wrong or expired, the app MUST return
  to the code screen with the matching message, empty boxes and the password fields cleared.
- **FR-015**: When the server rejects the new password itself, the app MUST mark the new password
  field with a localized message and never show the server's text.
- **FR-016**: Back on step 3 MUST return to the code screen with empty boxes and the countdown
  unchanged.
- **FR-017**: A successful reset MUST clear spec 003's count of wrong sign-in attempts and any
  running 30-second wait.
- **FR-018**: After a successful reset the student MUST be signed in automatically with the new
  password and see the Password updated screen (A.9: "You're signed in with your new password",
  "Signed in as {email}"), whose "Continue" opens the shell or the remembered screen and removes
  the reset screens from the back history (Maro, 2026-10-28).
- **FR-019**: If the reset succeeded but the automatic sign-in of FR-018 fails, the app MUST open
  Sign in with the email filled in and a localized message that the password was updated.

**Change password (A.15)**

- **FR-020**: The temporary Profile page from spec 003 (A.11) MUST offer a "Change password" row,
  for signed-in students only. Change password MUST NOT be reachable by guests or signed-out
  students; a request for it MUST follow spec 003's protected-screen rules (FR-027, FR-041 of spec
  003).
- **FR-021**: The Change password screen MUST ask for the current password, the new password and
  its confirmation, with show/hide controls on the current and new passwords, the rule checklist
  under the new password and the "Passwords match" line under the confirmation.
- **FR-022**: The app MUST check on the device, before sending, that the current password is not
  empty, the new password meets spec 003's rules, the confirmation matches, and the new password is
  different from the current one.
- **FR-023**: On success the student MUST stay signed in on this phone, return to Profile, and see
  a localized "Password updated" message that screen readers read out. There is no success
  screen.
- **FR-024**: A wrong current password MUST show a localized message under the current password
  field and clear that field, keep the other values, and MUST NOT sign the student out.
- **FR-024a**: After 5 wrong current passwords in a row, "Update password" MUST be disabled for 30
  seconds with a localized countdown, announced to screen readers, as on Sign in (FR-044 of spec
  003). Only wrong-current-password replies count; offline, timeout and server errors don't. The
  count is separate from Sign in's, MUST survive closing and reopening the app, and MUST be reset
  by a successful change, by signing out or by the session expiring (expiry added at plan time:
  the next student on the phone must not inherit the wait).
- **FR-025**: When the server rejects the new password itself, the app MUST mark the new password
  field with a localized message and never show the server's text.
- **FR-026**: When the server rejects the session itself during a change, spec 003's
  session-expired flow (FR-019 of spec 003) MUST apply.
- **FR-027**: "Forgot your current password?" MUST open the reset flow for the signed-in student's
  own email, shown and not editable (Maro, 2026-10-28). When the account has no email on record,
  the student types one; after that reset the app MUST NOT keep the session: the student is
  signed out as in the sign-in failure below, and Sign in opens with the typed email and FR-019's
  message (Maro, 2026-10-29). On this path:
  - back on step 1 MUST return to Change password, and "Remembered it? Sign in" MUST NOT be shown;
  - after a successful reset the app MUST sign in again with the new password and replace the
    current session (FR-018), then return to Profile with the "Password updated" message instead
    of showing A.9;
  - if that sign-in fails, the student MUST be signed out exactly as in spec 003's sign-out (the
    device cleared first, then the logout request without waiting; no session-expired message)
    and Sign in MUST open with the email filled in and FR-019's message.

**Flow integrity and privacy**

- **FR-028**: The code screen and the new password screen MUST only be reachable by finishing the
  step before them in the same run of the flow; any other request for them MUST open the Reset
  email screen.
- **FR-029**: The email, code and passwords MUST live only for the length of the flow, MUST NOT be
  written to the device's storage, and MUST be discarded when the student leaves the flow or the
  app is closed.
- **FR-030**: The reset flow MUST be reachable without a session (signed out or as a guest) and,
  through FR-027 only, by a signed-in student. This is an exception to spec 003's rule that sends a
  signed-in student away from the auth screens (FR-029 of spec 003).
- **FR-031**: No reply to a reset step, and no wrong-current-password reply, MUST ever be treated
  as an expired session.
- **FR-032**: Emails, codes and passwords MUST NOT appear in logs or crash reports.

**All screens in this spec**

- **FR-033**: Every submit action (send code, resend, code check, reset, change) MUST have a
  loading state that blocks repeat submission, an error state with the values kept, and an
  offline state that sends nothing. Back MUST be ignored while a request runs.
- **FR-034**: When the server limits requests or attempts (Maro, 2026-10-28, amended at analyze):
  - when the server refuses a new code because the last one was sent too recently, the code
    screen MUST open with the countdown the server gives, and no message;
  - after too many wrong codes, the code screen MUST say "Too many wrong codes. Try again
    later." and offer resend as the way forward (copy by Maro, 2026-10-29, T050);
  - for any other limit the server applies (a "too many requests" reply to any step), the app MUST
    show a localized "Too many attempts. Please try again later." message, with the values kept.
  The app MUST NOT add a wrong-code limit of its own.
- **FR-035**: All screens MUST match the designs in English and Arabic (right-to-left, with
  emails and the code left-to-right), stay usable with the keyboard open, and not overflow at text
  scale 1.3 on a 360 × 640 phone.
- **FR-036**: All text MUST be localized; server messages MUST NOT be shown raw unless they are
  confirmed to be user-facing and localized.
- **FR-037**: Each control MUST have an accessible label and meet the minimum tap target; each code
  box MUST be announced with its position ("digit 2 of 6"), and the countdown and the resend action
  MUST be announced when they change state.

### Key Entities

- **Reset attempt**: one run of the reset flow on the phone. Holds the email, the code once it is
  accepted, and when the resend countdown ends; lives only in memory and ends when the student
  leaves the flow.
- **Reset code**: the 6-digit one-time code the server emails. Its validity time and attempt limits
  belong to the server; the app never stores it.
- **Password rules**: spec 003's rules (length 6–100, an English capital letter, an English small
  letter, a number, a symbol), shared by Create account, reset and change password.
- **Change-password attempts**: a count of consecutive wrong current passwords on this phone and,
  once it reaches 5, when the 30-second wait ends. Kept apart from Sign in's count; reset by a
  successful change, sign-out or session expiry; holds no password.
- **Session**: spec 003's session; kept through a password change, created by the automatic
  sign-in after a reset.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A student who forgot their password can go from tapping "Forgot password?" to being
  back in the app in under 3 minutes, not counting the time the email takes to arrive.
- **SC-002**: A registered email and an unregistered one produce identical screens and copy in 100%
  of tests.
- **SC-003**: Ten rapid taps on "Send code", "Resend code" or any submit button send exactly one
  request, and no code is ever requested while the countdown is running.
- **SC-004**: Pasting or autofilling a 6-digit code fills all six boxes in a single action in 100%
  of tests, in both languages.
- **SC-005**: After a reset, signing in with the new password succeeds and with the old one fails
  in 100% of tests.
- **SC-006**: A signed-in student can change their password in under 1 minute and is still signed
  in afterwards in 100% of tests; a wrong current password never signs them out, and after 5 in a
  row a 6th change can't be sent for 30 seconds, even after closing and reopening the app.
- **SC-007**: After leaving the flow or closing the app at any step, nothing from the flow (email,
  code, passwords) is found in the app's storage on the device.
- **SC-008**: A review of logs and crash reports from a test session covering every flow and error
  finds no email, code or password.
- **SC-009**: All five screens show no overflow and keep the focused field (or the code boxes) and
  the main button visible with the keyboard open, at text scale 1.3 on a 360 × 640 phone, in
  English and Arabic.
- **SC-010**: Maro signs off every screen in this spec as matching the designs in both languages.

## Assumptions

- The code is checked with the server before step 3, and sent again with the new password, because
  the reset itself needs it.
- The current password on Change password is only required, not checked against the rules, so a
  student whose password predates them can still change it.
- The Reset email screen starts with the email from Sign in because a student who forgot their
  password usually just typed it there.
- When the reset flow is opened from Change password (FR-027) it keeps the design's step indicator
  and screens; only the email field is locked, step 1 has no "Remembered it? Sign in" link and
  goes back to Change password, and the ending differs.
- The "Password updated" message on Profile is the shared snackbar component CLAUDE.md §8 lists as
  not yet designed; this spec is the first to need it.
- Whether the old password stops working, and whether other phones stay signed in after a reset or
  change, are the server's behaviour; the app checks the first (SC-005) and doesn't act on the
  second.

## Dependencies

- **Spec 003** (in review, not yet merged): Sign in and its "Forgot password?" placeholder, the
  password field with show/hide, the rule checklist (A.14) and password rules, the sign-in attempt
  count and wait, guest mode, the remembered destination, the session-expired flow and the
  temporary Profile page (A.11) where the Change password row goes.
- **Spec 002**: the step header and progress bar, banner, buttons, text fields, app bar and the
  offline message.
- **Spec 001**: the network layer's public-request rule (no session sent to the reset steps), the
  single session-expired signal and crash-report scrubbing.
- **Designs**: A.6–A.9 and A.15 from Claude Design; the frames listed under Design Sources need
  token-drawn frames approved by Maro.
- **A test account with a readable inbox**: spec 003's test accounts use `@example.com`, which
  can't receive email. Done 2026-10-28: Maro created a recovery account whose inbox he reads; its
  keys are in `env/capture.json` (plan research R1).
- **Real server responses**, captured on 2026-10-28 (plan research R1 and its "not captured"
  list). The original list (captured before building on them; every request that sends an email
  or changes a password only with Maro's approval first; anything not yet captured is marked
  provisional and blocks release):
  - requesting a code: registered email, unregistered email (does the reply differ?), badly
    formatted email, a repeat request soon after (is there a limit?);
  - checking a code: right code, wrong code, expired code (if one can be obtained), too many wrong
    codes, an older code after a newer one was sent; and the real code length and validity time
    from a real email. If the server doesn't limit wrong codes, Maro raises it with the backend
    team, since the app adds no limit of its own;
  - resetting: success, wrong or expired code, a new password that breaks a rule, a confirmation
    that doesn't match, a new password equal to the old one, too many attempts; then sign-in with
    the new password (works) and the old one (fails);
  - changing: success, wrong current password (its status must not look like an expired session,
    or FR-031 needs special handling), a new password that breaks a rule, a confirmation that
    doesn't match, a new password equal to the current one; and whether the current session still
    works after a change.

## Out of Scope

- The full profile and settings screen, and account deletion (spec 010); this spec only adds a
  "Change password" row to spec 003's temporary Profile page.
- Codes by SMS.
- Google and Apple sign-in (V2).
- Biometric sign-in.
- Email verification at sign-up (the server has none).
- Signing other phones out after a reset or change.
