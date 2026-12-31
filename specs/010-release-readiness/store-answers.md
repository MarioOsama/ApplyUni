# Store answers — Apply Uni 1.0 (spec 010, T044)

**Drafted:** 2026-12-16, from [privacy-facts.md](privacy-facts.md) (checked 2026-12-15), the release
audit, [research.md](research.md) R1, R15 and R23, and Apple's and Google's pages read on 2026-12-16
(each cited where used).

These are the answers that cannot be uploaded by the pipeline. Maro (or Abeer) enters them by hand in
App Store Connect and Play Console (T049). Each answer shows the field as the console names it, the
answer, and where the answer comes from. Nothing here is a credential or personal data.

**How to read the "Source" column**

- `PF row N` / `PF §N`: a row or section of `privacy-facts.md`.
- `A-NNN`: a row of `release-audit.md`. `OR-NN`: a row of `outside-requests.md`.
- `FR-NNN`: `spec.md`. `Rn`: `research.md`. `OQn`: open question n in `privacy-facts.md` §7.
- `Maro, date`: a decision he made.
- **Depends on X**: the answer is correct only once X is done. Do not enter it before.
- **For Maro to confirm**: a judgement call made while drafting; it is not decided.

**Console wording drifts.** The field names below are as the consoles name them on 2026-12-16 where a
source page showed them, and are marked "as shown at entry" where only the topic is known. FR-029
requires a re-check against both stores' published rules on the submission date; record that check
in section 12.

**Update 2026-12-18 (Maro, Apple first): the Apple answers are entered on the existing 1.0.0 record,
not on a new one.** What is already there, and what changes:

- **App Privacy label:** the live label lists Name, Email, Phone, Contacts, Photos or Videos. It must be
  **updated** to section 1 below (A-094), not left as it is.
- **Age rating:** the live rating is 4+. Apple will ask the new Location Sharing and Dating questions;
  answer them as in section 3 (16+ override, A-159).
- **Content rights:** already "Yes"; Abeer still confirms the rights in writing (A-114).
- **Languages:** only English (U.K.) exists; Arabic (`ar-SA`) is added by 2.0.0.
- **Privacy policy URL:** the live record links a generic TermsFeed page (2025-09-03) that does not
  describe this app; Abeer's own policy replaces it before review (A-111, A-167).
- **Availability:** all countries and regions except China mainland, on iPhone and iPad (section 4).

**Update 2026-12-29 (Google Play): the Play answers for App content and the store settings are entered**
(Claude in Maro's Chrome; section 12). The account is an organization account and the app record is
"ApplyUni: Study in Malaysia". Saved answers go to Google when the app is first sent for review and can
be edited until then. Older "pending" text below is kept as history, with a dated "Done" note.

---

## 1. Apple: App Privacy ("App Privacy" in App Store Connect)

Source of every row: PF §4 (draft mapping) and PF rows 1 to 11. Apple's definitions:
https://developer.apple.com/app-store/app-privacy-details/ (not re-read on 2026-12-16; R1 and the
audit's rules table hold the earlier read).

**Do you or your third-party partners collect data from this app?** Yes.

**Data used to track you** (Apple's meaning: linked with third-party data for ads or shared with
data brokers): **None.** Source: PF §2 ("Tracking and ads: none"), FR-023. The same answer is in
`ios/Runner/PrivacyInfo.xcprivacy` (no tracking, no tracking domains; A-087).

**Data linked to you.** Purpose for every type: **App Functionality** only (no Analytics, no
Developer's Advertising, no Third-Party Advertising, no Product Personalization, no Other Purposes).
Source: PF §4 notes.

| Apple category | Data type | Linked | Tracking | Purpose | Source |
|---|---|---|---|---|---|
| Contact Info | Name | yes | no | App Functionality | PF rows 1, 5, 7 |
| Contact Info | Email Address | yes | no | App Functionality | PF rows 1, 3 |
| Contact Info | Phone Number | yes | no | App Functionality | PF rows 1, 5, 7 |
| User Content | Photos or Videos (passport and document photos) | yes | no | App Functionality | PF row 4 |
| User Content | Other User Content (PDF documents, applications, saved programmes) | yes | no | App Functionality | PF rows 4, 5, 6 |
| User Content | Customer Support (contact form) | yes | no | App Functionality | PF row 7 |
| Identifiers | User ID (account id) | yes | no | App Functionality | PF row 1 |
| Identifiers | Device ID (push address and the Firebase installation id behind it) | yes | no | App Functionality | PF row 8 |

**Data not linked to you.**

| Apple category | Data type | Linked | Tracking | Purpose | Source |
|---|---|---|---|---|---|
| Diagnostics | Crash Data | **no**, **depends on A-055** | no | App Functionality | PF row 11 |
| Diagnostics | Performance Data | **no**, **depends on A-055**, and only if app-hang reports stay on (OQ6) | no | App Functionality | PF row 11, OQ6 |

**Not declared** (answer none): Health and Fitness, Financial Info, Location, Sensitive Info, Contacts,
Browsing History, Search History (**depends on OQ5**: add Usage Data, Search History only if the
backend says it stores search words), Purchases, Usage Data, Other Data. Source: PF §2.

Notes for the person entering it:

- **"Not linked" for diagnostics depends on A-055, A-057 and T043.** The Dart side drops the user,
  install id and location (T025). Native crash events skip the Dart scrubber, so Maro's server-side
  rules in Sentry (A-055, A-057) must be in place and proved on a raw native event in T043 (A-058).
  Until then, enter these two rows as **linked** or wait. If T043 fails, they stay linked and the
  policy changes (PF §4 notes).
- Passport: Apple has no government-ID type, so images go under Photos or Videos and PDFs under Other
  User Content. Apple's category for a push token is unverified (R1); PF declares it as Device ID.
  Both: confirm on the submission date (PF open question 9; for Maro to confirm).
- **Universities (A-151).** Apple's label asks about data collected by the app **and its third-party
  partners**, and has no separate "shared" switch. The types above already cover what is sent in an
  application (name, phone, documents, programme), so the label does not change whichever way A-151
  is answered. What A-151 changes is Abeer's policy, which must say who receives applications
  (guideline 5.1.2(i): "You must clearly disclose where personal data will be shared with third
  parties", https://developer.apple.com/app-store/review/guidelines/, read 2026-12-16).
- **Firebase user record (A-150).** Sign-in with Google or Apple creates a user record in Abeer's
  Firebase project. Since 2026-12-20 (Maro) the app deletes it when the student deletes the account
  after confirming with Google or Apple. It can remain when the deletion is confirmed with the
  password only, or when the student used both Google and an Apple "Hide My Email" address (two
  records; only the one used for the deletion is removed), and when a Google or Apple sign-in ends
  without an ApplyUni account (stopped at Complete your account or a link screen, or refused as not a
  student account; Maro, 2026-12-30): declared, clean-up later. It does not add
  a data type (it is the Email Address, Name and User ID already declared). It affects the deletion
  page and the policy, not the label.

## 2. Google Play: Data safety ("Data safety" under App content)

Source: PF §5 (draft mapping), PF §3. Definitions read on 2026-12-16 at
https://support.google.com/googleplay/android-developer/answer/10787469:

- "Collect" means transmitting data from your app off a user's device.
- "Sharing" refers to transferring user data collected from your app to a third party.
- Not "sharing": a transfer to a **service provider** that processes it on the developer's behalf
  ("processes user data on behalf of the developer and based on the developer's instructions"); a
  transfer "for specific legal purposes"; "Transferring user data to a third party based on a specific
  user-initiated action, where the user reasonably expects the data to be shared, or based on a
  prominent in-app disclosure and consent that meets the requirements described in our User Data
  policy"; and fully anonymized data.

**Does your app collect or share any of the required user data types?** Yes (collect).
**Is all of the user data collected by your app encrypted in transit?** Yes. Source: PF §5 (HTTPS
only; the prod build refuses a non-HTTPS base URL).
**Do you provide a way for users to request that their data is deleted?** Yes. Source: PF §5, FR-020.

- In app: Profile, Delete account (spec 009).
- Web: Abeer's deletion-request page, URL **pending from Abeer (OR-03)**; it also **depends on the
  backend's answer on what deletion removes (OR-33, A-079)** and on the Firebase decision (A-150).
  For A-150 (Maro, 2026-12-20), the page says the Google or Apple sign-in record is deleted with the
  account when the deletion is confirmed with Google or Apple, and may remain otherwise (a deletion
  confirmed with the password only, or a second record from another sign-in method). Since 2026-12-30
  (Maro) it also says that a Google or Apple sign-in that never became an ApplyUni account may leave a
  sign-in record. No Data safety answer changes (the data types are already declared).
- **Done 2026-12-29:** the URL is https://marioosama.github.io/ApplyUni/delete-account/ (EN and AR,
  written by Claude, on GitHub Pages; A-112). What the backend really deletes is still open (A-079).

**Data types** (Shared column explained in the next subsection):

| Play category | Type | Collected | Shared | Ephemeral | Required or optional | Purposes | Source |
|---|---|---|---|---|---|---|---|
| Personal info | Name | yes | no (for Maro to confirm, A-151) | no | required | App functionality, Account management | PF rows 1, 5, 7 |
| Personal info | Email address | yes | no | no | required | App functionality, Account management | PF rows 1, 3 |
| Personal info | Phone number | yes | no (for Maro to confirm, A-151) | no | required | App functionality, Account management | PF rows 1, 5, 7 |
| Personal info | User IDs | yes | no | no | required | App functionality, Account management | PF row 1 |
| Photos and videos | Photos | yes | no (for Maro to confirm, A-151) | no | optional | App functionality | PF row 4 |
| Files and docs | Files and docs | yes | no (for Maro to confirm, A-151) | no | optional | App functionality | PF row 4 |
| Messages | Other in-app messages (contact form) | yes | no | no | optional | App functionality | PF row 7 |
| App activity | Other user-generated content (applications, saved programmes) | yes | no (for Maro to confirm, A-151) | no | optional | App functionality | PF rows 5, 6 |
| App info and performance | Crash logs | yes, **depends on A-055** for the "no ids" claim | no | no | required | App functionality | PF row 11 |
| App info and performance | Diagnostics (ANR and hang reports) | yes, only while those reports stay on (**OQ6**) | no | no | required | App functionality | PF row 11, OQ6 |
| Device or other IDs | Device or other IDs (push token, Firebase installation id) | yes | no | no | optional | App functionality | PF row 8 |

Purposes: never choose Advertising or marketing, Fraud prevention, Personalization or Analytics. Source:
PF §5.

**Answer no (not collected) for:** Location (approximate and precise), Financial info, Health and
fitness, Contacts, Calendar, Audio (voice, music, other), Web browsing history, App interactions,
Installed apps, In-app search history (**depends on OQ5**), Race and ethnicity, Political or religious
beliefs, Sexual orientation, Other sensitive info, Videos, Other actions. Source: PF §2, §5.

**Other declarations on the form:** data is not sold; no data is processed only on the device; not
committed to the Play Families policy (the app is not for children, section 5); no independent security
review. Privacy policy URL: **pending from Abeer (A-111, OR-02)**. Source: PF §5.

**Done 2026-12-29:** entered in Play Console: 11 data types collected (the table above), none shared,
encrypted in transit; accounts are created with username and password and with OAuth; deletion URL as
above; privacy policy URL https://abeereducation.com/privacy-policy. The optional question about
deleting some data without deleting the account is left unanswered (it needs a separate URL).

### The sharing decision for applications and documents (A-151), for Maro to confirm

**The question.** The app sends the student's name, phone number, documents and chosen programmes
to **Abeer's server only**. Abeer's counsellors then pass an application to the universities the
student chose. Does that make the data "shared" in Play's Data safety?

**Draft answer: no, it is not "sharing"**, because of Google's user-initiated exemption quoted
above (read 2026-12-16 at the URL in this section): "a specific user-initiated action, where the user
reasonably expects the data to be shared".

**Why the draft relies on it**

1. The transfer starts with a student action. The student chooses the universities in Apply, reviews
   the application and taps send. The app never forwards anything on its own.
2. The student reasonably expects it: the whole purpose of the screen is to apply to those
   universities. The app also says so in words: the delete-account screen warns that "Applications
   already sent to universities can't be withdrawn by deleting your account".
3. Abeer's server is Abeer's own service. The step "from Abeer to the university" is made by Abeer
   for the student's request.

**Conditions the draft depends on (all three must be true).** If any fails, change **Name, Phone
number, Photos, Files and docs, and Other user-generated content (applications)** to **Shared: yes**
and add "Personal info" and the others to the shared list on the form:

- Abeer sends the application only to the universities the student chose in that application. Not to
  other universities, partners, sub-agents, lead brokers or advertisers.
- Abeer uses it only to process that application. No sale or other use by the receiving party that
  the student would not expect.
- Abeer's policy says who receives applications and why (A-111; the policy page is the "disclosure"
  the exemption leans on, and Apple's 5.1.2(i) needs it too).

**Why not "yes, shared" as the safe default.** Declaring "shared" is always accepted by Google, but it
puts a "shared with third parties" line on the listing for an app whose whole function is applying to
universities, and the exemption is written for exactly this case. **The risk is the other way:** if a
reviewer or Abeer's own practice makes the exemption fail, "not shared" is a false declaration (Google
can reject the update or remove the app for a mismatch). Abeer's answer to A-151 settles it: "only the
universities the student chose" supports the draft; anything else flips it.

**For Maro to confirm:** the draft "not shared", on the strength of Abeer's written answer to A-151.
Until that answer exists, A-151 stays `open-blocks` and the Data safety form must not be submitted.

**Done 2026-12-28 (Maro): "not shared".** Abeer's privacy policy
(https://abeereducation.com/privacy-policy, Arabic) now states that only the necessary documents and
data are shared with accredited Malaysian universities and institutes, for the admission application
the student chooses, so the three conditions above are met (A-151 resolved). Entered 2026-12-29.

## 3. Apple: age rating (questionnaire in App Store Connect)

Definitions read on 2026-12-16 at
https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions
and https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating .
The questionnaire lists content descriptors, in-app controls and capabilities, each with a frequency
(none, infrequent, frequent).

| Section | Question | Answer | Reason and source |
|---|---|---|---|
| In-app controls | Parental Controls; Age Assurance | not selected | The app has neither. |
| Capabilities | **Unrestricted Web Access** ("Users can navigate to any webpage within the app or freely browse the web") | **None** | The only web pages the app opens are Abeer's Privacy policy and Terms, fixed addresses in `lib/core/config/app_links.dart`, shown in an in-app browser view (`launchUrl` with `inAppBrowserView`). The student cannot type or follow any other address. Checked 2026-12-16. |
| Capabilities | **User-Generated Content** ("the broad distribution of content created by users as a component of the app's intended user experience") | **None** | Documents, applications and saved programmes are sent to Abeer only and shown back only to their owner. Nothing a student creates is shown to other students. |
| Capabilities | **Messaging and Chat** ("Users can directly communicate with one another through features within the app") | **None** | The contact form sends one message from a student to Abeer. It is not communication between users: no inbox, no reply thread, no other users. |
| Capabilities | **Shared Location** ("Sharing of real-world location with another person or group") | **None** | No location permission; the country in the apply form is a typed form answer (PF §2). |
| Capabilities | Social Media; Advertising | **None** | No feed, no ads, no analytics (PF §2, FR-023). |
| Mature themes | **Dating and Relationships** | **None** | Nothing that connects people. |
| Mature themes | Mature or suggestive themes; profanity or crude humor; horror or fear; alcohol, tobacco or drugs; sexual content or nudity; gambling and simulated gambling; contests; loot boxes; violence of any kind; guns or weapons; medical or health information | **None** for each | An education app showing university and programme information (FR-026). |
| Calculated result | Apple's rating from the answers above | **4+** | Apple's tier table: 4+ is the floor when nothing is selected. |
| **Override to Higher Age Rating** | The app's own audience is 16 and over (FR-026) | **16+** | Maro's decision (FR-026, specify 2026-12-15). Apple's page: "To increase the rating of your app to a rating that exceeds the rating assigned by Apple, choose Override to Higher Age Rating"; and "If your app has a EULA with minimum age requirements that exceed the rating that Apple calculated, you must override to a rating that adheres to the requirements". The listing and Abeer's policy must say 16 and over too (section 5). For Maro to confirm that the override is wanted; **the audit should hold it as its own item.** |
| Age category | Made for Kids | **No** | Not for children; not selectable above 9+ anyway. |
| Regional | Korea rating classification number | none | Not applicable (App Review asks only when GRAC rates differently). |

Contact form versus messaging: per Apple's words, "Messaging and Chat" is users communicating **with
one another**. The form is one-way to the company, so the answer is none. If a reviewer disagrees, the
cost is a higher calculated tier, which the 16+ override already covers, so the displayed rating
cannot go wrong either way.

## 4. Apple: other App Store Connect answers

| Field (as the console names it) | Answer | Source |
|---|---|---|
| **Export compliance**: "Does your app use encryption?" and the `ITSAppUsesNonExemptEncryption` key | **Exempt.** `ITSAppUsesNonExemptEncryption = NO` is set in `Info.plist` (T024), so App Store Connect does not ask at every build. The app uses only HTTPS and encryption provided by the operating system. | FR-025; Maro, 2026-12-15 (R0 P6); A-088. **Abeer confirms in writing (A-113, OR-04, T048)**, including whether a year-end self-classification report applies to Abeer (Abeer's legal call). |
| **Content Rights**: "Does your app contain, show, or access third-party content?" (wording as shown at entry) | **Yes.** University names, logos and photos from Abeer's catalogue. Answer "I have the necessary rights" **only after Abeer confirms them**. | A-114, OR-05, T048. **Pending on Abeer.** |
| **Advertising Identifier** question (if shown) | **No.** No ad SDK; no `NSUserTrackingUsageDescription`. | PF §2. |
| **Sign-in required** (App Review Information) | Yes, with the demo account (section 9). Google and Sign in with Apple both exist on iPhone. | FR-021, FR-027, R23. |
| **EU Digital Services Act: trader status** | **Trader.** Abeer's verified phone, email and business document were entered by the Apple Account Holder (2026-12-18; Digital Services Act status Active, 27 countries or regions). **Not copied here.** | R0 P7; OR-09; A-115 resolved. |
| **Price** | Free; no in-app purchases. | FR-028. |
| **Availability** | **All countries and regions except China mainland**, including the EU (trader declaration done 2026-12-18). **iPhone and iPad** (the live 1.0.0 supports iPad and Apple refuses an update that drops a device; phone layout on iPad, portrait). Done in App Store Connect, Pricing and Availability, with Maro's OK at the time. Apple asks apps already live in China mainland for a security assessment and an AI-content declaration by 2027-01-31. | FR-028; Maro, 2026-12-18; A-165, A-166; R28. |
| **Category** | Primary: **Education**. Secondary: none. | FR-028, `primary_category.txt`. |
| **Copyright** | `2026 Abeer Education` (in `fastlane/metadata/copyright.txt`) | SM contract. |
| **Privacy policy URL** (App Information) | Abeer's page (per language), **pending**. | A-111, OR-02, T047. |
| **Age Suitability URL** (optional) | Leave empty. | none. |

## 5. Google Play: target audience, content rating and declarations

**Target audience and content** (under App content). Google's page for this section was read on
2026-12-16 at https://support.google.com/googleplay/android-developer/answer/9867159 .

| Field (as shown at entry) | Answer | Source |
|---|---|---|
| **Target age groups** | **16-17 and 18 and over.** Not 5 and under, 6-8, 9-12 or 13-15. | FR-026, Maro (clarify, 2026-12-15). |
| Does the app appeal to children? | No. | FR-026. Because no child group is chosen, the Families policy does not apply. |
| Ads | **No ads** (the app contains none). | PF §2. |
| **Advertising ID** | **No**: the app does not use it; the `AD_ID` permission is not in the built app. | PF §2 (merged prod manifest checked 2026-12-15). |
| **Government apps** | **No.** | R1 (declaration list); the app is not a government app. |
| **Financial features** | **No.** The app has no payments, loans, banking or crypto. | PF §2. |
| **Health** (health apps declaration) | **No.** Reads no health data. | PF §2. |
| News app | **No.** | none. |
| Category | **Education** (tags: as the listing needs). Store contact details (email, website, phone): from Abeer's role contacts, OR-08. | FR-028. |
| Countries and regions | **All countries and regions.** | FR-028. |
| Price | **Free**, no in-app purchases. | FR-028. |
| Account type | **Open**: personal or organization (decides the developer details on Data safety, not the answers). | OR-01 (Abeer). |

**Done 2026-12-29:** account type **organization** (A-108). Entered: target age groups 16-17 and 18 and
over; ads no; advertising ID no (the merged manifest has no `AD_ID`); government no; financial features
none; health none; category Education; store contact email info@abeereducation.com, the head office
phone (the number in `fastlane/metadata/review_information/phone_number.txt`) and website
https://abeereducation.com. The app record is free. Countries and regions are not recorded as set yet.

**Content rating (IARC questionnaire, "Content rating" under App content).** The help pages do not list
the questions, so this section records the **answer by content**, and the exact question wording and
category name must be noted **as shown in the console on entry** (the category is expected to be the
education or reference one; not verified).

| Content | Answer | Source |
|---|---|---|
| Violence, blood, fear | None. | FR-026. |
| Sexuality, nudity | None. | FR-026. |
| Profanity or crude humor | None. | FR-026. |
| Controlled substances (alcohol, tobacco, drugs) | None. | FR-026. |
| Gambling, simulated or real | None. | FR-026. |
| User interaction: can users communicate with each other, or share user-generated content with others? | **No.** The app lets a student send a message to the company through a form, and nothing else. | FR-026; section 3 (same reasoning). |
| Shares the user's location with other users | **No.** | PF §2. |
| Digital purchases | **No.** | FR-028. |
| Shares personal information with third parties (if asked) | Answer the same way as Data safety in section 2 (**depends on A-151**). | A-151. |
| Web browsing or unrestricted internet | No (only Abeer's two fixed policy pages open, section 3). | `app_links.dart`. |
| Correspondence email (IARC asks for one) | A role mailbox on an Abeer domain, **pending**. | OR-07 / OR-08, **A-117**. |

**Done 2026-12-29:** questionnaire completed (Maro approved accepting the IARC terms). Category: **All
Other App Types**. Correspondence email: info@abeereducation.com (A-160). Every content question **No**,
except two answered **Yes**:

- **Online content: Yes** (the catalogue loads from the server). This differs from the table above,
  which did not list the question.
- **Primarily a news or educational product: Yes.** The table above did not list this either; it is a
  rating question, not the "News app" declaration in the first table.

Resulting ratings: ESRB Everyone; PEGI 3; USK all ages; ClassInd all ages (Livre); IARC generic 3+;
Google Play 3+ for Russia and South Korea.

Google reads accuracy seriously: "Misrepresentation of your app's content may result in its removal or
suspension" (answer 9859655, read 2026-12-16).

## 6. Third-party content (both stores)

Both stores treat the university names, logos and photos as third-party content. The answer is **yes**,
the rights belong to the universities and Abeer holds Abeer's permission to show them (to be
confirmed). **Pending on Abeer (A-114, OR-05, T048).** The same confirmation covers the store
screenshots (T054, T055).

## 7. App Store Connect and Play Console: "App access" and review notes

The text of the review notes is in `fastlane/metadata/review_information/notes.txt` (T045, English,
under 4000 characters). It reaches Apple through fastlane. For **Play Console's "App access"**
(login-required), enter the same instructions by hand in English: "All or some functionality is
restricted", the demo email and password, and the notes' walk-through. Source: FR-027, R23.

**What is written here is only the rule.** The credentials are never in the repo or this file:

- Main demo account ("ApplyUni Review"): email and password in **GitHub secrets** (`REVIEW_DEMO_USER`,
  `REVIEW_DEMO_PASSWORD`) and **Maro's password manager**. The release job writes the gitignored
  `demo_user.txt` and `demo_password.txt` for Apple. Maro types the same values into Play's App access.
- Second, disposable account ("ApplyUni Review Two"), for deletion: **decided by the lead on 2026-12-16
  (Maro may override).** App Store Connect holds one demo pair, so the Apple notes do not mention this
  account. They tell the reviewer to create a new account in the app (Create account, or Sign in with
  Apple) and delete that one, and not to delete the demo account. Play's App access form accepts more
  than one login, so Maro enters "ApplyUni Review Two" there by hand, with the same note about
  deletion. Its credentials stay in Maro's password manager only, never in the repo. No new GitHub
  secrets are needed.
- Both demo accounts are flagged by the backend as test accounts, are student accounts (`userType: 2`) and
  the main one is seeded (specimen passport, one attachment, one application, two saved programmes).
  **Waits on T046, A-116 (mailboxes) and the backend's flag.** Check both before each submission.
- Apple's "Sign-in required" box is ticked. Sign in with Apple and Google both create **new** accounts,
  so the seeded data is only on the demo account.

**Done 2026-12-29 (Play, "Sign in details"):** two sets with English instructions, "Demo student account"
(seeded; do not delete it) and "Deletion test account" (to test deletion). Maro typed both logins; they
are not in the repo. The demo accounts were created and seeded on 2026-12-22 (A-096). The backend has no
test-account flag (A-078, 2026-12-17), which replaces the "flagged by the backend" line above.

## 8. Account deletion declarations

| Store | Answer | Source |
|---|---|---|
| Apple (5.1.1(v)) | In-app deletion exists: Profile, Delete account (confirm with password or the sign-in provider). Apple's authorization is withdrawn for Apple-linked accounts. The review notes name it. Quote: "If your app supports account creation, you must also offer account deletion within the app" (https://developer.apple.com/app-store/review/guidelines/, read 2026-12-16). | spec 009; FR-020, FR-021. |
| Google Play | In-app deletion plus a **web deletion URL** (Abeer's page naming "ApplyUni" and Abeer Education). **URL pending (OR-03); text depends on A-079 and A-150.** **Done 2026-12-29:** https://marioosama.github.io/ApplyUni/delete-account/, entered in Play Console (A-112); what the backend deletes is still open (A-079). | FR-020, R1. |

## 9. What the listing and the policy must say about age

Both listings and Abeer's privacy policy say the app is for people **16 and over** (FR-026, PF §6a).
The App Store shows 16+ through the override (section 3); Play shows the 16-17 and 18+ groups.

## 10. Things that must match across the four documents (FR-022)

Policy, deletion page, App Privacy label, Data safety. A change to one row of `privacy-facts.md`
means re-checking all four. Open items that can still change the answers: A-055 and A-057 (diagnostics
linked or not), OQ5 (search history), OQ6 (hang and ANR reports), A-150 (Firebase record),
A-151 (sharing), OQ1 and A-079 (what deletion removes).

## 11. Pending: what is still open, and on whom

| What | Why it matters here | Owner | Audit / request |
|---|---|---|---|
| Abeer's written answer: applications go only to the universities the student chose, and the policy names them — **Done 2026-12-28:** the policy says it; "not shared". | Decides Play's "shared" (section 2) and the policy text | Abeer | A-151, OQ7 |
| Privacy policy in English and Arabic at a public URL — **Done 2026-12-22 (accepted, A-111):** Abeer's site policy is used; it is Arabic only. Entered in Play 2026-12-29. | Both consoles ask for it; in-app links (T047) | Abeer | A-111, OR-02, A-065 |
| Deletion-request web page and URL; what deletion removes and keeps — **Page and URL done 2026-12-29 (A-112); what the backend deletes is still open (A-079).** | Play's deletion URL and the deletion page | Abeer, backend | OR-03, A-079 (OR-33) |
| Firebase sign-in record left after deletion — **Done 2026-12-20 (A-150); the deletion page says it (2026-12-29); the abandoned sign-in case added 2026-12-30 (goes live when `site/` reaches `main`).** | Deletion page and policy say when it may remain (decided 2026-12-20: the app deletes it after a Google or Apple confirmation) | Claude, Maro | A-150 |
| Sentry server rules (`$user.id`, `$device.id`, `$user.geo.*`), project settings, and the raw-event proof — **Rules set 2026-12-17, proven on Android 2026-12-20; the iOS proof is still open.** | Diagnostics "not linked" in both stores | Maro | A-055, A-057, A-058, T043 |
| Hang (iOS) and ANR (Android) reports on or off | Performance Data and Diagnostics rows | Maro | OQ6 |
| Does the backend keep search words or request logs | Search History rows | backend via Abeer | OQ5 (OR-33) |
| Encryption answer in writing, and the year-end report question | Export compliance record | Abeer | A-113, OR-04 |
| Rights to show universities' names, logos and photos | Content Rights (Apple), third-party content | Abeer | A-114, OR-05 |
| EU trader declaration (Apple, and Play's trader declaration if asked) — **Done:** Apple 2026-12-18 (A-115); Play's trader status "yes" 2026-12-29. | Offering the app in the EU | Abeer, Apple Account Holder | A-115, OR-09 |
| **Role-based review contact** (first name, last name, phone, email for `review_information/`) — **Done 2026-12-22 (A-117).** | The four files are **not created** until Abeer gives role details; if only a person's can be given they are written from secrets at run time | Abeer | **A-117, OR-07** (T045 part 2) |
| Role mailbox for IARC's correspondence email — **Done 2026-12-29 (A-160):** Abeer's public mailbox. | IARC asks for one | Abeer | A-117, OR-07, OR-08 |
| Demo accounts: mailboxes, backend flag and seeding; Maro enters the second account ("ApplyUni Review Two") by hand in Play's App access (Apple's notes use a self-made account instead) — **Done:** accounts 2026-12-22 (A-096, A-116; no backend flag, A-078); Play "Sign in details" 2026-12-29. | App access and review notes (section 7) | Abeer, backend, Maro | A-116, T046 |
| Play account type (personal or organization) — **Done 2026-12-29:** organization (A-108). | Developer details; a personal account adds a 14-day closed test | Abeer | OR-01 |
| Age 16+ override and the age statements — **Override confirmed 2026-12-17 and entered 2026-12-22 (A-159).** The 16+ statement is not in either store's listing text (checked 2026-12-29). | Confirm Maro wants the override (section 3) | Maro | audit item to be added |
| Category choices (passport under Photos or Videos / Other User Content; push token as Device ID) — **Done 2026-12-17 (A-163); re-check on the submission date still open.** | Unverified by Apple's text | Maro | PF open question 9 |
| Re-check of both stores' published rules on the submission date | FR-029 | Claude, Maro | A-102 |
| Enter every answer in both consoles — **Done:** Apple 2026-12-22, Play 2026-12-29 (A-093, A-094). | T049 | Maro | A-093 |

## 12. Entry record (filled in by T049)

| Answer set | Date entered | By whom | Re-check date | Note |
|---|---|---|---|---|
| App Privacy label | 2026-12-22 | Claude in Maro's Chrome; Maro clicked the type-list Publish | on the submission date | Section 1: 10 types (Name, Email Address, Phone Number, Photos or Videos, Customer Support, Other User Content, User ID, Device ID, Crash Data, Performance Data), each App Functionality, linked, not tracking; Contacts removed. Crash and Performance Data entered as **linked** because the iOS half of T043 is not proven (A-055, A-058); can move to not linked later. Search History not declared (OQ5 open). The label is app-level, so it shows on the live 1.0 page now. |
| Age rating and override | 2026-12-22 | Claude in Maro's Chrome, saved with Maro's OK | on the submission date | Section 3: every question None or No (Apple's new "Social Media Disabled for Users Under 13": No, the app has no social media); calculated 4+; Override to Higher Age Rating, Age 16+. App Information then shows 16+ (Brazil 15+; iOS before 26: 17+), marked Edited. |
| Export compliance and content rights |  |  |  |  |
| EU trader (Apple) |  |  |  |  |
| App Review information and demo account |  |  |  |  |
| Availability, price and category (Apple) |  |  |  |  |
| Data safety | 2026-12-29 | Claude in Maro's Chrome, saved with Maro's OK | on the submission date | Section 2: 11 data types collected, none shared, encrypted in transit; accounts by username and password and OAuth; the optional partial-deletion question unanswered. Search history not declared (OQ5 open). |
| Deletion URL | 2026-12-29 | Claude in Maro's Chrome, saved with Maro's OK | on the submission date | https://marioosama.github.io/ApplyUni/delete-account/ (A-112). |
| Target audience and content | 2026-12-29 | Claude in Maro's Chrome, saved with Maro's OK | on the submission date | Age groups 16-17 and 18 and over. |
| Content rating (IARC) | 2026-12-29 | Claude in Maro's Chrome, saved with Maro's OK | on the submission date | Category All Other App Types; email info@abeereducation.com; all No except Online content and news or educational product (section 5). ESRB Everyone, PEGI 3, USK all ages, ClassInd Livre, IARC 3+, Play 3+ (Russia, South Korea). Maro approved accepting the IARC terms. |
| Declarations (ads, advertising ID, government, financial, health) | 2026-12-29 | Claude in Maro's Chrome, saved with Maro's OK | on the submission date | Ads no; advertising ID no; government no; financial features none; health none. |
| App access (demo credentials) | 2026-12-29 | Claude in Maro's Chrome; Maro typed the two logins | on the submission date | "Sign in details": "Demo student account" and "Deletion test account", English instructions. |
| Availability, price and category (Play) | 2026-12-29 | Claude in Maro's Chrome, saved with Maro's OK | on the submission date | Store settings: category Education; contact email, phone and website (section 5). Free app. Countries and regions not recorded as set yet. |
| Privacy policy URL (Play) | 2026-12-29 | Claude in Maro's Chrome, saved with Maro's OK | on the submission date | https://abeereducation.com/privacy-policy (A-111). |
| Trader status (Play) | 2026-12-29 | Claude in Maro's Chrome, saved with Maro's OK | on the submission date | Yes (inherited), with the Terms of Service https://abeereducation.com/terms. |
