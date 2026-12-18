# Examiner Fee Rate Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Examiner Fee Rate
Maintenance module (S493, SXM659CL / SXM659) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme. Acceptance
criteria are traceable to the staged source code.

---

## Metadata

| Field | Value |
|---|---|
| Module | Examiner Fee Rate Maintenance (S493) |
| Primary Program | SXM659 |
| Controller | SXM659CL |
| Menu | Music School Administration -- Examination (option number not confirmed from source) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination administration users, Finance users maintaining examiner fees |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM659CL.CLP, SXM659.RPG, SXM659FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Launch | US-001 | Secure entry via the School User check |
| Epic 2: Finding Fee Rates | US-002 | Search screens, grade search, roll-key browsing |
| Epic 3: Maintaining Fee Rates | US-003, US-004, US-005 | Change, add, and delete with validation and audit |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option number not confirmed from source) | SXM659CL |

---

## Epic 1: Access and Launch

### US-001 | Secure Access to the Examiner Fee Rate Maintenance

**As a** Examination Administration user,
**I want to** have my School User registration verified before the maintenance screen
opens,
**so that** only authorised users can change examiner fee data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM659CL, then the controller
  retrieves my user profile and calls the School User authentication check (SGM580) with
  program name 'SXM659' and minimum access level 1.
- Given my registration passes (result 'OK'), then SXM659 is called and the search
  screen (SCRN1) opens.
- Given my registration fails, then the program ends silently and I return to the menu
  with no screen shown.
- Given the access level: it is hardcoded at 1 in the controller; changing it requires a
  source change.

**Business Rules Covered:** BR-001

---

## Epic 2: Finding Fee Rates

### US-002 | Locate an Existing Fee Rate

**As a** Examination Administration user,
**I want to** find the fee-rate record I want to work on using several helpers,
**so that** I can reach it without knowing exact file keys.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an Exam Grade Code and a Rate Start Date on the search screen and press Cmd07 (Accept): the program validates the grade code (must not be blank, must exist), validates
  the date, and requires the fee-rate record to exist; on success the detail screen
  opens in change mode.
- Given I press Cmd03: the Examiner Fee Rate search screen (SXM657, maintenance mode)
  opens; picking a row returns its grade number and effective date and the detail screen
  opens on that record; cancelling returns me to the search screen.
- Given I press Cmd04: the Exam Grade search screen (SXM508) opens; picking a grade
  fills the grade name, description, and resolved grade number on the search screen.
- Given I press the Roll up or Roll down key: the search screen steps to the previous /
  next fee-rate record in file order, wrapping at the ends, and shows that record's
  grade and start date.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-013, BR-014

---

## Epic 3: Maintaining Fee Rates

### US-003 | Change an Existing Fee Rate

**As a** Examination Administration user,
**I want to** change the fee amount, end date, or type of an existing fee rate,
**so that** examiner fees stay current.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a record is loaded in change mode: the Exam Grade Code is protected (cannot be
  re-keyed); the End Date is protected unless the record is future-dated or still
  open/active.
- Given I change values and press Cmd07 (Accept): the program re-validates grade,
  dates, end-date ordering, type, and amount, then UPDATES the record.
- Given the save succeeds: Updated By is stamped with my user number (from the Menu
  User Profile), Updated Date with the current system date, Updated Time with the
  current system time; the screen clears and returns to the search screen.
- Given any validation fails: an error message is shown and the record is not saved.

**Business Rules Covered:** BR-002, BR-004, BR-005, BR-006, BR-008, BR-009, BR-010, BR-012

### US-004 | Add a New Fee Rate with Clash Protection

**As a** Examination Administration user,
**I want to** start a new fee rate for a grade with protection against overlaps,
**so that** a grade never carries two conflicting active fee rates.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 on the search screen: all fields (grade, dates, amount, type,
  audit) are cleared and the detail screen opens in Add mode with the grade code
  enterable.
- Given I complete the fields and press Cmd07: the program validates grade existence,
  date validity, end-date ordering, type (with '?' help from business table SXFTYP),
  and a non-zero amount.
- Given Add mode: the program scans the grade's existing records and rejects the add
  when an open-ended record exists ("Active Examiner Fee Rate record exist.") or when
  the new date range clashes with an existing record ("New Examiner Fee Rate record
  clash with existing rec."). An open end date is treated as 99999999.
- Given the save succeeds: a new record is written with full Created By/Date/Time and
  Updated By/Date/Time audit stamps; the screen clears and returns to the search screen.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005, BR-006, BR-007, BR-008, BR-009, BR-010

### US-005 | Delete a Future-Dated Fee Rate

**As a** Examination Administration user,
**I want to** delete a fee rate that has not started yet,
**so that** wrongly keyed future rates do not affect payment.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a loaded record whose effective date is after today: the Cmd24 (Delete) key is
  offered on the detail screen.
- Given I press Cmd24: the program chains the record and deletes it (its stored
  effective date is greater than today), then returns to the search screen.
- Given a record effective today or earlier: the delete key is not active and nothing
  is deleted.

**Business Rules Covered:** BR-011, BR-012

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| File definitions missing | SXMERF and SGMGRD definitions are not staged; full layouts are unknown. | US-002, US-003 |
| Clash scan is Add-mode only | Editing an existing record's dates does not re-run the clash scan. | US-003, US-004 |
| Past end dates accepted | The 2016 change removed the "end date must be current or future" check. | US-003 |
| Delete guard | Only future-dated records can be deleted through this module. | US-005 |
| User number defaults to 0 | Saves are stamped with user number 0 when the profile is missing from MENUPRF. | US-003, US-004 |

---

## Considerations for Modernisation

1. Recover SXMERF and SGMGRD definitions before migration.
2. Run the clash scan on edits too, or make overlap checking a database constraint.
3. Restore an explicit end-date policy (the 2016 removal was undocumented).
4. Make the access level configurable instead of hardcoding MINLVL=1.
5. Replace open-ended-zero dates with explicit nullable end dates.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SXM659_Examiner_Fee_Rate_Maintenance\ (SXM659CL.CLP, SXM659.RPG, SXM659FM.DSPF)*
*Provenance: copy+adapt of the S466 doc set (SXM659); S-No metadata updated 466 -> 493.*
