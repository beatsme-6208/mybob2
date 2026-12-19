# Print_Exam_Schedule_Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print_Exam_Schedule_
Listing module (SXM555CL/SXM555 selection screen + batch report SXM556 with printer file
SXM556RP) from the perspective of the people who use it. Stories are written in plain
business language, grouped by theme, so that business stakeholders, product owners, and
testers can review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print_Exam_Schedule_Listing |
| S No | 505 |
| Primary Program | SXM555 |
| Controller | SXM555CL |
| Report Program | SXM556 (batch; printer file SXM556RP; legacy wrapper SXM556CL) |
| Menu | Music School Administration -- Examination |
| Access Level | 1 (SGM580 minimum level, hardcoded) |
| Source Files | SXM555CL.CLP, SXM555.RPG, SXM555FM.DSPF, SXM556.RPG, SXM556CL.CLP, SXM556RP.PRTF |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 5 user stories in this document are grouped into 4 epics. Each epic covers a distinct
business theme within the Print_Exam_Schedule_Listing module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Finding and Browsing Batches | US-002 | Locating an examination schedule batch and seeing its schedule |
| Epic 3: Viewing the Detail | US-003 | Inspecting every candidate line before printing |
| Epic 4: Printing the Listing | US-004, US-005 | Submitting the report job and getting clear errors |

---

## How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option not confirmed from source code) | SXM555CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Print_Exam_Schedule_Listing module and what
happens when access is verified before the screen appears.

---

### US-001 | Secure Access to Print_Exam_Schedule_Listing

**As a** school administration user,
**I want to** be sure that only authorised staff can open the Print_Exam_Schedule_
Listing module,
**so that** examination schedule data is protected from unauthorised users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (minimum access level 1), then only
  authorised users are allowed in. Everyone else is turned away before the screen is
  shown, with no error message.
- Given an authorised user passes the access check, then the selection screen opens
  with the current date and time shown at the top right and an empty Examination Batch
  field.

**Business Rules Covered:** BR-001 (access check required)

#### User Interface

No screen is presented during the access check. If the user passes, the selection screen
opens immediately (green-screen title: "Print Examination Schedule Listing", DDS record
format: SCRN1). If the user does not pass, the system returns quietly to the calling
menu.

---

## Epic 2: Finding and Browsing Batches

This epic covers how the user locates an examination schedule batch and sees the
schedule loaded on screen.

---

### US-002 | Find and Browse Examination Schedule Batches

**As a** school administration user,
**I want to** enter, search, or step through examination schedule batch numbers and see
each batch's schedule on screen,
**so that** I can find the exact sitting I need and confirm it is set up correctly
before I print it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a batch number and press any action key, when the batch exists, then the
  screen shows the centre (school number and short name), the exam date, the studio,
  the examination code and name, the schedule start and end times, the tea and lunch
  break times, the batch status with its description, and the three examiners (each
  with reference, resolved number, type, and name).
- Given I press Cmd02, then the batch field is cleared and a batch search opens; when I
  select a batch, its schedule is loaded and shown; if the search returns nothing, the
  field stays empty and "Examination Schedule Batch# cannot be blank !" is shown.
- Given I use the rollup key on the batch field, then the system moves to the first
  schedule batch at or above the current number and loads it; if no such batch exists,
  the field is cleared.
- Given I use the rolldown key on the batch field, then the system moves to the last
  schedule batch below the current number and loads it; if the current number is already
  at or below the first batch, the field is set to its maximum value.
- Given the schedule's school cannot be found in the school register, then the short
  name is shown blank (the rest of the schedule still loads).
- Given an examiner's type is '0', then the name is looked up in the teaching teacher
  register; any other type is looked up in the teacher register; if the lookup fails the
  name is shown blank.
- Given the batch status code is not maintained in the code table, then the status
  description is shown blank.
- Given the created/updated user of the batch cannot be found in the user register,
  then that name is shown blank.

**Business Rules Covered:** BR-002 (batch required), BR-003 (batch must exist),
BR-004 (search), BR-005 (rollup/rolldown), BR-006 (screen display), BR-007 (examiner 2
name defect for type '0')

#### User Interface

**Screen:** Print_Exam_Schedule_Listing (green-screen title: "Print Examination Schedule
Listing", DDS record format: SCRN1). Fields: Examination Batch# (row 3, numeric, with
rollup/rolldown keys and row highlight on error), Centre / Date (row 4: school number,
short name, exam date), Examination Studio (row 5), Examination Code with name (row 6),
Schedule Start / End Time (row 8), Tea Break Start/End Time 1 (row 9, yellow), Lunch
Start/End Time (row 10), Tea Break Start/End Time 2 (row 11, yellow), Schedule Batch
Status with description (row 12), three Examiner#/Type/Name rows (rows 13-15), Creation
By with name (row 16), Created Date / Time (row 17), Updated By with name (row 18),
Updated Date / Time (row 19). Action keys: Cmd01 (Return), Cmd02 (Srch Schedule Batch),
Cmd03 (View Detail), Cmd07 (Confirm Print, shown in red). The date and time appear at
the top right.

---

## Epic 3: Viewing the Detail

This epic covers the candidate-by-candidate detail view.

---

### US-003 | View the Detailed Schedule Before Printing

**As a** school administration user,
**I want to** open the full candidate-by-candidate detail of a schedule batch without
being able to change anything,
**so that** I can confirm every candidate, grade, and time slot before the schedule is
printed.

**Priority:** P0 -- Must Have | **Confidence:** Medium

#### Acceptance Criteria

- Given a valid batch is loaded on the screen and I press Cmd03, then the detailed
  schedule screen opens in display-only mode for that batch.
- Given I open the detail view, when the batch does not exist, then "Examination
  Schedule Batch# not exist, please check!" is shown on the selection screen instead.
- Given I open the detail view, when the batch number is empty, then "Examination
  Schedule Batch# cannot be blank !" is shown.
- Given I do not have authority for the schedule's school (per the authority check as
  staged), then "You are not authorised to access this school." is shown before the
  detail view opens.
- Given the detail view opens, then no field on it can be changed from this module
  (display-only option).
- Given the exact layout of the detail screen, then: Unable to determine from source
  code (the detail program SXM542 is not staged).
- Given the exam type indicator passed to the detail view, then it is always the blank
  value from this module (the practical-equivalent, per the 08/10/2008 modification
  note).

**Business Rules Covered:** BR-002, BR-003, BR-008 (authority), BR-009 (display-only
detail)

#### User Interface

Cmd03 on SCRN1 opens the shared examination schedule detail program (SXM542) in
display-only mode. When the user finishes, control returns to SCRN1 with the schedule
still loaded.

---

## Epic 4: Printing the Listing

This epic covers submitting the examination schedule listing report and the error
guidance around it.

---

### US-004 | Print the Examination Schedule Listing as a Background Job

**As a** school administration user,
**I want to** submit the schedule listing for a batch and be able to continue working
while it prints,
**so that** I get a hard copy for the examination room without being tied to the screen.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid batch is loaded on the screen and I press Cmd07 ("Confirm Print"), then
  the system submits a background job named SXM556 to the configured print job queue and
  shows the job status via the shared job message program.
- Given I press Cmd01 instead of Cmd07, then nothing is submitted and I return to the
  menu.
- Given the report runs, then it prints a header with the program label, system name,
  user, date and time, "Examination Schedule - " plus the batch number, the examination
  code and name, the page number, the school number and short name, the exam date, the
  studio number, the three examiners with names, and the batch status highlighted.
- Given the report runs, then it prints one line per candidate slot of the batch in
  order: sequence number, candidate name, exam grade name, start time, end time,
  instrument model, and a line for improvisation/remarks.
- Given a candidate slot's application type is '1', then the candidate name comes from
  the student register; any other type uses the candidate register; if the application
  record is missing, the name is left blank.
- Given a candidate slot has been voided, then it is not printed at all (the line is
  skipped).
- Given the batch defines a tea break or lunch break and a candidate slot starts exactly
  when the break ends, then a break line ("----  Tea Break  ----" or "---- Lunch Break
  ----" with start and end times) is printed immediately before that slot's line.
- Given the report runs, then a new page header is printed after 25 printed lines and
  the report ends with "**** END OF REPORT ****".
- Given the batch no longer exists when the job runs (for example it was voided after I
  pressed Cmd07), then the report prints only the footer line with no explanation.

**Business Rules Covered:** BR-010 (background job submission), BR-011 (report content),
BR-012 (voided lines skipped), BR-013 (break lines), BR-014 (page control)

#### User Interface

No screen is shown while the job runs; the job status message comes from the shared
program MSGJOBQ after submission.

**Note for Business Owners:** the exact destination print queue is set by system option
8228 (looked up via MENU16), which is not staged. Unable to determine from source code
which queue is configured in production.

---

### US-005 | Clear Error Guidance When a Batch Cannot Be Loaded

**As a** school administration user,
**I want to** see a clear error when the batch I entered is empty, does not exist, or
is not accessible to me,
**so that** I can correct my entry instead of wondering why nothing happens.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given my Examination Batch field is empty and I press Cmd02 (after a search that
  returned nothing), Cmd03, or Cmd07, then "Examination Schedule Batch# cannot be blank
  !" is shown and the batch row is highlighted.
- Given I type a batch number that does not exist, then "Examination Schedule Batch#
  not exist, please check!" is shown, the batch row is highlighted, and all schedule
  detail fields on the screen are cleared.
- Given I am not authorised for the schedule's school (per the authority check as
  staged), then "You are not authorised to access this school." is shown and the batch
  row is highlighted.
- Given an error is shown, then the screen stays open so I can correct the entry and
  try again.
- Given the business outcome of the authority check as the source is staged, then:
  Unable to determine from source code (the tested flag is never assigned in the staged
  source).

**Business Rules Covered:** BR-002, BR-003, BR-008

#### User Interface

Errors appear in the red message row (row 20) of SCRN1, with the batch row (row 3)
highlighted. The highlight and the message are cleared each time the screen is
re-displayed.

---

## Known Gaps and Business Risks

| # | Item | Impact |
|---|---|---|
| 1 | SXM542 (detail display program) is not staged | The Cmd03 detail screen cannot be fully documented |
| 2 | OUTCDA (authority flag) is never assigned in SXM555 and is not declared in the staged source | The effective outcome of the authority check as staged: Unable to determine from source code |
| 3 | Examiner 2 name copy-paste defect (type '0' writes into examiner 1's field) | US-002 may show a wrong or blank examiner 1 name when examiner 2's type is '0' |
| 4 | SXM556 prints only the footer when the batch is missing | US-004 can produce a nearly empty report with no explanation if the batch is voided after submission |
| 5 | SXM556CL legacy wrapper (marked "TO BE DELETED AWAY") with foreign program name 'SPM589' in the printer lookup | Unknown whether the alternate print entry is still used |
| 6 | Detail report scan reads from the batch position to end of file with no per-record batch re-check | Report selectivity depends on the SXMSDD key layout, which is not staged |

---

## Considerations for Modernisation

- **Authority check completion:** the commented-out per-school authority path (SCHUAL +
  SGM527) with an active test on an unassigned flag should be finished or removed;
  US-005's third criterion depends on the intended behaviour.
- **Defect fix:** the examiner 2 name resolution in the screen program (type '0' branch)
  writes to the wrong field; the report program already has the correct pattern to copy.
- **Batch-missing feedback:** the report job should log or message a missing batch
  instead of printing only the footer (US-004 last criterion).
- **Detail view ownership:** because the detail screen belongs to a separate, unstaged
  program (SXM542), any modernisation of US-003 must consider that program's other
  callers.
