# Exam Grade Duration Master Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Grade Duration
Master Maintenance module (SXM518CL/SXM518) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Grade Duration Master Maintenance |
| Primary Program | SXM518 |
| Controller | SXM518CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM518CL.CLP, SXM518.RPG, SXM518FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Locating Duration Records | US-002, US-003, US-007 | Lookup, search helpers, and record paging |
| Epic 3: Maintaining Duration Records | US-004, US-005 | Update and delete |
| Epic 4: Printing | US-006 | Listing print |
| Epic 5: (reserved) | -- | -- |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
controller performs the School User security check described in US-001 before the screen
opens.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM518CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Duration Maintenance

**As a** School administration user,
**I want to** be sure that only authorised staff can open the examination duration
maintenance,
**so that** exam duration definitions can only be changed by authorised staff.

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
is displayed. (Green-screen titles: 'SXM518-1' header screen, 'SXM518-2' detail screen.)

---

## Epic 2: Locating Duration Records

---

### US-002 | Locate a Duration Record by Grade Code

**As a** Exam administration user,
**I want to** locate a duration record by typing its Exam Grade Code,
**so that** I can view and maintain that record.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a grade code and press Enter, then the module resolves the code against
  the Examination Grade master: when the grade exists the grade description and grade
  number are displayed on the header.
- Given the grade code is blank, then "Examination Duration must not be blank !" is
  shown and the field is highlighted.
- Given the grade code does not exist in the Examination Grade master, then
  "Examiniation Grade not exist !" (source spelling) is shown and the field is
  highlighted.
- Given the grade code exists, when I press Cmd07 (Accept), then the module opens the
  detail screen with the duration, status, description, and audit information loaded.
- Given the grade has no duration record and I press Cmd07, then the DEV500 prompt
  ("Determine who is using Exam Duration before pressing Cmd 05") is shown; answering
  '1' returns to the header, any other answer re-prompts.

**Business Rules Covered:** BR-003, BR-004

#### User Interface

Header screen (SCRN1): 'Exam Grade Code.:' input (8 chars, row 9 col 30) with resolved
grade description (40 chars, row 9 col 39, blue) and grade number (6-digit zero-edited,
row 10 col 30, green). Error line at row 19 col 11 (red).

---

### US-003 | Search Helpers for Duration Records and Grade Codes

**As a** Exam administration user,
**I want to** search for duration records and grade codes instead of remembering codes,
**so that** I can find the right record quickly.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd02 on the header screen, then companion program SXM520 (Exam Duration
  Records Search) is called; a blank return clears the description and returns to the
  header; a returned code loads the record and opens the detail screen.
- Given I press Cmd03 on the header screen, then companion program SXM508 (Examination
  Grade Master Search) is called with the same load behaviour.
- Given the companion programs' internal behaviour: Unable to determine from source code
  (neither SXM520 nor SXM508 is staged).

**Business Rules Covered:** BR-005, BR-006

#### User Interface

'Cmd 02 = Srch Exam Duration' (row 22, col 25); 'Cmd 03 = Srch Exam Grade' (row 22,
col 56) on the header screen.

---

### US-007 | Page Through Duration Records with the Roll Keys

**As a** Exam administration user,
**I want to** page through the duration records with the roll keys,
**so that** I can browse the master without typing codes.

**Priority:** P2 -- Could Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Roll-Up on the header screen, then the module reads the next duration
  record, resolves the grade code from the Examination Grade master, and refreshes the
  header (grade code, grade number, duration description).
- Given I press Roll-Down, then the module reads the previous record with the same
  refresh.

**Business Rules Covered:** BR-012

#### User Interface

'Roll keys To Page' label at row 23, col 63 (green); ROLLUP(88) / ROLLDOWN(89) on the
display file.

---

## Epic 3: Maintaining Duration Records

---

### US-004 | Update the Duration, Status, and Description

**As a** Exam administration user,
**I want to** update an examination duration record's duration, status, and description,
**so that** duration definitions can be corrected over time.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a record is loaded (via header Cmd07 or a search), then I can change the
  Examination Duration (minutes), the Record Status (A/I), and the Duration Description.
- Given the duration is blank, then "Examination Duration must not be blank !" is shown
  and the field is highlighted; given the duration is 0 or 60 or more, then "Invalid
  Duration keyed in !" is shown.
- Given the record status is blank, then "Exam Duration record status must not be blank
  !" is shown; given it is neither 'A' nor 'I', then "Please key in A=Active , I=Inactive
  only !" is shown.
- Given validation passes and I press Cmd07, then the record is updated with my user
  number, the current screen date, and the current time as the update stamp.
- Given I press Cmd01, then the module unlocks the record and returns to the header
  WITHOUT saving.
- Given the detail screen was opened via a search for a grade with no duration record,
  then Cmd07 writes a new record with creation and update audit stamps.

**Business Rules Covered:** BR-008, BR-009, BR-010

#### User Interface

Detail screen (SCRN2): 'Examination Duration:' input (2-digit numeric, row 9 col 30)
with hint "( in Min eg.15,22,59 )"; 'Record Status.......:' input (1 char, row 13 col
30) with hint "( A=Active, I=Inactive )"; 'Duration Description:' input (40 chars, row
11 col 30). Read-only audit block rows 15-19.

---

### US-005 | Delete a Duration Record

**As a** Exam administration user,
**I want to** delete an obsolete duration record from the detail screen,
**so that** the master does not keep stale entries.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd24 on the detail screen, then the module chains the duration record
  by grade number; when the record exists it is deleted and the module returns to the
  header.
- Given no confirmation prompt appears in the staged source -- deletion is immediate.
- Given the record does not exist, then no delete occurs and the screen redisplays.

**Business Rules Covered:** BR-011

#### User Interface

'Cmd 24 = Delete' label at row 22, col 66 (pink) on the detail screen.

---

## Epic 4: Printing

---

### US-006 | Print the Duration Listing

**As a** Exam administration user,
**I want to** print the examination duration listing,
**so that** I have a paper copy for reference.

**Priority:** P2 -- Could Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd05 on the header screen, then the batch print utility SBMPGM is
  called with program name 'SXM519' and the duration listing is submitted as a batch
  print job.
- Given the print program's layout and content: Unable to determine from source code
  (SXM519 is not staged).

**Business Rules Covered:** BR-007

#### User Interface

'Cmd 05 = Print' at header screen row 23, col 2.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Companion programs not staged | SXM520, SXM508, SXM519 are not in staging; search and print behaviour cannot be documented beyond the call contract. | US-003, US-006 |
| File definitions not staged | SGMDUR, SGMGRD, SGMEXM layouts are inferred from usage only. | US-002, US-004, US-005 |
| No add key on the header | New duration records can only originate from a search (Cmd02/Cmd03) that lands on a grade without a duration record; the header Cmd07 path loops on a missing record. | US-004 |
| GETREC tag active | The GETREC tag (line 149) is an active tag (column 7 blank; stray leading byte is sequence-area residue); the DEV500 loop re-chains and re-prompts on a non-'1' answer. | US-002 |
| Delete without confirmation | Cmd24 deletes immediately; no prompt. | US-005 |
| CF04/CF02/CF03 declared without handlers | SCRN2 declares keys with no detail-screen handler code. | US-004 |

---

## Considerations for Modernisation

1. **Recover SXM520, SXM508, SXM519 and the file definitions** from the live system.
3. **Decide the intended create path** for duration records (add an add key or drop the
   unreachable branch).
4. **Add a delete confirmation prompt.**
5. **Replace the DEV500 prompt loop** with a proper "record not found" message.
6. **Remove dead declarations** (SGMGRDL1, ERR,7-15, CF04, unused indicator 33).
7. **Replace shared utilities** (DATE10, DAT507, SBMPGM, DEV500) with native handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM518_Exam_Grade_Duration_Maintenance\SXM518FM.DSPF*