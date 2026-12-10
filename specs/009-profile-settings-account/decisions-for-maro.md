# Implement-time decisions for Maro's review (spec 009, T085)

Decisions taken while implementing, where the spec, plan or frames left a choice or could not be
followed literally. Each is in the code and tested; Maro confirms or asks for a change in T085.

## Phase 2

| # | Decision | Why |
| --- | --- | --- |
| P2-1 | Arabic initials skip a leading "ال" in each name part and use at most two letters | "عبد الرحمن العلي" → "عع" reads better than "اا" |
| P2-2 | The character counter sits on the start side of the multi-line field | as the frame draws it |
| P2-3 | Provider button labels use Cairo, not the system font the design notes name | every other label in the app is Cairo; mixing fonts looked off in Arabic |
| P2-4 | The Apple logo is drawn from the frame's path without the optical nudge some guides add | keeps the frame's geometry; easy to change after review |
| P2-5 | New string `profileAvatarLabel` ("Profile picture of {name}" / "صورة الملف الشخصي لـ {name}") | screen-reader label for the initials avatar |

## Phase 3

| # | Decision | Why |
| --- | --- | --- |
| P3-1 | On a "link needed" reply the known-methods record is **not** changed (R4 says to forget that provider for the account) | the record is keyed by the user id, and a link-needed reply names no account (`login: null`), so there is nothing to key. A successful link writes the record anyway |
| P3-2 | When Firebase refuses a provider because the email already has the other one (`account-exists-with-different-credential`, R8), the message names **the other provider** when this phone offers it (on iPhone: "use Apple"/"use Google"); on Android it shows the general "use the method you used before" text | R8 says "when this phone knows it", but nobody is signed in, so the per-account record can't be read. With one Firebase account per email and only Google and Apple enabled, the existing method can only be the other provider |
| P3-3 | The sign-in screen state has one "in progress" state for the provider sheet and the server request | the two can't be told apart from outside one use-case call; the frame shows the same busy state (A.16) |
| P3-4 | Sign in (A.5) drops 003's outline "Create an account" button for the frame's line "New to ApplyUni? Create an account" (new string `signInNewHere`), and Create account's links read consent → "Already have an account?" → "Continue as guest" | as the 009 frames draw them |
| P3-5 | Welcome's refusal/offline banner sits above the buttons, not at the top of the screen | it stays next to what failed; the frame leaves room there |
| P3-6 | Offline (A.22): the provider buttons are disabled and the banner shows, but the password **Sign in** button is not greyed as the frame draws it | password sign-in keeps 003's own offline handling (it shows its offline message on tap); greying it is a small change if you want the frame exactly |

## Phase 4

| # | Decision | Why |
| --- | --- | --- |
| P4-1 | A.17 shows the line "Already have an ApplyUni account? Link it instead" at the bottom | the README and the strings have it; the A.17 PNG doesn't draw it |
| P4-2 | "Link it instead" (phone taken, and that bottom line) opens A.23 (link with another email); a server "email already exists" opens A.19 (link with the provider's email) | the UR, README and strings point there; tasks.md had named only the link placeholder |
| P4-3 | "Not you? Use another account" reopens the Google/Apple chooser; if the student cancels it, the first account's sign-in stays on the form | nothing is lost by cancelling; the account is created with the token already held |
| P4-4 | A long Apple relay email is cut off with "…" in the locked field at 360 × 640 and text scale 1.3 | it's locked and read-only; wrapping a text field looked broken |

## Phase 5

| # | Decision | Why |
| --- | --- | --- |
| P5-1 | A.19's "Link and sign in" is off until a password is typed (the frame draws it on) | the README says so for A.23; sending an empty password can only fail |
| P5-2 | A.23's email hint is the app's `authEmailHint` ("you@example.com"); the frame shows "name@example.com" | one hint for every email field |
| P5-3 | A.19 sends the account's email when it differs from the provider's token email, including when the provider shared none (typed on Complete your account) | otherwise the server cannot find the account; the data model said "email only from A.23" |
| P5-4 | "Forgot password?" drops the pending sign-in (signs out of the provider) and replaces the screen with 004's reset, the email handed over | the reset is a separate flow; the student taps the provider again afterwards |
| P5-5 | A wrong password shows under the field (A.20); other errors show in a banner above the button | as the frames draw A.20; the wrong password keeps the email and clears the password |
| P5-6 | A refused token (waited too long) shows "…expired" with a provider button, as Complete your account does; the provider's answer then signs in, opens Complete your account, or (another account) replaces the email and clears the password | same recovery everywhere in the flow |
| P5-7 | The server's "only available for client accounts" 400 on link falls to the general message | `LinkOutcome` has no students-only value; the case is not captured on `social-link` |
| P5-8 | "Linked to another user" is matched by the text "already linked … another" (PROVISIONAL: no capture; other 400s stay server errors, never a wrong password) | a guess at the wording must not count wrong-password attempts |
| P5-9 | A password reset that signs in forgets that account's providers; a reset whose sign-in failed forgets nothing | the failed case has no user id |
| P5-10 | The wrong-password counter (5 failures, 30 s) is shared with Sign in | the plan says so; a student cannot dodge the wait by switching screens |
| P5-11 | `RecoveryEmailHandoff` is created once in the router and passed to the sign-in and link routes | one hand-over place for the reset's email |
| P5-12 | No new strings; one new icon (`link-2`) and four size tokens for the logo pair | everything else existed |

## Phase 6

| # | Decision | Why |
| --- | --- | --- |
| P6-1 | The Profile cubit reads the student and the known sign-in methods once on open (nothing is re-read), and follows connectivity only to show the offline banner | FR-032: no request on open; PR.7 only needs the banner |
| P6-2 | A missing session or a failed read gives a `noSession` state that draws nothing; the router has already sent a signed-out student away | the frames have no error or skeleton state for Profile (PR.5/PR.6 are not used) |
| P6-3 | The method chips are "Password", "Google" and "Apple"; Password is a neutral pill with a key, Google/Apple reuse the provider pill | the frames draw the provider pills and a plain "Email" pill; the string is "Password" because the UR and 004 call it the password sign-in |
| P6-4 | On the Profile card the name wraps to 2 lines and the email shows 1 line with an ellipsis; Profile details lets the email wrap | ST.1 draws the relay address cut with "…" on the card; PR.4 draws it in full on details |
| P6-5 | "Change password" shows only when the account has a password (`methods.password`), not `hasPassword` of the student alone | the known-methods record is what the chips show, so the two can't disagree; pre-009 sessions count as password |
| P6-6 | Connected accounts' value reads the known providers ("Google", "Apple", "Google, Apple"); no value when there are none | as ST.1 draws "Apple" |
| P6-7 | Notifications shows "On" or "Off" (alert colour, with the hint) from a value the app layer passes; until T069 it passes none | T069 owns the permission state; the row and its look are ready |
| P6-8 | "Rate ApplyUni" and the version row take `showRate`/`version` from the app layer; the callbacks of Reach us, Legal and Rate are no-ops with `TODO(T063/T064/T070/T071)` | those stories own the actions; the screen is complete for review now |
| P6-9 | Sections are composed in `app/router/profile_tab_page.dart` and passed to `ProfilePage` as a builder | the `profile` feature can't import `settings` or `documents` (feature rule); the app layer is the composition root |
| P6-10 | The sign-out sheet keeps `signOutSheetBody` ("…your email and password") for every account | the frames give no provider-aware wording; a provider-aware sheet text needs Maro's wording |
| P6-11 | Section headings use the darker `textSecondaryOnTint` instead of the lighter slate, and the avatar initials (white on the brand gradient, 4.1:1 at the lightest stop) are skipped by the real-contrast check in `responsive_layout_test.dart` | the heading read 4.43:1 on the page background, under the 4.5:1 check; the avatar is the approved gradient design, bold and decorative, read by its own label |
| P6-12 | `AppListCard` accepts `DocumentsEntryRow` as a row (`inCard: true`), so My documents is the first row of Account while keeping its own summary loading and its standalone card elsewhere | 007's row keeps working unchanged; PR.1 puts it in the Account card |
| P6-13 | The language row opens the existing picker (moved to `language_picker.dart` and shared with the guest page) | T057 owns the settings language flow; no duplicate picker |
| P6-14 | Seven Lucide icons were added to the tokens (`folder-open`, `message-square-text`, `phone`, `external-link`, `shield-check`, `scroll-text`, `star`) | the frames draw them; no new package |

## Phase 7

| # | Decision | Why |
| --- | --- | --- |
| P7-1 | The plan's step "read the push address" before the cleanup is dropped; `UserDataCleaner.signedOut()` already releases the address | one place does it; reading it twice would have duplicated 008's work |
| P7-2 | **Release blocker:** the reply to `remove-account` with a token of another account is uncaptured (Maro skipped the capture, 2026-12-10). Any 400 to a token proof is read as "wrong account" in one named function (`_wrongAccountOfTokenProof`, `PROVISIONAL (spec 009 R10)`), with an invented fixture marked PROVISIONAL | a guessed mapping must not ship: capture the real reply, then check the mapping and its test |
| P7-3 | The deletion shares 004's change-password counter (5 failures, then 30 s), not sign-in's; a deletion clears it | the plan says so; a student cannot dodge the wait by switching screens |
| P7-4 | AD.5b's "Your password is right" shows before the password is checked, because the server checks it only at the request; a wrong password then goes back to the password step with AD.4 | the server has no check-only call; nothing is deleted before the final tap |
| P7-5 | Added `AppButton.destructive` (solid Raspberry Deep, white label) and a `busyLabel` on every `AppButton` constructor ("Deleting…" in AD.6) | the frames draw a solid destructive button and a spinner with a label; no existing variant matched |
| P7-6 | AD.2 uses `showAppConfirmSheet` with `destructive: true` and no icon (a null `icon` leaves the bubble out) | the frame draws no bubble, a solid confirm and a text Cancel |
| P7-7 | AD.5's note "Google accounts see…" from the frame is not drawn | it is a design annotation, not copy for the student |
| P7-8 | Headings use `titleL`; new tokens: `AppSizes.heroBubble` (64), `AppSizes.listItemBubble` (36), `AppIconSizes.heroBubble` (28); new icon `user-x` | the frames draw them; no hardcoded sizes |
| P7-9 | A provider-only account asks for Apple when the phone knows it, then Google, and Google when it knows nothing; a password account known to be linked to Apple goes through AD.5b only where the phone offers Apple (otherwise the password alone deletes) | only Apple's sign-in gives the code that withdraws its authorization; Android cannot ask for Apple |
| P7-10 | Cancel goes to Profile and back pops to AD.1. A provider sheet that fails for network or another reason shows AD.7's banner; "another account exists" shows the wrong-account message. A 429 is a generic failure; a 401 shows nothing (003's expiry leaves the screen) | the frames give no more states; each case changes nothing |
| P7-11 | No new strings | every text existed in the ARB files |
| P7-12 | The flow test uses the real router and session over a mocked use case, not fake HTTP; the repository's fake-HTTP tests cover the request and the cleanup order | the two halves are each tested at the layer that owns them |

## Phase 8

| # | Decision | Why |
| --- | --- | --- |
| P8-1 | ST.3 is a new core component (option cards with a radio mark, a note under them), shared by the Profile row and the guest Profile; G.8's plain-row sheet is no longer used for the language, but the picker sheet stays for the levels and documents | the ST.3 frame differs from the picker sheet; changing the picker would have changed the level and document sheets, which have their own frames |
| P8-2 | The guest Profile's language sheet now looks like ST.3 (and uses ST.3's note) instead of G.8 | R15 says one sheet for both screens; the two frames cannot both be kept |
| P8-3 | The note is ST.3's "The app restarts its screens in the new language. Programme and university names stay as the universities write them." (Arabic as drawn); G.8's "…stay in English until the catalogue has Arabic" is no longer shown | the brief says match ST.3; "restarts" is not quite true (the switch is at once), see Unsure 2 in `strings-for-review.md`: say if you want "switches" instead |
| P8-4 | Each card's second line is always the English name ("English", "Arabic"), also in the Arabic app, with a new key `languageArabicEnglishName` ("Arabic" in both ARB files) | both the EN and AR frames draw "English" and "Arabic" under the names |
| P8-5 | `SettingsCubit` is built in the app layer from the global `LocaleCubit` and is not in get_it until it gets a use case (T069/T071); the radio mark is 24 wide (the existing `trailingCheck` token), the frame draws 22 | no new dependency to register yet; the 2 pt difference did not justify a new size token |

## Phase 9

| # | Decision | Why |
| --- | --- | --- |
| P9-1 | ST.2 is drawn with the signed-in sections (Preferences, Reach us, Legal, About), so the old "Settings" heading and the G.7 layout are gone; the Language row sits under "Preferences" | ST.2 names the section "Preferences" and draws no "Settings" heading; one look for guests and students |
| P9-2 | Notifications is left out for a guest with `PreferencesSection.languageOnly`, and the page takes only the values the kept sections need, so a guest page cannot show Account, Sign out or Delete account | FR-058; hiding by construction is safer than hiding by a flag |
| P9-3 | The page is passed its actions by the app layer (`app/router/guest_profile_tab_page.dart`), as the signed-in tab is. WhatsApp, Call us, Email us, Legal, Rate and the version are no-ops with the same `TODO(T063/T070/T071)` as `profile_tab_page.dart`; those tasks must wire both files | features cannot import the app layer; the two tabs stay in step by hand until then |
| P9-4 | Contact us from ST.2 pushes `/contact` (guest-allowed, as T062/T063 plan) | FR-058 lists Reach us for guests; CT.9 handles a guest's 401 |
| P9-5 | `GuestAccountCard` moved to `features/settings/presentation/widgets/` | no other route uses it (T058) |
| P9-6 | The ARB key `settingsTitle` ("Settings") is no longer used by any screen; it is kept | removing a key is Maro's wording decision, and the dev gallery or later stories may still want it |
| P9-7 | Sign in and Create an account still push with `from=/profile` (as G.7 did), so a successful sign-in or sign-up lands on `/profile`; tested end to end in `guest_tabs_flow_test.dart` | FR-058 |
| P9-8 | The ST.2 golden is 402 × 1170 (the frame's full length) and 360 × 640 @1.3 | the frame is full length, like ST.1 |

## Phase 10

| # | Decision | Why |
| --- | --- | --- |
| P10-1 | A guest's 401 from `ContactUs` is CT.9 (`needsAccount`), never the session-expired flow. The repository reads the stored token before the request: no token and a 401 is CT.9; a token and a 401 is `Failure.unauthorized` and 003's expiry, as for any other endpoint | the error interceptor only expires a session when the request carried the token, and it clears the token while doing so, so the check has to be made first; tested end to end with the real interceptors |
| P10-2 | The request is `{name, phone, message}` with the phone in E.164, the name and message trimmed, and `logBody: false` | contracts/account-api.md; the body is personal data (FR-062) |
| P10-3 | "Or reach us directly" is not drawn in this phase: `ContactPage` draws it only when its three actions are given, and the route passes none yet (`TODO(T063)` in `profile_routes.dart`) | no dead buttons; Phase 11 fills the three callbacks and adds the CT.8 toast; its frame then joins the goldens |
| P10-4 | Signing in replaces the router's stack, so the form's cubit is rebuilt after it. The typed text goes through an in-memory `ContactDraftStore` (app singleton): kept when Sign in or Create account opens, restored once by the new form (which then fills only the fields still empty from the profile), dropped after 10 minutes or when the student comes back without a session | T061 said "held in the route's cubit", which does not survive a stack replacement; the store keeps the same promise (FR-052a) with no disk write |
| P10-5 | Create an account behaves like Sign in: the draft is kept, and a new account goes through Account created and then returns to `/contact`, where the form restores the draft. Only the back-out from Sign up is tested at router level | the guard's rule 2 returns to `from`; the full sign-up flow has its own tests in 003 |
| P10-6 | A signed-in student's 401 shows nothing on the form: 003's expiry takes them to Sign in and back, and the text typed then is not kept (only a guest's is) | FR-052a is about guests; the expiry flow is 003's |
| P10-7 | CT.5 says the phone as the phone library writes it (`+20 10 01234567`), not the frame's `+20 100 123 4567` | the frame's grouping is a design sample; one phone display rule for the app (`PhoneRules.display`) |
| P10-8 | CT.5 uses a new `AppEmptyTone.success` (Success Tint bubble, Success icon, no border) with the new `user-check` icon; `phone_prefill.dart` moved from `features/apply` to `core/utils` | CT.5's green bubble has no existing tone; both features need the phone split, and features may not import each other |
| P10-9 | Banner order is offline, then failed, then CT.9's note; Send is disabled while offline or while a send runs, and the fields are locked while it runs; a failed send keeps every field and an edit clears the banner | CT.4, CT.6, CT.7 and CT.9 can not show together; offline wins because Send cannot work |
| P10-10 | CT.9's Sign in and Create an account sit side by side only when both labels fit on one line in half the card at the current width and text scale; otherwise they are stacked full width, Sign in first, with the same gap. At 402 wide the English "Create an account" and the Arabic "تسجيل الدخول" both wrapped, so on phones CT.9 shows them stacked, not side by side as the frame draws. The check is `AppButton.singleLineWidth` (a `TextPainter` over the button's own label style, text scale and horizontal padding) inside a `LayoutBuilder` | a wrapped label looked broken; measuring uses the button's own tokens, so it stays right in any language or text scale. The frame's side-by-side layout shows only on very wide windows
| P10-11 | No new strings; the device check is the lead's (quickstart Phase 10 checkpoint) | every text existed in the ARB files |

## Phase 11

| # | Decision | Why |
| --- | --- | --- |
| P11-1 | The reach-us use case answers with an outcome (opened, or could-not-open with the target), not `Either<Failure, T>`. A `false` answer or a thrown error from the launcher is "could not open" | opening a phone app has no server failure; adding a variant to the core `Failure` would be an architecture change, so it is left alone |
| P11-2 | On Android 7 to 10 (the app's `minSdk` is 24) a phone without WhatsApp may open the `wa.me` page in the browser instead of showing CT.8's toast. On Android 11 and up, and on iPhone, WhatsApp missing shows the toast | Android's "non-browser app only" flag exists from Android 11 (API 30); the plugin cannot enforce it below. Fixing it would need `canLaunchUrl` and a package name, which R12 rejected |
| P11-3 | No change to `AndroidManifest.xml` or `Info.plist`. The manifest already lists `VIEW https`, `DIAL tel` and `SENDTO mailto`; the code never calls `canLaunchUrl`, and `launchUrl` itself needs neither the queries nor iOS's `LSApplicationQueriesSchemes` | the launch answer is the check, so no package-visibility entry decides anything |
| P11-4 | Numbers read as the frames show them where the phone-number parser grouped them badly: Egypt is `+20 111 855 5757` and the main line `+971 4 585 0528` (a new optional `display` on `ContactPoint`, shown only, never dialled). Every other number uses the parser's grouping. The frames themselves disagree (ST.9 and ST.10 group Egypt and Sudan differently), so Sudan is `+249 96 722 2335` in both | one writing per number in both sheets; the parser gave `+20 11 18555757` and `+971 458 5 0528`, which read wrongly. FR-057 still holds: the text lives in `AppContacts` |
| P11-5 | "Or reach us directly" stacks its three buttons (one under another, full width) when any label would not fit on one line in a third of the width. In practice that is every phone width in both languages with Cairo, so on phones it is stacked, not side by side as CT.1 to CT.9 draw it | side by side, Cairo's "WhatsApp" broke inside the word ("What / sApp"); the frames were drawn in another font. Same rule as P10-10 |
| P11-6 | On Contact us, WhatsApp and Call open the same ST.9 and ST.10 sheets as on Profile (they do not launch at once); Email opens the mail app at once. The sheet closes before the app opens, so a failure shows CT.8's toast on the screen the student left, not behind the sheet | the settings README says the same two sheets open from Contact us; CT.8 draws the toast over the form |
| P11-7 | If the country names cannot be read (the bundled asset failing), each group is headed by its ISO code (`SA`, `AE`, …) so every number is still listed | the sheet should never be empty because of a name |
| P11-8 | The sheet's header (title, line and the X) stays in place while the list scrolls; the X is a Ghost circle 48 wide over a 48 tap target (the frame draws 44) | the frames show a scrolling list ("the cut-off last row") with the X reachable; 48 is the tap-target floor |
| P11-9 | The toast names the app that failed: "WhatsApp" for WhatsApp (as CT.8), "the phone app" for Call and "your mail app" for Email, from the existing `reachUsApp*` strings; there is no separate toast for a number that dials in the dialler | CT.8 draws only the WhatsApp case; the keys T005 added cover the other two |
| P11-10 | A small core addition: `AppListRow.semanticLabel` (a screen reader says "Saudi Arabia, +966 53 523 3261" for a row whose title is only the number). All the Contact goldens are regenerated, because the route now draws "Or reach us directly" as every CT frame does | the country is only a heading above the card; the frames show the block on every state |
| P11-11 | No new strings; the sheets are not in the `test/audit` screen list (neither is ST.3's language sheet); the device check is the lead's (quickstart Phase 11 checkpoint) | every text existed in the ARB files |

## Phase 12

| # | Decision | Why |
| --- | --- | --- |
| P12-1 | Connect (`social-link` with the session's bearer) is built on Phase 5's `link` mapping and marked `PROVISIONAL (spec 009 R2, Connect with a session)` in the repository contract and implementation, the contract and the fixture README. No fixture was invented; its tests pin the mapping. The real "linked elsewhere" reply is captured on the device (the lead) and the marks go once it is. **Device check (2026-12-10):** with a bearer, a Google account linked to another ApplyUni account got 400, read as ST.7, so its message carries "already linked" and "another"; the exact wording and a 200 with a bearer (ST.6) are not seen yet, so the marks stay until T089 | the bearer variant is not captured, and CLAUDE.md says an undocumented reply is unknown until a real one is seen. The mapping is the captured one; only what is new is marked |
| P12-2 | Connect shares Change password's wrong-password count (5 failures, then 30 s), through `recordChangeFailure`, `clearChangeAttempts` and `GetChangePasswordAttemptsUseCase`; a wrong password counts one, a connection clears the count | T067 says so; it is the same password and the same account, so one counter stops guessing across Change password, Delete account and Connect |
| P12-3 | The body's `email` is the account's own (the session's) when it differs from the provider's or the provider shared none; otherwise it is left out, as in the captured `social_link_logged_in_200.json` | the server finds the account by the token's email unless one is sent; this is P5-3's rule for A.19 and it matters for an Apple relay address |
| P12-4 | No `deviceToken` is sent with Connect | it is not a sign-in: this session registered its push address when it signed in |
| P12-5 | A 200 `LoggedIn` for another user id is never saved and answers "linked elsewhere"; a 200 without `login` is refused; a 400 that says "already linked" without "another" is "already connected" (the row turns Connected, no error, FR-043) | a bearer call must never swap the signed-in student's session for another account's; the other two follow the captured "already linked" behaviour |
| P12-6 | The session is read with a new `SessionWriter.readCurrent()`, not by adding a constructor argument to `SocialAuthRepositoryImpl` | five call sites build the repository; the writer already owns the stored session |
| P12-7 | The provider's token lives only in the cubit's private `_grant`: not in the state, storage or the printed state; the printed state and params hold no email, password or token. Cancel, the system back, a connection, "linked elsewhere" and a refusal each drop it and sign out of the provider (a wrong password and a failure keep it, since the sheet stays open) | CLAUDE.md §5 and §7; FR-062 |
| P12-8 | A provider's email shows under its row only while this screen lives (kept in the cubit's memory); with none the row shows the frame's hint ("Sign in with your Apple ID"). Apple's row is offered on iPhone only (`SocialAuthService.available`), and a provider-only account has no Email row, no Connect and the note (FR-042) | R4: provider emails are never stored; §1: Apple sign-in is iPhone only |
| P12-9 | A new core variant, `AppProviderButton.compact` (the row's small pill: `chipSm` tall, as wide as its label, the same provider colours, a 48 tall hit area) | ST.4 draws a small black Connect pill, not the full-width sign-in button; one component avoids a second Apple look |
| P12-10 | The password sheet (ST.5) is not dismissible by a tap outside, and the system back is blocked while the request runs; Cancel or back otherwise closes it and signs out of the provider. A wrong password clears the field and keeps the sheet open under the message; an offline phone shows ST.8's bar and disables Connect; a connection closes the sheet and shows ST.6's toast ("X is now connected to your account") | a stray tap must not drop a token that was just obtained; the frames draw the sheet staying open on a wrong password |
| P12-11 | Profile's chips update when Connected accounts returns: the tab reloads `ProfileCubit` after the push (it reads once, P6-1) | the chips are the only place the new method shows on Profile |
| P12-12 | No new strings (every text existed: `connected…`, `socialLinkedElsewhere…`, `signInWaitCountdown`); the ST.5 golden shows the password typed (dots) over the page; page tests use fixed frames, not `pumpAndSettle`, while the sheet is open because the row's spinner never settles; the device check is the lead's (quickstart Phase 12 checkpoint) | the frames already carry all the text |
| P12-13 | The password sheet closes itself with `Navigator.pop` (only while it is the top route), not `maybePop` | found on the device: the reply arrived after a busy frame and the sheet's own `PopScope(canPop: !busy)` refused `maybePop`, so it stayed open with nothing to send |
| P12-14 | **Open, for Maro (nothing changed):** `Auth/create` took over 30 s twice on dev (#32 and #33), so the app showed "taking too long" although the account was created; a retry would then likely be refused as already registered. CLAUDE.md §5 allows a longer receive timeout for a named endpoint with Maro's approval (as 004 did for `forgot-password`) | seen on the device in Phases 7 and 12; a real student would be stuck between the two messages |

## Phase 13

| # | Decision | Why |
| --- | --- | --- |
| P13-1 | The Notifications row reads the phone's permission when the Profile tab builds and each time the app comes back to the foreground; it does not read again right after the tap, because the app leaves for Settings and the resume does it | T069 and R13 name the resume; a read right after the tap would only see the old value |
| P13-2 | "Opens the app's notification settings" goes through a new settings use case over 008's `PushRepository.openSettings()` (which wraps `AppSettingsOpener.openNotificationSettings()`), not over `AppSettingsOpener` itself | the settings domain stays pure Dart and shares one path with 008's banner; `AppSettingsOpener` imports Flutter |
| P13-3 | Privacy policy, Terms and Rate go through one new `OpenLinkUseCase` over `launchUrl` (in-app browser for the two pages, external for the store). The failed-open toast is 003's `linkOpenFailed` ("We couldn't open the page. Please try again.") for Privacy and Terms, and 009's own `reachUsStoreCouldNotOpen` for Rate | 003's code is a page-local callback with an inline message; T070 asks for a toast, and the store string was already written for Rate |
| P13-4 | Rate is hidden on any platform that is not iPhone when `playPackage` is empty (the app treats "not iOS" as Android); both ids are empty today, so Rate is hidden on both until spec 010 fills `AppContacts.appStoreId` and `playPackage` | FR-049; the real ids do not exist before the store listings |
| P13-5 | The version is read by the Profile cubit when the tab builds (signed in and guest), not by a global service; a phone that cannot answer leaves the Version row with no value | R14 says "read once by the settings cubit"; a wrong value would be worse than none |
| P13-6 | The Profile cubit is still built by hand in the app layer (`createSettingsCubit`), not registered in get_it, because it follows the app's `LocaleCubit`; its use cases are registered in `settings_dependencies.dart`. The guest's cubit gets no notification use cases | Phase 9 took the same choice for the language; a guest has no Notifications row |
| P13-7 | **For Maro (nothing changed):** Privacy policy and Terms keep the frame's external-link mark, so a screen reader says "Opens outside the app", although they open in the in-app browser (a Chrome Custom Tab on Android, per FR-047) | the frame (PR.1) draws the same mark on every leaving row; a separate label would be a new string, which is yours to approve |

## Phase 14

| # | Decision | Why |
| --- | --- | --- |
| P14-1 | `NotificationTarget` is a plain sealed class (`ApplicationStatusTarget`, `NoNotificationTarget`) in `domain/entities/`, with one factory `fromServer(contentType, value)` shared by the list model and the push. The id must be plain ASCII digits and greater than 0 (a GUID, `0`, `-4`, `2.5` give no target) | one rule for list and push; same strictness as 008's push id |
| P14-2 | The page gets the target from `NotificationsListState.targetOf(id)`, not from a cubit method, and navigates through a new required `onOpenApplication` callback that the route supplies | page tests run over a mocked cubit, and the page stays free of the router, like `onBack` |
| P14-3 | A read row that leads to an application is tappable (008 made read rows inert); it opens the application and sends no mark | FR-059 says a status notification opens its application when tapped; a student must be able to reopen an old one |
| P14-4 | The list tap does not wait for the mark-read request before opening the application; the read look shows at once and a failed mark still rolls back with N.13's note, which floats on the root messenger | waiting for the network would delay the screen |
| P14-5 | A signed-out student is sent to Sign in with `from` = the application's details (`/applications/<id>`), not the list, so they land on the details and back from there is the Applications tab, not the list | the task says "that location as `from`"; the list is only under the details when the student was signed in |
| P14-6 | A signed-in push already showing the same application on top is ignored; with the list already open, the highlight request runs and the details open over it | stops duplicates when several taps arrive in a row |
| P14-7 | **For the backend / Maro:** the app expects FCM `data` keys `notificationId`, `contentType` (`"3"`) and `value` (the application id), as strings, plus a `notification` block. A data-only push is not shown in the background or when closed, because 008 has no background handler (R11, PROVISIONAL) | stated in R16 and 008's R11; to be confirmed against a captured push (T060) |
| P14-8 | A new account still on Account created that taps a status push gets the application as the return location (no list under it), not list then details | pushing the details over the list was redirected by the guard and left a second Account created |
