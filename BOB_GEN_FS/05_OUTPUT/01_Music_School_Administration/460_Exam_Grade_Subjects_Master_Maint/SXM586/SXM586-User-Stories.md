# Exam Grade Subjects Master Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Grade Subjects
Master Maintenance module (SXM586CL/SXM586) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

Note: this module is a single-screen grade-selection program. All grade-subject record
editing happens inside the companion program SXM583 (not staged); the stories below
describe what this module itself delivers.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Grade Subjects Master Maintenance |
| Primary Program | SXM586 |
| Controller | SXM586CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM586CL.CLP, SXM586.RPG, SXM586FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Locating Grades | US-002, US-004, US-007 | Grade code entry, grade master search, and record paging |
| Epic 3: Maintaining Grade Subjects | US-003, US-005 | Grade-subject search and handoff to the maintenance program |
| Epic 4: Printing | US-006 | Listing print |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
controller performs the School User security check described in US-001 before the screen
opens.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM586CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Grade-Subject Maintenance

**As a** School administration user,
**I want to** be sure that only authorised staff can open the grade-subject maintenance,
**so that** exam grade-subject definitions can only be reached by authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users with
  a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the controller passes the
  resolved internal user number to the program and the grade screen opens.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given the user proceeds to maintenance (Cmd07 or a found Cmd02 search), then the user's
  internal number is forwarded to the maintenance program (SXM583) for audit stamping.

**Business Rules Covered:** BR-001, BR-009

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (Green-screen title: 'SXM586', "Maintain Grade Subject Master".)

---

## Epic 2: Locating Grades

---

### US-002 | Locate a Grade by Grade Code

**As a** Exam administration user,
**I want to** locate an examination grade by typing its Exam Grade Code,
**so that** I can see the grade's number and description before proceeding.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a grade code and press Enter, then the module chains the grade master:
  when the record exists it loads the grade number (zero-suppressed numeric, row 9 col
  30, pink) and the grade description (40 chars, row 8 col 39, blue) and redisplays;
  when it does not exist, "Grade Code not exist, please check !" is shown.
- Given the grade code is blank and I press Enter or Cmd07, then "Grade Code must not be
  blanks !" is shown and the field is highlighted.
- Given I press Cmd01, then the program ends.

**Business Rules Covered:** BR-002

#### User Interface

Grade screen (SCRN1): 'Exam Grade Code.:' input (8 chars, row 8 col 30, turquoise,
indicator 21 highlight); resolved grade description (row 8 col 39) and grade number (row
9 col 30). Error line at row 19 col 11 (red).

---

### US-004 | Search the Exam Grade Master

**As a** Exam administration user,
**I want to** search for grade codes instead of remembering them,
**so that** I can load the right grade without typing.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd03 on the grade screen, then companion program SXM508 (Exam Grade
  Master Search) is called and returns a grade code; when found in the grade master the
  grade number and grade NAME are loaded and the screen redisplays (header load only --
  no handoff to the maintenance program); when not found, "Grade Code not exist, please
  check !" is shown; a blank return clears the fields and redisplays.
- Given the companion program's internal behaviour: Unable to determine from source code
  (SXM508 is not staged).
- Note: this path fills the description field with the grade NAME (SXMGNM), while the
  Enter and Cmd02 paths fill it with the grade DESCRIPTION (SXMGDS).

**Business Rules Covered:** BR-004

#### User Interface

'Cmd 03 = Srch Exam Grade' (row 22, col 56 on SCRN1).

---

### US-007 | Page Through Grade Records with the Roll Keys

**As a** Exam administration user,
**I want to** page through the grade records with the roll keys,
**so that** I can browse the grades without typing codes.

**Priority:** P2 -- Could Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Roll-Up on the grade screen, then the module reads the next grade record
  and refreshes the header (grade code, grade number, grade description).
- Given I press Roll-Down, then the module reads the previous record with the same
  refresh.

**Business Rules Covered:** BR-007

#### User Interface

'Roll keys To Page' label at row 23, col 63 (green); ROLLUP(88) / ROLLDOWN(89) on the
display file.

---

## Epic 3: Maintaining Grade Subjects

---

### US-003 | Search Exam Grade-Subject Combinations

**As a** Exam administration user,
**I want to** search for grade-subject combinations,
**so that** I can jump straight to the maintenance screen for the right grade.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd02 on the grade screen, then companion program SXM530 (Exam
  Grade-Subject Search) is called and returns a grade code, a grade number, and a subject
  code; when the grade code is found in the grade master the header is loaded and the
  module hands off directly to the maintenance program SXM583; when not found, "Grade
  Code not exist, please check !" is shown; a blank return clears the fields and
  redisplays.
- Given the subject code returned by SXM530: it is not used anywhere else in this module;
  its purpose is Unable to determine from source code.
- Given the companion programs' internal behaviour: Unable to determine from source code
  (SXM530 is not staged).

**Business Rules Covered:** BR-003

#### User Interface

'Cmd 02 = Srch Exam Subjects' (row 22, col 24 on SCRN1).

---

### US-005 | Proceed to Grade-Subject Maintenance

**As a** Exam administration user,
**I want to** move from the grade screen into the grade-subject maintenance for the
selected grade,
**so that** I can maintain the subjects attached to that grade.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I have entered a grade code that exists, when I press Cmd07 (Accept), then the
  module calls the maintenance program SXM583 with the grade number and my internal user
  number, and the grade screen returns when SXM583 ends.
- Given the grade code is blank, then "Grade Code must not be blanks !" is shown and the
  handoff does not happen.
- Given the grade code does not exist, then "Grade Code not exist, please check !" is
  shown and the handoff does not happen.
- Given the add/change/delete behaviour inside SXM583: Unable to determine from source
  code (SXM583 is not staged).

**Business Rules Covered:** BR-002, BR-005, BR-009

#### User Interface

'Cmd 07 = Accept' at row 23, col 24 (red, highlighted).

---

## Epic 4: Printing

---

### US-006 | Print the Grade-Subject Listing

**As a** Exam administration user,
**I want to** print the grade-subject listing,
**so that** I have a paper copy for reference.

**Priority:** P2 -- Could Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd05 on the grade screen, then the batch print utility SBMPGM is called
  with program name 'SXM531' and the listing is submitted as a batch print job.
- Given the print program's layout and content: Unable to determine from source code
  (SXM531 is not staged).

**Business Rules Covered:** BR-006

#### User Interface

'Cmd 05 = Print' at row 23, col 2.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Companion programs not staged | SXM530, SXM508, SXM583 (where ALL editing happens), and SXM531 are not in staging; their behaviour cannot be documented beyond the call contract. | US-003, US-004, US-005, US-006 |
| File definitions not staged | The grade master layout is inferred from usage only; the grade-subject file(s) are not visible from this source. | US-002 |
| Cmd03 shows the grade NAME | The Cmd03 path fills the description field with the grade name; Enter and Cmd02 fill it with the grade description. | US-004 |
| Unused error messages | Twelve of fourteen messages are declared but never used -- inherited from a maintenance template. | US-002 |
| Dead code in search path | An unreachable residual block remains in the Cmd02 handling. | US-003 |

---

## Considerations for Modernisation

1. **Recover SXM530, SXM508, SXM583, SXM531 and the file definitions** from the live
   system -- the maintenance behaviour lives in SXM583.
2. **Align the Cmd03 field population** (grade name vs grade description) or confirm the
   difference as intended.
3. **Remove dead declarations** (unused ERR slots, SGMGRDL1 F-spec, indicators 14/33,
   unreachable Cmd02 tail).
4. **Replace shared utilities** (DATE10, SBMPGM) with native handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM586_Exam_Grade_Subjects_Master_Maint\SXM586FM.DSPF*