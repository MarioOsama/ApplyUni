# Strings for review: spec 009

Frames A.1/A.3/A.5/A.16–A.22, PR.1–PR.7, ST.1–ST.8, CT.1–CT.8 and AD.1–AD.9
(`docs/design/auth|profile|settings|contact|account-deletion/`) draw most of the 009 copy. It is copied
word for word, in both languages, from the PNGs and from the `.dc.html` sources. The five frames drawn
during this task by another agent (A.23, ST.9, ST.10, AD.5b, CT.9) were copied from their `.dc.html`
sources as they stood at the time: if they change, these rows must follow. The messages no frame shows
(refusals, errors, accessibility labels, limits, the Google variants of Apple-only texts) are written from
the spec in the frames' tone: those rows say **Claude** in the "From" column. The English is Claude's; the Arabic is proposed by Claude and must be checked by a native
reader.

Written by T005 on 2026-12-08. Added to `lib/l10n/app_en.arb` and `app_ar.arb`: **134 keys** (107 copied
from frames, 27 written by Claude), nothing uses them yet. EN and AR hold the same keys
(`test/l10n/arb_parity_test.dart` is green). Prefixes: `social…`, `completeAccount…`, `linkAccount…` /
`linkExisting…`, `profile…`, `settings…`, `connected…`, `reachUs…`, `contact…`, `deleteAccount…`, plus one
shared `actionCancel`.

How strings are built:

- `{provider}` / `{method}` is the brand name, **Google** or **Apple**, always in Latin letters in both
  languages (the app passes it in; no key holds a brand name alone). Buttons follow each provider's approved
  titles: "Continue with Google" / "المتابعة باستخدام Google", "Sign up with Apple" /
  "التسجيل باستخدام Apple".
- Country names are not strings: they come from the existing country-name asset in the active language.
- Names, emails, phone numbers and counts are placeholders; digits are Western (0-9) in both languages.
- The version value ("1.0.0 (12)"), the initials and the provider chips are built in code, not in the files.
- Frames PR.5 (loading) and PR.6 (error) are not used (FR-032: the data is on the phone), so they have no keys.
- Each 009 frame draws its own offline text ("You're offline. Connect to sign in."), so the keys below
  carry those; the shared `offlineBanner` ("You're offline") is not used by these screens.
- One key is the same in both languages on purpose (`profileDetailsPhoneUnknown` is "—"): it is in
  the allow-list in `test/l10n/arb_parity_test.dart`. (`contactCounter` was removed in T075, unused.)

## Provider buttons and sign-in messages (A.1, A.3, A.5, A.16, A.21, A.22 and the refusals)

| Key | English | Arabic (proposed) | Frame / FR | From |
|---|---|---|---|---|
| `socialContinueWith` | Continue with `{provider}` | المتابعة باستخدام `{provider}` | A.1, A.5, A.21, A.22, AD.5, AD.5b | frame |
| `socialSignUpWith` | Sign up with `{provider}` | التسجيل باستخدام `{provider}` | A.3 | frame |
| `socialSigningIn` | Signing in with `{provider}` | جارٍ الدخول باستخدام `{provider}` | A.16 (spinner; no visible text) | Claude |
| `socialFailed` | We couldn’t sign you in with `{provider}`. Try again, or sign in with your email. | تعذّر تسجيل دخولك باستخدام `{provider}`. حاول مرة أخرى، أو سجّل الدخول ببريدك الإلكتروني. | A.21, FR-008 | frame |
| `socialOffline` | You’re offline. Connect to sign in. | أنت غير متصل. اتصل بالإنترنت لتسجيل الدخول. | A.22, FR-009 | frame |
| `socialStudentsOnly` | Google and Apple sign-in is only for student accounts. Use your email and password instead. | تسجيل الدخول باستخدام Google أو Apple متاح لحسابات الطلاب فقط. استخدم بريدك الإلكتروني وكلمة المرور بدلاً من ذلك. | FR-008, US1 scenario 8 (PROVISIONAL: no staff account to capture it) | Claude |
| `socialOtherMethod` | This email already signs in with `{method}`. Continue with `{method}` instead. | يسجّل هذا البريد الدخول باستخدام `{method}` بالفعل. تابع باستخدام `{method}` بدلاً من ذلك. | Edge case: same email with Google and Apple; research R8 | Claude |
| `socialOtherMethodUnknown` | This email already has an account with another sign-in method. Continue with the method you used before. | لهذا البريد حساب بطريقة دخول أخرى. تابع بالطريقة التي استخدمتها سابقاً. | Edge case: same email with Google and Apple | Claude |
| `socialExpired` | That took too long. Continue with `{provider}` again. What you typed is kept. | استغرق ذلك وقتاً طويلاً. تابع باستخدام `{provider}` مرة أخرى. ما كتبته محفوظ. | Edge case: waiting too long; FR-026 | Claude |
| `socialLinkedElsewhereApple` | This Apple Account is already used by another ApplyUni account, so it can’t be connected here. | حساب Apple هذا مستخدم في حساب ApplyUni آخر، لذا لا يمكن ربطه هنا. | ST.7, FR-023 | frame |
| `socialLinkedElsewhereGoogle` | This Google account is already used by another ApplyUni account, so it can’t be connected here. | حساب Google هذا مستخدم في حساب ApplyUni آخر، لذا لا يمكن ربطه هنا. | ST.7 (Google variant), FR-023 | Claude |
| `signInNewHere` | New to ApplyUni? | جديد على ApplyUni؟ | A.5 (the re-drawn frame replaces the outline "Create an account" button with this line and the link; added by T031, 2026-12-09) | frame |

## Complete your account (A.17, A.18) and Link it instead

| Key | English | Arabic (proposed) | Frame / FR | From |
|---|---|---|---|---|
| `completeAccountSignedInWith` | Signed in with `{provider}` | تم الدخول باستخدام `{provider}` | A.17, A.18 | frame |
| `completeAccountTitle` | Complete your account | أكمل حسابك | A.17, A.18 | frame |
| `completeAccountBody` | One more step. Your counsellor uses your phone number to follow up on your applications. | خطوة أخيرة. يستخدم مستشارك رقم هاتفك لمتابعة طلباتك. | A.17, A.18 | frame |
| `completeAccountEmailNote` | From your `{provider}` account. You can’t change it here. | من حساب `{provider}`. لا يمكنك تغييره هنا. | A.17 | frame |
| `completeAccountRelayNote` | Apple’s private relay address. Emails we send reach your Apple Account inbox. | عنوان الترحيل الخاص من Apple. تصل رسائلنا إلى بريد حساب Apple. | A.18 | frame |
| `completeAccountContinue` | Continue | متابعة | A.17, A.18 | frame |
| `completeAccountConsent` | By continuing you agree to our `{terms}` and `{privacy}`. | بالمتابعة، فإنك توافق على `{terms}` و`{privacy}`. | A.17, FR-014 | frame |
| `completeAccountNotYou` | Not you? | لست أنت؟ | A.17 | frame |
| `completeAccountUseAnother` | Use another account | استخدم حساباً آخر | A.17, FR-015 | frame |
| `completeAccountPhoneTaken` | This number is already used by an ApplyUni account. Is it yours? | هذا الرقم مستخدم في حساب ApplyUni. هل هو حسابك؟ | FR-013, US2 scenario 4 | Claude |
| `completeAccountLinkInstead` | Link it instead | اربطه بدلاً من ذلك | FR-013, FR-022 | Claude |
| `completeAccountHaveAccount` | Already have an ApplyUni account? | لديك حساب ApplyUni بالفعل؟ | FR-022 | Claude |

## Link account (A.19, A.20) and Link your existing account (A.23)

| Key | English | Arabic (proposed) | Frame / FR | From |
|---|---|---|---|---|
| `linkAccountTitle` | You already have an account | لديك حساب بالفعل | A.19, A.20 | frame |
| `linkAccountBody` | An ApplyUni account already uses this email. Enter its password once to link `{provider}` to it. After that, Continue with `{provider}` signs you straight in. | يوجد حساب ApplyUni بهذا البريد. أدخل كلمة مروره مرة واحدة لربط `{provider}` به. بعدها ستدخل مباشرةً عبر المتابعة باستخدام `{provider}`. | A.19, A.20 | frame |
| `linkAccountLogosLabel` | `{provider}` and ApplyUni | `{provider}` وApplyUni | A.19 (logos; no visible text) | Claude |
| `linkAccountWrongPassword` | That password isn’t right. Try again or reset it. | كلمة المرور غير صحيحة. حاول مجدداً أو أعد تعيينها. | A.20, FR-020 | frame |
| `linkAccountButton` | Link and sign in | ربط وتسجيل الدخول | A.19, A.23 | frame |
| `linkAccountGeneralError` | We couldn’t link your account. Please try again. | تعذّر ربط حسابك. يُرجى المحاولة مرة أخرى. | A.19, A.23 | Claude |
| `linkExistingTitle` | Link your existing account | ربط حسابك الحالي | A.23 | frame |
| `linkExistingBody` | Enter the email and password of the ApplyUni account you already have. We’ll link this `{provider}` sign-in to it, so either one opens the same account. | أدخل البريد الإلكتروني وكلمة المرور لحساب ApplyUni الذي لديك بالفعل. سنربط به تسجيل الدخول عبر `{provider}`، فيفتح أيٌّ منهما الحساب نفسه. | A.23 | frame |

## Profile tab and Profile details (PR.1 to PR.7)

| Key | English | Arabic (proposed) | Frame / FR | From |
|---|---|---|---|---|
| `profileCardLabel` | `{name}`, `{email}`. Opens your profile details. | `{name}`، `{email}`. يفتح بيانات حسابك. | PR.1 (card; no visible text) | Claude |
| `profileAvatarLabel` | Profile picture of `{name}` | صورة الملف الشخصي لـ `{name}` | PR.1 (initials picture; no visible text; added in Phase 2, T020) | Claude |
| `profileOfflineBanner` | You’re offline. Showing your saved details. | أنت غير متصل. نعرض بياناتك المحفوظة. | PR.7, FR-039 | frame |
| `profileDetailsTitle` | Profile details | بيانات الحساب | PR.3, PR.4 | frame |
| `profileDetailsName` | Name | الاسم | PR.3 | frame |
| `profileDetailsMethods` | Sign-in methods | طرق تسجيل الدخول | PR.3, FR-035 | frame |
| `profileDetailsChangeNote` | To change your name, email or phone, contact us and we’ll update them for you. | لتغيير اسمك أو بريدك أو هاتفك، تواصل معنا وسنحدّثها لك. | PR.3 | frame |
| `profileDetailsContactButton` | Contact us | تواصل معنا | PR.3 | frame |
| `profileDetailsPhoneUnknown` | — | — | FR-032, US5 scenario 4 | Claude |

## Settings sections and rows (PR.1, ST.1, ST.2, ST.3)

| Key | English | Arabic (proposed) | Frame / FR | From |
|---|---|---|---|---|
| `settingsSectionAccount` | Account | الحساب | PR.1, ST.1 | frame |
| `settingsSectionPreferences` | Preferences | التفضيلات | PR.1, ST.2 | frame |
| `settingsSectionReachUs` | Reach us | تواصل معنا | PR.1, ST.2 | frame |
| `settingsSectionLegal` | Legal | الشروط والسياسات | PR.1, ST.2 | frame |
| `settingsSectionAbout` | About | حول التطبيق | PR.1, ST.2 | frame |
| `settingsContactSubtitle` | Leave a message and we’ll call you back | اترك رسالة وسنتصل بك | PR.1, ST.2 | frame |
| `settingsPrivacyPolicy` | Privacy policy | سياسة الخصوصية | PR.1, ST.2 | frame |
| `settingsTermsOfUse` | Terms of use | شروط الاستخدام | PR.1, ST.2 | frame |
| `settingsRateApp` | Rate ApplyUni | قيّم ApplyUni | PR.1, FR-049 | frame |
| `settingsVersion` | Version | الإصدار | PR.1, FR-048 | frame |
| `settingsNotificationsOn` | On | مفعّلة | PR.1 | frame |
| `settingsNotificationsOff` | Off | متوقفة | ST.1 | frame |
| `settingsNotificationsOffHint` | Turn them on in your phone’s Settings | فعّلها من إعدادات هاتفك | ST.1, FR-046 | frame |
| `settingsLanguageSheetNote` | The app switches to the new language at once. Programme and university names stay as the universities write them. | يتحوّل التطبيق إلى اللغة الجديدة فوراً. تبقى أسماء البرامج والجامعات كما تكتبها الجامعات. | ST.3, and the guest Profile's language sheet (see Unsure 2) | frame |
| `languageArabicEnglishName` | Arabic | Arabic (the same, on purpose) | ST.3, second line of the Arabic card | frame |
| `settingsExternalLinkLabel` | Opens outside the app | يفتح خارج التطبيق | PR.1 (external-link icon: WhatsApp, Call us, Email us, Rate, Notifications) | Claude |
| `settingsInAppBrowserLinkLabel` | Opens in a browser | يفتح في المتصفح | PR.1 (the same icon on Privacy policy and Terms of use, which open in the in-app browser); added 2026-12-12 | Claude |

## Connected accounts (ST.4 to ST.8)

| Key | English | Arabic (proposed) | Frame / FR | From |
|---|---|---|---|---|
| `connectedTitle` | Connected accounts | الحسابات المرتبطة | PR.1, ST.4 | frame |
| `connectedIntro` | Sign in to ApplyUni with any of these. Each one opens the same account. | سجّل الدخول إلى ApplyUni بأيٍّ منها. كلها تفتح الحساب نفسه. | ST.4 | frame |
| `connectedEmailPassword` | Email and password | البريد وكلمة المرور | ST.4 | frame |
| `connectedStatus` | Connected | مرتبط | ST.4, ST.6 | frame |
| `connectedConnect` | Connect | ربط | ST.4, ST.5 | frame |
| `connectedHintApple` | Sign in with your Apple Account | سجّل الدخول بحساب Apple | ST.4 | frame |
| `connectedHintGoogle` | Sign in with your Google account | سجّل الدخول بحساب Google | ST.4 (Google variant) | Claude |
| `connectedRemoveNote` | Connected sign-in methods can’t be removed in the app. Contact us if you need one removed. | لا يمكن إزالة طريقة دخول مرتبطة من التطبيق. تواصل معنا إذا أردت إزالتها. | ST.4 | frame |
| `connectedProviderOnlyNote` | Connecting another sign-in method needs an ApplyUni password, and this account doesn’t have one. Contact us if you need help. | يحتاج ربط طريقة دخول أخرى إلى كلمة مرور ApplyUni، وهذا الحساب لا يملك واحدة. تواصل معنا إذا احتجت إلى مساعدة. | FR-042, US9 scenario 7 | Claude |
| `connectedSheetTitle` | Connect `{provider}` | ربط `{provider}` | ST.5 | frame |
| `connectedSheetBodyApple` | Enter your ApplyUni password once to connect this Apple Account. You won’t be asked again. | أدخل كلمة مرور ApplyUni مرة واحدة لربط حساب Apple هذا. لن نطلبها مرة أخرى. | ST.5 | frame |
| `connectedSheetBodyGoogle` | Enter your ApplyUni password once to connect this Google account. You won’t be asked again. | أدخل كلمة مرور ApplyUni مرة واحدة لربط حساب Google هذا. لن نطلبها مرة أخرى. | ST.5 (Google variant) | Claude |
| `connectedWrongPassword` | That password isn’t right. Try again. | كلمة المرور غير صحيحة. حاول مجدداً. | FR-041 (no frame) | Claude |
| `connectedDone` | `{provider}` is now connected to your account. | تم ربط `{provider}` بحسابك. | ST.6 | frame |
| `connectedOffline` | You’re offline. Connect to link an account. | أنت غير متصل. اتصل بالإنترنت لربط حساب. | ST.8, FR-044 | frame |
| `connectedFailed` | We couldn’t connect `{provider}`. Please try again. | تعذّر ربط `{provider}`. يُرجى المحاولة مرة أخرى. | FR-041 (no frame) | Claude |

## Reach us: WhatsApp, Call us, Email us (rows, ST.9, ST.10, CT.8)

| Key | English | Arabic (proposed) | Frame / FR | From |
|---|---|---|---|---|
| `reachUsWhatsApp` | WhatsApp | واتساب | PR.1, CT.1 | frame |
| `reachUsCallUs` | Call us | اتصل بنا | PR.1, ST.10 | frame |
| `reachUsEmailUs` | Email us | راسلنا بالبريد | PR.1 | frame |
| `reachUsWhatsAppSheetTitle` | WhatsApp us | راسلنا على واتساب | ST.9 | frame |
| `reachUsWhatsAppSheetBody` | Pick a number to open a WhatsApp chat. | اختر رقماً لفتح محادثة واتساب. | ST.9 | frame |
| `reachUsCallSheetBody` | Pick a number to open your dialler. | اختر رقماً لفتح تطبيق الاتصال. | ST.10 | frame |
| `reachUsMainOffice` | Main office | المكتب الرئيسي | ST.10, FR-054 | frame |
| `reachUsEntryLabel` | `{country}`, `{number}` | `{country}`، `{number}` | ST.9, ST.10 | Claude |
| `reachUsCouldNotOpenWhatsApp` | Couldn’t open WhatsApp. Is it installed? | تعذّر فتح واتساب. هل هو مثبّت؟ | CT.8, FR-056 | frame |
| `reachUsCouldNotOpenPhone` | Couldn’t open the phone app on this device. | تعذّر فتح تطبيق الهاتف على هذا الجهاز. | CT.8, FR-056 | Claude |
| `reachUsCouldNotOpenMail` | Couldn’t open a mail app. Is one set up on this device? | تعذّر فتح تطبيق البريد. هل يوجد تطبيق بريد مُعدّ على هذا الجهاز؟ | CT.8, FR-056 | Claude |
| `reachUsStoreCouldNotOpen` | Couldn’t open the store page. Try again. | تعذّر فتح صفحة المتجر. حاول مجدداً. | FR-049 | Claude |

## Contact us (CT.1 to CT.9)

| Key | English | Arabic (proposed) | Frame / FR | From |
|---|---|---|---|---|
| `contactTitle` | Contact us | تواصل معنا | CT.1, PR.1 | frame |
| `contactIntro` | Leave a message and a counsellor will call you back, usually within one working day. | اترك رسالة وسيتصل بك مستشار، عادةً خلال يوم عمل. | CT.1 | frame |
| `contactPrefilledNote` | We filled in your name and phone from your profile. | أضفنا اسمك وهاتفك من حسابك. | CT.1 | frame |
| `contactNameLabel` | Your name | اسمك | CT.1 | frame |
| `contactMessageLabel` | Message | رسالتك | CT.1 | frame |
| `contactMessageHint` | How can we help? | كيف يمكننا مساعدتك؟ | CT.2 | frame |
| `contactSend` | Send message | إرسال الرسالة | CT.1 | frame |
| `contactErrorPhoneInvalid` | Enter a valid phone number | أدخل رقم هاتف صحيحاً | CT.3 | frame |
| `contactErrorMessageEmpty` | Write a message | اكتب رسالتك | CT.3 | frame |
| `contactErrorNameTooLong` | Use at most 100 characters. | استخدم 100 حرف على الأكثر. | Research R11 (no frame) | Claude |
| `contactErrorMessageTooLong` | Use at most 500 characters. | استخدم 500 حرف على الأكثر. | Research R11 (no frame) | Claude |
| `contactFailed` | We couldn’t send your message. Your text is still here. Try again. | تعذّر إرسال رسالتك. نصّك ما زال هنا. حاول مرة أخرى. | CT.6 | frame |
| `contactOffline` | You’re offline. Your message is kept; send it when you’re back online. | أنت غير متصل. رسالتك محفوظة؛ أرسلها عند عودة الاتصال. | CT.7 | frame |
| `contactReachDirectly` | Or reach us directly | أو تواصل معنا مباشرة | CT.1 | frame |
| `contactDirectCall` | Call | اتصال | CT.1 | frame |
| `contactDirectEmail` | Email | بريد | CT.1 | frame |
| `contactSentTitle` | Message sent | تم إرسال رسالتك | CT.5 | frame |
| `contactSentBody` | Thanks, `{name}`. A counsellor will call you on `{phone}`, usually within one working day. | شكراً يا `{name}`. سيتصل بك مستشار على `{phone}`، عادةً خلال يوم عمل. | CT.5 | frame |
| `contactDone` | Done | تم | CT.5 | frame |
| `contactNeedsAccountBanner` | For now, a message can only be sent from an account. Your text is kept here. | حالياً، لا يمكن إرسال رسالة إلا من حساب. نصّك محفوظ. | CT.9, FR-052a | frame |
| `contactNeedsAccountTitle` | Sign in to send your message | سجّل الدخول لإرسال رسالتك | CT.9, FR-052a | frame |

## Delete account (AD.1 to AD.9)

| Key | English | Arabic (proposed) | Frame / FR | From |
|---|---|---|---|---|
| `deleteAccountTitle` | Delete account | حذف الحساب | AD.1 to AD.9, PR.1 | frame |
| `deleteAccountHeading` | Delete your account? | حذف حسابك؟ | AD.1 | frame |
| `deleteAccountIntro` | This permanently deletes your ApplyUni account. You can’t undo it. | سيُحذف حساب ApplyUni نهائياً. لا يمكن التراجع عن ذلك. | AD.1 | frame |
| `deleteAccountListTitle` | What gets deleted | ما الذي سيُحذف | AD.1 | frame |
| `deleteAccountItemProfile` | Your profile and contact details | حسابك وبيانات التواصل | AD.1 | frame |
| `deleteAccountItemApplications` | Your applications and their history | طلباتك وسجلّها | AD.1 | frame |
| `deleteAccountItemSaved` | Saved programmes | البرامج المحفوظة | AD.1 | frame |
| `deleteAccountItemDocuments` | Uploaded documents | المستندات المرفوعة | AD.1 | frame |
| `deleteAccountItemNotifications` | Notifications | الإشعارات | AD.1 | frame |
| `deleteAccountSentNote` | Applications already sent to universities can’t be withdrawn by deleting your account. Contact us first if you want to cancel one. | لا يؤدي حذف الحساب إلى سحب الطلبات المرسلة إلى الجامعات. تواصل معنا أولاً إذا أردت إلغاء طلب. | AD.1, FR-025 | frame |
| `deleteAccountContinue` | Continue | متابعة | AD.1 | frame |
| `deleteAccountKeep` | Keep my account | الاحتفاظ بحسابي | AD.1 | frame |
| `deleteAccountSheetTitle` | Delete your account permanently? | حذف حسابك نهائياً؟ | AD.2 | frame |
| `deleteAccountSheetBody` | Next, confirm it’s you. Once deleted, your account, applications and documents are gone for good. | بعد ذلك أكّد هويتك. بمجرد الحذف تختفي بيانات حسابك وطلباتك ومستنداتك نهائياً. | AD.2 | frame |
| `deleteAccountSheetConfirm` | Yes, delete my account | نعم، احذف حسابي | AD.2 | frame |
| `deleteAccountConfirmTitle` | Confirm it’s you | أكّد هويتك | AD.3 to AD.7 | frame |
| `deleteAccountPasswordBody` | Enter your password to delete your account. | أدخل كلمة المرور لحذف حسابك. | AD.3 | frame |
| `deleteAccountWrongPassword` | That password isn’t right. Try again. | كلمة المرور غير صحيحة. حاول مجدداً. | AD.4 | frame |
| `deleteAccountButton` | Delete my account | احذف حسابي | AD.3 | frame |
| `deleteAccountDeleting` | Deleting… | جارٍ الحذف… | AD.6 | frame |
| `deleteAccountProviderBody` | You signed up with `{provider}`. Sign in with `{provider}` again to delete your account. | أنشأت حسابك باستخدام `{provider}`. سجّل الدخول باستخدام `{provider}` مجدداً لحذف حسابك. | AD.5 | frame |
| `deleteAccountAppleStepTitle` | One more step | خطوة أخيرة | AD.5b | frame |
| `deleteAccountAppleStepBody` | Your password is right. This account is also linked to Apple, so continue with Apple once more and we’ll withdraw Apple’s access from ApplyUni. Then your account is deleted. | كلمة المرور صحيحة. ولأن هذا الحساب مرتبط أيضاً بحساب Apple، تابع باستخدام Apple مرة أخرى لنسحب إذن Apple من ApplyUni. بعدها يُحذف حسابك. | AD.5b, FR-030 | frame |
| `deleteAccountAppleStepNote` | Nothing has been deleted yet. If you cancel, your account stays as it is. | لم يُحذف شيء بعد. إذا ألغيت، يبقى حسابك كما هو. | AD.5b | frame |
| `deleteAccountWrongProvider` | That isn’t the `{provider}` account you use here. Nothing was deleted. Sign in with the right one. | هذا ليس حساب `{provider}` الذي تستخدمه هنا. لم يُحذف شيء. سجّل الدخول بالحساب الصحيح. | FR-027, US4 scenario 5a | Claude |
| `deleteAccountFailed` | We couldn’t delete your account. Nothing has changed. Try again. | تعذّر حذف حسابك. لم يتغيّر شيء. حاول مرة أخرى. | AD.7, FR-029 | frame |
| `deleteAccountOffline` | You’re offline. Connect to delete your account. | أنت غير متصل. اتصل بالإنترنت لحذف حسابك. | AD.9, FR-031 | frame |
| `deleteAccountDone` | Your account has been deleted. | تم حذف حسابك. | AD.8 | frame |

## Shared by these screens

| Key | English | Arabic (proposed) | Frame / FR | From |
|---|---|---|---|---|
| `actionCancel` | Cancel | إلغاء | A.19, ST.5, AD.2, AD.3, AD.5 | frame |

## Reused existing keys (no new string)

| Key | EN / AR | Used for |
|---|---|---|
| `tabProfile` | Profile / حسابي | PR.1 and ST.2 title |
| `guestPromptTitle`, `guestProfileCardTitle`, `guestProfileCardBody`, `guestPromptSignIn`, `accountPromptCreateAccount` | You're browsing as a guest; Sign in or create an account; Apply, keep a shortlist…; Sign in; Create an account | ST.2 guest card and its two buttons; CT.9's Sign in / Create account |
| `documentsTitle` | My documents / مستنداتي | the My documents row |
| `profileChangePassword`, `profileSignOut` | Change password / تغيير كلمة المرور; Sign out / تسجيل الخروج | the Change password and Sign out rows (`profileComingSoon` and `profileSignedInAs` were removed in T075, unused) |
| `signOutSheetTitle`, `signOutSheetBody`, `signOutConfirm`, `signOutCancel` | spec 003's sign-out sheet; the body now reads "You can sign in again any time. Your applications stay safe in your account." / «يمكنك تسجيل الدخول مجدداً في أي وقت. تبقى طلباتك محفوظة في حسابك.» (changed 2026-12-12) | A.12 (Unsure 5, closed) |
| `languageRowLabel`, `languageEnglish`, `languageArabic` | Language / اللغة; English; العربية | the Language row and ST.3's two options |
| `notificationsLabel` | Notifications / الإشعارات | the Notifications row |
| `authEmailLabel`, `authEmailHint`, `authPasswordLabel`, `authShowPassword`, `authHidePassword`, `signInForgotPassword`, `authOrDivider`, `authContinueAsGuest` | Email, Password, Show/Hide password, Forgot password?, or, Continue as guest | A.17–A.23, AD.3; `authPasswordLabel` also names the Password chip |
| `signUpFirstNameLabel`, `signUpLastNameLabel`, `signUpPhoneLabel`, `signUpPhoneHint` | First name, Last name, Phone, 10 1234 5678 | A.17/A.18 and the contact form's phone field and Profile details' Phone row |
| `errorNameEmpty`, `errorNameTooLong`, `errorPhoneEmpty`, `errorPhoneInvalid`, `errorEmailEmpty`, `errorEmailInvalid` | spec 003's field messages | A.17/A.18 and the contact form's name (FR-011) |
| `signUpConsentTerms`, `signUpConsentPrivacy` | Terms; Privacy Policy | the two links inside `completeAccountConsent` |
| `signUpGeneralError` | We couldn't create your account. Please try again. | A.17's general failure |
| `signInInvalidCredentials` | The email or password is incorrect. | A.23's wrong credentials (FR-022) |
| `signInWaitCountdown` | Try again in {seconds} s / حاول مجددًا بعد {seconds} ث | the 30-second wait on A.19, A.23, ST.5 and AD.3 (FR-020, FR-027, FR-041) |
| `applyFullName` | Full name / الاسم الكامل | the contact form's name placeholder |
| `accountCreatedTitle` and the rest of A.4's keys | You're in, {firstName} | A.4 after a provider sign-up (FR-012) |
| `linkOpenFailed` | We couldn't open the page. Please try again. | Privacy policy / Terms of use failing to open (FR-047) |
| `errorUnauthorized`, `errorNetwork`, `errorTimeout`, `errorServer`, `errorUnknown`, `errorRequestRejected` | the app's failure messages | `Failure` mapping where no screen-specific text exists (FR-061, FR-063) |
| `catalogueTryAgain`, `catalogueErrorTitle` | Try again; Something went wrong | retry buttons and titles of any error state |
| `applicationsNotFoundTitle` | We can't find this application | FR-059's "not found" state (spec 007) |

No generic Cancel existed (each screen has its own copy, e.g. `signOutCancel`, `savedCancel`), so
`actionCancel` was added for these screens.

## Unsure (Maro, please decide)

Maro answered all eleven on 2026-12-12 (decisions P15-15). The Arabic is still to be checked by a
native reader before release.

1. **Frame text vs spec 003's field messages.** FR-011 says Complete your account uses 003's messages, so
   A.17/A.18 reuse `errorNameEmpty` ("Enter a name.") and `errorPhoneInvalid` ("Enter a valid number for this
   country code."), not A.18's "Enter your first name". The contact form follows its frame instead:
   `contactErrorPhoneInvalid` is CT.3's "Enter a valid phone number". Say if you want one wording everywhere.
   **Answer (2026-12-12): keep as is.**
2. **ST.3's note.** The frame says "The app restarts its screens in the new language. Programme and
   university names stay as the universities write them." I added it as `settingsLanguageSheetNote`.
   The existing `languageSheetBody` (G.8, used by the guest sheet) says "…stay in English until the catalogue
   has Arabic". Research R15 shares one sheet, so one of the two must go. "Restarts" is also not exactly
   true (the switch is immediate); "switches" would be more accurate.
   **Answer (2026-12-12): "switches".** The first sentence is now "The app switches to the new language at
   once." / «يتحوّل التطبيق إلى اللغة الجديدة فوراً.» G.8's note is no longer shown (P8-3).
3. **Arabic names for the same thing.** The frames use "راسلنا" for the Contact us row and screen title, but
   "تواصل معنا" for the Reach us section and the Profile details button. Kept as drawn (`contactTitle` vs
   `profileDetailsContactButton`); both say "Contact us" in English.
   **Answer (2026-12-12): "تواصل معنا" everywhere "Contact us" is meant.** `contactTitle` changed from
   «راسلنا». «راسلنا بالبريد» (Email us) and «راسلنا على واتساب» (WhatsApp us) stay: they mean "write to us".
4. **`reachUsCouldNotOpen`.** CT.8 draws "Couldn't open WhatsApp. Is it installed?". For the other targets the
   app name is "the phone app" and "your mail app", which reads a little oddly with "Is it installed?". The
   alternative is one full sentence per target.
   **Answer (2026-12-12): one sentence per target.** New keys `reachUsCouldNotOpenWhatsApp`,
   `reachUsCouldNotOpenPhone` and `reachUsCouldNotOpenMail`; `reachUsCouldNotOpen`, `reachUsAppPhone` and
   `reachUsAppMail` are removed.
5. **`signOutSheetBody` (spec 003).** It says "You'll need your email and password to sign in again", which is
   wrong for an account created with Google or Apple. Not changed (existing key). Suggested: "You can sign in
   again any time. Your applications stay safe in your account."
   **Answer (2026-12-12): neutral sign-out text**, as suggested (see the table above).
6. **`socialStudentsOnly`** has no frame and cannot be captured (no staff account). Wording is mine.
   **Answer (2026-12-12): approved as written.**
7. **`deleteAccountDone`** is the frame's "Your account has been deleted." (the brief said "was deleted").
   **Answer (2026-12-12): approved (the frame's wording).**
8. **Provider naming.** Texts say "Apple ID" for Apple (ST.5, ST.7) and "Google account" for Google, as the
   frames do. If Apple's current naming guidance prefers "Apple Account", change the Apple keys (`socialLinkedElsewhereApple`, `connectedHintApple`, `connectedSheetBodyApple`, `completeAccountRelayNote`).
   **Answer (2026-12-12): "Apple Account"** in English (the four keys above) and «حساب Apple» in Arabic.
9. **`connectedProviderOnlyNote`** gives the reason and no next step (spec: no "Forgot password" detour).
   Add "Contact us if you need help" if you want a way out.
   **Answer (2026-12-12): added** ("Contact us if you need help." / «تواصل معنا إذا احتجت إلى مساعدة.»).
10. **AD.5b says "withdraw Apple's access from ApplyUni"** (the frame's wording). Check it matches what the
    backend and Apple's revocation really do (spec Dependencies).
    **Answer (2026-12-12): approved as drawn.**
11. **A.23's frame names the provider in the body** ("this Google sign-in"); I made it `{provider}` so the same key
    serves Apple. The A.19 body (`linkAccountBody`) does the same.
    **Answer (2026-12-12): approved.**

## Changed on 2026-12-12

From Maro's answers above (decisions P15-15). The Arabic below is still to be checked by a native reader
before release.

- **Text changed:** `signOutSheetBody`, `settingsLanguageSheetNote`, `socialLinkedElsewhereApple`,
  `connectedHintApple`, `connectedSheetBodyApple`, `completeAccountRelayNote` (Apple Account / حساب Apple),
  `connectedProviderOnlyNote` (sentence added), `contactTitle` (Arabic only: تواصل معنا).
- **Added:** `reachUsCouldNotOpenWhatsApp`, `reachUsCouldNotOpenPhone`, `reachUsCouldNotOpenMail`,
  `settingsInAppBrowserLinkLabel` ("Opens in a browser" / «يفتح في المتصفح»: the screen-reader label of the
  external-link icon on the Privacy policy and Terms of use rows only; the other leaving rows keep
  `settingsExternalLinkLabel`).
- **Removed:** `reachUsCouldNotOpen`, `reachUsAppPhone`, `reachUsAppMail`.

## Removed in Phase 15 (T075, 2026-12-10)

No screen used them: `profileComingSoon`, `profileSignedInAs`, `settingsTitle` (kept in P9-6, now removed), `contactCounter` and `contactSending`. No new strings were added in this phase.
