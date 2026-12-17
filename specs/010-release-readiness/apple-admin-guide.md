# Apple setup for ApplyUni: steps for Abeer's Apple admin

Spec 010 (release readiness). Written 2026-12-17 for Abeer Education's Apple Developer admin.
Tracks: OR-10, OR-11, OR-14 to OR-18, A-104 to A-107, A-115, T040.

Everything below happens in two places:

- **Apple Developer** website: https://developer.apple.com/account
- **App Store Connect**: https://appstoreconnect.apple.com

You need the **Account Holder** or **Admin** role. Steps 7 and 10 need the **Account Holder**.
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
- Bundle ID: **Explicit**, `com.abeereducation.applyuni`
- Capabilities: tick **Push Notifications** and **Sign In with Apple** ("Enable as a primary App ID")

Register.

## 4. App Store Connect app record

App Store Connect → **Apps** → **+** → **New App**:

- Platform: **iOS**
- Name: `ApplyUni: Study in Malaysia`
- Primary language: **English (U.S.)**
- Bundle ID: the one from step 3
- SKU: `applyuni-ios`
- User access: **Full Access**

Then open the app → **App Information** → copy the numeric **Apple ID** (the in-app "Rate
ApplyUni" link needs it).

## 5. Distribution certificate

Certificates, IDs & Profiles → **Certificates** → **+** → **Apple Distribution** → upload the
file `ios-dist.csr` that the release owner sends you → **Download** the `.cer` file and send it
back. The matching private key stays with the release owner; never create or send one yourself.

## 6. App Store provisioning profile

**Profiles** → **+** → under Distribution choose **App Store Connect** → App ID
`com.abeereducation.applyuni` → the certificate from step 5 → name it exactly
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
- Identifier: `com.abeereducation.applyuni.signin`
- Tick **Sign In with Apple** → **Configure**:
  - Primary App ID: `com.abeereducation.applyuni`
  - Domain: `abeer-applyuni.firebaseapp.com`
  - Return URL: `https://abeer-applyuni.firebaseapp.com/__/auth/handler`
- Save → **Continue** → **Register**.

**Key.** Keys → **+** → name `ApplyUni Sign in with Apple` → tick **Sign in with Apple** →
**Configure** → primary App ID `com.abeereducation.applyuni` → **Save** → **Register** →
**Download** the `.p8` (one download only) → note the **Key ID**. The app needs this key to
withdraw a student's Apple sign-in when they delete their account (an Apple requirement).

**Email relay (easy to miss).** Certificates, IDs & Profiles → **Services** → **Sign in with
Apple for Email Communication** → register the domain or the email address that Abeer's server
sends from (password-reset and verification-code emails). Without this, students who choose
"Hide my email" never receive those emails.

## 10. EU trader declaration (Account Holder)

App Store Connect → **Business** → the **Digital Services Act** (trader status) section →
declare **trader** → enter Abeer Education's business address, phone and email. Apple shows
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
| 1 | Team ID sent | |
| 2 | Release owner invited as App Manager, with certificates access | |
| 3 | App ID with Push and Sign In with Apple | |
| 4 | App record created; Apple ID number sent | |
| 5 | Distribution certificate `.cer` sent | |
| 6 | Profile "ApplyUni AppStore" sent | |
| 7 | API key `.p8` (secure), Key ID and Issuer ID sent | |
| 8 | APNs key `.p8` (secure) and Key ID sent | |
| 9 | Services ID, Sign in with Apple key `.p8` (secure) and Key ID sent; email relay registered | |
| 10 | EU trader declaration submitted | |

## What the release owner does with them (for reference)

The `.p12` certificate is built from the `.cer` and the private key kept by the release owner.
The certificate, profile, API key and Team ID become GitHub release secrets. The APNs key and
the Sign in with Apple details go into the prod Firebase project. Then a signed iOS build is
checked and uploaded to TestFlight.
