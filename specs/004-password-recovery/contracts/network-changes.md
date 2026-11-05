# Contract: changes to the core layers

## 1. `ApiClient.post(receiveTimeout:)`

```text
Future<T> post<T>(String path, {..., Duration? receiveTimeout})
```

- `null` (the default) keeps dio's 30 s from `dio_factory.dart`. Every existing call is
  unchanged.
- `DioApiClient` passes the value through `Options(receiveTimeout: …)`, the same way `upload`
  sets its send timeout.
- A timeout still throws `TimeoutException`.
- Only `AuthRemoteDataSource.forgotPassword` passes a value: `Duration(seconds: 90)` (research
  R4). This is an exception to CLAUDE.md §5's 30 s limit, approved by Maro on 2026-10-28 and
  recorded in Complexity Tracking.
- Tests: the `Options` carry the value, and the default is untouched.

## 2. Error interceptor: unchanged, pinned by tests

- `change_wrong_current_400.json` through the client gives a `ServerException(400)` and **no**
  expiry signal (FR-031).
- `change_no_token_401.json` with the stored token gives one expiry signal (FR-026).
- The three public endpoints answering 400/401 never signal.

## 3. Redactor and Sentry scrubber: unchanged, new tests

- Request bodies with `email`, `otp`, `newPassword`, `currentPassword` and `confirmPassword` are
  redacted.
- The R1 reply bodies keep no email.
- The new bloc and cubit states' `toString` hold no email, code or password.

## 4. `core/utils/ticker.dart` (new)

```text
abstract interface class Ticker { Stream<void> every(Duration interval); }
class PeriodicTicker implements Ticker   // Stream.periodic
```

Registered as a lazy singleton. Tests use a `FakeTicker` whose `tick()` emits on demand, with a
fake clock.

## 5. Preferences (new keys, no personal data)

`change_password_failures` (int) and `change_password_wait_until` (int, epoch ms; writing `null`
removes it), the same types as 003's `sign_in_failures` and `sign_in_wait_until`. The keys go next
to 003's sign-in attempt keys in `PreferencesService`.
