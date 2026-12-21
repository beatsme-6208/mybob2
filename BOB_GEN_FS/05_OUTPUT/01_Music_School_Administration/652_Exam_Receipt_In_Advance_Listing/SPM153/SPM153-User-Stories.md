# Exam Receipt In Advance Listing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam
Receipt In Advance Listing module (SPM153CL/SPM153) from the perspective of
the people who use it. Stories are written in plain business language,
grouped by theme, so that business stakeholders, product owners, and testers
can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Receipt In Advance Listing (S652) |
| Primary Program | SPM153 |
| Controller | SPM153CL |
| Batch report generator | SPM154JQ (submitted as job EXM_RIA) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Examinations / Receipts |
| Primary Users | Authorized users of the calling menu (no in-program entry check found in the staged source) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM153CL.CLP, SPM153.RPG, SPM153FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen |
| Epic 2: Choosing the Criteria | US-002, US-003, US-004 | School selection, report date as at, report options and Excel download |
| Epic 3: Scheduling | US-005 | Optional run at date/time for the report job |
| Epic 4: Accepting or Cancelling | US-006 | Accept after full validation, or cancel (work file cleaned up) |
| Epic 5: Job Submission | US-007 | Controller submission of the batch listing job and announcement |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Exam Receipt In Advance Listing" (S No 652; option number not confirmed from
source). The staged controller performs no program-access call (no SGM580, no
GETUSR, no SGM527 at entry): access is enforced by the calling menu and by
IBM i object authority on the programs and files. This is a deviation from
sibling listing modules (for example S651, which gates entry with SGM580) and
is reported in Known Gaps.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM153CL |

---

## Epic 1: Access

---

### US-001 | Open the Exam Receipt In Advance Listing Selection Screen

**As a** authorized user of the Music School Administration menu,
**I want to** open the "Exam Receipt In Advance Listing" selection screen,
**so that** I can arrange a listing of examination fee receipts received in
advance as at a chosen date.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then no in-program entry check is
  performed in the staged source (no SGM580, no GETUSR, no SGM527 at entry);
  whether I may open the module is enforced by the calling menu and by IBM i
  object authority. This deviation from sibling modules is reported in Known
  Gaps.
- Given the module starts, then the controller allocates a private per-run
  member of the school-selection work file (WRKDLC) before the screen opens,
  so that my selection will be carried to the batch job without affecting
  anyone else's.
- Given the screen opens, then it shows the program reference 'SPM153', the
  title "Exam Receipt In Advance Listing", the current date and time, the
  school area showing "(Blank = all authorised schools)", the Report Date As
  At pre-filled with today's date, the two unmarked report options "1.
  Details by School" and "2. Summary By School, Exam Grade", the Excel
  download question "To receive data in EXCEL format by- email Y/N ?", and
  blank Run at Date and Run at Time fields.
- Given I am on the screen, then no job is submitted until I press Cmd 07
  (Accept Selections) with a fully valid selection.

**Business Rules Covered:** BR-001, BR-002 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen title: 'Event performance
reporting selection screen' -- likely copy text from a related module; the
on-screen title is "Exam Receipt In Advance Listing")

Row 1 shows the program reference 'SPM153' at column 3, a control line at
column 20 (reverse video), "Date:" at column 65 and the current system date
at column 71. Row 2 shows the title "Exam Receipt In Advance Listing" at
column 20 (reverse video) and a control line at column 2; "Time:" at column
65 and the current system time at column 71. Command labels at row 23:
'Cmd 01 = Return' at column 2, 'Cmd 02 = Multi School' at column 26, and
'Cmd 07 = Accept Selections' at column 54 (red). The red error line is at
row 21.

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose Which Schools the Listing Covers

**As a** authorized user,
**I want to** limit the listing to a school I type in, to a set of schools I
pick from a multi-school selection, or leave the choice blank,
**so that** the listing covers exactly the schools I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the school area blank and do not run the multi-school
  selection, then the screen shows "(Blank = all authorised schools)" and the
  listing is requested for the full scope (the actual scope applied by the
  batch job: Unable to determine from source code -- SPM154JQ not staged).
- Given I type a school number directly and that number is not in the school
  master, then "School selected does not exist." is shown and the school
  fields are locked until I correct the value.
- Given I type a school number directly that exists but I am not authorized
  for, then "You are not authorised to access this school." is shown and the
  school fields are locked.
- Given I press Cmd 02 (Multi School), then the shared multi-school
  selection opens listing only schools that carry the selectable indicator
  and for which I hold school access authority; the schools I mark are
  written into the private per-run work file (one record per selected
  school) and the screen school line changes to "Multi-selected".
- Given the multi-school selection returns no selection, then the screen
  school line reverts to "(Blank = all authorised schools)" and the school
  flag will be 'N'; note that a previously typed school number is NOT
  cleared by a no-selection multi-select run and is re-validated on accept
  (as-coded behaviour, see Known Gaps).
- Given I selected at least one school (direct entry or multi-select) when I
  accept, then the school flag returned to the controller is 'Y' and the
  batch job is passed the name of the per-run work file member carrying the
  selected school number(s).

**Business Rules Covered:** BR-003 to BR-006 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen.
"School.....:" at row 5, column 10; the school number field at row 5,
column 23 (3-digit number, zero decimals, zero-suppress display, blank-
allowed; highlighted and locked while a school error is shown; display-only
after a multi-select); the school description line at row 5, column 28
("(Blank = all authorised schools", or the school name, or "Multi-selected").

---

### US-003 | Choose the Report Date As At

**As a** authorized user,
**I want to** choose the date as at which the exam receipts in advance are
listed,
**so that** the listing reflects the receipts position at exactly the date I
need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen opens, then the Report Date As At field is pre-filled with
  today's date.
- Given I leave the Report Date As At blank (zero) and press Cmd 07, then
  "Report date as at must not be blank !" is shown and the field is locked.
- Given I enter a value that is not a real day/month/year calendar date,
  then "Report date as at must be in YYYYMM format." is shown and the field
  is locked (the message text is stale relative to the full DDMMYYYY check --
  see Known Gaps).
- Given I enter a report date on or before 01/05/2016, then "Report date as
  at must be >= 01/5/2016." is shown and the field is locked; note the coded
  check rejects 01/05/2016 itself (the earliest accepted date is 02/05/2016)
  -- reported as coded.
- Given the report date is outside the allowed system year range, then the
  message supplied by the shared year-range program is shown and the field is
  locked.
- Given I enter a valid report date, then it is accepted and, on Accept, is
  passed to the listing job in year-month-day form.

**Business Rules Covered:** BR-007 to BR-011 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen. "Report
Date As At:" at row 8, column 10 with the report date field at row 8, column
30 (day/month/year display; highlighted and locked while a report-date error
is shown).

---

### US-004 | Choose the Report Options and the Excel Download

**As a** authorized user,
**I want to** choose which report(s) the run produces and whether the data
is also delivered to me in Excel format by e-mail,
**so that** the run produces exactly the report content I need in the
delivery form I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 07 and neither report option contains 'X', then "At
  least one report must be selected." is shown and both option fields are
  locked.
- Given I mark "1. Details by School" with 'X' and leave the other option
  blank, then the details-by-school listing is requested and the selection is
  accepted.
- Given I mark "2. Summary By School, Exam Grade" with 'X' and leave the
  other option blank, then the summary by school and exam grade listing is
  requested and the selection is accepted.
- Given I mark both options with 'X', then both listings are requested (the
  source imposes no restriction on combining them).
- Given I answer the Excel download question with anything other than 'Y' or
  'N' (including blank), then "Please enter 'Y'-Yes or 'N'-No for download
  data." is shown and the answer field is locked.
- Given I answer 'Y' and my employee record has no e-mail address, then
  "You do not have email address in employee master." is shown; as coded the
  answer field is NOT locked and the run can still be accepted (the check is
  advisory -- see Known Gaps).
- Given I answer 'Y' and my employee record has an e-mail address, then the
  download flag is accepted and passed to the batch job (the e-mail delivery
  itself is produced by the batch program: Unable to determine from source
  code -- SPM154JQ not staged).

**Business Rules Covered:** BR-012 to BR-014 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen. "Report(s)
Include" at row 10, column 10; "(X)" at row 10, column 29; the details
option box at row 12, column 30 with the label "1. Details by School" at
column 32 (highlighted and locked while an option error is shown); the
summary option box at row 13, column 30 with the label "2. Summary By School,
Exam Grade" at column 32 (highlighted and locked while an option error is
shown). "To receive data in EXCEL format by- email Y/N ?" at row 15, columns
10 to 57; the answer field at row 15, column 58 (highlighted and locked
while a download error is shown).

---

## Epic 3: Scheduling

---

### US-005 | Optionally Schedule the Run for a Later Date and Time

**As a** authorized user,
**I want to** either run the listing now or schedule it for a later date and
time,
**so that** the report is produced at a time that suits the examination
process.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both the Run at Date and the Run at Time blank (their
  initial state), then no schedule validation runs and, on Accept, the job is
  submitted for immediate processing.
- Given I enter a Run at Time but leave the Run at Date blank, then
  "Invalid Run at Date entered." is shown and the date field is locked.
- Given I enter a Run at Date but leave the Run at Time at 0, then "Run at
  Time can only be 0 if the Run at Date is blank." is shown and the time
  field is locked.
- Given I enter a Run at Date that is not a real calendar date, then
  "Invalid Run at Date entered." is shown and the date field is locked; given
  the date is outside the allowed year range, then the message supplied by
  the shared year-range program is shown and the date field is locked.
- Given I enter a Run at Date earlier than today, then "Run at Date cannot be
  before Current Date." is shown and the date field is locked; today and
  later dates are accepted.
- Given I enter a Run at Time outside 00:00:00 to 23:59:59, or a minute or
  second component greater than 59, then "Invalid Run at Time entered." is
  shown and the time field is locked.
- Given the Run at Date is today and the Run at Time is strictly earlier than
  the current system time, then "Invalid Run at Time entered." is shown and
  the time field is locked; a time equal to the system time is accepted.

**Business Rules Covered:** BR-015 to BR-018 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen. "Run at
Date.......:" at row 18, column 10 with the date field at row 18, column 30
(day/month/year display) and the format hint "(DD/MM/YYYY)" at column 42
(highlighted and locked while a run-at-date error is shown); "Run at
Time.......:" at row 19, column 10 with the time field at row 19, column 30
(hh:mm:ss display) and the format hint "(HH:MM:SS)" at column 42
(highlighted and locked while a run-at-time error is shown).

---

## Epic 4: Accepting or Cancelling

---

### US-006 | Accept the Selection or Cancel the Run

**As a** authorized user,
**I want to** accept my selection to start the listing run, or return to
discard it,
**so that** I control whether and when the report job is submitted, and no
leftover temporary data remains if I change my mind.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept Selections),
  then a directly entered school (if any) is written into the private per-run
  work file, and the selections (report date as at, both report flags, the
  school flag 'Y' or 'N', the Excel download answer, and any schedule
  date/time) are handed to the controller for job submission.
- Given I press Cmd 07 while any validation is failing, then the screen
  re-displays the relevant error with the affected field(s) locked; Accept is
  processed only after a pass in which every check succeeds.
- Given I press Cmd 01 (Return) at any time, then the module closes, no job
  is submitted, and the controller deletes the private per-run work file
  member so no leftover temporary data remains.
- Given I press Cmd 02, then the multi-school selection opens (see US-002);
  on a plain Return there the per-run work file is cleared and the screen
  reverts to "(Blank = all authorised schools)".

**Business Rules Covered:** BR-002, BR-019 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen. Command
labels at row 23: 'Cmd 01 = Return' at column 2, 'Cmd 02 = Multi School' at
column 26, 'Cmd 07 = Accept Selections' at column 54 (red). The error line
(red, high intensity) is at row 21; affected fields are shown in pink and
locked until the error is cleared.

---

## Epic 5: Job Submission

---

### US-007 | Have the Report Job Submitted and Announced Automatically

**As a** authorized user,
**I want to** the accepted selection to be turned into a batch job
automatically,
**so that** I do not need any further steps and I am informed that the job
has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program
SPM154JQ is not staged; report contents, layout, school scoping of an
unselected-schools run, and the Excel e-mail mechanism cannot be documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured job queue name from system option 8228 (via the shared
  option-lookup program) and submits the batch listing program SPM154JQ as
  job EXM_RIA on that queue, passing the report date as at, both report
  flags, the school flag, the name of my private per-run work file member,
  and the Excel download answer.
- Given I gave a Run at Date and Run at Time, then the job is scheduled to
  start at that date and time; given I did not (both fields blank), then the
  job is released to the job queue for immediate processing.
- Given the job is submitted (immediately or scheduled), then a confirmation
  message about the submitted job is displayed (shared job-queue message
  program, job reference 'EXM_RIA').
- Given the job runs, then it produces the details-by-school and/or summary
  exam receipt-in-advance listing(s) for the requested date and school scope,
  and, when requested, delivers the data in Excel format by e-mail: the
  report contents, layout, the actual school scope of an unselected-schools
  run, and the e-mail mechanism are all Unable to determine from source code
  (SPM154JQ not staged).
- Given the run ends (accept or cancel path), then all file overrides are
  cleared by the controller.

**Business Rules Covered:** BR-019 to BR-021 (Business Rules Wiki, section 4)

#### User Interface

None -- the submission happens after the screen closes; the user returns to
the menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch listing program not staged | SPM154JQ is not in staging: the report content, layout, the actual school scope of a "no school selected" run, and the Excel e-mail delivery mechanism cannot be documented. | US-007 |
| No in-program entry authorization | The staged CLP performs no access check (no SGM580/GETUSR/SGM527 at entry); entry protection depends entirely on the calling menu and object authority. Deviation from sibling listing modules (e.g. S651 gates with SGM580). | US-001 |
| Stale or mismatched message texts | Message 10 says "YYYYMM format" for a full DDMMYYYY date check; message 11 says ">= 01/5/2016" but the check rejects 01/05/2016 itself; message 04 ("Please use 'X' only") is defined but never used. | US-003, US-004 |
| E-mail check is advisory (not blocking) | When the Excel download is answered 'Y' but my employee record has no e-mail address, the message is shown but the answer field is not locked and the run can still be accepted; whether the batch job then delivers anything is not documented (SPM154JQ not staged). | US-004 |
| Stale direct-entry school can be re-submitted | After a Cmd 02 multi-select returns no selection, a previously typed school number is not cleared; on accept it is re-validated and written to the work file (school flag 'Y') even though the screen shows "(Blank = all authorised schools)". As-coded behaviour. | US-002, US-006 |
| Date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable. | US-001, US-005 |
| Screen text mismatch | The display-file screen text reads 'Event performance reporting selection screen' (likely copy text from a related module); the on-screen title is "Exam Receipt In Advance Listing". | US-001 |
| Pre-filled report date | The screen starts with today's date in Report Date As At and blank run-at date/time; the natural accept path is an immediate run. As-coded behaviour, reported as-is. | US-003, US-005 |
| Option 8228 undocumented | The job queue for the listing job comes from system option 8228; the option's description is not staged. | US-007 |

---

## Considerations for Modernisation

1. **Recover or rebuild SPM154JQ** (the batch report generator) so the
   end-to-end report behaviour -- content, layout, school scoping of an
   unselected-schools run, and the Excel e-mail delivery -- is known.
2. **Add or confirm an entry access check.** Sibling listing modules gate
   entry with SGM580; this module's staged CLP does not. Decide whether the
   menu + object authority is the intended control and document it, or add
   the standard check.
3. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native IBM i date/time handling.
4. **Decide whether the e-mail-address check should block the run** (as
   coded it is advisory only), and reword the stale report-date messages to
   match the coded checks.
5. **Clear the direct school field after a no-selection multi-select** so a
   stale school number cannot be silently re-submitted.
6. **Correct the display-file screen text** to match the module, and remove
   the unused PRINT attribute declaration.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing\SPM153FM.DSPF*
