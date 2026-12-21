# Exam Receipt In Advance Listing

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Exam Receipt In Advance Listing module
(menu S652: controller program SPM153CL, interactive program SPM153, batch
listing job SPM154JQ) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module lets an authorized user request, as at a chosen report date, a
listing of examination fee receipts received in advance -- details by school,
summary by school and exam grade, or both -- optionally delivered in Excel
format by e-mail. The listing covers one directly entered school, a set of
multi-selected schools, or (when no school is selected) all schools. The run
executes immediately as a batch job or is scheduled for a later date and
time. The screen only collects and validates the selection; the actual
listing is produced by the batch job.

Source basis: staged members SPM153CL.CLP (76 lines), SPM153.RPG (408 lines),
SPM153FM.DSPF (109 lines) in
01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing. No live system access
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

## 1. System Overview

The Exam Receipt In Advance Listing menu supports the reporting of examination
fee receipts that were received before the exam period (the source header
notes that the report is only available from 01/05/2016 because exam periods
only start from 01/04/2016). The user chooses the report date as at (the
screen pre-fills today), marks the report option(s), optionally selects the
school(s) to include, answers the Excel download question, optionally gives a
run-at date and time, and accepts. The controller then submits the batch
listing job to the configured job queue and announces the submission. The
selected school(s) travel to the batch job through a per-run member of a work
file (WRKDLC) that the controller allocates before the screen opens.

| Program | Type | Purpose |
|---|---|---|
| SPM153CL | CL controller | Allocate and override a per-run work file member (WRKDLC); run the selection screen; on cancel, delete the member; on accept, resolve the job queue from system option 8228 and submit or schedule the batch listing job SPM154JQ (job name EXM_RIA); announce the submission (MSGJOBQ); clear all file overrides |
| SPM153 | Interactive RPG | One selection screen: school selection (direct entry or multi-select), the two report options, the report date, the Excel download option, and the optional run-at date/time; validate everything; write the selected school(s) to the per-run work file; return the accept or cancel outcome |
| SPM153FM | Display file | The selection screen (screen text: 'Event performance reporting selection screen'; on-screen title "Exam Receipt In Advance Listing") |
| SPM154JQ | Batch listing program (job) | Produces the actual listing(s) and, when requested, the Excel download by e-mail. Source not staged: content, layout, data scope and the e-mail mechanism are Unable to determine from source code |

The module writes to one working file only: the per-run member of WRKDLC that
carries the selected school number(s) to the batch job. No master file is
updated by any staged part of this module.

## 2. How to Access This Module

This module is offered as menu option "Exam Receipt In Advance Listing" (S No
652) in the Music School Administration menu. The staged controller contains
NO program-access call (no SGM580, no GETUSR, no SGM527 at entry): access is
enforced by the calling menu and by IBM i object authority on the program.
This is a deviation from sibling listing modules (for example S651 SPM798CL,
which gates entry with SGM580) and is flagged in Known Gaps.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 652) | (option number not confirmed from source) | SPM153CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SPM153-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Exam Receipt In Advance Listing Selection Screen | P0 | BR-001, BR-002 |
| US-002 | Choose Which Schools the Listing Covers | P0 | BR-003 to BR-006 |
| US-003 | Choose the Report Date As At | P0 | BR-007 to BR-011 |
| US-004 | Choose the Report Options and the Excel Download | P0 | BR-012 to BR-014 |
| US-005 | Optionally Schedule the Run for a Later Date and Time | P1 | BR-015 to BR-018 |
| US-006 | Accept the Selection or Cancel the Run | P0 | BR-002, BR-019 |
| US-007 | Have the Report Job Submitted and Announced Automatically | P0 | BR-019 to BR-021 |

## 4. Business Rules

### BR-001: Entry is controlled by the calling menu, not by an in-program check

The staged controller performs no program-access call at entry (no SGM580, no
GETUSR, no SGM527). Who may open this module is enforced by the calling menu
and by IBM i object authority on the programs and files. This differs from
sibling listing modules, which gate entry with SGM580; it is reported as a
deviation, not as a defect.

Source: SPM153CL.CLP -- the program starts directly with the work-file member
setup (MBRGET/ADDMBR/OVRDBF) and the call to SPM153; no access-check CALL
exists anywhere in the CLP.

### BR-002: The controller keeps the school selection in a private per-run work file member

Before the screen opens, the controller obtains a free member name (MBRGET),
adds that member to the work file WRKDLC (ADDMBR), and overrides the file to
the new member (OVRDBF). All school selections made on the screen go into
that private member. On cancel the member is deleted again (ZAPMBR); on
accept the member name is handed to the batch job as a parameter. All file
overrides are cleared at the end of the controller (DLTOVR *ALL).

Source: SPM153CL.CLP -- MBRGET PARM(&MBR1); ADDMBR PARM('WRKDLC' &MBR1);
OVRDBF FILE(WRKDLC) MBR(&MBR1); on cancel ZAPMBR PARM('WRKDLC  ' &MBR1); at
END: DLTOVR FILE(*ALL).

### BR-003: A directly entered school must exist

If the user types a school number on the screen (instead of using the
multi-school selection), the number must exist in the school master table
(TBLSTR); otherwise "School selected does not exist." is shown and the school
fields are locked.

Source: SPM153.RPG -- CHKSTR subroutine: chain TBLSTR by the entered school
number; on not-found load message 01, set the school field highlight
indicator, re-display.

### BR-004: A directly entered school must be one the user is authorized for

The directly entered school number is also checked against the user's school
access authority by the shared school-authority program (SGM527, user
internal number + school number). If the user is not authorized for that
school, "You are not authorised to access this school." is shown and the
school fields are locked.

Source: SPM153.RPG -- CHKSTR subroutine: after the school-master hit, CALL
SGM527 with the user internal number and the school number; when the result
is not 'Y', load message 02, lock the school fields, re-display.

### BR-005: The multi-school selection offers only selectable schools the user is authorized for

Cmd 02 opens the shared multi-school selection (SST632). Its school list is
restricted to schools that carry the "selectable" indicator and for which the
user has school access authority (SGM527, checked inside SST632). The
selections the user marks are written by SST632 into the per-run work file
member (one record per selected school, school number only). SST632 returns
whether one or more schools were selected; on a plain Return it deletes all
records from the per-run work file first.

Source: SST632.rpg (staged, _SUBPROGRAMS) -- header note "This program stores
the selected Schools in the WRKDLC file. (Multi-Member)"; the list loop chains
TBLSTX (selectable indicator 'Y') and SGM527 per school; the write routine
stores one record per marked school and deletes unmarked ones; the Return path
clears the work file.

### BR-006: No school selection means the listing covers all schools

When no school is selected (no direct entry and no multi-select), the screen
shows the hint "(Blank = all authorised schools)" and the school flag
returned to the controller -- and on to the batch job -- is 'N'. What the
batch job then actually covers (all schools, or the user's authorized
schools) is Unable to determine from source code (SPM154JQ not staged); the
screen hint wording suggests all authorized schools.

Source: SPM153.RPG -- description pool line 02 "(Blank = all authorised
schools)" displayed when no school is selected; WRTDTA sets the school flag
'N' when no school number is present.

### BR-007: A report date as at is required, and the screen pre-fills today

The Report Date As At field is pre-filled with the current system date when
the screen opens. If it is zero (blank) on accept, "Report date as at must
not be blank !" is shown and the field is locked.

Source: SPM153.RPG -- INIT subroutine copies the century-inclusive system
date (DATE10) into the screen date field; the zero test on accept loads
message 09 and locks the field.

### BR-008: The report date must form a real calendar date

The entered day/month/year value is converted to year-month-day form (DAT507)
and the 2016 cutoff test below is run on that converted value; the date is
also validated as a real calendar date by the shared date-format program
(SGM525, which checks the year, month 01-12, and the day against the month
including leap years). On failure, "Report date as at must be in YYYYMM
format." is shown and the field is locked (the message text is stale -- see
BR-011 and Known Gaps).

Source: SPM153.RPG -- CALL DAT507 (DMY to YMD) on the screen date; CALL SGM525
on the screen date; on 'Y' (invalid) load message 10, lock the field.

### BR-009: The report date must be on or after 01/05/2016

The report is only available for exam periods, which (per the source header
note) start from 01/04/2016. The check rejects any report date on or before
01/05/2016 (a date of exactly 01/05/2016 is rejected; the earliest accepted
date is 02/05/2016), showing "Report date as at must be >= 01/5/2016." and
locking the field. The message wording and the check do not quite agree (see
Known Gaps); the behaviour is reported exactly as coded.

Source: SPM153.RPG -- the converted year-month-day value is compared
less-than-or-equal to 20160501; on failure load message 11, lock the field,
re-display. Header note: "Report is NOT AVAILABLE Before 1/5/2016".

### BR-010: The report date must be within the allowed system year range

The report date is also checked by the shared year-range utility (DAT506).
Outside the allowed range, the utility's own message text is shown on the
error line and the field is locked.

Source: SPM153.RPG -- CALL DAT506 on the screen date, passing the screen error
line as the message area; on failure set the field lock and re-display.

### BR-011: At least one report option must be marked with X

The screen offers two report options: "1. Details by School" and "2. Summary
By School, Exam Grade". If neither option contains 'X', "At least one report
must be selected." is shown and both option fields are locked. Marking either
option on its own, or both at once, is accepted; the source imposes no
restriction on combining them.

Source: SPM153.RPG -- the two option fields are tested "not equal to 'X'"
combined with AND, so the error fires only when NEITHER option is 'X'; on
failure load message 03 and lock both option fields.

### BR-012: The Excel download answer must be Y or N

The question "To receive data in EXCEL format by- email Y/N ?" must be
answered 'Y' or 'N'; anything else (including blank) is rejected with
"Please enter 'Y'-Yes or 'N'-No for download data." and the answer field is
locked.

Source: SPM153.RPG -- the download field is tested not 'Y' and not 'N'; on
failure load message 12 and lock the field.

### BR-013: Requesting the Excel download requires an e-mail address on the user's employee record

When the download answer is 'Y', the shared e-mail check program (SGM670)
looks up the user's employee record (company + staff number from the user
preference file) and returns whether an e-mail address is present. If no
e-mail address exists, "You do not have email address in employee master." is
shown; however, as coded, the answer field is NOT locked and the screen is
not forced to re-display -- the check is advisory, and the user can still
press Cmd 07 to accept the run with the download flag 'Y'. The download flag
is passed to the batch job (the e-mail itself is not staged: Unable to
determine from source code).

Source: SPM153.RPG -- when the download field is 'Y', CALL SGM670 into a check
variable; when the result is not 'Y', load message 13; SGM670.rpg (staged)
chains the employee master by company and staff number and returns 'Y' only
when the e-mail address field is not blank.

### BR-014: No schedule requested means an immediate run

If both the Run at Date and the Run at Time are blank (zero), all schedule
validation is skipped and the controller submits the job for immediate
processing. The screen opens with both fields blank, so the natural path is
an immediate run.

Source: SPM153.RPG -- both-zero test jumps past the schedule checks to the
accept path; SPM153CL.CLP -- the immediate SBMJOB branch (no SCDDATE/
SCDTIME) is taken when the run-at date parameter is zero.

### BR-015: A run-at date must be a valid calendar date within the allowed year range

When a Run at Date is given, it must be a real calendar date in day/month/
year form, checked by the shared date utility IDATE; on failure "Invalid Run
at Date entered." is shown and the date field is locked. The date must also
fall within the allowed year range (DAT506); on failure the utility's own
message text is shown. The 8-digit screen date is converted to the 6-digit
form passed back to the controller (DAT505).

Source: SPM153.RPG -- DAT505 (8-digit screen date to 6-digit parameter), IDATE
on the 6-digit date (message 05), DAT506 (utility message).

### BR-016: The run-at date cannot be before today

A Run at Date earlier than the current system date is rejected with "Run at
Date cannot be before Current Date." The comparison is made century first,
then date; today and later dates are accepted.

Source: SPM153.RPG -- the schedule date is converted to century + year-month-
day (DATCHG) and compared against the system century/date; on failure load
message 06 and lock the date field.

### BR-017: A run-at date requires a run-at time, and a run-at time without a date is invalid

If the Run at Time is entered but the Run at Date is blank, "Invalid Run at
Date entered." is shown and the date field is locked. If the Run at Date is
present but the Run at Time is 0, "Run at Time can only be 0 if the Run at
Date is blank." is shown and the time field is locked.

Source: SPM153.RPG -- the date-zero test (reached only when a schedule is
requested) loads message 05; the time-zero test (reached only when the date is
present) loads message 07.

### BR-018: The run-at time must be a valid time, and not earlier than now when the date is today

The Run at Time must be a number between 0 and 23:59:59, with the minute
component (the value divided by 100, kept to its two minute digits) and the
second component (the last two digits of the value) each 59 or less;
otherwise "Invalid Run at Time entered." is shown. If the Run at Date is
today, a Run at Time strictly earlier than the current system time is
rejected with the same message; a time equal to the system time is accepted.
In all cases the time field is locked.

Source: SPM153.RPG -- range test below 0 or above 235959; the minute test
divides the time value by 100 and stores the quotient in a two-digit field,
so only the minute component is compared against 59; the second test keeps
the last two digits of the value (the second component); the same-day test
rejects a time strictly less than the system time (TIME to QTIME). All
raise message 08 with the time field lock.

### BR-019: Accept hands the selections -- and the work file member -- to the batch listing job

On accept (Cmd 07) with all validations passing, the screen writes a
directly entered school (if any) into the per-run work file member and
returns to the controller: the report date as at (year-month-day form), both
report flags, the school flag ('Y' when school(s) are selected, 'N' when
none), the Excel download answer, and the run-at date/time. The controller
then looks up the configured job queue name from system option 8228 (via the
shared option-lookup program MENU16) and submits the batch listing program
SPM154JQ as job EXM_RIA on that queue, passing the report date, both report
flags, the school flag, the work file member name, and the download flag.

Source: SPM153.RPG -- accept path sets the accept code and returns the
parameters; SPM153CL.CLP -- CHGVAR &CTLQS = 8228, CALL MENU16, job queue taken
from the option value; SBMJOB CMD(CALL PGM(SPM154JQ) PARM(&ASDTC &REP1 &REP2
&MTRNUM &MBR1 &DWNLDD)) JOB(EXM_RIA) JOBQ(&RUNQ).

### BR-020: A valid schedule makes the job start later

If a Run at Date and Run at Time were given (and validated), the job is
submitted with that schedule (start date and start time); otherwise it is
released to the job queue for immediate processing.

Source: SPM153CL.CLP -- IF &XRUNDT *EQ 0 THEN the immediate SBMJOB label,
ELSE the SBMJOB with SCDDATE(&XSCHDT) SCDTIME(&XSCHTM).

### BR-021: The submission is announced, and the per-run member is cleaned up on cancel

After submission (immediate or scheduled), the controller calls the shared
job-queue message program (MSGJOBQ) with the job reference 'EXM_RIA', so the
user sees a confirmation that the job was queued. If the user cancels instead
(Cmd 01), the controller deletes the per-run work file member (ZAPMBR) so no
leftover member remains. In both paths the controller clears all file
overrides (DLTOVR *ALL) before ending.

Source: SPM153CL.CLP -- CALL MSGJOBQ with 'EXM_RIA' in both submission
branches; END1 label: CALL ZAPMBR PARM('WRKDLC  ' &MBR1); END label: DLTOVR
FILE(*ALL).

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Exam Receipt In Advance Listing" from the menu; the
   controller SPM153CL starts.
2. The controller allocates a new member of the work file WRKDLC, adds it to
   the file, and overrides the file to that member.
3. The selection screen is shown: the report date pre-filled with today, the
   school area showing "(Blank = all authorised schools)", the two report
   options, the Excel download question, and blank Run at Date / Run at Time.
4. The user may: type a school number directly (checked against the school
   master and the user's school authority), or press Cmd 02 for the
   multi-school selection (only selectable, user-authorized schools are
   listed; the chosen schools are written into the per-run work file).
5. The user marks at least one report option with X (either or both) and
   answers the Excel download question Y or N (Y is checked against an
   e-mail address on the user's employee record; see BR-013).
6. Optionally the user gives a Run at Date and Run at Time for a scheduled
   run.
7. On Cmd 07 (Accept Selections) the screen validates everything; on any
   failure the message is shown, the affected field(s) are locked, and the
   screen is re-displayed.
8. On a fully passing accept, the screen writes a directly entered school
   (if any) to the per-run work file and returns the accept outcome with the
   report date, both report flags, the school flag, the download flag, and
   the schedule date/time.
9. The controller reads system option 8228 for the job queue name, converts
   the report date to character, submits job EXM_RIA running SPM154JQ
   (immediately, or scheduled at the given date and time), and displays the
   job-queued confirmation.
10. Cmd 01 (Return) at any time: the screen returns the cancel outcome; the
    controller deletes the per-run work file member.
11. In all cases the controller clears all file overrides and ends.
12. The batch job EXM_RIA later produces the listing(s) and the optional
    Excel e-mail delivery (SPM154JQ not staged: content and e-mail mechanism
    Unable to determine from source code).

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Exam Receipt In Advance Listing"] --> B["Controller SPM153CL starts"]
    B --> C["Per-run work file member allocated and overridden (WRKDLC)"]
    C --> D["Selection screen: report date pre-filled with today, school area blank, both report options, Excel download question, run at date/time blank"]
    D --> E{"Cmd 02 Multi School pressed"}
    E -- "yes" --> F["Multi-school selection SST632: selectable and authorized schools listed, selection written to per-run work file"]
    F --> D
    E -- "no" --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["Per-run work file member deleted; end, no job submitted"]
    G -- "no" --> I{"Cmd 07 Accept Selections pressed"}
    I -- "no" --> D
    I -- "yes" --> J{"All validations pass"}
    J -- "no" --> K["Error message shown, affected field locked, screen re-displayed"]
    K --> D
    J -- "yes" --> L["Direct school entry written to per-run work file if present; accept outcome returned to controller"]
    L --> M["Job queue read from system option 8228"]
    M --> N{"Run at Date present"}
    N -- "yes" --> O["Submit batch job SPM154JQ as EXM_RIA scheduled at run at date and time"]
    N -- "no" --> P["Submit batch job SPM154JQ as EXM_RIA immediately"]
    O --> Q["Job-queued confirmation shown (MSGJOBQ)"]
    P --> Q
    Q --> R["Overrides cleared; end; batch job produces the listing(s) and optional Excel e-mail"]
```

## 6. Validation Rules

All validations run in the interactive program on every screen pass; a
failure loads the message onto the screen error line (row 21), locks the
affected field(s), and re-displays the screen. Accept is processed only after
a pass in which every check succeeds. The checks run in this order: school
(direct entry only), report date, report options, download answer, schedule.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Directly entered school exists in the school master | School number (direct entry, no multi-select in effect) | "School selected does not exist."; school fields locked |
| V2 | Directly entered school authorized for the user (SGM527) | School number (direct entry) | "You are not authorised to access this school."; school fields locked |
| V3 | Report date as at must be entered | Report date | "Report date as at must not be blank !"; report date locked |
| V4 | Report date forms a real calendar date | Report date (converted to year-month-day) | "Report date as at must be in YYYYMM format."; report date locked |
| V5 | Report date not on or before 01/05/2016 | Report date (converted) | "Report date as at must be >= 01/5/2016."; report date locked |
| V6 | Report date a valid day/month/year date (SGM525) | Report date | "Report date as at must be in YYYYMM format."; report date locked |
| V7 | Report date within allowed year range (DAT506) | Report date | message supplied by the shared year-range program; report date locked |
| V8 | At least one report option marked X | Details / Summary options (error only when neither is 'X') | "At least one report must be selected."; both option fields locked |
| V9 | Download answer is Y or N | Excel download question | "Please enter 'Y'-Yes or 'N'-No for download data."; answer field locked |
| V10 | Download Y requires an e-mail address on the user's employee record (SGM670) | Download answer 'Y' | "You do not have email address in employee master."; field NOT locked, no forced re-display (advisory -- see BR-013) |
| V11 | Run-at consistency and date validity: time present without date; date not a real calendar date (IDATE); date outside year range (DAT506); date before today | Run at Date / Run at Time (schedule path) | "Invalid Run at Date entered." / year-range utility message / "Run at Date cannot be before Current Date."; run at date locked |
| V12 | Run-at time: zero with date present; out of range; minute or second component greater than 59; same-day time earlier than now | Run at Time (schedule path) | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered."; run at time locked |

Note: the schedule checks (V11, V12) are skipped entirely when both the Run
at Date and the Run at Time are zero (immediate run). The school checks (V1,
V2) apply only to a directly entered school number; when the multi-school
selection is used, the authority restriction happens inside SST632's school
list instead.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| School (TBLSTR) | School/store master table; a directly entered school number must exist here, and the school name is displayed from it | read-only lookups |
| School selection (WRKDLC work file, per-run member) | The selected school number(s) for this run, written by the screen (direct entry) or by SST632 (multi-select) and handed to the batch job by member name | the only file this module writes |
| School authority (SCHUAL) | User + school access authority records, checked via SGM527 for a direct entry and inside SST632 for the multi-select list | read-only, via the called programs |
| User preference (MENUPRF) | The user's preference record keyed on user id; supplies the user's internal user number used in the authority checks | read-only chain at start |
| Menu control (MENUCTL) | Control record read once at start; same-named control lines fill the screen control display lines | read-only chain at start |
| System option (OPTIONS, read via MENU16) | Option 8228 names the job queue for the listing job | read-only lookup on accept |
| Employee (SYSEMP, read via SGM670) | Employee master record; an e-mail address must be present when the Excel download is requested | read-only, via the called program (file definition not staged) |
| Report job request (no physical file beyond the work file member -- parameter set) | Report date, details flag, summary flag, school flag, work file member name, download flag, schedule date/time, job queue | passed to SPM154JQ on accept |
| Exam receipt records (physical file Unable to determine from source code) | The examination fee receipt-in-advance records that the batch job lists for the requested date and school scope | read only, by the batch job SPM154JQ (source not staged) |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SPM153 | SPM153CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MBRGET | SPM153CL | Obtain a free work file member name | Available (staged, _SUBPROGRAMS -- real content) |
| ADDMBR | SPM153CL | Add the member to the WRKDLC work file | Available (staged, _SUBPROGRAMS -- real content) |
| MENU16 | SPM153CL | System option 8228 lookup (job queue name) | Available (staged, SST930 module folder -- real content) |
| SPM154JQ | SPM153CL (SBMJOB) | Batch exam receipt-in-advance listing job (job name EXM_RIA) | Not found |
| MSGJOBQ | SPM153CL | Job-queued confirmation message | Available (CTLSRC) |
| ZAPMBR | SPM153CL | Delete the per-run work file member on cancel | Available (staged, _SUBPROGRAMS -- real content) |
| SST632 | SPM153 | Multi-school selection; writes the selection to the per-run work file and returns a selected / not-selected flag | Available (staged, _SUBPROGRAMS -- real content) |
| SGM527 | SPM153 | School access authority check for a directly entered school (user internal number + school number) | Available (staged, _SUBPROGRAMS -- real content) |
| SGM670 | SPM153 | E-mail address presence check for the Excel download option | Available (staged, _SUBPROGRAMS -- real content) |
| DAT507 | SPM153 (twice) | Date format conversion (screen system date to year-month-day; report date day-month-year to year-month-day) | Available (CTLSRC; staged with real content) |
| SGM525 | SPM153 | Calendar date validity of the report date (year, month, day incl. leap years) | Available (staged, _SUBPROGRAMS -- real content) |
| DAT506 | SPM153 (twice) | Year-range validation of the report date and the run-at date (supplies its own message) | Available (staged with real content) |
| SGM527 | SPM153 (once) | see above (also called inside SST632 for the multi-select list) | Available (staged, _SUBPROGRAMS -- real content) |
| DAT505 | SPM153 | 8-digit screen date to 6-digit schedule date conversion (with century) | Available (staged with real content) |
| IDATE | SPM153 | Calendar date validity of the run-at date | Available (staged with real content) |
| DATCHG | SPM153 (twice) | Date conversion from system form to year-month-day with century (system date and schedule date) | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATGET | SPM153 | Retrieve the system date | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATE10 | SPM153 | System date with century for the screen header and the pre-filled report date | Available (CTLSRC; staged with real content) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM153FM | SPM153 | The selection screen (also declares a PRINT attribute that no staged output specification references) | Available (SCSRC) -- staged with this module |
| MENUCTL | SPM153 | Control record read once at start; same-named control lines fill the screen control display lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| MENUPRF | SPM153 | User preference record keyed on the user id; supplies the user's internal user number | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| TBLSTR | SPM153 | School master: existence check and name display for a directly entered school | Available (MMSRC/CTLSRC); file definition staged (TBLSTR.pf in _SUBPROGRAMS) |
| WRKDLC | SPM153 and SST632 (called from SPM153) | Per-run work file carrying the selected school number(s) to the batch job | Available; file definition staged (WRKDLC.pf in _SUBPROGRAMS) |
| SCHUAL | SGM527 and SST632 (called from SPM153) | School access authority (user + school); one reference in SPM153's own source sits in commented-out code | Available; file definition staged (SCHUAL.pf in _SUBPROGRAMS) |
| OPTIONS | MENU16 (called from SPM153CL) | Option 8228 = job queue name for the listing job | Available (CTLSRC); file definition staged (OPTIONS.pf in _SUBPROGRAMS) |
| SYSEMP | SGM670 (called from SPM153) | Employee master record for the e-mail address check | Not found (file definition not staged) |
| GLCNTL | SGM670 (called from SPM153) | Company control record (company number for the employee lookup) | Available (staged, _SUBPROGRAMS) |
| TBLSTX | SST632 and SGM527 (called from SPM153) | School extension table (selectable-school indicator used by the multi-select list) | Not found (file definition not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | Calling menu + IBM i object authority (NO in-program entry check in the staged source) | Deviation from sibling modules (e.g. S651 gates with SGM580); flagged in Known Gaps |
| Enter a school directly | School must exist (TBLSTR) and the user must hold school access authority for it (SGM527, user internal number + school) | Active in-program check; failure locks the school fields |
| Multi-school selection | SST632 lists only schools with the selectable indicator set and only schools the user is authorized for (SGM527 inside SST632) | Filter at list level; the user cannot mark an unauthorized school |
| Request the Excel download | The user's employee record should contain an e-mail address (SGM670) | Active in-program check, but advisory only: the message is shown without locking the field or blocking accept (see BR-013) |
| Accept the run | No additional in-program check in the staged source | What a "no school selected" run actually covers (all schools vs all authorized schools) is enforced, if at all, in the batch job SPM154JQ, which is not staged: Unable to determine from source code |

Risk note: the listing covers examination fee receipt (financial) data. The
module does enforce school-level authorization for direct entry and for the
multi-select list; however, the scope of an unselected-schools run and of the
Excel e-mail delivery are not verifiable from the staged source (SPM154JQ not
staged). Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). Thirteen entries are defined; twelve are used by active code:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | School selected does not exist. | A directly entered school number is not in the school master |
| 02 | You are not authorised to access this school. | A directly entered school is not authorized for the user (SGM527) |
| 03 | At least one report must be selected. | Neither report option contains 'X' (one or both is accepted) |
| 04 | Please use 'X' only | NOT referenced by any active code (defined but unused -- see Known Gaps) |
| 05 | Invalid Run at Date entered. | Run at Time entered with Run at Date blank, or Run at Date not a valid calendar date (IDATE) |
| 06 | Run at Date cannot be before Current Date. | Run at Date earlier than today |
| 07 | Run at Time can only be 0 if the Run at Date is blank. | Run at Date present but Run at Time 0 |
| 08 | Invalid Run at Time entered. | Run at Time out of range, minute or second component greater than 59, or (for a same-day date) earlier than the current system time |
| 09 | Report date as at must not be blank ! | Report date left blank on accept |
| 10 | Report date as at must be in YYYYMM format. | Report date not a valid day/month/year calendar date (SGM525) or not convertible; the message text is stale -- see Known Gaps |
| 11 | Report date as at must be >= 01/5/2016. | Report date on or before 01/05/2016 (the check rejects dates through 01/05/2016 inclusive) |
| 12 | Please enter 'Y'-Yes or 'N'-No for download data. | Download answer neither Y nor N |
| 13 | You do not have email address in employee master. | Download answer Y but no e-mail address on the user's employee record (SGM670) |

In addition, the shared year-range utility (DAT506) supplies its own message
text for year-range failures; that text is displayed verbatim on the screen
when it flags a date.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch listing program not staged | SPM154JQ is not in staging: the report content, layout, the actual school scope of a "no school selected" run, and the Excel e-mail delivery mechanism cannot be documented. | BR-006, BR-019; US-007 |
| No in-program entry authorization | The staged CLP performs no access check (no SGM580/GETUSR/SGM527 at entry); entry protection depends entirely on the calling menu and object authority. Deviation from sibling listing modules. | BR-001; US-001 |
| Stale or mismatched message texts | Message 10 says "YYYYMM format" for a full DDMMYYYY date check; message 11 says ">= 01/5/2016" but the check rejects 01/05/2016 itself; message 04 ("Please use 'X' only") is defined but never used. Reported as coded. | BR-008, BR-009; US-003, US-004 |
| E-mail check is advisory (not blocking) | When the Excel download is answered 'Y' but the user's employee record has no e-mail address, the message is shown but the answer field is not locked and the run can still be accepted; whether the batch job then delivers anything in that case is Unable to determine from source code (SPM154JQ not staged). | BR-013; US-004 |
| Stale direct-entry school can be re-submitted | After a Cmd 02 multi-select returns no selection, a previously typed school number is not cleared; on accept it is re-validated and written to the work file (school flag 'Y') even though the screen shows "(Blank = all authorised schools)". As-coded behaviour. | BR-006; US-002, US-006 |
| Date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable from staged source. | BR-007, BR-015, BR-016 |
| Older all-schools write logic removed | A commented-out block (the 04046 change) previously wrote the full school list from the school master (filtered by the user's authority) into the work file; it was replaced by the single-school write plus the 'N' flag. Historical note only. | BR-006 |
| Screen text mismatch | The display-file screen text reads 'Event performance reporting selection screen' (likely copy text from a related module); the on-screen title is "Exam Receipt In Advance Listing". | US-001 |
| Pre-filled report date | The screen starts with today's date in Report Date As At and blank run-at date/time; the natural accept path is an immediate run. As-coded behaviour, reported as-is. | BR-007, BR-014; US-003, US-005 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SPM154JQ** (the batch report generator) so the
   end-to-end report behaviour -- content, layout, school scoping of an
   unselected-schools run, and the Excel e-mail delivery -- is known and
   documented.
2. **Add or confirm an entry access check.** Sibling listing modules gate
   entry with SGM580; this module's staged CLP does not. Decide whether the
   menu + object authority is the intended control and document it, or add
   the standard check.
3. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native IBM i date/time handling, and
   align the report-date cutoff message with the coded check (>= vs > 01/05/
   2016).
4. **Decide whether the e-mail-address check should block the run.** As
   coded it is advisory only (message shown, run still accepted); either make
   it blocking or document the warning behaviour deliberately. Also remove
   the unused message 04 or wire it to the option check.
5. **Clear the direct school field after a no-selection multi-select** so a
   stale school number cannot be silently re-submitted (see Known Gaps).
6. **Correct the display-file screen text** and remove the unused PRINT
   attribute declaration; the listings are produced by the batch program.
