# Month-End Exam Receipt Listing

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Month-End Exam Receipt Listing module
(menu S651: controller program SPM798CL, interactive program SPM798, batch
listing job SPM799JQ) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module lets an authorized user request, for a chosen year and month, a
printed summary listing and/or detail listing of school examination fee
receipts, running immediately as a batch job or scheduled for a later date
and time. The screen only collects and validates the selection; the actual
listing is produced by the batch job.

Source basis: staged members SPM798CL.CLP (83 lines), SPM798.RPG (295 lines),
SPM798FM.DSPF (78 lines) in
01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing. No live system access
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

The Month-End Exam Receipt Listing menu supports the month-end close process
for examination fees. The user chooses the year and month to report on, marks
one or both report formats (a summary grouped by school and exam grade, and/or
a detail listing by school, payer and exam grade), optionally gives a run-at
date and time, and accepts. The controller then submits a batch listing job to
the configured print job queue and announces the submission.

| Program | Type | Purpose |
|---|---|---|
| SPM798CL | CL controller | Access check (SGM580); run the selection screen; resolve the print job queue from system option 8228; submit or schedule the batch listing job SPM799JQ; announce the submission (MSGJOBQ) |
| SPM798 | Interactive RPG | One selection screen: collect and validate the year/month, the report format options, and the optional run-at date/time; return the accept or cancel outcome |
| SPM798FM | Display file | The selection screen (green-screen title: 'Examination Receipt Listing Printing'); also declares a print portion that no staged output specification uses |
| SPM799JQ | Batch listing program (job) | Produces the actual listing(s) as spooled output. Source not staged: content, layout and data scope are Unable to determine from source code |

The module performs no updates to any master or working file: it is a pure
request-and-submit module.

## 2. How to Access This Module

This module is offered as menu option "Month-End Exam Receipt Listing" (S No
651) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SPM798'); a user who fails the check never sees the screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 651) | (option number not confirmed from source) | SPM798CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SPM798-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Month-End Exam Receipt Listing Selection Screen | P0 | BR-001, BR-008 |
| US-002 | Choose the Year and Month for the Listing | P0 | BR-002, BR-003, BR-004 |
| US-003 | Choose Which Report Formats to Print | P0 | BR-005, BR-006, BR-007 |
| US-004 | Optionally Schedule the Run for a Later Date and Time | P1 | BR-009 to BR-014 |
| US-005 | Accept the Selection or Cancel the Run | P0 | BR-015, BR-017 |
| US-006 | Have the Report Job Submitted and Announced Automatically | P0 | BR-015, BR-016, BR-018 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SPM798'. If the check does not return OK, the controller ends
immediately: no screen, no job, and no message raised by the controller itself
(the failure presentation is the shared check program's own).

Source: SPM798CL.CLP -- RTVUSRPRF followed by CALL SGM580 with PARM('SCH'
&ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1,
&PRGNM = 'SPM798'; IF &CANCOD *NE 'OK' THEN GOTO END.

### BR-002: A year and month must be entered for the listing

The Year/Month field is mandatory. If it is left blank (zero), the screen
shows "Printing Year / Month must not be blank !" and the field is locked
until a value is entered.

Source: SPM798.RPG -- zero test on the Year/Month field, message 01 loaded to
the error line, field lock indicator 21.

### BR-003: The year/month must form a real calendar month

The entered six-digit value is read as year-month. It is combined with day 1
to form a full date, and that date must be a valid calendar date; an
impossible month (for example month 13) is rejected with "Year/Month must be
in YYYYMM format." and the field is locked.

Source: SPM798.RPG -- Year/Month combined with day 01 into an 8-digit date,
converted to day-month-year form, validity checked by SGM525, message 06,
field lock indicator 21.

### BR-004: The year/month must fall within the allowed year range

The derived first-of-month date is also checked by the shared year-range
utility (DAT506). Outside the allowed range, the utility's own message text
is shown on the error line and the field is locked.

Source: SPM798.RPG -- DAT506 called on the derived month date; on failure the
utility-supplied message is loaded to the error line and field lock indicator
21 is set.

### BR-005: At least one report format must be selected

The screen offers two formats: "Summary By School,Exam Grade" and "Detail By
School,Payer,Exam Grade". If neither is selected, "Please select at least one
option !" is shown and both option fields are locked until one is chosen.

Source: SPM798.RPG -- both option fields blank test, message 07, field locks
24 and 25.

### BR-006: Options can only be marked with X

An option field containing anything other than blank or 'X' is rejected with
"Please select by 'X' only !" and that option field is locked until
corrected.

Source: SPM798.RPG -- per-option test (not blank and not 'X'), message 08,
lock 24 for the summary option, 25 for the detail option.

### BR-007: Both report formats may be requested at once

The source imposes no restriction on marking both options. Both flags are
passed to the controller and on to the batch job, so both listings are
requested.

Source: SPM798.RPG -- no mutual-exclusion test exists; both option parameters
are returned to the controller unchanged.

### BR-008: The schedule date is pre-filled with today

When the screen is first displayed, the Run at Date field is pre-filled with
the current system date and the Run at Time field with 0. A user who simply
presses Accept Print without editing is therefore told a time is required
(see BR-013); to run immediately the user must clear the pre-filled date.

Source: SPM798.RPG -- at program start the screen Run at Date field is set
from the system date and the Run at Time field is zeroed.

### BR-009: No schedule requested means immediate run

If both the Run at Date and the Run at Time are blank (zero), all schedule
validation is skipped and the job is submitted for immediate processing.

Source: SPM798.RPG -- both-zero test jumps straight past the schedule checks;
SPM798CL.CLP -- the immediate (unscheduled) SBMJOB branch.

### BR-010: A run-at time without a run-at date is invalid

If the Run at Time is entered but the Run at Date is blank, "Invalid Run at
Date entered." is shown and the date field is locked.

Source: SPM798.RPG -- Run at Date zero test (reached only when the time is
non-zero), message 02, field lock indicator 22.

### BR-011: The run-at date must be a valid calendar date within the allowed year range

The Run at Date must be a valid date in day/month/year form, checked by the
shared date utility IDATE; on failure "Invalid Run at Date entered." is
shown. The date must also fall within the allowed year range (DAT506); on
failure the utility's own message text is shown. In both cases the date field
is locked.

Source: SPM798.RPG -- 8-digit screen date converted to 6-digit form (DAT505),
calendar validity checked by IDATE (message 02), year range checked by DAT506
(utility message).

### BR-012: The run-at date cannot be before today

A Run at Date earlier than the current system date is rejected with "Run at
Date cannot be before Current Date." The comparison is made century first,
then date; today and later dates are accepted.

Source: SPM798.RPG -- schedule-date century/date compared against the system
century/date, message 03, field lock indicator 22.

### BR-013: A run-at date requires a run-at time

If the Run at Date is present but the Run at Time is 0, "Run at Time can only
be 0 if the Run at Date is blank." is shown and the time field is locked.
This is why accepting the screen with its pre-filled today's date and no time
fails (see BR-008).

Source: SPM798.RPG -- Run at Time zero test, message 04, field lock
indicator 23.

### BR-014: The run-at time must be a valid time, and in the future when the date is today

The Run at Time must be a number between 0 and 23:59:59, with the minute
component (the value divided by 100) and the second component (the remainder)
each 59 or less; otherwise "Invalid Run at Time entered." is shown. If the
Run at Date is today, the Run at Time must also be after the current system
time, otherwise the same message is shown. In all cases the time field is
locked.

Source: SPM798.RPG -- range test 0 to 235959, minutes test (divide by 100),
seconds test (remainder), and same-day comparison against the system time,
all raising message 05 with field lock indicator 23.

### BR-015: Accept hands the selections to the batch listing job

On accept (Cmd 07) with all validations passing, the controller looks up the
configured print job queue name from system option 8228 (via the shared
option-lookup program MENU16) and submits the batch listing program SPM799JQ
as job SPM799JQ on that queue, passing the internal user number, the
year/month, and the two report format flags.

Source: SPM798CL.CLP -- CHGVAR &CTLQS = 8228, CALL MENU16, job queue taken
from the option value; SBMJOB CMD(CALL PGM(SPM799JQ) PARM(&INNBRC &YYMMC
&OPT1 &OPT2)) JOB(SPM799JQ) JOBQ(&JOBQ).

### BR-016: A valid schedule makes the job start later

If both the Run at Date and the Run at Time are present (non-zero), the job
is submitted with that schedule (start date and start time); otherwise it is
released to the job queue for immediate processing.

Source: SPM798CL.CLP -- IF &XRUNDT *NE 0 *AND &XRUNTM *NE 0 THEN SBMJOB ...
SCDDATE(&XSCHDT) SCDTIME(&XSCHTM), ELSE the same SBMJOB without schedule
attributes.

### BR-017: Return cancels without submitting anything

Cmd 01 (Return) at any time ends the module. The interactive program returns
the cancel outcome to the controller, which ends the program immediately; no
job is submitted. The module holds no temporary data that needs cleaning up
(no working files are used by this module).

Source: SPM798.RPG -- Cmd 01 handler sets the command key to KA and returns;
SPM798CL.CLP -- IF &KEY1 *EQ 'KA' THEN GOTO END.

### BR-018: The submission is announced to the user

After submission (immediate or scheduled), the controller calls the shared
job-queue message program (MSGJOBQ) with the job reference 'SPM799JQ', so the
user sees a confirmation that the job was queued.

Source: SPM798CL.CLP -- CALL MSGJOBQ PARM('SPM799JQ') after the SBMJOB
branch, before ENDPGM.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Month-End Exam Receipt Listing" from the menu; the
   controller SPM798CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SPM798'). If the check does not return OK, the run ends silently.
3. The selection screen is shown: Year/Month, the two report options, and
   Run at Date pre-filled with today's date and Run at Time at 0.
4. The user enters the year/month, marks the option(s), and either clears the
   pre-filled Run at Date (for an immediate run) or gives a valid Run at Date
   and Run at Time (for a scheduled run).
5. On Cmd 07 (Accept Print) the screen validates everything; on any failure
   the message is shown, the affected field is locked, and the screen is
   re-displayed.
6. On a fully passing accept, the screen returns the accept outcome to the
   controller.
7. The controller reads system option 8228 for the print job queue name,
   submits job SPM799JQ (immediately, or scheduled at the given date and
   time), and displays the job-queued confirmation.
8. The batch job SPM799JQ later produces the listing(s) as spooled output
   (content and layout: Unable to determine from source code -- SPM799JQ not
   staged).

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Month-End Exam Receipt Listing"] --> B["Controller SPM798CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SPM798"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["Selection screen: Year/Month, report options, Run at Date pre-filled with today, Run at Time 0"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: no job submitted"]
    G -- "no" --> I{"Cmd 07 Accept Print pressed"}
    I -- "no" --> J["Screen re-displayed"]
    J --> F
    I -- "yes" --> K{"All validations pass"}
    K -- "no" --> L["Error message shown, affected field locked"]
    L --> J
    K -- "yes" --> M["Accept outcome returned to controller"]
    M --> N["Print job queue read from system option 8228"]
    N --> O{"Run at Date and Run at Time both present"}
    O -- "yes" --> P["Submit batch job SPM799JQ scheduled at run at date and time"]
    O -- "no" --> Q["Submit batch job SPM799JQ immediately"]
    P --> R["Job-queued confirmation shown (MSGJOBQ)"]
    Q --> R
    R --> S["End; batch job produces the listing(s)"]
```

## 6. Validation Rules

All validations run in the interactive program; any failure loads the message
onto the screen error line, locks the affected field(s), and re-displays the
screen. Accept is processed only after a pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Year/Month must be entered | Year/Month | "Printing Year / Month must not be blank !"; Year/Month locked |
| V2 | Year/month must form a real calendar month | Year/Month (with day 1) | "Year/Month must be in YYYYMM format."; Year/Month locked |
| V3 | Year/month within allowed year range | derived first-of-month date | message supplied by the shared year-range program; Year/Month locked |
| V4 | At least one report option selected | Summary/Detail options | "Please select at least one option !"; both option fields locked |
| V5 | Options marked with X only | each option field | "Please select by 'X' only !"; offending option field locked |
| V6 | No run-at time without run-at date | Run at Date blank, Run at Time entered | "Invalid Run at Date entered."; Run at Date locked |
| V7 | Run at Date is a valid calendar date | Run at Date | "Invalid Run at Date entered."; Run at Date locked |
| V8 | Run at Date within allowed year range | Run at Date | message supplied by the shared year-range program; Run at Date locked |
| V9 | Run at Date not before today | Run at Date vs current date | "Run at Date cannot be before Current Date."; Run at Date locked |
| V10 | Run at Time required when Run at Date present | Run at Time 0, Run at Date entered | "Run at Time can only be 0 if the Run at Date is blank."; Run at Time locked |
| V11 | Run at Time a valid hh:mm:ss value | Run at Time | "Invalid Run at Time entered."; Run at Time locked |
| V12 | Same-day run-at time must be after now | Run at Date = today, Run at Time <= system time | "Invalid Run at Time entered."; Run at Time locked |

Note: the schedule checks (V6 to V12) are skipped entirely when both the Run
at Date and the Run at Time are zero (immediate run).

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| User (resolved by SGM580; no file in this module) | The signed-in user, resolved at entry into an internal user number, a user level, and a school number | gate at entry; the internal user number is passed to the batch job |
| Menu control (MENUCTL) | Control data read once at start; the two control lines displayed on the screen | its broader contribution is Unable to determine from source code |
| System option (OPTIONS, read via MENU16) | Option 8228 names the print job queue for the listing job | read-only lookup |
| Report job request (no physical file -- parameter set) | Year/month, summary flag, detail flag, schedule date/time, job queue | passed to SPM799JQ on accept; nothing is written to disk by this module |
| Exam receipt records (physical file Unable to determine from source code) | The examination fee receipt records that the batch job lists for the requested year/month | read only, by the batch job SPM799JQ (source not staged) |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SPM798CL | Access check (user group 'SCH', minimum level 1, program 'SPM798') | Available (staged, _SUBPROGRAMS) |
| SPM798 | SPM798CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | SPM798CL | System option 8228 lookup (print job queue name) | Available (staged, SST930 module folder) |
| SPM799JQ | SPM798CL (SBMJOB) | Batch exam receipt listing job | Not found |
| MSGJOBQ | SPM798CL | Job-queued confirmation message | Available (CTLSRC) |
| DATGET | SPM798 | Retrieve the system date | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATCHG | SPM798 (twice) | Date format conversion (system form to year-month-day) | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATE10 | SPM798 | System date with century for the screen header | Available (CTLSRC; staged with real content) |
| DAT507 | SPM798 (twice) | Date format conversion | Available (CTLSRC; staged with real content) |
| SGM525 | SPM798 | Calendar date validity check | Available (staged, _SUBPROGRAMS) |
| DAT506 | SPM798 (twice) | Date year-range validation (supplies its own message) | Available (staged with real content) |
| DAT505 | SPM798 | 8-digit date to 6-digit date conversion | Available (staged with real content) |
| IDATE | SPM798 | Calendar date validity check | Available (staged with real content) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM798FM | SPM798 | The selection screen (also declares a print portion that no staged output specification references) | Available (SCSRC) -- staged with this module |
| MENUCTL | SPM798 | Control record read once at start; the two same-named control lines fill the screen control lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SPM798' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Accept the run | No additional in-program check in the staged source | The internal user number is received by the screen program but not used there; any per-school restriction of the listing is presumably enforced in the batch job, which is not staged: Unable to determine from source code |

Risk note: the listing covers examination fee receipt (financial) data for
all schools. No school-level authorization filter exists in the staged source
of this module; whether the batch listing is restricted to the schools the
user is authorized for is Unable to determine from source code (SPM799JQ not
staged). Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). All eight entries are used by active code:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Printing Year / Month must not be blank ! | Year/Month left blank on accept |
| 02 | Invalid Run at Date entered. | Run at Time entered with Run at Date blank, or Run at Date not a valid calendar date |
| 03 | Run at Date cannot be before Current Date. | Run at Date earlier than today |
| 04 | Run at Time can only be 0 if the Run at Date is blank. | Run at Date present (including the pre-filled today) but Run at Time 0 |
| 05 | Invalid Run at Time entered. | Run at Time out of range, minute or second component greater than 59, or (for a same-day date) not after the current system time |
| 06 | Year/Month must be in YYYYMM format. | The year/month does not form a real calendar month |
| 07 | Please select at least one option ! | Neither report option selected |
| 08 | Please select by 'X' only ! | An option field contains something other than blank or X |

In addition, the shared year-range utility (DAT506) supplies its own message
text for year-range failures; that text is displayed verbatim on the screen
when it flags a date.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch listing program not staged | SPM799JQ is not in staging: the report content, layout, school scope of the listing, and whether the listing is restricted to the user's authorized schools cannot be documented. | BR-015, BR-016; US-006 |
| No in-program school authorization | The internal user number is passed to the screen program but is never used there; unlike some sibling listing modules there is no per-school authority filter in this module's staged source. | BR-001; US-006 |
| Date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable from staged source. | BR-008, BR-011, BR-012 |
| Cmd 02 defined but unhandled | The display file defines command function 02, but the staged program contains no handler for it; its effect is Unable to determine from source code. | US-005 |
| Control record read at start | The menu control record is read once at start (its two same-named control lines fill the screen control lines); any other contribution is Unable to determine from source code. | US-001 |
| Display file declares a print portion | The display file declaration includes a print portion, but no output specification in the staged selection program references it; the actual listing is produced by the batch program. | US-001 |
| Pre-filled schedule date | The screen starts with today's date in Run at Date and 0 in Run at Time; accepting without editing is rejected (a time is required when a date is present). To run immediately the user must clear the date. As-coded behaviour, reported as-is. | BR-008, BR-013; US-004, US-005 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SPM799JQ** (the batch report generator) so the
   end-to-end report behaviour, including school scoping, is known and
   documented.
2. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native IBM i date/time handling.
3. **Decide the fate of Cmd 02**: wire it to a real function or remove the
   command-function definition from the display file.
4. **Remove or explain** the unused display-file print portion and the menu
   control record read if they are no longer needed.
5. **Clarify the authorization model**: the internal user number is available
   at entry but unused in the screen program; decide and document whether the
   listing should be restricted to the schools the user is authorized for.
6. **Reconsider the pre-filled schedule date**: either treat a cleared date as
   the natural "run now" default without an error, or pre-fill a valid future
   time so the screen is acceptable as-shown.
