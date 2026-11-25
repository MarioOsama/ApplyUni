# Contract: shared components (spec 007)

Reused as they are: `AppScaffold`, `AppAppBar` (large for MA.1, back for MA.2 / D.1, modal for the
preview), `AppListCard` + `AppListCardRow` (MA.2's universities and details, D.1's groups),
`AppLogoTile`, `AppEmptyState` (MA.3, D.10), `AppErrorState` (MA.5, D.12, D.18), `AppOfflineState`
(MA.6, D.13, D.19), `AppShimmer` / `AppSkeletonCard` (MA.4, D.11, D.17), `AppPickerSheet` (D.2, D.3),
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
})

AppFileRow.uploading({ name, kind, required double? progress, required String progressLabel,
                       required VoidCallback onCancel, required String cancelLabel })

AppFileRow.failed({ name, kind, required String message, required VoidCallback onRetry,
                    required String retryLabel, required VoidCallback onDismiss,
                    required String dismissLabel })
```

- Sits inside `AppListCard` as one row (dividers by `ListCardPosition`).
- Colours, sizes and the progress bar height from tokens; the failed row uses the danger tone
  background (D.5); 48 × 48 tap targets for trash, cancel, retry and close.
- `progress == null` → indeterminate (while preparing, and at 100% while the server stores it).
- Gallery section in `app/dev/` with all three states, EN/AR, text scale 1.3; golden tests.

## Not added

- **Upload tile with `dotted_border`**: CLAUDE.md §8 expected one with 007, but no 007 frame
  draws a drop zone (D.1 and D.10 use the gradient "Upload a document" button). Not built; noted
  for Maro's frame review.
- No new sheet component: D.2 / D.3 fit `AppPickerSheet`, D.7–D.9 fit `AppConfirmSheet` (to be
  confirmed against their APIs in the first presentation task; any missing option, such as a third
  text-only "Not now" action, is added to the existing component, not a copy).

## Document preview chrome (feature widgets, not shared)

`DocumentPreviewBar` (close at start, name + type centred, delete at end), `DocumentPreviewFooter`
(type · date, Replace), `PdfPagePill`. They live in `features/documents/presentation/widgets/`.
