# Create New Exam Schedule
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Create New Exam
Schedule module (SXM544CL/SXM544) from the perspective of the people who use it. Stories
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
| Module | Create New Exam Schedule |
| Primary Program | SXM544 |
| Controller | SXM544CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users, school administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM544CL.CLP, SXM544.RPG, SXM544FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Keying the Schedule | US-002, US-003 | Entry form, search helpers, and validation |
| Epic 3: Examiner Assignment | US-004 | Examiner selection, validity, and clash protection |
| Epic 4: Accepting the Schedule | US-005, US-006 | Duplicate protection and the Cmd07 hand-off |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu.
Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM544CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to Exam Schedule Creation

**As a** School administration user,
**I want to** be sure that only authorised staff can create exam schedules,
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
- Given the user presses Cmd02, then only schools the user is authorised for can be
  returned by the school search.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-005, BR-019

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (Green-screen title: 'Create New Examination Schedule', DDS record format
SCRN1.)

---

## Epic 2: Keying the Schedule

---

### US-002 | Key a New Exam Schedule

**As a** Exam administration user,
**I want to** key a complete exam schedule -- centre, date, studio, exam code, start/end
times, tea-break and lunch windows -- in one screen,
**so that** the exam session is recorded exactly as planned.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module, then the screen shows the current system date and blank entry
  fields for centre, date, studio, exam code, times, breaks, and three examiner slots.
- Given I key a centre that exists, then the centre short name is displayed; a blank or
  unknown centre raises "Examination Centre cannot be blank !" or "Examination Centre not
  found, please check !".
- Given I key a date, then it must be a valid calendar date (SGM525) and pass the second
  date check (SST510); past dates are allowed (the past-date check was removed in 2003).
- Given I key a studio, then it must exist in the studio master and the exam type is
  resolved from the exam base; failures raise "Examination Studio must not be blank !" or
  "Examination Studio not found, please check !".
- Given I key an exam code, then it must exist in the exam code lookup and the exam name
  is displayed; failures raise "Examination Code must not be blank !" or "Examination Code
  not found, please check !".
- Given I key start and end times, then both are required, valid (0-2359, minutes 00-59),
  and the end must be later than the start.
- Given I key any break window, then both times of the pair are required, the end must be
  later than the start, and the window must sit inside the schedule window in sequence
  (tea 1, then lunch, then tea 2).

**Business Rules Covered:** BR-004, BR-006, BR-007, BR-008, BR-009, BR-011, BR-012

#### User Interface

**Screen:** Create New Examination Schedule (SCRN1). Fields: Examination Centre (row 3),
Examination Date (row 4), Examination Studio (row 5), Examination Code (row 6), Schedule
Start/End Time (row 8), Tea Break 1 (row 10), Lunch (row 12), Tea Break 2 (row 14),
Schedule Batch Status (row 19, display only), Examiner 1/2/3 blocks (rows 16-18). Error
line at row 20 (red). Command keys: Cmd01 Return, Cmd02 Srch Exam Store, Cmd03 Srch
Studio, Cmd04 Srch Exam, Cmd05/06/08 Srch Examiner 1/2/3, Cmd07 Grouping/Accept.

---

### US-003 | Search Helpers for Centre, Studio, Exam Code, and Examiners

**As a** Exam administration user,
**I want to** pick values from search screens instead of remembering codes,
**so that** I can key the schedule faster and with fewer errors.

**Priority:** P1 -- Should Have | **Confidence:** Medium (SXM533 and SXM505 not staged)

#### Acceptance Criteria

- Given I press Cmd02, then the authorised school search (SGM526) opens; a returned
  school number fills the Examination Centre field.
- Given I press Cmd03, then the studio search (SXM533) opens for the entered school; the
  returned studio number, exam type, and model fill the form; a failed studio lookup shows
  a message on the error line.
- Given I press Cmd04, then the exam code search (SXM505) opens; a returned code fills the
  Examination Code field and the exam name is resolved from the exam lookup.
- Given I press Cmd05, Cmd06, or Cmd08, then the examiner search (SXM546) opens for
  examiner 1, 2, or 3; the returned examiner number, type, and name fill the slot.
- Given the layouts of SXM533 and SXM505: Unable to determine from source code (not
  staged).

**Business Rules Covered:** BR-019, BR-020

#### User Interface

Command-key labels are shown at rows 22-24 of the screen ('Cmd 02 = Srch Exam Store',
'Cmd 03 = Srch Studio', 'Cmd 04 = Srch Exam', 'Cmd 05/06/08 = Srch Exmner1/2/3').

---

## Epic 3: Examiner Assignment

---

### US-004 | Assign Examiners with Validity and Clash Protection

**As a** Exam administration user,
**I want to** assign up to three examiners and have the system verify each one,
**so that** only valid, available, qualified examiners are scheduled.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given examiner slot 1, then it is required ("Examiner Number must not be blank !");
  slots 2 and 3 are optional.
- Given I key an examiner number, then it must exist in the Examiner Master
  ("Examiner not exist, please check !"), and the examiner type and name are resolved and
  displayed (teacher master for type '1', contract teacher master otherwise, via SST508).
- Given the examiner is a teacher whose quit date is on or before the examination date,
  then "Examiner already terminated. Not allow to invigilate." is shown.
- Given the examiner, then an invigilate-grade record must cover the examination date and
  match the scheduled exam (expiry zero means no expiry); otherwise "Examiner not allow to
  invigilate this exam, please check!" is shown.
- Given I key the same examiner in two slots, then "Duplicate Examiner, please check !" is
  shown.
- Given an examiner is already scheduled (non-void) at ANOTHER school in an overlapping
  time window on the same date, then "Examiner schedule clashes with other school,please
  check !" is shown. Schedules at the same school are covered by the duplicate-schedule
  scan instead.

**Business Rules Covered:** BR-013, BR-014, BR-015, BR-016, BR-017, BR-018

#### User Interface

Examiner blocks at rows 16-18: Examiner# (keyed), Type (display), Name (display) per slot.
Failing slots highlight indicators 34/35/36.

---

## Epic 4: Accepting the Schedule

---

### US-005 | Duplicate-Schedule and Time-Clash Protection

**As a** Exam administration user,
**I want to** be blocked from creating a schedule that clashes with an existing one,
**so that** no studio or examiner is double-booked.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given an existing non-void schedule at the same school, studio, date, and exam whose
  time window overlaps the new one (start inside, end inside, or containment), then
  "Duplicate Schedule for same school/studio, please check !" is shown.
- Given an existing schedule at the same key marked void (status 'V'), then it does not
  block the new schedule.
- Given several schedules exist for the key, then every non-void overlapping row is
  tested before the entry is allowed.

**Business Rules Covered:** BR-010

#### User Interface

The duplicate-schedule check runs inside the Enter validation chain before time validation;
the error appears on the error line with the date/time field groups highlighted.

---

### US-006 | Grouping/Accept Hand-Off to the Follow-On Chain

**As a** Exam administration user,
**I want to** accept the validated schedule so the system creates it,
**so that** the schedule becomes part of the exam timetable.

**Priority:** P0 -- Must Have | **Confidence:** Low (SXM553CL not staged)

#### Acceptance Criteria

- Given the validation chain passes and I press Cmd07 (Grouping/Accept), then the program
  calls SXM553CL with the full schedule payload (user number, centre, studio, exam number,
  date, all time fields, and the three examiner numbers) plus a command-key slot.
- Given SXM553CL returns 'KA', then the screen redisplays unchanged.
- Given SXM553CL returns anything else, then all entry fields are cleared and the screen
  resets for a fresh entry.
- Given I press Cmd01 (Return) at any time, then the program ends without accepting
  anything.
- Given the actual grouping/accept/save behaviour: Unable to determine from source code
  (SXM553CL is not staged).

**Business Rules Covered:** BR-021, BR-022

#### User Interface

'Cmd 07 = Grouping/Accept' is shown at row 24, column 2 (red). No separate confirmation
screen exists in this program.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Accept/save program not staged | SXM553CL (the Cmd07 target) is not in staging; what "grouping/accept" stores cannot be documented. | US-006 |
| Search helpers not staged | SXM533 (studio search) and SXM505 (exam code search) are actively called but their source is unavailable. | US-003 |
| Exam data files not staged | Schedule, examiner, grade, and master file layouts are not staged; only the fields this module touches are known. | US-002, US-004, US-005 |
| Past dates allowed | Schedules for past dates can be created (check removed in 2003). | US-002 |
| Studio master inconsistency | Cmd03 checks XMSTD; the Enter chain checks GMSTD. | US-003 |
| Dead code | Subroutine VALID (reads SXMEAPL2, writes WRKEXM) is never called. | -- |

---

## Considerations for Modernisation

1. **Recover or rebuild SXM553CL** before any migration -- the create flow ends there.
2. **Unify the studio masters** used by Cmd03 and the Enter chain.
3. **Remove dead code** (VALID subroutine, WRKEXM, commented SCHUAL/SXMECA blocks, unused
   ERR entries).
4. **Fix the studio-search error message** (ERR,24 is mislabelled for a studio failure).
5. **Make the access level configurable** instead of hardcoding level 1 in the controller.
6. **Replace shared date utilities** (DATE10, DAT507, SGM525, SST510) with native date
   handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM544CL_Create_New_Exam_Schedule\SXM544FM.DSPF*