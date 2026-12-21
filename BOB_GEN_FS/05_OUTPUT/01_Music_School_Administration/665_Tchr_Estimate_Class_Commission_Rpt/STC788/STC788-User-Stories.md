# Tchr Estimate Class Commission Rpt

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the "Tchr
Estimate Class Commission Rpt" module (STC788CL / STC788, batch report job
STC789JQ) from the point of view of the people who use it. Stories are written
in plain business language and grouped by theme, so business stakeholders,
product owners and testers can review them without understanding the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete, and every criterion is traceable
to the staged source.

---

## Metadata

| Field | Value |
|---|---|
| Module | Tchr Estimate Class Commission Rpt (S665) |
| Primary Program | STC788 |
| Controller | STC788CL |
| Batch report generator | STC789JQ (submitted to the job queue named in system option 8228) |
| Display file | STC788FM (screen title "Tchr Estimate Class Commission Payable") |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher pay / class commission |
| Primary Users | Music school administration and education-department payroll users |
| Access Level | No in-program check: no SGM580 or GETUSR call in the controller; access rests on the menu and IBM i object authority |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC788CL.CLP (68 lines), STC788.RPG (346 lines), STC788FM.DSPF (79 lines) -- staged |

---

## Story Map Overview

The 5 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Screen | US-001 | Opening the request screen (note: no access-check call in this module) |
| Epic 2: Choosing the Period | US-002 | Payment date range inside one calendar month |
| Epic 3: Scheduling | US-003 | Run now, or book the report for a later date and time |
| Epic 4: Requesting the Report | US-004, US-005 | Accept or return; automatic job submission, announcement and downstream report |

---

## How to Access This Module

This module is reached from the Music School Administration menu as option
"Tchr Estimate Class Commission Rpt" (S No 665; option number not confirmed
from source). The staged controller does not run an access check, so entry is
gated only by the menu and by IBM i object authority on the programs and files.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | STC788CL |

---

## Epic 1: Access and Screen

---

### US-001 | Open the Teacher Estimate Class Commission Request Screen

**As a** music school administration user,
**I want to** open the "Tchr Estimate Class Commission Payable" request
screen,
**so that** I can ask for the estimated class commission payable report for a
chosen payment period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I reach the menu option, then the request screen is displayed
  immediately: the staged controller contains no call to a school-user or
  group/user access check, so no in-program authority decision is made (the
  only gates are the menu and IBM i object authority).
- Given the screen opens, then it shows the program reference 'STC788', the
  title "Tchr Estimate Class Commission Payable", today's date in the header,
  the two control lines, the payment date pair "Payment Date From.: [ ] To
  [ ]" in day/month/year form, the "Schedule Run Date.:" and "Schedule Run
  Time.:" fields with the format hints (DD/MM/YYYY) and (HH:MM:SS), the red
  error line, and the command help "Cmd 01 = Return" and "Cmd 07 = Accept".
- Given the screen opens, then all four entry fields are blank -- neither the
  payment dates nor the schedule fields are pre-filled, so nothing can be
  accepted until I have typed the period.
- Given the screen opens, then the "Time:" value in the header is blank: this
  program never fills the time display (as-coded behaviour).
- Given I am on the screen, then only Cmd 01 (Return) and Cmd 07 (Accept) are
  enabled; Cmd 03 and Cmd 12 are not offered and nothing in the program acts
  on any other function key.
- Given my user profile is not registered in the user profile table, then I am
  still allowed on to the screen -- the internal user number is simply read as
  zero and is not used anywhere in this module (no message is raised).

**Business Rules Covered:** BR-001 (no access check), BR-002 (screen and
command keys) -- Business Rules Wiki section 4

#### User Interface

**Screen:** Tchr Estimate Class Commission Rpt -- request screen (record
SCRN1, 24 rows x 80 columns, green-screen title "Tchr Estimate Class
Commission Payable"). Row 1: 'STC788' at column 3, the control line at column
20 (reverse video), "Date:" at column 65 and today's date at column 71. Row 2:
the title at column 20 (reverse video), "Time:" at column 65 and the (unused)
time value at column 71. Row 8: "Payment Date From.:" at column 9, the from
date at column 30, "To" at column 41 and the to date at column 44, all
day/month/year. Row 14: "Schedule Run Date.:" at column 9, the field at column
30, "(DD/MM/YYYY)" at column 42. Row 16: "Schedule Run Time.:" at column 9, the
field at column 30, "(HH:MM:SS)" at column 42. Row 21: red error line. Row 22:
second control line. Row 23: 'Cmd 01 = Return' (column 2) and 'Cmd 07 =
Accept' (column 30).

---

## Epic 2: Choosing the Period

---

### US-002 | Choose the Payment Date Range the Report Covers

**As a** music school administration user,
**I want to** enter a payment date from and to that define the commission
period,
**so that** the report estimates class commission payable for exactly the
payments I am reviewing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the payment date from blank and press Cmd 07 (Accept), then
  "Date from must not be blank !" is shown and that field is locked until I
  enter a date.
- Given I leave the payment date to blank and press Cmd 07, then "Date from
  must not be blank !" is shown and the to-date field is locked (the message
  repeats the from-date wording -- reported as found).
- Given either payment date is not a real calendar date in day/month/year form
  (for example 31 02 2024), then "Date from must be in YYYYMM format." is
  shown against that field and the field is locked, even though the field is
  entered as day/month/year (as-coded wording; reported as found).
- Given either payment date falls outside the maintained valid year range,
  then the message supplied by the shared year-range program is shown and that
  field is locked.
- Given the payment date to is earlier than the payment date from, then "Date
  from must be <= date to." is shown and both date fields are locked.
- Given the two dates fall in different calendar months, then "From Date
  Yr/Mth <> To Date Yr/Mth." is shown and both date fields are locked: a
  request always covers one calendar month only.
- Given I ask for an immediate run (both schedule fields blank) and my period
  includes today or a future date, then "Date to must be <  system date." is
  shown and the to-date field is locked.
- Given all period checks pass, then the two dates are handed to the report
  job in year-month-day form on Accept.

**Business Rules Covered:** BR-003 to BR-008 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Tchr Estimate Class Commission Payable (green-screen title).
"Payment Date From.:" at row 8, column 9; the from-date field at row 8, column
30 (8-digit numeric displayed as dd/mm/yyyy, reverse video, underlined,
protected when in error); "To" at row 8, column 41; the to-date field at row 8,
column 44 (same display, own lock indicator). No format hint is printed for
the pair, unlike the schedule fields.

---

## Epic 3: Scheduling

---

### US-003 | Run Now or Book the Report for a Later Date and Time

**As a** music school administration user,
**I want to** either run the report straight away or book it for a chosen date
and time,
**so that** the commission estimate is produced when the month-end process
needs it.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both the Schedule Run Date and the Schedule Run Time blank,
  then no schedule validation runs and, on Accept, the job is submitted for
  immediate processing.
- Given I enter a Schedule Run Time but leave the date blank, then "Invalid
  Run at Date entered." is shown and the date field is locked.
- Given I enter a Schedule Run Date that is not a real calendar date, then
  "Invalid Run at Date entered." is shown and the field is locked; given the
  date is outside the maintained year range, then the message supplied by the
  shared year-range program is shown and the field is locked.
- Given I enter a Schedule Run Date earlier than today, then "Run at Date
  cannot be before Current Date." is shown and the field is locked; today and
  later dates are accepted.
- Given I enter a Schedule Run Date but leave the Schedule Run Time at 0, then
  "Run at Time can only be 0 if the Run at Date is blank." is shown and the
  time field is locked.
- Given I enter a Schedule Run Time below 00:00:00 or above 23:59:59, or with a
  minute or second part above 59, then "Invalid Run at Time entered." is shown
  and the time field is locked.
- Given my Schedule Run Date is today and the Schedule Run Time has already
  passed, then "Invalid Run at Time entered." is shown and the time field is
  locked.
- Given I book a run, then the payment period no longer has to end before
  today, but it must end strictly before the booked date: otherwise "Date to
  must be <  schedule date." is shown and the to-date field is locked (this is
  the 29 Oct 2024 enhancement that allows a future period to be booked).
- Given I book a run and Accept, then the job is submitted with the booked
  start date and start time; the booked time is not passed to the report
  program itself.

**Business Rules Covered:** BR-009 to BR-016 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Tchr Estimate Class Commission Payable (green-screen title).
"Schedule Run Date.:" at row 14, column 9 with the field at row 14, column 30
(8-digit numeric, dd/mm/yyyy display) and "(DD/MM/YYYY)" at column 42;
"Schedule Run Time.:" at row 16, column 9 with the field at row 16, column 30
(6-digit numeric, hh:mm:ss display) and "(HH:MM:SS)" at column 42. Both fields
start blank and are shown in reverse video and underlined; each has its own
lock indicator when a schedule error is reported.

---

## Epic 4: Requesting the Report

---

### US-004 | Accept the Request or Return Without Reporting

**As a** music school administration user,
**I want to** accept a fully valid request, or return to the menu without
reporting,
**so that** I stay in control of whether and when a teacher-pay report job is
created.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept), then the
  screen closes, the accept outcome and the two payment dates are returned to
  the controller, and the report job request is created.
- Given I press Cmd 07 while any check is failing, then the relevant message
  is shown with the affected field(s) locked and the screen is re-displayed;
  Accept is honoured only after a pass in which every check succeeds.
- Given I press Cmd 01 (Return) at any point, then the module ends, no job is
  submitted, and nothing is left behind: the module creates no working file and
  sets no file overrides.
- Given I press any other function key, then nothing is defined for it -- Cmd
  03 and Cmd 12 are not enabled on the screen and the program acts only on Cmd
  01 and Cmd 07; the effect of another key is Unable to determine from source
  code.

**Business Rules Covered:** BR-002, BR-017, BR-018 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Tchr Estimate Class Commission Payable (green-screen title).
Command help at row 23: 'Cmd 01 = Return' at column 2 and 'Cmd 07 = Accept' at
column 30 (green). The error line (60 characters, red, high intensity) is at
row 21; fields in error are shown in reverse video and locked until corrected.

---

### US-005 | Have the Report Job Submitted and Announced Automatically

**As a** music school administration user,
**I want to** the accepted request turned into a batch report job
automatically, with a confirmation I can see,
**so that** I have no further steps to take and I know the job is queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program
STC789JQ is not staged, so the report content, layout and school scope cannot
be documented)

#### Acceptance Criteria

- Given the module accepted my request, then the controller looks up system
  option 8228 through the shared option-lookup program to obtain the print job
  queue name, and submits the batch report program STC789JQ to that queue with
  the payment date from and to (year-month-day character values) as its only
  parameters.
- Given I booked a run (the returned schedule date is not zero), then the job
  is submitted with the booked start date and start time; given I did not book
  (schedule date returned as zero), then the job goes to the queue for
  immediate processing. The controller decides on the date alone and does not
  test the time.
- Given my request reaches the job, then that request carries only the two
  dates -- no user number, no school list and no other identity -- because the
  internal user number read at start-up is not passed on.
- Given the job is submitted, then the queued-job confirmation is displayed to
  me (shared job-queue message program, message source 'STC789JQ') before I
  return to the menu.
- Given the job runs, then it produces the estimated class commission payable
  report for the requested payment period; the report's content, layout, files
  read and school scope are Unable to determine from source code (STC789JQ not
  staged).
- Given the report covers teacher pay data, then whether it is restricted to
  the schools I am authorized for is Unable to determine from source code: no
  access check exists in the staged entry path and the batch program is not
  staged.

**Business Rules Covered:** BR-018, BR-019, BR-020, BR-021 (Business Rules
Wiki, section 4)

#### User Interface

None -- submission happens after the screen closes; the user returns to the
menu after acknowledging the job-queued confirmation.

---

## Traceability

| Story | Business Rules | Main source evidence |
|---|---|---|
| US-001 | BR-001, BR-002 | STC788CL.CLP lines 9-30; STC788.RPG lines 10-40, 293-332; STC788FM.DSPF record SCRN1 |
| US-002 | BR-003, BR-004, BR-005, BR-006, BR-007, BR-008 | STC788.RPG lines 54-149, 313-319 |
| US-003 | BR-009, BR-010, BR-011, BR-012, BR-013, BR-014, BR-015, BR-016 | STC788.RPG lines 151-280 |
| US-004 | BR-002, BR-017, BR-018 | STC788.RPG lines 41-53, 282-289; STC788CL.CLP lines 32-34 |
| US-005 | BR-018, BR-019, BR-020, BR-021 | STC788CL.CLP lines 40-65 |

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No access check in the module | STC788CL calls neither the school-user check nor the group/user check; anyone able to run the program can request a teacher-pay report. | US-001, US-005 |
| Report program not staged | STC789JQ is not in staging: report content, layout, files, and school scoping cannot be documented. | US-005 |
| Request carries no user or school scope | The accepted request passes only the two payment dates, so any per-school restriction must live inside the (unstaged) batch job. | US-005 |
| One-month periods only | Payment from and to must share a calendar month, so multi-month reviews need one run per month. | US-002 |
| Misleading message wording | The to-date and format errors reuse the from-date wording and refer to a YYYYMM format that the screen does not ask for. | US-002 |
| Sticky booking edge case | Clearing the schedule fields after a booking may still leave a non-zero schedule date in the returned request; the controller schedules on the date alone. As-coded behaviour. | US-003, US-005 |
| Screen time never shown; only two keys | The header time value is never filled, and Cmd 03 / Cmd 12 are not enabled, so Cmd 01 is the only way out without reporting. | US-001, US-004 |
| Date services are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their behaviour is inferred, not verifiable. | US-001, US-003 |
| Option 8228 undocumented | The print job queue comes from system option 8228; the option's description is not part of this module's staged source. | US-005 |

---

## Considerations for Modernisation

1. **Recover or rebuild STC789JQ** so the end-to-end report behaviour,
   including school scoping of teacher commission data, is known.
2. **Introduce a real access check and a data scope** for this module: verify
   the requester (user group, access level) and pass an explicit school scope
   to the report job.
3. **Support multi-month periods** or make the single-month rule explicit on
   the screen.
4. **Correct the message wording** for the payment date to field and the
   date-format messages.
5. **Make unbooking explicit**: reset the returned schedule date when the
   schedule fields are cleared, and require both a date and a time before
   scheduling the job.
6. **Clean up dead code and unused screen artefacts**: the unreachable
   system-date branch in the booked-run block, the unused internal user number
   and year-month work value, the unused date work area, the unused lock group,
   the unfilled time display, the unused print keyword, and the unreachable
   override cleanup.
7. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) and the option-8228 job-queue lookup with
   platform-native equivalents and configuration.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC788CL_Tchr_Estimate_Class_Commission_Rpt\STC788FM.DSPF*
