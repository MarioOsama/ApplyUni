# Specification Quality Checklist: Profile, settings, contact us, account deletion & Google/Apple sign-in

**Purpose**: Validate specification completeness and quality before proceeding to planning
**Created**: 2026-12-08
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

- Clarify (2026-12-08): 5 questions answered (FR-038 kept per account across sign-outs; FR-013
  "Link it instead"; A.4 after a provider sign-up; spec 003's wait on all password screens;
  FR-052a guest contact fallback). Re-validated: all items still pass.
- Iteration 2 (2026-12-08): both markers answered by Maro and written into the spec (FR-054
  country and number only; FR-030 AD.5b step); budget raised (links ≤ 5, provider sign-ins ≤ 8).
  All items pass.
- Iteration 1 (2026-12-08): two markers remained, asked to Maro with the spec:
  - FR-054: the advisor's name, or only the country, in the WhatsApp and call sheets
  - FR-030: withdrawing Apple's authorization for a password account linked to Apple
- Iteration 1 review fixes: AD.5 with the wrong provider account (US4 5a, FR-027); FR-059 marked
  PROVISIONAL, with its capture dependency; defaults Maro hasn't seen moved into Assumptions; the
  stale deletion README noted.
- Kept on purpose, as in specs 003–008:
  - Design Sources names the export files (the house rule for frames).
  - Dependencies names the two Firebase projects and the Apple Developer account, because they
    are setup outside the app that blocks release.
  - The spec names no packages, classes, endpoints or code paths.
- FR numbers were made contiguous after drafting (FR-001–FR-063); cross-references were checked.
- Frames that don't exist yet: A.23 (link an existing account), ST.9/ST.10 (WhatsApp and call
  sheets) AD.5b (Apple step after the password) and CT.9 (guest contact form when sending needs an
  account, added in clarify). Claude draws them from the design tokens for Maro's review (CLAUDE.md §8, v1.12). They
  are recorded in the plan's Complexity Tracking.
