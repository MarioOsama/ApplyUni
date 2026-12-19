# Contract: routes, slots and cross-feature links (spec 007)

**Updated 2026-11-29**: the preview route names a file id, `/documents/:id` (research R13 and R9);
rows and rules below that say `:type` are the 2026-11-25 contract, kept as history with the
current rule beside them.

## 1. Routes

| Path | Name | Where | Access (`accessOf`) | Screen |
|---|---|---|---|---|
| `/applications` | `applications` (exists) | tab branch 2 root | guest-allowed (G.5 for guests) | MA.1 for signed-in (replaces the placeholder) |
| `/applications/:id` | `applicationDetails` | child of branch 2 | account-only (rule 4) | MA.2 / MA.7 |
| `/documents` | `documents` | root (outside the shell) | account-only (rule 4) | D.1, D.10–D.13 |
| `/documents/:type` | `documentPreview` | root, full-screen dialog | account-only | D.15–D.19; `:type` = `passport` \| `attachment`, else back to `/documents` *(replaced 2026-11-29, next row)* |
| `/documents/:id` | `documentPreview` | root, full-screen dialog | account-only | **Current.** D.15–D.19 for one file; `:id` = a file id from `Documents/mine` |

Rules:
- `:id` must match `^[0-9]{1,9}$`; anything else builds MA.7 without a request.
- **`/documents/:id` (2026-11-29)**: `:id` must match `^[0-9]{1,9}$`; anything else, **including
  the old `/documents/passport` and `/documents/attachment`**, **redirects to `/documents`** (no
  request). The page resolves the file by id:
  - the `StoredDocument` pushed as `extra` from D.1 (with the passport-replacing flag, see below),
    when it has that id; otherwise
  - the cached status, refreshed **once** if the id isn't there;
  - not found (after that one refresh) → `/documents`.
  So a cold link needs no special case: every preview has the type and file name, the trash, and
  Replace for the passport only. *Changed 2026-11-30:* a 404 from the download while it is open is
  the same not-found path (the cubit emits `notFound`, the page's `onNotFound` closes the preview:
  pop to D.1, or go to `/documents` from a link) and the status is refreshed (research R9), so D.1
  shows the list without the file. D.18 stays for files that can't be shown.
  *As built (2026-11-30, Phase 14), where the code is more exact than the lines above:*
  - **`extra` is `DocumentPreviewOptions {document, passportReplacing}`** (`document_preview_options.dart`).
    `document` is the `StoredDocument` D.1 pushes, and `passportReplacing` is true while a passport
    replacement uploads. The route also accepts a **bare `StoredDocument`** as `extra` (it means the
    same with no replacement running); any other `extra`, or none, means no options.
  - **Not found is the page's, not a redirect's.** The preview route's only redirect is the id
    pattern above. The route provides only `DocumentPreviewCubit`; when the cubit reaches
    `notFound` (the id is not on the status, even after one refresh), `DocumentPreviewPage` calls
    its `onNotFound`, which the route wires to close the preview (back over D.1, or
    `/documents` when nothing is under it). So the route needs no status read of its own.
  - **On a link** the preview shows "My documents" in the bar, no footer and a disabled trash until
    the file is found; then it has the type, the name, the trash, and Replace for the passport only
    (research R13).
  - **Replace from a link-opened passport preview** has no list under it to answer, so the route
    goes to `/documents`, and the student taps Upload again. From a preview D.1 pushed, Replace
    answers D.1, which goes to D.3 (no D.9), as before.
- `AppRoutes.documentPreviewPath` takes the file id (an `int`), not a `DocumentType`; `documentTypeParam`
  becomes an id param. `DocumentPreviewOptions` keeps what D.1 knows that the preview needs: whether
  a **passport** replacement is uploading (it disables the passport's trash and Replace); attachment
  uploads never matter to a file's preview.
- **`isValidReturnPath`** (`route_access.dart`) accepts `/documents/<digits>` (a real route now,
  like `/applications/<digits>`); it still rejects `/documents/passport` (the route redirects it).
  A guest who opens a preview link signs in and returns to it; if the file is gone, the link goes to
  `/documents`.
- A guest opening `/applications/:id` or `/documents` goes to Sign in with `from` (spec 003's
  guard); after signing in, `isValidReturnPath` accepts them (they are real routes).
- `accessOf` needs no change: neither path is in `_guestAllowedPaths` nor under `/explore/`.

Router tests to add (`test/app/router/`): access of the four paths; guest deep link → sign in →
return; non-digit id → MA.7; unknown preview type → `/documents`.

**Router tests that change (2026-11-29)** (`test/app/router/documents_routes_test.dart`,
`spec007_routing_test.dart`, `spec007_guest_routing_test.dart`, `app_routes_test.dart`,
`route_access_test.dart` and the guest-flow suites that open a preview):
- `/documents/passport`, `/documents/attachment` and any non-digit or over-9-digit id →
  `/documents` (was: an unknown type → `/documents`, and a known one opened the preview);
- `/documents/18` → the preview of file 18; an id the status doesn't hold (after one refresh) →
  `/documents`;
- `documentPreviewPath(18)` → `/documents/18`;
- `isValidReturnPath('/documents/18')` true; `'/documents/passport'` false;
- a guest on `/documents/18` → Sign in with `from` → back to the preview (or `/documents` when
  the file is gone);
- Profile → D.1 → a passport row → preview → close → D.1; an attachment preview has no Replace.

## 2. Profile slot

```dart
// features/auth/presentation/pages/profile_sign_out_page.dart
const ProfileSignOutPage({ …, this.documentsEntry });
final Widget? documentsEntry; // placed between the account card and Sign out (D.14)
```

`TabRootPage` (app layer) passes `DocumentsEntryRow(onOpen: () => context.push('/documents'))`.
Its `DocumentsSummaryCubit` is provided by the shell's `MultiBlocProvider` in `app_router.dart`,
lazily from `sl` as `SavedCubit` is, so `TabRootPage` keeps no `getIt` call (§4; tasks,
2026-11-25). Auth imports nothing from documents. Guests: `GuestProfilePage`, unchanged.

## 3. A send → applications

- `core/utils/applications_changed_notifier.dart`: `ApplicationsChangedNotifier` with `notify()`
  and `Stream<void> get changes` (lazy singleton; the `SessionExpiredNotifier` pattern).
- Apply's `ApplyRepositoryImpl` calls `notify()` after a 200 from `Application/apply`.
- The applications repository takes the notifier (wired in `app/di/`), marks its list stale and
  emits on its own `changes`; `ApplicationsCubit` (provided lazily by the shell's
  `MultiBlocProvider`, as `SavedCubit` is, and read only for a signed-in student on Applications)
  listens through `WatchApplicationsChangesUseCase` and reloads.
- "Go to Applications" stays `context.go(AppRoutes.applicationsPath)`; "Keep exploring" also
  leaves the list stale, so it is fresh next time.

## 4. Apply → documents

- `ReviewCubit` (apply) depends on `GetDocumentsStatusUseCase` (documents domain), registered in
  `app/di/documents_dependencies.dart` and passed in `apply_dependencies.dart`.
- Review's notice button: `final _ = await context.push('/documents'); cubit.recheckDocuments();`.
  The selection and the draft live in apply's stores, untouched by the push.
- `ApplyOutcome.DocumentsMissing` uses documents' `DocumentType`.

## 5. DI (`app/di/`)

- `applications_dependencies.dart`: data source, repository (lazy; `UserDataScope`), use cases
  (lazy), `ApplicationsCubit`, `ApplicationDetailsCubit` (factories).
- `documents_dependencies.dart`: data source, `FilePreparer`, repository, `DocumentUploadStore`
  (lazy; `UserDataScope`), use cases (lazy), `DocumentsCubit`, `UploadFlowCubit`,
  `DocumentPreviewCubit`, `DocumentsSummaryCubit` (factories), `ScreenPrivacy` (lazy, core).
- `injection.dart` calls both after catalogue's and before apply's.

## 6. Screen privacy channel

`core/utils/screen_privacy.dart`:

```dart
abstract interface class ScreenPrivacy {
  Future<void> enable();   // FLAG_SECURE on Android; cover + capture events on iOS
  Future<void> disable();
  Stream<bool> get captured; // iOS: screen recording or mirroring on/off; Android: never emits
}
```

Channel `apply_uni/screen_privacy`: methods `enable`, `disable`; iOS → Dart `captureChanged(bool)`.
Native code: `android/app/src/main/kotlin/…/MainActivity.kt`, `ios/Runner/AppDelegate.swift`.
