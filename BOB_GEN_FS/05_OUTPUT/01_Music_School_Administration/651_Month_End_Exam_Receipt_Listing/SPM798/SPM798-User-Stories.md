# Month-End Exam Receipt Listing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Month-End
Exam Receipt Listing module (SPM798CL/SPM798) from the perspective of the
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
| Module | Month-End Exam Receipt Listing (S651) |
| Primary Program | SPM798 |
| Controller | SPM798CL |
| Batch report generator | SPM799JQ (submitted as job SPM799JQ) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Examinations / Receipts |
| Primary Users | School / finance administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM798CL.CLP, SPM798.RPG, SPM798FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check) |
| Epic 2: Choosing the Criteria | US-002, US-003 | Year/month selection, report format options |
| Epic 3: Scheduling | US-004 | Optional run at date/time for the report job |
| Epic 4: Accepting or Cancelling | US-005 | Accept after full validation, or cancel |
| Epic 5: Job Submission | US-006 | Controller submission of the batch listing job and announcement |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Month-End Exam Receipt Listing" (S No 651; option number not confirmed from
source). Entry is protected by the standard school-user access check (user
group 'SCH', minimum access level 1, program name 'SPM798').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM798CL |

---

## Epic 1: Access

---

### US-001 | Open the Month-End Exam Receipt Listing Selection Screen

**As a** school or finance administration user,
**I want to** open the "Examination Receipt Listing Printing" screen,
**so that** I can arrange a month-end examination receipt listing run.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SPM798'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SPM798', the title "Examination Receipt Listing Printing", the current
  date and time, a blank Year/Month field with the format hint "(yyyymm)",
  the two unmarked report options "Summary By School,Exam Grade" and "Detail
  By School,Payer,Exam Grade", the Run at Date pre-filled with today's date,
  and the Run at Time at 0.
- Given I am on the screen, then nothing is printed until I press Cmd 07
  (Accept Print) with a fully valid selection.

**Business Rules Covered:** BR-001 (entry access check), BR-008 (schedule
date pre-filled with today) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Month-End Exam Receipt Listing -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen title: 'Examination Receipt
Listing Printing')

Header row 1 shows the program reference 'SPM798' at column 2, a control line
at column 18, "Date.:" at column 63 and the current system date at column 70.
Row 2 shows the title "  Examination Receipt Listing Printing  " at column
18, "Time.:" at column 63 and the current system time at column 70. Command
labels: 'Cmd 01 = Return' at row 22 column 2 and 'Cmd 07 = Accept Print' at
row 22 column 59 (red). The red error line is at row 20.

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Year and Month for the Listing

**As a** school or finance administration user,
**I want to** choose the year and month that the listing reports on,
**so that** the month-end examination receipt listing covers exactly the
period I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave Year/Month blank and press Cmd 07 (Accept Print), then
  "Printing Year / Month must not be blank !" is shown and the field is
  locked until a value is entered.
- Given I enter a value that cannot form a real calendar month (for example a
  month number above 12), then "Year/Month must be in YYYYMM format." is
  shown and the field is locked.
- Given the year is outside the allowed range, then the message supplied by
  the shared year-range program is shown and the field is locked.
- Given I enter a valid year/month, then it is accepted and, on Accept, is
  passed to the listing job as the reporting period.

**Business Rules Covered:** BR-002, BR-003, BR-004 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Month-End Exam Receipt Listing -- selection screen (green-screen
title: 'Examination Receipt Listing Printing'). "To Print Examination Listing
For" at row 5; "Year / Month.......:" label at row 7, column 16 with the
Year/Month field at row 7, column 38 (6-digit number, zero decimals,
zero-suppress display, blank-allowed) and the format hint "(yyyymm)" at
column 47.

---

### US-003 | Choose Which Report Formats to Print

**As a** school or finance administration user,
**I want to** choose the summary listing, the detail listing, or both,
**so that** the run produces exactly the reports I need for the month-end
close.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark neither option with 'X' and press Cmd 07, then "Please select
  at least one option !" is shown and both option fields are locked.
- Given I mark an option with anything other than 'X', then "Please select by
  'X' only !" is shown and that option field is locked.
- Given I mark the Summary option only, then only the summary listing
  (grouped by school and exam grade) is requested.
- Given I mark the Detail option only, then only the detail listing (by
  school, payer and exam grade) is requested.
- Given I mark both options, then both listings are requested (the source
  imposes no restriction on combining them).

**Business Rules Covered:** BR-005, BR-006, BR-007 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Month-End Exam Receipt Listing -- selection screen (green-screen
title: 'Examination Receipt Listing Printing'). "Report To Print:" at row 9,
column 16; the summary option box at row 10, column 16 with the label
"Summary By School,Exam Grade" at column 19; the detail option box at row 11,
column 16 with the label "Detail By School,Payer,Exam Grade" at column 19.

---

## Epic 3: Scheduling

---

### US-004 | Optionally Schedule the Report Run for a Later Date and Time

**As a** school or finance administration user,
**I want to** either run the listing now or schedule it for a later date and
time,
**so that** the report is produced at a time that suits the month-end
process.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I clear the pre-filled Run at Date and leave the Run at Time at 0,
  then no schedule validation runs and, on Accept, the job is submitted
  immediately.
- Given I press Cmd 07 with the pre-filled today's date and the time still at
  0, then "Run at Time can only be 0 if the Run at Date is blank." is shown
  and the time field is locked (a time is required whenever a date is
  present).
- Given I enter a Run at Time but leave the Run at Date blank, then
  "Invalid Run at Date entered." is shown and the date field is locked.
- Given I enter a Run at Date that is not a real calendar date, then
  "Invalid Run at Date entered." is shown and the date field is locked; given
  the date is outside the allowed year range, then the message supplied by
  the shared year-range program is shown and the date field is locked.
- Given I enter a Run at Date earlier than today, then "Run at Date cannot be
  before Current Date." is shown and the date field is locked; today and
  later dates are accepted.
- Given I enter a Run at Time after 23:59:59, or a minute or second component
  greater than 59, then "Invalid Run at Time entered." is shown and the time
  field is locked.
- Given the Run at Date is today and the Run at Time is not after the current
  system time, then "Invalid Run at Time entered." is shown and the time
  field is locked.

**Business Rules Covered:** BR-009 to BR-014 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Month-End Exam Receipt Listing -- selection screen (green-screen
title: 'Examination Receipt Listing Printing'). "Schedule Date/Time:" at row
14, column 16; "Run at Date.........:" label at row 15, column 16 with the
date field at row 15, column 38 (day/month/year display) and the format hint
"(dd/mm/yyyy)" at column 49; "Run at Time.........:" label at row 16, column
16 with the time field at row 16, column 38 (hh:mm:ss display) and the format
hint "(hh:mm:ss)" at column 49.

---

## Epic 4: Accepting or Cancelling

---

### US-005 | Accept the Selection or Cancel the Run

**As a** school or finance administration user,
**I want to** accept my selection to start the listing run, or return to
discard it,
**so that** I control whether and when the report job is submitted.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept Print), then
  the screen closes and the selections (year/month, the two format flags, and
  the schedule date/time) are handed to the controller for job submission.
- Given I press Cmd 07 while any validation is failing, then the screen
  re-displays the relevant error with the affected field(s) locked; Accept is
  processed only after a pass in which every check succeeds.
- Given I press Cmd 01 (Return) at any time, then the module closes, no job
  is submitted, and no temporary data is left behind (this module uses no
  working files).
- Given I press Cmd 02, then the display file defines this command but the
  staged program contains no handling for it; its effect is Unable to
  determine from source code (see Known Gaps).

**Business Rules Covered:** BR-015, BR-017 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Month-End Exam Receipt Listing -- selection screen (green-screen
title: 'Examination Receipt Listing Printing'). Command labels at row 22:
'Cmd 01 = Return' at column 2, 'Cmd 07 = Accept Print' at column 59 (red).
The error line (red, high intensity) is at row 20; affected fields are shown
reverse video and locked until the error is cleared.

---

## Epic 5: Job Submission

---

### US-006 | Have the Report Job Submitted and Announced Automatically

**As a** school or finance administration user,
**I want to** the accepted selection to be turned into a batch job
automatically,
**so that** I do not need any further steps and I am informed that the job
has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program
SPM799JQ is not staged; report contents and layout cannot be documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured print job queue name from system option 8228 (via the shared
  option-lookup program) and submits the batch listing program SPM799JQ as
  batch job SPM799JQ on that queue, passing my internal user number, the
  year/month, and the two format flags.
- Given I gave a Run at Date and Run at Time, then the job is scheduled to
  start at that date and time; given I did not (date cleared), then the job
  is released to the job queue for immediate processing.
- Given the job is submitted, then a confirmation message about the submitted
  job is displayed (shared job-queue message program, message source
  'SPM799JQ').
- Given the job runs, then it produces the summary and/or detail exam receipt
  listing(s) for the requested year/month; the report contents and layout:
  Unable to determine from source code (SPM799JQ not staged).
- Given the listing covers financial (exam fee receipt) data for all schools,
  then whether the listing is restricted to the schools I am authorized for
  is: Unable to determine from source code (no in-program school filter in
  the staged source; the batch program is not staged).

**Business Rules Covered:** BR-015, BR-016, BR-018 (Business Rules Wiki,
section 4)

#### User Interface

None -- the submission happens after the screen closes; the user returns to
the menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Report program not staged | SPM799JQ is not in staging; report contents, layout, and whether the listing is restricted to the user's authorized schools cannot be documented. | US-006 |
| No in-program school authorization | The internal user number is passed to the screen program but never used there; unlike some sibling listing modules, this module's staged source has no per-school authority filter. | US-006 |
| Staged date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable. | US-001, US-004 |
| Cmd 02 defined but unhandled | The display file defines command function 02, but the staged program has no handler for it; its effect is Unknown. | US-005 |
| Menu control record chained but unused | The program reads a menu control record at start (its two same-named control lines fill the screen control lines); any other contribution is Unknown. | US-001 |
| Display file declares a print portion | The display file declaration includes a print portion, but no output specification in the staged selection program references it; the actual listing is produced by the batch program. | US-001 |
| Pre-filled schedule date | The screen starts with today's date in Run at Date and 0 in Run at Time; accepting without editing is rejected (a time is required when a date is present). As-coded behaviour, reported as-is. | US-004, US-005 |
| Option 8228 undocumented | The job queue for the listing job comes from system option 8228; the option's description is not staged. | US-006 |

---

## Considerations for Modernisation

1. **Recover or rebuild SPM799JQ** (the batch report generator) so the
   end-to-end report behaviour, including school scoping, is known.
2. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native IBM i date/time handling.
3. **Decide the fate of Cmd 02** (wire it to the intended function or remove
   the command-function definition).
4. **Remove or explain the unused display-file print portion** and the menu
   control record read if it is not needed.
5. **Clarify the authorization model** for the listing scope: the internal
   user number is available at entry but unused in the screen program; decide
   whether the report should be restricted to the user's authorized schools.
6. **Reconsider the pre-filled schedule date** so that the "run now" default
   is not rejected by the time-required rule.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing\SPM798FM.DSPF*
