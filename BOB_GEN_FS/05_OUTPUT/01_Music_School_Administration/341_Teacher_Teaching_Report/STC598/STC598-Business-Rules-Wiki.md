# Teacher Teaching Report
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki documents the business rules governing the **Teacher Teaching Report**
module (module S341, program STC598 / controller STC598CL). The module is a request screen: the
user selects the report month, optionally schedules a run date and time, and the actual report
printing is performed later by a background batch program (STC600JQ, job name TCH_TCHING).

All statements are traceable to the staged source files:

- `STC598CL.CLP` -- CL controller (61 lines)
- `STC598.RPG` -- request screen program (271 lines)
- `STC598FM.DSPF` -- display file, record format SCRN1 (77 lines)

Where the source cannot prove a behaviour, this document states "Unable to determine from
source code."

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

The Teacher Teaching Report is a listing report of teacher teaching activity for a selected
month (year/month, YYYYMM format). The interactive part of the module (STC598) does not read or
write any business data: it only validates the user's report request and captures the selection.
The heavy lifting is done by a separately submitted background job:

- The CL controller (STC598CL) asks a system options table, via the MENU16 utility, which job
  queue should run this report (system option value 9322).
- When the user accepts, the CL controller submits a batch job named **TCH_TCHING** that calls
  the batch print program **STC600JQ**, passing the selected year/month as its only parameter.
- If the user entered a run date and time, the job is scheduled for that date/time; otherwise it
  runs immediately.
- A user message confirming the job is posted via the MSGJOBQ utility.

The report month can only be the current month or a past month. Future months are rejected.

## 2. How to Access This Module

- Menu name: **Teacher Teaching Report** (S No 341 in the Music School Administration menu
  structure; menu item 8 of the teacher reporting group).
- The menu calls the controller program **STC598CL**.
- The controller has no user-authority gate of its own (no SGM580 call). Access is therefore
  controlled by the calling menu and by IBM i object authority on STC598CL. See
  Section 9 and Known Gaps.

## 3. User Stories

Full acceptance criteria are in `STC598-User-Stories.md`.

- US-001: Open the Teacher Teaching Report request screen
- US-002: Choose and validate the report month
- US-003: Schedule the report for a later date and time
- US-004: Submit the report for immediate execution
- US-005: Receive confirmation that the print job was submitted
- US-006: Cancel the request without printing

## 4. Business Rules

### BR-001: No user authority check inside the module

The controller program does not call any user-authority program (such as SGM580) before
launching the request screen, and the screen program performs no authority check of its own.
Who may request the report is controlled by the calling menu and by IBM i object authority on
the controller program.

Source: STC598CL.CLP lines 26-30 (direct CALL STC598, no SGM580/GETUSR call); STC598.RPG (no
auth calls anywhere in the program).

### BR-002: Default report month is the current month; default run date is today

When the screen opens, the report year/month field is pre-filled with the current year/month
(system date divided by 100) and the run date field is pre-filled with the current system date
(DD/MM/YYYY). The run time is blank (zero). The user may change any of these.

Source: STC598.RPG lines 31-46 (DAT508/DAT507/INIT set the current month, run date default) and
lines 237-259 (INIT subroutine computes WASYM from system date).

### BR-003: Report month must not be blank

The report year/month is mandatory. If the user clears the field (numeric zero), the message
"Report Printing Yr/Mth must not be blank !" is shown and the screen does not accept the entry.

Source: STC598.RPG lines 61-64 (YYMM IFEQ *ZERO -> ERR,1); ERR message 01 line 264.

### BR-004: Report month must be a valid year and month in YYYYMM format

The entered 4-digit year plus 2-digit month is converted to a first-of-month calendar date and
checked for calendar validity by the shared date-check program SGM525. An impossible month
(e.g. month 13) is rejected with "Year/Month must be in YYYYMM format."

Source: STC598.RPG lines 65-88 (build YYYYMM01, convert to DDMMYYYY via DAT507, CALL SGM525,
ERR,2 on invalid); ERR message 02 line 265.

### BR-005: Report month year must be within the allowed year range

The year implied by the report month must fall inside the system's allowed year range. The
shared year-range program DAT506 supplies the specific error text.

Source: STC598.RPG lines 89-98 (CALL DAT506 with the ERROR field passed for the message; on
error stay on screen).

### BR-006: The report month cannot be a future month

The report year/month must be less than or equal to the current year/month. Requesting a future
month is rejected with "Report Printing Yr/Mth not available for future month !".

Source: STC598.RPG lines 103-107 (YYMM IFGT CURYM -> ERR,8); ERR message 08 line 271.

### BR-007: Run date and time are optional; both zero means run immediately

If the user leaves both the run date and the run time at zero, the batch job is submitted
immediately without a schedule date.

Source: STC598.RPG lines 109-114 (skip validation); STC598CL.CLP line 45 (&XRUNDT = 0 ->
immediate SBMJOB without SCDDATE/SCDTIME).

### BR-008: A run time requires a run date

If the user enters a run time but leaves the run date blank, the entry is rejected with
"Invalid Run at Date entered."

Source: STC598.RPG lines 118-121 (WWRUND IFEQ 0 while WRUNTM nonzero -> ERR,3).

### BR-009: Run date must be a valid calendar date within the allowed year range

The entered run date (DD/MM/YYYY) is expanded to a full year, checked for calendar validity by
the shared date-check program IDATE, and checked for year range by DAT506. An invalid date is
rejected (the message shown reuses "Year/Month must be in YYYYMM format."); an out-of-range year
is rejected with the error text supplied by DAT506.

Source: STC598.RPG lines 124-153 (DAT505, IDATE -> ERR,2; DAT506 -> ERRMSG into the error line).

### BR-010: Run date cannot be before the current date

The run date must be today or later. A run date in an earlier century than the current century,
or an earlier date within the same century, is rejected. (When the century differs, the message
shown is the "Invalid Run at Date entered." text; for the same-century case the message is
"Run at Date cannot be before Current Date.")

Source: STC598.RPG lines 155-177 (DATCHG century/date split; SCHCEN IFLT XCENT -> ERR,3;
SCHCEN IFEQ XCENT AND SCHDAT LT XDATE -> ERR,4).

### BR-011: Run time must not be zero when a run date is given

When a run date is entered, the run time is mandatory. A zero time is rejected with "Run at
Time can only be 0 if the Run at Date is blank."

Source: STC598.RPG lines 181-185 (WRUNTM IFEQ 0 -> ERR,5).

### BR-012: Run time must be a valid 24-hour time

The run time is entered as HH:MM:SS and is rejected unless it is between 00:00:00 and 23:59:59,
the minutes are 59 or less, and the seconds are 59 or less.

Source: STC598.RPG lines 187-207 (range check, minutes check, seconds check, all -> ERR,6).

### BR-013: A same-day run must be in the future

If the run date is today, the run time must be later than the current system time. A same-day
run time at or before now is rejected with "Invalid Run at Time entered."

Source: STC598.RPG lines 209-216 (TIME QTIME; same date and WRUNTM LT QTIME -> ERR,6).

### BR-014: Accept passes the selected year/month to the batch program

On Cmd07 (Accept Printing), the screen program sets the report year/month (as a 6-digit
numeric value) and returns an accept code. The controller converts it to a character value and
passes it as the single parameter to the batch print program STC600JQ. No other selection is
passed: the batch program reports on all teachers for that month.

Source: STC598.RPG lines 221-225 (KG -> WASYM = YYMM, CANCOD = ACCEPT); STC598CL.CLP lines 43,
48, 55 (CHGVAR &ASYMC VALUE(&ASYM); CALL PGM(STC600JQ) PARM(&ASYMC)).

### BR-015: The report job queue comes from system option 9322

Before submitting, the controller looks up system option value 9322 through the MENU16 utility
to obtain the name of the job queue on which the report job runs.

Source: STC598CL.CLP lines 36-40 (CHGVAR &CTLQS VALUE(9322); CALL MENU16; &RUNQ = &CTLQAL).

### BR-016: Job name is TCH_TCHING; scheduled runs carry schedule date and time

The submitted job is always named TCH_TCHING. When a run date and time were entered, they are
passed to the submission as schedule date (SCDDATE) and schedule time (SCDTIME); otherwise the
job starts immediately.

Source: STC598CL.CLP lines 45-57 (both SBMJOB statements carry JOB(TCH_TCHING) JOBQ(&RUNQ); the
scheduled variant adds SCDDATE/SCDTIME).

### BR-017: The user is notified of the submission

After the job is submitted (scheduled or immediate), the controller calls the MSGJOBQ utility
with the job name so the user receives the standard job-submission message.

Source: STC598CL.CLP lines 51 and 57 (CALL MSGJOBQ 'Tch_Tching' / 'Tch_tching').

### BR-018: Cmd01 returns without submitting anything

The Return key sets a cancel code. The controller detects the cancel code and ends without
submitting any job, after removing any file overrides.

Source: STC598.RPG lines 54-57 (*INKA -> CANCOD = CANCEL); STC598CL.CLP lines 28-30 (CANCEL ->
GOTO END) and line 60 (DLTOVR FILE(*ALL)).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Teacher Teaching Report from menu] --> B[STC598CL launches STC598 request screen]
    B --> C[Screen pre-filled with current month and today's date]
    C --> D{User action}
    D -->|Cmd01 Return| E[Cancel - no job submitted]
    D -->|Cmd07 Accept Printing| F[Validate report month]
    F -->|Invalid month| G[Show error - stay on screen]
    G --> C
    F -->|Valid month| H{Run date or run time entered}
    H -->|Both zero| I[Submit batch job immediately]
    H -->|Date or time entered| J[Validate run date and run time]
    J -->|Invalid date or time| G
    J -->|Valid date and time| K[Submit scheduled batch job]
    I --> L[STC600JQ runs as job TCH_TCHING on system job queue]
    K --> L
    I --> M[MSGJOBQ posts submission message to user]
    K --> M
```

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | Report month | Not blank | Report Printing Yr/Mth must not be blank ! |
| V2 | Report month | Valid YYYYMM calendar month (SGM525) | Year/Month must be in YYYYMM format. |
| V3 | Report month | Year within allowed range (DAT506) | Text supplied by DAT506 |
| V4 | Report month | Not a future month (<= current) | Report Printing Yr/Mth not available for future month ! |
| V5 | Run date | Required if run time is entered | Invalid Run at Date entered. |
| V6 | Run date | Valid calendar date (IDATE) | Year/Month must be in YYYYMM format. |
| V7 | Run date | Year within allowed range (DAT506) | Text supplied by DAT506 |
| V8 | Run date | Not before current date | Invalid Run at Date entered. / Run at Date cannot be before Current Date. |
| V9 | Run time | Not zero when run date is given | Run at Time can only be 0 if the Run at Date is blank. |
| V10 | Run time | Between 00:00:00 and 23:59:59, min and sec <= 59 | Invalid Run at Time entered. |
| V11 | Run time | If run date is today, time must be later than now | Invalid Run at Time entered. |

Error messages appear on row 21 of the screen; the offending field is highlighted and the user
must correct and re-submit (any key other than Accept re-runs validation).

## 7. Data Entities

### System Control (MENUCTL)

Read-only lookup of screen header information. The screen displays the centered header text
and the screen name from this file. The module makes no changes to it.

(No other data entity is read or written by the interactive part of this module; the report
selection is carried as program parameters, not in any file.)

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| STC600JQ | Batch print program for the Teacher Teaching Report (job TCH_TCHING). Called by the controller after accept. | Not found (no staged source; see Known Gaps) |
| MENU16 | Look up a system option value by number (here option 9322) and return the configured job queue name | Available (CTLSRC) |
| MSGJOBQ | Post the standard job-submission message to the user's message queue | Available (CTLSRC) |
| SGM525 | Validate a DD/MM/YYYY date for calendar validity | Available |
| DAT505 | Convert a 2-digit-year date to full 4-digit-year date | Available (CTLSRC) |
| DAT506 | Validate that a date's year is within the allowed system year range | Available |
| DAT507 | Convert a date between display formats (DDMMYYYY and YYYYMMDD) | Available (CTLSRC) |
| DAT508 | Return the current system date as DDMMYYYY | Available |
| IDATE | Validate a date entered in system format | Available |
| DATCHG | Convert between date formats, returning date plus century | Available (CTLSRC) |
| DATGET | Return the current system date (6-digit) | Available (CTLSRC) |
| DATE10 | Return the current system date with century (8-digit) | Available (CTLSRC) |

### Database Files Used

| File | Role | Availability |
|---|---|---|
| MENUCTL | Screen header (centered title text, screen name) -- read only | Available (CTLSRC) |

## 9. Security and Authorization

- The controller STC598CL performs **no user-authority check**. It calls the request screen
  directly, without SGM580 (school user authority level) or any group check.
- Consequently, any IBM i user who can run the menu item (and who has *USE authority on
  STC598CL/STC598) can request the report and submit the batch job.
- The batch job TCH_TCHING runs under the submitting user's job description; the report data it
  sees is bounded by whatever the batch program (STC600JQ) enforces -- Unable to determine from
  source code, because STC600JQ is not staged.
- There are no data overrides set by this module (the final DLTOVR FILE(*ALL) at line 60 is
  defensive cleanup only; no OVRDBF is ever issued by STC598CL).

## 10. Error Messages

All messages are shown on row 21 of the request screen.

| # | Message | Triggered when |
|---|---|---|
| 01 | Report Printing Yr/Mth must not be blank ! | Report month cleared |
| 02 | Year/Month must be in YYYYMM format. | Report month not a valid calendar month; also reused for an invalid run date (see Known Gaps) |
| 03 | Invalid Run at Date entered. | Run time given without run date; also reused when the run date is in an earlier century than today |
| 04 | Run at Date cannot be before Current Date. | Run date earlier than today within the same century |
| 05 | Run at Time can only be 0 if the Run at Date is blank. | Run date given but run time zero |
| 06 | Invalid Run at Time entered. | Run time out of 00:00:00-23:59:59, minutes or seconds over 59, or same-day time not in the future |
| 07 | Month as at must be <= system month. | Defined but never used (see Known Gaps) |
| 08 | Report Printing Yr/Mth not available for future month ! | Report month later than current month |

Additionally, the shared year-range program DAT506 supplies its own message text (V3, V7) when
the year is out of range.

## 11. Known Gaps and Business Risks

1. **No user-authority gate.** Unlike most SCH-family modules, this CL controller has no SGM580
   (or equivalent) call. Anyone able to reach the menu item can submit the batch report. If the
   business intent was to restrict this to certain school users, the restriction is currently
   not enforced at program level.
2. **Batch program source not staged.** STC600JQ (the actual report program) is not present in
   the staged sources, so the report's contents, layout, data scope, and any data-level
   authorisation inside it are "Unable to determine from source code."
3. **Error message reuse.** Message 02 ("Year/Month must be in YYYYMM format.") is reused for an
   invalid *run date* (STC598.RPG line 138), and message 03 ("Invalid Run at Date entered.") is
   reused when the run date is in an earlier century (line 168). Users may see a misleading
   message.
4. **Unused message and spare slots.** The error array is declared for 14 messages but only 8
   are defined (01-08), and message 07 ("Month as at must be <= system month.") is never
   referenced by any validation.
5. **Stale display-file description.** The record format description in STC598FM.DSPF reads
   "Event performance reporting selection screen", which does not match this module; it appears
   to be leftover text from a copied template.
6. **Inconsistent job-message casing.** The scheduled-run path posts the job message as
   'Tch_Tching' while the immediate-run path posts 'Tch_tching' (lowercase "t")
   (STC598CL.CLP lines 51 and 57). If MSGJOBQ matches job names case-sensitively, the
   immediate-run notification may not find the job.
7. **Commented-out interactive branch.** STC598CL.CLP line 32 contains a commented-out
   `GOTO INTERACT`, indicating an interactive (non-batch) print path existed or was planned and
   was removed.

## 12. Considerations for Modernisation

- Introduce the standard school-user authority check (SGM580 or a single centralised
  authorisation service) in the controller so access can be managed by role rather than by
  menu placement and object authority.
- Centralise the job-queue selection: hard-coded option number 9322 and per-CL COPY-pasted
  SBMJOB blocks should be replaced by a single report-submission service that takes a report
  code, the job queue, the schedule, and the parameters.
- Replace the numeric date formats (YYYYMM, DDMMYYYY, HHMMSS) with native date/time types; the
  present design needs eight different date utility programs for what is two calendar fields.
- Fix the error-message reuse (V2/V8) and remove the unused message 07 so validation feedback
  is accurate.
- Standardise the job-name string passed to MSGJOBQ between the two submission paths.
- Document or recover the STC600JQ batch source so the end-to-end report behaviour is
  auditable.
