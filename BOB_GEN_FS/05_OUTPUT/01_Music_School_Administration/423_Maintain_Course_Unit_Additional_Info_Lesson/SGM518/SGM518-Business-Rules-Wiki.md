# Maintain CourseUnit AddnInfo-Lessn
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes, in business language, how the
Maintain CourseUnit AddnInfo-Lessn module (screen title: "Maintain Course
Unit Additional -Info") works. The module maintains the additional
information that extends the Course Unit master -- in the current source,
specifically the "No Of Lesson/Month" value for each course unit, with a
full creation/update audit trail.

Every rule in this document is traceable to the staged source of the module
(CLP, RPG and display file). Where the source cannot prove a behaviour, the
document says so explicitly.

Related deliverables:

- `SGM518-User-Stories.md` -- user stories and acceptance criteria
- `SGM518-ERD.md` -- entity relationship diagram (Business View)
- `SGM518-Complete-Functional-Specification.md` -- full functional specification

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

The module consists of:

- A controller program (CL) that performs the user authority check and
  calls the screen program with the signed-on user number.
- A screen program (RPG) with two screens:
  - Screen 1 (SGM518-1): the Course Unit Code (short name) with the
    resolved course unit number and description; helper keys to search
    course units and roll-up/roll-down paging.
  - Screen 2 (SGM518-2): the additional-information record for the course
    unit: No Of Lesson/Month (editable), the maximum/minimum allowed
    lessons per month (display), and the creation/update audit block.
- On acceptance, an existing record is updated (lesson count + update
  audit) or a new record is created (lesson count, zeroed age fields, full
  audit).

## 2. How to Access This Module

- The module is launched from the menu (the exact menu path is not defined
  in the staged source -- Unable to determine from source code).
- The entry point is the controller program. The screen header shows
  "Maintain Course Unit Additional -Info" and the control text from the
  system control file; the program identifier SGM518-1/SGM518-2 appears at
  the top left of each screen.
- The user must be a School (SCH) group user with access level at least 1.

## 3. User Stories

Short list -- full stories with acceptance criteria are in
`SGM518-User-Stories.md`:

1. US-001: Secure Access to Course Unit Additional Info Maintenance
2. US-002: Find the Course Unit
3. US-003: Maintain the Lessons-per-Month Value
4. US-004: See the Audit Trail of the Record

## 4. Business Rules

### BR-001: School User Authentication Required
The controller verifies the calling user against the School (SCH) user
group with minimum level 1 and program identifier SGM518. If the check does
not return OK, the module terminates.
Source: SGM518CL.CLP lines 20-23.

### BR-002: The Company Number Comes From the G/L Control File
At start-up the program reads the first record of the G/L control file
(GLCNTL) and takes the company number from it. The file is documented in
the code comment as holding a single record.
Source: SGM518.RPG lines 54-57 (READ GLCNTL, Z-ADD GLCMP# CMP#).

### BR-003: The Maximum Lessons per Month Is a System Option
The "Maximum Lesson Allowed" limit is read from system option 8430 at
start-up and displayed on Screen 2. The minimum-lesson option (8433) is
commented out (revision 24014), so the "Minimum Lesson Allowed" display is
always zero.
Source: SGM518.RPG lines 59-65 (8430 live; 8433 commented, 24014 marker).

### BR-004: The Course Unit Code Is Mandatory
The Course Unit Code (the course unit short name) must not be blank.
Source: SGM518.RPG lines 128-132 (ERR,1).

### BR-005: The Course Unit Code Must Exist
The keyed course unit code must exist in the course unit list; when it
does, the course unit number and description are resolved and displayed.
When it does not, the error "Course Unit Code is not exist !" is shown and
the number/description are cleared.
Source: SGM518.RPG lines 134-143 (CHAIN SGMCCUL1, ERR,2).

### BR-006: Cmd02 Searches Course Units by Number
Cmd02 opens the course unit search program (SGM551), passing the course
unit number and short name. When a unit is returned, its description is
resolved from the course unit list and the program goes to Screen 2.
Source: SGM518.RPG lines 76-87.

### BR-007: Cmd03 Searches Course Units by Short Name
Cmd03 opens the second course unit search program (SGM519), passing the
short name in and the course unit number out, with the same resolution and
Screen 2 follow-up.
Source: SGM518.RPG lines 91-102.

### BR-008: Roll-Up / Roll-Down Page Through Course Units
The roll keys page the course unit list (keyed by short name): roll-up to
the first unit, roll-down to the next; the unit short name, number and
description are displayed on Screen 1.
Source: SGM518.RPG lines 104-126 (indicators 88/89; SGMCCUL1 SETLL/SETGT).

### BR-009: Screen 2 Shows the Record and Its Audit Trail
When a course unit additional-info record exists, Screen 2 shows the
lessons-per-month value and the audit block: created by (user number and
name), created date/time, updated by (user number and name), updated
date/time. User names are resolved from the school user master. When no
record exists, the lessons field starts at zero and the audit fields are
blank (a new record will be created on acceptance).
Source: SGM518.RPG XX tag and subroutine INITVA, lines 150-183, 242-253.

### BR-010: Lessons per Month Is Mandatory and Capped
The No Of Lesson/Month value must not be zero (error 3) and must not
exceed the maximum lesson limit from option 8430 (error 4).
Source: SGM518.RPG lines 194-203 (ERR,3; ERR,4).

### BR-011: The Minimum-Lessons Check Was Removed
Revision 24014 commented out the minimum-lesson comparison; error 5
("No Of Lesson/Month must >= minimum lesson allowed.") is defined but can
no longer be raised, and the minimum displayed on screen is always zero.
Source: SGM518.RPG lines 63-65 and 204-208 (24014 markers); message line
262.

### BR-012: An Existing Record Is Updated In Place
When a record exists for the course unit, acceptance updates only the
lesson count and the update audit fields (update date = current system
date, update time, update user = signed-on user). The creation audit
fields are preserved.
Source: SGM518.RPG lines 212-219 (CHAIN SGMCCA, UPDATR: SGALE#, SGAUDT,
SGAUTI, SGAUID).

### BR-013: A Missing Record Is Created With Full Audit
When no record exists for the course unit, acceptance creates one: the
course unit number, the lesson count, the age-from and age-to fields
zeroed, and both the creation and update audit fields set to the current
date/time and the signed-on user.
Source: SGM518.RPG lines 220-233 (WRITE SGMCCA).

### BR-014: Screen 1 Accept Label Is Mislabelled
Screen 1 shows the command-key text "Cmd 01 = Accept", but the program's
accept path is Cmd07 (and Cmd01 is Return). The mislabelled text does not
change behaviour.
Source: SGM518FM.DSPF line 56; SGM518.RPG line 72 (Cmd01 = END) and line
145 (NKG -> TAG01).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu invokes SGM518CL] --> B[SGM580 authority check - SCH group level 1]
    B --> C{Check OK}
    C -- No --> Z[End of program]
    C -- Yes --> D[CALL SGM518 with user number]
    D --> E[Load control text, company number, option 8430 max lessons]
    E --> F[Screen 1 opens]
    F --> G{Command key}
    G -- Cmd01 Return --> Z
    G -- Cmd02 Search by number --> H[SGM551 search]
    H -- Found --> I[Screen 2]
    G -- Cmd03 Search by short name --> J[SGM519 search]
    J -- Found --> I
    G -- Roll up or down --> K[Page course unit list]
    K --> F
    G -- Cmd07 Accept --> L{Validate course unit code}
    L -- Error --> F
    L -- OK --> M[Load existing record and audit if any]
    M --> I
    I --> N{Command key}
    N -- Cmd01 Return --> F
    N -- Cmd07 Accept --> O{Validate lessons per month}
    O -- Error --> I
    O -- OK --> P{Record exists}
    P -- Yes --> Q[Update lesson count and update audit]
    P -- No --> R[Create record with full audit]
    Q --> F
    R --> F
```

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| 1 | Course Unit Code | Must not be blank | Course Unit Code must not be blank ! |
| 2 | Course Unit Code | Must exist in the course unit list | Course Unit Code is not exist ! |
| 3 | No Of Lesson/Month | Must not be zero | No Of Lesson/Month must not be BLANK ! |
| 4 | No Of Lesson/Month | Must be <= maximum allowed (option 8430) | No Of Lesson/Month must <= maximum lesson allowed! |
| 5 | No Of Lesson/Month | Must be >= minimum allowed -- removed in 24014 | No Of Lesson/Month must >= minimum lesson allowed. (unreachable) |

## 7. Data Entities

- **Course Unit Additional Info** (SGMCCA) -- the maintained record:
  lessons per month, age from/to, creation and update audit. Keyed by
  course unit number.
- **Course Unit List** (SGMCCUL1) -- short name, number and description of
  course units; used for validation, search resolution and paging.
- **G/L Control** (GLCNTL) -- single-record file supplying the company
  number.
- **System Option** (OPTIONS) -- question 8430 (max lessons per month);
  8433 (min) retired.
- **School User** (SCHUSR) -- resolves audit user numbers to names.
- **Menu Control** (MENUCTL) -- screen and system titles (record 1).

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (SCH group, level 1, program SGM518) | Available (CTLSRC) |
| SGM551 | Course unit search by number (Cmd02) | Not found |
| SGM519 | Course unit search by short name (Cmd03) | Not found |
| DAT508 | System date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |

### Database Files Used

| File | Open | Purpose |
|---|---|---|
| SGM518FM | CF (workstation) | Screen 1 and Screen 2 |
| MENUCTL | IF | Control/screen text |
| GLCNTL | IF K | Company number (first record) |
| SCHUSR | IF K | Audit user name resolution |
| SGMCCA | UF K | Additional info record (update + write) |
| SGMCCUL1 | IF K | Course unit list (validate, resolve, page) |
| OPTIONS | IF K | Option 8430 (8433 retired) |

## 9. Security and Authorization

- The controller calls SGM580 with user group SCH, the IBM i user profile,
  minimum level 1 and program identifier SGM518. Any result other than OK
  ends the program before the screen opens.
- The signed-on user number is passed to the RPG program and recorded as
  the creating and/or updating user (SGACID/SGAUID) on writes.

## 10. Error Messages

| # | Message (as in source) |
|---|---|
| 1 | Course Unit Code must not be blank ! |
| 2 | Course Unit Code is not exist ! |
| 3 | No Of Lesson/Month must not be BLANK ! |
| 4 | No Of Lesson/Month must <= maximum lesson allowed! |
| 5 | No Of Lesson/Month must >= minimum lesson allowed. (defined, unreachable since 24014) |

## 11. Known Gaps and Business Risks

1. **Search programs unavailable.** SGM551 (search by number) and SGM519
   (search by short name) are Not found in staging; their behaviour cannot
   be verified.
2. **Minimum lesson limit retired.** Option 8433 and its check are
   commented out (24014); the screen still displays "Minimum Lesson
   Allowed" which is always zero, and error 5 is unreachable.
3. **Mislabelled accept key on Screen 1.** The text "Cmd 01 = Accept"
   should read Cmd07 (Cmd01 is Return).
4. **Unused command keys on Screen 2.** The display file defines CF02,
   CF03, CF04 and CF24 on Screen 2, but the RPG handles only Cmd01 and
   Cmd07 there; pressing the other keys simply falls through to the
   validation path.
5. **Staged RPG has no D-specification section.** Local field definitions
   are inferred from usage only.

## 12. Considerations for Modernisation

- Remove the dead minimum-lesson display and message, or restore the
  option-8433 check.
- Correct the Screen 1 command-key label.
- Replace the two separate course-unit search programs with one searchable
  course unit field.
- Consolidate the lesson limit (option 8430) with the other course unit
  size limits held on the course unit master (maximum/minimum size fields)
  if they serve the same business purpose.
