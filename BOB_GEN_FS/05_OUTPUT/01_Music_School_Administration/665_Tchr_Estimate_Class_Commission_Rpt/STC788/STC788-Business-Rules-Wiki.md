# Tchr Estimate Class Commission Rpt

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the "Tchr Estimate Class Commission Rpt"
module (menu S665: controller program STC788CL, interactive program STC788,
batch report job STC789JQ) in plain business language. It is one of four
module documents; the companion documents are the User Stories, the ERD, and
the Complete Functional Specification (which embeds this wiki in full).

The module lets an authorized music-school user request the teacher estimated
class commission payable report for a payment date range: the user enters a
"payment date from" and a "payment date to" that must fall inside one calendar
month, optionally books the run for a later date and time, and accepts. The
screen only collects and validates the request; the report itself is produced
by a batch job that the controller submits to the configured print job queue.

The screen itself is titled "Tchr Estimate Class Commission Payable" and the
program's own header describes it as "Teacher Estimate Unpaid List By Period",
so the module is the period-based (by payment date range) estimate of class
commission payable to teachers. What the printed report actually contains is
Unable to determine from source code, because the batch job STC789JQ is not in
staging.

Source basis: staged members STC788CL.CLP (68 lines), STC788.RPG (346 lines),
STC788FM.DSPF (79 lines) in
01_SOURCE_FILE\STC788CL_Tchr_Estimate_Class_Commission_Rpt. Shared members
read for interface accuracy: MENUPRF.pf, MENUCTL.pf, OPTIONS.pf, DAT505,
DAT506, DAT507, DATE10, IDATE, SGM525, MENU16, MSGJOBQ. No live system access
was used; wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation
13. Modification History

## 1. System Overview

The module is a report request screen. The user chooses a payment date range
(from and to, inside one calendar month) for which class commission payable to
teachers is to be estimated, decides whether the report should run now or at a
booked date and time, and accepts. The controller then submits the batch
report job to the school print job queue and tells the user the job has been
queued. Nothing is printed by the screen itself, and nothing is written to any
master or working file by this module.

| Program | Type | Purpose |
|---|---|---|
| STC788CL | CL controller | Run the selection program; resolve the print job queue from system option 8228; submit or schedule the batch report job STC789JQ; announce the submission (MSGJOBQ). It contains no access-check call |
| STC788 | Interactive RPG | One selection screen: collect and validate the payment date range and the optional schedule date/time; return accept or cancel to the controller |
| STC788FM | Display file | The selection screen (green-screen title: "Tchr Estimate Class Commission Payable"); command keys Cmd 01 (Return) and Cmd 07 (Accept) |
| STC789JQ | Batch report job | Produces the actual teacher commission report as spooled output. Source not staged: content, layout, files read and school scope are Unable to determine from source code |

## 2. How to Access This Module

This module is offered as menu option "Tchr Estimate Class Commission Rpt"
(S No 665) in the Music School Administration menu. Unlike most listing
modules in the same menu family, the staged controller contains no call to a
shared access-check program: there is no SGM580 call and no GETUSR call
anywhere in STC788CL. Entry is therefore protected only by the calling menu
itself and by IBM i object authority on the programs and files.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 665) | (option number not confirmed from source) | STC788CL |

## 3. User Stories

Full stories (with acceptance criteria) are in STC788-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Teacher Estimate Class Commission Request Screen | P0 | BR-001, BR-002 |
| US-002 | Choose the Payment Date Range the Report Covers | P0 | BR-003 to BR-008 |
| US-003 | Run Now or Book the Report for a Later Date and Time | P1 | BR-009 to BR-016 |
| US-004 | Accept the Request or Return Without Reporting | P0 | BR-017, BR-018 |
| US-005 | Have the Report Job Submitted and Announced Automatically | P0 | BR-018 to BR-020 |

## 4. Business Rules

### BR-001: There is no access check inside this module

The controller starts the selection program immediately: it does not retrieve
the signed-in user for an authority check and it calls neither the school-user
check (SGM580) nor the group/user check (GETUSR). Access to the module is
therefore enforced only by the calling menu and by IBM i object authority on
STC788CL, STC788 and the files it uses.

Source: STC788CL.CLP lines 9-30 -- PGM begins by declaring variables and
calls STC788 as its first executable statement; no CALL SGM580 / GETUSR and no
RTVUSRPRF appear anywhere in the 68-line member.

### BR-002: The request screen is the only screen, with two command keys

The user is shown one 24 x 80 screen titled "Tchr Estimate Class Commission
Payable" carrying the program reference 'STC788', the current date, the two
payment date fields, the two schedule fields, the control lines, and an error
line. Only two command keys are enabled: Cmd 01 (Return) and Cmd 07 (Accept).
The time shown beside the "Time:" label is never filled in by this program.

Source: STC788FM.DSPF record SCRN1 -- CF01 and CF07 only (no Cmd 03 / Cmd 12),
title text at row 2, 'Cmd 01 = Return' and 'Cmd 07 = Accept' at row 23; the
Time field (row 2, column 71) has no matching program field, and the only TIME
operation in STC788.RPG (line 250) writes a work field used for schedule
validation.

### BR-003: Both payment dates are mandatory

A report cannot be requested without a "payment date from" and a "payment date
to". A blank from-date is refused with "Date from must not be blank !"; a
blank to-date is refused with "Date from must not be blank !" (the message
text repeats the from-date wording), and the affected field is locked until it
is corrected.

Source: STC788.RPG lines 56-61 (zero test on the from-date, message 05, field
lock 25) and lines 92-97 (zero test on the to-date, message 07, field lock 26).

### BR-004: Each payment date must be a real calendar date

Each entered payment date is read in day/month/year form and checked as a real
calendar date by the shared date-format checker (SGM525). An impossible date
(for example 31 02 2024) is refused -- "Date from must be in YYYYMM format."
for the from-date and the same wording for the to-date -- and the field is
locked. The wording is misleading: the fields are entered and checked as
day/month/year, not as a year-month value.

Source: STC788.RPG lines 71-79 (SGM525 on the from-date, message 06, lock 25)
and lines 106-115 (SGM525 on the to-date, message 08, lock 26); the screen
edit words for both fields are day/month/year.

### BR-005: Each payment date must fall inside the maintained valid year range

Both dates are also passed to the shared year-range validator (DAT506), which
reads the from-year and to-year limits from the system control table and, when
the date is outside them, supplies its own message text; that text is shown on
the error line and the field is locked.

Source: STC788.RPG lines 80-89 (from-date, utility message written straight to
the error line, lock 25) and lines 116-125 (to-date, lock 26); DAT506 chains
the two year-limit rows and returns its 34-character message.

### BR-006: The payment date range must run forwards

If the to-date is earlier than the from-date, the request is refused with
"Date from must be <= date to." and both date fields are locked.

Source: STC788.RPG lines 137-142 (converted to-date less than converted
from-date, message 09, locks 25 and 26).

### BR-007: The payment date range must stay inside one calendar month

The from-date and the to-date must have the same year and month. A range that
crosses a month boundary is refused with "From Date Yr/Mth <> To Date
Yr/Mth." and both date fields are locked. This is what makes the report a
single-period report.

Source: STC788.RPG lines 144-149 (year-and-month part of the from-date
compared with the year-and-month part of the to-date, message 11, locks 25 and
26); the year-month values are derived at lines 67-68 and 103-104.

### BR-008: Without a booked run, the period may not include today or later

When the user asks for an immediate run (both schedule fields blank), the
payment to-date must be strictly earlier than the current system date;
otherwise "Date to must be <  system date." is shown and the to-date field is
locked. This rule is switched off as soon as a schedule date or time is
entered, which is what allows a future period to be booked (see BR-016).

Source: STC788.RPG lines 126-135 (to-date greater than or equal to the system
date and both schedule fields zero, message 10, lock 26); the system date is
built once at start-up from the date services (lines 310-319).

### BR-009: No schedule requested means run now

When both the schedule run date and the schedule run time are blank, all
schedule validation is skipped and, on accept, the job is submitted for
immediate processing.

Source: STC788.RPG lines 151-156 (both-zero test branches straight to the end
of validation); STC788CL.CLP lines 49 and 61-64 (when the returned run date is
zero the job is submitted with no schedule attributes).

### BR-010: A schedule time without a schedule date is invalid

If a schedule time is entered while the schedule date is blank, the request is
refused with "Invalid Run at Date entered." and the date field is locked.

Source: STC788.RPG lines 153-163 (the zero test on the schedule date is
reached only when the schedule time is non-zero; message 01, lock 41).

### BR-011: The schedule date must be a real date inside the valid year range

The schedule date is converted to a short system date and checked as a real
calendar date; an invalid date is refused with "Invalid Run at Date entered."
It is then checked against the maintained year range, and a year outside the
range is refused with the validator's own message text. In both cases the
schedule date field is locked.

Source: STC788.RPG lines 164-194 (conversion, calendar check, message 01, lock
41; year-range check with the validator's message copied to the error line,
lock 41).

### BR-012: The schedule date cannot be in the past

A schedule date earlier than the current date is refused with "Run at Date
cannot be before Current Date." (century first, then date), and the schedule
date field is locked. Today is accepted.

Source: STC788.RPG lines 196-218 (schedule century compared with the system
century, then schedule date compared with the system date, message 02, lock
41).

### BR-013: A booked date must carry a time

If the schedule date is filled in but the schedule time is 0, the request is
refused with "Run at Time can only be 0 if the Run at Date is blank." and the
time field is locked.

Source: STC788.RPG lines 220-226 (schedule time zero test, message 03, lock
42).

### BR-014: The schedule time must be a valid clock time

The schedule time must lie between 0 and 235959, and its minute and second
parts must each be 59 or less; otherwise "Invalid Run at Time entered." is
shown and the time field is locked.

Source: STC788.RPG lines 228-248 (range test below 0 or above 235959, minutes
derived by dividing the value by 100, seconds from the same value, message 04,
lock 42).

### BR-015: A same-day booking must be in the future

If the schedule date is today, the schedule time must be later than the
current system time; a time that has already passed is refused with "Invalid
Run at Time entered." and the time field is locked.

Source: STC788.RPG lines 250-257 (system time taken, then schedule century
equal to the system century, schedule date equal to the system date and
schedule time less than the system time, message 04, lock 42).

### BR-016: When the run is booked, the period must end before the booked date

This is the 2024 enhancement ("Allow to input future date and <= schedule
date"). When a schedule date is present, the payment to-date must be strictly
earlier than the schedule date; otherwise "Date to must be <  schedule date."
is shown and the to-date field is locked. The conversion of the schedule date
and the comparison are the active part of the change; the parallel
"must be < system date" test inside the same block can no longer be reached
(see BR-008 and Known Gaps).

Source: STC788.RPG lines 258-280 (schedule date converted to the same internal
form as the payment dates, then to-date greater than or equal to the converted
schedule date, message 12, lock 26); change marks '29104' and change bars in
the sequence-number area of lines 47, 128-131 and 258-280.

### BR-017: Return discards the request

Cmd 01 (Return) at any time ends the module. The selection program returns the
cancel outcome to the controller, which ends immediately; no job is submitted.
The module keeps no temporary data: no working file is created, and no file
override is left behind.

Source: STC788.RPG lines 49-53 (Cmd 01 handler sets the outcome to 'CANCEL'
and returns); STC788CL.CLP lines 32-34 (cancel outcome branches to the end of
the program).

### BR-018: Accept hands the period to the batch report job

On Cmd 07 (Accept) with every validation passed, the selection program returns
the accept outcome together with the from-date and to-date in year-month-day
form. The controller looks up the configured print job queue from system
option 8228 (via the shared option-lookup program MENU16) and submits the
report program STC789JQ to that queue, passing the two dates as
year-month-day character values.

Source: STC788.RPG lines 282-288 (accept outcome when Cmd 07 is set);
STC788CL.CLP lines 40-47 (option 8228 lookup, job queue taken from the option
alpha value, dates converted to character) and lines 53-55 / 61-63
(SBMJOB CMD(CALL PGM(STC789JQ) PARM(&REPFRC &REPTOC))).

### BR-019: A booked run starts later, an unbooked run starts at once

The controller schedules the job only when the returned schedule date is
non-zero: it then submits with the booked start date and start time; otherwise
it submits the same call to the job queue for immediate processing. The
decision tests the date only, not the time. The schedule values themselves are
not passed to the report program; they are used only as job scheduling
attributes.

Source: STC788CL.CLP lines 49-65 (IF &XRUNDT *EQ 0 branches to the unscheduled
submit; otherwise SBMJOB ... SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)); the JQ
parameter list carries only the two report dates.

### BR-020: The queued job is announced to the user

After submitting -- immediately or scheduled -- the controller calls the shared
job-queue message program (MSGJOBQ) with the job reference 'STC789JQ', so the
user is shown the queued-job confirmation screen before returning to the menu.

Source: STC788CL.CLP line 56 (CALL MSGJOBQ 'STC789JQ ' on the scheduled path)
and line 64 (CALL PGM(MSGJOBQ) PARM('STC789JQ  ') on the immediate path); the
staged MSGJOBQ member displays its message record and waits for a keypress.

### BR-021: The report itself belongs to the batch job

The interactive part of the module produces no output list. Everything the
teacher commission report actually contains -- selection of teacher, class and
commission records, school scope, ordering, subtotals and layout -- happens in
STC789JQ, which is not staged: Unable to determine from source code.

Source: no output (print) specification exists in STC788.RPG; the display file
carries an unused print keyword; the report job is submitted by STC788CL.CLP
lines 53-55 / 61-63.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Tchr Estimate Class Commission Rpt" from the menu; the
   controller STC788CL starts. There is no access-check call, so the screen is
   shown straight away.
2. The selection program reads the menu control record (for the two screen
   control lines) and the signed-in user's row in the user profile table (the
   internal user number is read but not used further), and prepares the
   screen: both payment dates and both schedule fields are blank, and the
   header date shows today.
3. The user enters the payment date from and to (same calendar month), and
   either leaves both schedule fields blank for a run now or fills in a
   schedule date and time for a booked run.
4. On Cmd 07 (Accept) the screen validates: dates present, real, inside the
   valid year range, from not after to, one calendar month, period ends before
   today (immediate run) or before the booked date (booked run), and the
   booked date/time itself valid and not in the past. Any failure shows the
   message, locks the affected field and re-displays the screen.
5. On Cmd 01 (Return) the module ends and nothing is submitted.
6. On a fully passing accept, the controller reads system option 8228 for the
   print job queue name and submits the report job STC789JQ -- immediately, or
   scheduled at the booked date and time -- passing only the two payment dates.
7. The controller displays the job-queued confirmation (MSGJOBQ) and ends.
8. The batch job STC789JQ later produces the teacher commission report as
   spooled output (content and layout: Unable to determine from source code --
   STC789JQ not staged).

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Tchr Estimate Class Commission Rpt"] --> B["Controller STC788CL starts"]
    B --> C["No access check in the controller: no SGM580 and no GETUSR call"]
    C --> D["Selection screen: payment date from and to, schedule run date and time blank"]
    D --> E{"Cmd 01 Return pressed"}
    E -- "yes" --> F["End: no job submitted"]
    E -- "no" --> G{"Cmd 07 Accept pressed"}
    G -- "no" --> H["Screen re-displayed"]
    H --> D
    G -- "yes" --> I{"Both payment dates present, real, in range, same month, from not after to"}
    I -- "no" --> J["Message shown, affected field locked"]
    J --> H
    I -- "yes" --> K{"Schedule fields both blank"}
    K -- "yes" --> L{"Period ends before today"}
    L -- "no" --> J
    L -- "yes" --> M["Accept returned to controller"]
    K -- "no" --> N{"Schedule date and time valid, not in the past, period ends before the booked date"}
    N -- "no" --> J
    N -- "yes" --> M
    M --> O["Print job queue read from system option 8228"]
    O --> P{"Schedule run date returned as non-zero"}
    P -- "yes" --> Q["Submit job STC789JQ with booked start date and time"]
    P -- "no" --> R["Submit job STC789JQ immediately"]
    Q --> S["Job-queued confirmation shown by MSGJOBQ"]
    R --> S
    S --> T["End; batch job STC789JQ produces the report"]
```

## 6. Validation Rules

All validations run in the interactive program on every pass of the screen. A
failure loads the message onto the error line (row 21), locks the affected
field(s), and re-displays the screen. Accept (Cmd 07) is honoured only after a
pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Payment date from must be entered | Payment date from (blank) | "Date from must not be blank !"; from-date locked |
| V2 | Payment date from must be a real day/month/year date | Payment date from | "Date from must be in YYYYMM format."; from-date locked |
| V3 | Payment date from within the maintained year range | Payment date from | message supplied by the shared year-range program; from-date locked |
| V4 | Payment date to must be entered | Payment date to (blank) | "Date from must not be blank !"; to-date locked |
| V5 | Payment date to must be a real day/month/year date | Payment date to | "Date from must be in YYYYMM format."; to-date locked |
| V6 | Payment date to within the maintained year range | Payment date to | message supplied by the shared year-range program; to-date locked |
| V7 | To-date not earlier than from-date | converted to-date < converted from-date | "Date from must be <= date to."; both date fields locked |
| V8 | From and to in the same calendar month | from year-month <> to year-month | "From Date Yr/Mth <> To Date Yr/Mth."; both date fields locked |
| V9 | Immediate run: period must end before today | to-date >= system date and both schedule fields blank | "Date to must be <  system date."; to-date locked |
| V10 | Schedule time requires a schedule date | Schedule date blank, schedule time entered | "Invalid Run at Date entered."; schedule date locked |
| V11 | Schedule date is a real calendar date | Schedule date | "Invalid Run at Date entered."; schedule date locked |
| V12 | Schedule date within the maintained year range | Schedule date | message supplied by the shared year-range program; schedule date locked |
| V13 | Schedule date not before today | schedule century/date < system century/date | "Run at Date cannot be before Current Date."; schedule date locked |
| V14 | Schedule time required when a schedule date is present | Schedule time 0 with schedule date present | "Run at Time can only be 0 if the Run at Date is blank."; schedule time locked |
| V15 | Schedule time is a valid clock time | below 0, above 235959, minute part above 59, or second part above 59 | "Invalid Run at Time entered."; schedule time locked |
| V16 | Same-day schedule time must be in the future | schedule date = today and schedule time <= system time | "Invalid Run at Time entered."; schedule time locked |
| V17 | Booked run: the period must end before the booked date | to-date >= schedule date (schedule date present) | "Date to must be <  schedule date."; to-date locked |

Note: checks V10 to V17 are skipped entirely when both schedule fields are
blank (run-now path), except that V9 applies only on that path.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| USER PROFILE (MENUPRF) | The signed-in user's profile row, chained by user ID at start-up; carries the default menu, default job description, override output queue and job queue, default company and internal user number | BR-002; the internal user number read here is not used further and is not passed to the report job |
| MENU CONTROL (MENUCTL) | Control record read once at start-up; supplies the two control lines shown on the screen | BR-002; its broader contribution is Unable to determine from source code |
| SYSTEM OPTION (OPTIONS, read via MENU16) | Option 8228 names the print job queue the report job is submitted to | BR-018 |
| REPORT JOB REQUEST (no physical file -- parameter set) | The accepted request: payment date from, payment date to (both year-month-day), schedule date/time as job attributes, target job queue | BR-018, BR-019; nothing is written to disk by this module |
| TEACHER CLASS COMMISSION ESTIMATE (physical file Unable to determine from source code) | The teacher/class/commission records the batch job lists for the requested payment date range | read only, by STC789JQ (source not staged) |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| STC788 | STC788CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | STC788CL | System option 8228 lookup (returns description, status, numeric value, edit code and alpha value; the alpha value is used as the job queue) | Available (CTLSRC); staged with real content in the SST930 module folder |
| STC789JQ | STC788CL (SBMJOB) | Batch teacher commission report job | Not found |
| MSGJOBQ | STC788CL | Queued-job confirmation screen | Available (CTLSRC); staged in _SUBPROGRAMS |
| DATGET | STC788 | Retrieve the system date | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATCHG | STC788 (twice) | Date format conversion (system form to year-month-day) | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATE10 | STC788 | System date with century for the screen header | Available (CTLSRC); staged with real content |
| DAT507 | STC788 (five times) | Convert a day/month/year date to year/month/day | Available (CTLSRC); staged with real content |
| SGM525 | STC788 (twice) | Calendar date validity of a day/month/year date | Available (staged with real content in _SUBPROGRAMS) |
| DAT506 | STC788 (three times) | Year-range validation; supplies its own message text | Available (staged with real content) |
| DAT505 | STC788 | Convert the 8-digit schedule date to century plus short date | Available (staged with real content) |
| IDATE | STC788 | Calendar validity of the short schedule date | Available (staged with real content) |

No access-check program (SGM580, GETUSR) is called by this module.

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| STC788FM | STC788 | The selection screen (single record format; declares an unused print keyword) | Available (SCSRC) -- staged with this module |
| MENUPRF | STC788 | User profile row chained by signed-in user ID; the internal user number is read and not used | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | STC788 | Control record read once at start-up; the two same-named control lines fill the screen control lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| OPTIONS | MENU16 (called by STC788CL) | Option 8228 = print job queue name | Available (CTLSRC); file definition staged (OPTIONS.pf in _SUBPROGRAMS) |
| OPTIONX | DAT506 (called by STC788) | Valid from-year and to-year used by the year-range validator | File definition not staged (Not found); the closely related OPTIONS.pf is staged |
| Report source files | STC789JQ (not staged) | Teacher, class and commission records behind the report | Unable to determine from source code |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | No in-program check: no SGM580 and no GETUSR call exists in the staged controller | Access depends on the calling menu and on IBM i object authority for STC788CL / STC788 / STC788FM |
| Read a user profile row | MENUPRF read authority | If the signed-in user has no MENUPRF row, the internal user number is simply set to zero and the screen is displayed anyway (no message) |
| Accept the run | No additional in-program check | The internal user number is never used, and no school-scope parameter is passed to the report job |
| See the report | Batch job authority | Whether the report is limited to the schools the requester is authorized for is Unable to determine from source code (STC789JQ not staged) |

Risk note: the report covers teacher pay (commission) data for the whole
school network. Nothing in the staged source restricts the requester, and the
request that reaches the batch job carries only two dates -- no user number,
no school. Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). All twelve entries are reached by active code:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Invalid Run at Date entered. | Schedule time entered with the schedule date blank, or the schedule date is not a real calendar date |
| 02 | Run at Date cannot be before Current Date. | Schedule date earlier than today |
| 03 | Run at Time can only be 0 if the Run at Date is blank. | Schedule date present but schedule time 0 |
| 04 | Invalid Run at Time entered. | Schedule time out of range, minute or second part above 59, or (for a same-day booking) not after the current time |
| 05 | Date from must not be blank ! | Payment date from left blank |
| 06 | Date from must be in YYYYMM format. | Payment date from is not a real day/month/year date |
| 07 | Date from must not be blank ! | Payment date to left blank (the message repeats the from-date wording) |
| 08 | Date from must be in YYYYMM format. | Payment date to is not a real day/month/year date (the message repeats the from-date wording) |
| 09 | Date from must be <= date to. | Payment date to is earlier than the payment date from |
| 10 | Date to must be <  system date. | Immediate run requested with a period that includes today or a future date |
| 11 | From Date Yr/Mth <> To Date Yr/Mth. | The payment date range crosses a calendar month |
| 12 | Date to must be <  schedule date. | Booked run requested with a period that does not end before the booked date |

In addition, the shared year-range validator (DAT506) supplies its own message
text (including the maintained from-year and to-year); that text is displayed
verbatim on the error line when it flags a date.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| No access check in the module | STC788CL contains no SGM580 or GETUSR call, unlike sibling listing modules. Any user who can reach the menu option and execute the program can request this teacher-pay report. | BR-001; US-001, US-005 |
| Batch report program not staged | STC789JQ is not in staging: the report's content, layout, school scope, and whether commission figures are restricted to the requester's schools cannot be documented. The request itself carries only the two dates -- no user number and no school list. | BR-018, BR-019, BR-021; US-005 |
| Payment period is one month only | The from and to dates must be in the same calendar month, so a term or multi-month review needs several runs. As-coded behaviour. | BR-007; US-002 |
| Confusing date messages | The "must be in YYYYMM format" and "Date from must not be blank !" messages are shown against the to-date and against day/month/year fields; the wording does not match what the user typed. | BR-003, BR-004; US-002 |
| Unreachable variant of the period rule | Inside the post-schedule-validation block, the branch that re-applies "Date to must be < system date" can never be reached (a blank schedule date with a schedule time already fails earlier, and both fields blank skip the block). The reachable rule is the booked-date comparison. | BR-008, BR-016; US-003 |
| A cleared booking can stay sticky | The schedule date returned to the controller is only re-set when a schedule date is entered and validated; if a user books a run, then clears the schedule fields and accepts, the schedule date may still be returned as non-zero, and the controller schedules on the date alone (it does not test the time). As-coded behaviour; would need a live test to confirm in practice. | BR-019; US-003, US-005 |
| Unused data from the user profile | The internal user number from the user profile table is read at start-up and never used; a user missing from that table is not reported. | BR-002; US-001 |
| Screen time never shown | The "Time:" value on the header is never written by the program, so the clock field stays blank. | BR-002; US-001 |
| Only two command keys | Cmd 03 and Cmd 12 are not enabled on the record; the only way to leave without reporting is Cmd 01 (Return). Pressing another function key is not handled by the program. | BR-002, BR-017; US-004 |
| Unreachable cleanup in the controller | The controller's "remove all file overrides" statement sits after the last branch label path and can never run; the module sets no overrides anyway. | BR-017, BR-020 |
| Date services are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable from staged source. | BR-008, BR-011, BR-012 |

## 12. Considerations for Modernisation

1. **Recover or rebuild STC789JQ** (the batch report generator) so the report
   content, layout and school scoping of teacher commission payable are known
   and can be carried across.
2. **Add an explicit authorization step**: the module currently relies on menu
   and object authority only. A modern equivalent should check the requester
   (school user group and access level) and scope the report to the schools the
   requester may see, passing that scope to the report job.
3. **Relax or explain the single-month rule**: multi-month commission reviews
   currently need one run per month.
4. **Fix the message wording**: use "Payment date to ..." wording and
   day/month/year format hints instead of the copied from-date and YYYYMM text.
5. **Remove dead logic**: the unreachable "before system date" branch inside
   the booked-run block, the unused internal user number, the unused
   year-month work value, the unused date work area, the unused field-lock
   group, the screen time field that is never filled, the unused print keyword
   on the display file, and the unreachable override cleanup in the controller.
6. **Make an unbooking explicit**: clearing the schedule fields should reset
   the returned schedule date to zero, and the controller should require both
   a date and a time before scheduling.
7. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native date/time handling, and replace
   the option-8228 job-queue lookup with a configuration setting.

## 13. Modification History

From the source headers and the sequence-area change marks in the staged
members:

| Date | Author | Change |
|---|---|---|
| 04 Mar 2016 | Janice Tay | STC788 ("Teacher Estimate Unpaid List By Period") and STC788CL ("CL for STC788") written |
| 291024 (29 Oct 2024) | TAYLH | "Allow to input future date and <= schedule date": the old hard rule that the payment to-date be below the system date is commented out (line 128, column 7 '*') and replaced by (a) the same rule applied only when no schedule is requested (lines 129-131) and (b) a new rule that the payment to-date be earlier than the booked schedule date (lines 258-280, message 12) |
| display file, header comment | TRACY / QPGMR (1991/1994 tool stamps) and A*%%TS stamp 20160309 TAYLH | STC788FM last saved 09 Mar 2016 by TAYLH; the record text still reads 'Event performance reporting selection screen', a copy-paste residue from another module |

No line in STC788.RPG carries '-' in column 7 (no commented-out code block);
the one commented-out statement removed by the 2024 change is marked with '*'
in column 7 and is listed above and in the Functional Specification section 23.
