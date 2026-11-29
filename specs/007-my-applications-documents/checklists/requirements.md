# Specification Quality Checklist: My Applications & My Documents

**Purpose**: Validate specification completeness and quality before proceeding to planning
**Created**: 2026-11-25
**Feature**: [spec.md](../spec.md)

## Content Quality

- [x] No implementation details (languages, frameworks, APIs)
- [x] Focused on user value and business needs
- [x] Written for non-technical stakeholders
- [x] All mandatory sections completed

## Requirement Completeness

- [x] No [NEEDS CLARIFICATION] markers remain
- [x] Requirements are testable and unambiguous
- [x] Success criteria are measurable
- [x] Success criteria are technology-agnostic (no implementation details)
- [x] All acceptance scenarios are defined
- [x] Edge cases are identified
- [x] Scope is clearly bounded
- [x] Dependencies and assumptions identified

## Feature Readiness

- [x] All functional requirements have clear acceptance criteria
- [x] User scenarios cover primary flows
- [x] Feature meets measurable outcomes defined in Success Criteria
- [x] No implementation details leak into specification

## Notes

- The three open questions (documents endpoints, the size limit, prod gating) were answered by
  Maro during specify (2026-11-25) and are recorded in the spec's Clarifications.
- The spec names server capabilities ("the documents endpoints", "the delete endpoint") only in
  Clarifications and Dependencies, as specs 005 and 006 do, because CLAUDE.md §5 makes captured
  replies a precondition; no paths, packages or classes appear in it.
- Still open, and listed as Dependencies rather than markers: the delete endpoint (backend, during
  this spec) and the preview's download (requested from the backend; PROVISIONAL). The "isn't
  mine" case was captured on 2026-11-25 (404, as a missing id). The CLAUDE.md §1/§5/§15
  amendments are done (v1.16, 2026-11-25).
- Second pass (2026-11-25), after review: the image-size rule was made consistent (images always
  reduced under 5 MB or rejected as "can't use this file"; only PDFs meet the 15 MB "too big"
  case), backgrounding the app during an upload was added (FR-017, Edge Cases), the CLAUDE.md
  amendments are worded as pending Maro's approval, and SC-001 excludes the server's cold start.
  All items pass after it. Maro approved and CLAUDE.md v1.16 was applied the same day; the spec
  now cites it.
- Third pass (2026-11-25, plan, after the captures): one file per type, User Story 10 (documents
  before applying, FR-023a–c, SC-010), the PROVISIONAL preview, no size, and the superseded
  "Already uploaded" answer were added. Re-checked: every item still passes; the PROVISIONAL and
  waiting items are named as dependencies, not guessed.
- Deviations from the frames, by decision: "5 MB" copy → "15 MB"; MA.2's "Your details" hidden
  until the server returns per-application details; no status elements; no size; the Attachment
  group holds one file.
- Fourth pass (2026-11-29, after Maro's decision on up to 10 attachments and the backend's delivered
  delete and download): the spec briefly carried one `[NEEDS CLARIFICATION]` (a duplicate attachment
  after a reply lost in transit). Maro answered the same day (check the list before an attachment
  Retry, FR-018d; D.5's limit reason has no Retry), so **no markers remain again** and the item
  "No [NEEDS CLARIFICATION] markers remain" passes. Everything else was re-checked: the new stories, FRs (FR-018a to
  FR-018c, FR-023), entities and SC-011 are testable; the spec names no path, class or package
  (the delete and the download appear only as "the delete" and "the download of one file", with
  paths kept in plan, research and contracts); "Scope is clearly bounded" still holds. The
  "Success criteria are technology-agnostic" and "no implementation details" items still pass.
