# SMS To Remind Licencee Exam Sched

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the SMS To
Remind Licencee Exam Sched module (SST959CL/SST959) from the perspective of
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
| Module | SMS To Remind Licencee Exam Sched (S690) |
| Primary Program | SST959 |
| Controller | SST959CL |
| Display file | SST959FM |
| Batch job program | none -- no job is submitted; all work (screen, SMS build, SMS send) runs in the user's interactive job |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- exam (SMS reminder of the licencee exam schedule to candidates) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST959CL.CLP, SST959.RPG, SST959FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check) |
| Epic 2: Choosing the Criteria | US-002, US-003 | Exam period, exam code, exam centre; the list of matching exam schedules |
| Epic 3: Exam Schedule Detail | US-004 | The 'I' mark opens the exam schedule detail view |
| Epic 4: Selecting and Accepting | US-005 | Mark the batch with X and accept, or cancel |
| Epic 5: SMS Build and Send | US-006 | Controller builds the SMS batch and hands it to the shared SMS sender |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"SMS To Remind Licencee Exam Sched" (S No 690; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SST959').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SST959CL |

---

## Epic 1: Access

---

### US-001 | Open the SMS To Remind Licencee Exam Sched Selection Screen

**As a** school administration user,
**I want to** open the "SMS To Remind Licencee Exam Schedule" selection
screen,
**so that** I can arrange an SMS reminder of the licencee exam schedule for
a chosen exam period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SST959'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SST959', the title "SMS To Remind Licencee Exam Schedule", the current
  date, the "Exam Period.......:" label with "( YYYYMM )" beside the period
  field, the "Exam Code.........:" and "Exam Centre.......:" labels, and the
  legends 'Cmd 01 = Return', 'I - View Details', 'Cmd 07 = Accept',
  'Cmd 02 = Search Exam' and 'X - Sel rec to send SMS'.
- Given the screen opens, then the exam period is already filled with the
  current year and month (YYYYMM) and the subfile below already lists the
  exam schedules whose date falls in the period's selection window (from the
  first day of that month to the first day plus 30 days).
- Given the clock time is shown, note a source defect: the "Time:" area is
  never filled by the program and always displays blank (see Known Gaps).
- Given I am on the screen, then nothing is built or sent until I press Cmd
  07 (Accept) with at least one row marked X.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (in-job, no
batch job), BR-003 (user profile lookup, result unused), BR-004 (period
default and window) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** SMS To Remind Licencee Exam Schedule -- selection screen
(record SCRN1, 24 rows by 80 columns, with the SCRN2 subfile and the SCRN3
legend overlay). (green-screen title: 'SMS To Remind Licencee Exam Schedule')

Row 1 shows the program reference 'SST959' at column 3, a control line at
column 20, "Date:" at column 65 and the current date with century at column
71 (dd/mm/yyyy). Row 2 shows the reverse-video title at column 20, "Time:"
at column 65 and a time area at column 71 (never filled, see Known Gaps).
Rows 4-6 carry the three input fields (Exam Period, Exam Code, Exam Centre).
The red error line is at row 21; a second control line sits at row 22.
Command legends: 'Cmd 01 = Return' at row 23 column 2, 'I - View Details' at
row 23 column 31 (pink), 'Cmd 07 = Accept' at row 23 column 64,
'Cmd 02 = Search Exam' at row 24 column 2 and 'X - Sel rec to send SMS' at
row 24 column 31 (pink).

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Exam Period and Optional Filters

**As a** school administration user,
**I want to** set the exam period and optionally an exam code and an exam
centre,
**so that** the reminder targets exactly the exam schedule I mean.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen is open, then the exam period (six digits, YYYYMM) is
  mandatory: leaving it blank and pressing any key shows "Exam Period must
  not be blank." and the period field is locked.
- Given I enter a period that does not form a real calendar month, then
  "Exam Period not valid, please check." is shown and the period field is
  locked (the check builds the first day of that month and validates it
  with the shared calendar program).
- Given I enter a period whose year is outside the configured allowed range,
  then the year-range utility's own message ("Year MUST be within ... and
  ...") is shown and the period field is locked.
- Given I press Cmd 02 (Search Exam), then the exam code selection program
  (SXM505) opens; the code it returns is looked up in the exam master and,
  when found, the exam name and its base number are pre-filled beside the
  code field. (What SXM505 itself presents is Unable to determine from
  source code -- not staged.)
- Given I enter an exam code that is not in the exam master, then "Exam Code
  does not exist, please check." is shown and the code field is locked.
- Given I enter an exam centre (school number) that is not in the school
  master, then "Exam centre not valid, please check." is shown and the
  centre field is locked; a valid centre shows its name beside the field.
- Given any input field changes, then the list of exam schedules is
  reloaded for the new criteria (see US-003).

**Business Rules Covered:** BR-005 (period validation), BR-006 (Cmd 02
exam code search), BR-007 (code must exist), BR-008 (centre must exist) --
Business Rules Wiki section 4

#### User Interface

**Fields:** 'Exam Period.......:' with the 6-digit period at row 4 column 24
(locked in reverse video under the period error indicator) and "( YYYYMM )"
at column 33; 'Exam Code.........:' with the 8-character code at row 5 column
24 (locked under the code error indicator) and the exam name at column 33
(pink); 'Exam Centre.......:' with the 3-digit centre at row 6 column 24
(locked under the centre error indicator) and the centre name at column 33
(blue). Error text appears on the red line at row 21.

---

### US-003 | See the Matching Exam Schedules

**As a** school administration user,
**I want to** see the list of exam schedules matching my criteria,
**so that** I can choose which exam batch to remind.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen is displayed (at open or after any field change), then
  the subfile is rebuilt: each exam schedule row within the period window
  (first day of the period month to first day plus 30 days) is listed only
  when its school exists in the school master, its schedule status is 'S',
  and -- when an exam code was entered -- its exam matches the code; and --
  when a centre was entered -- its school matches the centre.
- Given a row is listed, then it shows: the exam date (dd/mm/yyyy), the exam
  code and name (from the exam master), the centre name (from the school
  master), the batch number, the exam start and end times, and the number of
  candidates in "S" status for that batch.
- Given there are no matching schedules, then the subfile is empty and the
  screen simply re-displays.
- Given more than 11 schedules match, note a limitation: the subfile shows
  11 rows and no paging command is defined, so rows beyond the first page
  are not reachable on screen (see Known Gaps).

**Business Rules Covered:** BR-009 (subfile rebuild and filter set) --
Business Rules Wiki section 4

#### User Interface

**Subfile:** 11 display rows (12 held) at rows 10-20. Column headers (rows
8-9) label the columns: Sel, Exam Date, Exam Name, Exam Description / Centre,
Exam Batch#, Start Time, End Time, No.Of PP (candidates). Per row: the
selection column at column 3; the exam date (blue) at column 5; the exam
code (yellow) at column 16; the exam name at column 25; the centre name
(pink) at column 47; the batch number (blue) at column 56; the start time
(yellow, hh:mm) at column 65; the end time (red, hh:mm) at column 71; the
candidate count (green) at column 77.

---

## Epic 3: Exam Schedule Detail

---

### US-004 | View an Exam Schedule in Detail

**As a** school administration user,
**I want to** open the detail view of an exam schedule row with the 'I'
mark,
**so that** I can check the schedule details (reporting time, dates) before
deciding whether to remind its candidates.

**Priority:** P1 -- Should Have | **Confidence:** Medium (the detail program
SXM542 is not staged)

#### Acceptance Criteria

- Given I mark a row's selection column with I and confirm, then the exam
  schedule detail program (SXM542) opens for that row, passed the row's
  batch number, the exam's reporting time and from/to dates, the exam base
  number, a one-character option meaning "view only, selection not allowed",
  and the exam type; the row's selection mark is then cleared.
- Given the detail program returns, then the screen is re-displayed with the
  rest of my input unchanged.
- Given the selection column holds anything other than X, I or blank, then
  the mark is cleared and "Please key in X=SELECT and I=VIEW Detail only."
  is shown.
- Note: what the detail view itself shows and checks is Unable to determine
  from source code (SXM542 not staged).

**Business Rules Covered:** BR-010 (selection column: X, I or blank) --
Business Rules Wiki section 4

#### User Interface

The selection column (row 10-20, column 3) is a one-character field that
shows the entered mark in error attribute when invalid (indicator 23). The
'I - View Details' legend is at row 23 column 31 in pink.

---

## Epic 4: Selecting and Accepting

---

### US-005 | Select the Exam Batch and Accept, or Cancel

**As a** school administration user,
**I want to** mark the exam schedule row(s) to remind with X and accept, or
return without sending,
**so that** I control exactly which exam batch receives the SMS reminder.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row with X, then the row is marked for the SMS reminder
  (the screen legend reads 'X - Sel rec to send SMS').
- Given I press Cmd 07 (Accept) with at least one row marked X, then the
  first X-marked row in row order determines the outcome: its batch number
  is passed to the controller and the run proceeds to the SMS build and send
  (see US-006).
- Given I mark several rows with X, note a limitation: only the first
  selected row is returned and acted on; the others are ignored (the
  internal count of X marks is never used; see Known Gaps).
- Given I press Cmd 07 with no row marked X, then the module ends with
  nothing sent; the defined message "No Records available for select, please
  check." is not shown for this case.
- Given I press Cmd 01 (Return) at any time, then the module ends without
  building or sending anything.
- Given all input fields are valid and I press any other key, then the
  screen simply re-displays.

**Business Rules Covered:** BR-010 (X mark), BR-011 (Cmd 07 returns the
first X batch), BR-012 (Cmd 01 cancels) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Accept' legend is at row 23 column 64 and 'Cmd 01 = Return' at
row 23 column 2. The X mark is entered in the row's selection column and
stays displayed (subfile KEEP) until cleared or until the module ends.

---

## Epic 5: SMS Build and Send

---

### US-006 | Have the SMS Reminder Built and Sent Automatically

**As a** school administration user,
**I want the SMS reminder to be built and sent automatically after I
accept,
**so that** the candidates of the chosen exam batch are reminded of the
exam schedule without any further action from me.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the build
program SST960 and the sender SST895 are not staged)

#### Acceptance Criteria

- Given I accept with an X-marked batch, then the controller creates a
  private work member for this session, attaches it to the SMS batch list
  file, its logical file, and the SMS text file, and overrides all three to
  that member (shared access).
- Given the work files are ready, then the controller calls the message
  building program SST960 with the selected batch; SST960 assembles the SMS
  batch and returns the message header (message source, message type,
  reference source, school number, two message text fields) and a status.
  (What SST960 assembles -- per-candidate rows, per-recipient text, mobile
  number resolution, the hardcoded message template number 29 -- is Unable
  to determine from source code.)
- Given SST960 returned OK, then the controller calls the shared SMS sender
  SST895 (the same shared sender used by the sibling module S616 "To Inform
  GIRO Deduction Fail") with the returned message header. The actual
  delivery and its logging are Unable to determine from source code
  (SST895 not staged); the controller does not check the sender's result.
- Given SST960 did not return OK, then the send step is skipped and the
  controller goes straight to cleanup.
- Given the run has reached the cleanup point, then the controller always
  removes all file overrides and zaps the three work members, so the
  session leaves no residue.
- Given the access check or the screen returned non-OK earlier, then no work
  member is created and nothing needs cleaning up.

**Business Rules Covered:** BR-013 (work file + message build), BR-014
(shared sender on OK only), BR-015 (cleanup on every path), BR-016 (SMS
content defined outside the staged members) -- Business Rules Wiki section 4

#### User Interface

No further screen: the build and send happen in the background of the
user's interactive job after the screen is accepted. The user sees no
confirmation of a successful send in the staged source (see Known Gaps).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| SMS send half not staged | SST960 (message build, template 29, per-candidate assembly, recipient resolution) and SST895 (delivery and logging) are not staged; every aspect of the send step is Unable to determine from source code | US-006 |
| Detail/search programs not staged | SXM505 (exam code search) and SXM542 (schedule detail) are not staged; their screens and checks cannot be documented | US-002, US-004 |
| Master file definitions not staged | SXMSDHL3, SXMSDD, SGMEXML1, SGMEXM and SFCSTR layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | US-003 |
| Only the first X mark is honoured | Several rows can be marked X, but the first one in row order is the only batch returned; the X count is computed but never used, and the "No Records available for select" message is never shown | US-005 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | US-002 |
| No page navigation on the subfile | The subfile holds 12 rows (11 displayed) and the reload walks the whole qualifying set, but no paging command is defined; rows beyond the first page are not reachable on screen | US-003 |
| Exam-period first-of-month construction overlaps | As staged, the date-build subfields overlap so that writing day 01 overwrites the year-month digits; under literal column semantics the derived date would be invalid and every period rejected. The same idiom exists in the working sibling module SFC809, so this is most likely a staging artifact; runtime behaviour is Unable to determine from source code | US-002 |
| Send result not checked | The controller does not check SST895's result; a failed send is invisible to the user as coded | US-006 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank | US-001 |

---

## Considerations for Modernisation

1. **Recover or rebuild SST960 and SST895** (or confirm SST895's behaviour
   from the sibling SMS modules) so the SMS pipeline -- template 29,
   per-candidate message assembly, recipient resolution, delivery and
   logging -- is documented before any replacement is scoped.
2. **Honour or restrict multi-selection**: either send all X-marked batches
   or force a single selection, and raise the existing "No Records available
   for select, please check." message when accept is pressed with no X.
3. **Run accept-only validations on accept**, so a plain Enter never
   produces error messages.
4. **Remove the dead code**: the unused user-profile assignment, the
   untested menu-control chain, and the four never-raised messages (or
   implement the checks they describe, e.g. the centre authorization of
   message 9).
5. **Add paging** (or limit the reload to one page) so more than 11
   qualifying schedules can be selected.
6. **Check the result of the send program** and surface a send failure to
   the user.
7. **Replace the shared date utilities** (DATE10, DAT507, SGM525, DAT506)
   and the overlapping-subfield date construction with native IBM i date
   handling.
