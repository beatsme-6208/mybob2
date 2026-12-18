# Exam Royalty Payable Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Royalty Payable
Enquiry module (SXM658CL/SXM658, S No S490; duplicate pair S453) from the perspective of
the people who use it. Stories are written in plain business language, grouped by theme,
so that business stakeholders, product owners, and testers can review them without
needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Royalty Payable Enquiry |
| S No | S490 |
| Primary Program | SXM658 |
| Controller | SXM658CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users, royalty/finance administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM658CL.CLP, SXM658.RPG, SXM658FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Security check and launch |
| Epic 2: Finding Royalty Records | US-002, US-003, US-006 | Status filter, starting point, exit |
| Epic 3: Acting on a Record | US-004, US-005 | Detail view, selection return |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu, and
can also be invoked by calling programs in method mode (flag 'M'). The controller runs
the shared SGM580 security check before launch (see US-001).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM658CL |

---

## Epic 1: Access

---

### US-001 | Reach the Royalty Enquiry Through the Menu Under Security Control

**As a** School administration user,
**I want to** open the Exam Royalty Payable Enquiry from the menu only if I am
authorised,
**so that** royalty information stays protected.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller (SXM658CL) retrieves my
  user profile and calls the shared security program SGM580 with group 'SCH', my user
  id, minimum level 1, and program name 'SXM658'.
- Given the security check fails (cancel code is not 'OK'), then the controller ends
  and the enquiry program is never called.
- Given the security check passes, then the controller calls SXM658 with exam grade
  code 0, effective date 0, and flag 'I' (enquiry mode).
- Given the listing opens, then it shows royalty records with the Record Status filter
  defaulting to 'A' (Active) and the "X - Sel Rec" help hidden (selection disabled in
  menu mode).

**Business Rules Covered:** BR-001, BR-002, BR-003

#### User Interface

Green-screen title: 'Exam Royalty Payable Enquiry' (row 2). DDS record formats SCRN1
(control), SCRN2 (subfile), SCRN3 (overlay), SCRN4 (detail popup).

---

## Epic 2: Finding Royalty Records

---

### US-002 | Browse Royalty Records with a Record-Status Filter

**As a** Exam administration user,
**I want to** list royalty records filtered by their status relative to today,
**so that** I see only the records I care about.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the "Record Status" field is 'A' (Active), then records whose end date is
  earlier than today are hidden (already-ended records); note that future-dated records
  are still listed because the not-yet-started check is commented out in the staged
  source (documented risk).
- Given the field is 'I' (Inactive), then records currently in effect (start date on or
  before today AND end date on or after today) are hidden; only records not currently
  covering today are listed.
- Given the field is blank, then every royalty record is a candidate (All).
- Given the field holds any other character, then the error line shows "Please key in
  A=Active, I-Inactive or Blank only !" and the screen redisplays without reloading.
- Given a record with an open-ended end date (zero), then it is treated as ending
  '99999999' and never expires under the Active filter.
- Given each row, then it shows: grade description, grade number, syllabus character,
  royalty start date and end date (day/month/year), charge type, royalty rate (2
  decimals), and currency.

**Business Rules Covered:** BR-003, BR-004, BR-005

#### User Interface

**Screen:** Exam Royalty Payable Enquiry (SCRN1/SCRN2). Input row 4: "Start from Exam
Grade.:"; row 5: "Record Status.........:" with hint "( A=Active, I=Inactive,
Blank=All - )". Subfile row 9 columns per the row 7-8 headers: Sel / Grade /
Description / Syllabus / Start Date / End Date / Type / Rate / Currency.

---

### US-003 | Start the Listing From a Specific Exam Grade Code

**As a** Exam administration user,
**I want to** start the listing at a known exam grade code,
**so that** I reach the royalty records around it quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a grade code into the "Start from Exam Grade.:" field and press Enter,
  then the listing re-positions at that grade and reloads (change detection); the grade
  number found for the code is displayed next to the input field.
- Given the grade code is blank or unknown, then the listing starts from the first
  grade and the displayed number shows 0; no error is raised.
- Given the listing loads, then it reads grades forward in sequence and, within each
  grade, reads royalty records forward, writing one row per surviving record.
- Given more than 14 records match, then the subfile capacity (14 rows, 13 displayed)
  bounds the load; the staged source codes no page-cap or roll-key handler -- flagged as
  a known gap.

**Business Rules Covered:** BR-006

#### User Interface

The "Start from Exam Grade.:" prompt is at row 4, column 2 with the input field at
column 27 (check-validated); the resolved grade number displays at row 4, column 36.

---

### US-006 | Exit the Module

**As a** Exam administration user,
**I want to** close the module with Cmd01,
**so that** I return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 (Return) on the list screen, then the module ends; nothing is
  returned to any caller (menu mode).
- Given I am inside the detail popup (SCRN4), then Cmd01 closes the popup back to the
  list.

**Business Rules Covered:** BR-010

#### User Interface

'Cmd 01 = Return' is shown at row 24, column 2 of the list screen; 'Cmd 01= Return' at
row 22, column 2 of the detail popup.

---

## Epic 3: Acting on a Record

---

### US-004 | View the Full Detail of a Royalty Record

**As a** Exam administration user,
**I want to** open the complete royalty record for a listed row,
**so that** I can inspect the rate, validity, and audit trail.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key 'I' in the Sel column of a row and press Enter, then the "Exam Royalty
  Payable Detail" popup (screen SXM658-2) opens showing: the royalty start and end
  dates, grade level, syllabus, charge type and its description (when the shared table
  lookup returns a valid entry), royalty rate and currency, and the create/update
  audit trail (creator id, updater id with resolved user names from the staff/user
  file, and create/update date/time).
- Given the grade description cannot be resolved from the grade master, then it is
  shown blank (no error).
- Given the popup's "Exam Grade Code" display field: the staged source moves no value
  into it -- it always shows zero (documented gap; verify against production).
- Given Cmd01 in the popup, then it closes back to the list.
- Given the on-screen help, then it reads "Sel: I - Enquiry" (row 24, column 25).

**Business Rules Covered:** BR-007

#### User Interface

**Screen:** Exam Royalty Payable Detail (SCRN4 overlay, title 'SXM658-2').

---

### US-005 | Select a Royalty Record for the Calling Program

**As a** User of a calling exam program (method mode),
**I want to** pick a royalty record from this enquiry screen,
**so that** the calling program receives the grade number and effective date.

**Priority:** P1 -- Should Have | **Confidence:** Medium (calling programs out of
scope)

#### Acceptance Criteria

- Given the module was invoked with flag 'M' (call-by-method), then the help "X - Sel
  Rec" is visible at row 24, column 43.
- Given I key 'X' in the Sel column of a row and press Enter, then the FIRST marked
  row's exam grade number and effective date are returned through the first two
  parameters and the module ends.
- Given the module was invoked from the menu (flag 'I'), then the 'X' help is hidden
  and any 'X' mark is silently cleared -- selection is disabled.
- Given I press Enter with no marks, then the module simply redisplays the list.

**Business Rules Covered:** BR-002, BR-008

#### User Interface

**Screen:** Exam Royalty Payable Enquiry. Sel column (row 9, column 2) with check
validation; selection help per indicator 11.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Active filter is one-sided | Future-dated records are still listed under 'A' (not-yet-started check commented out, marker 22036). | US-002 |
| Detail grade-code field never populated | YXYGRD shows zero -- no value moved in the staged source. | US-004 |
| Charge-type lookup uses a quoted literal | TBLF04 receives the literal text SXYTYP; the description may never resolve. Verify against production. | US-004 |
| Primary file definitions missing | SXMRYT, SGMGRDL1, SGMGRD not staged; layouts and keys cannot be confirmed. | US-002, US-004 |
| Subfile capacity vs record volume | No page-cap or roll-key handler in staged source despite "Roll Keys to Page" text. | US-003 |
| Method-mode callers unknown | Which programs call SXM658 with flag 'M' is not provable from staged source. | US-005 |

---

## Considerations for Modernisation

1. **Decide the Active-filter intent** (reinstate or remove the 22036 commented
   check).
2. **Fix the charge-type table lookup** (quoted literal vs field value).
3. **Populate or remove the detail-screen grade-code field.**
4. **Add explicit paging** and declare the roll keys the overlay advertises.
5. **Recover the file definitions** (SXMRYT, SGMGRDL1, SGMGRD) from the live system.
6. **Replace shared date utilities** (DAT508, DAT507) with native date handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM658_Exam_Royalty_Payable_Enquiry\SXM658FM.DSPF*
*Provenance: copy+adapt of the S453 document set (S-No 453 -> 490) per rule 10.1, December 2026*
