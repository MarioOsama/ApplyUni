# Strings for review: spec 006

No Claude Design frame draws the strings below. They are token-drawn copy, approved in the plan
("Yes, token-drawn", Complexity Tracking, 2026-11-10), written in the frames' tone, and Maro reviews
them with the frames on the emulator (tasks T085). Every other 006 string is copied from the
frames in `docs/design/apply/`, `docs/design/favourites/` and `docs/design/compare/`.

Checked 2026-11-12 (T082) against `lib/l10n/app_en.arb` and `app_ar.arb`: spec 006 added 121 keys
(and removed 7 of 005's Apply placeholder and prompt: `applyBackToProgramme`, `applyChoiceKept`,
`applyChoiceSelected`, `applyPromptMessage`, `applySoonBody`, `applySoonTitle`, `applyTitle`). 27
of the 121 are listed below; the other 94 appear word for word, in both languages, on the frames.
Texts and keys below were compared with the ARB files and match. The unused keys `applyErrorNoUniversities`
and `applySending` were deleted on 2026-11-12 (Maro): the app checks the list before sending, and AP.10
shows a spinner, not "Sending…".

Placeholders in `{braces}` are filled by the app; counts use Western digits (0–9) in both
languages. Strings marked "semantics" are read by screen readers only.

| Key | English | Arabic | Where |
|---|---|---|---|
| `applySwitchRemoved` | {count, plural, =0{All of them offer {programme}, so they all stay.} =1{1 of them doesn’t offer {programme} and will be removed.} other{{count} of them don’t offer {programme} and will be removed.}} | {count, plural, =0{كلها تقدّم {programme}، لذا ستبقى جميعها.} =1{جامعة واحدة منها لا تقدّم {programme} وستُحذف.} =2{جامعتان منها لا تقدّمان {programme} وستُحذفان.} few{{count} منها لا تقدّم {programme} وستُحذف.} many{{count} منها لا تقدّم {programme} وستُحذف.} other{{count} منها لا تقدّم {programme} وستُحذف.}} | AP.2 (only the =0 form has no frame) |
| `applySwitchedNotice` | {count, plural, =0{Programme switched.} =1{Programme switched. 1 university was removed.} other{Programme switched. {count} universities were removed.}} | {count, plural, =0{تم تبديل البرنامج.} =1{تم تبديل البرنامج. حُذفت جامعة واحدة.} =2{تم تبديل البرنامج. حُذفت جامعتان.} few{تم تبديل البرنامج. حُذفت {count} جامعات.} many{تم تبديل البرنامج. حُذفت {count} جامعة.} other{تم تبديل البرنامج. حُذفت {count} جامعة.}} | message after AP.2's Switch |
| `applyOfferingsLoading` | Finding the universities that offer it | جارٍ البحث عن الجامعات التي تقدّمه | AP.3 loading (semantics) |
| `applyOfferingsErrorTitle` | We couldn’t find the universities | تعذّر العثور على الجامعات | AP.3 error |
| `applyOfferingsErrorBody` | We couldn’t load the universities that offer this programme. Try again in a moment. | تعذّر تحميل الجامعات التي تقدّم هذا البرنامج. حاول مجدداً بعد قليل. | AP.3 error |
| `applyOfferingsOfflineBody` | Finding the universities that offer it needs a connection. | يحتاج البحث عن الجامعات التي تقدّمه إلى اتصال بالإنترنت. | AP.3 offline |
| `applyNoOtherTitle` | No other university offers it | لا تقدّمه جامعة أخرى | AP.3, one offering |
| `applyNoOtherBody` | You can still apply to {university} on its own. | ما زال بإمكانك التقديم إلى {university} وحدها. | AP.3, one offering |
| `applyBarLabel` | Your application: {programme}, {count} of 5 universities | طلبك: {programme}، {count} من 5 جامعات | AP.5 (semantics) |
| `applyRemoveUniversity` | Remove {university} | إزالة {university} | AP.6 (semantics) |
| `applySignInMessage` | Create a free account or sign in to send your application for {programme}. The universities you picked stay picked. | أنشئ حساباً مجانياً أو سجّل الدخول لإرسال طلبك لبرنامج {programme}. تبقى الجامعات التي اخترتها كما هي. | G.3 from AP.6 |
| `applyFixFields` | Check the marked fields. Everything else is kept. | راجع الحقول المحدّدة. كل ما عداها محفوظ. | AP.8, other errors |
| `applyErrorNameEmpty` | Enter your full name. | أدخل اسمك الكامل. | AP.8, name |
| `applyErrorNameTooLong` | Use at most 101 characters. | استخدم 101 حرف على الأكثر. | AP.8, name |
| `applyEditSection` | Edit {section} | تعديل {section} | AP.9 (semantics) |
| `applyAlreadyAppliedTag` | Already applied | قدّمت عليها سابقاً | Review, duplicate warning |
| `applyAlreadyAppliedNotice` | {count, plural, =1{You already applied to {universities} for this programme. Remove it, or send anyway.} other{You already applied to {universities} for this programme. Remove them, or send anyway.}} | {count, plural, =1{سبق أن قدّمت على هذا البرنامج في {universities}. احذفها، أو أرسل على أي حال.} other{سبق أن قدّمت على هذا البرنامج في {universities}. احذفها، أو أرسل على أي حال.}} | Review, duplicate warning |
| `listSeparator` | `, ` (comma, space) | `، ` (Arabic comma, space) | joins names in a sentence (the already-applied notice); keep the trailing space |
| `applyUniversitiesGone` | {count, plural, =1{1 university is no longer available and was removed. Check and send again.} other{{count} universities are no longer available and were removed. Check and send again.}} | {count, plural, =1{لم تعد جامعة واحدة متاحة فأُزيلت. راجع طلبك وأرسله مجدداً.} =2{لم تعد جامعتان متاحتين فأُزيلتا. راجع طلبك وأرسله مجدداً.} few{لم تعد {count} جامعات متاحة فأُزيلت. راجع طلبك وأرسله مجدداً.} many{لم تعد {count} جامعة متاحة فأُزيلت. راجع طلبك وأرسله مجدداً.} other{لم تعد {count} جامعة متاحة فأُزيلت. راجع طلبك وأرسله مجدداً.}} | Review, several universities gone; one removed university shows `leftCatalogueNotice` with its name instead, so the `=1` forms are not shown today (Maro, 2026-11-12: name one, count many) |
| `leftCatalogueNotice` | {name} is no longer in the catalogue, so it was removed. | {name} لم يعد في الكتالوج، لذا أُزيل. | application, compare, Saved; Review when one university is gone (named) |
| `savedRemoveFailed` | Couldn’t remove this programme. Try again. | تعذّر إزالة هذا البرنامج. حاول مجدداً. | F.8 style, removal |
| `savedRemoved` | Removed from Saved | أُزيل من المحفوظة | Saved, removal |
| `savedUndo` | Undo | تراجع | Saved, removal |
| `savedHeartAdd` | Save {programme} | حفظ {programme} | heart off (semantics) |
| `savedHeartRemove` | Remove {programme} from Saved | إزالة {programme} من المحفوظة | heart on (semantics) |
| `compareRowScholarship` | Scholarship | المنحة | C.1, scholarship row |
| `compareRemoved` | Removed from compare | أُزيل من المقارنة | P.1, compare off |
| `compareAdd` | Add {programme} to compare | إضافة {programme} إلى المقارنة | compare off (semantics) |
| `compareRemove` | Remove {programme} at {university} from compare | إزالة {programme} في {university} من المقارنة | compare on, column remove (semantics); changed 2026-11-12 (Maro: name the university) |

## Plural forms the frames don't draw

The frames draw each counted string with one count (3 universities, 15 universities, 2 programmes).
The other forms below use the frame's wording with the number agreed: English `=1` ("1 university"),
Arabic `=1`, `=2`, `few` (3–10) and `many` (11–99). They are in the ARB files; Maro may check the
Arabic ones. Keys: `applyContinue`, `applyFixCount`, `applyOfferCount`, `applySendTo`,
`applySendingTo`, `applySentTitle`, `applyShowMore`, `applySwitchCurrent`, `savedCompareCount`,
`savedCount`. The `=0` form of `applySwitchRemoved` and `applySwitchedNotice` is listed above.
