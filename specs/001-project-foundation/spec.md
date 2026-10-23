# Feature Specification: Project Foundation

**Feature Branch**: `001-project-foundation`

**Created**: 2026-10-22

**Status**: Draft

**Input**: User description: "Project foundation for the Apply Uni mobile app (Android + iOS) — the
base every later feature is built on. No end-user business features are included in this spec; it
delivers a running, production-grade app skeleton." (Full description: environments, app launch,
API communication layer, local storage, localization, connectivity awareness, error and crash
reporting, navigation, theming base, developer experience, quality baseline — captured in the
requirements below.)

## Clarifications

### Session 2026-10-22

- Q: Is a separate staging environment needed in V1? → A: No. Only dev and prod; crash reporting
  is on for prod only. (CLAUDE.md §6 amended to match in v1.4.)
- Q: What display names and app identifiers do the environments use? → A: "ApplyUni" (prod) and
  "ApplyUni Dev" (dev), always in Latin script, including on Arabic devices. Identifier
  `com.abeereducation.applyuni`, with `.dev` appended for dev. (First answered as "Apply Uni".
  Corrected to the brand book's one-word spelling, which Maro approved.)
- Q: What do the API's success, error and validation responses look like? → A: Real responses
  were captured on 2026-10-22 (saved next to this spec as `api-samples-2026-10-22.json`). Three
  shapes were observed:
  1. **Success wrapper**, HTTP 200: `{ "success": true, "message": "", "data": <payload> }`.
  2. **Rejected-request wrapper**, HTTP 400: `{ "success": false, "message": "<text>",
     "data": null }` (e.g. `Application/mine` → "No application yet.").
  3. **Validation problem**, HTTP 400, standard problem-details format: `{ "type", "title",
     "status": 400, "errors": { "<field>": ["<message>", …] }, "traceId" }`. Field names follow
     the request's own casing (`sheetId` vs `SheetId`).

  A second capture (`api-samples-2026-10-22b.json`) confirmed:
  - **401** has an empty body and a `WWW-Authenticate: Bearer` header. With a bad or expired
    token, the header also carries `error="invalid_token"`.
  - **404** (unknown route) has an empty body.
  - "**Not found**" by id comes back as a 400 rejected-request wrapper (`success: false`,
    `message`), or as a 200 success wrapper with empty `data`. It never comes back as a 404.
  - A malformed request body gives a 400 validation problem whose keys aren't form fields (`""`,
    `model`).

  Still not captured: bodies of 403 and 5xx responses, and whether `success: false` ever arrives
  with HTTP 200.
- Q: Which server do the dev and prod environments use? → A: Both use
  `https://system.abeereducation.com` until a separate dev server is ready. Switching dev to the
  new server is a build-time configuration change only.
- Q: Which minimum Android and iOS versions should the app support? → A: Android 7.0 or later and
  iOS 15 or later.
- Q: How does a tester switch the language before the settings screen (spec 010) exists? → A: A
  small language switch on the placeholder home screen, shown in dev builds only.
- Q: On a 401, does the API layer delete the saved token or only signal? → A: Only signal. The
  API layer never clears stored session data. Spec 003 owns clearing the session and routing to
  login.
- Q: What do the native splash screen and app icon show before the real designs arrive? → A: The
  ApplyUni logo centred on a plain brand colour, and the same logo as the app icon. Refined with
  the brand book (ApplyUni Brand Book v2.0): the background is navy `#182841`. The splash shows
  the reverse lockup (colour feather, white wordmark), or the feather alone where the platform
  allows only an icon. The app icon is the feather on navy. Logo files come from the master
  artwork, never re-exported from the PDF.
- Q: Is a crash-reporting project required now? → A: It isn't needed to build or develop. A prod
  build with no crash-reporting key runs with reporting off and logs a warning. The project and
  key are needed to verify SC-007 and before release.
- Q: How fast does the offline banner react, and how long must a change last? → A: It shows within
  2 s of going offline and hides within 2 s of reconnecting. Changes shorter than 1 s are ignored.

## User Scenarios & Testing *(mandatory)*

The "users" of this spec are mostly the people who build and verify the next ten specs (developers
and testers), plus students, who see only the launch experience, language and layout direction,
and the offline banner.

### User Story 1 - Launch a correctly configured, localized app (Priority: P1)

A tester installs the dev build and the prod build on the same phone. Each opens with a native
splash screen, runs its startup sequence, and lands on a placeholder home screen. The app uses
English unless the device language is Arabic. In Arabic, the whole layout is right-to-left. If the
language is changed, the app keeps the new language after a restart.

**Why this priority**: Every later spec has to build and launch in both environments and both
languages. Without this, nothing else can be shown or tested.

**Independent Test**: Install both builds on one device, launch each under English, French and
Arabic device languages, and confirm the app name, the language and the layout direction.

**Acceptance Scenarios**:

1. **Given** a device with no ApplyUni builds installed, **When** the dev and prod builds are
   both installed, **Then** both are present side by side with different app names.
2. **Given** a device whose language is English (or any non-Arabic language, e.g. French),
   **When** the app is launched for the first time, **Then** it shows the splash screen and then
   the placeholder home screen in English, laid out left-to-right.
3. **Given** a device whose language is Arabic, **When** the app is launched for the first time,
   **Then** the placeholder home screen is in Arabic and the whole layout is right-to-left.
4. **Given** a dev build running in English, **When** the tester switches to Arabic with the
   language switch on the placeholder home screen and restarts the app, **Then** it opens in
   Arabic (right-to-left) regardless of the device language.
5. **Given** a prod build, **When** the placeholder home screen is shown, **Then** no language
   switch is visible.
6. **Given** a fresh clone of the repository, **When** a developer follows only the README,
   **Then** they can build and run both environments on Android and iOS.

---

### User Story 2 - One consistent way to talk to the Abeer System API (Priority: P1)

A developer building any later feature calls the Abeer System API through one shared layer. The
layer knows the environment's server address, attaches the saved session token to every request
except the public authentication requests, uploads files with progress and cancel, and turns every
failure into one of a small set of typed failures. The screen shows each failure as a friendly,
localized message. When the server rejects the session, the layer raises one "session expired"
signal that the authentication spec (003) can react to.

**Why this priority**: Specs 003–010 all depend on this layer. If it is inconsistent, each spec
handles errors, tokens and uploads its own way.

**Independent Test**: Use a simulated server, replaying the captured response shapes, to return
success, no connection, timeout, 401, 400 validation, 400 rejected-request and 500 responses, and
a slow upload. Then check the request headers, the resulting failure type, its localized message
in both languages, and the session-expired signal count.

**Acceptance Scenarios**:

1. **Given** a session token is saved, **When** any non-public request is sent, **Then** it
   carries `Authorization: Bearer <token>`.
2. **Given** a session token is saved, **When** a public authentication request is sent (login,
   create account, forgot password, verify OTP, reset password), **Then** it carries no token.
3. **Given** the device has no connection, **When** a request is made, **Then** the result is a
   "no connection" failure with a localized message, and nothing is sent.
4. **Given** the server does not answer in time, **When** a request is made, **Then** the result
   is a "timeout" failure with a localized message.
5. **Given** the server answers 401 to an authenticated request, **When** the response arrives,
   **Then** the result is an "unauthorized" failure and exactly one session-expired signal is
   emitted.
6. **Given** the server answers 400 (or 422) with a validation problem listing field errors,
   **When** the response arrives, **Then** the result is a "validation" failure carrying every
   field and its messages.
7. **Given** the server answers 400 with a rejected-request wrapper (`success: false` and a
   message), **When** the response arrives, **Then** the result is a "server-reported" failure
   with status 400 and the server's message available to the feature. The user sees a localized
   generic message, not the raw server text.
8. **Given** the server answers 500, **When** the response arrives, **Then** the result is a
   "server-reported" failure with the status code and a localized generic message.
9. **Given** a 200 response with a success wrapper, **When** it arrives, **Then** the feature
   receives only the unwrapped payload, never the wrapper.
10. **Given** the server answers with a body that cannot be understood, **When** the response
    arrives, **Then** the result is an "unknown/unparseable response" failure, and the app does
    not crash.
11. **Given** a test file upload is in progress, **When** it runs, **Then** progress is reported
   from 0% to 100%; **When** it is cancelled mid-way, **Then** it stops, reports a cancellation
   (not an error message), and no further progress is reported.

---

### User Story 3 - Privacy-safe crash and error reporting (Priority: P2)

When something goes wrong in a non-dev build, the team learns about it through the
crash-reporting service. No session token or personal data is ever included. Developers working
on dev builds get readable logs. Release builds log only warnings and errors and never log
sensitive data.

**Why this priority**: The app handles passports, transcripts and personal details. Leaking them
into logs or crash reports would be a serious privacy failure. Reporting is still needed before
real users arrive.

**Independent Test**: In a prod-environment build, throw a test exception, and send a failed
request whose data contains a token, email, phone number, password, OTP, push token and file
name. Inspect the events that reach crash reporting.

**Acceptance Scenarios**:

1. **Given** a prod-environment build, **When** an uncaught test exception is thrown, **Then** an
   event reaches crash reporting, and it contains no token, password, OTP, email, phone number,
   push token, uploaded file name or file content.
2. **Given** a prod-environment build, **When** a request fails, **Then** the failure is reported
   with the same scrubbing.
3. **Given** a dev-environment build, **When** an error occurs, **Then** nothing is sent to crash
   reporting, and a readable log appears for the developer.
4. **Given** a release build, **When** informational events occur, **Then** they are not logged.
   Only warnings and errors are logged, and none contain sensitive data.

---

### User Story 4 - Navigation and connectivity awareness (Priority: P2)

All screens are reached through one central set of named routes. An unknown route shows a "page
not found" screen. Later specs can add redirect rules (auth guards in 003) and open a screen
directly from an external trigger (notification taps in 009) without restructuring navigation.
Any screen can tell when the device goes offline and back online, and a reusable offline banner
is available.

**Why this priority**: Spec 003 needs redirects and spec 009 needs deep links. Every data screen
must handle the offline state.

**Independent Test**: Navigate to a known route, an unknown route, and a route opened from an
external link. Toggle the device's network while the placeholder home screen is open.

**Acceptance Scenarios**:

1. **Given** the app is running, **When** an unknown route is requested, **Then** a localized
   "page not found" screen is shown with a way back to home.
2. **Given** the app is running, **When** a supported route is opened from outside the app (deep
   link), **Then** that route's screen is shown.
3. **Given** a redirect rule is registered (in a test), **When** a matching route is requested,
   **Then** the user is sent to the redirect target instead.
4. **Given** a screen shows the offline banner, **When** the device loses connectivity for more
   than 1 second, **Then** the banner appears within 2 seconds; **When** connectivity returns,
   **Then** it disappears within 2 seconds.
5. **Given** the device switches between Wi-Fi and mobile data with a gap shorter than 1 second,
   **When** this happens, **Then** the banner does not appear.

---

### User Story 5 - Consistent theming and responsive sizing (Priority: P3)

Every screen draws its colors, text styles, spacing and corner radii from one set of design
tokens. For now the tokens hold placeholder values, so spec 002 only replaces the values and adds
components. Layouts are sized from the 402 × 874 design frame, so they scale on small and large
phones. The app is light-only.

**Why this priority**: It's needed before visual work starts in spec 002, but nothing in this spec
depends on final visuals.

**Independent Test**: Render the placeholder screens on a small phone, on the design-frame size
and on a large phone, at text scale 1.0 and 1.3, in both languages, with the device in dark mode.

**Acceptance Scenarios**:

1. **Given** a device in system dark mode, **When** the app opens, **Then** it still shows the
   light theme.
2. **Given** small, design-frame and large phone sizes, **When** the placeholder screens are
   shown, **Then** they scale proportionally with no overflow, including at text scale 1.3.
3. **Given** a token value is changed, **When** the app is rebuilt, **Then** every screen using
   that token reflects the change and no screen needs editing.

---

### User Story 6 - Developer onboarding and automated quality gate (Priority: P3)

A developer joining the project finds a documented folder structure, setup/run/build instructions
and generated code that works out of the box. Every pull request runs an automated check covering
formatting, analysis, code generation and tests, so problems are caught before merge.

**Why this priority**: It protects the quality of the ten specs that follow, but no user-visible
behaviour depends on it.

**Independent Test**: Open a pull request with a formatting error, then with an analysis warning,
then with a failing test, and confirm that each one fails the check.

**Acceptance Scenarios**:

1. **Given** a pull request, **When** it is opened or updated, **Then** the automated check runs
   formatting, analysis, code generation and tests, and reports pass/fail.
2. **Given** the foundation as delivered, **When** the check runs, **Then** analysis reports zero
   warnings and all tests pass.
3. **Given** the README, **When** a developer reads it, **Then** it explains the folder structure
   and the setup, run, build, code-generation and test commands for both environments.

---

### Edge Cases

- **Several requests get 401 at the same time**: exactly one session-expired signal is emitted,
  not one per request.
- **A public authentication request gets 401** (e.g. wrong password at login): it produces an
  "unauthorized" failure for that screen but does **not** emit the session-expired signal, since
  no session existed.
- **No saved token on a non-public request**: the request is sent without an `Authorization`
  header. It does not crash, and any resulting 401 is handled as above.
- **The connection drops during an upload**: the upload ends with a "no connection" or "timeout"
  failure, not a hang, and can be retried by the caller.
- **The upload is cancelled after the server has already received it**: it is reported as
  cancelled; the caller decides whether to refresh.
- **The device language is an Arabic regional variant** (e.g. `ar-EG`, `ar-SA`): it is treated as
  Arabic.
- **The device language changes after the user has picked a language**: the saved choice wins.
- **The saved language value is missing or corrupted**: the app falls back to the first-launch
  rule (Arabic device → Arabic, otherwise English).
- **The secure store is unavailable or its data is unreadable** (e.g. after a device restore):
  the app treats the session as absent and keeps launching instead of crashing.
- **The server returns an error with a message**: the message is not shown raw to the user unless
  it is confirmed to be user-facing and localized. The captured messages are English-only (e.g.
  "No application yet."), so a localized generic message is used. The status and server message
  stay available to the feature so it can recognize known business cases (e.g. spec 007 treats
  "no application yet" as an empty state, not an error).
- **Validation field names differ in casing from the request** (`sheetId` vs `SheetId`): field
  errors are matched to the form field case-insensitively.
- **Validation messages are English server text**: they are used only to know *which* fields
  failed. The user sees the feature's own localized message for each field. Keys that match no
  form field (e.g. `""` or `model`, returned for a malformed body) produce the generic localized
  validation message.
- **Not found** is reported by the server as a 400 rejected request or as an empty success, not
  as a 404: features decide per endpoint what "not found" means. The communication layer only
  classifies.
- **A wrapper arrives with HTTP 200 but `success: false`** (not observed yet): it is treated as a
  "server-reported" failure, never as success. This handling is provisional until such a response
  is captured.
- **A 401/403/404/5xx response has an empty or unknown body**: failure classification depends
  only on the status code, so it still produces the right failure type.
- **The server returns an unknown status code** (e.g. 418, 503): any other 4xx/5xx maps to
  "server-reported" with its status code; anything else unclassified maps to "unknown", each with
  a localized message.
- **Connectivity flaps quickly**: changes shorter than 1 second are ignored, so the banner does not
  flicker.
- **The environment configuration is missing at build time**: the build or launch fails clearly
  with an explanatory message, instead of running against the wrong server.

## Requirements *(mandatory)*

### Functional Requirements

**Environments**

- **FR-001**: The app MUST be buildable in exactly two environments, **dev** and **prod**. Each has
  its own app name, API server address and crash-reporting settings. There is no staging
  environment in V1.
- **FR-002**: Dev and prod builds MUST install side by side on one device. Prod is named
  "ApplyUni" with identifier `com.abeereducation.applyuni`. Dev is named "ApplyUni Dev" with
  identifier `com.abeereducation.applyuni.dev`. The same identifiers apply on Android and iOS.
- **FR-002a**: Both environments MUST install and run on Android 7.0 or later and iOS 15 or later.
  Older versions MUST NOT be offered the app.
- **FR-003**: Configuration values (server address, crash-reporting key, environment name) MUST be
  supplied at build time. Real values MUST NOT be committed. An example configuration with
  placeholder values MUST be committed.
- **FR-004**: A build with missing or invalid configuration MUST fail clearly instead of running
  with wrong or empty values.

**App launch**

- **FR-005**: The app MUST show a native splash screen while it starts. It is navy (`#182841`) with
  the ApplyUni reverse lockup centred, or the feather mark alone where the platform shows only an
  icon. The app icon is the feather mark on navy, and both environments use the same artwork. All
  logo artwork MUST come from the master files, never from the brand-book PDF or a screenshot.
  Spec 002 may refine the design, but the logo artwork is final from this spec onward.
- **FR-006**: The startup sequence MUST initialize crash reporting, the app's dependencies and the
  saved preferences, in that order, before the first screen appears.
- **FR-007**: After startup, the app MUST decide which screen to open first. In this spec it always
  opens the placeholder home screen. The decision MUST be a single, clearly identified step that
  spec 003 can extend with the signed-in/signed-out decision.

**API communication**

- **FR-008**: All requests to the Abeer System API MUST go through one shared communication layer,
  using the server address of the current environment.
- **FR-009**: The layer MUST send and receive JSON. It MUST also support multipart file uploads
  that report progress and can be cancelled while in progress.
- **FR-010**: The layer MUST stop waiting to connect after 15 seconds and stop waiting for a
  response after 30 seconds. Uploads MUST be allowed more time to send.
- **FR-011**: When a session token is saved, the layer MUST attach `Authorization: Bearer <token>`
  to every request except the public authentication requests (login, create account, forgot
  password, verify OTP, reset password). Those requests MUST never carry a token.
- **FR-012**: The layer MUST turn every failure into exactly one typed failure:
  - no connection
  - timeout
  - unauthorized (401)
  - validation (a 4xx validation problem, with every field and its messages)
  - server-reported (any other 4xx or 5xx, or a wrapper with `success: false`; carries the status
    code and the server's message when present)
  - local storage
  - unknown (including unparseable responses and unclassified status codes)
- **FR-013**: Every typed failure MUST have a localized, user-friendly message in English and
  Arabic. Raw server or exception text MUST NOT be shown to users unless that server message has
  been confirmed as user-facing and localized.
- **FR-014**: A 401 on any authenticated request MUST emit a single app-wide "session expired"
  signal. Simultaneous 401s MUST still produce exactly one signal. Requests MUST NOT be retried
  automatically. There is no session refresh. The communication layer MUST NOT modify or clear
  stored session data itself. Clearing the session and routing to login belong to whoever
  listens to the signal (spec 003).
- **FR-015**: Unwrapping the server's response wrapper and reading its error details MUST happen in
  exactly one place in the communication layer, so that features never handle it. That place MUST
  recognize the three captured shapes (see Clarifications):
  - the success wrapper → the feature receives only `data`
  - the rejected-request wrapper → "server-reported" failure with status and message
  - the validation problem → "validation" failure with the `errors` field map

  Its tests MUST replay the captured samples. Handling of shapes not yet captured (`success: false`
  with HTTP 200; bodies of 403 and 5xx) MUST be marked PROVISIONAL until real samples are
  captured. Classification MUST NOT depend on those bodies.
- **FR-015a**: The communication layer MUST also be able to return a raw, unwrapped response for
  endpoints that turn out not to use the wrapper, without features parsing a wrapper themselves.
- **FR-016**: Request logging MUST happen only in development builds. It MUST redact tokens and
  personal data and MUST never log file upload contents.

**Local storage**

- **FR-017**: The app MUST provide a secure store for sensitive values (session token, user id).
  Sensitive values MUST NOT be stored anywhere else.
- **FR-018**: The app MUST provide a simple store for non-sensitive preferences (language,
  first-launch flag).
- **FR-019**: Both stores MUST be accessed through replaceable interfaces so that tests can
  substitute fakes.

**Localization**

- **FR-020**: The app MUST support English and Arabic, with full right-to-left layout in Arabic,
  including mirrored directional icons.
- **FR-021**: On first launch, the app MUST use Arabic only if the device language is Arabic (any
  regional variant). Otherwise it MUST use English.
- **FR-022**: The language MUST be changeable in code, and the choice MUST persist across restarts.
  In dev builds only, the placeholder home screen MUST show a localized English/Arabic switch that
  uses this same mechanism. Prod builds MUST NOT show it. The user-facing setting comes in
  spec 010.
- **FR-023**: User-facing text MUST NOT be hardcoded. All text, including failure messages, the
  placeholder home screen, the "page not found" screen and the offline banner, MUST come from the
  English and Arabic translation resources.
- **FR-024**: Dates and numbers MUST be formatted for the active language.

**Connectivity**

- **FR-025**: The app MUST track whether the device is online or offline and expose the current
  state and its changes to any screen.
- **FR-026**: A reusable, localized offline banner MUST be provided. It MUST appear within
  2 seconds of the device going offline and disappear within 2 seconds of it coming back online.
  Connectivity changes lasting less than 1 second MUST be ignored.

**Error and crash reporting**

- **FR-027**: In non-dev environments, uncaught errors (both framework and asynchronous) and failed
  requests MUST be reported to the crash-reporting service. Dev builds MUST NOT send reports.
- **FR-028**: Before an event leaves the device, the following MUST be scrubbed from it:
  - authorization headers and tokens
  - passwords and OTPs
  - emails and phone numbers
  - push-notification tokens
  - uploaded file names and file contents

  Automatic collection of personal data MUST be disabled.
- **FR-029**: Development builds MUST show readable logs. Release builds MUST log only warnings and
  errors and MUST NOT log sensitive or personal data. Direct console printing outside the app's
  logging facility MUST NOT be used.

**Navigation**

- **FR-030**: Navigation MUST use one central set of named routes. It MUST include a placeholder
  home route and a localized "page not found" screen for unknown routes.
- **FR-031**: Navigation MUST support redirect rules that later specs can add without restructuring
  (the auth guard in spec 003).
- **FR-032**: Navigation MUST support opening a specific route from outside the app (deep link), so
  that spec 009 can route notification taps. External link domains and URL schemes are configured
  by the spec that first needs them.

**Theming**

- **FR-033**: The app MUST use a light theme only, whatever the device's dark-mode setting.
- **FR-034**: All colors, text styles, spacing, radii and shadows MUST come from one set of design
  tokens, which hold placeholder values in this spec. Spec 002 MUST be able to change visuals by
  replacing token values and adding components only.
- **FR-035**: Sizes MUST scale from the 402 × 874 design frame. Layouts MUST not overflow on small
  and large phones, at text scale up to 1.3.
- **FR-036**: Placeholder screens MUST meet the baseline accessibility rules: tap targets at least
  48 × 48, semantic labels on icons and images, and sufficient contrast.

**Developer experience and quality**

- **FR-037**: The codebase MUST follow the folder structure defined in CLAUDE.md, and the README
  MUST document it.
- **FR-038**: The README MUST describe setup, run, build, code-generation, localization-generation
  and test commands for both environments on Android and iOS.
- **FR-039**: Code generation MUST be configured and working, and its generated output committed.
- **FR-040**: The project's lint rules MUST report zero warnings.
- **FR-041**: Every pull request MUST trigger an automated check that verifies formatting, runs
  analysis, runs code generation (and fails if the generated output differs from what is
  committed), and runs all tests.
- **FR-042**: Automated tests MUST cover:
  - failure mapping and the auth-header rule of the communication layer, including the
    single session-expired signal
  - both storage services
  - environment configuration
  - the language preference (first-launch rule and persistence)
  - a widget test proving the app boots in English (left-to-right) and in Arabic (right-to-left)

### Key Entities

- **Environment configuration**: the environment name (dev/prod), API server address,
  crash-reporting key and whether reporting is enabled, and the app name suffix. Supplied at build
  time and fixed for the life of the build.
- **Session credentials**: the session token and user id. Held only in the secure store. Written
  and cleared by spec 003. This spec provides the store and only reads the token to attach it to
  requests.
- **Preferences**: the selected language (English/Arabic) and the first-launch flag. Not
  sensitive, held in the simple store.
- **Failure**: one of the typed categories in FR-012, with an optional status code, an optional
  server message (never shown raw) and optional field-level errors. Each category maps to a
  localized message.
- **Response wrapper**: the server's `success` / `message` / `data` envelope. Unwrapped in one
  place, never seen by features.
- **Validation problem**: the server's validation response, a map from field name to one or more
  messages, plus a trace id for diagnostics.
- **Session-expired signal**: a single app-wide event emitted when an authenticated request is
  rejected as unauthorized. Spec 003 consumes it and clears the session. Until then, nothing
  listens and the saved token stays in place.
- **Connectivity status**: online or offline, with change notifications.
- **Upload progress**: bytes sent and total, plus a way to cancel.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A developer new to the project can go from a fresh clone to the app running in both
  environments on Android and iOS in under 60 minutes, using only the README.
- **SC-002**: Dev and prod builds coexist on one device, and 100% of testers can tell them apart
  by name on the home screen.
- **SC-003**: Across English, Arabic and at least one other device language, the app opens in the
  expected language and layout direction every time (100% of test runs), and a changed language
  survives 100% of restarts.
- **SC-004**: Simulated offline, timeout, 401, 400 validation, 400 rejected-request, 500 and
  unparseable responses each produce the correct failure type and a localized message in both
  languages (7 of 7 cases). Every captured sample is handled correctly (13 of 13). A burst of
  simultaneous 401s produces exactly 1 session-expired signal.
- **SC-005**: 100% of non-public requests in the test suite carry the session token, and 0% of
  public authentication requests do.
- **SC-006**: A test upload reports progress at least 5 times between start and finish, and a
  cancel stops it within 1 second.
- **SC-007**: In a prod-environment build, a test exception reaches crash reporting within
  5 minutes, and inspection finds 0 tokens or personal-data values in the event.
- **SC-008**: From a cold start, the placeholder home screen appears within 3 seconds on a
  mid-range phone.
- **SC-009**: The placeholder screens show no overflow on a small phone (about 360 points wide),
  the 402-point design frame and a large phone (about 430 points wide), in both languages, at text
  scale 1.0 and 1.3.
- **SC-010**: Every pull request gets an automated pass/fail result. The delivered foundation has
  0 analysis warnings and 100% of tests passing.

## Assumptions

- Only the students-only V1 scope applies. No agent features, social login or back-office
  functionality.
- Students see only the splash screen, placeholder home, "page not found" screen and offline
  banner. The splash screen and app icon use navy from the brand book and the logo master files
  supplied by Maro (only the splash and icon work waits on receiving the files). The other screens have no design yet: they use
  minimal token-based layouts, and spec 002 replaces them with Claude Design screens.
- Until a dev server exists, dev and prod builds both talk to the live server
  `https://system.abeereducation.com` (where the samples were captured). Dev builds therefore use
  only a dedicated test account. Anything a dev build creates (applications, uploads) is real data
  on the live system and must be cleaned up by the tester. Server addresses and the
  crash-reporting key are still supplied at build time, outside the repository, so moving dev to
  its own server needs no code change.
- Because dev and prod share a server, they are told apart only by app name, identifier and
  crash-reporting setting, not by data.
- The validation problem's `traceId` is a diagnostic identifier, not personal data. It may be kept
  in crash reports to help match server logs.
- The public authentication requests are exactly login, create account, forgot password, verify
  OTP and reset password.
- A 401 from a public authentication request means invalid credentials, not an expired session.
- No API endpoints are called by this spec's features. The communication layer is verified against
  a simulated server. Real response fixtures are captured by the specs that use each endpoint.
- Upload type and size validation (PDF/JPG/PNG, at most 5 MB) and document picking belong to
  spec 008. This spec provides only the upload transport (progress, cancel, longer send time).
- "Online" means the device has a usable network connection. Reachability of the API server
  itself is reported through request failures, not the banner.
- Push notifications, Firebase setup, store release configuration and signing are out of scope
  (specs 009 and 011).
- Deep-link URL schemes/domains are configured in the spec that first needs external links. This
  spec only ensures navigation can open a route from an external trigger.
