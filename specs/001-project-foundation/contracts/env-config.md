# Contract: Environment configuration

Build-time configuration is passed with `--dart-define-from-file=env/<flavor>.json`.

## Files

| Path | Committed | Content |
|---|---|---|
| `env/example.json` | yes | Placeholder values. CI uses it for builds and tests |
| `env/dev.json` | **no** (gitignored) | Real dev values from Maro |
| `env/prod.json` | **no** (gitignored) | Real prod values from Maro |

`.gitignore` contains `env/*.json` and `!env/example.json`.

## Schema

```json
{
  "FLAVOR": "dev",
  "API_BASE_URL": "https://system.abeereducation.com",
  "SENTRY_DSN": "",
  "ENABLE_LOGGING": true
}
```

| Key | Required | Rule |
|---|---|---|
| `FLAVOR` | yes | `dev` or `prod`. Must match the entry point |
| `API_BASE_URL` | yes | Absolute URL with no trailing slash. `https` for prod; dev also accepts `http` (amended 2026-11-05: the dev server has no TLS) |
| `SENTRY_DSN` | no | Not used in dev, but its shape is still checked when set. Empty for prod means crash reporting is off, with a startup warning. When set, it must have the DSN shape `https://<key>@<host>/<project id>` (`http` is also accepted), or the launch stops (Sentry would otherwise throw before any error hook exists). Becomes mandatory for store builds in spec 011 |
| `ENABLE_LOGGING` | no (default `false`) | Network logging. Debug builds only (ignored in profile and release) |

On a violation, the app throws a `StateError` before `runApp`, naming the key and saying
"run with `--dart-define-from-file=env/<flavor>.json`; see README".

## Flavor matrix

| | dev | prod |
|---|---|---|
| Entry point | `lib/main_dev.dart` | `lib/main_prod.dart` |
| Android flavor / iOS scheme | `dev` | `prod` |
| App name (Latin script in every language) | ApplyUni Dev | ApplyUni |
| Identifier | `com.abeereducation.applyuni.dev` | `com.abeereducation.applyuni` |
| Server | the dev server (`http`, since 2026-11-05) | `https://system.abeereducation.com` |
| Crash reporting | off | on when `SENTRY_DSN` is set |
| Language switch on home | shown | hidden |
| "Send test error" (debug builds only) | hidden | shown |
| Minimum OS | Android 7.0 (API 24) / iOS 15 | Android 7.0 (API 24) / iOS 15 |
