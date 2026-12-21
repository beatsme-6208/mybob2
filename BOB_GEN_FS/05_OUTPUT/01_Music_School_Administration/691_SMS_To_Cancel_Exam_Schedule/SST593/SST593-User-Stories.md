# SMS To Cancel Exam Schedule

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S691 |
| Menu name | SMS To Cancel Exam Schedule |
| Entry program (CLP) | SST593CL |
| Interactive program | SST593 |
| Display file | SST593FM |
| Batch job program | none -- no job is submitted; the SMS build and send run in the user's interactive job |
| Source staged folder | 01_SOURCE_FILE\SST593CL_SMS_To_Cancel_Exam_Schedule |
| Document date | 2026-12-21 |

---

## About This Document

This document captures the user-facing requirements of the "SMS To Cancel
Exam Schedule" menu option (S691) in business language, as traceable from the
staged source members (SST593CL.CLP, SST593.RPG, SST593FM.DSPF). Acceptance
criteria are testable against the staged code. Where the source cannot prove a
behaviour (notably inside the unstaged SMS builder SST594 and shared SMS
sender SST895), the criterion says exactly "Unable to determine from source
code."

## Metadata

| Item | Value |
|---|---|
| Module | S691 -- SMS To Cancel Exam Schedule |
| Primary program | SST593 (interactive selection screen) |
| Controller | SST593CL (CL wrapper) |
| Menu | Music School Administration, S691 "SMS To Cancel Exam Schedule" |
| Access level | school user group 'SCH', minimum access level 1, checked by SGM580 with PRGNM 'SST593' |
| Source files | SST593CL.CLP (60 lines), SST593.RPG (369 lines), SST593FM.DSPF (115 lines) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Secure module entry | US-001 |
| Epic 2: Select the exam schedule batch to cancel-notify | US-002, US-003, US-004 |
| Epic 3: Confirm the cancellation SMS | US-005, US-006, US-007 |
| Epic 4: Leave the module safely | US-008 |

## How to Access This Module

From the Music School Administration menu, choose S691 "SMS To Cancel Exam
Schedule". The controller runs the school-user access check (SGM580, group
'SCH', minimum level 1, program name 'SST593') and, if the user is authorized,
displays the selection screen. The screen header reads " SMS To Inform Exam
Schedule Cancelled  " and shows the program tag 'SST593', the current date and
time, the command legend (Cmd 01 Return, Cmd 02 Search Exam, Cmd 07 Accept;
row keys X = select, I = view detail), the exam period field (defaulted to the
current YYYYMM), the exam code and exam centre fields, and the subfile of
matching exam schedule batches.

## Epic 1: Secure module entry

### US-001 | Enter the module without authority

As a school administration user without the required program access,
I want the module to refuse entry silently,
so that no unauthorized person can inspect exam schedule data or send
cancellation SMS messages.

Acceptance criteria:

- Given the signed-in user has no 'SCH' authority at level 1 for program
  'SST593', when the menu option is chosen, then the module ends immediately:
  no screen is displayed and no SMS is prepared (controller ends on a cancel
  code other than 'OK' from SGM580). [SST593CL.CLP lines 27-31]
- Given an authorized user, when the menu option is chosen, then the
  selection screen is displayed in the user's own interactive job (no batch
  job is submitted). [SST593CL.CLP lines 34-44; no SBMJOB/MSGJOBQ in the CLP]

## Epic 2: Select the exam schedule batch to cancel-notify

### US-002 | Browse exam schedule batches for an exam period

As a school administration user,
I want to see the exam schedule batches of a given year/month in a subfile,
so that I can find the batch whose exam is being cancelled.

Acceptance criteria:

- On first display, the exam period field contains the current year/month
  (YYYYMM). [SST593.RPG lines 48-66]
- The subfile lists, from the exam schedule header file, every batch whose
  exam date falls between the first day of the period month and that first
  day plus 30 days, and whose centre exists in the centre master.
  [SST593.RPG lines 261-300]
- Each row shows: the exam date (formatted), the exam code, the exam name,
  the centre name, the batch number, the start time, the end time and the
  number of active candidates. [SST593.RPG lines 302-324; SST593FM.DSPF
  record format SCRN2, lines 14-31]
- Batches whose exam date is after the window end, whose centre status is
  'C', or whose centre does not exist, are not listed. [SST593.RPG lines
  281-290]
- The subfile is paginated at 11 rows (12 rows total). [SST593FM.DSPF lines
  36-37: SFLSIZ(0012), SFLPAG(0011)]
- When the exam period is blank, the message "Exam Period must not be
  blank." is shown and the exam period field is highlighted for correction.
  [SST593.RPG lines 106-109; message text line 361]
- When the entered period is not a real calendar month, the message "Exam
  Period not valid, please check." is shown. [SST593.RPG lines 111-133;
  message text line 362]
- When the period year is outside the allowed range, the shared year-range
  validator's message is shown. The configured range is Unable to determine
  from source code (DAT506 not staged). [SST593.RPG lines 134-143]

### US-003 | Narrow the list by exam code and exam centre

As a school administration user,
I want to filter the subfile by exam code and by exam centre,
so that I only see the batches that matter for the cancellation.

Acceptance criteria:

- Cmd 02 opens the exam-code search (program SXM505) and fills the exam code
  field; the search program's own behaviour is Unable to determine from
  source code (not staged). [SST593.RPG lines 91-94]
- If the exam code does not exist in the exam master, the message "Exam Code
  does not exist, please check." is shown and the exam code field is
  highlighted; the code is then ignored by the listing. [SST593.RPG lines
  158-165; message text line 363]
- If the exam code is valid, the exam name appears on the screen and only
  batches of that exam code are listed. [SST593.RPG lines 166-171, 292-295]
- If the exam centre does not exist, the message "Exam centre not valid,
  please check." is shown and the exam centre field is highlighted.
  [SST593.RPG lines 176-181; message text line 368]
- If the exam centre is valid, the centre name appears on the screen and
  only batches at that centre are listed. [SST593.RPG lines 182, 297-300]
- Leaving both filters blank lists all batches of the period window.
  [SST593.RPG lines 159, 175 (filters apply only when non-blank/non-zero)]

### US-004 | See which batches still have active candidates

As a school administration user,
I want the subfile to show only batches that still have at least one active
candidate, with a candidate count per row,
so that I do not waste an SMS on a batch nobody is registered for.

Acceptance criteria:

- For each batch, the module counts the candidate detail rows whose
  candidate status is 'C' and whose candidate application status is 'A' or
  'S'. [SST593.RPG lines 325-340]
- A schedule row is displayed only when that count is greater than zero;
  the count appears in the last column of the row. [SST593.RPG lines 342-347;
  SST593FM.DSPF line 30]
- The business meaning of the candidate and application status letters is
  Unable to determine from source code.

## Epic 3: Confirm the cancellation SMS

### US-005 | Mark batches and send the cancellation SMS

As a school administration user,
I want to mark the batch row(s) with X and confirm with Cmd 07,
so that the candidates of that batch are informed by SMS that the exam
schedule is cancelled.

Acceptance criteria:

- Keying X on a row marks the batch for the SMS; keying any character other
  than X or I resets the marker and shows "Please key in X=SELECT and I=VIEW
  Detail only." [SST593.RPG lines 207-237; message text line 366]
- On Cmd 07 with at least one X row, the batch number of the FIRST X-marked
  row is returned to the controller and the controller proceeds to build and
  send the SMS. [SST593.RPG lines 241-252; SST593CL.CLP lines 34-48]
- The controller allocates a private work member, adds it to the SMS batch
  list file (WRKLBL), its logical member (WRKLBLL1) and the SMS text file
  (WRKFIL), overrides all three to that member, and calls the SMS builder
  SST594 with the selected batch. [SST593CL.CLP lines 38-48]
- The SMS text, the per-recipient list and the mobile-number resolution
  (built by SST594, template number 52 per the header note) are Unable to
  determine from source code (SST594 not staged). [SST593.RPG header line 9]
- The actual delivery (shared sender SST895) and its logging are Unable to
  determine from source code (SST895 not staged); the controller does not
  check the sender's return status. [SST593CL.CLP lines 50-51]
- After every run that created work members, the controller removes all file
  overrides and deletes the three work members. [SST593CL.CLP lines 53-56]
- When several rows are marked X, only the first one is processed and the
  others are silently ignored (no warning is shown). [SST593.RPG lines 241-252]

### US-006 | View a batch's detail without selecting it

As a school administration user,
I want to open a row's detail with I,
so that I can confirm the batch (date, time, centre, candidates) before
deciding to send.

Acceptance criteria:

- Keying I on a row opens the batch detail view through program SXM542 with
  a view-only option (selection is not allowed from that path); the row's
  marker is cleared afterwards. The detail screen itself is Unable to
  determine from source code (SXM542 not staged). [SST593.RPG lines 219-232]
- The detail call receives the batch number, the user's school number
  context and a type flag; the report-time and from/to date parameters passed
  to it are not assigned in this program: what they evaluate to at runtime
  is Unable to determine from source code. [SST593.RPG lines 221-228]

### US-007 | Retry when the SMS build fails

As a school administration user,
I want to be taken back to the selection screen when the SMS build does not
succeed,
so that I can adjust the selection and try again without re-entering the
menu.

Acceptance criteria:

- If the SMS builder SST594 returns a status other than 'OK', the controller
  performs the work-file cleanup and re-displays the selection screen.
  [SST593CL.CLP lines 49, 53-58]
- The reason for the build failure is not shown by the staged controller:
  Unable to determine from source code (SST594 not staged).

## Epic 4: Leave the module safely

### US-008 | Leave the module without sending

As a school administration user,
I want to cancel with Cmd 01 (or leave without selecting anything),
so that no SMS is sent and no working data is left behind.

Acceptance criteria:

- Cmd 01 (Return) ends the module: the screen program returns a non-OK
  status and the controller ends the job. [SST593.RPG lines 83-87;
  SST593CL.CLP lines 35-36]
- Cmd 07 with no X-marked row also ends the module without sending -- and
  without any user feedback: the "No Records available for select, please
  check." message is defined in the program but is never displayed by the
  staged code. [SST593.RPG lines 241-256; message text line 367]
- No work members are created on these paths, and any created work members
  are always deleted before the job ends (on normal returns).
  [SST593CL.CLP lines 38-56; no MONMSG in the CLP]

## Known Gaps and Business Risks

| # | Gap / risk | Note |
|---|---|---|
| G1 | SMS builder SST594 not staged | Message assembly, mobile-number resolution and template 52 usage are Unable to determine from source code |
| G2 | SMS sender SST895 not staged | Delivery, logging and the unchecked return status are Unable to determine from source code |
| G3 | Search/detail helpers SXM505, SXM542, SGM525, DAT506 not staged | Popup, detail-view and validator behaviours are Unable to determine from source code beyond the call interface |
| G4 | Empty acceptance is silent | No X row + F7 ends the job with no user feedback; a user can believe the SMS went out when nothing was selected |
| G5 | Only the first X row is processed | Additional X-marked rows are silently ignored |
| G6 | Centre status semantics | 'C' excludes a centre from the listing; the meaning of the status letters (centre 'C', candidate 'C', application 'A'/'S') is not documented in the staged source: Unable to determine from source code |
| G7 | No controller error handler | If a helper program fails abnormally, work members may be left behind |
| G8 | Overlapping date-build subfields | As staged, the first-of-month date subfields overlap (month spans columns 1-60, day spans columns 7-80 of the 80-digit date field), so under literal column semantics the derived date would be invalid and every period rejected; the identical idiom exists in the working sibling modules, so this is most likely a staging artifact -- runtime behaviour: Unable to determine from source code |

## Considerations for Modernisation

1. **Show what will be sent before sending**: a preview of the SMS text and
   the recipient list for the selected batch would make a destructive
   communication (cancellation) safe to operate.
2. **Confirm the empty/only-first-row cases** with explicit messages (the
   dead "No Records available" text is already available for this purpose).
3. **Replace the full-scan keystroke re-validation** with an explicit search
   button and cached results.
4. **Centralise SMS sending with logging and a checked return code**, so the
   operator knows whether the send actually happened.
5. **Unify the S690/S691 family** (and the SFC809 sibling) into one shared
   "select exam schedule batch and send SMS" component parameterised by SMS
   purpose.
