# Contract: `release-audit.md`

## Layout

1. **Header**: version, date, the release candidate (commit, build numbers), sign-off lines (FR-009):
   `iOS: Maro, YYYY-MM-DD` and `Android: Maro, YYYY-MM-DD` (empty until signed).
2. **Summary**: counts by status; the list of `open-blocks` items (must be empty to submit).
3. **Items**: one table per area, columns as in [data-model.md](../data-model.md#release-audit-item-release-auditmd-one-table-row):
   `id | source | description | owner | status | evidence | signoff`.
4. **Known limitations in 1.0**: every `accepted` item's one sentence (FR-007).
5. **Store rule re-check** (FR-029): each rule from research R1, checked on the submission date,
   with the source URL and the result.

## Checks

- `tool/check_provisional_audit.dart`: collects every `PROVISIONAL` (case-insensitive) mark in
  `lib/`, `ios/`, `android/`, `test/fixtures/` (excluding generated files) and fails unless each file
  is named in an item. Run locally, in `ci.yml` (no secrets) and in the release workflow's `prepare`.
- A row with `status = accepted` and an empty `signoff` fails the same tool.
- Submission happens only when the summary shows zero `open-blocks` and both sign-off lines are
  dated.

## Seed

The spec's "Release audit seed" plus: the 62 PROVISIONAL marks (grouped per item), the code audit of
2026-12-15 (debug signing, empty-DSN refusal, biometric permissions, native Sentry ids, sessions,
prod Google client missing, navy launch screen, icons without monochrome/dark/tinted), the stale
documents (004–006 blockers that §15 cleared; 008's two R2 marks), the free-plan residual risk, the
ITMS-90111 check, the 16 KB check, R8 shrinking, Xcode 26.6, the year-end encryption report
(Abeer's call), third-party content rights, and the EU trader declaration.
