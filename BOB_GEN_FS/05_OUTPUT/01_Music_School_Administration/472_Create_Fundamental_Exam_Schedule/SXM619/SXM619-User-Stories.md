# Create Fundamental Exam Schedule
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Create Fundamental Exam
Schedule module (SXM619CL/SXM619) from the perspective of the people who use it. Stories
are written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Create Fundamental Exam Schedule |
| Primary Program | SXM619 |
| Controller | SXM619CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users, school administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM619CL.CLP, SXM619.RPG, SXM619FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Keying the Subject Schedule | US-002, US-003 | Entry form, search helpers, validation |
| Epic 3: Examiner Assignment | US-004 | Examiner selection, validity, and clash protection |
| Epic 4: Accepting the Schedule | US-005, US-006 | Grade/subject integrity and the Cmd07 hand-off |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu.
Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM619CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to Fundamental Schedule Creation

**As a** School administration user,
**I want to** be sure that only authorised staff can create fundamental exam schedules,
**so that** schedules can only be created for schools the user is authorised for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users with
  a School User account and access level 1 or higher are allowed in.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given an authorised user keys a centre, then on every Enter the system verifies via the
  shared authority check (SGM527) that the user may access that school; otherwise
  "You are not authorised to access this school." is shown.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-005

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (Green-screen title: 'Create Written Fundamental Schedule', DDS record
format SCRN1.)

---

## Epic 2: Keying the Subject Schedule

---

### US-002 | Key One Subject-Level Fundamental Exam Schedule

**As a** Exam administration user,
**I want to** key one fundamental exam schedule per subject -- centre, date, studio, exam
code, grade, subject, times, and examiners -- in one screen,
**so that** each subject of the written fundamental exam has its own schedule session.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module, then the screen shows the current system date and blank entry
  fields, plus the note that a written fundamental exam will have multiple schedules
  created by subjects.
- Given I key a centre that exists, then the centre short name is displayed; a blank or
  unknown centre raises "Examination Centre cannot be blank !" or "Examination Centre not
  found, please check !".
- Given I key a date, then it must be a valid calendar date (SGM525) and pass the second
  date check (SST510); past dates are allowed.
- Given I key a studio, then it must exist in the studio master and the exam type is
  resolved from the exam base.
- Given I key an exam code, then it must exist in the exam code lookup AND its course base
  must be 104 (the fundamental exam); otherwise "Only Fundamental Exam is allowed for
  SCHEDULE !" is shown.
- Given I key an examination grade, then it must exist in the grade master and its exam
  must match the keyed exam code.
- Given I key a subject, then it must be valid for the keyed grade in the Exam Subject
  file; the subject description is displayed.
- Given I key start and end times, then both are required, valid (0-2359, minutes 00-59),
  and the end must be later than the start. There are no break fields in this module.

**Business Rules Covered:** BR-004, BR-006, BR-007, BR-008, BR-009, BR-010, BR-011

#### User Interface

**Screen:** Create Written Fundamental Schedule (SCRN1). Fields: Examination Centre (row
4), Examination Date (row 6), Examination Studio (row 7), Examination Code (row 9),
Examination Grade (row 10), Subject To Schedule (row 12), Schedule Start/End Time (row
14), Examiner 1/2 blocks (rows 16-17). Error line at row 19 (red). Note at row 20:
'*Written Fundamental Exam will have multiple schedule created by Subjects'.

---

### US-003 | Search Helpers for Centre, Studio, Exam Code, Examiners, and Subjects

**As a** Exam administration user,
**I want to** pick values from search screens instead of remembering codes,
**so that** I can key the schedule faster and with fewer errors.

**Priority:** P1 -- Should Have | **Confidence:** Medium (SXM533, SXM505, SXM620 not
staged)

#### Acceptance Criteria

- Given I press Cmd02, then the authorised school search (SGM526) opens; a returned
  school number fills the Examination Centre field.
- Given I press Cmd03, then the studio search (SXM533) opens for the entered school; the
  returned studio number, exam type, and model fill the form.
- Given I press Cmd04, then the exam code search (SXM505) opens; a returned code fills the
  Examination Code field and the exam name is resolved.
- Given I press Cmd05 or Cmd06, then the examiner search (SXM546) opens for examiner 1 or
  2; the returned examiner number, type, and name fill the slot.
- Given I press Cmd08, then the grade-subject search (SXM620) opens; the program first
  re-verifies the keyed Examination Grade (existence and exam match), then the picked
  subject fills the Subject To Schedule field with its description resolved.
- Given the layouts of SXM533, SXM505, and SXM620: Unable to determine from source code
  (not staged).

**Business Rules Covered:** BR-017, BR-018

#### User Interface

Command-key labels are shown at rows 22-24 ('Cmd 02 = Srch Exam Store', 'Cmd 03 = Srch
Studio', 'Cmd 04 = Srch Exam', 'Cmd 05/06 = Srch Exmner1/2', 'Cmd 08 = Srch Subject').

---

## Epic 3: Examiner Assignment

---

### US-004 | Assign Examiners with Validity and Clash Protection

**As a** Exam administration user,
**I want to** assign up to two examiners and have the system verify each one,
**so that** only valid, qualified, available examiners are scheduled.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given examiner slot 1, then it is required ("Examiner Number must not be blank !");
  slot 2 is optional. There is no third slot.
- Given I key an examiner number, then it must exist in the Examiner Master
  ("Examiner not exist, please check !"), and the examiner type and name are resolved and
  displayed (teacher master for type '1', contract teacher master otherwise, via SST508).
- Given the examiner, then an invigilate-grade record must cover the examination date and
  match the scheduled exam (expiry zero means no expiry); otherwise "Examiner not allow to
  invigilate this exam, please check!" is shown.
- Given I key the same examiner in both slots, then "Duplicate Examiner, please check !"
  is shown.
- Given an examiner is already scheduled (non-void) at ANOTHER school on the SAME date in
  any of that row's three examiner slots, then "Examiner schedule clashes with other
  school,please check !" is shown. NOTE: this check is date-based only -- there is no
  time-overlap test in this module, and same-school rows are skipped.
- Note: this module does NOT check the teacher quit date (unlike the general Create New
  module); a terminated teacher is not blocked here.

**Business Rules Covered:** BR-012, BR-013, BR-014, BR-015, BR-016

#### User Interface

Examiner blocks at rows 16-17: Examiner# (keyed), Type (display), Name (display) per slot.
Failing slots highlight indicators 34/35.

---

## Epic 4: Accepting the Schedule

---

### US-005 | Grade and Subject Integrity Rules

**As a** Exam administration user,
**I want to** be blocked from scheduling a grade or subject that does not belong to the
keyed exam,
**so that** subject schedules stay consistent with the fundamental exam structure.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the keyed Examination Grade does not exist in the grade master, then "Examination
  Grade not exist, please check !" is shown.
- Given the grade's exam number differs from the keyed exam code, then "Examination Grade
  and Exam Code not match, please check !" is shown.
- Given the keyed Subject To Schedule is blank, then "Subject To Schedule must not be
  blank !" is shown; given it is not a valid subject for the grade, then "Subject To
  Schedule is inCorrect, please check !" is shown.
- Given I use Cmd08 to pick a subject, then the same grade verification runs first, so the
  picked subject is always consistent with the keyed grade.

**Business Rules Covered:** BR-009, BR-010, BR-018

#### User Interface

Grade and subject errors highlight indicator 37 (grade) and 36 (subject).

---

### US-006 | Grouping/Accept Hand-Off to the Follow-On Chain

**As a** Exam administration user,
**I want to** accept the validated schedule so the system creates it,
**so that** the subject schedule becomes part of the exam timetable.

**Priority:** P0 -- Must Have | **Confidence:** Low (SXM621CL not staged)

#### Acceptance Criteria

- Given the validation chain passes and I press Cmd07 (Grouping/Accept), then the program
  calls SXM621CL with the full schedule payload (user number, centre, studio, exam number,
  grade number, date, start/end times, examiners 1/2, subject) plus a command-key slot.
- Given SXM621CL returns 'KA', then the screen redisplays unchanged.
- Given SXM621CL returns anything else, then all entry fields are cleared and the screen
  resets for the next subject.
- Given I press Cmd01 (Return) at any time, then the program ends without accepting
  anything.
- Given the actual grouping/accept/save behaviour: Unable to determine from source code
  (SXM621CL is not staged).

**Business Rules Covered:** BR-019, BR-020

#### User Interface

'Cmd 07 = Grouping/Accept' is shown at row 24, column 2 (red). No separate confirmation
screen exists in this program.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Accept/save program not staged | SXM621CL (the Cmd07 target) is not in staging; what "grouping/accept" stores cannot be documented. | US-006 |
| Search helpers not staged | SXM533, SXM505, SXM620 are actively called but their source is unavailable. | US-003 |
| No time-overlap clash test | Examiner clash check is date-based only; a different-time assignment at another school still blocks. | US-004 |
| No duplicate-schedule scan | Two subject schedules can collide at the same studio/time -- this module does not check. | US-004 |
| No teacher quit-date check | Terminated teachers are not blocked in this module. | US-004 |
| Hardcoded fundamental base 104 | The fundamental-exam test is the literal 104. | US-002 |
| Dead code | The VALID subroutine (SXMEAPL2/SXMECA/WRKEXM) is never called; its call site is commented out. | -- |

---

## Considerations for Modernisation

1. **Recover or rebuild SXM621CL** before any migration -- the create flow ends there.
2. **Add the time-overlap test, duplicate-schedule scan, and quit-date rule** so this
   module behaves consistently with the general Create New module.
3. **Make the fundamental base number configurable** instead of the literal 104.
4. **Remove dead code** (VALID subroutine, WRKEXM/SXMEAPL2/SXMECA, unused ERR entries).
5. **Fix the studio-search error message** (ERR,24 is mislabelled for a studio failure).
6. **Replace shared date utilities** (DATE10, DAT507, SGM525, SST510) with native date
   handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM619CL_Create_Fundamental_Exam_Schedule\SXM619FM.DSPF*