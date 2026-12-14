# Contract: `SocialAuthService` (core/auth, spec 009)

A pure-Dart contract in `core/auth/` with one Firebase implementation. It is the only code that
touches `firebase_auth` or `google_sign_in`. Features and use cases see the contract, never the
packages. Tests use a fake. Research: R6, R7, R8, R18 and R19.

```text
abstract interface class SocialAuthService {
  /// Providers this phone can offer: Google everywhere, Apple on iOS only.
  List<SocialProvider> get available;

  /// Opens the provider's sheet and returns a fresh Firebase ID token.
  /// Never throws: cancel → cancelled, everything else → failed(code).
  Future<SocialSignInResult> signIn(SocialProvider provider);

  /// Withdraws Apple's authorization with the code from the last Apple
  /// sign-in in this flow. Never throws; returns whether it worked.
  Future<bool> revokeApple(String authorizationCode);

  /// Signs out of Firebase and Google. Never throws.
  Future<void> signOut();
}

enum SocialProvider { google, apple }   // ids "google.com", "apple.com"

sealed class SocialSignInResult
  ├─ SocialSignedIn(provider, idToken, hints: ProviderHints, appleAuthorizationCode?)
  ├─ SocialCancelled()
  └─ SocialFailed(SocialFailureReason reason)   // network | otherAccountExists | unavailable | unknown

class ProviderHints(firstName?, lastName?, email?)   // memory only, never stored
```

## Rules

| Rule | Where |
| --- | --- |
| A fresh token for every request: `getIdToken(true)` right after the sign-in that precedes it | R6, §5 proposal |
| Deletion re-verification signs in again, so the token is under 5 minutes old | FR-026, R10 |
| `signOut()` after every flow ends (any server outcome), at sign-out (R18) and after deletion (R10) | FR-008, FR-016, FR-021, FR-030, FR-037 |
| Cancel is a normal result, never an error, and is never logged above debug | FR-004 |
| An error is reported by **code only**. `e.message` is never logged or sent to Sentry | R19 |
| The token is logged only by the dev flavor's Dev tools action (`DEV_FIREBASE_ID_TOKEN`, debug) | R20 |
| `available` never contains `apple` on Android, so no Apple button there | FR-001 |
| `account-exists-with-different-credential` → `failed(otherAccountExists)` | R8 |
| Google `serverClientId` comes from the flavor's Firebase config, never from the code | R6 |

## Failure reasons → UI

| Reason | Screen |
| --- | --- |
| `network` | A.22 (offline) |
| `otherAccountExists` | A.21 with "You used <method> before" when this phone knows it (R4), else A.21 |
| `unavailable` (no Play services, Apple not set up) | A.21 |
| `unknown` | A.21 |
