# Exam Subjects Master Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Subjects Master
Maintenance module (SXM529CL/SXM529) from the perspective of the people who use it.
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
| Module | Exam Subjects Master Maintenance |
| Primary Program | SXM529 |
| Controller | SXM529CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM529CL.CLP, SXM529.RPG, SXM529FM.DSPF (staged) |

---

## Story Map Overview

The 8 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Locating Subject Records | US-002, US-003, US-008 | Lookup, search helper, and record paging |
| Epic 3: Maintaining Subject Records | US-004, US-005, US-006 | Add, update, and protected delete |
| Epic 4: Printing | US-007 | Listing print |
| Epic 5: (reserved) | -- | -- |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
controller performs the School User security check described in US-001 before the screen
opens.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM529CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Subject Maintenance

**As a** School administration user,
**I want to** be sure that only authorised staff can open the examination subject
maintenance,
**so that** exam subject definitions can only be changed by authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users with
  a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the controller passes the
  resolved internal user number to the program and the header screen opens.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given a user saves or creates a record, then the record is stamped with that user's
  internal number as creation-by and update-by, and the users' names (from the School
  User master) are displayed in the audit section.

**Business Rules Covered:** BR-001, BR-002

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (Green-screen titles: 'SXM529-1' header screen, 'SXM529-2' detail screen.)

---

## Epic 2: Locating Subject Records

---

### US-002 | Locate a Subject Record by Subject Code

**As a** Exam administration user,
**I want to** locate a subject record by typing its Subject Code,
**so that** I can view and maintain that record.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a subject code and press Enter, then the module chains the subject master:
  when the record exists it is loaded and the header redisplays with the subject
  description; when it does not exist, "Grade Subject Record not exist, please check !"
  is shown.
- Given the subject code is blank, then "Subject Code must not be blank !" is shown.
- Given the code exists and I press Cmd07 (Accept), then the detail screen opens with
  the description, status, and audit information loaded.
- Given the code has no record and I press Cmd07, then the DEV500 prompt ("Determine who
  is using Grade Subject before pressing Cmd 05") is shown; answering '1' returns to the
  header, any other answer re-checks and re-prompts.

**Business Rules Covered:** BR-003, BR-004

#### User Interface

Header screen (SCRN1): 'Subject Code....:' input (8 chars, row 9 col 30) with resolved
description (40 chars, row 9 col 39, pink). Error line at row 19 col 11 (red).

---

### US-003 | Search Helper for Subject Codes

**As a** Exam administration user,
**I want to** search for subject codes instead of remembering them,
**so that** I can find the right record quickly.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd02 on the header screen, then companion program SXM588 (Exam Subject
  Records Search) is called and returns a subject code; when the code is found in the
  subject master the record is loaded and the detail screen opens; when not found,
  "Subject does not exist, please check !" is shown and the header redisplays; a blank
  return clears the description and returns to the header.
- Given the companion program's internal behaviour: Unable to determine from source code
  (SXM588 is not staged).

**Business Rules Covered:** BR-005

#### User Interface

'Cmd 02 = Srch Subjects' (row 22, col 29 on SCRN1).

---

### US-008 | Page Through Subject Records with the Roll Keys

**As a** Exam administration user,
**I want to** page through the subject records with the roll keys,
**so that** I can browse the master without typing codes.

**Priority:** P2 -- Could Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Roll-Up on the header screen, then the module reads the next subject
  record and refreshes the header (subject code, description).
- Given I press Roll-Down, then the module reads the previous record with the same
  refresh.

**Business Rules Covered:** BR-012

#### User Interface

'Roll keys To Page' label at row 23, col 63 (green); ROLLUP(88) / ROLLDOWN(89) on the
display file.

---

## Epic 3: Maintaining Subject Records

---

### US-004 | Add a New Subject Record

**As a** Exam administration user,
**I want to** add a new examination subject record,
**so that** new subjects can be configured for examinations.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 on the header screen, then all fields are cleared (code,
  description, status, audit), add mode is set (indicator 14), and the detail screen
  opens with the subject code editable.
- Given I fill the description and record status and press Cmd07, then the status is
  validated ('A' or 'I' only) and the subject code is checked for duplicates.
- Given a record already exists for the entered subject code in add mode, then "Grade
  Subject Record already exist,<ADD> not Allowed !" is shown and nothing is saved.
- Given validation passes, then a new record is written with creation and update audit
  stamps, add mode is cleared, and the module returns to the header screen.

**Business Rules Covered:** BR-007, BR-008, BR-009, BR-010

#### User Interface

Detail screen (SCRN2) in add mode: 'Subject Code......:' input (8 chars, row 5 col 28,
editable only in add mode), 'Description.......:' input (40 chars, row 7 col 28),
'Record Status.....:' input (1 char, row 9 col 28) with hint "( A=Active, I=Inactive )".
'Cmd 09 = Add Record' on the header screen (row 23, col 29, yellow).

---

### US-005 | Update an Existing Subject Record

**As a** Exam administration user,
**I want to** update an existing subject record's description and status,
**so that** subject definitions can be corrected over time.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a record is loaded (via header Cmd07 or subject search Cmd02), then I can change
  the description and record status; the subject code is protected outside add mode.
- Given I press Cmd07, then the fields are validated and, if valid, the existing record
  is UPDATED with my user number, the current screen date, and the current time as the
  update stamp.
- Given I press Cmd01, then the module unlocks the record, clears add mode, and returns
  to the header screen WITHOUT saving.

**Business Rules Covered:** BR-003, BR-008, BR-010

#### User Interface

Detail screen shows read-only creation info (Creation By / Date / Time) and update info
(Updated By / Date / Time), each resolved with user names from the School User master.

---

### US-006 | Delete a Subject Only When It Is Not in Use

**As a** Exam administration user,
**I want to** delete an obsolete subject record, but only when no application still
references it,
**so that** in-use subjects cannot be removed by mistake.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the subject code is NOT referenced in the application subject details file, then
  the 'Cmd 24 = Delete' key and label are visible on the detail screen; pressing Cmd24
  deletes the record and returns to the header.
- Given the subject code IS referenced (the usage check turns the in-use indicator on),
  then the Delete key and label are hidden and the delete path is not entered.
- Given no confirmation prompt appears in the staged source -- deletion is immediate once
  offered.

**Business Rules Covered:** BR-011

#### User Interface

'Cmd 24 = Delete' label at row 22, col 65 (red), visible only while the subject is not
in use (indicator 61 off).

---

## Epic 4: Printing

---

### US-007 | Print the Subject Listing

**As a** Exam administration user,
**I want to** print the examination subject listing,
**so that** I have a paper copy for reference.

**Priority:** P2 -- Could Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd05 on the header screen, then the batch print utility SBMPGM is
  called with program name 'SXM587' and the subject listing is submitted as a batch
  print job.
- Given the print program's layout and content: Unable to determine from source code
  (SXM587 is not staged).

**Business Rules Covered:** BR-006

#### User Interface

'Cmd 05 = Print' at header screen row 22, col 63.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Companion programs not staged | SXM588 and SXM587 are not in staging; search and print behaviour cannot be documented beyond the call contract. | US-003, US-007 |
| File definitions not staged | SXMMSJ and SXMESJ layouts are inferred from usage only; the owning module of SXMESJ (the usage-check file) is not identifiable. | US-002, US-006 |
| Header blank-code highlight | On the header, the blank-code error message shows but the field highlight does not trigger (indicator mismatch). | US-002 |
| Unused error messages | Messages about grade codes, marks, grades, Y/N, and M/G values are declared but never used -- they reference fields this module does not maintain. | US-005 |
| Delete without confirmation | Cmd24 deletes immediately once offered; no prompt. | US-006 |
| Dead code in search path | An unreachable residual block remains in the Cmd02 handling. | US-003 |

---

## Considerations for Modernisation

1. **Recover SXM588, SXM587 and the file definitions** (including SXMESJ's owning
   module) from the live system.
2. **Fix the header blank-code highlight** (indicator mismatch).
3. **Add a delete confirmation prompt.**
4. **Replace the DEV500 prompt loop** with a proper "record not found" message.
5. **Remove dead declarations** (unused ERR slots, indicator 33, unreachable Cmd02 tail).
6. **Replace shared utilities** (DAT508, DAT507, SBMPGM, DEV500) with native handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM529_Exam_Subjects_Master_Maintenance\SXM529FM.DSPF*