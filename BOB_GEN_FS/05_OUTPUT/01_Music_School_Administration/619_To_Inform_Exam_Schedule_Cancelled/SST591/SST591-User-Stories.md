# To Inform Exam Schedule Cancelled
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **To Inform Exam Schedule Cancelled**
module (menu S619, program SST591 / controller SST591CL). Every story is traceable to
the staged source (`SST591CL.CLP`, `SST591.RPG`, `SST591FM.DSPF`). Acceptance criteria
are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S619 -- To Inform Exam Schedule Cancelled |
| Primary Program | SST591 |
| Controller | SST591CL |
| Menu | S619 To Inform Exam Schedule Cancelled |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH') |
| Source Files | SST591CL.CLP (60L), SST591.RPG (387L), SST591FM.DSPF (115L) |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002 | Access and security; clean temporary workspace |
| Epic 2: Finding and Browsing Exam Schedules | US-003, US-004, US-005, US-006, US-007 | Default list, filters, detail view |
| Epic 3: Selecting and Informing | US-008, US-009, US-010 | Selection, acceptance, cancellation |

## How to Access This Module

Menu S619 "To Inform Exam Schedule Cancelled" runs controller SST591CL. After the
school-user authorisation check (SGM580, group 'SCH', minimum level 1, program 'SST591')
succeeds, the user sees the selection screen showing the current date and time, the
exam period (year and month), the exam code and exam centre fields, and the list of
exam schedules for the current month that still have active candidates.

| Menu No. | Menu Text | Called Program |
|---|---|---|
| S619 | To Inform Exam Schedule Cancelled | SST591CL |

Source: Menu and Programs - 16122026 SCH_Fritz.csv.

## Epic 1: Entry, Security and Session Setup

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send exam-cancellation SMS.

Priority: P0 | Confidence: High

Acceptance criteria:
- Given I am signed in, when the menu option is chosen, then the controller calls the
  school authority check (SGM580, group 'SCH', minimum level 1, program 'SST591').
- Given the check does not return 'OK', when the menu option is chosen, then the
  controller ends immediately and no screen is shown.
- Given the check succeeds, when the program starts, then my internal user number, user
  level and authorised school are available for the authority checks that follow.

Business Rules Covered: BR-001, BR-015.

User Interface: To Inform Exam Schedule Cancelled (green-screen title: 'SST591 SMS To
Inform Exam Schedule Cancelled'), mode: selection screen; no fields change for this
story.

### US-002 | Get a clean temporary workspace for every send
As a **school administration user**, I want each accepted run to use its own temporary
work files that are removed afterwards, so that a previous or interrupted run can never
mix data into my SMS batch.

Priority: P0 | Confidence: High

Acceptance criteria:
- Given I have selected an exam schedule and accepted, when the controller prepares the
  SMS batch, then a new work-file member is created and the SMS batch list, its logical
  file and the SMS batch text file are overridden to that member with shared access.
- Given the run has finished (sent, failed or cancelled), when the controller cleans up,
  then all overrides are removed and the work-file members are zapped.
- Given a preparation failure, when the controller returns me to the selection screen,
  then the failed run's work-file members are already zapped and the next selection
  starts with a fresh member.

Business Rules Covered: BR-002, BR-014.

Notes for Business Owners: MBRGET/ADDMBR/ADDLFMBR/ZAPMBR exist only as staged stubs;
their failure behaviour is "Unable to determine from source code."

## Epic 2: Finding and Browsing Exam Schedules

### US-003 | See the current month's exam schedules by default
As a **school administration user**, I want the list to show the current month's exam
schedules when I open the module, so that I can immediately see what exams are coming up.

Priority: P0 | Confidence: High

Acceptance criteria:
- Given I open the module, when the first screen is shown, then the exam period field
  holds the current year and month.
- Given the first screen is shown, when the list is loaded, then it contains the exam
  schedule records for that month that are not cancelled and that I am authorised for,
  and that still have at least one active candidate (approved or shortlisted).
- Given a row is shown, when I read it, then it shows the exam date, exam code, exam
  name, exam centre (short name), batch number, exam start and end times, and the
  candidate count.

Business Rules Covered: BR-003, BR-008.

User Interface: To Inform Exam Schedule Cancelled (green-screen title: 'SST591 SMS To
Inform Exam Schedule Cancelled'), mode: selection screen; columns: Sel, Date, Exam Code,
Exam Description, Exam Centre, Batch#, Start Time, End Time, candidate count. Action
keys: Cmd 01 Return, Cmd 02 Search Exam, Cmd 07 Accept; 'X' select, 'I' view details.

### US-004 | Narrow the list by exam period (year and month)
As a **school administration user**, I want to enter a different year and month, so that
I can inform about an exam schedule in another month.

Priority: P1 | Confidence: High

Acceptance criteria:
- Given I enter an exam period, when the screen is confirmed, then the list window is
  recomputed for that month and the list is rebuilt from the first day of the month.
- Given the exam period is blank, when the screen is confirmed, then "Exam Period must
  not be blank." is shown and the exam period field is highlighted.
- Given the exam period is not a valid month or is outside the allowed year range, when
  the screen is confirmed, then "Exam Period not valid, please check." is shown and the
  exam period field is highlighted.

Business Rules Covered: BR-004.

User Interface: To Inform Exam Schedule Cancelled (green-screen title: 'SST591 SMS To
Inform Exam Schedule Cancelled'), mode: selection screen; field: Exam Period (YYYYMM).

### US-005 | Narrow the list by exam code, with the exam name filled in
As a **school administration user**, I want to type or search the exam code and see the
exam name appear, so that I target the right exam quickly.

Priority: P1 | Confidence: High

Acceptance criteria:
- Given I press Cmd 02 (Search Exam), when I complete the search, then the resolved
  exam code is filled into the exam code field (exam search program SXM505).
- Given an exam code is entered, when the screen is confirmed, then the list shows only
  schedules for that exam.
- Given the exam code does not exist, when the screen is confirmed, then "Exam Code
  does not exist, please check." is shown and the exam code field is highlighted.
- Given the exam code exists, when the screen is confirmed, then the exam name is shown
  next to the code.

Business Rules Covered: BR-005, BR-008.

User Interface: To Inform Exam Schedule Cancelled (green-screen title: 'SST591 SMS To
Inform Exam Schedule Cancelled'), mode: selection screen; fields: Exam Code, Exam
Description (display). Action key: Cmd 02 Search Exam.

### US-006 | Narrow the list by exam centre, with the centre name filled in
As a **school administration user**, I want to enter an exam centre number and see the
centre name appear, so that I can limit the notice to one centre.

Priority: P1 | Confidence: High

Acceptance criteria:
- Given an exam centre number is entered, when the screen is confirmed, then the list
  shows only schedules at that centre and the centre name is displayed next to the
  number.
- Given the exam centre does not exist, when the screen is confirmed, then "Exam centre
  not valid, please check." is shown and the exam centre field is highlighted.
- Given I am not authorised for the entered centre, when the screen is confirmed, then
  "You are not authorised to access this exam centre records." is shown and the exam
  centre field is highlighted.
- Given no centre is entered, when the list is built, then schedules at centres I am not
  authorised for are simply not shown.

Business Rules Covered: BR-006, BR-007, BR-008.

User Interface: To Inform Exam Schedule Cancelled (green-screen title: 'SST591 SMS To
Inform Exam Schedule Cancelled'), mode: selection screen; fields: Exam Centre, centre
name (display).

### US-007 | View the exam batch detail before deciding
As a **school administration user**, I want to open a view-only detail of an exam batch
from the list, so that I can check who is in the batch before informing about a
cancellation.

Priority: P2 | Confidence: Medium

Acceptance criteria:
- Given I key 'I' on a row, when the detail opens, then the exam batch detail (program
  SXM542) is shown for that batch in view-only mode (no changes possible) for the
  schedule's exam date window.
- Given the detail is closed, when I return to the list, then my row's selection is
  cleared and the list is unchanged.
- The internal content and behaviour of the detail view are "Unable to determine from
  source code." (SXM542 not staged).

Business Rules Covered: BR-010.

User Interface: To Inform Exam Schedule Cancelled (green-screen title: 'SST591 SMS To
Inform Exam Schedule Cancelled'), mode: selection screen; 'I' on a row. The detail
screen itself is not traceable from staged source.

## Epic 3: Selecting and Informing

### US-008 | Select the exam schedule to inform and accept
As a **school administration user**, I want to mark the exam schedule to be cancelled
and accept, so that the SMS informing candidates of the cancellation is prepared and
sent.

Priority: P0 | Confidence: High

Acceptance criteria:
- Given a row is marked 'X', when the screen is confirmed, then that row's exam batch
  number is returned to the controller with status 'OK'.
- Given several rows are marked 'X', when the screen is confirmed, then only the first
  selected row's batch is used for the SMS (the rest are ignored).
- Given no row is marked 'X', when the screen is confirmed, then I stay on the screen
  to make a selection.
- Given a value other than 'X', 'I' or blank is keyed in the selection column, when the
  screen is confirmed, then the value is cleared and "Please key in X=SELECT and I=VIEW
  Detail only." is shown.
- Given a batch is returned, when the controller prepares the SMS, then it uses the
  prepared-batch program SST592 and, on success, the SMS sender program SST895; the
  message wording (SMS template 51 per the source header note) and the sending/logging
  behaviour are "Unable to determine from source code." (both programs not staged).

Business Rules Covered: BR-009, BR-011, BR-013.

User Interface: To Inform Exam Schedule Cancelled (green-screen title: 'SST591 SMS To
Inform Exam Schedule Cancelled'), mode: selection screen; Sel column ('X' select, 'I'
view). Action key: Cmd 07 Accept.

Notes for Business Owners: the multi-mark limitation (only the first 'X' row is used) is
not signalled on screen; the business should confirm whether this is intended.

### US-009 | Be re-asked to select when the SMS preparation fails
As a **school administration user**, I want to be sent back to the selection screen if
the SMS preparation fails, so that I can correct my choice instead of losing the run.

Priority: P1 | Confidence: High

Acceptance criteria:
- Given I have accepted a batch, when the SMS preparation program (SST592) does not
  return 'OK', then the work-file overrides are removed and the members zapped, and I am
  returned to the selection screen.
- Given I select again after a preparation failure, when I accept a (new) batch, then a
  fresh work-file member is created for the new attempt.
- The failure causes inside SST592 are "Unable to determine from source code." (not
  staged).

Business Rules Covered: BR-014, BR-002.

### US-010 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken selection cannot be dispatched.

Priority: P0 | Confidence: High

Acceptance criteria:
- Given I press Cmd 01 (Return), when the program ends, then it returns a non-'OK'
  status and the controller ends without preparing or sending any SMS.
- Given I leave before accepting, when the run ends, then no work-file member is created
  or left behind.

Business Rules Covered: BR-012.

User Interface: To Inform Exam Schedule Cancelled (green-screen title: 'SST591 SMS To
Inform Exam Schedule Cancelled'), mode: selection screen. Action key: Cmd 01 Return.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SMS preparation program not staged | SST592 (message build, template 51, recipient resolution) is not in the staged source; the actual SMS wording and how recipients are chosen per candidate is "Unable to determine from source code." | US-008, US-009 |
| SMS sender not staged | SST895 sending/logging behaviour is "Unable to determine from source code."; there is no visible on-screen confirmation that the messages were sent. | US-008 |
| Only first selected batch is used | Marking several rows 'X' does not send several batches; only the first selected row is processed and the rest are silently ignored. | US-008 |
| Exam search and detail view not staged | SXM505 (Cmd 02) and SXM542 ('I' detail) are not staged; their screens and behaviour are "Unable to determine from source code." | US-005, US-007 |
| Work-file utilities are stubs only | MBRGET/ADDMBR/ADDLFMBR/ZAPMBR exist only as 3-line staged stubs; their failure modes are "Unable to determine from source code." | US-002, US-009 |
| No month-end confirmation of sends | The module has no visible batch-size or SMS-balance pre-check in the staged source (unlike the sibling class-cancel module); any such control would sit in SST592/SST895. | US-008 |

## Considerations for Modernisation

1. Allow multiple exam batches per run (one SMS batch per selected row) or restrict the
   user to a single selection, with an on-screen confirmation of what will be sent.
2. Surface the SMS wording (template 51) or a preview of it on the selection screen so
   the user knows what candidates will receive before accepting.
3. Make SMS template 51 configurable per message type instead of a hardcoded number.
4. Show an on-screen indication when the filters return no authorised schedules, instead
   of a silent empty list.
5. Centralise the work-file member lifecycle (MBRGET/ADDMBR/ADDLFMBR/ZAPMBR) into a
   shared utility with error handling.
6. Use a true month-end calculation for the exam period window instead of
   first-day-plus-30.
7. Add an on-screen send confirmation (number of messages sent, failures) after the run;
   the current staged source shows no confirmation screen.
