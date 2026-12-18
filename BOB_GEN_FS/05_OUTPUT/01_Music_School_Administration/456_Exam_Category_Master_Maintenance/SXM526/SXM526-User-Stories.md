# Exam Category Master Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Category Master
Maintenance module (SXM526CL/SXM526) from the perspective of the people who use it.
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
| Module | Exam Category Master Maintenance |
| Primary Program | SXM526 |
| Controller | SXM526CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM526CL.CLP, SXM526.RPG, SXM526FM.DSPF (staged) |

---

## Story Map Overview

The 8 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Locating Category Records | US-002, US-003 | Lookup, search helpers, and record stepping |
| Epic 3: Maintaining Category Records | US-004, US-005 | Add and update |
| Epic 4: Policy Control | US-006 | The one-default-category rule |
| Epic 5: Delete and Print | US-007, US-008 | Deletion and the category listing |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
controller performs the School User security check described in US-001 before the screen
opens.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM526CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Category Maintenance

**As a** School administration user,
**I want to** be sure that only authorised staff can open the examination category
maintenance,
**so that** exam policy settings can only be changed by authorised staff.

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
  number as creation-by (new) or update-by (existing), and the user's name (from the
  School User master) is displayed in the audit section.

**Business Rules Covered:** BR-001, BR-002

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (Green-screen titles: 'SXM526-1' header screen, 'SXM526-2' detail screen.)

---

## Epic 2: Locating Category Records

---

### US-002 | Locate a Category Record by Examination Code and Category Code

**As a** Exam administration user,
**I want to** locate a category record by typing its examination code and category code,
**so that** I can view and maintain that record.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an examination code and a category code and press Cmd07, then the system
  validates: blank exam code is rejected; an exam code not in the Examination Master
  shows "Exam Code not exist, please check !"; a blank category code shows "Category
  Code must not be blank !"; and a category code with no record shows "Examination
  Category Record not exist, please check !".
- Given all codes are valid and the record exists, then the detail screen opens with the
  record's description, flags, status, and audit information loaded.
- Given a blank exam code is entered, then the error line shows the ERR,7 text
  ("Exam Category Record already exist,<ADD> not Allowed !") -- a source quirk documented
  in BR-004.
- Given I press Roll-Up or Roll-Down, then the module steps to the next / previous
  category record and refreshes the header fields.

**Business Rules Covered:** BR-003, BR-004, BR-014

#### User Interface

Header screen (SCRN1): 'Examination Code:' input (8 chars, row 9 col 30) with resolved
exam number (6-digit zero-edited, row 10 col 30) and exam name (40 chars, row 9 col 39);
'Category Code...' input (2 chars, row 12 col 30) with category description output (40
chars, row 12 col 33). Error line at row 19 col 11 (red).

---

### US-003 | Search Helpers for Exam Code and Category

**As a** Exam administration user,
**I want to** search for examination codes and categories instead of remembering codes,
**so that** I can find the right record quickly.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd02 on the header screen, then companion program SXM527 (Examination
  Category Search) is called and returns an exam code and category code; when the code is
  returned the record is loaded and the detail screen opens; a blank return resets the
  header fields; a record not found shows the ERR,5 text (source quirk).
- Given I press Cmd03 on either screen, then companion program SXM505 (Examination Master
  Search) is called and returns an exam code; the exam number and name are resolved from
  the Examination Master, or "Exam Code not exist, please check !" is shown.
- Given the companion programs' internal behaviour: Unable to determine from source code
  (neither SXM527 nor SXM505 is staged).

**Business Rules Covered:** BR-005, BR-006

#### User Interface

'Cmd 02 = Srch Exam Category' (row 22, col 22) and 'Cmd 03 = Srch Exam Code' (row 22,
col 57 on SCRN1; row 22, col 32 on SCRN2).

---

## Epic 3: Maintaining Category Records

---

### US-004 | Add a New Category Record

**As a** Exam administration user,
**I want to** add a new examination category record,
**so that** new exam categories can be configured.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 on the header screen, then all fields are cleared and the detail
  screen opens in add mode.
- Given I fill the detail fields (category description, default flag, re-take flag,
  all-subjects flag, status A/I) and press Cmd07, then the flags are validated (Y/N and
  A/I) and a duplicate check runs: if a record already exists for the same exam number +
  category code, "Exam Category Record already exist,<ADD> not Allowed !" is shown and
  nothing is saved.
- Given validation passes, then a new record is written with creation and update audit
  stamps (current date, time, and my user number), and the module returns to the header
  screen.

**Business Rules Covered:** BR-008, BR-009, BR-010, BR-012

#### User Interface

Detail screen (SCRN2) in add mode: input-capable fields for category code, description,
default flag, re-take flag, all-subjects flag, and status. 'Cmd 09 = Add Rec' on the
header screen (row 23, col 41).

---

### US-005 | Update an Existing Category Record

**As a** Exam administration user,
**I want to** update an existing category record's description, flags, and status,
**so that** exam policy can be corrected over time.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a record is loaded (via header Cmd07 or category search Cmd02), then I can change
  the category description, default flag, re-take flag, all-subjects flag, and status;
  the category code and status fields are protected outside add mode.
- Given I press Cmd07, then the fields are validated and, if valid, the existing record
  is UPDATED with my user number, the current screen date, and the current time as the
  update stamp.
- Given I press Cmd01, then the module returns to the header screen WITHOUT saving.

**Business Rules Covered:** BR-003, BR-009, BR-012, BR-015

#### User Interface

Detail screen shows read-only creation info (Creation By / Date / Time) and update info
(Updated By / Date / Time), each resolved with user names from the School User master.

---

## Epic 4: Policy Control

---

### US-006 | Enforce the One-Default-Category Rule

**As a** Exam administration user,
**I want to** the system to prevent two default categories for the same examination,
**so that** exam records always have exactly one unambiguous default category.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I set the Default Category flag to 'Y' and press Cmd07, then the system scans the
  category records for the same examination carrying the default flag.
- Given another category record for the same examination already carries the default
  flag, then the save is rejected with "There is another Default Category Code exist,
  please check!" and the default-flag field is highlighted.
- Given no other default category exists (or only this record itself), then the save
  proceeds.
- Given the default flag is 'N', then no uniqueness scan runs.

**Business Rules Covered:** BR-011

#### User Interface

'Default Category Cd?:' field with hint "( Y=Default, N=Otherwise )" at row 9.

---

## Epic 5: Delete and Print

---

### US-007 | Delete a Category Record

**As a** Exam administration user,
**I want to** delete an obsolete category record,
**so that** the category master stays clean.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a record is loaded on the detail screen and I press Cmd24, then, if the record
  exists, it is deleted immediately and the module returns to the header screen.
- Given no confirmation prompt exists: deletion is immediate and irreversible from this
  screen (documented risk).

**Business Rules Covered:** BR-013

#### User Interface

'Cmd 24 = Delete' at SCRN2 row 23, col 65 (pink).

---

### US-008 | Print the Category Listing

**As a** Exam administration user,
**I want to** print the examination category listing,
**so that** I have a paper copy for reference.

**Priority:** P2 -- Could Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd05 on the header screen, then the batch print utility SBMPGM is
  called with program name 'SXM528' and the category listing is submitted as a batch
  print job.
- Given the print program's layout and content: Unable to determine from source code
  (SXM528 is not staged).

**Business Rules Covered:** BR-007

#### User Interface

'Cmd 05 = Print' at header screen row 23, col 2.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Companion programs not staged | SXM527, SXM505, SXM528 are not in staging; search and print behaviour cannot be documented beyond the call contract. | US-003, US-008 |
| File definitions not staged | SXMECA, SXMECAL1, SGMEXM layouts are inferred from usage only. | US-002, US-004, US-005 |
| Error-text mismatches | Blank exam code, category-search miss, and invalid status all show message texts that do not match the field. | US-002, US-003, US-005 |
| Delete has no confirmation | Cmd24 deletes immediately with no prompt and no dependent-data check. | US-007 |
| Dead DEV500 block | The "Determine who is using Exam Category" prompt is effectively unreachable. | US-002 |

---

## Considerations for Modernisation

1. **Fix the error-text mismatches** so messages match the offending field.
2. **Add a confirmation prompt and dependent-data check to delete.**
3. **Recover SXM527, SXM505, SXM528 and the file definitions** from the live system.
4. **Merge header + detail into one grid** for a modern maintenance UI.
5. **Remove dead code** (DEV500 block, unused ERR,8) when re-implementing.
6. **Replace shared utilities** (DATE10, DAT507, SBMPGM) with native handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM526_Exam_Category_Master_Maintenance\SXM526FM.DSPF*