# Contract: changes to spec 001's core layer

**Research**: R5, R12 · Updates [001 api-layer.md](../../001-project-foundation/contracts/api-layer.md)

003 changes four 001 pieces. Each change keeps 001's existing tests green, except the one test
whose expectation changes on purpose (marked ✎), and adds the tests listed.

## 1. `ErrorInterceptor`: signal only for the current session

Before (001): any `UnauthorizedException` from a non-public path → `notifyExpired()`.

After:

```text
onError(err, handler) async
  mapped = mapDioException(err, parser)
  if mapped is UnauthorizedException
     and !ApiEndpoints.isPublic(path)
     and sentBearer(err.requestOptions) != null
     and sentBearer(...) == await secureStorage.readToken()
  then sessionExpired.notifyExpired()
  handler.next(err with error: mapped)
```

- `sentBearer` reads `requestOptions.headers['Authorization']`, strips `Bearer `, and is compared
  in memory only. It is never logged, and it is not kept in the `AppException`.
- A storage read error counts as "not the current session" (no signal).
- New constructor parameter: `SecureStorageService secureStorage` (DI already has it).

| Case | 001 | 003 |
|---|---|---|
| 401, request carried the stored token | signal | signal |
| 401, no token sent (guest) | signal ✎ | **no signal** |
| 401, token sent ≠ stored (late reply, signed in again) | signal ✎ | **no signal** |
| 401, token sent, storage now empty (after sign-out) | signal ✎ | **no signal** |
| 401 from a public path | no signal | no signal |
| 400 wrong credentials on login | no signal | no signal |

Tests: one per row, plus "5 parallel 401s → one `stream` event" (SC-003, already 001's latch;
re-run through the interceptor).

## 2. `ApiClient.post`: optional headers

```dart
Future<T> post<T>(
  String path, {
  required T Function(Object? json) parse,
  Object? body,
  Map<String, Object?>? query,
  Map<String, String>? headers,   // new; merged into Options.headers
  bool unwrap = true,
});
```

Only `post` gains it (YAGNI for the others). `AuthInterceptor` is unchanged and already does the
right thing: with a stored token it overrides any caller `Authorization`; with no stored token
it keeps the caller's. Logout relies on the second case, after clearing storage.

Tests: `DioApiClient` passes the headers; `AuthInterceptor` keeps a caller header when storage
is empty (already covered by 001; add the case explicitly if missing).

## 3. `SecureStorageService`

```dart
Future<String?> readSessionDetails();          // raw JSON string
Future<void>    writeSessionDetails(String json);
Future<String?> readExpiredStudentMarker();
Future<void>    writeExpiredStudentMarker(String marker);
Future<void>    deleteExpiredStudentMarker();
Future<void>    clear();      // ✎ now: auth_token, user_id, session_details
Future<void>    clearAll();   // new: clear() + expired_student_marker
```

`clear()` still never touches keys it doesn't own (no `deleteAll`), so a future spec's secure
keys are cleared only when that spec adds them here (CLAUDE.md §7 "per-user caches").

## 4. `PreferencesService`

```dart
Future<bool> isOnboardingSeen();      Future<void> markOnboardingSeen();
Future<bool> isGuestMode();           Future<void> setGuestMode({required bool value});
Future<int>  readSignInFailures();    Future<void> writeSignInFailures(int value);
Future<int?> readSignInWaitUntil();   Future<void> writeSignInWaitUntil(int? epochMs);
```

`first_launch_done` and the language are untouched.

## 5. Unchanged, used as is

- `SessionExpiredNotifier`: `reset()` is called by `AuthRepositoryImpl` when it saves a session (blocs depend on use cases only).
- `ApiEndpoints.publicEndpoints` already lists login and create (logout is not public, so the
  auth interceptor would add the stored token if there was one).
- `ApiResponseParser`: a 400 wrapper → `ServerException(400, message)`; problem details →
  `ValidationException`; 3xx → `UnknownException`. The repository maps these (R2).
- `Redactor`: no change; 003 adds tests with the real sign-in and sign-up bodies (R14).
- `FailureMessageMapper`: `errorUnauthorized` stays for generic use; Sign in uses its own
  `signInExpiredBannerTitle` / `signInExpiredBannerBody` text.
