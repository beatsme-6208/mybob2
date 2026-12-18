# Examiner Fee Rate Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> Provenance: copy+adapt of the S448 documentation set (448_Examiner_Fee_Rate_Enquiry\SXM657); S-No metadata updated 448 -> 489.

---

## About This Document

This document describes the business capabilities delivered by the Examiner Fee Rate
Enquiry module (S489, SXM657CL / SXM657) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme. Acceptance criteria
are traceable to the staged source code.

---

## Metadata

| Field | Value |
|---|---|
| Module | Examiner Fee Rate Enquiry (S489) |
| Primary Program | SXM657 |
| Controller | SXM657CL |
| Menu | Music School Administration -- Examination (option number not confirmed from source) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination administration users, Finance users reviewing examiner fees |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM657CL.CLP, SXM657.RPG, SXM657FM.DSPF (staged) |

---

## Story Map Overview

The 4 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Launch | US-001 | Secure entry via the School User check |
| Epic 2: Finding and Reviewing Fee Rates | US-002, US-003 | Browsing, status filtering, and detail viewing |
| Epic 3: Integration | US-004 | Returning a selection to a calling program |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option number not confirmed from source) | SXM657CL |

---

## Epic 1: Access and Launch

### US-001 | Secure Access to the Examiner Fee Rate Enquiry

**As a** Examination Administration user,
**I want to** have my School User registration verified before the enquiry opens,
**so that** only authorised users can review examiner fee information.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM657CL, then the controller
  retrieves my user profile and calls the School User authentication check (SGM580) with
  program name 'SXM657' and minimum access level 1.
- Given my registration passes (result 'OK'), then SXM657 is called with grade 0,
  effective date 0, and flag 'I' (enquiry mode) and the screen opens.
- Given my registration fails, then the program ends silently and I return to the menu
  with no screen shown.
- Given the access level: it is hardcoded at 1 in the controller; changing it requires a
  source change.

**Business Rules Covered:** BR-001 (School User authentication required)

---

## Epic 2: Finding and Reviewing Fee Rates

### US-002 | Browse Examiner Fee Rates with Status Filtering and a Starting Grade

**As a** Examination Administration user,
**I want to** page through examiner fee rates per exam grade and filter them by record
status,
**so that** I can review currently effective, future, and expired fee rates separately.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the list is displayed: each row shows the Grade (name), the Grade Description,
  the fee-rate Start Date, End Date, the Examiner Fee Rate amount ($ format), and the
  Rate Type.
- Given I enter a starting Exam Grade code and press Enter: the resolved numeric grade
  number is displayed beside the entry field and the list is positioned at that grade;
  an unknown or blank code simply starts the list from the beginning (no error).
- Given I enter status A and press Enter: only currently effective fee rates are shown
  (start date on or before today AND end date on or after today; an open-ended end date
  counts as effective indefinitely).
- Given I enter status I and press Enter: only fee rates that are NOT currently
  effective (future or expired) are shown.
- Given I leave the status blank and press Enter: all fee rates are shown.
- Given I enter any other status value: the message "Please key in A=Active,
  I-Inactive or Blank only !" is shown.
- Given the list load: the program reads grades in order from the positioned start and
  lists every qualifying fee-rate record of each grade in a single pass (subfile page
  size 13 rows).

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006, BR-008, BR-009

### US-003 | View the Detail of One Fee-Rate Record

**As a** Examination Administration user,
**I want to** open a full detail view of one fee-rate record,
**so that** I can see the fee type description and the complete create/update audit
trail.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type 'I' in the Sel column of a row and press Enter: the Examiner Fee Rate
  Detail screen (SCRN4) opens.
- Given the detail screen: it shows the Exam Grade code and name/description, the Fee
  Rate Start and End Dates, the Examiner Fee Rate amount, the Fee Rate Type with its
  description (from business table SXFTYP), the Create By (user name) with date and
  time, and the Update By (user name) with date and time.
- Given I press Cmd01 on the detail screen: I return to the list screen.

**Business Rules Covered:** BR-007

---

## Epic 3: Integration

### US-004 | Return a Selected Fee Rate to a Calling Program

**As a** Maintenance-program user (indirect),
**I want to** pick a fee-rate row so the calling program receives the grade number and
the fee-rate effective date,
**so that** the calling maintenance screen can continue with the picked rate.

**Priority:** P2 -- Nice to Have | **Confidence:** Medium (the calling program is not
identified in the staged source)

#### Acceptance Criteria

- Given the program was called in maintenance mode (flag 'M'), when the 'X - Sel Rec'
  key is shown and I type 'X' on a row: the program copies that row's grade number and
  fee-rate effective date into its parameter fields and ends, returning the pick to the
  caller.
- Given the menu path (flag 'I'): the 'X' key is hidden and this path cannot be
  triggered.
- Given the identity of the calling maintenance program: Unable to determine from source
  code (no caller is staged).

**Business Rules Covered:** BR-002

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| File definitions missing | SXMERF, SGMGRD, SGMGRDL1 definitions are not staged; full layouts are unknown. | US-002, US-003 |
| Maintenance-mode caller unknown | The 'M' selection-return mode exists but no caller is staged. | US-004 |
| Single-pass load | The load routine has no explicit row cap; paging behaviour beyond one pass is unclear. | US-002 |
| Hardcoded access level | MINLVL=1 is fixed in the controller source. | US-001 |

---

## Considerations for Modernisation

1. Recover SXMERF, SGMGRD, and SGMGRDL1 definitions before migration.
2. Identify the maintenance-mode caller of the 'M' selection-return path.
3. Add explicit page-at-a-time retrieval for large fee tables.
4. Make the access level configurable instead of hardcoding MINLVL=1.
5. Replace open-ended-zero dates with explicit nullable end dates.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SXM657_Examiner_Fee_Rate_Enquiry\ (SXM657CL.CLP, SXM657.RPG, SXM657FM.DSPF)*
