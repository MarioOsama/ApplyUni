# Contract: API communication layer (core/network)

This is the internal contract every later spec uses to reach the Abeer System API. Features
depend only on what's listed here.

## ApiClient

```dart
abstract interface class ApiClient {
  Future<T> get<T>(String path, {Map<String, Object?>? query, required T Function(Object? json) parse, bool unwrap = true});
  Future<T> post<T>(String path, {Object? body, Map<String, Object?>? query, required T Function(Object? json) parse, bool unwrap = true});
  Future<T> put<T>(String path, {Object? body, Map<String, Object?>? query, required T Function(Object? json) parse, bool unwrap = true});
  Future<T> delete<T>(String path, {Object? body, Map<String, Object?>? query, required T Function(Object? json) parse, bool unwrap = true});
  Future<T> upload<T>(String path, {required FormData data, required T Function(Object? json) parse,
      void Function(UploadProgress)? onProgress, CancelToken? cancelToken, bool unwrap = true});
}
```

- `parse` receives the **unwrapped** `data` (when `unwrap: true`) or the raw JSON
  (`unwrap: false`, FR-015a).
- Every method either returns `T` or throws an `AppException` (see `data-model.md`). Nothing
  else is thrown.
- `upload` throws `RequestCancelledException` on cancel. Repositories turn that into
  `UploadCancelled`.
- `FormData` and `CancelToken` are dio types, used only by datasources (data layer). The domain
  never sees them.

## Endpoints (`api_endpoints.dart`)

There's a constant for each V1 endpoint (CLAUDE.md §15). Paths are relative to `Env.apiBaseUrl`.

| Constant | Path | Public (no token) |
|---|---|---|
| `authLogin` | `/api/Auth/login` | ✅ |
| `authCreate` | `/api/Auth/create` | ✅ |
| `authForgotPassword` | `/api/Auth/forgot-password` | ✅ |
| `authVerifyOtp` | `/api/Auth/verify-otp` | ✅ |
| `authResetPassword` | `/api/Auth/reset-password` | ✅ |
| `authLogout` | `/api/Auth/logout` | |
| `authChangePassword` | `/api/Auth/change-password` | |
| `universities` | `/api/Universities` | |
| `applicationApply` | `/api/Application/apply` | |
| `applicationMine` | `/api/Application/mine` | |
| `dropdownCountries` | `/api/Dropdowns/Countries` | |
| `dropdownClientStatuses` | `/api/Dropdowns/ClientStatuses` | |
| `dropdownRequestStatuses` | `/api/Dropdowns/RequestStatuses` | |
| `dataUpload` | `/api/Data/upload` | |
| `dataFiles` | `/api/Data/files` | |
| `dataDeleteFile` | `/api/Data/delete-file` | |
| `notificationsList` | `/api/Notifications/GetNotifications` | |
| `notificationsRead` | `/api/Notifications/ReadNotification` | |
| `contactUs` | `/api/ContactUs/PostContactUs` | |

- `publicEndpoints` is the set of the five ✅ paths. Matching is exact on the path,
  case-insensitive.
- The account-deletion endpoint is added by spec 010 once the backend ships it.
- No back-office or agent-only endpoint is ever declared.
- This spec **calls none of them**. The constants exist so later specs share one source.

## Interceptor order

1. **ConnectivityInterceptor**: if offline, reject with `NetworkException` (nothing is sent).
2. **AuthInterceptor**:
   - Non-public path with a stored token → `Authorization: Bearer <token>`.
   - Public path → the header is removed if present.
   - No token → no header.
3. **LoggingInterceptor**: only when `kDebugMode && env.enableLogging`. Redacted, and it never
   logs `FormData`.
4. **ErrorInterceptor**:
   - Maps `DioException` and response bodies to `AppException` (table in `research.md` R3).
   - On 401 for a non-public path, calls `SessionExpiredNotifier.notifyExpired()`.

**Final mapping in `DioApiClient`**:

- Every call is wrapped in a `try/catch`. If the `DioException.error` is already an
  `AppException`, it's rethrown. Otherwise it's mapped with the same table.
- This step is needed because when an interceptor rejects in `onRequest` (for example
  `ConnectivityInterceptor`), later interceptors' `onError` doesn't run. The catch guarantees that
  only `AppException` ever escapes.
- This is also where every failed request is reported to `ErrorReporter` (scrubbed, no bodies;
  levels in `research.md` R9). Cancellations aren't reported.

## Timeouts

| | Value |
|---|---|
| connect | 15 s |
| receive | 30 s |
| send (JSON) | 30 s |
| send (upload) | 120 s |

There are no automatic retries.

## Failure → localized message (`FailureMessageMapper`)

| Failure | ARB key | English placeholder |
|---|---|---|
| NetworkFailure | `errorNetwork` | No internet connection. Check your connection and try again. |
| TimeoutFailure | `errorTimeout` | The server is taking too long to respond. Please try again. |
| UnauthorizedFailure | `errorUnauthorized` | Your session has expired. Please sign in again. |
| ServerFailure (4xx) | `errorRequestRejected` | We couldn't complete your request. Please try again. |
| ServerFailure (5xx) | `errorServer` | Something went wrong on our side. Please try again later. |
| ValidationFailure | `errorValidation` | Some information is missing or invalid. Please check and try again. |
| CacheFailure | `errorStorage` | We couldn't access data saved on this device. |
| UnknownFailure | `errorUnknown` | Something unexpected happened. Please try again. |

Arabic translations are added in `app_ar.arb`, and final copy can change in spec 002.
`UnauthorizedFailure` from a public endpoint (a wrong login) gets its own message in spec 003.
