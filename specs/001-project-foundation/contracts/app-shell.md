# Contract: App shell extension points

These are the hooks later specs plug into without restructuring the foundation.

| Extension point | Location | Used by | Contract |
|---|---|---|---|
| `RouteGuard` | `app/router/route_guard.dart` | 003 (auth guard), 009 | `String? redirect(BuildContext context, GoRouterState state)`. Returns a location to redirect to, or null. Guards run in registration order, and the first non-null result wins. |
| Guard registration + `refreshListenable` | `app/router/app_router.dart` | 003 | `AppRouter.create(flavor: ..., errorReporter: ..., guards: [...], refreshListenable: ...)`. `flavor` and `errorReporter` let route builders pass flavor-dependent options and services (the dev-only language switch, the prod-debug "Send test error" button) to pages without a `getIt` call in the widget. Spec 003 passes `AuthBloc`'s stream as a `Listenable`. |
| Launch decision | the guards evaluated on `initialLocation` (`/`) | 003 | No guards in 001, so launch always lands on home. The signed-in/signed-out decision is an `AuthGuard`, with no other code change. |
| Deep links | go_router platform route handling | 009 | Any registered path can be opened from outside the app. URL schemes and domains are added in the native config by 009. |
| Session expired | `SessionExpiredNotifier.stream` | 003 | Emits once per expiry. The listener clears the session and routes to login, then calls `reset()` after the next successful login. |
| Global blocs | `app/app.dart` `MultiBlocProvider` above the router | 003 | Holds `LocaleCubit` now. Spec 003 adds `AuthBloc` (CLAUDE.md v1.4: the only two global blocs). |
| Language | `LocaleCubit.setLanguage(AppLanguage)` | 010 | Persists the choice and rebuilds `MaterialApp` with the new locale and direction. |
| DI | `registerXDependencies(GetIt sl)` called from `app/di/injection.dart` | every spec | Lazy singletons for datasources, repositories and use cases. Factories for blocs and cubits. |
| Offline state | `ConnectivityCubit` (route-scoped) + `OfflineBanner` | every data screen | The page builder provides the cubit, and the banner reads it. |
| Error reporting | `ErrorReporter.report(error, stackTrace, {level, hint})` | every spec | `level` is a `ReportLevel`, default `error`. Scrubbed Sentry capture in prod with a `SENTRY_DSN`; a no-op otherwise. |
| Upload | `ApiClient.upload` + `UploadOutcome` | 008 | `upload` returns the parsed value and throws `RequestCancelledException` on cancel; repositories return `UploadOutcome`. See `api-layer.md`. Type and size validation is in 008. |

## Screens delivered

| Screen | Content | Notes |
|---|---|---|
| Native splash | Navy `#182841`. Reverse lockup, or the feather alone on Android 12+ | Logo master files from Maro (brand book: never from the PDF) |
| HomePage | Localized app title and "foundation ready" text | Dev flavor: language switch (EN/AR). Prod debug builds: "Send test error" button. Release prod: nothing extra. |
| NotFoundPage | Localized "Page not found" with a "Go home" button (48×48 minimum) | Shown for any unknown route |
| OfflineBanner | Localized "You're offline" strip at the top | Shown on HomePage to demonstrate it |
