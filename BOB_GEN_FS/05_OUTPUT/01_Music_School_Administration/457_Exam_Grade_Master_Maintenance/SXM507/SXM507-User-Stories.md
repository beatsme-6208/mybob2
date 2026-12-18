# Exam Grade Master Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Grade Master
Maintenance module (SXM507CL/SXM507) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Grade Master Maintenance |
| Primary Program | SXM507 |
| Controller | SXM507CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM507CL.CLP, SXM507.RPG, SXM507FM.DSPF (staged) |

---

## Story Map Overview

The 8 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Locating Grade Records | US-002, US-003 | Lookup, search helpers, and record stepping |
| Epic 3: Maintaining Grade Records | US-004, US-005 | Add and update |
| Epic 4: Applicant Type | US-006 | Applicant type with list help and description |
| Epic 5: Print and Lifecycle Notes | US-007, US-008 | Listing print and the removed delete |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
controller performs the School User security check described in US-001 before the screen
opens.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM507CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Grade Maintenance

**As a** School administration user,
**I want to** be sure that only authorised staff can open the examination grade
maintenance,
**so that** exam grade definitions can only be changed by authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users with
  a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the controller passes the
  resolved internal user number to the program and the header screen opens.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given a user saves a record, then the record is stamped with that user's internal
  number as creation-by (new) or update-by (existing/update), and the user's name (from
  the School User master) is displayed in the audit section.

**Business Rules Covered:** BR-001, BR-002

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (Green-screen titles: 'SXM507-1' header screen, 'SXM507-2' detail screen.)

---

## Epic 2: Locating Grade Records

---

### US-002 | Locate a Grade Record by Grade Code

**As a** Exam administration user,
**I want to** locate a grade record by typing its Exam Grade Code,
**so that** I can view and maintain that record.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a grade code and press Enter (or Cmd07), then the module chains the grade
  file: when the record exists the detail screen opens with the record's description,
  exam information, applicant type, and audit information loaded.
- Given the grade code is blank, then "Exam Grade Code must not be blank !" is shown and
  the field is highlighted.
- Given the grade code has no record, then the DEV500 prompt ("Determine who is using
  Exam Grade before pressing Cmd 05 10") is shown; answering '1' returns to the header,
  any other answer re-checks and re-prompts.
- Given I press Roll-Up or Roll-Down, then the module steps to the next / previous grade
  record and refreshes the header fields.

**Business Rules Covered:** BR-003, BR-004, BR-014

#### User Interface

Header screen (SCRN1): 'Exam Grade Code.:' input (8 chars, row 9 col 30) with resolved
grade number (6-digit zero-edited, row 10 col 30) and grade description (40 chars, row 9
col 39). Error line at row 19 col 11 (red).

---

### US-003 | Search Helpers for Grade Code and Exam Code

**As a** Exam administration user,
**I want to** search for grade codes and examination codes instead of remembering codes,
**so that** I can find the right record quickly.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd03 on the header screen, then companion program SXM508 (Examination
  Grade Master Search) is called and returns a grade code; when a code is returned the
  record is loaded (add flag cleared) and the detail screen opens; a blank return clears
  the description and returns to the header.
- Given I press Cmd02 on the detail screen, then companion program SXM505 (Examination
  Short Name Search) is called with the current exam code and returns one; the exam
  number and name are then resolved from the Examination Master logical file (blank when
  not found).
- Given the companion programs' internal behaviour: Unable to determine from source code
  (neither SXM508 nor SXM505 is staged).

**Business Rules Covered:** BR-005, BR-015

#### User Interface

'Cmd 03 = Srch Exam Grade Code' (row 22, col 28 on SCRN1); 'Cmd 02 = Srch Exam Code'
(row 22, col 28 on SCRN2).

---

## Epic 3: Maintaining Grade Records

---

### US-004 | Add a New Grade Record

**As a** Exam administration user,
**I want to** add a new examination grade record,
**so that** new grades can be configured for examinations.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 on the header screen, then all fields are cleared, add mode is set
  (the grade short name becomes editable), and the detail screen opens.
- Given I fill the detail fields (grade short name, description, examination code,
  applicant type) and press Cmd07, then the fields are validated (description required,
  exam code required and must exist in the Examination Master, applicant type required).
- Given a record already exists for the entered grade code in add mode, then "Exam Grade
  Number is already exist, <ADD> is not allowed !" is shown and nothing is saved.
- Given validation passes, then the numeric grade number is auto-assigned as the last
  record's number + 1 (1000 when the file is empty), a new record is written with
  creation and update audit stamps, add mode is cleared, and the module returns to the
  header screen.

**Business Rules Covered:** BR-007, BR-008, BR-010, BR-011, BR-012

#### User Interface

Detail screen (SCRN2) in add mode: input-capable grade short name (row 5 col 29), grade
description (row 7 col 29), examination code (row 9 col 29), applicant type (row 11 col
29). 'Cmd 09 = Add' on the header screen (row 22, col 63).

---

### US-005 | Update an Existing Grade Record

**As a** Exam administration user,
**I want to** update an existing grade record's description and applicant type,
**so that** grade definitions can be corrected over time.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a record is loaded (via header Enter/Cmd07 or grade search Cmd03), then I can
  change the grade description and applicant type; the grade short name is protected
  outside add mode.
- Given I press Cmd07, then the fields are validated and, if valid, the existing record
  is UPDATED with my user number, the current screen date, and the current time as the
  update stamp.
- Given I press Cmd01, then the module returns to the header screen WITHOUT saving.
- Given I look for a delete function, then none exists: it was removed on 30/07/2012
  (documented in US-008).

**Business Rules Covered:** BR-003, BR-008, BR-012, BR-013

#### User Interface

Detail screen shows read-only creation info (Creation By / Date / Time) and update info
(Updated By / Date / Time), each resolved with user names from the School User master.

---

## Epic 4: Applicant Type

---

### US-006 | Pick the Applicant Type with List Help

**As a** Exam administration user,
**I want to** see the valid applicant type values and their descriptions,
**so that** I pick a valid type without guessing codes.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I type '?' in the Applicant Type field (or leave it blank with a previous valid
  value), then the module calls TBLF03 for table 'SXMTYP' and fills the field with a
  valid value (or keeps the previously seen valid value).
- Given the applicant type holds a value, then the description is looked up from the
  Table Field file (table name 'SXMTYP') and displayed beside the field.
- Given the applicant type is blank at save, then "Applicant Type must not be blank !"
  is shown and the field is highlighted.
- Given TBLF03/TBLF04's internal behaviour: not analysed here (shared MMSRC utilities).

**Business Rules Covered:** BR-009

#### User Interface

'Applicant Type.....:' input (1 char, row 11 col 29) with a red '?' list-help marker
(row 11, col 31) and the description output beside it (row 11, col 33).

---

## Epic 5: Print and Lifecycle Notes

---

### US-007 | Print the Grade Listing

**As a** Exam administration user,
**I want to** print the examination grade listing,
**so that** I have a paper copy for reference.

**Priority:** P2 -- Could Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd05 on the header screen, then the batch print utility SBMPGM is
  called with program name 'SXM509' and the grade listing is submitted as a batch print
  job.
- Given the print program's layout and content: Unable to determine from source code
  (SXM509 is not staged).

**Business Rules Covered:** BR-006

#### User Interface

'Cmd 05 = Print' at header screen row 23, col 2.

---

### US-008 | Note the Removed Delete Function

**As a** Exam administration user,
**I want to** know that grade records cannot be deleted from this screen,
**so that** I do not look for a delete key that no longer works.

**Priority:** P2 -- Could Have | **Confidence:** High

#### Acceptance Criteria

- Given the module header, then the modification record states "Remove DELETE function"
  dated 30/07/2012.
- Given the source, then the Cmd24 delete handler is commented out and the display file
  (changed 2012-07-30) no longer declares CF24 on either screen.
- Given any screen, then no delete key or delete path exists.

**Business Rules Covered:** BR-013

#### User Interface

No delete label appears on either screen.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Companion programs not staged | SXM508, SXM505, SXM509 are not in staging; search and print behaviour cannot be documented beyond the call contract. | US-003, US-007 |
| File definitions not staged | SGMGRD, SGMGRDL1, SGMEXM, SGMEXML1 layouts are inferred from usage only. | US-002, US-004, US-005 |
| Dead validation block | The intended "Exam Grade Code is not exist" check (ERR,7) is bypassed by an unconditional jump; non-existent codes hit the DEV500 prompt loop instead. | US-002 |
| Auto-assign grade number | Grade number = last record + 1 (1000 on empty file); no collision protection for concurrent adds. | US-004 |
| CF04 declared without a handler | SCRN2 declares Cmd04 but no code handles it. | US-005 |

---

## Considerations for Modernisation

1. **Repair or remove the dead validation block** so the intended behaviour is explicit.
2. **Recover SXM508, SXM505, SXM509 and the file definitions** from the live system.
3. **Replace the DEV500 prompt loop** with a proper "record not found" message.
4. **Use a sequence object for the auto-assigned grade number.**
5. **Remove dead declarations** (ERR,9, CF04, commented-out delete block).
6. **Replace shared utilities** (DATE10, DAT507, SBMPGM, DEV500, TBLF03/TBLF04) with
   native handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM507_Exam_Grade_Master_Maintenance\SXM507FM.DSPF*