# STC598 -- Teacher Teaching Report
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 of this document |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 of this document |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 of this document |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.2 of this document |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

The **Teacher Teaching Report** (S341) is a report-request module. The user selects the report
month (YYYYMM), optionally a scheduled run date and time, and presses Accept. The controller
program then submits a background batch job (TCH_TCHING) that calls the batch print program
STC600JQ with the selected month as its only parameter.

The interactive part of the module (STC598) performs no business-data reads or writes. Its
entire responsibility is input validation: the report month must be a real, non-future month
within the allowed year range; the optional run date and time must be a valid future date-time.
Job routing is data-driven: the destination job queue is taken from system option 9322 via the
MENU16 utility.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| STC598CL.CLP | 61 | CL controller: launches the screen, resolves job queue, submits the batch job, posts the user message |
| STC598.RPG | 271 | Request screen: defaults, validation, accept/cancel |
| STC598FM.DSPF | 77 | Display file, single record format SCRN1 |

Staged paths: `01_SOURCE_FILE\STC598_Teacher_Teaching_Report\`.

### 1.2 Scope

In scope: the request screen and its controller, including validation rules, batch job
submission, and error handling.

Out of scope: the batch print program STC600JQ (source not staged -- see Section 15 and
Technical Observations). Report layout and report data selection inside the batch job are
"Unable to determine from source code."

## 2. Program Overview

### 2.1 STC598CL -- CL Controller (61 lines)

- Declares cancel code, run date/time (numeric and character variants), the report month
  (numeric and character variants), and the MENU16 option-lookup variables.
- Calls the RPG request screen STC598 passing month, run date, run time, and returning the
  cancel code.
- If the cancel code is 'CANCEL  ', jumps to END.
- Looks up system option 9322 via MENU16 to obtain the job queue name.
- Converts the month to a character value.
- If run date is zero: submits the job immediately; otherwise submits with SCDDATE/SCDTIME.
- Calls MSGJOBQ to post the job-submission message.
- END: removes all file overrides (defensive) and ends.
- No user-authority program is called (no SGM580, no GETUSR).
- Contains one commented-out statement: `GOTO INTERACT` (line 32).

### 2.2 STC598 -- Request Screen RPG (271 lines)

File specifications:

| File | Type | Notes |
|---|---|---|
| STC598FM | CF WORKSTN | Workstation display file, record format SCRN1 |
| MENUCTL | IF K DISK, UC | System control read; opens/chain/closes at start |

- ERR message array: 14 slots x 60 chars declared; messages 01-08 defined.
- I-specs: user ID (system description space, position 254-263), temporary date fields
  (1-80, 1-60, 7-80 overlays for YYYYMM01 date building).
- Entry parameters: report year/month (6 0), run date (6 0), run time (6 0), cancel code (8A).
- Mainline: load system control header, compute current month and current date/century,
  execute INIT, pre-fill defaults, then loop on EXFMT with full re-validation on every key
  entry.
- Command routing: Cmd01 = cancel; any non-Accept key = re-validate; Cmd07 (Accept) = set the
  returned month and cancel code to ACCEPT and exit.
- Subroutines: INIT (1).

### 2.3 STC598FM -- Display File (77 lines)

Single record format SCRN1, 24x80. Layout (rows/cols from DDS):

- Row 1: program ID 'STC598' (col 3), centered header text from system control (col 20),
  "Date:" with system date (col 71); row 2: "Time:" with system time (col 71).
- Row 2 (left, cols 20): title "Teacher Teaching Count Printing Re-quest".
- Row 7: "Report Printing Yr/Mth:" label (col 9); field, 6-digit numeric YYYYMM (col 33);
  format hint "( YYYYMM )" (col 41).
- Row 10: "Schedule Date/Time:" label.
- Row 12: "Run at Date...........:" label; field, 8-digit numeric DD/MM/YYYY (col 33);
  format hint (col 44).
- Row 14: "Run at Time...........:" label; field, 6-digit numeric HH:MM:SS (col 33);
  format hint (col 44).
- Row 21: error message line, 60 characters (col 10), bright blue.
- Row 22: screen name from system control (col 2).
- Row 23: "Cmd 01 = Return" (col 2), "Cmd 07 = Accept Printing" (col 56).
- Command keys: CF01, CF02, CF04, CF07. Record format description text: "Event performance
  reporting selection screen" (stale template text -- see Technical Observations).

## 3. Functional Specification

### 3.1 STC598CL -- Controller Processing

1. Call STC598 with the (initially zero) month, run date, run time, and blank cancel code.
2. If cancel code = 'CANCEL  ': go to END.
3. Resolve the job queue: set option number to 9322, call MENU16, take the returned value as
   the job queue name.
4. Convert the month to a 6-character value for the batch call.
5. Submission branch:
   - Run date = 0: SBMJOB CALL PGM(STC600JQ) PARM(month) JOB(TCH_TCHING) JOBQ(queue) --
     immediate start.
   - Run date <> 0: convert run date/time to character, SBMJOB with the same call plus
     SCDDATE and SCDTIME -- scheduled start.
6. Call MSGJOBQ with the job name to post the submission message.
7. END: DLTOVR FILE(*ALL), ENDPGM.

### 3.2 STC598 -- Start-up and Defaults

1. Open MENUCTL, chain the control record (supplies centered header and screen name), close.
2. Call DAT508 to get the system date DDMMYYYY; convert DMY to YMD with DAT507; derive the
   current year/month (YYYYMMDD / 100) as CURYM.
3. Execute INIT (Section 3.5) to obtain century + full system date (YYYYMMDD) and set the
   default report month = current year/month.
4. Set the default run date = system date DDMMYYYY (run time stays zero).
5. Enter the EXFMT loop.

### 3.3 STC598 -- SCRN1 Command Key Routing

On every key entry the program clears the error line, resets the error indicators, and
re-runs the complete validation sequence:

- Cmd01 (Return): set cancel code 'CANCEL  ', end program.
- Validation sequence (Section 3.4): any failure shows the error and returns to the screen.
- Any other key (NKG): silently return to the screen (re-enter validation).
- Cmd07 (Accept): after passing all validation, copy the entered month into the return
  parameter, set cancel code 'ACCEPT  ', end program.

### 3.4 STC598 -- Validation Sequence

Report month:
1. Zero -> error 01.
2. Otherwise build the first-of-month date (YYYYMM01), convert to DDMMYYYY with DAT507,
   validate with SGM525 -> error 02 if not a real month.
3. Validate year range with DAT506 -> DAT506-supplied message if out of range.
4. Greater than current month -> error 08.

Run date (skipped entirely when both run date and run time are zero):
5. Run date zero while run time nonzero -> error 03.
6. Expand 2-digit century handling with DAT505, validate calendar date with IDATE ->
   error 02 (reused text).
7. Validate year range with DAT506 -> DAT506-supplied message.
8. Convert to century + YYYYMMDD with DATCHG; earlier century than now -> error 03
   (reused text); same century but earlier date than now -> error 04.

Run time (only when a run date is present):
9. Zero -> error 05.
10. Less than 0 or greater than 235959 -> error 06; minutes over 59 -> error 06; seconds
    over 59 -> error 06.
11. If the run date equals today, the time must be later than the current system time
    (obtained with the TIME operation); otherwise -> error 06.

### 3.5 STC598 Subroutine: INIT

1. Call DATGET to obtain the 6-digit system date.
2. Call DATCHG to split it into full date YYYYMMDD (XDATE) and century (XCENT).
3. Call DATE10 to obtain the 8-digit system date with century.
4. Convert to YYYYMMDD with DAT507 and set the default report month = YYYYMMDD / 100.

Called once at start-up (before the EXFMT loop). XCENT/XDATE from this subroutine are
reused by the run-date "not before today" comparison in the mainline.

## 4. Logical Application Structure

```
STC598CL (CL controller)
|-- CALL STC598 ................ request screen (RPG)
|     |-- MENUCTL .............. screen header (read)
|     |-- DAT508, DAT507, DAT506, DAT505, IDATE, DATCHG, DATGET, DATE10, SGM525
|     |                          shared date validation/conversion utilities
|     `-- STC598FM ............. display file SCRN1
|-- CALL MENU16 ................ job queue lookup (option 9322)
|-- SBMJOB TCH_TCHING .......... batch job
|     `-- STC600JQ ............. batch print program (source not staged)
`-- CALL MSGJOBQ ............... post job-submission message
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu invokes STC598CL. The controller immediately calls the request screen, which loads
the standard header, computes the current month and today's date, and opens the screen
pre-filled with the current month and today's date. The user may change the month and/or
enter a run date and time. Every key press re-runs the full validation: the month must be a
real, non-future month within the allowed year range; if any schedule is requested, the date
must be a valid calendar date not before today, and the time must be a valid 24-hour time
that, for a same-day schedule, is still in the future. Errors are shown on row 21 with the
offending field highlighted, and the user stays on the screen.

On Cmd07 (Accept), the screen returns the validated month and an ACCEPT code. The controller
resolves the job queue from system option 9322, converts the month to character form, and
submits job TCH_TCHING (immediately, or at the scheduled date/time) calling STC600JQ. A
submission message is posted via MSGJOBQ, and the controller ends.

On Cmd01 (Return), the screen returns a CANCEL code; the controller ends without submitting
anything.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

### 6.1 Report Month Validation

| Condition | Outcome |
|---|---|
| Month = 0 | Error 01, stay on screen |
| Month does not form a real calendar month (SGM525) | Error 02, stay on screen |
| Month year outside allowed range (DAT506) | DAT506 message, stay on screen |
| Month > current year/month | Error 08, stay on screen |
| Otherwise | Continue to schedule validation |

### 6.2 Run Date Validation (only when date or time nonzero)

| Condition | Outcome |
|---|---|
| Date = 0 and time <> 0 | Error 03 |
| Date not a valid calendar date (IDATE) | Error 02 (reused) |
| Year out of range (DAT506) | DAT506 message |
| Date in earlier century than now | Error 03 (reused) |
| Same century, date before today | Error 04 |
| Otherwise | Continue to time validation |

### 6.3 Run Time Validation (only when run date present)

| Condition | Outcome |
|---|---|
| Time = 0 | Error 05 |
| Time < 0 or > 235959 | Error 06 |
| Minutes > 59 | Error 06 |
| Seconds > 59 | Error 06 |
| Run date is today and time <= current time | Error 06 |
| Otherwise | Valid |

### 6.4 Controller Submission Branch

| Condition | Outcome |
|---|---|
| Cancel code = CANCEL | End, no job |
| Run date = 0 | SBMJOB immediate, JOB(TCH_TCHING), JOBQ from option 9322 |
| Run date <> 0 | SBMJOB with SCDDATE/SCDTIME, JOB(TCH_TCHING), JOBQ from option 9322 |

## 7. State Transitions

The screen has three display states driven by the error indicators:

| State | Condition | Screen effect |
|---|---|---|
| Normal | No error pending | Month/run date/run time fields editable, no highlight |
| Month error | Error from month validation | Error line shown, month field highlighted read-in |
| Schedule error | Error from run date/time validation | Error line shown, run date and run time fields highlighted read-in |

Transitions: Normal -> Month error / Schedule error on any failed validation; error states ->
Normal on a fully successful validation or on Cancel; any state -> program exit on Cmd07 after
clean validation or Cmd01. There is no record-level state: nothing is written.

## 8. Business Rules

Full list (from the Business Rules Wiki).

### BR-001: No user authority check inside the module
The controller program does not call any user-authority program (such as SGM580) before
launching the request screen, and the screen program performs no authority check of its own.
Who may request the report is controlled by the calling menu and by IBM i object authority on
the controller program.
Source: STC598CL.CLP lines 26-30; STC598.RPG (no auth calls).

### BR-002: Default report month is the current month; default run date is today
When the screen opens, the report year/month field is pre-filled with the current year/month
(system date divided by 100) and the run date field with the current system date; run time is
blank.
Source: STC598.RPG lines 31-46, 237-259.

### BR-003: Report month must not be blank
A cleared (zero) month is rejected with "Report Printing Yr/Mth must not be blank !".
Source: STC598.RPG lines 61-64.

### BR-004: Report month must be a valid year and month in YYYYMM format
The month is converted to a first-of-month date and checked by SGM525; failure shows
"Year/Month must be in YYYYMM format."
Source: STC598.RPG lines 65-88.

### BR-005: Report month year must be within the allowed year range
DAT506 checks the year range and supplies the error text.
Source: STC598.RPG lines 89-98.

### BR-006: The report month cannot be a future month
A month later than the current month is rejected with "Report Printing Yr/Mth not available
for future month !".
Source: STC598.RPG lines 103-107.

### BR-007: Run date and time are optional; both zero means run immediately
With both schedule fields at zero, the job is submitted immediately.
Source: STC598.RPG lines 109-114; STC598CL.CLP line 45.

### BR-008: A run time requires a run date
Run time with a blank run date is rejected with "Invalid Run at Date entered."
Source: STC598.RPG lines 118-121.

### BR-009: Run date must be a valid calendar date within the allowed year range
Checked by IDATE (message 02 text reused) and DAT506 (DAT506-supplied message).
Source: STC598.RPG lines 124-153.

### BR-010: Run date cannot be before the current date
Earlier-century dates are rejected with message 03 text; same-century earlier dates with
"Run at Date cannot be before Current Date."
Source: STC598.RPG lines 155-177.

### BR-011: Run time must not be zero when a run date is given
Rejected with "Run at Time can only be 0 if the Run at Date is blank."
Source: STC598.RPG lines 181-185.

### BR-012: Run time must be a valid 24-hour time
Time must be 00:00:00-23:59:59 with minutes and seconds each <= 59.
Source: STC598.RPG lines 187-207.

### BR-013: A same-day run must be in the future
If the run date is today, the run time must be later than the current system time.
Source: STC598.RPG lines 209-216.

### BR-014: Accept passes the selected year/month to the batch program
Cmd07 copies the entered month into the return parameter and sets the accept code; the
controller passes the month as the single parameter to STC600JQ.
Source: STC598.RPG lines 221-225; STC598CL.CLP lines 43, 48, 55.

### BR-015: The report job queue comes from system option 9322
The controller looks up option 9322 via MENU16 to obtain the job queue name.
Source: STC598CL.CLP lines 36-40.

### BR-016: Job name is TCH_TCHING; scheduled runs carry schedule date and time
Both submission paths use JOB(TCH_TCHING); the scheduled path adds SCDDATE/SCDTIME.
Source: STC598CL.CLP lines 45-57.

### BR-017: The user is notified of the submission
MSGJOBQ is called with the job name after submission.
Source: STC598CL.CLP lines 51, 57.

### BR-018: Cmd01 returns without submitting anything
Return sets the cancel code; the controller ends without submitting any job.
Source: STC598.RPG lines 54-57; STC598CL.CLP lines 28-30.

## 9. User Stories

Full list (from the User Stories document).

### US-001 | Open the Teacher Teaching Report request screen
As a school administration user, I want to open the Teacher Teaching Report request screen, so
that I can request the monthly teacher teaching report.
Acceptance criteria:
- The screen title reads "Teacher Teaching Count Printing Re-quest".
- The report year/month is pre-filled with the current month (YYYYMM); run date with today
  (DD/MM/YYYY); run time blank.
- System date/time, centered header, and screen name are displayed.
- Command keys: Cmd01 = Return, Cmd07 = Accept Printing.

### US-002 | Choose and validate the report month
As a school administration user, I want to enter the report month, so that the report covers
exactly the period I need.
Acceptance criteria:
- 6-digit YYYYMM entry; mandatory.
- Blank rejected (message 01); impossible month rejected (message 02); year out of range
  rejected with DAT506 message; future month rejected (message 08).
- On error the screen stays up and the user can correct and re-submit.

### US-003 | Schedule the report for a later date and time
As a school administration user, I want to schedule the report for a specific future date and
time, so that it prints when I need it without staying at the terminal.
Acceptance criteria:
- Run date DD/MM/YYYY + run time HH:MM:SS.
- Time without date rejected; invalid calendar date rejected; out-of-range year rejected;
  date before today rejected; zero time with date rejected; time out of range rejected;
  same-day time not in the future rejected.
- On accept, job TCH_TCHING is scheduled on the system job queue calling STC600JQ with the
  selected month.

### US-004 | Submit the report for immediate execution
As a school administration user, I want to submit the report without a run date and time, so
that it starts printing immediately.
Acceptance criteria:
- With both schedule fields zero, no date/time validation runs.
- On accept, job TCH_TCHING is submitted to run immediately.

### US-005 | Receive confirmation that the print job was submitted
As a school administration user, I want to be told that my report job was submitted, so that I
know the report is running.
Acceptance criteria:
- A job-submission message referencing the job name is posted after submission.
- The job queue used is the one configured for system option 9322.

### US-006 | Cancel the request without printing
As a school administration user, I want to return to the menu without submitting a report, so
that I can change my mind.
Acceptance criteria:
- Cmd01 ends the module without submitting any job; no error; no file changes remain.

## 10. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | Report month | Not blank | Report Printing Yr/Mth must not be blank ! |
| V2 | Report month | Valid YYYYMM calendar month (SGM525) | Year/Month must be in YYYYMM format. |
| V3 | Report month | Year within allowed range (DAT506) | Text supplied by DAT506 |
| V4 | Report month | Not a future month | Report Printing Yr/Mth not available for future month ! |
| V5 | Run date | Required if run time is entered | Invalid Run at Date entered. |
| V6 | Run date | Valid calendar date (IDATE) | Year/Month must be in YYYYMM format. |
| V7 | Run date | Year within allowed range (DAT506) | Text supplied by DAT506 |
| V8 | Run date | Not before current date | Invalid Run at Date entered. / Run at Date cannot be before Current Date. |
| V9 | Run time | Not zero when run date is given | Run at Time can only be 0 if the Run at Date is blank. |
| V10 | Run time | 00:00:00-23:59:59, min and sec <= 59 | Invalid Run at Time entered. |
| V11 | Run time | If run date is today, time later than now | Invalid Run at Time entered. |

## 11. Business Objects

| Object | Persistence | Description |
|---|---|---|
| Report Request | Transient (call parameters) | Report year/month + optional run date/run time + cancel/accept status; created on the screen, consumed by the controller |
| Job Submission | IBM i job queue entry | Job TCH_TCHING (immediate or scheduled) calling STC600JQ with the month parameter |
| System Control Record | MENUCTL (persistent, read-only here) | Screen header data |

## 12. Database Analysis

### 12.1 MENUCTL -- System Control File

- Organization: single-record system control file, keyed on record 1.
- Fields (per staged definition): CTLNAM 40A (system name), CTLCTR 40A (system name
  centered), CTLSHT 10A (short name), CTLSCR 78A (screen name), CTLUS1-CTLUS5 10A each
  (fast-path users).
- Usage by this module: chained once at start; CTLCTR displayed row 1 col 20; CTLSCR
  displayed row 22 col 2. No updates.
- Access: input-only, user-controlled (UC) file specification.

### 12.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_CONTROL {
        string CenteredHeaderText
        string ScreenName
        string SystemName
        string ShortName
    }
    REPORT_REQUEST {
        numeric ReportYearMonth
        date RunDate
        time RunTime
        string SelectionStatus
    }
    SYSTEM_CONTROL ||--|| REPORT_REQUEST : "provides screen header for"
```

(See the ERD document `STC598-ERD.md` for full entity definitions and design notes.)

## 13. Data Flow

```
Menu (Teacher Teaching Report)
   |  (program call)
   v
STC598CL <--> STC598 <--> STC598FM (screen I/O)
   ^                |
   |                +-- MENUCTL (read: header)
   |                +-- DAT508/DAT507/DAT506/DAT505/IDATE/DATCHG/DATGET/DATE10/SGM525
   |                    (date utilities, in/out parameters)
   |  (option 9322 -> job queue)
   +-- MENU16
   |  (SBMJOB: month parameter)
   +-- job queue --> TCH_TCHING --> STC600JQ (batch report; source not staged)
   |  (job name)
   +-- MSGJOBQ
   v
User message queue (submission notification)
```

Data values that move:
- Report month (6-digit numeric from screen; 6-character in the batch call).
- Run date (8-digit DDMMYYYY) and run time (6-digit HHMMSS) -> SCDDATE/SCDTIME (character).
- Job queue name from MENU16.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Teacher Teaching Count Printing Request (STC598FM)

| Row | Item | Business meaning |
|---|---|---|
| 1 | Program ID, centered header, Date:, system date; row 2 Time:, system time | Standard screen furniture from system control and system clock |
| 2 | Title "Teacher Teaching Count Printing Re-quest" | Screen title |
| 7 | "Report Printing Yr/Mth:" + 6-digit numeric field + "( YYYYMM )" | Month for which the report is produced; default = current month; mandatory; must not be in the future |
| 10 | "Schedule Date/Time:" | Section label |
| 12 | "Run at Date...........:" + 8-digit numeric field + "( DD/MM/YYYY )" | Optional scheduled run date; default = today; zero with zero time = immediate run |
| 14 | "Run at Time...........:" + 6-digit numeric field + "( HH:MM:SS )" | Optional scheduled run time; zero if date is zero; must be valid and, for today, in the future |
| 21 | Error message line (60 chars) | All validation errors appear here |
| 22 | Screen name | From system control |
| 23 | "Cmd 01 = Return" / "Cmd 07 = Accept Printing" | Command key labels |

Command keys: CF01 Return (cancel), CF07 Accept Printing. (CF02/CF04 are declared on the
display file but not used by the program.)

## 15. Reports

| Item | Detail |
|---|---|
| Report | Teacher Teaching Report (teacher teaching activity for the selected month) |
| Delivery | Background batch job TCH_TCHING, immediate or scheduled |
| Program | STC600JQ, single parameter = report year/month (6-character) |
| Job queue | System option 9322 (looked up via MENU16) |
| Report contents, layout, data scope | Unable to determine from source code (STC600JQ not staged) |

No printer file is referenced by the staged sources of this module (any printer file would
belong to STC600JQ).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Called program | Purpose | Availability |
|---|---|---|---|
| STC598CL | STC598 | Request screen | Available |
| STC598CL | MENU16 | Resolve system option 9322 to a job queue name | Available (CTLSRC) |
| STC598CL | STC600JQ | Batch print program (via SBMJOB, job TCH_TCHING) | Not found |
| STC598CL | MSGJOBQ | Post job-submission message | Available (CTLSRC) |
| STC598 | DAT508 | Get system date DDMMYYYY | Available |
| STC598 | DAT507 | Convert date formats (DMY/YMD) | Available (CTLSRC) |
| STC598 | SGM525 | Validate DDMMYYYY calendar date | Available |
| STC598 | DAT506 | Validate year range; supply error text | Available |
| STC598 | DAT505 | Expand 2-digit-year date to full year | Available (CTLSRC) |
| STC598 | IDATE | Validate system-format date | Available |
| STC598 | DATCHG | Split/convert date into century + YYYYMMDD | Available (CTLSRC) |
| STC598 | DATGET | Get 6-digit system date (inside INIT) | Available (CTLSRC) |
| STC598 | DATE10 | Get 8-digit system date with century (inside INIT) | Available (CTLSRC) |

### 16.2 Display Files

| Display file | Record format | Role | Availability |
|---|---|---|---|
| STC598FM | SCRN1 | Request screen | Available |

## 17. Error Handling

- All screen errors are shown on row 21; the program never aborts on a validation error -- it
  returns to the screen (GOTO START) so the user can correct and re-submit.
- Error indicators 21 (month), 22 (run date), 23 (run time) drive field highlighting.
- The error array declares 14 messages; 8 are defined (01-08) and 7 are used at runtime
  (07 is defined but unused).
- Two validations rely on the callee (DAT506) to fill the error line directly.
- Two message texts are reused across different conditions (02 for invalid run date; 03 for
  earlier-century run date) -- see Technical Observations.
- The controller has no error handling of its own: if the screen returns anything other than
  CANCEL, it submits the job unconditionally.

## 18. Security

- No in-module user authorisation: STC598CL performs no SGM580/GETUSR call. Access is
  governed by the calling menu and IBM i object authority.
- The batch job runs under the submitting user's user profile and job description; the data
  the report can see is determined by STC600JQ (source not staged -- Unable to determine from
  source code).
- The final DLTOVR FILE(*ALL) is defensive; this module sets no file overrides.
- Recommendation: introduce the standard school-user authority check in the controller.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu - Teacher Teaching Report] --> CLP[STC598CL]
    CLP --> RPG[STC598 request screen]
    CLP --> MENU16[MENU16 job queue lookup]
    CLP --> MSGJOBQ[MSGJOBQ job message]
    CLP -->|SBMJOB batch| JQ[TCH_TCHING job]
    JQ --> B[STC600JQ batch print - source not staged]
    RPG --> SGM525[SGM525 date check]
    RPG --> DAT505[DAT505]
    RPG --> DAT506[DAT506]
    RPG --> DAT507[DAT507]
    RPG --> DAT508[DAT508]
    RPG --> IDATE[IDATE]
    RPG --> DATCHG[DATCHG]
    RPG --> DATGET[DATGET]
    RPG --> DATE10[DATE10]
```

| Level | Program | Called by |
|---|---|---|
| 0 | Menu | -- |
| 1 | STC598CL | Menu |
| 2 | STC598, MENU16, MSGJOBQ | STC598CL |
| 2 | TCH_TCHING (SBMJOB) | STC598CL |
| 3 | STC600JQ | TCH_TCHING |
| 2 | DAT508, DAT507, SGM525, DAT506, DAT505, IDATE, DATCHG, DATGET, DATE10 | STC598 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[STC598CL controller] --> R[STC598 screen program]
    R --> DF[STC598FM display file]
    R --> MC[MENUCTL system control]
    R --> DTU[Shared date utility set: DAT505 DAT506 DAT507 DAT508 DATCHG DATGET DATE10]
    R --> VAL[Date validation set: SGM525 IDATE DAT506]
    CLP --> MQ[Job queue utility set: MENU16 MSGJOBQ]
    CLP --> BJ[Batch component: TCH_TCHING - STC600JQ, source not staged]
```

## 21. Logical Architecture

Layering as implemented:

1. **Presentation**: STC598FM/SCRN1 -- single request screen.
2. **Application (interactive)**: STC598 -- validation and parameter capture only.
3. **Controller / coordination**: STC598CL -- menu entry, job queue resolution, job
   submission, user notification.
4. **Batch**: TCH_TCHING / STC600JQ -- the actual report (outside staged sources).
5. **Shared services**: date utilities (DAT505-508, DATCHG, DATGET, DATE10, SGM525, IDATE),
   job services (MENU16, MSGJOBQ), system control (MENUCTL).

Coupling is through positional call parameters (month, run date, run time, cancel code), with
no shared work files in this module.

## 22. Diagram Index

| Figure | Title | In this document | Also in |
|---|---|---|---|
| fig1 | Process Flow | Section 5.2 | BR Wiki Section 5 |
| fig2 | Component Dependency | Section 20 | -- |
| fig3 | Call Hierarchy | Section 19 | -- |
| fig4 | ERD | Section 12.2 | ERD document |

## 23. Technical Observations

### 23.1 Code Complexity

- Low. 271-line RPG with one subroutine and a straight-line validation sequence re-executed on
  every key entry. 61-line CL controller. No loops, no subfiles, no record locking.
- The same run-date/run-time validation block is copy-pasted in several sibling modules
  (e.g. STC671, STC619); it is a family-level pattern that would benefit from a shared
  validation service.

### 23.2 Notable Patterns

- Full re-validation on every EXFMT (GOTO START), rather than validating once -- simple but
  re-runs up to nine external calls per keystroke.
- DAT506 is used both as a plain flag call (month) and with its error-message parameter
  (run date), which is why the run-date year error text differs from the month one.
- Century handling is explicit throughout (DATCHG century + 6-digit date pairs) to survive the
  Y2K boundary.

### 23.3 Missing Documentation

- STC600JQ (batch print program) has no staged source; the report's content and data scope
  are undocumented here.
- The record-format description in STC598FM.DSPF ("Event performance reporting selection
  screen") does not describe this screen and appears to be stale template text.
- No modification history is recorded in the RPG or DSPF headers.

### 23.4 Commented-out / removed code

- STC598CL.CLP line 32: `/* GOTO INTERACT */` -- a commented-out interactive branch; the
  intended target label does not exist in the CLP. An interactive print path was evidently
  planned or removed.
- STC598.RPG error array: 14 messages declared, only 8 defined; message 07
  ("Month as at must be <= system month.") is defined but never referenced (the future-month
  check uses message 08 instead).
- Message 02 text is reused for an invalid run date (line 138) and message 03 text for an
  earlier-century run date (line 168) -- likely leftovers from an earlier message layout.
- STC598CL.CLP lines 51/57: the job message name is 'Tch_Tching' on the scheduled path and
  'Tch_tching' on the immediate path (case inconsistency).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| MENUCTL | Read (chain, UC) | Available (CTLSRC) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| STC598 | Request screen | Available |
| STC600JQ | Batch print (job TCH_TCHING) | Not found |
| MENU16 | Job queue lookup (option 9322) | Available (CTLSRC) |
| MSGJOBQ | Job submission message | Available (CTLSRC) |
| DAT505 | Date YY -> full-year expansion | Available (CTLSRC) |
| DAT506 | Year range validation | Available |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DAT508 | System date DDMMYYYY | Available |
| DATCHG | Date/century conversion | Available (CTLSRC) |
| DATGET | System date 6-digit | Available (CTLSRC) |
| DATE10 | System date with century | Available (CTLSRC) |
| IDATE | System-format date validation | Available |
| SGM525 | DDMMYYYY validity check | Available |

### A.3 Display Files

| Display file | Availability |
|---|---|
| STC598FM | Available |

### A.4 Printer Files

None referenced by the staged sources of this module (any printer file belongs to STC600JQ,
which is not staged).

### A.5 Summary

- Database files: 1 (read-only)
- Programs called: 13 (1 not found)
- Display files: 1
- Printer files: 0

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| STC598CL.CLP | 61 | 01_SOURCE_FILE\STC598_Teacher_Teaching_Report\STC598CL.CLP |
| STC598.RPG | 271 | 01_SOURCE_FILE\STC598_Teacher_Teaching_Report\STC598.RPG |
| STC598FM.DSPF | 77 | 01_SOURCE_FILE\STC598_Teacher_Teaching_Report\STC598FM.DSPF |

Full text is in the staged source folder; no changes were made to the sources.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 functional specification generated from staged sources per S301-S350 batch build instructions |

## Appendix D: Program Call Matrix

### D.1 STC598CL (4 called programs)

| Call target | Purpose | Where staged |
|---|---|---|
| STC598 | Request screen | 01_SOURCE_FILE\STC598_Teacher_Teaching_Report\ |
| MENU16 | Job queue lookup (option 9322) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\MENU16.rpg (CTLSRC utility) |
| STC600JQ | Batch print (via SBMJOB TCH_TCHING) | Not found |
| MSGJOBQ | Job submission message | 01_SOURCE_FILE\_SUBPROGRAMS\MSGJOBQ\MSGJOBQ.CLP (CTLSRC) |

### D.2 STC598 (9 external calls, some repeated)

| Call target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date DDMMYYYY | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| DAT507 | Format conversion (called 3x) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg |
| SGM525 | Month calendar validity | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| DAT506 | Year range (called 2x) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| DAT505 | Full-year expansion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg |
| IDATE | Run date validity | 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg |
| DATCHG | Century/date split | 01_SOURCE_FILE\_SUBPROGRAMS\DATCHG.rpg (CTLSRC, placeholder note) |
| DATGET | System date (in INIT) | 01_SOURCE_FILE\_SUBPROGRAMS\DATGET.clp |
| DATE10 | System date with century (in INIT) | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg |

### D.3 Summary Statistics

- Total distinct external programs: 13
- Total call sites: 13 (CLP: 4, including SBMJOB; RPG: 10 call sites, 9 distinct)
- Not found: 1 (STC600JQ)
