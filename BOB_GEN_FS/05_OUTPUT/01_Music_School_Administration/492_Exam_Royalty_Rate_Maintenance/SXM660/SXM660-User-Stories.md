# Exam Royalty Rate Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Royalty Rate
Maintenance module (S492, SXM660CL / SXM660) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme. Acceptance
criteria are traceable to the staged source code.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Royalty Rate Maintenance (S492) |
| Primary Program | SXM660 |
| Controller | SXM660CL |
| Menu | Music School Administration -- Examination (option number not confirmed from source) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination administration users, Finance users maintaining exam royalties |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM660CL.CLP, SXM660.RPG, SXM660FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Launch | US-001 | Secure entry via the School User check |
| Epic 2: Finding Royalty Rates | US-002 | Search screens, grade search, roll-key browsing |
| Epic 3: Maintaining Royalty Rates | US-003, US-004, US-005 | Change, add, and delete with validation and audit |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option number not confirmed from source) | SXM660CL |

---

## Epic 1: Access and Launch

### US-001 | Secure Access to the Exam Royalty Rate Maintenance

**As a** Examination Administration user,
**I want to** have my School User registration verified before the maintenance screen
opens,
**so that** only authorised users can change royalty data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM660CL, then the controller
  retrieves my user profile and calls the School User authentication check (SGM580) with
  program name 'SXM660' and minimum access level 1.
- Given my registration passes (result 'OK'), then SXM660 is called and the search
  screen (SCRN1) opens.
- Given my registration fails, then the program ends silently and I return to the menu
  with no screen shown.
- Given the access level: hardcoded at 1 in the controller; changing it requires a
  source change.

**Business Rules Covered:** BR-001

---

## Epic 2: Finding Royalty Rates

### US-002 | Locate an Existing Royalty Rate

**As a** Examination Administration user,
**I want to** find the royalty-rate record I want to work on using several helpers,
**so that** I can reach it without knowing exact file keys.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an Exam Grade Code and a Royalty Start Date and press Cmd07 (Accept): grade validated (not blank, exists), date validated, record must exist; on success SCRN2
  opens in change mode.
- Given Cmd03: the Exam Royalty search screen (SXM658, maintenance mode) opens; a pick
  returns grade number + effective date and opens SCRN2; cancel returns to SCRN1.
- Given Cmd04: the Exam Grade search screen (SXM508) opens; a grade pick fills the code,
  description, and resolved grade number.
- Given Roll up / Roll down: SCRN1 steps to the previous / next royalty record in file
  order, wrapping at the ends.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-016, BR-017

---

## Epic 3: Maintaining Royalty Rates

### US-003 | Change an Existing Royalty Rate

**As a** Examination Administration user,
**I want to** change the royalty amount, currency, syllabus, level, type, or end date
of an existing record,
**so that** royalty terms stay current.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given change mode: grade code and start date are protected; end date, syllabus,
  level, type, amount, and currency are protected unless the record is future-dated or
  still open/active.
- Given Cmd07 (Accept): grade, dates, syllabus (table SXYSYL), level (1-15), type
  (table SXYTYP), non-zero amount, and currency are re-validated, then the record is
  UPDATED.
- Given the save succeeds: audit stamped with my user number (from MENUPRF), dates, and
  system time; fields clear and return to SCRN1.
- Given any validation fails: an error message is shown and nothing is saved.

**Business Rules Covered:** BR-002, BR-004, BR-005, BR-006, BR-008, BR-009, BR-010, BR-011, BR-012, BR-013, BR-015

### US-004 | Add a New Royalty Rate with Clash Protection

**As a** Examination Administration user,
**I want to** start a new royalty rate for a grade with protection against overlaps,
**so that** a grade never carries two conflicting active royalty rates.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd09: all fields cleared; SCRN2 opens in Add mode with the grade code
  enterable.
- Given Cmd07: all validations run (grade, dates, end date not in the past, syllabus,
  level, type, amount, currency).
- Given Add mode: the program scans the grade's existing records and rejects the add
  when an open-ended record exists or when the new date range clashes with an existing
  record (open end date treated as 99999999).
- Given the save succeeds: a new record is written with full Created/Updated audit
  stamps; return to SCRN1.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005, BR-006, BR-007, BR-008, BR-009, BR-010, BR-011, BR-012, BR-013

### US-005 | Delete a Future-Dated Royalty Rate

**As a** Examination Administration user,
**I want to** delete a royalty rate that has not started yet,
**so that** wrongly keyed future rates do not affect payment.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a loaded record whose effective date is after today: Cmd24 (Delete) is offered.
- Given Cmd24: the program chains the record and deletes it (stored effective date >
  today), then returns to SCRN1.
- Given a record effective today or earlier: delete is inactive; nothing is deleted.

**Business Rules Covered:** BR-014, BR-015

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| File definitions missing | SXMRYT and SGMGRD definitions are not staged; full layouts unknown. | US-002, US-003 |
| Reused error wording | Several messages say "Examiner Fee ..." on royalty screens. | US-003, US-004 |
| Clash scan is Add-mode only | Editing dates does not re-run the clash scan. | US-003, US-004 |
| Update-date stamp quirk | UPDATE stamps Updated Date from a work field, ADD from the system date. | US-003 |
| Delete guard | Only future-dated records can be deleted through this module. | US-005 |

---

## Considerations for Modernisation

1. Recover SXMRYT and SGMGRD definitions before migration.
2. Correct the reused "Examiner Fee" error texts.
3. Standardise the update-date stamp on both save paths.
4. Run the clash scan on edits too, or make overlap checking a database constraint.
5. Replace open-ended-zero dates with explicit nullable end dates.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SXM660_Exam_Royalty_Rate_Maintenance\ (SXM660CL.CLP, SXM660.RPG, SXM660FM.DSPF)*
*Provenance: copy+adapt of the S467 doc set (SXM660); S-No metadata updated 467 -> 492.*
