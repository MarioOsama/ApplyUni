# Spec 003: strings for review

Maro reviews these in T077; the PR links this list (T078). Written by Claude Code on
2026-10-26 for T005.

## Strings with no design copy

The exports have no text for these keys (errors, semantics, states the designs don't show),
so they were written in the exports' tone. Numbers use Western digits in both languages
(002 decision).

| Key | EN | AR |
|---|---|---|
| `authShowPassword` | Show password | إظهار كلمة المرور |
| `authHidePassword` | Hide password | إخفاء كلمة المرور |
| `errorNameEmpty` | Enter a name. | أدخل الاسم. |
| `errorNameTooLong` | Use at most 50 characters. | استخدم 50 حرفًا على الأكثر. |
| `errorEmailEmpty` | Enter your email. | أدخل بريدك الإلكتروني. |
| `errorEmailInvalid` | Enter a valid email address. | أدخل بريدًا إلكترونيًا صحيحًا. |
| `errorEmailTooLong` | Use at most 254 characters. | استخدم 254 حرفًا على الأكثر. |
| `errorPhoneEmpty` | Enter your phone number. | أدخل رقم هاتفك. |
| `errorPhoneInvalid` | Enter a valid number for this country code. | أدخل رقمًا صحيحًا لرمز الدولة المحدّد. |
| `errorPhoneTooLong` | Use at most 15 digits, including the country code. | استخدم 15 رقمًا على الأكثر، مع رمز الدولة. |
| `errorPasswordEmpty` | Enter your password. | أدخل كلمة المرور. |
| `errorPasswordTooShort` | Use at least 6 characters. | استخدم 6 أحرف على الأقل. |
| `errorPasswordTooLong` | Use at most 100 characters. | استخدم 100 حرف على الأكثر. |
| `errorPasswordWeak` | Add what’s missing from the list below. | أضف ما ينقص من القائمة أدناه. |
| `passwordRuleLength` | At least 6 characters | 6 أحرف على الأقل |
| `passwordRuleUpperCase` | A capital letter (A–Z) | حرف إنجليزي كبير (A–Z) |
| `passwordRuleLowerCase` | A small letter (a–z) | حرف إنجليزي صغير (a–z) |
| `passwordRuleDigit` | A number (0–9) | رقم (0–9) |
| `passwordRuleSymbol` | A symbol, such as _ or ! | رمز، مثل _ أو ! |
| `checklistItemMet` | done | مكتمل |
| `checklistItemNotMet` | not yet | غير مكتمل |
| `errorFieldRejected` | Check this and try again. | تحقّق من هذه المعلومة وحاول مرة أخرى. |
| `signInInvalidCredentials` | The email or password is incorrect. | البريد الإلكتروني أو كلمة المرور غير صحيحة. |
| `signInTooManyAttempts` | Too many attempts. Please try again later. | محاولات كثيرة جدًا. يُرجى المحاولة لاحقًا. |
| `signInWaitCountdown` | Try again in {seconds} s | حاول مجددًا بعد {seconds} ث |
| `signInAccountCreatedBanner` | Your account was created. Sign in to continue. | تم إنشاء حسابك. سجّل الدخول للمتابعة. |
| `signUpPhoneHint` | 10 1234 5678 | 10 1234 5678 |
| `signUpEmailTaken` | This email already has an account. | يوجد حساب بهذا البريد الإلكتروني بالفعل. |
| `signUpEmailTakenAction` | Sign in instead | سجّل الدخول بدلاً من ذلك |
| `signUpGeneralError` | We couldn’t create your account. Please try again. | تعذّر إنشاء حسابك. يُرجى المحاولة مرة أخرى. |
| `linkOpenFailed` | We couldn’t open the page. Please try again. | تعذّر فتح الصفحة. يُرجى المحاولة مرة أخرى. |
| `countrySheetNoResultsTitle` | No matches | لا نتائج |
| `countrySheetNoResults` | No countries match your search. | لا توجد دول مطابقة لبحثك. |
| `guestPromptTitle` | You’re browsing as a guest | أنت تتصفّح كضيف |
| `guestPromptSavedBody` | Sign in or create an account to save universities and programmes. | سجّل الدخول أو أنشئ حسابًا لحفظ الجامعات والبرامج. |
| `guestPromptApplicationsBody` | Sign in or create an account to apply and follow your applications. | سجّل الدخول أو أنشئ حسابًا لتقديم طلباتك ومتابعتها. |
| `guestPromptProfileBody` | Sign in or create an account to see your profile. | سجّل الدخول أو أنشئ حسابًا لعرض ملفك الشخصي. |
| `guestPromptSignIn` | Sign in | تسجيل الدخول |
| `guestPromptCreateAccount` | Create account | إنشاء حساب |
| `forgotPasswordPlaceholderBody` | Resetting your password from the app is coming soon. | إعادة تعيين كلمة المرور من التطبيق قادمة قريبًا. |

## Design copy to look at

These come from the exports as they are, but may need a decision:

- `welcomeTitle`, `welcomeBody`, `welcomeLocation` (A.1): "2,565 programmes in Malaysia",
  "28 universities" and "Kuala Lumpur · Malaysia" are fixed text. They go stale when the
  catalogue changes, and they are wrong for students not aiming at Malaysia.
- `accountCreatedSaveBody` (A.4): "Synced across your devices" is only true if spec 005 stores
  the Saved list on the server, which is still `[NEEDS CLARIFICATION]` (the API has no
  favourites endpoint).
- `howItWorksFootnote` (A.2): the Arabic says «طلباتي», but the Applications tab is labelled
  «الطلبات» (`tabApplications`).
- Arabic digits: the AR exports use Eastern Arabic digits (٢ / ٣, ٦ أحرف, ٢٬٥٦٥). The app
  shows Western digits in both languages (002 decision), so the AR strings use 0-9.
- Country names come from CLDR 48 as they are (`assets/data/countries.json`): for example
  PS is "Palestinian Territories" / «الأراضي الفلسطينية» (CLDR's short form is "Palestine").

## Keys from the T005 list that were reused or changed

- `welcomeStepOf` → 002's `stepOfTotal` ("{step} of {total}"), the same text, already read
  by `AppProgressSegments`.
- `signUpCountryCodeLabel` → 002's `selectCountryCodeLabel`, already read by `AppPhoneField`.
- `countrySheetClose` → 002's `actionClose`.
- `errorServerGeneric` → not added; 001's `errorServer`, `errorNetwork`, `errorTimeout` and
  `errorUnknown` cover it.
- `signInExpiredBanner` → `signInExpiredBannerTitle` + `signInExpiredBannerBody`: A.10 has a
  bold lead-in and a second sentence, which is `AppBanner.tint(title:, body:)`.
- `signInNoAccount` → not added: A.5 has no such line. It has an "or" divider instead
  (`authOrDivider`) above "Create an account".
- `authPasswordHint` → not added: the empty password field in A.10 has no hint.
- Added for design lines the list didn't name: `authOrDivider`, `signUpNotReady`,
  ~~`signUpPasswordHelper`~~ (removed, below), `accountCreated{Save,Apply,Track}{Title,Body}`, `welcomeLocation`,
  `welcomeTitle`, `welcomeBody`, `welcomeStart`, `welcomeHaveAccount`, `howItWorks*`,
  `profileComingSoon`, `profileSignedInAs`, and `guestPromptTitle` (`AppEmptyState` needs a
  title).
- Password rules (phase 4's follow-up, 2026-10-27): `errorPasswordWeak`, the five
  `passwordRule*` labels and the checklist's `checklistItemMet` / `checklistItemNotMet` (read
  after each point by the screen reader) were added. `signUpPasswordHelper` ("At least 6
  characters", A.3's helper line) was removed: `passwordRuleLength` in the checklist replaces
  it. The Arabic labels say "English" letter because the server accepts only A–Z and a–z.
- `countrySheetNoResultsTitle`: added by T041. The country sheet's "no results" is an
  `AppEmptyState`, which needs a title above `countrySheetNoResults`.
