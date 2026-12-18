# Apple setup for ApplyUni: steps for Abeer's Apple admin

Spec 010 (release readiness). Written 2026-12-17 for Abeer Education's Apple Developer admin.
Tracks: OR-10, OR-11, OR-14 to OR-18, A-104 to A-107, A-115, A-164, T040.

## Status, 2026-12-17

Maro decided on 2026-12-17 that the iOS app ships as **version 2.0.0 of Abeer's existing App Store
app**, not as a new app. The live record is "Applyuni", Apple ID **6757854719**, bundle id
**`com.abeerEducation`** (exact case), primary language **English (U.K.)**, version 1.0.0 today
(audit item A-164). The Android package stays `com.abeereducation.applyuni`.

**Done by Claude with Maro's admin access, 2026-12-17** (ids only; no secret value is in the repo):

| Step | Result |
|---|---|
| 1, 2 | Team ID is in the `APPLE_TEAM_ID` variable; Maro has App Manager. |
| 3 | App ID `com.abeerEducation` has Push Notifications and Sign In with Apple. |
| 4 | The record exists (see above). Nothing to create. Its Apple ID is in `AppContacts`. |
| 5 | Apple Distribution certificate, expires 2027-12-17. |
| 6 | App Store profile "ApplyUni AppStore" for `com.abeerEducation`. |
| 7 | App Store Connect API key "ApplyUni CI" (App Manager), key id UM7RY75V62. |
| 8 | APNs key, key id CF9NCV2Q82 (Sandbox & Production). |
| 9 | Services ID `com.abeerEducation.signin` (domain `abeer-applyuni.firebaseapp.com`, return URL `https://abeer-applyuni.firebaseapp.com/__/auth/handler`); Sign in with Apple key, key id 2G9JV8W5JT. |
| GitHub | `IOS_DIST_CERT_P12`, `IOS_DIST_CERT_PASSWORD`, `IOS_PROFILE`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` and the variable `APPLE_TEAM_ID` are set. |
| Firebase (prod) | New iOS app `1:1072376812063:ios:12e0ceee0c02c59dd9fb2a` ("ApplyUni iOS (App Store)", bundle id `com.abeerEducation`); its `GoogleService-Info.plist` is in `ios/config/prod/`. The Apple provider is enabled in prod Firebase Auth (Services ID above, code flow, key 2G9JV8W5JT). |

APNs key CF9NCV2Q82 is uploaded to the prod Firebase iOS app `com.abeerEducation` (development and production rows; Maro, 2026-12-18, OR-30).

**Still left:**

| Who | What |
|---|---|
| Maro (Admin) | EU trader declaration (step 10, OR-09). Checked 2026-12-18: an Admin can open it in App Store Connect, so the Account Holder is not needed. Have the business address, a business phone and email that can receive Apple's codes, and the registration certificate ready. |
| Abeer admin, with the backend team | Sign in with Apple private email relay (step 9): register the sending domain or address; it needs the backend's sending domain. |
| Abeer admin | Add the iPhone tester in App Store Connect (OR-19). |
| Whoever fixes billing | GitHub Actions billing, so a hosted run can start. |
| Maro | First dry run and tag `v2.0.0` (A-133); before submitting, check that the 2.0.0 version page keeps the live app's primary language, English (U.K.), and that the listing texts are in `en-GB`. |

The steps below are kept as the record of what each item is and how to redo it (yearly renewals,
a new key), with the ids updated.

Everything below happens in two places:

- **Apple Developer** website: https://developer.apple.com/account
- **App Store Connect**: https://appstoreconnect.apple.com

You need the **Account Holder** or **Admin** role. Step 7 (API access, if not yet on) needs the **Account Holder**; an Admin can do step 10 (checked 2026-12-18).
Follow the order, because later steps use earlier ones. Apple renames menus now and then; if a
label differs slightly, pick the closest match.

## 1. Team ID

Developer website → **Membership details** → copy the **Team ID** (10 characters). Not secret.

## 2. App Manager access for the release owner

App Store Connect → **Users and Access** → **+** → the release owner's Apple ID email → role
**App Manager** → tick **Access to Certificates, Identifiers & Profiles** → invite. The release
owner accepts the emailed invitation.

## 3. App ID with Push and Sign in with Apple

Developer website → **Certificates, IDs & Profiles** → **Identifiers** → **+** → **App IDs** →
**App**:

- Description: `ApplyUni`
- Bundle ID: **Explicit**, `com.abeerEducation`
- Capabilities: tick **Push Notifications** and **Sign In with Apple** ("Enable as a primary App ID")

Register.

## 4. App Store Connect app record

Not needed: the record already exists. It is "Applyuni", Apple ID `6757854719`, bundle id
`com.abeerEducation`, primary language **English (U.K.)**, and the new app is its version
**2.0.0** (A-164). Do not create a second app. The listing texts are in `fastlane/metadata/en-GB/`
and `ar-SA/`; the primary language stays English (U.K.), so no second English localization is added.

## 5. Distribution certificate

Certificates, IDs & Profiles → **Certificates** → **+** → **Apple Distribution** → upload the
file `ios-dist.csr` that the release owner sends you → **Download** the `.cer` file and send it
back. The matching private key stays with the release owner; never create or send one yourself.

## 6. App Store provisioning profile

**Profiles** → **+** → under Distribution choose **App Store Connect** → App ID
`com.abeerEducation` → the certificate from step 5 → name it exactly
**`ApplyUni AppStore`** (the build looks for this name) → **Generate** → download the
`.mobileprovision` file and send it.

## 7. App Store Connect API key (Account Holder)

App Store Connect → **Users and Access** → **Integrations** → **App Store Connect API** →
**Team Keys**:

1. First time only: **Request Access** and accept the terms.
2. **+** → name `ApplyUni CI` → access **App Manager** → **Generate**.
3. **Download** the `.p8` file. Apple allows one download only.
4. Note the **Key ID** (in the list) and the **Issuer ID** (shown above the list).

The `.p8` is a secret (see "How to send" below).

## 8. APNs key (push notifications on iPhone)

Certificates, IDs & Profiles → **Keys** → **+** → name `ApplyUni APNs` → tick **Apple Push
Notifications service (APNs)** (if asked for an environment: **Sandbox & Production**) →
**Register** → **Download** the `.p8` (one download only) → note the **Key ID**.

## 9. Sign in with Apple: Services ID, key and email relay

**Services ID.** Identifiers → **+** → **Services IDs**:

- Description: `ApplyUni Sign in with Apple`
- Identifier: `com.abeerEducation.signin`
- Tick **Sign In with Apple** → **Configure**:
  - Primary App ID: `com.abeerEducation`
  - Domain: `abeer-applyuni.firebaseapp.com`
  - Return URL: `https://abeer-applyuni.firebaseapp.com/__/auth/handler`
- Save → **Continue** → **Register**.

**Key.** Keys → **+** → name `ApplyUni Sign in with Apple` → tick **Sign in with Apple** →
**Configure** → primary App ID `com.abeerEducation` → **Save** → **Register** →
**Download** the `.p8` (one download only) → note the **Key ID**. The app needs this key to
withdraw a student's Apple sign-in when they delete their account (an Apple requirement).

**Email relay (easy to miss).** Certificates, IDs & Profiles → **Services** → **Sign in with
Apple for Email Communication** → register the domain or the email address that Abeer's server
sends from (password-reset and verification-code emails). Without this, students who choose
"Hide my email" never receive those emails.

## 10. EU trader declaration (Admin or Account Holder)

App Store Connect → **Business** → **ABEER AL GHADA SDN. BHD.** → the red banner's **Complete
Compliance Requirements** → **I'm a trader under the DSA** → **Next** → declare **trader** → enter Abeer Education's business address, phone and email. Apple shows
these on the App Store page in the EU, so use company contacts, not a person's. Without the
declaration the app cannot be offered in EU countries.

## How to send everything to the release owner

**Secrets: only through a password-manager share or an encrypted file, never by plain email or
chat:**

- the three `.p8` files (steps 7, 8 and 9)

**Not secret: can be sent normally:**

- Team ID (1)
- Apple ID number of the app (4)
- `.cer` (5) and `.mobileprovision` (6)
- Key IDs and Issuer ID (7, 8, 9)
- Services ID (9)
- the sending domain or address registered for the email relay (9)
- "done" for steps 2, 3 and 10

## Checklist

| # | Item | Done |
|---|---|---|
| 1 | Team ID sent | done 2026-12-17 |
| 2 | Release owner invited as App Manager, with certificates access | done 2026-12-17 |
| 3 | App ID with Push and Sign In with Apple | done 2026-12-17 |
| 4 | App record exists (Applyuni, 6757854719) | done 2026-12-17 |
| 5 | Distribution certificate `.cer` sent | done 2026-12-17 |
| 6 | Profile "ApplyUni AppStore" sent | done 2026-12-17 |
| 7 | API key `.p8` (secure), Key ID and Issuer ID sent | done 2026-12-17 |
| 8 | APNs key `.p8` (secure) and Key ID sent | done 2026-12-17 |
| 9 | Services ID, Sign in with Apple key `.p8` (secure) and Key ID sent; email relay registered | Services ID and key done 2026-12-17; email relay open |
| 10 | EU trader declaration submitted | |

## What the release owner does with them (for reference)

The `.p12` certificate is built from the `.cer` and the private key kept by the release owner.
The certificate, profile, API key and Team ID become GitHub release secrets. The APNs key and
the Sign in with Apple details go into the prod Firebase project. Then a signed iOS build is
checked and uploaded to TestFlight.
