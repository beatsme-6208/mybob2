# Print Licencee Exam Schedule

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print
Licencee Exam Schedule module (SXM636CL/SXM636) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print Licencee Exam Schedule (S695) |
| Primary Program | SXM636 |
| Controller | SXM636CL |
| Display file | SXM636FM |
| Batch job program | SXM637 -- submitted by the controller to the job queue from system option 8228 after Confirm Print; program not staged |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- exam (printed listing of a licencee exam schedule batch) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM636CL.CLP, SXM636.RPG, SXM636FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the detail screen (with the standard entry access check) |
| Epic 2: Selecting the Exam Batch | US-002, US-003 | Enter / search the batch number; the full schedule detail on screen |
| Epic 3: Detail View and Navigation | US-004, US-005 | Cmd 03 read-only detail view; roll-up / roll-down stepping through schedules |
| Epic 4: Confirming the Print | US-006, US-007 | Cmd 07 submits the batch print job (and the job-status display); Cmd 01 cancels |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Print Licencee Exam Schedule" (S No 695; option number not confirmed from
source). Entry is protected by the standard school-user access check (user
group 'SCH', minimum access level 1, program name 'SXM636').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SXM636CL |

---

## Epic 1: Access

---

### US-001 | Open the Print Licencee Exam Schedule Screen

**As a** school administration user,
**I want to** open the "Print Licencee Exam Schedule" screen,
**so that** I can look up an examination schedule batch and arrange its
printed listing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SXM636'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SXM636', the reverse-video title "Print Licencee Exam Schedule Listing",
  the current date, and the legends 'Cmd 01 = Return', 'Cmd 02 = Srch
  Schedule Batch', 'Cmd 03 = View Detail' and 'Cmd 07 = Confirm Print'.
- Given the screen opens, then the Examination Batch# field is empty and all
  detail areas (centre/date, studio, examination, times, breaks, status,
  examiners, creation and update information) are blank: nothing is
  pre-loaded.
- Given the clock time is shown, note a source defect: the "Time:" area is
  never filled by the program and always displays blank (see Known Gaps).
- Given I am on the screen, then nothing is printed until I press Cmd 07
  (Confirm Print) with a valid batch number.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (screen
opens empty) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Print Licencee Exam Schedule -- detail screen (single record
SCRN1, 24 rows by 80 columns). (green-screen title: '  Print Licencee Exam
Schedule Listing  ')

Row 1 shows the program reference 'SXM636' at column 2, a control line at
column 18, "Date:" at column 65 and the current date with century at column
71 (dd/mm/yyyy). Row 2 shows the reverse-video title at column 18, "Time:"
at column 65 and a time area at column 71 (never filled, see Known Gaps).
Row 3 carries the "Examination Batch#...:" input field; rows 4-12 carry the
detail labels and fields; the red error line is at row 20. Command legends:
'Cmd 01 = Return' at row 22 column 2, 'Cmd 02 = Srch Schedule Batch' at row
22 column 25, 'Cmd 03 = View Detail' at row 22 column 60, 'Cmd 07 = Confirm
Print' at row 23 column 25. A second control line sits at row 21.

---

## Epic 2: Selecting the Exam Batch

---

### US-002 | Enter or Search the Exam Schedule Batch Number

**As a** school administration user,
**I want to** enter or search the examination schedule batch number,
**so that** I can target exactly the exam schedule I want to print.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen is open, then the Examination Batch# field (8 digits) is
  mandatory: pressing any key with the field empty shows "Examination
  Schedule Batch# cannot be blank !" and the field is locked (reverse video,
  cursor placed on it).
- Given I press Cmd 02 (Srch Schedule Batch), then the batch number field is
  cleared and the schedule batch search program (SXM558) opens; the batch
  number it returns is placed in the screen field and immediately validated.
  If I return from the search without a selection, the field stays empty and
  the blank-batch message is shown. (What SXM558 itself presents is Unable
  to determine from source code -- not staged.)
- Given I enter a batch number that is not in the exam schedule master, then
  "Examination Schedule Batch# not exist, please check!" is shown, all detail
  areas are cleared, and the batch number field is locked.
- Given I press Cmd 03 (View Detail) or any other key while the batch number
  is empty, then the blank-batch message is shown (Cmd 03 does not bypass
  the check).

**Business Rules Covered:** BR-003 (Cmd 02 search), BR-004 (batch number
mandatory), BR-005 (batch must exist) -- Business Rules Wiki section 4

#### User Interface

**Fields:** 'Examination Batch#...:' with the 8-digit batch number at row 3
column 31 (zero-suppressed; locked in reverse video with cursor under the
error condition). Error text appears on the red line at row 20.

---

### US-003 | Review the Full Schedule Detail on the Screen

**As a** school administration user,
**I want to** see the full schedule for the selected examination batch,
**so that** I can confirm it is the right batch before printing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid batch number is on the screen, then the detail areas are
  filled with: the centre name (blank when the school has no master record)
  and the schedule date (dd/mm/yyyy); the studio number; the examination
  code and examination name (both blank when the exam has no master
  record); the session start and end times; tea break 1 start/end, lunch
  break start/end and tea break 2 start/end; the schedule status character
  with its description (description blank when the status has no table
  row); up to three examiner slots, each showing the examiner reference
  number, examiner number, one-character type and name; and the creation and
  update audit (user number, user name, date, time).
- Given an examiner's type is '0', then the examiner name is resolved from
  the satellite (licencee) teacher master; for any other type the name is
  resolved from the regular teacher master; when the name cannot be resolved,
  the name shows blank.
- Given the created-by or updated-by user has no user record, then that user
  name shows blank (the user number, date and time still show).
- Note a source defect in the second examiner slot: when that examiner's
  type is '0' (satellite teacher), the assembled name is written into the
  FIRST examiner's name area instead, and the second slot's own name area is
  left as it was; the regular-teacher path of the second slot is unaffected
  (see the Technical Observations of the Complete Functional
  Specification).
- Given I change the batch number (or use search / roll-up / roll-down),
  then the detail areas are reloaded for the new batch on the next pass.
- Note a source risk: the per-school authorization check that was written
  for this screen is commented out in the staged source; as staged, any
  authorised user can review any school's exam schedule (see Known Gaps).

**Business Rules Covered:** BR-006 (full detail fill), BR-007 (examiner
resolution by type) -- Business Rules Wiki section 4

#### User Interface

**Detail area (rows 4-19):** 'Centre / Date........:' row 4 with centre name
(blue, column 35) and date (pink, dd/mm/yyyy, column 44); 'Examination
Studio...:' row 5 (column 31); 'Examination Code.....:' row 6 with code
(column 31) and name (pink, column 40); 'Schedule Start Time..:' /
'Schedule End Time..:' row 8 (hh:mm, columns 31 / 64); tea break 1 row 9,
lunch row 10, tea break 2 row 11 (start at column 31, end at column 64,
break times in yellow); 'Schedule Batch Status:' row 12 with status
character (red, column 31) and description (blue, column 33); examiner rows
13-15 each with reference number (cyan, column 31), examiner number (column
40), type (yellow, column 46) and name (blue, column 48); 'Creation
By..........:' row 16 (user number column 31, name pink column 37);
'Created Date / Time..:' row 17; 'Updated By...........:' row 18;
'Updated Date / Time..:' row 19.

---

## Epic 3: Detail View and Navigation

---

### US-004 | Open the Exam Schedule Detail View (Cmd 03)

**As a** school administration user,
**I want to** open the read-only detail view of the selected batch with Cmd
03,
**so that** I can inspect the schedule in more depth before printing.

**Priority:** P1 -- Should Have | **Confidence:** Medium (the detail program
SXM542 is not staged)

#### Acceptance Criteria

- Given the batch number on screen exists in the exam schedule master and I
  press Cmd 03 (View Detail, F3), then the detail program (SXM542) opens
  with the batch number, the exam's reporting time and from/to dates, the
  exam base number, a one-character option meaning "display only, selection
  not allowed", and the exam type; the screen re-displays when the detail
  view returns.
- Given the batch number is empty and I press Cmd 03, then "Examination
  Schedule Batch# cannot be blank !" is shown (the detail view does not
  open).
- Given the batch number is not in the exam schedule master and I press Cmd
  03, then "Examination Schedule Batch# not exist, please check!" is shown.
- Note: what the detail view itself shows and checks is Unable to determine
  from source code (SXM542 not staged).

**Business Rules Covered:** BR-008 (Cmd 03 read-only detail) -- Business
Rules Wiki section 4

#### User Interface

The 'Cmd 03 = View Detail' legend is at row 22 column 60. No on-screen
change while the detail view is open; on return the screen re-displays with
the batch number unchanged.

---

### US-005 | Step Through Schedule Records with Roll-Up / Roll-Down

**As a** school administration user,
**I want to** step through the exam schedule records one by one,
**so that** I can browse available schedule batches without knowing their
numbers.

**Priority:** P2 -- Could Have | **Confidence:** High

#### Acceptance Criteria

- Given I press roll-up, then the next schedule record in file order is
  taken: its batch number is placed in the Examination Batch# field and the
  screen re-displays with the normal validation and detail reload for that
  batch.
- Given I press roll-down, then the previous schedule record is taken the
  same way.
- Given I roll-up at the last record, then the display wraps around to the
  first record of the schedule master; given I roll-down at the first
  record, then the display wraps around to the last record.
- Note a limitation: the stepping walks the whole schedule master with no
  filter by school, exam or status; note also the source risk that the
  per-school authorization check is commented out (see Known Gaps).

**Business Rules Covered:** BR-009 (roll-up / roll-down with wrap-around) --
Business Rules Wiki section 4

#### User Interface

The display file maps the roll-up and roll-down keys (F16 / F17 style
navigation) to their indicators; the batch number field (row 3 column 31)
receives the batch number of the record now positioned, and the whole detail
area reloads on the next pass.

---

## Epic 4: Confirming the Print

---

### US-006 | Confirm Print: Submit the Batch Print Job

**As a** school administration user,
**I want to** press Cmd 07 (Confirm Print) to send the selected exam
schedule to the printer,
**so that** the licencee exam schedule listing is produced as a printed
report without any further action from me.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the print
program SXM637 is not staged)

#### Acceptance Criteria

- Given a valid batch number is displayed and I press Cmd 07 (Confirm Print,
  F7), then the screen program returns the batch number with the confirm
  outcome and the controller submits a batch print job: job name SXM637, on
  the job queue named by system option 8228, running the print program
  SXM637 with the batch number as its single parameter.
- Given the job queue option (8228) returns a blank or invalid queue name,
  note a source gap: the controller does not verify the option result before
  submitting (see Known Gaps).
- Given the job is submitted, then the controller shows the shared
  job-status display for job 'SXM637' (MSGJOBQ) and the run ends. What the
  job-status screen shows is Unable to determine from source code (its
  display file is not staged).
- Given I press Cmd 07 while a validation message is showing (blank or
  unknown batch), then no job is submitted: the message stays and the screen
  re-displays.
- Note: what the printed report contains and how it is laid out is Unable to
  determine from source code (SXM637 not staged).

**Business Rules Covered:** BR-010 (Cmd 07 returns the batch), BR-012
(job-queue option + SBMJOB), BR-013 (job-status display), BR-014 (report
lives outside the staged members) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Confirm Print' legend is at row 23 column 25. After the
submission the user is taken to the job-status display of the shared program
MSGJOBQ (content: Unable to determine from source code). No print
confirmation message is shown by the controller itself in the staged source.

---

### US-007 | Cancel Without Printing

**As a** school administration user,
**I want to** press Cmd 01 (Return) at any time,
**so that** I can leave the module without printing anything.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return, F1) at any point -- before or after entering
  a batch, with or without errors showing -- then the module ends without
  submitting any job and without any message.
- Given I press Cmd 01, then no batch print job appears on any job queue and
  no job-status display is shown.

**Business Rules Covered:** BR-011 (Cmd 01 cancels) -- Business Rules Wiki
section 4

#### User Interface

The 'Cmd 01 = Return' legend is at row 22 column 2.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| Batch print program not staged | SXM637 (the actual print program) is not staged; the report content, layout, sorting and any filtering are Unable to determine from source code | US-006 |
| Search/detail programs not staged | SXM558 (batch search) and SXM542 (detail view) are not staged; their screens and checks cannot be documented | US-002, US-004 |
| Per-school authorization disabled | The school user authorization check (SCHUAL, message "You are not authorised to access this school.") exists only in commented-out code in both places; as staged, any authorised user can review and print any school's exam schedule | US-003, US-005, US-006 |
| Master file definitions not staged | SXMSDH, SGMEXM, SFCMST, SXMENR, SXMTCH and SCHUAL layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | US-003, US-005 |
| Job queue option unchecked | The controller does not verify MENU16's result: a blank or invalid job queue name from system option 8228 goes straight into the job submission | US-006 |
| Job-status screen unknown | MSGJOBFM (the MSGJOBQ screen) is not staged; what the user sees after submission is Unable to determine from source code | US-006 |
| No print confirmation | The controller shows no confirmation of a successful submission; the user relies on the job-status display and the print output itself | US-006 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank | US-001 |

---

## Considerations for Modernisation

1. **Recover or rebuild SXM637** (and SXM558, SXM542) so the print report,
   the batch search and the detail view can be documented and tested before
   any replacement is scoped.
2. **Re-enable or deliberately retire the per-school authorization check**:
   either restore the commented-out check (message text already exists) or
   record that the restriction is intentionally removed; as staged the module
   exposes every school's exam schedules to every school user.
3. **Validate the job queue name** from system option 8228 before submitting,
   and confirm the submission result to the user (a print-confirmation
   message is absent in the staged source).
4. **Consider a status filter on the roll-up / roll-down navigation** (e.g.
   only active schedule batches) so browsing does not walk voided or
   historical batches.
5. **Remove the dead code** left behind by the commented-out authorization
   check (the unused key list) and the never-raised message 03 (or implement
   the check it describes).
6. **Fill the screen time area** (or remove it) so the header is complete.
7. **Replace the shared date utilities** (DATE10, DAT507) with native IBM i
   date handling.
