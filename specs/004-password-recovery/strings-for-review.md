# Spec 004: strings for review

Maro reviews these with the token-drawn frames in T050; the PR links this list (T053). Written
by Claude Code on 2026-10-28 for T001.

## Strings with no design copy

The exports have no text for these keys (errors, semantics, states the designs don't show),
so they were written in the exports' tone, starting from research R12's drafts.

| Key                           | EN                                                 | AR                                                      | Where it shows                                                                               |
| ----------------------------- | -------------------------------------------------- | ------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| `resetSendingHint`            | Sending can take up to a minute.                   | قد يستغرق الإرسال حتى دقيقة.                            | A.6, under "Send code" while a code is requested (research R4)                               |
| `resetResendCode`             | Resend code                                        | إعادة إرسال الرمز                                       | A.7, once the countdown ends                                                                 |
| `resetResendUnavailable`      | Resend code, not available yet                     | إعادة إرسال الرمز، غير متاح بعد                         | A.7, screen readers, while the countdown runs                                                |
| `resetResendAvailable`        | You can request a new code now.                    | يمكنك طلب رمز جديد الآن.                                | A.7, announced when the countdown ends                                                       |
| `resetNewCodeSent`            | New code requested. Check your email.              | تم طلب رمز جديد. تحقّق من بريدك.                        | A.7, after "Resend code". Worded so it doesn't say whether the email has an account (FR-003) |
| `resetCodeChecking`           | Checking the code…                                 | جارٍ التحقق من الرمز…                                   | A.7, while a code is checked                                                                 |
| `resetCodeExpired`            | This code has expired. Request a new one.          | انتهت صلاحية هذا الرمز. اطلب رمزًا جديدًا.              | A.7 banner (FR-008)                                                                          |
| `resetCodeTooMany`            | Too many wrong codes. Try again later.             | محاولات خاطئة كثيرة. أعد المحاولة لاحقًا.               | A.7 banner (FR-034, amended at analyze; copy by Maro, 2026-10-29, T050)                      |
| `otpFieldLabel`               | Code                                               | الرمز                                                   | A.7, screen readers                                                                          |
| `otpDigitOf`                  | digit {position} of {total}                        | الرقم {position} من {total}                             | A.7, screen readers                                                                          |
| `confirmNewPasswordLabel`     | Confirm new password                               | تأكيد كلمة المرور الجديدة                               | A.15 (EN from the export; AR from the AR export)                                             |
| `errorPasswordsDontMatch`     | Passwords don’t match.                             | كلمتا المرور غير متطابقتين.                             | A.8, A.15, under the confirmation                                                            |
| `errorConfirmEmpty`           | Enter the new password again.                      | أدخل كلمة المرور الجديدة مرة أخرى.                      | A.8, A.15, empty confirmation                                                                |
| `signInPasswordUpdatedBanner` | Password updated. Sign in with your new password.  | تم تحديث كلمة المرور. سجّل الدخول بكلمة المرور الجديدة. | Sign in banner after a reset whose sign-in failed (FR-019)                                   |
| `profileChangePassword`       | Change password                                    | تغيير كلمة المرور                                       | Profile row (token-drawn, T050)                                                              |
| `changePasswordWaitCountdown` | Try again in {seconds} s                           | حاول مجددًا بعد {seconds} ث                             | A.15 button during the 30 s wait; same wording as Sign in's                                  |
| `errorCurrentPasswordWrong`   | Your current password is incorrect.                | كلمة المرور الحالية غير صحيحة.                          | A.15, under the current password                                                             |
| `errorPasswordSameAsCurrent`  | Choose a password different from your current one. | اختر كلمة مرور مختلفة عن كلمة المرور الحالية.           | A.15, under the new password                                                                 |
| `passwordUpdatedSnackbar`     | Password updated                                   | تم تحديث كلمة المرور                                    | Profile snackbar (token-drawn, T050)                                                         |

## Where the strings differ from the exports

| What                                                                                          | Export                                              | In the app                                   | Why                                                                                                                                      |
| --------------------------------------------------------------------------------------------- | --------------------------------------------------- | -------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| Digits in Arabic copy (`resetEmailBody`, the step counter, the resend countdown)              | Eastern Arabic: "رمزًا من ٦ أرقام", "٢ / ٣", "٠:٤٢" | Western: "رمزًا من 6 أرقام", "2 / 3", "0:42" | 002's decision, kept by 003: numbers use Western digits in both languages. 003's `passwordRuleLength` ("6 أحرف على الأقل") does the same |
| A.8's "At least 6 characters." line under the title, and A.15's helper under the new password | shown                                               | not used; no key                             | Spec "Resolved from the designs": 003's rule checklist under the field replaces it (Maro, 2026-10-27)                                    |
| A.15's back label                                                                             | "Profile" / "الملف الشخصي"                          | `tabProfile`: "Profile" / "حسابي"            | The back label names the tab it returns to, so it reuses the tab's own name                                                              |

## Reused keys

| Where                                  | Key reused                                                                   | Text                                          |
| -------------------------------------- | ---------------------------------------------------------------------------- | --------------------------------------------- |
| A.6 title                              | `forgotPasswordTitle` (003; description updated)                             | Reset your password / إعادة تعيين كلمة المرور |
| A.6 email field                        | `authEmailLabel`                                                             | Email / البريد الإلكتروني                     |
| A.6–A.8 step                           | `stepCounter`                                                                | {step} / {total}                              |
| A 429 on any step, and Change password | `signInTooManyAttempts` (Maro, 2026-10-28, analyze)                          | Too many attempts. Please try again later.    |
| Show/hide on the password fields       | `authShowPassword`, `authHidePassword`                                       |                                               |
| Rule checklist                         | `passwordRule*`, `checklistItemMet`, `checklistItemNotMet`, `errorPassword*` |                                               |

`forgotPasswordPlaceholderBody` was removed with the placeholder page (T023, 2026-10-28).

## Countdown digits (decided)

The AR A.7 export draws the countdown in Eastern Arabic digits ("٠:٤٢"). The app shows
"0:42" in both languages, the Western-digits format the rest of the app already uses, including
Sign in's countdown (Maro, 2026-10-28, at implement; research R11).
