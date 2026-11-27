# Apply screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Apply Screens.dc.html`.
Built for spec 006 (multi-select apply; CLAUDE.md §15 v1.15 lists it in spec 006).
It replaced the Apply placeholder ([`../programs/`](../programs/README.md) P.6, removed 2026-11-12).

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| AP.1 | Programme selection (Apply on P.1) | en/AP1-programme-selection.png | ar/AP1-programme-selection.png | new, P.1 |
| AP.2 | Change programme (sheet) | en/AP2-change-programme.png | ar/AP2-change-programme.png | new |
| AP.3 | Pick universities (multi-select) | en/AP3-pick-universities.png | ar/AP3-pick-universities.png | new, from 4.2 |
| AP.4 | Pick universities · limit reached (5) | en/AP4-pick-universities-limit.png | ar/AP4-pick-universities-limit.png | new, from 4.2 |
| AP.5 | Selection bar (on university details) | en/AP5-selection-bar.png | ar/AP5-selection-bar.png | new, over U.7 |
| AP.6 | Your application (basket sheet) | en/AP6-basket-sheet.png | ar/AP6-basket-sheet.png | new, over U.1, A.12's sheet |
| AP.7 | Apply form | en/AP7-apply-form.png | ar/AP7-apply-form.png | new, from 4.1 / 7.3 |
| AP.8 | Apply form · validation | en/AP8-apply-form-validation.png | ar/AP8-apply-form-validation.png | new, from S.3 |
| AP.9 | Review | en/AP9-review.png | ar/AP9-review.png | new, from 4.1 |
| AP.10 | Review · sending | en/AP10-review-sending.png | ar/AP10-review-sending.png | new |
| AP.11 | Review · send failed | en/AP11-review-send-failed.png | ar/AP11-review-send-failed.png | new |
| AP.12 | Review · offline | en/AP12-review-offline.png | ar/AP12-review-offline.png | new |
| AP.13 | Sent (success) | en/AP13-success.png | ar/AP13-success.png | new, from 4.3 |

Every frame was built by Claude on 2026-11-10 from UI v2 · 1a (3.6, 4.1–4.3, S.3, 7.3) and the
design tokens. They are not Claude Design exports: review them, or redraw them in Claude Design.

## Flow

P.1 "Apply for this programme" (AP.1) chooses the programme and selects that university →
AP.3 pick more universities that offer it (up to 5; AP.4 at the limit) → the selection bar
(AP.5) shows on Explore, university and programme screens while a selection exists → its
Review opens the basket sheet (AP.6: change the programme, remove or add universities) →
Continue → form (AP.7, AP.8) → Review (AP.9) → Send (AP.10 sending, AP.11 failed, AP.12
offline) → Sent (AP.13). Guests get the "Sign in to apply" sheet (`../guest/` G.3) at Continue.

Notes
- The form matches `Application/apply`: full name, phone and country. The phone's code picker is
  shown like A.3 (+20 by default, A.13's sheet), and the code goes **inside `phone`** (E.164). The
  student's country is its own required field after the phone (no frame: drawn from the design
  tokens, Maro 2026-11-22), starting on the phone's country; it is always sent as `countryCode`
  (the server's list of countries is the only valid set). 4.1's Documents section and email line
  are not part of this flow (documents are spec 007).
- AP.2: choosing a different programme while a selection exists asks first, naming which
  universities stay and which are removed. Switching applies at once; Keep closes the sheet.
- AP.4: at 5 the other rows are disabled with a note; removing one enables them again. 5 is the
  frames' maximum until Abeer Education confirms the real one.
- AP.5: the bar sits above the tab bar on tab screens, at the bottom on pushed screens; U.7 also
  gets an "In your application" card when that university is selected.
- AP.7 is filled from the account; edits stay in this application. Step counter 1/2 → 2/2.
- AP.10: everything is disabled while sending; the button can't be pressed twice.
- AP.11/AP.12 keep the form and the selection; Try again resends.
- AP.9 (spec 007, no frame, token-drawn): while the student has a document still to upload (or the
  server refuses a send for missing documents), a warning banner naming what is missing and "Go
  to My documents" (`../documents/`) stand at the top where AP.11 would, and Send is unavailable.
  Coming back from My documents checks again, from the server; the selection and the form are
  untouched.
- AP.13 clears the selection. "Go to Applications" opens MA.1 (`../applications/`; since spec 007,
  which replaced the placeholder), and the new application is at its top. 4.3's "Turn on notifications" card is left out (notifications are spec 008).
- Wording: "Sign in" everywhere (not "Log in"), as in specs 003–005.
- Digits: Western digits in both languages, as the app does (spec 005); these frames already
  draw them that way. Fees, programme names, durations and intakes print as the API sends them,
  LTR inside Arabic (`<bdi dir="ltr">`).
- Values are illustrative (names, fees, study modes, the sixth university "INTI" and its
  placeholder logo). Universities offer different programme ids, so "the same programme" at
  several universities is matched by name; how is spec 006's research question.

## As built (spec 006): where the app differs from the frames

- **AP.3 / AP.4**: the frames' extra "Diploma in Accountancy" row at City U is not listed: the
  universities offering "the same programme" are those with the same level, the same department
  and the same name (case and spacing ignored), so a near name doesn't count. "Same department
  only" is final for V1 (Maro, 2026-11-22); a later spec may lift it.
- **AP.2**: the "Kept" and "Removed" tags are the shared `AppStatusChip`; removed rows fade as a
  whole (60%), their names in the normal colour (Maro, 2026-11-12). The university the switch
  *adds* (the one the new programme was opened at) isn't listed; AP.3 shows it ticked right after.
- **AP.5**: the bar has no shadow (spec 002 allows no new shadow without Maro's approval) and is
  one button: a tap anywhere opens AP.6. On tab screens it shows only while Explore's branch is
  current, not on Saved, Applications or Profile.
- **AP.7**: the step counter reads "1 / 2" (the existing `stepCounter` string; the frames draw
  "1/2"). Review's phone line groups digits as the phone library does (`+20 10 12345678`; the frame
  draws `10 1234 5678`).
- **AP.10**: the button shows its spinner, not the "Sending…" text, and AP.11/AP.12's "Try again"
  has no refresh icon. Everything is locked while sending, including the system back.
- **AP.13**: the × is the white floating icon button, not a ghost circle, and "Keep exploring" is a
  text button with no hairline above it.
- **No frame (token-drawn, Maro approved 2026-11-10)**: AP.3's loading, error and offline states
  and "No other university offers it"; Review's "Already applied" tag and notice; the
  left-the-catalogue notice. Their strings are in
  `specs/006-apply-saved-compare/strings-for-review.md`.
- **Route guards**: Pick universities (`/explore/pick-universities`) is open to guests; the form
  (`/apply`), Review (`/apply/review`) and Sent (`/apply/sent`) need an account. Opened with no
  selection, Pick universities, the form and Review go to Explore; Sent does too without what was
  sent, which only Review hands it. Sent is opened with `go`, so back can't return to Review.

## Implemented by (spec 006)

EN and AR alike. All paths are under `lib/`; features: `features/apply/presentation/`.

| # | Files |
|---|---|
| AP.1 | `features/apply/presentation/widgets/apply_action.dart`, `features/apply/presentation/bloc/apply_starter_cubit.dart`; plugged into P.1 by `app/router/catalogue_slot_builders.dart` (the `onApply` slot) |
| AP.2 | `features/apply/presentation/widgets/switch_programme_sheet.dart`, `core/widgets/app_confirm_sheet.dart`, `core/widgets/app_status_chip.dart` |
| AP.3, AP.4 | `features/apply/presentation/pages/pick_universities_page.dart`, `features/apply/presentation/bloc/pick_universities_cubit.dart`, `features/apply/presentation/widgets/pick_universities_heading.dart`, `pick_universities_list.dart`, `offering_row.dart`, `offerings_limit_note.dart`, `show_more_row.dart`, `core/widgets/app_checkbox_row.dart` |
| AP.3 loading, error, offline (token-drawn) | `features/apply/presentation/widgets/pick_universities_loading.dart`, `pick_universities_state_layout.dart` |
| AP.5 | `features/apply/presentation/widgets/selection_bar.dart` (bottom of U.4, U.7, P.2, P.1 through the `bottomOverlay` slot), `features/apply/presentation/widgets/in_application_card.dart` (U.7, `universityCard` slot), `app/router/shell_page.dart` and `core/widgets/app_shell_scaffold.dart` (above the tab bar) |
| AP.6 | `features/apply/presentation/widgets/selection_sheet.dart`, `selection_sheet_programme.dart`, `selection_sheet_row.dart`, `programme_meta.dart`, `core/widgets/app_sheet_handle.dart` |
| AP.7, AP.8 | `features/apply/presentation/pages/apply_form_page.dart`, `features/apply/presentation/widgets/apply_form_fields.dart`, `apply_programme_card.dart`, `features/apply/presentation/bloc/apply_form_cubit.dart`, `full_name_input.dart`, `core/widgets/pick_country_code.dart` (the phone's code sheet) |
| AP.7, AP.8 · Country field and its sheet (token-drawn, no frame) | `features/apply/presentation/widgets/apply_country_field.dart` (the field row, built on `core/widgets/app_select_field.dart`, `AppSelectField`, the §8 dropdown and picker), `pick_home_country.dart` (opens the sheet over the form cubit), `features/apply/presentation/bloc/country_choices.dart` (the server's list joined with the app's names, and the validation); the sheet is `core/widgets/app_country_code_sheet.dart` (`AppCountryCodeSheet`, names only: `AppCountryItem.dialCode` is optional) with its loading / error / offline states supplied through `core/widgets/app_country_sheet_status.dart` (`AppCountrySheetStatus`) and `showAppCountrySheetBuilt`; data side: `features/apply/domain/entities/apply_country.dart`, `domain/repositories/apply_countries_repository.dart`, `domain/usecases/get_apply_countries_usecase.dart`, `data/models/apply_country_model.dart`, `data/repositories/apply_countries_repository_impl.dart` |
| AP.9 | `features/apply/presentation/pages/review_page.dart`, `features/apply/presentation/widgets/review_section.dart`, `review_programme_section.dart`, `review_universities_section.dart`, `review_details_section.dart` (the details rows, with the Country row after the phone: the name from the app's catalogue in the shown language, the code until the names load), `features/apply/presentation/bloc/review_cubit.dart` (`loadCountries` and `ReviewState.countryNames`) |
| AP.10, AP.11, AP.12 | the same page and cubit; `features/apply/presentation/widgets/send_failed_banner.dart` (AP.11 failed, AP.12 offline) |
| Review · "Already applied" (no frame) | `features/apply/presentation/widgets/already_applied_notice.dart`, the tag in `review_universities_section.dart` |
| AP.13 | `features/apply/presentation/pages/application_sent_page.dart`, `core/widgets/success_bubble.dart` |
| Routes | `app/router/apply_routes.dart` (`/apply`, `/apply/review`, `/apply/sent`, `/explore/pick-universities`), `app/router/app_routes.dart` |
| "Sign in to apply" (G.3) at Continue | `app/router/require_account.dart`, `app/router/account_prompt.dart`, `core/widgets/app_account_prompt_sheet.dart` |
| Selection, drafts, sending (no frame) | `features/apply/domain/`, `features/apply/data/`, `app/di/apply_dependencies.dart` |
