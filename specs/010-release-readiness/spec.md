# Feature Specification: Release readiness (Apply Uni 1.0 on the App Store and Google Play)

**Feature Branch**: `010-release-readiness`

**Created**: 2026-12-15

**Status**: Draft

**Input**: User description: "Release readiness for Apply Uni 1.0 on the Apple App Store and
Google Play. Read CLAUDE.md, every specs/*/research.md and every PR's release-blocker notes from
specs 001–009 before writing the spec." (Full description: why, six deliverables — release audit,
production app identity, store compliance, store listings, release pipeline, final quality pass —
acceptance criteria and out-of-scope list, captured in the requirements below.)

## Clarifications

### Session 2026-12-15 (Maro, during specify)

- Q: The brief asks for Saved and My documents switches, on or off depending on whether prod serves
  their endpoints. Specs 006 and 007 recorded "no switch". Which holds? → A: **No switch** (006 and
  007 stand). Hearts, Saved and My documents always show. The audit confirms, from replies captured
  on prod with an account, that prod serves the saved-programmes and documents endpoints; until it
  does, the release waits (FR-004).
- Q: Spec 001 decided the home-screen name is "ApplyUni" in Latin letters on every phone. What does
  "final app name in English and Arabic" change? → A: **Store names only.** The name under the icon
  stays "ApplyUni" in both languages; each store listing gets its own English and Arabic title and
  subtitle (FR-010, FR-030).
- Q: Which "push-token decision" is meant, and does it block? → A: **Whether signing out makes the
  server forget the phone's push address. Not a release blocker**: it is recorded as a known
  limitation, and the backend question stays open (FR-006).
- Q: Crash reports carry a random per-install id and a country/city derived from the IP address.
  Keep them? → A: **Drop both** before a report leaves the phone. The privacy declarations then
  list crash data only, not linked to the student (FR-016, FR-023).
- Q: Whose Apple Developer account publishes the app? → A: **Abeer Education's organization
  account** (seller shown as Abeer Education). Someone at Abeer gives the release owner the access
  the pipeline needs (Dependencies).
- Q: Is the Google Play account an organization or a personal one? → A: **Not decided yet.** The
  spec covers both: the Play half of the pipeline stays off until the account exists, and if it is
  a personal account, the closed test Google requires before production is part of the release
  (FR-043, FR-044).
- Q: Who runs the iOS checks? → A: **A colleague at Abeer with a Mac and an iPhone**, from written
  steps; the results are recorded in the spec folder (FR-050, Dependencies).
- Q: How do the review demo account and the screenshots get realistic data without a real
  student? → A: **One prod student account for reviewers, flagged by the backend team as a test
  account**, holding specimen documents and one application. The store screenshots are taken with
  it on prod. No real person's data appears anywhere (FR-027, FR-035).
- Q: Who provides the privacy policy and the Play deletion-request page? → A: **Abeer writes and
  publishes them itself.** This spec lists what each page must cover (from what the app really
  does) and checks the links before submission (FR-019, FR-020).
- Q: What does a version tag do by default? → A: **Draft by default, review on request.** iOS goes
  to Apple's test channel with the listing updated, Play gets a draft release; a release marked for
  review submits both (FR-040).
- Q: Who checks the Arabic that specs 005–009 left for "a native reader before release"? → A:
  **Maro approved all of it on 2026-12-15.** That check is closed. Arabic written in this spec (the
  store listings and any new app text) goes to Maro's review (FR-033).

### Session 2026-12-15 (Maro, clarify)

- Q: Where does the final quality pass run the steps that change data? → A: **A mix: prod once,
  dev for repeats.** Prod runs each writing flow once, on the flagged demo accounts, within a budget
  Maro approves (about 3 uploads, 1 delete, 1 application send, 1 account created and deleted).
  Repeats and edge cases (limits, refused files, lost replies) run on a release build pointed at the
  dev server (FR-045a, FR-049).
- Q: Which real Android phone runs the final quality pass? → A: **A phone at Abeer**, run by a
  colleague there (the Android tester) from the same written steps as the iOS tester. Emulators
  cover the smallest and a large phone (FR-049, Dependencies).
- Q: Should 1.0 wait for the backend's answer on whether a stored document can be opened by its
  storage id without the student's session? → A: **Check it ourselves first**: on the dev server,
  with a throwaway account's own file only (never another student's), then Maro decides from the
  result whether it blocks release (FR-008a).
- Q: Who is the app for, by age? → A: **16 and over**: Play's target age groups 16–17 and 18+; the
  listings and the privacy policy say the same (FR-026).
- Q: If backend items that block release are still missing when everything else is ready, what
  happens? → A: **The push items are accepted now**: the real push message, the
  application-status notification and the mark-read reply may ship on the app's current reading if
  the backend hasn't delivered them. The prod captures and the time zone of notification dates must
  be answered. The "students only" refusal text stays under the per-item rule (FR-002, FR-002a);
  pre-accepted later, at plan time.

### Session 2026-12-15 (Maro, plan)

- Q: Two new build tools for the pipeline? → A: **Approved**: one upload tool for both stores and a
  crash-symbol upload tool, both outside the app (plan, Complexity Tracking).
- Q: Android native (Java/Kotlin) crash frames? → A: **Accepted unreadable for 1.0** in the crash
  reports; Google Play's crash view covers them (FR-017).
- Q: GitHub plan? → A: **Stay on the free plan, with mitigations** (FR-042).
- Q: iOS signing? → A: **A distribution certificate and an App Store profile kept as secrets**,
  renewed yearly, with an early expiry check.
- Q: The Welcome screen's fixed figures? → A: **Counted on prod (read-only) and updated once** to
  rounded figures before release.
- Q: Encryption answer? → A: **Declared in the iPhone app**, with Abeer's confirmation recorded
  (FR-025).
- Q: EU trader status? → A: **Trader; Abeer provides the verified details** (Dependencies).
- Q: CLAUDE.md? → A: **Claude drafts v1.19** (release tooling, the release command, row 010's
  endpoints) for Maro's approval. **Approved as drafted** the same day.
- Q: Remove the two biometric permissions a dependency adds, turn Sentry's session tracking off, and
  make an internal crash-test build? → A: **All three approved** (FR-014, FR-016, SC-007).
- Q: Is the "students only" refusal text pre-accepted like the push items? → A: **Yes** (FR-002a).
- Q: Does "Approve all of them now" close the native-reader check of 005–009's Arabic? → A: **Yes**;
  it doesn't cover 002 T102, 003 T077 or 005 T075 (FR-033).

### Session 2026-12-18 (Maro, Apple first)

- Q: Which store goes first? → A: **Apple first** (Maro, 2026-12-18). The iPhone app is published before
  Android. The release audit is signed **per platform**: the iOS line is signed when every item that
  blocks iOS (platform `ios` or `both`) is closed; Android-only items stay open for the Android launch
  (FR-009).
- Q: Can an iOS build go to testers before Abeer has delivered the privacy policy URL and the review
  contact? → A: **Yes, in TestFlight mode.** A tag `vX.Y.Z-testflight` uploads the signed iOS build to
  TestFlight together with the App Store texts (`en-GB`, `ar-SA`) and screenshots, leaving out only the
  privacy policy URL and the App Review information (contact and demo account) until Abeer provides
  them. It never submits for review and is iOS only. `vX.Y.Z` and `vX.Y.Z-review` stay fully strict
  (FR-037, FR-038). Maro is asked before the `dev` to `main` merge and before the first TestFlight
  upload.
- Q: iPhone only, or iPhone and iPad? → A: **iPhone and iPad.** The live App Store app 1.0.0
  (`com.abeerEducation`) supports iPad (its page has iPad 13-inch screenshots), and Apple refuses an
  update that supports fewer devices (Apple QA1623, research R28). Version 2.0.0 is built for both: the
  phone layout runs on the iPad, portrait only, full screen. **No tablet layout** is built (Out of
  Scope). The iPad is checked on a simulator at least, and on a real iPad if the tester has one.
  Screenshots: iPhone 6.9-inch (1320 x 2868) and iPad 13-inch (2064 x 2752), EN and AR.
- Q: Who takes the iOS screenshots? → A: **A manual GitHub workflow**, `store-screenshots.yml`, on GitHub's
  macOS runners (iPhone 17 Pro Max and iPad Pro 13-inch simulators, EN and AR) with Flutter's
  `integration_test` package (approved by Maro, 2026-12-18, as a dev dependency), signed in to the dev
  server with a throwaway dev account "ApplyUni Review" whose credentials live only in GitHub secrets.
  This replaces the iOS tester's Mac. Dev write budget approved: 1 account, 1 application, 2 specimen
  uploads and 2 to 3 saved programmes (used 2026-12-18: 1 account, 2 uploads, 3 saved, 1 application).
  The account, its secrets and its local credential file are deleted after Maro approves the
  screenshots (R29).
- Q: Who writes the privacy policy? → A: **Abeer**, from our `privacy-facts.md`. The live 1.0.0 already
  lists a privacy policy URL, a generic TermsFeed page from 2025-09-03 that does not mention crash
  reports, Google or Apple sign-in, documents or universities. Abeer's policy must replace it before
  review (FR-019).
- Q: Who is the iPhone tester? → A: **An Abeer colleague** (OR-19).
- Q: How is the release published after Apple approves? → A: **Manually** (Maro releases the approved
  version himself).
- Q: Sign in with Apple's private email relay? → A: **After launch.** A known limitation of 2.0.0: students
  who hide their email may not get the backend's emails until the backend's sending domain is
  registered with Apple (audit A-168, FR-007).
- Q: Availability? → A: **All countries and regions except China mainland.** Apple asks apps already
  live in China mainland for a security assessment and an AI-content declaration by 2027-01-31, so it
  is removed in App Store Connect (Pricing and Availability) with Maro's OK at the time (FR-028).
- Found on the live 1.0.0 record: content rights already "Yes"; age rating 4+ (Apple will ask the new
  Location Sharing and Dating questions); an App Privacy label (Name, Email, Phone, Contacts, Photos or
  Videos) that must be updated to `store-answers.md`; only English (U.K.) exists, so Arabic (`ar-SA`) is
  added by 2.0.0.
- The repository was made **public** on 2026-12-18, so GitHub Actions minutes are free (history scanned:
  no secrets or personal data).

### Resolved from the brief, CLAUDE.md and specs 001–009 (2026-12-15)

- In specs 001–003, "spec 011" means today's 010 (the roadmap was renumbered in v1.14 and v1.15).
  Their hand-offs to release are: release signing, refusing a store build with no crash-reporting
  key, and the store assets. In 004 and 005, "spec 010" means today's 008 or 009, not this spec.
- Where a spec's own documents and CLAUDE.md §15 disagree on a blocker's status, §15 wins. For
  example, 003's guest-browsing blocker and 005's prod catalogue blocker are cleared there, though
  some 004–006 documents still call them open.
- The release artwork (app icon, Android themed and adaptive layers, iOS dark and tinted icons, the
  Play icon, a white launch screen with the full-colour logo, and the EN/AR Play feature graphic)
  was made from the brand masters on 2026-12-15 with Maro's choices, and waits for his review
  (Design Sources).
- Phone layout only, portrait only (spec 002); the iPhone family only until 2026-12-18, when the app also
  runs on iPad with the phone layout (Session 2026-12-18). Android 7.0+ and iOS 15+ (spec 001).
  Two flavors, dev and prod; only prod goes to the stores.

## Design Sources

- Release artwork: `docs/design/release/` (its README maps each file to its use), made from
  `docs/design/brand/`.
- Store screenshots come from the real app, not from design frames (FR-034).
- No new screens. The only visible app changes are the icon, the launch screen, the store-review
  link in Settings (spec 009's "Rate ApplyUni", which appears once the store ids exist) and any
  copy the audit changes.

## User Scenarios & Testing *(mandatory)*

The actors are **Maro** (release owner), **a student** who finds and installs the app, **a store
reviewer** at Apple or Google, and **the iOS tester** and **the Android tester**, colleagues at
Abeer who run the quality checklist on their own phones.

### User Story 1 - Nothing open goes to the stores unseen (Priority: P1)

Before release, Maro reads one audit listing every open item left by specs 001–009 and by this
spec. Each item shows its resolution: fixed (with the evidence), accepted by Maro as a known
limitation (with the date), or still open. Nothing is open without his sign-off.

**Why this priority**: Nine specs each left items "for release". A store build that ships a guessed
server reply, a dev tool or an unchecked iOS path is the most likely cause of a crash, a review
rejection or a privacy leak.

**Independent Test**: Open the audit. Every item in the seed list (below) and every provisional
mark still in the app appears, with a resolution, evidence or a sign-off date, and an owner.

**Acceptance Scenarios**:

1. **Given** the specify-time seed list, **When** the audit is written, **Then** every seed item
   appears with a status, an owner, and where its evidence is.
2. **Given** the app still has a part built on a reply never seen from the real server, **When**
   the audit is checked, **Then** that part is listed, with either a real capture that replaces the
   guess or Maro's written acceptance.
3. **Given** an item depends on the backend team (for example the push message's real shape),
   **When** the backend hasn't answered by release, **Then** the item shows "open — blocks release"
   until Maro accepts it as a known limitation or the answer arrives.
4. **Given** deferred features (application statuses, profile editing), **When** the audit is read,
   **Then** they appear under "Known limitations in 1.0", each with one line a support person can
   use.

---

### User Story 2 - The store build is the real Apply Uni (Priority: P1)

A student installs Apply Uni from a store. It shows the final icon and launch screen, the name
"ApplyUni", version 2.0.0, talks only to the production server, and asks only for the permissions
it really uses, each with a clear reason. Nothing from development (tool screens, test accounts,
detailed logs) is inside.

**Why this priority**: A store build with the wrong server, a dev tool or a debug key can't be
fixed after install; a stray permission or vague reason is a common review rejection.

**Independent Test**: Install the store build on a clean phone. Check the name, icon, launch
screen, version, server, permissions and their reasons, and that no development screen opens by
any route.

**Acceptance Scenarios**:

1. **Given** a fresh install of the store build, **When** the student opens it, **Then** the
   launch screen is the approved artwork and the Welcome screen follows without a colour flash.
2. **Given** the store build, **When** someone tries any development address (the component
   gallery, dev tools, preview screens, the sign-in token action), **Then** the app shows "Page not
   found" and none of that code is in the build.
3. **Given** the student reaches the camera, the photo library or notifications, **When** the
   phone asks for permission, **Then** the reason shown is the approved one in the phone's
   language, and no other permission is ever asked for or declared.
4. **Given** a crash in the store build, **When** the report arrives, **Then** it shows readable
   function and file names, and holds no install id, location, name, email, phone, token, push
   address, file name or document content.

---

### User Story 3 - Apple and Google approve it on the first try (Priority: P1)

A store reviewer opens the submission. Everything each store requires for an app with accounts,
document uploads, sign-in with Google and Apple, and push notifications is present and true: the
privacy policy, account deletion in the app and (for Play) on the web, privacy declarations that
match what the app collects, the encryption answer, content rating, review notes and a working
demo account.

**Why this priority**: A rejection delays the launch by days and can repeat. Most rejections for
this kind of app come from a missing deletion path, privacy answers that don't match the app, or a
reviewer who can't sign in.

**Independent Test**: Walk through each store's current requirement list for this app type and
tick each against the submission, with the evidence.

**Acceptance Scenarios**:

1. **Given** the reviewer uses the review notes' demo account on the store build, **When** they
   sign in, **Then** they reach Explore, Saved, the application and the documents, and can follow
   the notes to delete an account (a second, disposable demo account, so the main one survives).
2. **Given** the privacy declarations, **When** they are compared with what the app sends (account
   details, documents, push address, crash data, Google/Apple sign-in), **Then** every item
   collected is declared, and nothing declared is missing from the policy page.
3. **Given** the Play listing, **When** the reviewer opens the account-deletion link, **Then** a
   page published by Abeer explains how to ask for deletion without the app, and what is deleted.
4. **Given** the iPhone build, **When** the reviewer sees "Continue with Google", **Then** "Continue
   with Apple" is offered alongside it on every screen that offers Google.

---

### User Story 4 - Every feature works on real phones, in both languages (Priority: P1)

Before submission, the full app is checked on a real Android phone (by the Android tester) and a real iPhone (by
the iOS tester): as a guest and as a student, in English and Arabic, on slow and no network, with
larger text, on a small and a large phone, and from a fresh install. Every result is recorded.

**Why this priority**: No spec has ever run on an iPhone; specs 001–009 each left their iOS checks
open, and push, Apple sign-in, camera permissions and screen privacy only exist there.

**Independent Test**: The recorded checklist shows a pass, a fixed fail or an accepted limitation
for every line, on both platforms, with device, OS version, build number and date.

**Acceptance Scenarios**:

1. **Given** the release candidate on a real iPhone, **When** the iOS tester follows the steps,
   **Then** every iOS line left open by specs 001–009 (listed in the seed) is run and recorded.
2. **Given** each data screen, **When** the network is slow or off, **Then** it shows its loading,
   offline and retry states as designed, and nothing is lost when the network returns.
3. **Given** text scale 1.3 on the smallest supported phone in Arabic, **When** every screen is
   opened, **Then** no text is clipped or overlaps.
4. **Given** a phone that had a previous build, **When** the store build is installed fresh,
   **Then** the first launch behaves as a first launch (language from the device, Welcome shown,
   no old session).

---

### User Story 5 - A student understands the app from its store page (Priority: P2)

A student browsing the App Store or Google Play in English or Arabic sees a listing that explains
what Apply Uni does — find universities and programmes, apply with a counsellor's help, upload
documents, follow the applications sent — with real screenshots in their language.

**Why this priority**: The listing is the first impression and decides installs, but it can be
improved after launch; the build itself can't be.

**Independent Test**: Read both listings in both languages in each store's preview; check every
text against its limit and every screenshot against the store's size rules and the real app.

**Acceptance Scenarios**:

1. **Given** the store's preview in Arabic, **When** the student reads the listing, **Then** the
   title, subtitle or short description, full description and screenshots are all Arabic and right
   to left; the screenshots show the Arabic app.
2. **Given** every listing text, **When** it is counted, **Then** it is within the store's limit
   for that field.
3. **Given** the screenshots, **When** compared with the store build, **Then** each shows a real
   screen with the demo account's data, and no real person's name, email, phone or document.

---

### User Story 6 - One action ships a release (Priority: P2)

Maro pushes a version tag. Without further manual steps, signed release builds of both apps are
made and uploaded to App Store Connect and (once the account exists) Google Play, with the listing
texts and screenshots, as drafts unless the release is marked for review. Pull requests keep
running the existing checks only.

**Why this priority**: The first release could be done by hand; every later one should not be.

**Independent Test**: Push a test version tag; watch both uploads arrive as drafts with the
current texts and screenshots, and the matching crash-report symbols arrive.

**Acceptance Scenarios**:

1. **Given** a version tag, **When** it is pushed, **Then** both apps are built, signed and
   uploaded, each with a build number higher than any before it, and the run reports where each
   upload went.
2. **Given** a tag marked for review, **When** it is pushed, **Then** both uploads are submitted
   for review instead of left as drafts.
3. **Given** a pull request, **When** it is opened, **Then** only the existing checks run; nothing
   is signed or uploaded.
4. **Given** the repository, **When** anyone reads it, **Then** it holds no signing key, store
   credential, keystore password or demo account password.
5. **Given** the Play account doesn't exist yet, **When** a tag is pushed, **Then** the iOS half
   still runs and the run says the Play upload was skipped.

---

### Edge Cases

- The backend never delivers a release-blocking item: the push message, the status notification, the
  mark-read reply and the "students only" text are accepted in advance (FR-002a) and ship on the app's
  current reading. Prod captures and the notification time zone must be answered. There is no silent
  default.
- Prod starts serving an endpoint differently from dev (for example the application contract or the
  documents replies): the capture on prod replaces the dev-based reading before release, and any
  difference is fixed in the app, not hidden.
- The name "ApplyUni" is already taken in a store: the store title gets a distinguishing suffix
  (from the approved listing text); the home-screen name stays "ApplyUni".
- A tag is pushed twice, or a run fails half-way: the next run still produces a build number higher
  than any uploaded before, and nothing is uploaded twice under one number.
- A signing secret expires (Apple certificates and profiles expire yearly): the run fails with a
  message naming the expired item, and nothing is uploaded.
- The App Store's or Play's rules change between this spec and submission (screenshot sizes,
  required SDK levels, privacy forms): the compliance check is re-run against the stores' published
  rules on the submission date.
- A store's required build tools are newer than the app's pinned toolkit: the plan proposes the
  upgrade for Maro's approval before anything else changes (CLAUDE.md §14).
- A permission is added by a component the app uses without the app asking for it: the final build
  is inspected, not only the app's own declarations, and any unneeded one is removed or justified.
- The demo account is changed or deleted by a reviewer: a second demo account exists for the
  deletion walk-through, and the main one is checked and restored before each submission.
- The Play account is personal: production access needs a closed test with Google's required
  number of testers and days first; the release plan starts that test early enough.
- The iOS tester finds a fail: it is fixed, a new candidate is built, and the affected lines are
  run again; the record shows both runs.

## Requirements *(mandatory)*

### Functional Requirements

**Release audit**

- **FR-001**: The release MUST have one audit, kept in the spec folder, listing every open item from
  specs 001–009 and this spec. Each item has: what it is, where it came from, its owner (Maro, the
  backend team, the iOS tester, Abeer, Claude), its status (resolved / accepted as a known
  limitation / open — blocks release / open — doesn't block), the evidence or Maro's sign-off with
  its date.
- **FR-002**: Nothing may be "accepted" without Maro's sign-off, and the release MUST NOT be
  submitted while any item is "open — blocks release".
- **FR-002a**: Four backend items are accepted in advance (Maro, 2026-12-15: the first three in
  clarify, the fourth at plan time): the real push message, the application-status notification, the
  mark-read reply and the "students only" refusal text. If they're still not captured at release, they
  ship on the app's current reading, each listed as a known limitation with what the student may see.
  A capture that arrives before release still replaces the reading. The prod captures (FR-004) and
  the time zone of notification dates are never accepted this way: they must be answered.
- **FR-003**: Every part of the app built on a server reply never captured from a real server MUST
  appear in the audit: replaced by a real capture (from prod where the item concerns prod) or
  accepted by Maro. This includes parts that carry no provisional mark today (the "students only"
  refusal and everything Apple, from spec 009).
- **FR-004**: The audit MUST confirm with replies captured on prod, using an approved account, that
  prod serves the endpoints the app always shows: the saved-programmes list (add, list, remove),
  the documents endpoints (upload, list, delete, download), the application contract and its
  country list, notifications, and Google/Apple sign-in and account deletion. There is no switch
  that hides a feature; if prod lacks one, the release waits.
- **FR-005**: Every prod request made for the audit MUST be approved by Maro beforehand, with its
  account and number of writes, as in earlier specs.
- **FR-006**: The audit MUST record the push-address decision: whether signing out makes the server
  forget the phone's push address is **not a release blocker** (Maro, 2026-12-15), listed as a known
  limitation with the backend question open.
- **FR-007**: The audit MUST include a "Known limitations in 1.0" section, each limitation in one
  plain sentence. At least: no application status, no profile editing, a signed-out phone may
  still be known to the server for pushes, uploads stop when the app is closed, the push address
  refreshes only at the next sign-in, Apple sign-in on iPhone only, phones only (iPads run the
  iPhone layout, portrait, full screen), and the Sign in with Apple email relay after launch.
- **FR-008**: Stale provisional marks (marks on parts whose real reply has since been captured)
  MUST be removed, and doc statements that contradict CLAUDE.md §15 corrected or noted.
- **FR-008a**: Before Maro decides whether it blocks release, the audit MUST record a check, on the
  dev server with Maro's approval, of whether a document a throwaway account uploaded can be opened
  by its storage id without that account's session. Only the throwaway's own file is tried, never
  another student's. The result goes to the backend team, and Maro's decision is recorded.
- **FR-009**: The audit MUST end with a sign-off line per platform, dated by Maro, before
  submission.
  Every audit row carries a `platform` (`ios`, `android` or `both`). The iOS line is dated when no
  row with platform `ios` or `both` is `open-blocks`; the Android line when no row with platform
  `android` or `both` is. A platform is submitted when its own line is dated, so Android-only rows
  stay open while the iPhone app is submitted (Maro, 2026-12-18, Apple first; data-model.md).

**Production app identity**

- **FR-010**: The name under the icon MUST stay "ApplyUni" in both languages (spec 001). The store
  titles and subtitles are the localized names (FR-030).
- **FR-011**: The store build MUST use the approved release artwork: the app icon (including the
  Android themed icon and the iOS dark and tinted icons) and the white launch screen with the
  full-colour logo, replacing today's navy launch screen, with no colour flash into Welcome.
- **FR-012**: The first release from this repository MUST be version 2.0.0 (the iOS app is the update of Abeer's live App Store app, whose version is 1.0.0; Android is new on Google Play, A-164); every upload MUST carry a build number
  higher than any uploaded before it.
- **FR-013**: The store build MUST use the production server, the production crash-reporting
  project, and the production Firebase project (with its Google sign-in client and Apple setup
  complete), and MUST refuse to build without its crash-reporting key (spec 001's hand-off).
- **FR-014**: The store build MUST declare and ask for only the permissions the app uses (network,
  notifications, camera and photo library when uploading a document), each asked at the moment of
  use with an approved reason in English and Arabic. The permissions MUST be checked in the final
  built app, not only in the app's own settings.
- **FR-015**: The store build MUST contain no development screens or actions (component gallery,
  dev tools, previews, the sign-in token log), no test account or test credential, and no logging
  of personal data at any level; release logging stays at warnings and above (CLAUDE.md §6).
- **FR-016**: Crash reports MUST NOT carry the random per-install id or any location derived from
  the network address (Maro, 2026-12-15), in addition to the scrubbing already required (CLAUDE.md
  §6).
- **FR-017**: Crash reports from store builds MUST be readable: function names and file locations
  are restored for the exact build that crashed, for the app's own code on both platforms and for
  iOS native code. Android's native (Java/Kotlin) frames are the accepted exception for 1.0: they
  stay unreadable in the crash reports and are read in Google Play's own crash view instead (Maro,
  2026-12-15, plan), listed as a known limitation.
- **FR-018**: The store build MUST be signed with release keys that live outside the repository.
  The Android app MUST use the store's own signing service, with an upload key kept by Maro, and
  both keys' fingerprints MUST be registered with the production Firebase project (spec 009).
  The "Rate ApplyUni" entry (spec 009) MUST get both store ids once they exist.

**Store compliance**

- **FR-019**: Both listings MUST link a privacy policy, published by Abeer in English and Arabic,
  that covers what the app actually collects and why: account details (name, email, phone),
  identity and supporting documents, applications, the push address, crash data, Google/Apple
  sign-in, contact-form messages; where they are stored; how long; and how to delete them. This
  spec provides the list of facts (from the audit), Abeer writes the page, and the link is checked
  before submission.
- **FR-019a**: Inside the app, the Privacy policy and Terms links (Create account and Settings, specs
  003 and 009) MUST open the pages Abeer publishes for the app, in the app's language where a
  version exists.
- **FR-020**: The Play listing MUST link a web page, published by Abeer, where anyone can ask for
  their account and data to be deleted without the app, naming what is deleted and what is kept
  (and for how long). The app's own deletion (spec 009) MUST meet both stores' current account
  deletion rules: the account is deleted, not just deactivated.
- **FR-021**: The iPhone build MUST offer Sign in with Apple wherever it offers Google (spec 009),
  and Apple's authorization withdrawal on deletion MUST be checked on a real iPhone.
- **FR-022**: The App Store privacy answers and the Play Data Safety answers MUST match each
  other, the privacy policy, and what the app sends (checked against the audit's facts). Data
  shared with third parties for the app's own function (crash reporting, push delivery, sign-in
  providers) MUST be declared as the stores define it.
- **FR-023**: With FR-016 in place, crash data MUST be declared as diagnostics, not linked to the
  student, not used for tracking. The app MUST NOT track across apps and has no ads and no
  analytics.
- **FR-024**: The app MUST state its system-data access reasons where Apple requires them, and meet
  each store's current minimum target levels on the submission date.
- **FR-025**: The encryption export answer MUST be given and recorded: the app uses only standard
  encryption provided by the operating system for secure connections. The answer is declared in the
  iPhone app itself, so the store doesn't ask at every build (Maro, 2026-12-15, plan), and Abeer's
  confirmation is recorded in the audit.
- **FR-026**: Both stores' content rating questionnaires MUST be answered truthfully and the
  answers recorded: no violence, no mature content, no gambling, no user-to-user content, contact
  with the company through a form. The target audience is **16 and over** (Play's age groups 16–17
  and 18+), and the listings and the privacy policy facts say the same.
- **FR-027**: Review notes MUST include a prod demo student account flagged by the backend team as
  a test account, holding specimen documents and one application, with steps to reach each feature
  and to delete an account (using a second disposable demo account). The credentials MUST NOT be in
  the repository.
- **FR-028**: Availability MUST be worldwide, free, with no in-app purchases, phone layout only. The
  category MUST be Education on both stores. On the App Store the app is available on iPhone and iPad,
  in all countries and regions except China mainland (Maro, 2026-12-18).
- **FR-029**: Every compliance item MUST be re-checked against each store's published rules on the
  submission date, with the result recorded.

**Store listings**

- **FR-030**: Each store MUST have a complete English and Arabic listing: title (name plus
  descriptor), App Store subtitle and keywords, Play short description, full description, promotional
  text (App Store), what's new for 1.0, support and marketing links, and category. Every text MUST
  be within the store's limit for its field.
- **FR-031**: The listings MUST describe only what 1.0 does (no application status, no agent
  features) and MUST agree with the app's own words for its features.
- **FR-032**: The listing texts MUST live with the release, so the pipeline uploads the same texts
  the reviewers approved.
- **FR-033**: The English and Arabic listings MUST be approved by Maro before upload. The existing
  Arabic of specs 005–009 is approved (Maro, 2026-12-15).
- **FR-034**: Screenshots MUST be taken from the production version of the app built from the
  release-candidate commit (on simulators or emulators where a store size needs it), against prod
  with the demo account, in English and Arabic, at the sizes each store requires for phones, and
  show at least: Explore, a programme, the apply flow, Saved or Compare, My applications, My
  documents, notifications.
- **FR-035**: No screenshot, listing text or feature graphic may show a real person's name, email,
  phone, passport or document; specimen documents only.
- **FR-036**: The Play listing MUST use the approved feature graphic in each language and the
  512-pixel store icon.

**Release pipeline**

- **FR-037**: Pushing a version tag MUST build signed release versions of both apps from that
  commit, and MUST refuse a tag whose commit has no passing run of the existing checks (they are not
  run a second time).
- **FR-038**: The run MUST upload the iOS build to App Store Connect and the Android build to Google
  Play, with the listing texts and screenshots for both languages.
  A tag ending in `-testflight` (Maro, 2026-12-18) uploads only the iOS build, with the App Store texts
  and screenshots but without the privacy policy URL and the App Review information, and never
  submits it.
- **FR-039**: The run MUST upload the crash-report symbols for each build, so FR-017 holds.
- **FR-040**: By default, uploads MUST stay unsubmitted: iOS available to testers in Apple's test
  channel with the listing updated, Android as a draft release. A release marked for review MUST
  submit both for review instead.
- **FR-041**: Every signing key, store credential and password MUST live in the code host's secret
  store, never in the repository or the run's logs.
- **FR-042**: Pull requests MUST keep running the existing checks and nothing else. No workflow that
  pull requests trigger may reference a release secret; Maro is the only person who can push; each
  store key has only the rights it needs and can be revoked. The repository stays on GitHub's free
  plan (Maro, 2026-12-15, plan), so a workflow on a branch could still read the secrets in principle:
  that residual risk is recorded in the audit.
- **FR-043**: Until the Play account exists, the run MUST skip the Play upload and say so, while the
  iOS half runs.
- **FR-044**: If the Play account is personal, the release MUST include the closed test Google
  requires before production (its testers and days), and the pipeline MUST upload to that test
  first. If a store requires the first build of a new app to be uploaded by hand, that one upload
  is done by hand and recorded.
- **FR-045**: The run MUST be documented so Maro can rotate a key, add a store language or re-run a
  failed release without help.

**Final quality pass**

- **FR-045a**: Writes to prod during the audit and the quality pass (accounts, applications,
  uploads, deletions, contact messages) MUST use only the flagged demo accounts and accounts Maro
  approves, within a write budget he approves before the run (about 3 uploads, 1 delete, 1
  application send, 1 account created and deleted). Each writing flow runs **once** on prod; its
  repeats and edge cases (limits, refused files, lost replies, wrong passwords, offline sends) run on
  a release build pointed at the dev server, recorded as such.
- **FR-046**: A written checklist MUST cover every feature of specs 003–009 as a guest and as a
  student, on Android and iOS, in English and Arabic.
- **FR-047**: It MUST include: slow network, no network and the network returning; text scale 1.3;
  the smallest and a large supported phone; a fresh install and an install over an earlier build;
  push notifications received in the foreground, background and with the app closed; camera and
  photo permissions refused and allowed.
- **FR-048**: It MUST include every iOS line left open by specs 001–009 (seed list) and the
  Android lines they left unchecked.
- **FR-049**: It MUST run on the release candidate built by the pipeline, on real devices (the Android
  tester's phone and the iOS tester's iPhone, both at Abeer; emulators add the smallest and a large
  phone): every reading line and one run of each writing flow
  against prod, the rest against the dev server (FR-045a). Each recorded line says which server it
  used.
- **FR-050**: Every result MUST be recorded in the spec folder with device, OS version, build
  number, language, date and tester; screens showing personal data are described, not
  screenshotted (as in earlier specs).
- **FR-051**: A fail MUST be fixed and re-run on a new candidate, or accepted by Maro as a known
  limitation in the audit.

### Key Entities

- **Release audit item**: one open thing from specs 001–010: description, source spec, owner,
  status, evidence or sign-off date, blocks-release flag.
- **Known limitation**: an accepted gap in 1.0, with one plain sentence for students and support.
- **Store listing**: per store and language: title, subtitle or short description, full description,
  keywords, promotional text, what's new, links, category, screenshots, feature graphic.
- **Privacy facts sheet**: what the app collects, why, where it goes (including the backend's file
  storage for documents), how long it's kept, how to delete it; the source for the policy page, the deletion page and both stores' privacy answers.
- **Release candidate**: a signed build of both apps from one commit with one version and build
  number, its symbols, and its upload destinations.
- **Quality checklist run**: tester, device, OS, build, language, date, and a result per line.
- **Demo accounts**: one main prod student account (flagged as test, specimen data) and one
  disposable account for the deletion walk-through.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of the seed items and every provisional mark found in the app appear in the
  audit with a status; 0 items are "open — blocks release" on the submission date.
- **SC-002**: A version tag produces signed builds of both apps and their uploads with 0 manual
  steps after the push (besides the one-time first upload a store may require), in under 90
  minutes from the push.
- **SC-003**: Both apps are approved by Apple and Google on the first submission, or any rejection
  is for a reason outside this spec's checklist (recorded and added to it).
- **SC-004**: 0 occurrences of a personal data item (name, email, phone, password, token, push
  address, file name, install id, location) in crash reports and logs from the store build during
  the quality pass.
- **SC-005**: Both listings, in both languages, are complete: every required field filled within
  its limit, and at least the required number of screenshots per language and size.
- **SC-006**: 100% of quality checklist lines have a result on both platforms; every fail is fixed
  and re-run or accepted by Maro.
- **SC-007**: A crash forced in a store test build shows readable function and file names in the
  crash report within 10 minutes: for the app's own code on both platforms and for native iOS code
  (Android native frames excepted, FR-017).
- **SC-008**: The privacy policy, the deletion page, the support link and the marketing link all
  open and match the facts sheet on the submission date.

## Assumptions

- Apply Uni 1.0 is free and has no ads, analytics, in-app purchases or subscriptions. Its audience
  is 16 and over (clarify), so neither store's children's programme applies.
- The listing describes the app as it is: the release artwork's tagline speaks of Malaysian
  universities and programmes, matching today's catalogue.
- The prod server, prod Firebase project and Abeer's web pages are run by others; this spec
  tracks them as dependencies, it doesn't change them.
- The pinned toolkit stays unless a store's requirement forces an upgrade; any upgrade, new tool or
  package for signing, uploading or symbols is proposed in the plan for Maro's approval.
- The release owner gets enough access to App Store Connect and (later) the Play Console to create
  the app records, the API access the pipeline needs, and the store answers.
- Abeer Education's legal name, address and support contact are the ones shown by the stores.
- CLAUDE.md §15 row 010 lists no endpoints, while FR-004 and the quality pass reuse those of
  specs 003–009 on prod. The plan proposes a status-only §15 update listing them, for Maro's
  approval, as 006 and 007 did.

## Dependencies

- **Apple**: Abeer Education's organization developer account; access for the release owner
  (Admin or an API key created by the account holder); the app records for both app ids; Sign in
  with Apple and push enabled on the app id; the push key uploaded to both Firebase projects (spec
  008); the Apple sign-in setup in Firebase (spec 009, research R24); the EU trader declaration
  (Digital Services Act) with Abeer's verified business phone, email and a business document, which
  Apple shows on the EU product page (Maro, 2026-12-15, plan).
- **Google Play**: the account (organization or personal, not decided); the app record; the store
  signing service; its fingerprints and the upload key's added to the prod Firebase project.
- **Backend team** (merged backend note of 2026-12-14 and 007's note): the release-blocking items
  1, 2, 5, 6, 11 and 12 of the merged note; 007's prod documents endpoints and whether prod refuses
  an application without documents; flagging the demo account as a test account; what account
  deletion removes (merged note #14, marked non-blocking there, but the deletion page and AD.1
  can't be written without it, so it blocks here); whether stored documents can be opened by their
  storage id without the student's session (007's requests 5–7).
- **Abeer**: the privacy policy and the deletion-request page, in English and Arabic; a colleague
  with a Mac and an iPhone to run the iOS checklist, and one with an Android phone to run the
  Android checklist; the public contact details re-checked before
  release (spec 009).
- **Maro**: approvals of prod requests, the artwork, the listings, the audit sign-offs, and the
  open reviews left by specs 002, 003 and 005 (seed list).

## Release audit seed (specify time, 2026-12-15)

The audit starts from this list. Each line names its source spec; the plan adds the evidence.

**Server replies never captured (provisional)**

- 001: a successful reply that says it failed, and the 403 and 5xx error bodies.
- 006: a saved programme whose programme left the catalogue.
- 007: a new account's empty documents list; prod's documents replies (only dev was captured).
- 008: the mark-read reply; the real push message; the time zone of notification dates; two stale
  marks on the notification item, captured on 2026-12-05.
- 009: the "students only" refusal; everything Apple; the application-status notification; prod's
  Google sign-in values (client, iOS link scheme); the Connect success reply with a session (not a
  blocker, Maro, 2026-12-12).

**Prod must serve and be captured**: the application contract and country list (006, inherited by
007); saved programmes with an account (006); all documents endpoints (007); notifications (008);
Google/Apple sign-in, linking and deletion (009).

**iOS lines never run**: 001 T075 (both flavors side by side); 002 T103 (Arabic bold, isolated
names); 003 T076 (incl. reinstall clears the old session); 004 T051 (one-time-code fill, save
password, announcements); 005 T076; 006 T084 and T113's open cases; 007's permissions, screen
privacy and settings link, the Arabic permission reasons and the app's declared languages
(Arabic reasons exist; whether iOS and the App Store list Arabic is checked on the device and in
the archive); 008 T064 (with the push key); 009 T090 (Apple sign-in, Google link
scheme, Apple withdrawal).

**Android lines never run**: 002 T103's real-phone part and TalkBack; 003's real-device check; 008
QS 4, 5, 14, 17; 006 T113's open cases.

**Reviews by Maro still open**: 002 T102 (gallery sign-off); 003 T077 (auth screens and strings);
005 T075 (frames, strings, plan decisions); 004 SC-006 (time a real password change); the release
artwork.

**Hand-offs to release**: release signing (001); refusing a store build without the crash key
(001); the per-install id and location in crash reports (001, decided: drop); readable crash
reports; store ids for "Rate ApplyUni" (009); the Play deletion page (009); re-checking the contact
points (009); the Welcome screen's fixed figures ("2,565 programmes", "28 universities"; decided:
counted on prod, read-only, and updated once to rounded figures before release) and the "synced
across your devices" line (003); whether Abeer has the rights to show the universities' names, logos
and photos (Apple asks about third-party content); the Welcome logo's low resolution (003); the patched
sign-in component kept until the toolkit pin moves (009); build-only failures that the pull
request checks can't catch (002).

**Backend answers this spec needs**: what account deletion removes (blocks the deletion page);
whether stored documents (passports) can be opened by their storage id without the student's
session (007's requests 5–7; checked first on dev with a throwaway's own file, then Maro decides
whether it blocks, FR-008a); the in-app Privacy and Terms links
moved to the pages Abeer publishes for the app (FR-019a).

**Known limitations to word**: no application status; no profile editing; sign-out and the push
address (decided: not a blocker); the push address refreshes at sign-in only; uploads stop when the
app closes; long server waits on sign-in and account creation (up to 60 s); guests can't send the
contact form; the server's own data quality (field names, durations, fees as sent); and, if the
backend hasn't delivered them by release, the push message, the status notification, the mark-read
reply and the "students only" text on the app's current reading (FR-002a).

## Out of Scope

- Force update or a minimum version check, analytics, in-app review prompts.
- Tablet layouts, iPad included (phone layout only). The app runs on iPad with the phone layout, portrait
  and full screen, because the live App Store app supports iPad and Apple refuses an update that
  supports fewer devices (Session 2026-12-18, research R28).
- Store ads, ASO campaigns, a marketing website.
- Writing or hosting the privacy policy and deletion pages (Abeer does; this spec supplies the
  facts and checks the links).
- Changing the backend or the prod server.
- A localized home-screen name.
- New features or screens; changes to features beyond what the audit requires.
