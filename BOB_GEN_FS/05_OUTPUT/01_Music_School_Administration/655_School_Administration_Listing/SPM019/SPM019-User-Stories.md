# School Administration Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**

Version 2.0 | December 2026

---

## About This Document

User stories for the School Administration Listing module (S No S655, called program
SPM019CL, inner program SPM019). Business View v2 standard: plain business language,
testable acceptance criteria, every criterion traceable to the staged source. Where the
staged source cannot prove a behaviour, the criteria say "Unable to determine from source
code."

## Metadata

| Item | Value |
|---|---|
| Module | S655 School Administration Listing |
| Primary Program | SPM019 (RPG selection program) |
| Controller | SPM019CL (CL controller) |
| Menu | School Administration Listing |
| Access Level | No controller-level authentication program call; menu and object authority, plus in-program school authorisation check (SGM527) |
| Source Files | SPM019.RPG (391 lines), SPM019CL.CLP (75 lines), SPM019FM.DSPF (104 lines) in 01_SOURCE_FILE\SPM019CL_School_Administration_Listing\ |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Choose what to report | US-655-001, US-655-002 |
| Epic 2: Choose the school scope | US-655-003, US-655-004 |
| Epic 3: Schedule and submit | US-655-005, US-655-006, US-655-007, US-655-008 |

## How to Access This Module

From the menu system, select S No S655 "School Administration Listing". The controller
opens the selection screen, titled "School Administration Listing", with the current system
date and time displayed for reference.

## Epic 1: Choose what to report

### US-655-001 | Select the report month

As a school administration user, I want to pick the month the listing should cover
(year/month), so that I can produce the listing for any past or current month.

Acceptance criteria:

- The month field accepts a 6-digit year/month value.
- Leaving the month blank shows "Report month must not be blank !".
- A value that does not form a valid calendar month (for example month 13) shows
  "Report month must be in YYYYMM format."
- A month outside the allowed year range is rejected with the message supplied by the
  year-range utility (DAT506).
- A month later than the current system month shows "Report month must be <= system month."

Source: SPM019.RPG lines 81-124.

### US-655-002 | Select the reports to include

As a school administration user, I want to mark which of the two reports to produce
("1. Details By School, Student #" and "2. Summary By School"), so that I can request one or
both reports in a single run.

Acceptance criteria:

- Each report is marked with the letter X.
- Marking neither report shows "At least one report must be selected."
- Marking both reports is accepted, and both marks are passed to the batch job.

Source: SPM019.RPG lines 127-135; SPM019FM.DSPF lines 60-75.

## Epic 2: Choose the school scope

### US-655-003 | Choose the school scope

As a school administration user, I want to run the listing for all my authorised schools, or
for one specific school, so that the listing matches my responsibility.

Acceptance criteria:

- Leaving the school number blank displays "(Blank = all authorised schools)", and the batch
  job is told to cover all authorised schools (scope flag N).
- Entering a school number that does not exist shows "School selected does not exist."
- Entering a school the user is not authorised for shows "You are not authorised to access
  this school."
- A valid, authorised school displays the school name and is stored in the selection work
  file (scope flag Y).

Source: SPM019.RPG lines 61-78, 262-295, 299-334; SPM019FM.DSPF line 377.

### US-655-004 | Multi-select schools

As a school administration user, I want to select several schools at once from a list, so
that I can produce one combined listing.

Acceptance criteria:

- Cmd 02 (Multi School) opens the multi-school selection screen (SST632).
- The list shows only schools that have an active status record and for which the user has
  authorisation; listed schools are preselected.
- Accepting the list stores the chosen schools in the selection work file; back on the main
  screen the school number field becomes non-editable and the school name area shows
  "Multi-selected".
- Returning from the multi-select screen without a selection clears any previous selection
  and the main screen shows "(Blank = all authorised schools)".

Source: SPM019.RPG lines 61-75; SST632.rpg lines 51-88, 109-144, 212-231.

## Epic 3: Schedule and submit

### US-655-005 | Get immediate validation feedback

As a school administration user, I want errors shown on the screen immediately, so that I
can correct my entry without losing the rest of the selection.

Acceptance criteria:

- Every rule in the Business Rules Wiki section 6 (Validation Rules) is enforced on the
  screen before acceptance.
- On an error, the screen keeps the entered values (KEEP) and the rejected field is
  highlighted in the pick colour.
- A previously shown error is not automatically cleared when the user corrects a report mark
  (the clear-error line in the source is commented out); it is replaced by the next error or
  remains until the screen is closed.

Source: SPM019.RPG lines 81-244, 134 (commented-out clear line); SPM019FM.DSPF KEEP keyword.

### US-655-006 | Run the listing immediately

As a school administration user, I want to run the listing now by leaving the run-at date
and run-at time blank, so that I get the report as soon as possible.

Acceptance criteria:

- With both fields blank, the job is submitted to the job queue immediately on acceptance.
- A run-at date with a zero time is rejected with "Run at Time can only be 0 if the Run at
  Date is blank."
- On acceptance, the user receives a job queue confirmation message (MSGJOBQ).

Source: SPM019.RPG lines 140-152, 209-213; SPM019CL.CLP lines 55-71.

### US-655-007 | Schedule the listing for a future date and time

As a school administration user, I want to schedule the listing for a future date and time,
so that the report is produced when I need it (for example at month end).

Acceptance criteria:

- The date is entered in DD/MM/YYYY form and the time in HH:MM:SS form.
- An invalid date is rejected with "Invalid Run at Date entered."
- A date earlier than the current date is rejected with "Run at Date cannot be before
  Current Date."
- An out-of-range time, or minutes or seconds above 59, is rejected with "Invalid Run at
  Time entered."
- When the date is the current date, a time earlier than the current system time is rejected
  with "Invalid Run at Time entered."
- On acceptance, the job is scheduled on the given date and time (SCDDATE/SCDTIME) instead of
  running immediately.

Source: SPM019.RPG lines 149-244; SPM019CL.CLP lines 55-64.

### US-655-008 | Cancel without running

As a school administration user, I want to cancel the selection, so that nothing is run and
no temporary data is left behind.

Acceptance criteria:

- Cmd 01 (Return) cancels the selection.
- On cancel, the controller removes the temporary work file member (ZAPMBR) and releases all
  database overrides (DLTOVR *ALL); no job is submitted.

Source: SPM019CL.CLP lines 40-42, 73-74.

## Known Gaps and Business Risks

- The batch report program (SPM020JQ) is not staged; what the user actually receives (report
  contents and layout) is unable to determine from source code.
- The controller makes no authentication program call; access control relies on the calling
  menu, IBM i object authority, and the in-program school authorisation check (see Business
  Rules Wiki section 9).
- "Cmd 04 = Multi Course Unit" is printed on the screen but has no handler in the staged
  selection program; its effect is unable to determine from source code.

## Considerations for Modernisation

- One scheduled job instead of a work-file hand-off across the job boundary.
- A centralised school-authorisation service instead of the logic duplicated in SGM527,
  SST632 and SPM019.
- A standard date component instead of seven mixed date utilities.
- A form-based front end with server-side re-validation mapped onto the existing rules.
