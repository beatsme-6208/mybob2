# Account Payable Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Account Payable
Listing module (SPM812CL/SPM812) from the perspective of the people who use it. Stories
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
| Module | Account Payable Listing |
| Primary Program | SPM812 |
| Controller | SPM812CL |
| Menu | Music School Administration -- Account Payable (option number not confirmed from source) |
| Business Area | Music School Administration -- Account Payable |
| Primary Users | Account payable / finance administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM812CL.CLP, SPM812.RPG, SPM812FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (no program-level auth gate) |
| Epic 2: Choosing the Scope and Criteria | US-002, US-003 | School scope, reports, amount filter, email download |
| Epic 3: Scheduling and Accepting | US-004, US-005 | Optional run date/time, Accept, Cancel |
| Epic 4: Job Submission | US-006 | Controller submission of the AP report batch job |

---

## How to Access This Module

This module is accessed from the Account Payable area of the Music School Administration
menu.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Account Payable | (option number not confirmed from source) | SPM812CL |

---

## Epic 1: Access

---

### US-001 | Open the Account Payable Report Selection Screen

**As a** account payable administration user,
**I want to** open the "Account Payable Reports As At" screen and have a temporary
selection area prepared for my run,
**so that** I can schedule an account payable report run.

**Priority:** P0 -- Must Have | **Confidence:** Medium (no program-level auth gate in
the staged controller; menu-level control not confirmed from source)

#### Acceptance Criteria

- Given I open the module, then the screen shows the title "Account Payable Reports As
  At", the system date at the top right, a blank School field with the hint "(Blank =
  all authorised schools)", the three report flags unmarked, the amount field, the
  download Y/N field, and blank Run at Date / Run at Time fields.
- Given I open the module, then a private work-file member is created and used as the
  scratch area for my selected schools; nothing permanent is written while I am on the
  screen.
- Given the staged controller performs no school-user authentication of its own, then
  entry control relies on the menu level (Unable to determine from source code); the
  system should verify on the live system that the menu option is properly protected.
- Given I am signed in with a user profile that is registered in the user preferences,
  then my internal user number is used for the school access checks that follow; if it
  is not registered, the internal user number is 0.

**Business Rules Covered:** BR-001, BR-002, BR-003

#### User Interface

**Screen:** Account Payable Reports As At (SCRN1, 24 rows by 80 columns). Header shows
the program tag 'SPM812', the centred system name, the current date (yellow) and time,
and the screen title. (The DDS screen text "Event performance reporting selection
screen" is copy-paste residue and is not displayed anywhere on the layout.)

---

## Epic 2: Choosing the Scope and Criteria

---

### US-002 | Choose the School Scope for the Run

**As a** account payable administration user,
**I want to** limit the report run to one school I am authorised for, to several schools
via the multi-school picker, or to all my authorised schools by leaving the field blank,
**so that** the report covers exactly the schools I intend.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a school number that exists, then the school's name is displayed next to
  the field and my access authority for that school is checked; if I am not authorised,
  "You are not authorised to access this school." is shown and the field is highlighted.
- Given I key a school number that does not exist, then "School selected does not
  exist." is shown and the field is highlighted.
- Given I leave the school field blank, then the scope is "all authorised schools" and
  the hint "(Blank = all authorised schools)" is shown.
- Given I press Cmd02 (Multi School), then the multi-school picker (SST632) opens
  listing only the schools I am authorised for; I mark the schools I want with 'X' and
  Accept.
- Given the multi-school picker returns with at least one school marked, then the School
  field is blanked, shows "Multi-selected", becomes write-protected for the rest of the
  session, and the marked schools are recorded in my private work-file member.
- Given the multi-school picker returns with nothing marked, then the School field is
  released, shows "(Blank = all authorised schools)", and the scope is "all authorised".
- Given the School field is write-protected (multi mode), then the single-school
  existence/authority checks are skipped.

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-007

#### User Interface

School field at row 6, column 23 (3-digit number, blank-allowed) with the resolved name
at row 6, column 28 (40 chars). The '(X)' marker is shown at row 8, column 28. Command
labels: 'Cmd 02 = Multi School' at row 23, column 26.

---

### US-003 | Select the Reports and the Additional Criteria

**As a** account payable administration user,
**I want to** choose which of the three account payable reports to run, set a minimum
record amount, and choose whether the data is emailed to me in Excel format,
**so that** the run produces exactly what I need.

**Priority:** P0 -- Must Have | **Confidence:** High (criteria collection); Medium
(how the report job applies them -- SPM813JQ not staged)

#### Acceptance Criteria

- Given I mark at least one of the three report flags with 'X'
  (1. Details by School,Base, Course - Unit; 2. Summary By School, Item Month; 3. Detail
  by Student with Contact - Information), then the selection is accepted; given I mark
  none, then "At least one report must be selected." is shown and all three fields are
  highlighted.
- Given I enter a minimum amount in "Print Records With Amount >=", then only records at
  or above that amount are expected in the reports; given I leave it 0 or blank, then
  all records are included ("0 for all records").
- Given I enter 'Y' or 'N' in the "To receive data in EXCEL format by- email Y/N ?"
  field, then the choice is accepted; given I enter anything else, then "Please enter
  'Y'-Yes or 'N'-No for download data." is shown and the field is highlighted.
- Given I choose 'Y' for the email download but my user has no email address in the
  employee master, then "You do not have email address in employee master." is shown --
  but note this is a WARNING: the selection is still accepted and the job is still
  submitted with 'Y' (the staged source does not block).
- Given I press Accept, then the three report flags, the amount, and the download flag
  are passed to the report job unchanged.

**Business Rules Covered:** BR-008, BR-009, BR-010, BR-011

#### User Interface

Report flags at rows 9, 10, 11 (column 29, one character each) with the labels at
column 32; "Report(s) Include" at row 8, column 10. Additional criteria: label at row
13, amount field at row 14, column 40 (two decimals) with "( 0 for all records )" at
row 14, column 50; download field at row 16, column 58 with the two-line label at row
16, column 10.

---

## Epic 3: Scheduling and Accepting

---

### US-004 | Optionally Schedule the Report Run for a Later Date and Time

**As a** account payable administration user,
**I want to** give a Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS), or leave both
blank to run now,
**so that** the report is produced at a time that suits me.

**Priority:** P1 -- Should Have | **Confidence:** Medium (time-component validation has
a known anomaly -- see US-005 note and Known Gaps)

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank, then no schedule validation runs
  and the job is submitted immediately on Accept.
- Given I give a time but no date, then "Invalid Run at Date entered." is shown and the
  date field is highlighted.
- Given I give a date that is not a real calendar date, then "Invalid Run at Date
  entered." is shown and the date field is highlighted.
- Given I give a date outside the allowed year range, then the message supplied by the
  shared year-range program is shown and the date field is highlighted.
- Given I give a date earlier than today, then "Run at Date cannot be before Current
  Date." is shown and the date field is highlighted; today and future dates are accepted.
- Given I give a date but leave the time zero, then "Run at Time can only be 0 if the
  Run at Date is blank." is shown and the time field is highlighted.
- Given I give a time after 23:59:59, then "Invalid Run at Time entered." is shown and
  the time field is highlighted.
- Given the date is today and the time is earlier than the current system time, then
  "Invalid Run at Time entered." is shown and the time field is highlighted.
- Given the time-component check (minute and second within 00-59): as staged, the whole
  time value is compared against 59 for the "seconds" component, so only times
  00:00:01 to 00:00:59 pass; the intended behaviour (any HH:MM:SS with valid components)
  differs -- verify against the live system.

**Business Rules Covered:** BR-012, BR-013, BR-014, BR-015, BR-016

#### User Interface

"Run at Date.......:" label at row 18, column 10, field at row 18, column 30
(DD/MM/YYYY edit) with the format hint at row 18, column 42; "Run at Time.......:" label
at row 19, column 10, field at row 19, column 30 (HH:MM:SS edit) with the hint at row
19, column 42.

---

### US-005 | Accept the Selection or Cancel the Run

**As a** account payable administration user,
**I want to** Accept my selection to start the report run, or Return to discard it,
**so that** I control whether and when the job is submitted.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd07 (Accept Selections), then: in
  single-school mode with a school keyed, that school is written into my private
  work-file member (if not already there); the module returns status 'OK' and closes.
- Given I press Cmd07 with any validation failing, then the screen redisplays the
  relevant error (Accept is processed only after the validation chain passes).
- Given I press Cmd01 (Return) at any time, then the module returns status 'KA' and
  closes without recording anything.
- Given the module returned 'KA', then my private work-file member is deleted, all file
  overrides are removed, and no job is submitted.

**Business Rules Covered:** BR-017, BR-019

#### User Interface

Command labels at row 23: 'Cmd 01 = Return' at column 2, 'Cmd 07 = Accept Selections' at
column 54. The error line (red) is at row 21.

---

## Epic 4: Job Submission

---

### US-006 | Have the Report Job Submitted and Announced Automatically

**As a** account payable administration user,
**I want to** the accepted selection to be turned into a batch job automatically,
**so that** I do not need any further steps and I am informed the job has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program SPM813JQ is not
staged; report contents and Excel email delivery cannot be documented)

#### Acceptance Criteria

- Given the module returned 'OK', then the controller resolves the target job queue from
  the system options table (question 8228 via the shared options program) and submits
  the report program SPM813JQ as batch job named AP_RPT on that queue, passing the
  report flags, the scope flag, my work-file member name, the amount, and the download
  flag.
- Given I gave a Run at Date, then the job is scheduled for that date and time; given I
  did not, then the job is submitted to run immediately.
- Given the job is submitted, then the controller announces it with the shared message
  program (message source 'AP_Rpt') and removes all file overrides.
- Given the job runs, then it reads my private work-file member to determine the school
  scope (specific schools when recorded; otherwise all authorised schools); the
  member is NOT deleted on the Accept path -- it is retained for the job.
- Given the report contents, the application of the amount filter, the "all authorised
  schools" resolution, and the Excel email delivery: Unable to determine from source
  code (SPM813JQ not staged).

**Business Rules Covered:** BR-018, BR-019, BR-011, BR-010

#### User Interface

None -- the submission happens after the screen closes; the user returns to the menu and
sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Report program not staged | SPM813JQ is not in staging; report contents, amount-filter behaviour, all-schools resolution, and Excel email delivery cannot be documented. | US-003, US-006 |
| No program-level auth gate | The staged controller performs no school-user authentication, unlike the rest of the module family; menu-level control must be verified live. | US-001 |
| Email check is not blocking | Choosing 'Y' with no email address shows a warning but the run still proceeds with 'Y'. | US-003 |
| Run-at-time anomaly | As staged, scheduled times only 00:00:01 to 00:00:59 pass the component check; the intended HH:MM:SS behaviour differs. Shared template quirk. | US-004 |
| Work file repurposed | The scratch file is the multi-purpose WRKDLC ("Delivery Charge Work File"); only the store field is used here. | US-005, US-006 |
| Options question 8228 undocumented | The job queue for AP report jobs comes from system options question 8228; its description is not staged. | US-006 |

---

## Considerations for Modernisation

1. **Add the standard entry gate** (or document the accepted menu-level control).
2. **Make the email-download check explicitly blocking or informational.**
3. **Fix the time-component validation** (proper modulo; or native time handling).
4. **Recover or rebuild SPM813JQ** before any migration.
5. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505, DAT506,
   DAT507, IDATE) with native IBM i date/time handling.
6. **Clean up the legacy residue** (commented-out files/loops, unused error message,
   copy-pasted DDS text) and re-document the WRKDLC repurposing.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SPM812CL_Account_Payable_Listing\SPM812FM.DSPF*
