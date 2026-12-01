# Strings for review: spec 007

No Claude Design frame draws the strings in the first table below. They are token-drawn copy,
approved in the plan (Complexity Tracking) and written in the frames' tone. The second table
lists strings that a frame draws but whose copy changed in research R17 (Maro's brief). Every
other 007 string is copied word for word, in both languages, from the frames in
`docs/design/applications/` and `docs/design/documents/`.

Written by T001 on 2026-11-25 and finished by T069 on 2026-11-26, after the screens were built.
Added to `lib/l10n/app_en.arb` and `app_ar.arb`: **115 keys** at T069; **121 keys** at T077 on
2026-11-30 (the six keys of the 2026-11-29 section below); **118 keys** since T088 and T090 removed
the three keys that section lists as removed (`documentsSummaryBoth`, `documentsReplaceAttachmentTitle`,
`documentsReplaceAttachmentBody`): 23 `applications*`, 91 `documents*`, 4 `applyDocuments*`. EN and
AR hold the same 118 keys (checked 2026-11-30). They are counted as the
difference against the branch's start, `3be49cf` (the tip of
`006-apply-saved-compare`, which 007 branched from; `git merge-base HEAD
006-apply-saved-compare`). No 006 key was removed or changed. Counting against `origin/dev`
would also count spec 006's keys, because 006 is not merged into `dev` yet. EN and AR add the
same keys. Of the 115 keys at T069, 44 are listed below as new (no frame), 8 as changed and the
other 63 come from the frames word for word; the 2026-11-29 section adds six and removes three. Two iOS permission strings (last section) are not ARB keys.

How it was checked on 2026-11-26: every row below was compared with `lib/l10n/app_en.arb` and
`app_ar.arb` (all 52 match, whitespace aside), and the English wording of every other 007 key
was found in the frames' source (`Documents Screens.dc.html`, `Applications Screens.dc.html`), except
the two format strings `documentsProgress` (`{percent}%`) and `documentsPreviewPage`
(`{page} / {pages}`), which only join numbers the frames draw as "62%" and "1 / 2".

Placeholders in `{braces}` are filled by the app. Counts, percentages, page numbers and sizes use
Western digits (0-9) in both languages. File names, sizes and file types are shown left to right
inside Arabic (the app isolates them). Dates arrive already formatted in the active language
("12 October 2026" / "12 أكتوبر 2026"). Strings marked "semantics" are read by screen readers
only. The no-break space before each " · " is kept on purpose (a wrapped line never starts with
the dot), as in 006.

## 2026-11-29: strings for several attachments (approved by Maro on 2026-12-01, T097)

Up to 10 attachments, the limit and D.14's new summary change or add the strings below. They are
**approved by Maro on 2026-12-01 (T097), with no changes**: the English follows the frames' tone, the Arabic is proposed by
Claude and must be checked by a native reader. **T077 (2026-11-30) added them to
`lib/l10n/app_en.arb` and `app_ar.arb` under exactly the key names listed here** (six new keys,
two changed; each has a `@key` description with the meaning of `{count}` and `{max}`), and
`test/l10n/documents_plurals_test.dart` renders every plural for 0, 1, 2, 3, 10, 11 and 100 in
both languages with Western digits. The earlier sections keep the 2026-11-25 text and are marked
where this section replaces a row.

**Removed (2026-11-30, T088 and T090):** `documentsReplaceAttachmentTitle`,
`documentsReplaceAttachmentBody` and `documentsSummaryBoth` are gone from both ARB files and from
the code: D.9 (`replace_document_sheet.dart`) is for the passport only, and D.14's row
(`documents_entry_row.dart`) uses `documentsSummaryPassportAttachments`. `documentsAttachmentNote`
is a method with `{max}`, and the source sheet takes `maxAttachments` (default 10).

How plurals are written: ICU plurals. English uses `=1` and `other`. Arabic uses the CLDR
categories `zero`, `one`, `two`, `few` (3-10), `many` (11-99) and `other` (100+); the existing
007 keys use `=1`/`=2`/`few`/`many`/`other`, and either style works as long as the file is
consistent. Counts and `{max}` use Western digits in both languages. `{max}` is the server's
maximum (10 on dev); `{count}` is a number of files.

### Added

| Key (proposed) | English | Arabic (proposed) | Where |
|---|---|---|---|
| `documentsAttachmentsGroup` | Attachments | المرفقات | D.1, the Attachments group's label (plural; the frame's). The Passport group keeps `documentsPassport`; `documentsAttachment` ("Attachment") stays as the type's name in D.2, D.3's title, D.16 and the preview |
| `documentsFilesCount` | `{count, plural, =1{1 file} other{{count} files}}` | `{count, plural, zero{لا ملفات} one{ملف واحد} two{ملفان} few{{count} ملفات} many{{count} ملفاً} other{{count} ملف}}` | D.1, the Attachments group's counter ("2 files" in the frame; the Arabic frame draws "ملفان") |
| `documentsGroupCountOf` | `{count} of {max}` | `{count} من {max}` | D.1, the Passport group's counter, "1 of 1" (the frame's; Arabic frame "1 من 1") |
| `documentsAttachmentLimitNote` | You can keep up to `{max, plural, =1{1 attachment} other{{max} attachments}}`. Delete one to add another. | يمكنك الاحتفاظ بما يصل إلى `{max, plural, zero{لا مرفقات} one{مرفق واحد} two{مرفقين} few{{max} مرفقات} many{{max} مرفقاً} other{{max} مرفق}}`. احذف مرفقاً لإضافة آخر. | D.2, the disabled Attachment option's note (the row's `subLabel`). **Token-drawn, no frame** |
| `documentsFailedAttachmentLimit` | You already have `{max, plural, =1{1 attachment} other{{max} attachments}}`. Delete one to add another. | لديك بالفعل `{max, plural, zero{لا مرفقات} one{مرفق واحد} two{مرفقان} few{{max} مرفقات} many{{max} مرفقاً} other{{max} مرفق}}`. احذف مرفقاً لإضافة آخر. | D.5, the failed row's limit reason, after a refused upload and a full list. **Token-drawn, no frame** |
| `documentsSummaryPassportAttachments` | Passport · `{count, plural, =1{1 attachment} other{{count} attachments}}` | جواز السفر · `{count, plural, zero{لا مرفقات} one{مرفق واحد} two{مرفقان} few{{count} مرفقات} many{{count} مرفقاً} other{{count} مرفق}}` | D.14, Profile's row when a passport and at least one attachment exist (the no-break space before " · " is kept) |

### Changed

| Key | Was (2026-11-25) | Now (English / Arabic proposed) | Where and why |
|---|---|---|---|
| `documentsAttachmentNote` | One file. Several papers? Combine them into one PDF. / ملف واحد. لديك عدة أوراق؟ ادمجها في ملف PDF واحد. | Add one file at a time. You can keep up to `{max, plural, =1{1 attachment} other{{max} attachments}}`. / أضف ملفاً واحداً في كل مرة. يمكنك الاحتفاظ بما يصل إلى `{max, plural, zero{لا مرفقات} one{مرفق واحد} two{مرفقين} few{{max} مرفقات} many{{max} مرفقاً} other{{max} مرفق}}`. | D.3, Attachment's second line: no "combine" (the spec's assumption is removed); it now says how many a student may keep |
| `documentsSummaryNoAttachment` | Attachment missing / ينقصك المرفق | No attachments / لا توجد مرفقات | D.14, a passport and no attachment (decision: "No attachments") |
| `documentsSummaryBoth` | Passport · Attachment / جواز السفر · مرفق | **Replaced** by `documentsSummaryPassportAttachments` above (old key removed 2026-11-30) | D.14 |
| `documentsAttachment` (description only) | "One file only, so it is singular." | Same text (Attachment / مرفق); the key's description is reworded: it is the type's name, not the group label | D.2, D.3, D.16, the preview |
| `documentsUploading` (description only) | D.2's "Uploading…" for either type | Same text (Uploading… / جارٍ الرفع…); only Passport shows it now (Attachment stays available until the limit) | D.2 |

### Unchanged (checked 2026-11-29)

`documentsPassport`, `documentsSummaryNoPassport` (Passport missing / ينقصك جواز السفر),
`documentsSummaryNone` (Nothing uploaded yet / لم يُرفع شيء بعد), `documentsAddAttachmentTitle`,
`documentsAttachmentHint` ("Certificates, transcripts and any other supporting file."),
`documentsPassportHint`, `documentsReplacePassportTitle` / `…Body` (D.9, passport), the D.5
reasons, D.6, D.7, D.8 (names the file), the privacy note and `applyDocumentsMissing*` (the
Review notice: "an attachment" still means at least one).

### Removed

| Key | English / Arabic | Why |
|---|---|---|
| `documentsReplaceAttachmentTitle` | Replace your attachment? / استبدال المرفق؟ | D.9 is for the passport only: an attachment upload adds a file and replaces nothing |
| `documentsReplaceAttachmentBody` *(removed 2026-11-29)* | You can keep one attachment. The new one replaces {name} once it's uploaded. / يمكنك الاحتفاظ بمرفق واحد. سيحل الجديد محل {name} بعد رفعه. | Same |
| `documentsSummaryBoth` | (see Changed) | Replaced |

### Wording calls for Maro

- **D.14 with attachments only** reads "Passport missing" (as before); with a passport only, "No
  attachments"; with neither, "Nothing uploaded yet". Only the passport-only line changed.
- **The counter "1 of 1"** appears only when a passport exists (a missing group isn't drawn).
  The attachments counter says how many files, not "n of 10": the limit is told by D.2's note.
- **D.5's limit reason** is shown with the close (X) only and **no Retry** (Maro, 2026-11-29):
  Retry would fail until a file is deleted. No new string for the check before an attachment
  Retry: it adds no screen.
- **No new string** for the preview, D.8 or the trash: they name the file already
  (`documentsOpenLabel`, `documentsDeleteLabel`).

## New copy, no frame

| Key | English | Arabic | Where |
|---|---|---|---|
| `applicationsUnavailable` | Unavailable | غير متاح | MA.2, MA.1, university row with no name |
| `applicationsLoading` | Loading your applications | جارٍ تحميل طلباتك | MA.4 (semantics) |
| `applicationsOpenUniversity` | Open {university} | فتح {university} | MA.2 (semantics) |
| `applicationsDetailLoading` | Loading this application | جارٍ تحميل هذا الطلب | MA.2 (semantics, while it loads; added in T030) |
| `documentsUploading` | Uploading… | جارٍ الرفع… | D.2 (D.4 draws it in the row) |
| `documentsAddAttachmentTitle` | Add an attachment | أضف مرفقاً | D.3's title for Attachment (the README gives the wording; the frame draws Passport's) |
| `documentsAttachmentNote` *(changed 2026-11-29, see the section above)* | Add one file at a time. You can keep up to {max, plural, =1{1 attachment} other{{max} attachments}}. | أضف ملفاً واحداً في كل مرة. يمكنك الاحتفاظ بما يصل إلى {max} … (plural forms in the ARB) | D.3, Attachment |
| `documentsSourceCameraAttachmentHint` | Lay the page flat in good light. | ضع الصفحة مسطّحة في إضاءة جيدة. | D.3, Attachment |
| `documentsFailedTimeout` | Upload failed. It took too long. Try again. | فشل الرفع. استغرق وقتاً طويلاً. حاول مجدداً. | D.5 |
| `documentsFailedTooLarge` | Upload failed. This file is too big. | فشل الرفع. هذا الملف كبير جداً. | D.5 |
| `documentsFailedServer` | Upload failed. Something went wrong on our side. Try again. | فشل الرفع. حدث خطأ من جانبنا. حاول مجدداً. | D.5 |
| `documentsRejectedTypeTitle` | That file type isn’t supported | نوع هذا الملف غير مدعوم | D.6 (the README gives the wording, no frame) |
| `documentsRejectedTypeBody` | Choose a PDF, JPG or PNG. Nothing was uploaded. | اختر ملف PDF أو JPG أو PNG. لم يُرفع شيء. | D.6 |
| `documentsRejectedUnusableTitle` | We can’t use this file | لا يمكننا استخدام هذا الملف | D.6 |
| `documentsRejectedUnusableBody` | It may be empty or damaged, or too large to make smaller. Choose another PDF, JPG or PNG. Nothing was uploaded. | قد يكون فارغاً أو تالفاً، أو أكبر من أن يُصغَّر. اختر ملف PDF أو JPG أو PNG آخر. لم يُرفع شيء. | D.6 |
| `documentsCameraOffAttachmentBody` | To photograph a document, allow camera access for Apply Uni in Settings. You can also choose a photo or a file instead. | لتصوير مستند، اسمح لتطبيق Apply Uni باستخدام الكاميرا من الإعدادات. ويمكنك بدلاً من ذلك اختيار صورة أو ملف. | D.7, Attachment |
| `documentsPhotosOffTitle` | Photos access is off | الوصول إلى الصور متوقف | D.7, photos variant |
| `documentsPhotosOffPassportBody` | To choose a photo of your passport, allow photos access for Apply Uni in Settings. You can also take a photo or choose a file instead. | لاختيار صورة لجواز سفرك، اسمح لتطبيق Apply Uni بالوصول إلى الصور من الإعدادات. ويمكنك بدلاً من ذلك التقاط صورة أو اختيار ملف. | D.7, photos variant |
| `documentsPhotosOffAttachmentBody` | To choose a photo of a document, allow photos access for Apply Uni in Settings. You can also take a photo or choose a file instead. | لاختيار صورة لمستند، اسمح لتطبيق Apply Uni بالوصول إلى الصور من الإعدادات. ويمكنك بدلاً من ذلك التقاط صورة أو اختيار ملف. | D.7, photos variant, Attachment |
| `documentsDeleteFailed` | Couldn’t delete this document. Try again. | تعذّر حذف هذا المستند. حاول مجدداً. | after D.8, on D.1 |
| `documentsReplaceAttachmentTitle` *(removed 2026-11-29)* | Replace your attachment? | استبدال المرفق؟ | D.9, Attachment |
| `documentsReplaceAttachmentBody` *(removed 2026-11-29)* | You can keep one attachment. The new one replaces {name} once it’s uploaded. | يمكنك الاحتفاظ بمرفق واحد. سيحل الجديد محل {name} بعد رفعه. | D.9, Attachment |
| `documentsSummaryNoPassport` | Passport missing | ينقصك جواز السفر | D.14 |
| `documentsSummaryNoAttachment` *(changed 2026-11-29: now "No attachments" / "لا توجد مرفقات")* | Attachment missing | ينقصك المرفق | D.14 |
| `documentsSummaryNone` | Nothing uploaded yet | لم يُرفع شيء بعد | D.14 |
| `documentsPreviewCannotShowTitle` | We can’t show this file here | لا يمكننا عرض هذا الملف هنا | D.18, no Try again |
| `documentsPreviewCannotShowBody` | It’s still saved in your documents. It just can’t be previewed. | ما زال محفوظاً في مستنداتك، لكن لا يمكن معاينته. | D.18, no Try again |
| `documentsLoading` | Loading your documents | جارٍ تحميل مستنداتك | D.11 (semantics) |
| `documentsOpenLabel` | Open {name} | فتح {name} | D.1 (semantics) |
| `documentsDeleteLabel` | Delete {name} | حذف {name} | D.1 (semantics) |
| `documentsCancelUploadLabel` | Cancel uploading {name} | إلغاء رفع {name} | D.4 (semantics) |
| `documentsUploadingLabel` | Uploading {name}, {percent} percent | جارٍ رفع {name}، {percent} بالمئة | D.4 (semantics) |
| `documentsRetryLabel` | Retry uploading {name} | إعادة رفع {name} | D.5 (semantics) |
| `documentsCloseFailedLabel` | Dismiss the failed upload of {name} | إغلاق رسالة فشل رفع {name} | D.5 (semantics) |
| `documentsClosePreview` | Close preview | إغلاق المعاينة | D.15-D.19 (semantics) |
| `documentsPreviewDeleteLabel` | Delete this document | حذف هذا المستند | D.15-D.18 (semantics) |
| `documentsPreviewImageLabel` | Preview of {name} | معاينة {name} | D.15 (semantics) |
| `documentsKindPdf` | PDF document | مستند PDF | D.1 (semantics) |
| `documentsKindImage` | Image | صورة | D.1 (semantics) |
| `documentsKindUnknown` | File | ملف | D.1 (semantics) |
| `applyDocumentsMissingBoth` | Upload your passport and an attachment first | ارفع جواز سفرك ومرفقاً أولاً | Review, notice |
| `applyDocumentsMissingPassport` | Upload your passport first | ارفع جواز سفرك أولاً | Review, notice |
| `applyDocumentsMissingAttachment` | Upload an attachment first | ارفع مرفقاً أولاً | Review, notice |
| `applyDocumentsGo` | Go to My documents | الذهاب إلى مستنداتي | Review, notice |

## Frame copy that changed (R17)

| Key | English | Arabic | Where and what changed |
|---|---|---|---|
| `documentsAttachment` | Attachment | مرفق | D.1, D.2, D.16 (D.1's frame says 'Attachments' with a file count; the app has one attachment). *2026-11-29: D.1 now uses the frame's plural group label (new key above); this key is the type's name* *2026-11-29: D.1 now uses the frame's plural group label (new key in the section above); this key is the type's name.* |
| `documentsPrivacyNote` | Only you and your counsellor see these. They go to the universities you apply to. PDF, JPG or PNG, up to 15 MB each. | لا يراها إلا أنت ومستشارك، وتصل إلى الجامعات التي تتقدّم إليها. PDF أو JPG أو PNG، حتى 15 MB لكل ملف. | D.1 (frame says 5 MB) |
| `documentsFormatsHint` | PDF, JPG or PNG, up to 15 MB each. | PDF أو JPG أو PNG، حتى 15 MB لكل ملف. | D.10 (frame says 5 MB) |
| `documentsRowMeta` | {kind} · {date} | {kind} · {date} | D.1 (frame also shows the size) |
| `documentsSourceHint` | PDF, JPG or PNG, up to 15 MB. Photos are made smaller automatically. | PDF أو JPG أو PNG، حتى 15 MB. تُصغَّر الصور تلقائياً. | D.3 (frame says 5 MB) |
| `documentsRejectedBigBody` | {name} is {size}. Choose a PDF, JPG or PNG up to 15 MB. Nothing was uploaded. | {name} حجمه {size}. اختر ملف PDF أو JPG أو PNG حتى 15 MB. لم يُرفع شيء. | D.6 (frame says 5 MB) |
| `documentsSummaryBoth` *(removed 2026-11-30; replaced by `documentsSummaryPassportAttachments`)* | Passport · Attachment | جواز السفر · مرفق | D.14 (frame says '2 attachments') |
| `documentsPreviewFooter` | {type} · {meta} | {type} · {meta} | D.15-D.17 (frame also shows the size) |

## Wording calls

- **D.14 summaries** (R12; *2026-11-29: both uploaded reads "Passport · {n} attachments", and a
  passport with no attachment reads "No attachments", see the section above*): both uploaded reads "Passport · Attachment"; with one missing the line
  names only what is missing ("Attachment missing" / "Passport missing"; Arabic "ينقصك المرفق" /
  "ينقصك جواز السفر"); with none, "Nothing uploaded yet". This is clearer than "Passport missing ·
  Attachment", which reads like the "both" line.
- **Review notice** (US10): three titles (both, passport only, attachment only) and "Go to My
  documents". There is no body line; the title names what to do.
- **D.5 failure messages**: one per reason (network is the frame's; timeout, too big and server are
  new), each starting "Upload failed." like the frame.
- **D.6**: the unsupported-type wording is the README's ("Choose a PDF, JPG or PNG"); the
  "can't use this file" message covers an empty or damaged file and a photo that can't be made
  smaller and stay readable. Both end "Nothing was uploaded." like the frame.
- **D.7**: the camera sheet has a Passport and an Attachment body (the frame draws Passport only);
  the photos sheet is the same sheet with its own title and two bodies.
- **D.9**: the Attachment variant mirrored the Passport one. *Withdrawn 2026-11-29 (T090): D.9 is
  for the passport only, and its two Attachment keys are removed.*
- **D.18 without Try again**: "We can’t show this file here / It’s still saved in your documents.
  It just can’t be previewed." for a file the app can't preview, where trying again would not
  help.

## Plural forms the frames don't draw

The frames draw each counted string with one count (3 sent; 3 and 1 universities). The other forms
use the frame's wording with the number agreed: English `=1` ("1 sent", "1 university"), Arabic `=1`,
`=2`, `few` (3-10) and `many` (11-99). They are in the ARB files; Maro may check the Arabic ones.
Keys: `applicationsSentCount`, `applicationsUniversityCount`, `applicationsSentTo`.

## Reused from the app (no new key)

- The offline strip on MA.6, D.13 and D.19, and the "You're offline" message when upload or delete
  is refused offline: `offlineBanner`.
- "{fee} / year" on MA.2: `programmeFeePerYear` (006's string, no-break spaces already in).

## iOS permission prompts (T005)

Shown by iOS in its own dialog, from `ios/Runner/en.lproj/InfoPlist.strings` and
`ios/Runner/ar.lproj/InfoPlist.strings` (English also in `Info.plist` as the default). They say
why the app asks, as App Store review requires. Checked on an iOS simulator in T071.

| Key | English | Arabic | Where |
|---|---|---|---|
| `NSCameraUsageDescription` | Apply Uni uses the camera to photograph your passport or a document to upload. | يستخدم Apply Uni الكاميرا لتصوير جواز سفرك أو مستند لرفعه. | iOS camera prompt, when the student taps Take a photo (D.3) |
| `NSPhotoLibraryUsageDescription` | Apply Uni uses your photos to let you choose a photo of a document to upload. | يستخدم Apply Uni صورك لتتيح لك اختيار صورة لمستند لرفعها. | iOS photos prompt, only if the system ever asks (R11: the picker normally needs no permission) |
