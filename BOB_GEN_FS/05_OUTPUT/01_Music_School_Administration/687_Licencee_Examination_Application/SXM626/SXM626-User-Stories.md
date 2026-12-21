# Licencee Examination Application

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Licencee
Examination Application module (SXM626CL/SXM626) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

This is an entry (maintenance) module: it maintains examination applications
for candidates from Licencee centres. The add, update, search, browse and
view paths and their validation chains are documented in full below.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licencee Examination Application (S687) |
| Primary Program | SXM626 |
| Controller | SXM626CL |
| Display file | SXM626FM (single screen, SCRN1) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Examinations / Licencee Applications |
| Primary Users | School / franchise administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM626CL.CLP, SXM626.RPG, SXM626FM.DSPF (staged) |

---

## Story Map Overview

The 8 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the application screen (with the standard entry access check) |
| Epic 2: Search and Browse | US-002, US-007 | Searching an application by number; browsing the application file in sequence |
| Epic 3: View | US-003 | Viewing the subjects taken for an application |
| Epic 4: Maintenance | US-004, US-005, US-006 | Add a new application; update an existing application; validate without changing |
| Epic 5: Exit | US-008 | Returning to the menu |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Licencee Examination Application" (S No 687; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SXM626').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SXM626CL |

---

## Epic 1: Access

---

### US-001 | Open the Licencee Examination Application Screen

**As a** school or franchise administration user,
**I want to** open the "Licencee Candidates Exam Application" screen,
**so that** I can search, view, add and update examination applications for
candidates from Licencee centres.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SXM626'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the whole module runs inside my own job
  (no batch job is submitted, no job-queue message is posted); there is no
  background processing.
- Given the screen opens, then it shows the program reference 'SXM626', the
  title "  Licencee Candidates Exam Application  ", the current system date
  and time, a blank Exam Application# field (the only input field), blank
  candidate and type lines, and the command legend (Cmd 01 Return, Cmd 02
  Search, Cmd 03 View, Cmd 07 Accept, Cmd 09 Add).
- Given I am on the screen, then only the Exam Application# field is
  enterable; the candidate number, candidate name, candidate type,
  application type and both description fields are display-only.
- Given the screen opens, then nothing is written to any file until I take an
  add or update action (and even then the writing is done by the delegated
  detail program, not by this screen).

**Business Rules Covered:** BR-001 (entry access check), BR-002 (in-job
processing), BR-003 (screen date/time), BR-004 (single input field) --
Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Licencee Examination Application -- single screen (record SCRN1,
24 rows by 80 columns). (green-screen title: '  Licencee Candidates Exam
Application  ')

Row 1 shows the program reference 'SXM626' at column 1, the title at column
18, a control line at column 21, "Date:" at column 65 and the current system
date at column 71 (DD/MM/YYYY). Row 2 shows "Time:" at column 65 and the
current system time at column 71. The application number label "Exam
Application#.:" is at row 7, column 12 with the application number field at
row 7, column 32 (8-digit number, zero-suppress, the only input field). The
candidate lines are: "Candidate Name....:" at row 9, column 12 with the
candidate number at column 32 and the candidate name at column 41; "Candidate
Type....:" at row 10, column 12 with the candidate type at column 32 and its
description at column 34. "Application Type..:" is at row 12, column 12 with
the application type at column 32 and its description at column 34. The red
error line is at row 20. Command labels: 'Cmd 01 = Return' at row 22 column 2,
'Cmd 02 = Srch Application' at row 22 column 24, 'Cmd 03 = View Subject
Taken' at row 22 column 53, 'Cmd 07 = Accept' at row 23 column 2, 'Cmd 09 =
Add Record' at row 23 column 62. The rollup / rollown keys step through the
application file.

---

## Epic 2: Search and Browse

---

### US-002 | Search an Application by Number

**As a** school or franchise administration user,
**I want to** search for an existing examination application by number,
**so that** I can load it and hand it to the detail program for update.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the search program
SXM579 is not staged; its screen behaviour is Unable to determine from source
code)

#### Acceptance Criteria

- Given I press Cmd 02 (Search), then the application number field is blanked
  and the search program is invoked.
- Given the search returns nothing (no number selected), then the screen is
  simply re-displayed with no change.
- Given the search returns a number that does not exist in the exam
  application file, then "Examination Application# not exist, please check !"
  is shown and the application number field is locked.
- Given the search returns a number that exists, then the record's candidate
  number and application type are loaded onto the screen and the application
  is handed to the detail program (SXM627) in update mode (add flag blank).
- Given a search loads a record, then I can search again (the search is
  repeatable).

**Business Rules Covered:** BR-006 (search and hand-off) (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Pressing Cmd 02 (F2) opens the
search program (SXM626FM: 'Cmd 02 = Srch Application' at row 22 column 24).
On a hit the application number, candidate number, candidate name, candidate
type, application type and descriptions populate the display lines.

---

### US-007 | Browse Applications in Sequence

**As a** school or franchise administration user,
**I want to** step through the examination application file one record at a
time,
**so that** I can review applications in sequence without typing each number.

**Priority:** P1 -- Should Have | **Confidence:** Medium (wrap-around in
both directions has a source defect)

#### Acceptance Criteria

- Given I press the rollup key, then the next application record is displayed:
  its application number, candidate number, application type, candidate name
  and candidate type, and the table-driven descriptions, load onto the main
  screen.
- Given I press the rollown key, then the previous application record is
  displayed.
- Given a record's application type is '1', then it is skipped (not
  displayed) in either direction.
- Given I am at the last application and press rollup, then the program tries
  to wrap to the first record but does not re-read it, so the screen keeps
  showing the last record's values (source defect -- the forward browse does
  not visibly wrap).
- Given I am at the first application and press rollown, then the program
  positions to the last record but does not re-read it, so the screen keeps
  showing the first record's values (source defect -- the backward browse
  does not visibly wrap either).

**Business Rules Covered:** BR-011 (sequential browse), BR-014 (table-driven
descriptions), BR-015 (type '1' skipped) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single application screen. The display file defines the
rollup and rollown keys (ROLLUP / ROLLDOWN) which drive the sequential
browse; each step refreshes the application number, candidate and type lines
and their descriptions.

---

## Epic 3: View

---

### US-003 | View the Subjects Taken for an Application

**As a** school or franchise administration user,
**I want to** view the subjects taken for an examination application,
**so that** I can confirm what the candidate applied to sit.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the display program
SXM537 is not staged; its content and layout are Unable to determine from
source code)

#### Acceptance Criteria

- Given I leave the application number blank and press Cmd 03 (View), then
  "Examination Application# cannot be blank !" is shown and the field is
  locked.
- Given the number does not exist in the exam application file, then
  "Examination Application# not exist, please check !" is shown and the field
  is locked.
- Given the application's type is '1', then "Application candidate is not
  from Licencee centre, pls check !" is shown and the field is locked.
- Given the candidate record is missing, then the candidate name is shown
  blank (no error on this path for the missing candidate itself).
- Given the candidate type is neither 'S' nor 'L', then "Application
  candidate is not from Licencee centre, pls check !" is shown and the field
  is locked.
- Given every check passes, then the candidate display name is built, the
  application type description and the grade name are looked up, and the
  subjects taken display program is shown with the internal user number, the
  application number, the grade name, the candidate number, the candidate
  name, the exam category, the type description and a cancelled flag (set
  when the application status is 'C').
- Given I view one application, then I can view another (the view is
  repeatable).

**Business Rules Covered:** BR-007 (view validation and hand-off), BR-013
(candidate name build), BR-014 (type descriptions), BR-015 (type '1'
rejected) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Pressing Cmd 03 (F3) after a valid
application number loads the candidate and type lines and opens the subjects
taken display (SXM626FM: 'Cmd 03 = View Subject Taken' at row 22 column 53).

---

## Epic 4: Maintenance

---

### US-004 | Add a New Application

**As a** school or franchise administration user,
**I want to** add a new examination application,
**so that** a candidate from a Licencee centre can be registered for the
examination.

**Priority:** P0 -- Must Have | **Confidence:** Low (the detail program
SXM627 is not staged; the actual writes, number allocation and any delete
cannot be documented)

#### Acceptance Criteria

- Given I type an application number (or none) and press Cmd 09 (Add), then
  the add flag is set and the current screen values (internal user number,
  the entered application number, the candidate number at screen level, a
  blank application type, and the add flag) are handed to the detail program
  in add mode.
- Given the detail program returns with no candidate number, then the
  candidate name, application type and type description are cleared on the
  screen.
- Given the detail program returns an application type of 'O', then the
  candidate record is looked up to fill the candidate name and candidate
  type.
- Given the detail program returns, then the application type and candidate
  type descriptions are looked up from the reference table and the screen is
  re-displayed.
- Given I add a record, then the main screen performs no record-existence
  re-check afterwards (the full check chain is not run after the add path).
- Given the add is confirmed, then the actual write of the new record is
  performed by the detail program: Unable to determine from source code
  (SXM627 not staged).

**Business Rules Covered:** BR-008 (add hand-off and post-processing),
BR-014 (type descriptions), BR-017 (no direct write, no delete path)
(Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Pressing Cmd 09 (F9) after typing
the application number hands the screen to the detail program in add mode
(SXM626FM: 'Cmd 09 = Add Record' at row 23 column 62).

---

### US-005 | Update an Existing Application

**As a** school or franchise administration user,
**I want to** update an existing examination application,
**so that** the candidate's application details are corrected.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the update is
delegated to SXM627, which is not staged; this story documents the main
screen's validation chain and hand-off)

#### Acceptance Criteria

- Given I type an application number and press Cmd 07 (Accept), then
  the full "record exists" validation chain runs: the number must not be
  blank (error 01), the record must exist in the exam application file (error
  02), the record's exam centre must exist in the Licencee centre master
  (error 03), the application type must not be '1' (error 04), and the
  candidate type must be 'S' or 'L' (error 04).
- Given any check fails, then the relevant message is shown on the error line
  and the application number field is locked for one screen pass.
- Given the candidate record is missing on this path, then the candidate name
  is blanked and the final candidate type check tests the previous value on
  screen (often blank), which raises error 04 with the "not from Licencee
  centre" wording (source quirk).
- Given every check passes, then the application is handed to the detail
  program (SXM627) in update mode (add flag blank).
- Given I update a record, then the actual field-level changes are performed
  by the detail program: Unable to determine from source code (SXM627 not
  staged).

**Business Rules Covered:** BR-009 (validation chain), BR-010 (Accept update
hand-off), BR-012 (error handling), BR-015 (type '1' rejected), BR-016
(Licencee centre check) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Typing the application number and
pressing Cmd 07 (Accept) runs the validation chain and, on a pass,
opens the detail program in update mode.

---

### US-006 | Validate an Application Without Changing It

**As a** school or franchise administration user,
**I want to** validate an application without changing it,
**so that** I can confirm the application is in a valid state before
proceeding.

**Priority:** P1 -- Should Have | **Confidence:** High (validate-only
behaviour is as-coded and traced)

#### Acceptance Criteria

- Given I type an application number and press Enter (no command key), then
  the full validation chain runs (number present, record
  exists, Licencee centre exists, type not '1', candidate type 'S' or 'L').
- Given any check fails, then the relevant message is shown and the
  application number field is locked for one screen pass.
- Given every check passes, then the screen is simply re-displayed and
  nothing is changed (the detail program is NOT called).
- Given I press Enter, then no write occurs and no detail program is opened.

**Business Rules Covered:** BR-009 (Enter validation chain, no hand-off), BR-012 (error
handling) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Pressing Enter (no command key) after typing
the application number runs the check chain and re-displays the screen with
no change; the legend 'Cmd 07 = Accept' (row 23 column 2) marks the update
trigger, not this validate-only path.

---

## Epic 5: Exit

---

### US-008 | Return to the Menu

**As a** school or franchise administration user,
**I want to** leave the module at any time,
**so that** I can return to the menu without committing anything.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) at any time, then the module closes
  immediately.
- Given I leave the module, then no data is written and no temporary data is
  left behind (this module uses no working files).

**Business Rules Covered:** BR-005 (Return ends the module) (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Pressing Cmd 01 (F1) returns to
the menu (SXM626FM: 'Cmd 01 = Return' at row 22 column 2).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Detail program not staged | SXM627 (the add/update engine) is not in staging: the actual field-level writes, its own validations, number allocation on add, and whether it offers a delete cannot be documented. | US-004, US-005 |
| Search program not staged | SXM579's search screen behaviour (criteria, result list) is Unable to determine from source code. | US-002 |
| Display program not staged | SXM537's subjects-taken content and layout are Unable to determine from source code. | US-003 |
| Update is triggered by Cmd 07, not plain Enter | Plain Enter runs the check chain and then merely re-displays; it never calls the detail program. It is Cmd 07 (F7, Accept) that, after a passing chain, hands the application to the detail program in update mode. Testers must drive updates via Cmd 07. | US-005, US-006 |
| Browse wrap-around defect (both directions) | At the last application, rollup positions to the first record but does not re-read it; at the first application, rollown positions to the last record but likewise does not re-read it. In both directions the screen keeps the previous record's values until the next key press. | US-007 |
| Stale candidate type on missing candidate | When the candidate record is missing on the Enter / Cmd 07 path, the final candidate type check tests the previous value and always raises error 04 with misleading wording. | US-005 |
| Licencee centre check only on one path | The SFCMST centre check (error 03) runs only on the Enter / Cmd 07 path, not on search, view, add or browse. | US-002, US-003, US-004 |
| Type code meaning partly unknown | Application type and candidate type codes are data in TBLFLD ('STTYPE', 'SXNTYP'); only '1', 'O', 'S' and 'L' behaviours are traceable in source. | US-003, US-005, US-007 |

---

## Considerations for Modernisation

1. **Recover or rebuild SXM579, SXM627 and SXM537** so the end-to-end
   search / add / update / view behaviour, including validation and any
   delete, is known and documented.
2. **Fix the browse wrap-around (both directions)** so rollup and rollown
   actually wrap.
3. **Document the Enter vs Cmd 07 semantics in the operator guide** (plain
   Enter re-validates and re-displays only; Cmd 07 Accept is the update
   trigger).
4. **Fix the missing-candidate error path** so error 04 is not raised with
   misleading wording.
5. **Document the reference data** ('STTYPE' and 'SXNTYP' table contents).

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM626CL_Licencee_Examination_Application\SXM626FM.DSPF*
