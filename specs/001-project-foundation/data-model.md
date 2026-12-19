# Data Model: Project Foundation (001)

This spec has no business entities. These are the app-level value types and stored values that
later specs build on. Each type is pure Dart, immutable, and either Equatable or freezed.

## Env (core/config)

| Field | Type | Rule |
|---|---|---|
| flavor | `Flavor` enum: `dev`, `prod` | Must match the entry point (`main_dev` → dev) |
| apiBaseUrl | `Uri` | Absolute, no trailing slash. `https` for prod; dev also accepts `http`, because the dev server has no TLS (amended 2026-11-05). Prod uses `https://system.abeereducation.com` |
| sentryDsn | `String?` | Optional. Ignored in dev. Empty in prod means reporting is off and a warning is logged (spec 011 makes it mandatory for store builds) |
| enableLogging | `bool` | Turns on network request logging. Effective only in debug builds |

Derived: `isProd`, and `crashReportingEnabled`, which is true only when `isProd` and `sentryDsn`
is non-empty.

Source: compile-time defines from `env/<flavor>.json` (see `contracts/env-config.md`). Validation
fails fast before `runApp`.

## Failure (core/error), freezed sealed

The variants match the constitution's list exactly:

| Variant | Fields | Produced when |
|---|---|---|
| `NetworkFailure` | — | Offline before sending, or the connection dropped |
| `TimeoutFailure` | — | Connect (15 s), receive (30 s) or upload send (120 s) timeout |
| `UnauthorizedFailure` | — | HTTP 401 |
| `ServerFailure` | `int statusCode`, `String? message` | Rejected-request wrapper (400), any other 4xx/5xx, or 2xx with `success: false` (provisional) |
| `ValidationFailure` | `Map<String, List<String>> fieldErrors`, `String? traceId` | 400/422 validation problem |
| `CacheFailure` | — | Secure-store or preferences read/write error |
| `UnknownFailure` | — | Unparseable body, unclassified status, unexpected error |

- `ValidationFailure.messagesFor(String field)` looks up fields case-insensitively. The server's
  messages are English-only, so they're used to know *which* fields failed. Features show their
  own localized text.
- `ValidationFailure.hasFieldErrorsOnly(Set<String> knownFields)` is false when any key (e.g.
  `""`, `model`, `id`) isn't a form field. The UI then shows the generic validation message.
- `message` is kept for features to recognise known cases and is **never shown raw**.
- `traceId` is diagnostic only.

## AppException (core/error), sealed, thrown by datasources and the ApiClient

`NetworkException`, `TimeoutException`, `UnauthorizedException`,
`ServerException(statusCode, message)`, `ValidationException(fieldErrors, traceId)`,
`CacheException`, `ParseException`, `UnknownException`, and `RequestCancelledException`.

Mapping: there is a 1:1 mapping to the Failure of the same name, and `ParseException` maps to
`UnknownFailure`. `RequestCancelledException` is **not** mapped to a Failure (see `UploadOutcome`).

## UploadOutcome\<T\> (core/network), sealed

- `UploadCompleted<T>(T value)`
- `UploadCancelled<T>()`

Upload operations return `Either<Failure, UploadOutcome<T>>`. A cancellation is a normal result
and has no error message.

## UploadProgress (core/network)

| Field | Type | Rule |
|---|---|---|
| sent | `int` | ≥ 0 |
| total | `int` | -1 if unknown |
| fraction | `double?` | `sent / total` when total > 0, otherwise null |

## SessionExpiredNotifier (core/network)

| Member | Meaning |
|---|---|
| `Stream<void> stream` | Broadcast stream. Emits once per expiry |
| `bool isExpired` | Latch. Set by the first 401 on a non-public endpoint |
| `void notifyExpired()` | Called by `ErrorInterceptor`. A no-op while latched |
| `void reset()` | Called by spec 003 after a successful login |

State transitions: `active --401 (non-public)--> expired --reset()--> active`.

## Stored values

| Store | Key | Type | Written by | Notes |
|---|---|---|---|---|
| Secure | `auth_token` | `String` (JWT) | spec 003 | Read by `AuthInterceptor` |
| Secure | `user_id` | `String` | spec 003 | — |
| Preferences | `app_language` | `'en'` \| `'ar'` | `SetLanguageUseCase` | Only explicit choices are saved |
| Preferences | `first_launch_done` | `bool` | Bootstrap, after the first successful launch | Used by later onboarding |

The secure store is cleared only by spec 003 (logout or session expiry). Clearing preferences on
logout is decided in spec 003; the language is not per-user.

## AppLanguage (core/l10n)

An enum with `en` (the default) and `ar`, plus `Locale get locale` and
`TextDirection get direction`.

Resolution rule (`ResolveInitialLanguageUseCase`):

1. A valid saved value wins.
2. Otherwise, if the device's first preferred locale has `languageCode == 'ar'`, use `ar`.
3. Otherwise use `en`.

`LocaleState` holds `AppLanguage language`.

## ConnectivityStatus (core/connectivity)

An enum with `online` and `offline`. The stream is debounced by 1 s and `distinct`, and the
initial value is emitted immediately. `ConnectivityState` holds `ConnectivityStatus status`.

## Route names (app/router)

| Name | Path | Screen |
|---|---|---|
| `home` | `/` | `HomePage` (placeholder) |
| — | any unknown path | `NotFoundPage` |
