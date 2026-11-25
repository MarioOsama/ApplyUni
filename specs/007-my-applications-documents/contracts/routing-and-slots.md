# Contract: routes, slots and cross-feature links (spec 007)

## 1. Routes

| Path | Name | Where | Access (`accessOf`) | Screen |
|---|---|---|---|---|
| `/applications` | `applications` (exists) | tab branch 2 root | guest-allowed (G.5 for guests) | MA.1 for signed-in (replaces the placeholder) |
| `/applications/:id` | `applicationDetails` | child of branch 2 | account-only (rule 4) | MA.2 / MA.7 |
| `/documents` | `documents` | root (outside the shell) | account-only (rule 4) | D.1, D.10–D.13 |
| `/documents/:type` | `documentPreview` | root, full-screen dialog | account-only | D.15–D.19; `:type` = `passport` \| `attachment`, else back to `/documents` |

Rules:
- `:id` must match `^[0-9]{1,9}$`; anything else builds MA.7 without a request.
- A guest opening `/applications/:id` or `/documents` goes to Sign in with `from` (spec 003's
  guard); after signing in, `isValidReturnPath` accepts them (they are real routes).
- `accessOf` needs no change: neither path is in `_guestAllowedPaths` nor under `/explore/`.

Router tests to add (`test/app/router/`): access of the four paths; guest deep link → sign in →
return; non-digit id → MA.7; unknown preview type → `/documents`.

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
