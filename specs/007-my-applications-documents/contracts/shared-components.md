# Contract: shared components (spec 007)

> **2026-11-29 note.** D.2's attachment-limit row needs no new component: `AppPickerItem` already
> has `enabled: false` with a `subLabel` for the reason (see "Extended (T011)"). Some wording below
> describes the 2026-11-25 design and is **superseded by tasks.md Phase 14**: "one file per
> type", "no counter", singular group labels, "Replace is on both types", "a cold link has neither
> Replace nor trash", and D.3's Attachment note. The current rules are in spec.md (session
> 2026-11-29) and `docs/design/documents/README.md` ("As built").
>
> **2026-11-30 note (Phase 14, one shared API change).** `AppFileRow.failed`'s `onRetry` and
> `retryLabel` are **optional now** (they were required): a failure that trying again can't fix, D.5's
> attachment-limit reason, shows the message and the close button only, with no Retry pill.
> `retryText` stays optional as before. Every other `AppFileRow` API is unchanged, and the goldens
> `file_rows_{en,ar}.png` are unchanged. The group counters ("1 of 1", "{n} files") are the
> feature's `DocumentGroupHeader`, not a shared component. Phase 14 adds the goldens
> `documents_groups_*.png` and `documents_type_sheet_limit_*.png` (T093).

Reused as they are: `AppScaffold`, `AppAppBar` (large for MA.1, back for MA.2 / D.1, modal for the
preview), `AppListCard` + `AppListCardRow` (MA.2's universities and details, D.1's groups),
`AppLogoTile`, `AppEmptyState` (MA.3, D.10; also MA.5 and MA.6 with the frames' icons, as Saved
does), `AppErrorState` (D.12, D.18), `AppOfflineState` (D.13, D.19), `AppShimmer` /
`AppSkeletonCard` (D.11, D.17; MA.4 is the page's own `ApplicationsSkeleton`, drawn from the
frame), `AppPickerSheet` (D.2, D.3),
`AppConfirmSheet` (D.7, D.8, D.9), `AppBanner` (D.6, the info notes, Review's documents notice),
`AppSnackbar` (delete failed, offline), `AppButton`, `AppIconButton`.

## New: `AppFileRow` (`lib/core/widgets/app_file_row.dart`)

The "file row" CLAUDE.md §8 assigns to 007 (D.1, D.4, D.5).

```dart
enum AppFileKind { pdf, image, unknown }

AppFileRow.stored({
  required String name,          // ellipsised, always LTR (bdi)
  required AppFileKind kind,     // icon: document / image / generic file
  String? meta,                  // "JPG · 8 October 2026", built by the feature
  VoidCallback? onTap,           // opens the preview
  VoidCallback? onDelete,        // trash; null = no button (offline shows it disabled)
  String? deleteLabel,           // semantics
  String? semanticLabel,         // the tappable row's label ("Open {name}"); only with onTap (T034)
})

AppFileRow.uploading({ name, kind, required double? progress, required String progressLabel,
                       required VoidCallback onCancel, required String cancelLabel,
                       String? semanticLabel })  // announced instead of the name + progress label (T043/T044)

AppFileRow.failed({ name, kind, required String message, required VoidCallback onDismiss,
                    required String dismissLabel,
                    VoidCallback? onRetry,  // null (with no retryLabel) = no Retry pill (2026-11-30)
                    String? retryLabel,     // semantics of the Retry pill
                    String? retryText,   // the visible pill text ("Retry"); retryLabel is semantics
                    double? progress })  // D.5's partly filled bar; null = no bar
```

- Sits inside `AppListCard` as one row (an `AppListCardRow`, with `copyWith(divider:)`).
- Colours, sizes and the progress bar height from tokens; the failed row uses the danger tone
  background (D.5); 48 × 48 tap targets for trash, cancel, retry and close.
- `progress == null` on `.uploading` → indeterminate (while preparing, and at 100% while the
  server stores it).
- Trash: drawn only when `deleteLabel` is given; dimmed and announced disabled when `onDelete` is
  null (offline); `onDelete` without `deleteLabel` is an assert.
- Gallery section in `app/dev/` with all three states, EN/AR, text scale 1.3; goldens in
  `test/core/widgets/goldens/` (`file_rows_en/ar.png`).

## Extended (T011)

- `AppPickerItem({label, value, subLabel, IconData? icon, bool enabled = true})`. With an `icon`,
  the row gets a Blush rounded-square tile (new `AppRowLeading.tile`) and an end chevron (D.2,
  D.3). A disabled row is dimmed, doesn't tap, and is announced as disabled; its `subLabel` gives
  the reason.
- `enum AppConfirmChoice { confirm, secondary, cancel }`. `AppConfirmSheet` gains
  `String? secondaryLabel`, a text-only button under cancel.
  `showAppConfirmChoiceSheet(…, required secondaryLabel)` → `Future<AppConfirmChoice?>` (null =
  dismissed). `showAppConfirmSheet` keeps `Future<bool?>`, and its callers are unchanged.
- New icons: `AppIcons.trash2`, `file`, `image`.
- `AppConfirmSheet.confirmLabel` / `showAppConfirmChoiceSheet(confirmLabel:)` are optional (Phase 9): with none,
  the primary button is left out (D.7 when Settings can't open). New icons `AppIcons.cameraOff`, `imageOff`.
- `AppBanner.warning({required body, title})` (Phase 7): the Apricot Tint card with an Apricot border
  and a navy `circleAlert`, laid out as `AppBanner.error`. It is for an action still to take, not a
  fault, and Review's documents notice uses it. It has a gallery specimen tagged `derived`.

## For Maro's frame review (T072): calls made where the frames are silent

- MA.1: the logo stack is 36 pt logos overlapping by 10 (the frame's ~33 / ~10); 4+ universities
  show the first 3 logos and the count, with no "+N" tile. With no universities, the logos and the
  count are left out. A missing programme name reads "Unavailable".

- MA.2:
  - The page covers the tab bar (root navigator), as the frame draws none.
  - The title starts after the back arrow (the shared `AppAppBar.back`), where the frame centres it.
  - "Your details" is left out (the reply has no per-application name or phone).
  - The fee is shown as the server sends it ("5800$ / year"; the frame draws "5800 / year").
  - A row has a chevron only when the catalogue still lists the university.
  - Until the catalogue answers, rows show the application's own name, with no fee or chevron.
- D.1, D.10–D.13:
  - *(2026-11-30, as built)* **Groups and counters as the frame draws them**: Passport with "1 of 1"
    and Attachments (plural label) with "{n} files", up to ten files oldest first, each with its
    own trash; the counter counts the listed files, not the uploads running, and is left out while
    a group holds only a first upload. Attachment uploads (several at once) sit under the listed
    files in the same card. No size anywhere (the server sends none). The privacy note says 15 MB;
    the frames say 5 MB, which is outdated.
  - **The limit state is token-drawn, no frame** (Maro approved drawing it on 2026-11-29, and approved it
    as built on 2026-12-01, T097): D.2's Attachment option is disabled with the note "You can keep up to 10
    attachments. Delete one to add another.", and D.5's limit reason has the close X only, no
    Retry. Goldens: `documents_groups_*.png`, `documents_type_sheet_limit_*.png`.
  - ~~One file per type: singular labels, no counter~~ *(2026-11-25, replaced as above).*
  - The title starts after the back arrow, as on every back page.
  - D.10 uses `AppIcons.folder`: the icon set has no `folder-open`.
  - D.11 draws one row per group.
  - The D.10, D.12 and D.13 content sits a little higher than the frames, as on MA.3.
- D.14:
  - No pink highlight border: read as the designer marking the new row.
  - The summary is "Passport · {n} attachments", or what is missing ("Passport missing", "No
    attachments", "Nothing uploaded yet") *(2026-11-29; was "Passport · Attachment")*.
  - The row sits between the account card and the card with Change password and Sign out; the
    frame has no Change password.
- Review's documents notice (Phase 7, token-drawn): the new `AppBanner.warning` with the sentence in
  the body style (not bold), and an outline "Go to My documents" under it.
- D.7 (Phase 9): the shared blush icon bubble and `text.title`, where the frame draws a white bordered bubble
  and a 24/800 title. The photos variant (`imageOff`) and the no-Settings variant (no primary button; "Choose a
  file instead" stays outline) have no frame.
- D.15–D.19 (Phase 10):
  - D.18 and D.19 are `AppEmptyState` with a primary Try again, as on D.12.
  - Icons: `circleAlert`, `cloudOff`, and `file` when the file can't be shown. The frame's file-with-x isn't in the
    icon set.
  - The page pill is navy with white text; the frame's light purple has no token.
  - PDF pages have no shadow (there is no elevation token).
  - "Pinch to zoom" is text only.
  - Replace is on the passport's preview only *(2026-11-29; was both types)*; an attachment's
    preview has the trash only. There is no cold-link variant: a link finds its file by id (the
    bar says "My documents", the footer is hidden and the trash is disabled until it is found).
  - D.17's footer has no file size.
  - D.19's offline bar is static.
- MA.7: the content sits under the bar, as MA.3, slightly higher than the frame; the icon is Lucide
  `file-search` (new `AppIcons.fileSearch`).
- D.2–D.9 (Phase 6):
  - D.2 uses the new `AppIcons.idCard` (Passport) and `paperclip` (Attachment); a type being
    uploaded is dimmed with "Uploading…".
  - D.3: the photos and files rows use `AppIcons.image` and `folder` (the frame draws Lucide
    `images` and `folder-open`, not in the set); the camera row uses the new `AppIcons.camera`. For
    Attachment, the note is a second line of the sheet's message: "Add one file at a time. You can
    keep up to 10 attachments." *(2026-11-29; was "One file. Several papers? Combine them into one
    PDF.")*
  - D.4: "Uploading… 62%" with the percent kept left to right in Arabic; while the server stores
    the file (100 %), the bar sweeps and the label has no number.
  - D.5: the close X (below) leaves less room, so long names are cut sooner than in the frame.
  - D.6 also shows above D.10 (a first file refused on the empty screen); no frame draws that.
    The size is rounded up to one decimal ("15.1 MB" for 15 MB and 1 byte).
  - D.9 is for the passport only, so it uses the ID card icon *(2026-11-29; the Attachment wording
    and its paperclip are withdrawn)*.
  - An upload or Retry refused offline shows the "You're offline" snackbar (no frame).

- D.5's failed row has a close X after Retry. The frame draws none, but the student must be able to
  drop a failed upload (FR, D.5's "X → removed").
- Picker rows with an icon get an end chevron (from D.2 / D.3's look).
- The picker's icon sits in a rounded-square tile (D.2 / D.3), not the existing round bubble.
- A tapped stored row shows the repo's pressed overlay and focus ring, as `AppListRow` does, not a
  Material ripple.

## Not added

- **Upload tile with `dotted_border`**: CLAUDE.md §8 expected one with 007, but no 007 frame
  draws a drop zone (D.1 and D.10 use the gradient "Upload a document" button). Not built; noted
  for Maro's frame review.
- No new sheet component: D.2 / D.3 fit `AppPickerSheet`, D.7–D.9 fit `AppConfirmSheet` (to be
  confirmed against their APIs in the first presentation task; any missing option, such as a third
  text-only "Not now" action, is added to the existing component, not a copy).

## Document preview chrome (feature widgets, not shared)

`DocumentPreviewBar` (close at start, name + type centred, delete at end), `DocumentPreviewFooter`
(type · date, Replace for the passport only), `PdfPagePill`, and the D.1 group's
`DocumentGroupHeader` (label and counter). They live in `features/documents/presentation/widgets/`.

Delete (Phase 11; per file since 2026-11-29): the bar's trash is drawn in every preview state
(D.15–D.19 draw it), disabled while deleting, while the passport's replacement uploads (the
passport only), and until the file is found on a link. D.8 is
`showDeleteDocumentSheet` over `AppConfirmSheet`: the LTR name is the bold first line of the body
(`emphasis`), about 11 pt closer to the body than the frame (for Maro's review, T072).
