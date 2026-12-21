# SPM170 -- Reg Fee Details Download By Date
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## Diagram Files
| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.11 and Section 9A |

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
9A. Embedded ERD (Business View)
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
SPM170 / SPM170CL implements the request handling for the Reg Fee Details
Download By Date module (menu S656). The user selects the school scope (one
school, all authorised schools, or a multi-school selection) and a from/to date
range for school registration fee details, and may optionally schedule the run
with a run-at date and time. The RPG program validates every entry, records the
school selection in a per-run work-file member, and returns the accept/cancel
code to the CL controller. The controller looks up the batch job queue name
from a system option (8228 via program MENU16) and submits the batch job
SPM171JQ with the date range, school mode, and work-file member name --
immediately, or scheduled to the run-at date/time. The batch job produces the
actual CSV file and emails it to the requesting user (per the screen note
"Note: Receive Data in CSV format thru email"); the interactive screen shows
only the job-queue status (program MSGJOBQ).

The batch job program SPM171JQ is not staged for this module; the exact CSV
content, layout, scope and email mechanics are Unable to determine from source
code.

### 1.1 Source Files Analyzed
| File | Role | Lines |
|---|---|---|
| SPM170CL.CLP | Controller: reserves work-file member, calls SPM170, submits batch job, cleanup | 76 |
| SPM170.RPG | Main program: prerequisites, selection screen, validation, work-file write | 429 |
| SPM170FM.DSPF | Display file: one record format SCRN1 (selection screen) | 99 |

Staged path: `01_SOURCE_FILE\SPM170CL_Reg_Fee_Details_Download_By_Date\`.

### 1.2 Scope
In scope: the controller (SPM170CL), the interactive program (SPM170), the
display file (SPM170FM), and the interfaces to the staged shared utilities
(MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ, SST632, SGM527, DAT505, DAT506,
DAT507, SGM525, IDATE, DATCHG, DATGET, DATE10). Out of scope: the batch job
program SPM171JQ (not staged) and everything it does after submission; the
registration fee detail tables it reads.

## 2. Program Overview

### 2.1 SPM170CL.CLP (Controller, CL, 76 lines)
Entry point called by menu S656. Header: "PROGRAM NAME: SPM170CL, WRITTEN ON
27 Nov 2018, PROGRAMMER: Janice Tay, NOTES: CL for SPM170". Flow:
1. START label: obtain a work-file member name (MBRGET), create it on WRKDLC
   (ADDMBR), and override WRKDLC to that member (OVRDBF).
2. CALL SPM170 with six parameters (date from, date to, school mode, run at
   date, run at time, cancel/accept code -- returned).
3. If the returned code is 'CANCEL  ' (label END1): delete the reserved member
   (ZAPMBR) and finish (DLTOVR FILE(*ALL)).
4. Otherwise: look up the batch job queue name from system option 8228
   (MENU16), convert the dates to character form, and submit the batch job:
   - run at date non-zero: SBMJOB CALL PGM(SPM171JQ) PARM(from date, to date,
     school mode, member name) JOB(SPM171JQ) JOBQ(queue) SCDDATE(run date)
     SCDTIME(run time); then CALL MSGJOBQ (positional parameter 'SPM171JQ ')
     and end;
   - run at date zero (label IMMED1): same SBMJOB without SCDDATE/SCDTIME
     (immediate); then CALL MSGJOBQ PARM('SPM171JQ  '), DLTOVR FILE(*ALL), and
     GOTO START (loop for another run in the same session).

### 2.2 SPM170.RPG (Main Program, OPM RPG, 429 lines)
Header: "PROGRAM: SPM170, WRITTEN ON 27 Nov 2018, PROGRAMMER: Janice Tay".
Files: SPM170FM (workstation display), MENUCTL, TBLSTR, MENUPRF, GLCNTL, SYSEMP
(read); WRKDLC (output, keyed, append). Parameter list: date from (8 digits),
date to (8 digits), school mode (1 char), run at date (6 digits), run at time,
cancel/accept code (8 chars, returned). Structure:
- Start-up: chain MENUCTL (title/control string), chain MENUPRF on the signed-in
  user profile (staff number; zero if absent), read first record of GLCNTL
  (company number; zero if absent), run the INIT subroutine, chain SYSEMP on
  company + staff (error 16 if absent) and check the employee email address
  (error 15 if blank).
- START tag: display the selection screen (SCRN1); blank the error line; clear
  the highlight conditions; handle Cmd 01 (Return) -> 'CANCEL  '; re-check the
  employee record and email on every pass; handle Cmd 02 (Multi School) ->
  SST632; validate school (CHKSTR), date from, date to, date from <= date to,
  run at date, run at time; on Cmd 07 (Accept Selections) run the WRTDTA
  subroutine and return 'ACCEPT  '.
- Subroutines: INIT (initialise variables and fetch the system date with
  century), WRTDTA (record the school selection in the work file), CHKSTR
  (single-school existence + authorisation check).
- E-tables: DSC (3 messages for the school name line), ERR (17 declared, 16
  listed error messages).

### 2.3 SPM170FM.DSPF (Display File, 99 lines)
One record format SCRN1 (24 x 80, message line at row 24, KEEP, BLINK, PRINT
enabled; control functions CF01, CF02, CF04, CF07). Fields: system date and
time (top right), school number (3-digit key-in) with a 40-character school
name line, Date From and Date To (8-digit dd/mm/yyyy), Run at Date
(8-digit dd/mm/yyyy) and Run at Time (6-digit hh:mm:ss), a 60-character error
line (row 21), the control string (row 22), command hints (Cmd 01 = Return,
Cmd 02 = Multi School, Cmd 07 = Accept Selections), the module title "Sch Reg
Fee Details Download By - Date", and the note "Note: Receive Data in CSV
format thru email". See section 14.

## 3. Functional Specification

### 3.1 Controller run setup (SPM170CL)
For every run in the session the controller: asks MBRGET for the next available
work-file member name (counter file MBRROLL), adds that member to the school
selection work file WRKDLC (ADDMBR, ADDPFM with retry), and overrides WRKDLC to
that member (OVRDBF). The member name (8 characters) is passed to the batch job
on acceptance. No authorisation call is made at controller level (deviation;
see section 18).

### 3.2 Start-up prerequisites (SPM170)
- The signed-in user profile is read from the system window (I-spec on the SDS
  window) and used to chain the user menu preference file MENUPRF; the user
  number field (5 digits) becomes the staff number; if the preference record is
  absent the staff number is zero.
- The first record of the general ledger control file GLCNTL supplies the
  company number (3 digits); if the file has no record the company number is
  zero.
- The employee master file SYSEMP is chained on company number + staff number.
  Not found: error 16 "You do not have employee master record." The employee
  email address is then checked; if blank: error 15 "You do not have email
  address,not allow to process." (the CSV is delivered by email, so both are
  prerequisites). Both checks repeat on every screen pass.
- The menu control file MENUCTL is opened, chained, and closed; the chain key
  is not traceable from the staged source and the chain error is ignored
  (BR-019).
- The INIT subroutine initialises the work fields and fetches the current
  system date with century (DATGET -> DATCHG -> DATE10 -> DAT507) for the
  screen date display and the run-date/run-time "not in the past" comparisons.

### 3.3 Selection screen (SCRN1)
The screen collects, in business terms:
- School: a three-digit school number (single school), left blank (all
  authorised schools), or Cmd 02 to open the multi-school selector;
- Date From and Date To: dd/mm/yyyy, both mandatory;
- Run at Date / Run at Time: optional, for scheduling the batch job;
- Cmd 01 Return, Cmd 07 Accept Selections.
At the start of every screen pass the error line is blanked and the field
highlight conditions are cleared.

### 3.4 School selection
- Single school (number entered): CHKSTR chains the school table TBLSTR (key
  list: staff number + school number). Not found: error 01 "School selected
  does not exist." On success the school name is shown on the name line, and
  the school access authority check SGM527 (staff number + school code) is
  called; a result other than 'Y': error 02 "You are not authorised to access
  this school."
- Blank school: the name line shows "(Blank = all authorised schools)"; no
  per-school check is made by the staged interactive code; the batch scope in
  this mode is Unable to determine from source code (SPM171JQ not staged).
- Cmd 02 (Multi School): program SST632 opens the school multi-selection
  subfile. If at least one school is selected, the school number field is
  write-protected/hidden, the name line shows "Multi-selected", and the
  selection is stored in the work file (SST632 writes one row per selected
  school and removes rows for deselected schools). If nothing is selected the
  screen falls back to all-authorised-schools mode.

### 3.5 Date validation (every screen pass)
Date From: mandatory (error 05); converted to YYYYMMDD (DAT507); must be a
valid calendar date (SGM525, error 06); must be inside the allowed year range
(DAT506, which shows its own "Year MUST be within <from> and <to>." message).
Date To: identical rules (errors 07/08). Then Date From must be <= Date To
(error 09).

### 3.6 Run at date / run at time validation
- Both blank: all run date/time validation is skipped (immediate run, the
  default).
- Run time entered but run date blank: error 11 "Invalid Run at Date
  entered."
- Run date present: converted by DAT505 (DDMMYYYY -> six-digit date +
  century); validated as a calendar date by IDATE (format 'SYS'; error 11);
  checked against the allowed year range (DAT506); converted to year-month-day
  with century by DATCHG and must not be before the current system date
  (error 12).
- Run date present: run time must be non-zero (error 13 "Run at Time can only
  be 0 if the Run at Date is blank."); must not be negative and must not exceed
  235959 (error 14); the staged minute/second checks (minutes = time DIV 100,
  seconds = full time value, each rejected when > 59) appear defective as
  written (BR-013, error 14); if the run date equals today, the run time must
  be later than the current system time (error 14).

### 3.7 Accept and cancel
- Cmd 07 with all validation passing: WRTDTA runs, then 'ACCEPT  ' is returned
  and the program ends.
  - WRTDTA: single-school mode with a number entered: school mode 'Y' (specific
    school); the selection is recorded in the work file with a
    write-if-absent pattern (chain on school number; write the record only when
    no matching record exists). Blank school: school mode 'N' (all authorised
    schools). Multi-select mode: the work file was already written by SST632;
    the subroutine does not alter it.
- Cmd 01 at any point: 'CANCEL  ' is returned and the program ends; the
  controller deletes the reserved work-file member (ZAPMBR).

### 3.8 Batch job submission (SPM170CL)
On 'ACCEPT  ': the job queue name is looked up from system option 8228 via
MENU16 (chain of the OPTIONS file on the option number; the 10-character alpha
value is the queue name). The from date and to date are converted to character
form (YYYYMMDD). The job is submitted:
`SBMJOB CMD(CALL PGM(SPM171JQ) PARM(<from date> <to date> <school mode> <member name>)) JOB(SPM171JQ) JOBQ(<queue>)`
with SCDDATE/SCDTIME added when the run at date is non-zero. MSGJOBQ is then
called for the job status. Neither the MENU16 lookup nor the SBMJOB submission
has an error check. The immediate path loops back to the start (new member,
new screen); the scheduled path ends.

## 4. Logical Application Structure
- Presentation: one interactive screen (SPM170FM/SCRN1) plus the SST632
  multi-school subfile screen; one 60-character error line carries all
  validation messages.
- Control: CL controller (SPM170CL) owns the run lifecycle (member
  reservation, accept/cancel handling, job submission, session loop) and makes
  no screen I/O of its own.
- Business logic: the RPG program (SPM170) owns prerequisites, school scope
  handling and all field validation; it writes only the school selection to
  the work file.
- Utilities: dated date utilities (DAT505/506/507, SGM525, IDATE, DATCHG,
  DATGET, DATE10), work-file member utilities (MBRGET, ADDMBR, ZAPMBR), option
  lookup (MENU16), job status (MSGJOBQ), school authority (SGM527), school
  multi-select (SST632).
- Asynchronous delivery: the batch job SPM171JQ on the configured job queue
  performs the extraction and CSV email (not staged).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
1. Menu S656 calls SPM170CL. The controller reserves a fresh WRKDLC member
   (MBRGET/ADDMBR/OVRDBF).
2. SPM170 runs: menu control chain (title), user menu preference chain (staff
   number), GLCNTL read (company number), initialisation, employee record
   check (error 16) and email address check (error 15) -- on failure the
   screen re-displays with the error.
3. The selection screen is shown. The user enters the school scope, the date
   range, and optionally the run date/time.
4. Cmd 02 (if used) opens the SST632 multi-school selector; the result sets
   the school mode ('Y' with the work file populated, or 'N').
5. On every screen pass the program re-checks the employee record and email,
   validates the school (existence + SGM527 authority in single-school mode),
   the date range, and the run date/time. Any failure shows the corresponding
   message on the error line, highlights the field, and re-displays.
6. Cmd 01 returns 'CANCEL  ': the controller deletes the reserved member and
   ends.
7. Cmd 07 with all entries valid records the selection (WRTDTA) and returns
   'ACCEPT  '.
8. The controller looks up the job queue (option 8228 via MENU16) and submits
   SPM171JQ (scheduled or immediate), calls MSGJOBQ for the status, and either
   ends (scheduled) or loops to step 1 (immediate) for another run.

### 5.2 Process Flow Diagram
> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S656 Reg Fee Details Download By Date] --> B[Controller SPM170CL]
    B --> C[Reserve work-file member: MBRGET, ADDMBR, OVRDBF WRKDLC]
    C --> D[Run SPM170 with blank parameters]
    D --> E[Check employee master record and email address]
    E --> F[Screen: School, Date From, Date To, Run at Date, Run at Time]
    F --> G{Employee record found and email present}
    G -- no --> H[Error 16 or 15 shown, re-display]
    H --> F
    G -- yes --> I{Cmd 01 Return}
    I -- yes --> J[Return CANCEL, controller deletes member, end]
    I -- no --> K{Cmd 02 Multi School}
    K -- yes --> L[SST632 school multi-select subfile]
    L --> M[Mode Y if schools selected, N otherwise]
    M --> N
    K -- no --> N{School number entered}
    N -- no --> O[Mode N, all authorised schools]
    N -- yes --> P{School exists in TBLSTR}
    P -- no --> Q[Error 01, re-display]
    Q --> F
    P -- yes --> R{User authorised for school via SGM527}
    R -- no --> S[Error 02, re-display]
    S --> F
    R -- yes --> T[Mode Y, school name displayed]
    O --> U{Date From present, valid format, in year range}
    T --> U
    M --> U
    U -- no --> F
    U -- yes --> V{Date To present, valid format, in year range}
    V -- no --> F
    V -- yes --> W{Date From less than or equal to Date To}
    W -- no --> F
    W -- yes --> X{Run at Date and Run at Time both blank}
    X -- yes --> Y[Skip run date and time validation]
    X -- no --> Z{Run date and time valid and not in the past}
    Z -- no --> F
    Z -- yes --> Y
    Y --> AA{Cmd 07 Accept Selections}
    AA -- no --> F
    AA -- yes --> AB[Record selection in work file, return ACCEPT]
    AB --> AC[Controller: job queue name from option 8228 via MENU16]
    AC --> AD{Run at Date non-zero}
    AD -- yes --> AE[Submit SPM171JQ scheduled with SCDDATE and SCDTIME]
    AD -- no --> AF[Submit SPM171JQ immediately]
    AE --> AG[Call MSGJOBQ for SPM171JQ status, end]
    AF --> AH[Call MSGJOBQ for SPM171JQ status]
    AH --> C
```

## 6. Decision Logic
| # | Decision | Where | Outcome |
|---|---|---|---|
| D1 | Employee master record exists (company + staff)? | SPM170, every pass | No: error 16, re-display |
| D2 | Employee email address non-blank? | SPM170, every pass | No: error 15, re-display |
| D3 | Cmd 01 pressed? | SPM170 | Yes: return CANCEL, controller deletes member, end |
| D4 | Cmd 02 pressed? | SPM170 | Yes: SST632; mode Y (work file populated) or N |
| D5 | School number entered? | SPM170 CHKSTR | No: mode N (all authorised schools); Yes: continue |
| D6 | School exists in TBLSTR? | SPM170 CHKSTR | No: error 01, re-display |
| D7 | SGM527 authorisation = 'Y'? | SPM170 CHKSTR | No: error 02, re-display |
| D8 | Date From non-zero, valid DDMMYYYY, in year range? | SPM170 | No: errors 05/06 or DAT506 message, re-display |
| D9 | Date To non-zero, valid DDMMYYYY, in year range? | SPM170 | No: errors 07/08 or DAT506 message, re-display |
| D10 | Date From <= Date To? | SPM170 | No: error 09, re-display |
| D11 | Run date and run time both blank? | SPM170 | Yes: skip run date/time validation (immediate run) |
| D12 | Run date valid, in range, not before current date? | SPM170 | No: errors 11/12 or DAT506 message, re-display |
| D13 | Run time present, in range, (today: after current time)? | SPM170 | No: errors 13/14, re-display |
| D14 | Cmd 07 pressed? | SPM170 | Yes: WRTDTA, return ACCEPT |
| D15 | Work file already holds the school record? | SPM170 WRTDTA | No: write it; Yes: leave as is |
| D16 | Returned code = 'CANCEL  '? | SPM170CL | Yes: ZAPMBR, end |
| D17 | Run at date non-zero? | SPM170CL | Yes: submit scheduled (SCDDATE/SCDTIME), status, end; No: submit immediate, status, loop |

## 7. State Transitions
Screen (SPM170):
- READY (screen shown, error line blank) -- Return --> CANCELLED.
- READY -- edit + Accept (all valid) --> ACCEPTED (work file written,
  'ACCEPT  ' returned).
- READY -- edit + Accept (invalid) --> READY (error shown on the error line,
  field highlighted).
- READY -- Multi School --> READY (school scope updated).
- BLOCKED (employee record or email missing) -- any input --> BLOCKED (error
  re-shown; only Return exits).
Controller (SPM170CL):
- RESERVED (member reserved, SPM170 running) -- CANCEL --> CLEANED (member
  deleted, end).
- RESERVED -- ACCEPT, scheduled --> SUBMITTED (job queued, status shown, end).
- RESERVED -- ACCEPT, immediate --> SUBMITTED (job queued, status shown) -->
  RESERVED (fresh member, next selection).
## 8. Business Rules
# Reg Fee Details Download By Date
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Reg Fee Details
Download By Date** module (menu S656). The module lets a school user request a
download of school registration fee details for a date range, for one school, for
all schools the user is authorised for, or for several schools selected at once.
The requested data is delivered as a CSV file sent by email to the requesting user
(the screen carries the note "Note: Receive Data in CSV format thru email"). The
interactive program only collects and validates the selection; the actual
extraction and email delivery are performed by a separate batch program
(**SPM171JQ**), whose source is not staged.

The content is derived strictly from the staged source:

- `SPM170CL.CLP` (controller, 76 lines)
- `SPM170.RPG` (main program, 429 lines; zero column 7 '-' lines, 96 column 7 '*'
  comment lines)
- `SPM170FM.DSPF` (display file, 99 lines, one record format SCRN1)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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

**Reg Fee Details Download By Date** is a data-download request module of the
Music School Administration System. School registration fee details (the fees
recorded against school registration activity) are extracted for a from/to date
range and delivered to the requester as a CSV file by email. The module itself
does not extract or email anything on the interactive terminal:

1. The controller reserves a work-file member for the run (programs MBRGET,
   ADDMBR, file override on the school-selection work file WRKDLC).
2. The main program checks that the signed-in user has an employee master record
   and a registered email address, then displays one selection screen: School
   (number, with a name line), Date From, Date To (both dd/mm/yyyy), and an
   optional Run at Date / Run at Time for scheduling the batch job.
3. The user can select the school by entering a school number (single school),
   leaving it blank (all authorised schools), or pressing Cmd 02 to open the
   school multi-selection subfile (several schools, stored in the work file).
4. After all validation passes, Cmd 07 (Accept Selections) records the selection
   and returns 'ACCEPT  ' to the controller; Cmd 01 (Return) returns 'CANCEL  '.
5. On acceptance the controller looks up the batch job queue name (system option
   8228 via program MENU16) and submits the batch job **SPM171JQ** with the
   from date, to date, school mode, and work-file member name. If a Run at Date
   was entered the job is scheduled for that date/time; otherwise the job is
   submitted immediately and the controller loops back to take another selection
   in the same session. The controller then calls program MSGJOBQ (parameter
   'SPM171JQ'), a job-queue status message display.

The interactive screen is titled "Sch Reg Fee Details Download By - Date" with
the note "Note: Receive Data in CSV format thru email". The command hints shown
are "Cmd 01 = Return", "Cmd 02 = Multi School" and "Cmd 07 = Accept Selections".

## 2. How to Access This Module

- Menu S656 "Reg Fee Details Download By Date" calls controller program
  **SPM170CL**.
- The controller performs **no authorisation call** (no SGM580, no GETUSR, no
  user-group check). This deviates from the standard SGM580 pattern of the
  system; entry access is enforced by the calling menu and IBM i object
  authority (see section 9).
- The controller reserves a work-file member: MBRGET returns the next available
  work-file member name, ADDMBR creates that member on the school-selection work
  file (WRKDLC), and the file is overridden to that member for the session.
- The controller calls program **SPM170** with six parameters (all initially
  blank/zero): date from, date to, school mode (one character), run at date,
  run at time, and a cancel/accept code (returned).
- SPM170 checks the employee master record and the email address of the
  signed-in user (errors 16/15), displays the selection screen, and validates
  every entry (school, dates, run date/time).
- On Cmd 01 the program returns 'CANCEL  '; the controller deletes the reserved
  work-file member (ZAPMBR) and ends.
- On Cmd 07 the program returns 'ACCEPT  '; the controller looks up the job
  queue (option 8228 via MENU16), submits the batch job **SPM171JQ**
  (scheduled when a run date was entered, immediate otherwise), calls MSGJOBQ to
  display the job status, and then either ends (scheduled path) or loops back to
  the start with a fresh work-file member (immediate path) so that further
  downloads can be requested in the same session.

## 3. User Stories

Full stories with acceptance criteria are in `SPM170-User-Stories.md`.

- US-001 | Have my prerequisite records verified before the module runs
- US-002 | Have my school access checked when I pick a specific school
- US-003 | Choose one school, all authorised schools, or several schools
- US-004 | State the from/to date range and have it validated
- US-005 | Schedule the download for a later date and time
- US-006 | Submit the download and see the job-queue confirmation
- US-007 | Submit several downloads in one session
- US-008 | Cancel out without leaving a stray work-file member

## 4. Business Rules

### BR-001: No Controller-Level Authorisation (Deviation)
The controller SPM170CL contains no SGM580, GETUSR, or any other user
authorisation call before it runs the module. Entry to the module is therefore
enforced by the calling menu and by IBM i object authority only. School-level
authorisation is instead enforced inside the RPG program (BR-007, and inside
SST632 in multi-select mode). This deviates from the standard SGM580 school-user
gate used by most modules in this system and is flagged as a deviation.
Source: SPM170CL.CLP lines 1-76 (no auth call present); SPM170.RPG lines 360-363
(SGM527 call).

### BR-002: A Work-File Member Is Reserved For Each Run
Before the selection screen runs, the controller obtains the next available
work-file member name (program MBRGET, backed by the MBRROLL counter file),
creates the member on the school-selection work file WRKDLC (program ADDMBR,
ADDPFM with retry), and overrides WRKDLC to that member for the session. The
member carries the user's school selection (single school or multi-school list)
to the batch job, which receives the member name as a parameter. Members created
for accepted runs are not deleted by the controller; only the member reserved for
the run in which the user cancels is deleted (BR-017).
Source: SPM170CL.CLP lines 32-34 (MBRGET, ADDMBR, OVRDBF).

### BR-003: The User Must Have An Employee Master Record
On start-up, and again on every screen pass, the program chains the employee
master file (SYSEMP) on the user's company number and staff number. If no record
is found, the screen shows "You do not have employee master record." and the
screen re-displays; the module cannot proceed. The staff number comes from the
user's menu preference record (chained on the signed-in user profile); if that
record does not exist the staff number is zero and the employee chain fails. The
company number comes from the first record of the general ledger control file
(GLCNTL); if that file has no record the company number is zero and the employee
chain fails as well.
Source: SPM170.RPG lines 44-50 (MENUPRF chain, GLCNTL read), 54-58 (start-up
SYSEMP chain, error 16), 78-83 (per-pass re-check).

### BR-004: The User Must Have A Registered Email Address
Because the download is delivered by email, the employee master record must
carry a non-blank email address. If the email address is blank, the screen shows
"You do not have email address,not allow to process." (verbatim, including the
missing space) and the screen re-displays; the module cannot proceed.
Source: SPM170.RPG lines 59-64 (start-up email check, error 15), 84-90 (per-pass
re-check).

### BR-005: The School Selection Is One Of Three Modes
The School entry accepts three mutually exclusive modes:
- a specific school number (three digits, key-in) -- single-school mode;
- a blank school number -- "all authorised schools" mode (the name line shows
  "(Blank = all authorised schools)");
- Cmd 02 (Multi School) -- opens the school multi-selection subfile (program
  SST632). If one or more schools are selected the name line shows
  "Multi-selected", the school number field is protected and hidden from further
  key-in, and the selection is carried in the work file; if nothing is selected
  the screen falls back to all-authorised-schools mode.
Source: SPM170.RPG lines 95-109 (Cmd 02 branch), 340-371 (CHKSTR single-school
branch); SPM170FM.DSPF lines 35-45 (school field conditions); E-table lines 410-412
(DSC messages).

### BR-006: A Single School Must Exist In The School Table
In single-school mode with a school number entered, the program chains the
school table (TBLSTR) with a key list of staff number and store/school number.
If the chain fails, the screen shows "School selected does not exist." and
re-displays. On success the school name is shown in the name line. Note: the
staged TBLSTR definition is keyed on school number only, while the code chains
with a two-field key list; the effective key matching is "Unable to determine
from source code" (see Known Gaps).
Source: SPM170.RPG lines 342-357 (KEYSTR, CHAIN TBLSTR, error 01).

### BR-007: The User Must Be Authorised For The Selected School
In single-school mode, after the school is confirmed to exist, the program calls
the school access authority check SGM527 with the staff number and the school
code. If the result is not 'Y', the screen shows "You are not authorised to
access this school." and re-displays. In multi-select
mode this check is not repeated by SPM170; the multi-select subfile SST632 filters
the schools it lists through an active-school chain (TBLSTX) and calls the same
access check (SGM527); its older SCHUAL file declaration and SCHUAL chain are
commented out in the staged source. Several of SST632's filter and call lines, and
of SGM527's sales-team loop, carry "|" marks in columns 1-5 -- change markers, not
column-7/column-8 comment markers -- so under the strict fixed-format rule those
lines remain active lines, while the surrounding C* lines are commented out; the
intended active filter beyond the user/school authority record is therefore
"Unable to determine from source code."
Source: SPM170.RPG lines 359-368 (SGM527 call, error 02); SST632.RPG GETDTA /
SGM527.RPG staged source.

### BR-008: The Date From Is Mandatory, In DDMMYYYY Format, And In The Allowed Year Range
The Date From field (dd/mm/yyyy) is validated on every screen pass:
- if it is zero/blank: "Date from must not be blank !";
- it is converted from day-month-year form to year-month-day form (program
  DAT507);
- it must be a valid calendar date in DDMMYYYY form (program SGM525, which
  returns 'Y' when the date is invalid); otherwise "Date from must be in
  DDMMYYYY format.";
- it must fall inside the allowed year range (program DAT506, which reads the
  from-year and to-year from records 9911 and 9912 of the option file OPTIONX);
  if out of range, the DAT506 message "Year MUST be within <from> and <to>." is
  shown on the screen error line.
The converted from date (YYYYMMDD form) is what is passed to the batch job.
Source: SPM170.RPG lines 115-149.

### BR-009: The Date To Is Mandatory, In DDMMYYYY Format, And In The Allowed Year Range
The Date To field (dd/mm/yyyy) is validated exactly as the Date From:
- if zero/blank: "Date to must not be blank !";
- it is converted to YYYYMMDD form (DAT507);
- it must be a valid DDMMYYYY calendar date (SGM525); otherwise "Date to must be
  in DDMMYYYY format.";
- it must be inside the allowed year range (DAT506); if out of range the DAT506
  message is shown.
Source: SPM170.RPG lines 152-184.

### BR-010: The Date From Must Not Be After The Date To
When both dates are present and individually valid, the from date (YYYYMMDD) must
be less than or equal to the to date; otherwise the screen shows "Date from must
be <= date to." and re-displays.
Source: SPM170.RPG lines 187-191.

### BR-011: An Immediate Download Is The Default
If both the Run at Date and the Run at Time are zero/blank, all run date/time
validation is skipped and, on acceptance, the controller submits the batch job
immediately (no scheduling). This is the default state of the screen (both
fields start blank). Only the blank/blank combination produces an immediate
submission; any other combination must pass the run date/time rules (BR-012,
BR-013).
Source: SPM170.RPG lines 197-202 (skip branch); SPM170CL.CLP lines 55, 66-72.

### BR-012: The Run At Date Must Be Present, Valid, In Range, And Not In The Past
When the Run at Date is not zero/blank:
- if the Run at Date is zero/blank while a run time has been entered: "Invalid
  Run at Date entered.";
- it is converted (DAT505) from DDMMYYYY to a six-digit date plus century and
  must be a valid calendar date (program IDATE, format code 'SYS'); if invalid,
  "Invalid Run at Date entered.";
- it must be inside the allowed year range (DAT506); if out of range, the DAT506
  message is shown;
- it must not be before the current system date: the date is converted to
  year-month-day form with century (DATCHG) and compared with the current
  century and date; an earlier century, or the same century with an earlier day,
  is rejected with "Run at Date cannot be before Current Date."
Source: SPM170.RPG lines 206-262.

### BR-013: The Run At Time Must Be Present, In Range, And In The Future
When a Run at Date is present, the Run at Time (entered as a six-digit
HHMMSS value) must be present and is validated as follows:
- if the time is zero while a run date is present: "Run at Time can only be 0 if
  the Run at Date is blank.";
- it must not be negative and must not exceed 23:59:59, otherwise "Invalid Run
  at Time entered.";
- the staged code then derives minutes as (time DIV 100) and seconds as the full
  time value, rejecting each when greater than 59 ("Invalid Run at Time
  entered."). As written, the minute test value is the HHMM part and the second
  test value is the full HHMMSS part, so the only times that pass these checks
  are of the form 00:00:SS with SS 01-59 (00:00:00 is caught earlier by the
  zero check). Any time with a non-zero hour or minute (for example 09:00:00)
  fails. See Known Gaps -- this looks like a defect in the staged listing; the
  exact production behaviour is "Unable to determine from source code.";
- if the run date equals the current system date, the run time must be later
  than the current system time; otherwise "Invalid Run at Time entered."
Source: SPM170.RPG lines 266-301.

### BR-014: On Acceptance The Selection Is Recorded And 'ACCEPT  ' Is Returned
When Cmd 07 (Accept Selections) is pressed and all validation has passed, the
program runs the selection-recording subroutine:
- single-school mode with a school number entered: the school mode is set to
  'Y' (specific school) and the selection is recorded in the work file using a
  write-if-absent pattern -- the program chains the work file on the school
  number and writes the record (school number, remaining fields zero/blank) only
  when no matching record exists; an existing record is left as it is;
- blank school: the school mode is set to 'N' (all authorised schools);
- multi-select mode: the mode was already set to 'Y' by the multi-select
  subfile, and the work file was already written by that subfile (which also
  removes rows for schools no longer selected); the subroutine does not alter
  it.
The program then returns the code 'ACCEPT  ' to the controller and ends.
Source: SPM170.RPG lines 305-310 (accept branch), 319-336 (WRTDTA subroutine).

### BR-015: The Batch Job Is Submitted To The Configured Queue With Four Parameters
On acceptance the controller:
1. looks up the batch job queue name: system option 8228 is fetched via program
   MENU16 (which chains the OPTIONS file on the option number and returns the
   record values by reference) and the returned alpha value (10 characters) is
   used as the job queue name;
2. converts the from date and to date to character form (both are YYYYMMDD,
   eight digits);
3. submits the batch job: SBMJOB CMD(CALL PGM(SPM171JQ) PARM(<from date> <to
   date> <school mode> <work-file member name>)) JOB(SPM171JQ)
   JOBQ(<queue from option 8228>);
   - when the run at date is non-zero, the job is additionally scheduled with
     SCDDATE (run date, six digits) and SCDTIME (run time, six digits);
   - otherwise the job is submitted immediately to the queue.
The school mode parameter is 'Y' when a specific school or a multi-school
selection was made (the detail is in the named work-file member) and 'N' when
all authorised schools are to be processed. The batch program SPM171JQ itself is
not staged; the content, layout, and email delivery of the CSV it produces are
"Unable to determine from source code."
Source: SPM170CL.CLP lines 47-72.

### BR-016: The Immediate Path Loops For Further Runs
After an immediate submission the controller calls MSGJOBQ for the job status,
clears all file overrides, and jumps back to the start label: a new work-file
member is reserved, SPM170 is run again with fresh (zeroed) parameters, and the
user sees the selection screen again. The user can therefore submit several
download runs in one session. The scheduled path does not loop: it calls
MSGJOBQ and ends the program.
Source: SPM170CL.CLP lines 55-72 (IMMED1 loop), 32-37 (start label).

### BR-017: On Cancel The Reserved Work-File Member Is Deleted
Cmd 01 (Return) at any point before acceptance sets the returned code to
'CANCEL  ' and ends SPM170. The controller then deletes the work-file member
reserved for that run (program ZAPMBR on WRKDLC) and ends. Members created for
runs already accepted earlier in the session are not deleted by the controller
(the batch jobs need them); whether the batch job deletes its own member is
"Unable to determine from source code."
Source: SPM170.RPG lines 72-75 (CANCEL code); SPM170CL.CLP lines 39-41, 74.

### BR-018: Validation Failures Re-Display The Screen With The Error On The Error Line
Every validation failure copies the corresponding message from the program's
message table (messages 01-16, section 10) into the screen error line (row 21),
sets the field-highlight condition for the offending field (school number, date
from, date to, run at date, or run at time), and re-displays the screen. At the
start of every screen pass the error line is blanked and the highlight
conditions are cleared, so the user corrects the input and retries. The employee
record and email checks (BR-003, BR-004) are repeated on every screen pass as
well.
Source: SPM170.RPG lines 68-70 (clear + blank), and the SETON points at lines
80-88, 117-148, 154-190, 207-300; SPM170FM.DSPF lines 84 (error line), 39-45,
53-63, 73-80 (field conditions).

### BR-019: The Screen Title And Control String Come From The Menu Control File
On start-up the program opens, chains, and closes the menu control file
(MENUCTL). The screen's centre-title and control-string display fields share
their names with menu control fields (CTLCTR, CTLSCR), so a successful chain
fills the screen title area from the file. The chain is keyed by a two-field key
list that holds zero values at that point, and the staged menu control
definition does not show a key, so whether the chain finds a record is "Unable
to determine from source code"; the chain error condition is ignored either
way, and the title fields simply remain blank on failure.
Source: SPM170.RPG lines 36-42; SPM170FM.DSPF lines 23 (CTLCTR), 86 (CTLSCR);
MENUCTL.pf (staged, fields CTLNAM/CTLCTR/CTLSHT/CTLSCR/CTLUS1-5, no key).

### BR-020: The Batch Job Is The Sole Delivery Mechanism
Nothing is printed or displayed as the download result by the interactive
program. The delivered artifact is a CSV file sent by email to the requesting
user, produced by the batch program SPM171JQ (hence the email-address gate in
BR-004). The selection screen states this explicitly: "Note: Receive Data in CSV
format thru email". The exact report content and the email mechanics are
"Unable to determine from source code." (SPM171JQ not staged).
Source: SPM170FM.DSPF lines 93-94 (screen note); SPM170CL.CLP lines 58-61, 66-69
(SPM171JQ submission).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S656 Reg Fee Details Download By Date] --> B[Controller SPM170CL]
    B --> C[Reserve work-file member: MBRGET, ADDMBR, OVRDBF WRKDLC]
    C --> D[Run SPM170 with blank parameters]
    D --> E[Check employee master record and email address]
    E --> F[Screen: School, Date From, Date To, Run at Date, Run at Time]
    F --> G{Employee record found and email present}
    G -- no --> H[Error 16 or 15 shown, re-display]
    H --> F
    G -- yes --> I{Cmd 01 Return}
    I -- yes --> J[Return CANCEL, controller deletes member, end]
    I -- no --> K{Cmd 02 Multi School}
    K -- yes --> L[SST632 school multi-select subfile]
    L --> M[Mode Y if schools selected, N otherwise]
    M --> N
    K -- no --> N{School number entered}
    N -- no --> O[Mode N, all authorised schools]
    N -- yes --> P{School exists in TBLSTR}
    P -- no --> Q[Error 01, re-display]
    Q --> F
    P -- yes --> R{User authorised for school via SGM527}
    R -- no --> S[Error 02, re-display]
    S --> F
    R -- yes --> T[Mode Y, school name displayed]
    O --> U{Date From present, valid format, in year range}
    T --> U
    M --> U
    U -- no --> F
    U -- yes --> V{Date To present, valid format, in year range}
    V -- no --> F
    V -- yes --> W{Date From less than or equal to Date To}
    W -- no --> F
    W -- yes --> X{Run at Date and Run at Time both blank}
    X -- yes --> Y[Skip run date and time validation]
    X -- no --> Z{Run date and time valid and not in the past}
    Z -- no --> F
    Z -- yes --> Y
    Y --> AA{Cmd 07 Accept Selections}
    AA -- no --> F
    AA -- yes --> AB[Record selection in work file, return ACCEPT]
    AB --> AC[Controller: job queue name from option 8228 via MENU16]
    AC --> AD{Run at Date non-zero}
    AD -- yes --> AE[Submit SPM171JQ scheduled with SCDDATE and SCDTIME]
    AD -- no --> AF[Submit SPM171JQ immediately]
    AE --> AG[Call MSGJOBQ for SPM171JQ status, end]
    AF --> AH[Call MSGJOBQ for SPM171JQ status]
    AH --> C
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Employee master record exists for the user (company + staff) | 16 |
| V02 | Employee master record carries a non-blank email address | 15 |
| V03 | Single-school mode: the school exists in the school table (TBLSTR) | 01 |
| V04 | Single-school mode: the user is authorised for the school (SGM527) | 02 |
| V05 | Date From must not be zero/blank | 05 |
| V06 | Date From must be a valid DDMMYYYY calendar date | 06 |
| V07 | Date From must be inside the allowed year range | DAT506 message ("Year MUST be within ...") |
| V08 | Date To must not be zero/blank | 07 |
| V09 | Date To must be a valid DDMMYYYY calendar date | 08 |
| V10 | Date To must be inside the allowed year range | DAT506 message |
| V11 | Date From must be less than or equal to Date To | 09 |
| V12 | Run at Date: present when a run time is entered; valid calendar date | 11 |
| V13 | Run at Date must be inside the allowed year range | DAT506 message |
| V14 | Run at Date must not be before the current system date | 12 |
| V15 | Run at Time: must be present when the run date is entered | 13 |
| V16 | Run at Time must be in range 00:00:00-23:59:59 (plus the staged minute/second checks, see BR-013) | 14 |
| V17 | If the Run at Date is today, the Run at Time must be after the current system time | 14 |

## 7. Data Entities

Business names; physical file names in parentheses:

- Menu Control (MENUCTL) -- screen title and control string (chained at
  start-up)
- User Menu Preference (MENUPRF) -- staff number for the signed-in user profile
- General Ledger Control (GLCNTL) -- the user's company number (first record)
- Employee Master (SYSEMP) -- employee record and email address (chain key:
  company number + staff number); file definition not staged
- School Master (TBLSTR) -- school number and name; existence and name lookup
- School Selection Work File (WRKDLC) -- per-run work-file member holding the
  selected school(s); members created and deleted by ADDMBR/ZAPMBR
- Work-File Name Counter (MBRROLL) -- next available member name (used by
  MBRGET); file definition not staged
- System Options (OPTIONS) -- option 8228: batch job queue name (read by MENU16)
- System Option Year Range (OPTIONX) -- options 9911 (from year) and 9912 (to
  year) for date validation (read by DAT506); file definition not staged
- Download Run Request (in-session screen data) -- date from, date to, school
  mode, run at date, run at time
- Batch Download Job (SPM171JQ on the job queue) -- the submitted job;
  parameters: from date, to date, school mode, work-file member name
- CSV Email Delivery (output of SPM171JQ, not staged) -- the CSV file emailed
  to the requester

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SPM170 | SPM170CL | Main program (this module) | Available (staged) |
| MBRGET | SPM170CL | Next available work-file member name (MBRROLL counter) | Available (staged, real content) |
| ADDMBR | SPM170CL | Add the work-file member to WRKDLC (ADDPFM with retry) | Available (staged, real content) |
| ZAPMBR | SPM170CL | Delete the work-file member on cancel (RMVM with retry) | Available (staged, real content) |
| MENU16 | SPM170CL | Look up menu option 8228 (job queue name) from the OPTIONS file | Available (staged, real content) |
| SPM171JQ | SPM170CL (via SBMJOB) | Batch extraction and CSV email of registration fee details | Not found |
| MSGJOBQ | SPM170CL | Job-queue status message display (parameter 'SPM171JQ') | Available (CTLSRC) |
| SST632 | SPM170 | School multi-selection subfile (Cmd 02); writes selections to WRKDLC | Available (staged, real content) |
| SGM527 | SPM170 | School access authority check (staff number + school code) | Available (staged, real content) |
| DAT507 | SPM170 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| SGM525 | SPM170 | Validate DDMMYYYY calendar date (returns Y when invalid) | Available (staged, real content) |
| DAT506 | SPM170 | Validate date within allowed year range (OPTIONX 9911/9912) | Available (staged, real content) |
| DAT505 | SPM170 | Convert DDMMYYYY to six-digit date plus century | Available (staged, real content) |
| IDATE | SPM170 | Validate six-digit date (format 'SYS') | Available (staged, real content) |
| DATCHG | SPM170 | Date format conversion (SYS to YMD with century) | Not found (staged stub only) |
| DATGET | SPM170 | Retrieve current system date | Not found (staged stub only) |
| DATE10 | SPM170 | System date with century (DDMMYYYY) | Available (CTLSRC) |

### Database Files Used

| File | Use in this module |
|---|---|
| SPM170FM | Display (record SCRN1, selection screen) |
| MENUCTL | Read (chained at start-up for title/control string; chain key not traceable) |
| MENUPRF | Read (chained on signed-in user profile -- staff number) |
| GLCNTL | Read (first record -- company number) |
| SYSEMP | Read (chained on company + staff -- record existence, email address); definition not staged |
| TBLSTR | Read (chained -- school existence and name) |
| WRKDLC | Update (per-run work-file member; members managed by ADDMBR/ZAPMBR) |
| OPTIONS | Read (by MENU16 -- option 8228 job queue name) |
| OPTIONX | Read (by DAT506 -- year range options 9911/9912); definition not staged |
| MBRROLL | Read/Update (by MBRGET -- member name counter); definition not staged |

## 9. Security and Authorization

- Entry authorisation: **none in the controller.** SPM170CL contains no SGM580,
  GETUSR, or other user-group check (flagged as a deviation from the system
  standard). Entry access is enforced by the calling menu and by IBM i object
  authority.
- School-level authorisation: the RPG program calls SGM527 (staff number +
  school code) for a single-school selection; a result other than 'Y' is
  rejected with error 02. SGM527 returns 'Y' when a user/school authority
  record (SCHUAL) exists for the staff number and school code. Its staged
  listing additionally contains a sales-team/staff (MKTSLP) loop with an
  active-school (TBLSTX) chain; parts of that section are C*-commented, several
  remaining lines carry '|' marks in columns 1-5 (change markers, which do not
  disable a line under the strict fixed-format rule), and the program's own
  change note "Only Check TBLSTX since only chk access auth" (16/10/14) points
  to a TBLSTX-focused follow-on check; the effective behaviour of that section
  is "Unable to determine from source code." In
  multi-select mode the per-school filtering is performed inside SST632 through
  an active-school (TBLSTX) chain and a call to SGM527; the older SCHUAL file
  declaration and SCHUAL chain in SST632 are commented out, and several of the
  filter/call lines carry '|' change markers, so the exact active filter is
  "Unable to determine from source code." In
  all-authorised-schools mode (blank
  school) no per-school check is made by the staged interactive code; the scope
  of the batch job in that mode is "Unable to determine from source code."
  (SPM171JQ not staged).
- Prerequisite records: an employee master record (SYSEMP) must exist for the
  user (error 16) and must carry a non-blank email address (error 15), because
  the result is delivered by email.
- The signed-in user profile is obtained from the system window (I-spec on the
  SDS window) and used to chain the user menu preference file for the staff
  number; if the preference record is missing the staff number is zero and the
  employee check fails.

## 10. Error Messages

Messages as defined in the program's message table (the table declares 17
messages of 60 characters; 16 are listed, message 17 is absent):

| # | Text |
|---|---|
| 01 | School selected does not exist. |
| 02 | You are not authorised to access this school. |
| 03 | At least one report must be selected. |
| 04 | Please use 'X' only |
| 05 | Date from must not be blank ! |
| 06 | Date from must be in DDMMYYYY format. |
| 07 | Date to must not be blank ! |
| 08 | Date to must be in DDMMYYYY format. |
| 09 | Date from must be <= date to. |
| 10 | Please enter 'Y' or 'N'. |
| 11 | Invalid Run at Date entered. |
| 12 | Run at Date cannot be before Current Date. |
| 13 | Run at Time can only be 0 if the Run at Date is blank. |
| 14 | Invalid Run at Time entered. |
| 15 | You do not have email address,not allow to process. |
| 16 | You do not have employee master record. |

Messages 03, 04, and 10 are declared but not referenced by any code in the
staged listing (leftover messages). In addition, the date range utility DAT506
(staged) supplies: "Year MUST be within <from> and <to>." (from/to filled from
system options 9911/9912), written directly to the screen error line.

The school name line uses a separate three-message table: "(Blank = all)",
"(Blank = all authorised schools)", "Multi-selected". Message 1 is not used by
the staged code; message 2 is the default and the blank-school text, and
message 3 is shown in multi-select mode.

## 11. Known Gaps and Business Risks

- **SPM171JQ (batch extraction/email program) is not staged.** The content,
  layout, scope, and email mechanics of the CSV download are "Unable to
  determine from source code."
- **No controller-level authorisation (BR-001).** Deviation from the standard
  SGM580 gate; entry is controlled by the menu and object authority only.
- **The employee/email preconditions can only be cleared outside this module.**
  Errors 15 and 16 are re-checked on every screen pass; when they fire the
  screen simply re-displays with the error, so the user cannot correct the
  underlying data from within the module. The only exit is Cmd 01 (Return),
  which cancels the run -- effectively a soft lock for users with a missing
  employee record or a blank email address.
- **Work file is a shared multi-purpose file.** WRKDLC is used by several
  modules for different purposes; the staged JDA definition (WRKDLC.pf,
  "Delivery Charge Work File") keys on store number + department number and
  carries charge amount fields. SPM170 and SST632 use only the store/school
  number field and leave the rest zero/blank. What the batch job reads back from
  the member is "Unable to determine from source code." (SPM171JQ not staged).
- **File definitions not staged.** SYSEMP (employee master), MKTSLP (sales
  team/staff), TBLSTX (school status/active flag), OPTIONX (year range options)
  and MBRROLL (member name counter) have no staged file definition; their exact
  fields are "Unable to determine from source code."
- **Work-file and school-table staged definitions differ from how the code
  uses them.** The staged TBLSTR definition is the JDA "MMS Store Table" keyed
  on school number only, while the code chains it with a two-field key list
  (staff number, store/school number); whether the production school table
  carries that key, and how OPM matches the key lists, is "Unable to determine
  from source code." (The same two-field key list is also defined in the staged SST632 source, but there its only chained use is retired in the staged listing: SST632 reads the school table sequentially and delegates the authority check to SGM527.)
- **Run time validation logic appears defective in the staged listing
  (BR-013).** The minutes test computes (time DIV 100), i.e. the HHMM part, and
  rejects it when greater than 59; the seconds test assigns the full HHMMSS
  value and rejects it when greater than 59. As written, only times of the form
  00:00:01 to 00:00:59 pass, so scheduling a download for a normal clock time
  (for example 09:00:00) would be rejected with "Invalid Run at Time entered."
  The expected logic (MOD 100 extractions) is not present; the exact production
  behaviour is "Unable to determine from source code."
- **DATGET and DATCHG are staged only as 3-line stubs.** DATGET presumably
  returns the system date and DATCHG converts between date formats; their exact
  behaviour and the 'SYS' six-digit layout are "Unable to determine from source
  code." IDATE validates the run date with format code 'SYS', but the value it
  receives was produced by DAT505 in DDMMYY form; whether 'SYS' denotes DDMMYY
  or another layout cannot be confirmed.
- **The MENUCTL chain key is not traceable (BR-019)** and its chain error is
  ignored; the screen title fields may be blank if the chain fails.
- **Menu option 8228 (job queue name) is data-driven.** If the option record is
  missing, MENU16 leaves the alpha value blank and SBMJOB receives a blank job
  queue name. Neither the MENU16 lookup nor the SBMJOB submission has an error
  check; a queue failure is silent apart from what MSGJOBQ subsequently shows.
- **Work-file member lifecycle.** Members of accepted runs are not deleted by
  the controller (only the member of a cancelled run is). Whether SPM171JQ
  deletes its own member after completion is "Unable to determine from source
  code."; if not, members accumulate in WRKDLC.
- **Leftover definitions.** Error messages 03/04/10 and DSC message 1 are
  declared but unused; control function 04 is defined in the display file but
  no Cmd 04 handling exists in the program; the I-spec window fields (user
  date/time string fragments) and the current-YYYYMM value computed in
  initialisation are never referenced; indicator 23 is reset but never set. The
  display file TEXT reads "Event performance reporting selection screen", which
  does not match this module (copy artifact).
- **Commented-out / retired code.** The RPG contains zero column 7 '-' lines,
  so there is no commented-out (retired) RPG code. The 96 column 7 '*' lines
  are descriptive comments only (program header, section banners, and inline
  notes such as "Cmd 01 = Return", "Cmd 02 = Select school", "Multi-Select
  School", "Check employee master rec", "Validate entered data", "Validate
  date from & date to", "to skip validation if run at date & time are zero",
  "to validate run at date", "to validate run at date year", "to validate run
  at date <= current date", "To validate run at time", and the WRTDTA / CHKSTR
  / INIT subroutine banners). The final block (lines 409-429) is the E-table
  for the screen message fields: the "** DSC" and "** ERR" lines are the
  structural markers of the E-table section (not commented-out code), followed
  by the three school-name-line messages and the sixteen error messages listed
  in section 10. The CLP contains one commented-out statement: line 43,
  `/* GOTO INTERACT */` -- a retired branch to an INTERACT label that no longer
  exists in the controller (no INTERACT label is defined anywhere in the
  staged CLP). The remaining CLP comments are the header banner (lines 1-8) and
  the section note "RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ"
  (line 45); no other retired CL statements are present.

## 12. Considerations for Modernisation

- Add the standard SGM580 (or GETUSR) authorisation gate to the controller, as
  used by the rest of the system.
- Fix or confirm the run time validation (BR-013): extract minutes and seconds
  with MOD 100 so that normal clock times (for example 09:00:00) are accepted,
  or remove the broken checks and rely on the range check alone.
- Stage and confirm the DDS for SYSEMP, TBLSTR (the production school table),
  TBLSTX, MKTSLP, OPTIONX and MBRROLL; replace the stubbed DATGET/DATCHG with
  one dated date utility so the 'SYS' format is defined in a single place.
- Add error handling around the MENU16 lookup and the SBMJOB submission, and
  show the user a clear failure message when the job cannot be queued.
- Define the work-file member lifecycle end to end (deletion after the batch
  job completes) to avoid member accumulation in WRKDLC; consider replacing the
  shared multi-purpose work file with a module-specific selection object.
- Provide a user-facing escape or clear instruction for the employee/email
  preconditions (currently a re-display loop with only Cmd 01 as exit).
- Remove the leftover messages, fields, indicators and the unused CF04, and
  correct the display file TEXT to describe this module.
- Bringing SPM171JQ under the same documentation standard (once its source is
  staged) would complete the module specification.

## 9. User Stories
# Reg Fee Details Download By Date
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document
This document lists the business user stories for the Reg Fee Details Download
By Date module (S656). The module is a download-request facility: the user
selects the school scope and the from/to date range for school registration fee
details, optionally schedules the run, and the system validates the request,
records the selection, and submits a background batch job that delivers the
result as a CSV file by email to the requesting user.

## Metadata
| Item | Value |
|---|---|
| Module | S656 -- Reg Fee Details Download By Date |
| Primary Program | SPM170 (selection screen RPG) |
| Controller | SPM170CL (CL) |
| Menu | S656 -- Reg Fee Details Download By Date |
| Access Level | Enforced by the calling menu + IBM i object authority (no controller auth call, flagged deviation); school-level access checked in-RPG via SGM527 |
| Source Files | SPM170CL.CLP, SPM170.RPG, SPM170FM.DSPF |

## Story Map Overview
| Epic | Stories |
|---|---|
| Epic 1: Verify who is requesting | US-001 |
| Epic 2: Choose the school scope | US-002, US-003 |
| Epic 3: Define the download request | US-004, US-005 |
| Epic 4: Submit and control the run | US-006, US-007, US-008 |

## How to Access This Module
Select menu S656 -- Reg Fee Details Download By Date. The selection screen
(SCRN1) opens with the title "Sch Reg Fee Details Download By - Date" and the
note "Note: Receive Data in CSV format thru email". The user enters the school
(one number, blank for all authorised schools, or Cmd 02 for the multi-school
selector), the Date From and Date To (dd/mm/yyyy), and optionally a Run at Date
and Run at Time to schedule the run, then presses Cmd 07 (Accept Selections).
Cmd 01 (Return) cancels the run.

## Epic 1: Verify who is requesting

### US-001 | Have my prerequisite records verified before the module runs
As a school administration user,
I want the system to confirm that my employee master record exists and that it
carries my email address, before the module lets me run a download,
So that the CSV result can be delivered to me by email and requests from
unregistered users are stopped early.

Acceptance Criteria:
- On start-up (and on every screen pass), the system checks the employee master
  record for my company number and staff number; if it is missing, the screen
  shows "You do not have employee master record." and no run can proceed.
- If my employee record has a blank email address, the screen shows "You do not
  have email address,not allow to process." and no run can proceed.
- My staff number is taken from my user menu preference record; if that record
  is missing, the employee check fails.
- The delivery destination is my email address, as stated on the screen note
  "Note: Receive Data in CSV format thru email".

## Epic 2: Choose the school scope

### US-002 | Have my school access checked when I pick a specific school
As a school administration user,
I want the system to verify that the school I type exists and that I am
authorised for it,
So that I can only request registration fee details for schools I may access.

Acceptance Criteria:
- If I enter a school number that does not exist in the school table, the
  screen shows "School selected does not exist." and I must correct the entry.
- If I am not authorised for the entered school, the screen shows "You are not
  authorised to access this school." and I must correct the entry.
- On success the school name is displayed on the school name line.
- In multi-school mode the per-school authorisation is applied by the
  multi-school selector itself from its staged source (Business Rules Wiki
  BR-007).

### US-003 | Choose one school, all authorised schools, or several schools
As a school administration user,
I want to limit the download to one school, to all schools I am authorised
for, or to several schools chosen at once,
So that the CSV covers exactly the registration activity I need.

Acceptance Criteria:
- Entering a three-digit school number selects that single school.
- Leaving the school number blank selects all authorised schools; the name line
  shows "(Blank = all authorised schools)".
- Cmd 02 opens the multi-school selector; when at least one school is selected
  the name line shows "Multi-selected", the school number field is protected
  and hidden from further key-in, and the selection is stored in the run's
  work-file member.
- If the multi-school selector returns no selection, the screen falls back to
  all-authorised-schools mode.

## Epic 3: Define the download request

### US-004 | State the from/to date range and have it validated
As a school administration user,
I want to enter a Date From and a Date To in dd/mm/yyyy and have both validated,
So that the CSV contains registration fee details for exactly the period I
asked for.

Acceptance Criteria:
- A blank Date From is rejected with "Date from must not be blank !"; a blank
  Date To is rejected with "Date to must not be blank !".
- A date that is not a valid dd/mm/yyyy calendar date is rejected with "Date
  from must be in DDMMYYYY format." or "Date to must be in DDMMYYYY format.".
- A date outside the system's allowed year range is rejected with the date
  range utility's message "Year MUST be within <from> and <to>.".
- A Date From later than the Date To is rejected with "Date from must be <=
  date to.".
- Both dates, converted to yyyymmdd form, are passed to the batch job.

### US-005 | Schedule the download for a later date and time
As a school administration user,
I want to optionally enter a Run at Date and a Run at Time,
So that the CSV download job runs at a chosen later moment instead of
immediately.

Acceptance Criteria:
- Leaving both run fields blank runs the job immediately (the default).
- A run time without a run date is rejected with "Invalid Run at Date
  entered."; a run date with a zero run time is rejected with "Run at Time can
  only be 0 if the Run at Date is blank.".
- An invalid or out-of-range run date is rejected with "Invalid Run at Date
  entered." or the year-range message.
- A run date earlier than the current system date is rejected with "Run at Date
  cannot be before Current Date.".
- An out-of-range run time is rejected with "Invalid Run at Time entered."; if
  the run date is today, the run time must be later than the current system
  time. (See the Business Rules Wiki, BR-013, for an observed defect in the
  staged minute/second checks.)
- When scheduled, the controller submits the job with the run date and time
  (SCDDATE/SCDTIME) to the configured job queue.

## Epic 4: Submit and control the run

### US-006 | Submit the download and see the job-queue confirmation
As a school administration user,
I want to press Accept Selections and see the status of the submitted job,
So that I know my download request has been queued and I can expect the CSV by
email.

Acceptance Criteria:
- On Cmd 07 with all entries valid, the selection is recorded (school scope in
  the run's work-file member where applicable) and the program returns
  'ACCEPT  ' to the controller.
- The controller looks up the batch job queue name from system option 8228 and
  submits the batch job SPM171JQ with the from date, to date, school mode, and
  work-file member name.
- The controller then displays the job-queue status message for SPM171JQ
  (program MSGJOBQ).
- The result itself (a CSV file) arrives by email; the interactive screen
  shows no report data.

### US-007 | Submit several downloads in one session
As a school administration user,
I want to request another download after an immediate one without leaving the
module,
So that I can queue a series of date-range extracts in a single sign-on.

Acceptance Criteria:
- After an immediate (unscheduled) submission, the controller clears the file
  overrides, reserves a fresh work-file member, and re-displays the selection
  screen.
- Each submission in the session uses its own work-file member, so selections
  do not mix between runs.
- A scheduled (run-at-date) submission ends the controller instead; further
  runs require a new menu entry.

### US-008 | Cancel out without leaving a stray work-file member
As a school administration user,
I want to press Return at any point to cancel the run,
So that no unused work-file member is left behind from my session.

Acceptance Criteria:
- Cmd 01 (Return) returns 'CANCEL  ' to the controller.
- The controller deletes the work-file member reserved for the cancelled run
  (program ZAPMBR) and ends.
- Members belonging to runs already accepted earlier in the session are kept
  (the batch jobs need them).

## Known Gaps and Business Risks
- The batch job program (SPM171JQ) is not staged; the exact content, layout,
  scope and email delivery of the CSV download are Unable to determine from
  source code.
- There is no controller-level authorisation call (deviation); entry is
  controlled by the calling menu and IBM i object authority only.
- The employee record and email address preconditions (US-001) cannot be
  corrected from within the module; when they fail the screen re-displays with
  the error and Cmd 01 (cancel) is the only exit.
- The staged run-time validation appears defective (Business Rules Wiki
  BR-013); the production behaviour is Unable to determine from source code.
- The work-file members of accepted runs are not deleted by the controller;
  whether the batch job deletes its own member is Unable to determine from
  source code.

## Considerations for Modernisation
- Add the standard controller-level authorisation gate used by the rest of the
  system.
- Add error handling around the job-queue lookup and submission with a clear
  user-facing failure message.
- Provide a self-service path or clear instruction for users failing the
  employee/email preconditions.
- Define the work-file member lifecycle end to end (deletion after the batch
  job completes) and consider a module-specific selection object instead of the
  shared multi-purpose work file.

## 9A. Embedded ERD (Business View)
# Reg Fee Details Download By Date
## Entity Relationship Diagram (Business View)
> **Module:** Reg Fee Details Download By Date (SPM170CL / SPM170)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPM170FM, WRKDLC, SYSEMP, GLCNTL, MENUPRF, MENUCTL, TBLSTR, OPTIONS, OPTIONX, MBRROLL, SCHUAL, TBLSTX, MKTSLP
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026
---

## Table of Contents
1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview
| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Employee Master | SYSEMP | Company number + staff number (as chained) | Prerequisite: the requester must have an employee record (definition not staged) |
| User Menu Preference | MENUPRF | User profile | Supplies the requester's staff number (and default company) |
| General Ledger Control | GLCNTL | Company number | Supplies the company number used to chain the employee record |
| School Master | TBLSTR | School number (staged JDA definition) | Existence and name lookup for a single-school selection |
| School Status | TBLSTX | School number (as used) | Active-school flag; referenced by change-marked, partly C*-commented filter chains in the staged SGM527/SST632 source (definition not staged) |
| User School Access | SCHUAL | User number + school code | Per-school authorisation record consulted by SGM527 (the SST632 declaration/chain of it is commented out in the staged listing) |
| Sales Team Staff | MKTSLP | User number (as used) | Referenced by the change-marked sales-team loop in the staged SGM527 source (mix of C*-commented and '|' change-marked lines; definition not staged) |
| School Selection Work File | WRKDLC | Store number + department number (staged JDA definition) | Per-run member holding the selected school(s) for the batch job |
| Work File Counter | MBRROLL | Member name (as used) | Next available work-file member name (used by MBRGET; definition not staged) |
| Menu Control | MENUCTL | (no key in staged definition) | Screen title and control string at start-up |
| System Options | OPTIONS | Option number | Option 8228: batch job queue name (read by MENU16) |
| Option Year Range | OPTIONX | Option number (9911/9912) | Allowed from/to year for date validation (read by DAT506; definition not staged) |
| Download Run Request | (in-session) | n/a | The on-screen request: date range, school scope, run date/time |
| Batch Download Job | SPM171JQ (job) | n/a | The submitted batch job that extracts and emails the CSV (not staged) |

## 2. ERD Diagrams

### Figure 4 -- ERD (Business View)
> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| USER_MENU_PREFERENCE : "has"
    GENERAL_LEDGER_CONTROL ||--o| EMPLOYEE_MASTER : "company of"
    USER_MENU_PREFERENCE ||--o| EMPLOYEE_MASTER : "supplies staff number"
    EMPLOYEE_MASTER ||--o{ DOWNLOAD_RUN_REQUEST : "requests"
    DOWNLOAD_RUN_REQUEST ||--|| BATCH_DOWNLOAD_JOB : "submits"
    OPTION_YEAR_RANGE ||--o| DOWNLOAD_RUN_REQUEST : "bounds dates of"
    MENU_CONTROL ||--o| DOWNLOAD_RUN_REQUEST : "titles screen for"
    SCHOOL_MASTER ||--o{ SCHOOL_SELECTION_WORK_FILE : "selected in"
    SCHOOL_STATUS ||--|| SCHOOL_MASTER : "flags"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_MASTER : "grants access to"
    USER_SCHOOL_ACCESS }o--|| USER : "granted to"
    SALES_TEAM_STAFF }o--|| USER : "member of"
    WORK_FILE_COUNTER ||--o{ SCHOOL_SELECTION_WORK_FILE : "names members of"
    SYSTEM_OPTIONS ||--o| BATCH_DOWNLOAD_JOB : "configures queue of"
```

## 3. Entity Definitions

### 3.1 Employee Master (SYSEMP)
File definition not staged; fields below are those referenced by the source.
| Field | Type | Business meaning |
|---|---|---|
| Company number | numeric 3 | Key field 1 (from General Ledger Control first record) |
| Staff number | numeric 5 | Key field 2 (from User Menu Preference) |
| Email address | alpha (EMPMAL) | Must be non-blank; delivery address for the CSV |

### 3.2 User Menu Preference (MENUPRF)
| Field | Type | Business meaning |
|---|---|---|
| User profile (MENPRF) | char 10 | Key: signed-in user profile |
| Default menu (MENDEF) | char 6 | Default menu for the user |
| Default job description (MENJBD) | char 10 | Default job description |
| Override output queue (MENPRQ) | char 10 | Output queue override |
| Override job queue (MENUJQ) | char 10 | Job queue override |
| Default G/L company (MENCMP) | numeric 3 | Default general ledger company |
| User number (MENUSR) | numeric 5 | Staff number used to chain the employee record |

### 3.3 General Ledger Control (GLCNTL)
| Field | Type | Business meaning |
|---|---|---|
| Company number (GLCMP#) | numeric 3 | Key: company number |
| Company name (GLCNAM) | char 30 | Company name |
| (remaining fields) | various | Financial control fields (periods, dates, account numbers) -- not used by this module |

### 3.4 School Master (TBLSTR)
Staged JDA definition ("MMS Store Table"); see Key Design Notes.
| Field | Type | Business meaning |
|---|---|---|
| School number (STRNUM) | numeric 3 | Key: school/store number |
| School name (STRNAM) | char 30 | School name shown on the screen name line |
| Manager name (STMNGR) | char 20 | School manager name (used by the multi-select listing) |
| Short name (STSHRT) | char 8 | School short name |
| Region number (REGNUM) | numeric 3 | Region the school belongs to |
| (remaining fields) | various | Address, phone, service center and other store attributes -- not used by this module |

### 3.5 School Status (TBLSTX)
File definition not staged; fields below are those referenced by the source.
| Field | Type | Business meaning |
|---|---|---|
| School number | numeric 3 | School the status record belongs to |
| Active flag (STBSCI) | char 1 | 'Y' = school active; filters the multi-select list and the chain-authority check |

### 3.6 User School Access (SCHUAL)
| Field | Type | Business meaning |
|---|---|---|
| User number (SCHNUM) | numeric 5 | Key field 1: staff number |
| School code (STRNUM) | numeric 3 | Key field 2: school/store code |
| User access level (SCHALN) | numeric 1 | Access level for the user at the school |
| Default flag (SCHDFS) | char 1 | Default-school flag |

### 3.7 Sales Team Staff (MKTSLP)
File definition not staged; used by SGM527 for chain-authority checks.
| Field | Type | Business meaning |
|---|---|---|
| User number | numeric (as used) | Staff member of the sales team / staff group |
| Market type | char (as used) | 'C' etc. -- drives which schools a member has access to |

### 3.8 School Selection Work File (WRKDLC)
Staged JDA definition ("Delivery Charge Work File"); shared multi-purpose file.
| Field | Type | Business meaning |
|---|---|---|
| Store number (WSTORE) | numeric 3 | Key field 1: selected school number |
| Department number (WDEPT) | numeric 3 | Key field 2: department (zero for this module's writes) |
| Total charges (WCHARG) | numeric 9 2 | Charge amount (not used by this module) |
| Type D charges (WCAMTD) | numeric 9 2 | Charge amount (not used by this module) |
| Type T charges (WCAMTT) | numeric 9 2 | Charge amount (not used by this module) |
| Type O charges (WCAMTO) | numeric 9 2 | Charge amount (not used by this module) |

### 3.9 Work File Counter (MBRROLL)
File definition not staged; used by MBRGET.
| Field | Type | Business meaning |
|---|---|---|
| Member name | char (as used) | Key: fixed 'M' record |
| Counter | numeric (as used) | Last issued member number; incremented on each call |

### 3.10 Menu Control (MENUCTL)
| Field | Type | Business meaning |
|---|---|---|
| System name (CTLNAM) | char 40 | System name (not keyed in staged definition) |
| Centre title (CTLCTR) | char 40 | Screen centre title |
| Short name (CTLSHT) | char 10 | Short system name |
| Screen name (CTLSCR) | char 78 | Screen control string |
| Fastpath user 01-05 (CTLUS1-5) | char 10 each | Fast-path user entries |

### 3.11 System Options (OPTIONS)
| Field | Type | Business meaning |
|---|---|---|
| Option number (CTLQS#) | numeric 4 | Key: option number (8228 = batch job queue name for this module) |
| Description (CTLQDS) | char 60 | Option description |
| Status (CTLQST) | char 1 | Option status |
| Numeric value (CTLQNV) | numeric 10 3 | Numeric option value |
| Edit code (CTLQED) | char 1 | Edit code |
| Alpha value (CTLQAL) | char 10 | Alpha option value (the job queue name) |

### 3.12 Option Year Range (OPTIONX)
File definition not staged; fields below are those referenced by DAT506.
| Field | Type | Business meaning |
|---|---|---|
| Option number | numeric (9911 / 9912) | Key: 9911 = from year, 9912 = to year |
| Year value | numeric 4 (fixed position in the option value) | Allowed year for date validation |

### 3.13 Download Run Request (in-session)
| Field | Type | Business meaning |
|---|---|---|
| Date from | numeric 8 (DDMMYYYY on screen, YYYYMMDD passed) | Start of the registration fee detail period |
| Date to | numeric 8 (DDMMYYYY on screen, YYYYMMDD passed) | End of the period |
| School mode | char 1 | 'Y' = specific school(s) in the work file, 'N' = all authorised schools |
| Run at date | numeric 6 (+century) | Scheduled run date (blank = immediate) |
| Run at time | numeric 6 (HHMMSS) | Scheduled run time |

### 3.14 Batch Download Job (SPM171JQ)
| Field | Type | Business meaning |
|---|---|---|
| From date | char 8 (YYYYMMDD) | Job parameter 1 |
| To date | char 8 (YYYYMMDD) | Job parameter 2 |
| School mode | char 1 ('Y'/'N') | Job parameter 3 |
| Work-file member name | char 8 | Job parameter 4: the WRKDLC member holding the school selection |

## 4. Relationship Descriptions
- A signed-in User has at most one User Menu Preference record; it supplies the
  staff number that identifies the requester.
- The General Ledger Control company (first record) and the staff number
  together identify the Employee Master record; both must exist for the module
  to run, and the employee record must carry an email address.
- A Download Run Request is created by one Employee (requester) and references
  a date range bounded by the Option Year Range records (9911/9912) and one of
  three school scopes.
- Schools selected by the request are stored as rows of the School Selection
  Work File in a per-run member; the Work File Counter names the members.
- A School can appear in the work file only after passing existence (School
  Master) and, in multi-select mode, active-status (School Status) and
  authorisation (User School Access / Sales Team Staff) filters.
- A User School Access record grants one user access to one school; the school
  access check (SGM527) consults User School Access in its staged active code.
  The Sales Team Staff and School Status chain-authority sections in the staged
  SGM527/SST632 source mix C*-commented lines with '|' marks in columns 1-5
  (change markers, which do not disable a line under the strict fixed-format
  rule), so their effective role is Unable to determine from source code.
- The accepted request submits exactly one Batch Download Job; the System
  Options record 8228 names the job queue it is submitted to.

## 5. Key Design Notes
- The interactive program never reads the registration fee detail tables
  directly in the staged source; it only captures and validates the request
  scope. The batch job program (SPM171JQ, not staged) performs the actual
  extraction and the CSV email delivery.
- The school selection travels to the batch job through the WRKDLC work file
  plus a one-character school-mode parameter ('Y'/'N'), not through the
  program parameters alone.
- WRKDLC is a shared multi-purpose work file; the staged JDA definition
  ("Delivery Charge Work File") differs from this module's usage (only the
  store/school number field is meaningful here; department and charge fields
  are zero).
- The same staged JDA TBLSTR definition is keyed on school number only, while
  the code chains it with a two-field key list (staff number, school number);
  the production definition likely differs (see Known Gaps).
- All run parameters are passed between controller and program as fixed-format
  numeric fields (dates as eight-digit numerics, run time as six-digit
  HHMMSS).

## 6. Known Gaps and Migration Notes
- The exact fields of SYSEMP, TBLSTX, MKTSLP, OPTIONX and MBRROLL are Unable to
  determine from source code (file definitions not staged); the fields shown
  are inferred from how the staged programs reference them.
- The registration fee detail tables consumed by the batch job are not
  represented because SPM171JQ is not staged.
- Migration: the shared work file could be replaced by a module-specific
  selection object with an explicit member lifecycle; the authority lookups
  (User School Access / Sales Team Staff / School Status) could be unified into
  one service; the employee prerequisite could be enforced at sign-on rather
  than by a re-display loop.

## Diagram File Index
| Figure | File | Location in this doc |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Section 2 |

## Version History
| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for S656 |

## 10. Validation Rules
| # | Rule | Error shown |
|---|---|---|
| V01 | Employee master record exists for the user (company + staff) | 16 |
| V02 | Employee master record carries a non-blank email address | 15 |
| V03 | Single-school mode: the school exists in the school table (TBLSTR) | 01 |
| V04 | Single-school mode: the user is authorised for the school (SGM527) | 02 |
| V05 | Date From must not be zero/blank | 05 |
| V06 | Date From must be a valid DDMMYYYY calendar date | 06 |
| V07 | Date From must be inside the allowed year range | DAT506 message ("Year MUST be within ...") |
| V08 | Date To must not be zero/blank | 07 |
| V09 | Date To must be a valid DDMMYYYY calendar date | 08 |
| V10 | Date To must be inside the allowed year range | DAT506 message |
| V11 | Date From must be less than or equal to Date To | 09 |
| V12 | Run at Date: present when a run time is entered; valid calendar date | 11 |
| V13 | Run at Date must be inside the allowed year range | DAT506 message |
| V14 | Run at Date must not be before the current system date | 12 |
| V15 | Run at Time: must be present when the run date is entered | 13 |
| V16 | Run at Time must be in range 00:00:00-23:59:59 (plus the staged minute/second checks, see BR-013) | 14 |
| V17 | If the Run at Date is today, the Run at Time must be after the current system time | 14 |

## 11. Business Objects
- Download Run Request: the on-screen request (date from, date to, school
  scope, run at date/time) held in the program's input fields for the duration
  of one run.
- School Selection (work file member): one WRKDLC record per selected school
  (single school written by SPM170, multi-school written by SST632).
- Work-File Member Reservation: the per-run member name issued by MBRGET and
  created by ADDMBR, carried to the batch job as a parameter.
- Batch Download Job: the SPM171JQ job submitted to the configured queue
  (parameters: from date, to date, school mode, member name).
- Job Queue Configuration: system option 8228 (OPTIONS file) naming the batch
  job queue.
- Year Range Configuration: options 9911/9912 (OPTIONX file) bounding the
  allowed date years.
- Requester Context: signed-in user profile, staff number (MENUPRF), company
  number (GLCNTL), employee record and email (SYSEMP).

## 12. Database Analysis

### 12.1 School Selection Work File (WRKDLC)
Output file, keyed, append option (F spec: UF E K DISK A). Per-run member
reserved by the controller; the interactive program writes the single-school
selection (write-if-absent on the school number); SST632 writes/removes the
multi-school rows. Staged JDA definition ("Delivery Charge Work File"): key
WSTORE (3) + WDEPT (3); fields WCHARG, WCAMTD, WCAMTT, WCAMTO (9 2 charge
amounts). This module uses only the store/school number field; department and
charge fields are zero/blank.

### 12.2 Employee Master (SYSEMP)
Read-only, chained on company number + staff number. File definition not
staged. Used fields: the record's existence (error 16) and the email address
field (error 15 when blank).

### 12.3 General Ledger Control (GLCNTL)
Read-only, first record read (READ). Staged definition: key GLCMP# (3, company
number); company name and financial control fields. Only the company number is
used (zero when the file has no record).

### 12.4 User Menu Preference (MENUPRF)
Read-only, chained on the signed-in user profile (key MENPRF, 10). Staged
definition: MENDEF, MENJBD, MENPRQ, MENUJQ, MENCMP (3), MENUSR (5, user
number). Only MENUSR is used (zero when the record is absent).

### 12.5 Menu Control (MENUCTL)
Read-only, opened, chained (key not traceable from the staged source), and
closed at start-up; chain error ignored. Staged definition: CTLNAM (40),
CTLCTR (40), CTLSHT (10), CTLSCR (78), CTLUS1-5 (10 each); no key in the
staged definition. The screen's centre title and control string fields share
names with the file's fields (BR-019).

### 12.6 School Master (TBLSTR)
Read-only, chained. Staged JDA definition ("MMS Store Table"): key STRNUM (3);
STRNAM (30), STADD1-3, STZIP, STPHON, STSHRT (8), REGNUM (3), STMNGR (20) and
further store attributes. The code chains with a two-field key list (staff
number + school number); the production definition likely differs (see section
23.3).

### 12.7 System Options (OPTIONS)
Read by MENU16 (chained on option number). Staged definition: key CTLQS# (4);
CTLQDS (60), CTLQST (1), CTLQNV (10 3), CTLQED (1), CTLQAL (10). Option 8228's
alpha value (10) is the batch job queue name.

### 12.8 Option Year Range (OPTIONX)
Read by DAT506 (chained on 9911 and 9912; from-year and to-year read from
fixed positions of the option value). File definition not staged.

### 12.9 Work File Counter (MBRROLL)
Read/Update by MBRGET (chained on a fixed 'M' record; counter incremented and
written/updated). File definition not staged.

### 12.10 Selection Display File (SPM170FM)
Workstation display file (not a database file): one record format SCRN1;
fields and conditions in section 14.

### 12.11 ERD Diagram
> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| USER_MENU_PREFERENCE : "has"
    GENERAL_LEDGER_CONTROL ||--o| EMPLOYEE_MASTER : "company of"
    USER_MENU_PREFERENCE ||--o| EMPLOYEE_MASTER : "supplies staff number"
    EMPLOYEE_MASTER ||--o{ DOWNLOAD_RUN_REQUEST : "requests"
    DOWNLOAD_RUN_REQUEST ||--|| BATCH_DOWNLOAD_JOB : "submits"
    OPTION_YEAR_RANGE ||--o| DOWNLOAD_RUN_REQUEST : "bounds dates of"
    MENU_CONTROL ||--o| DOWNLOAD_RUN_REQUEST : "titles screen for"
    SCHOOL_MASTER ||--o{ SCHOOL_SELECTION_WORK_FILE : "selected in"
    SCHOOL_STATUS ||--|| SCHOOL_MASTER : "flags"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_MASTER : "grants access to"
    USER_SCHOOL_ACCESS }o--|| USER : "granted to"
    SALES_TEAM_STAFF }o--|| USER : "member of"
    WORK_FILE_COUNTER ||--o{ SCHOOL_SELECTION_WORK_FILE : "names members of"
    SYSTEM_OPTIONS ||--o| BATCH_DOWNLOAD_JOB : "configures queue of"
```

## 13. Data Flow
1. Menu -> SPM170CL: no parameters; the job environment supplies the signed-in
   user profile.
2. SPM170CL -> MBRGET/ADDMBR: member name issued and created on WRKDLC; OVRDBF
   binds the session to that member.
3. SPM170CL -> SPM170: date from, date to, school mode, run at date, run at
   time (all initially blank/zero); returned: the same fields plus the
   cancel/accept code.
4. SPM170 -> MENUPRF/GLCNTL/SYSEMP/MENUCTL: requester context and employee
   prerequisite checks (read-only).
5. SPM170 -> TBLSTR/SGM527/SST632: school scope validation and selection;
   SPM170/SST632 -> WRKDLC: school selection rows written to the run's member.
6. SPM170 -> date utilities: format conversion and validation results (no
   files used by the caller, except DAT506 -> OPTIONX and DATGET -> system
   date).
7. SPM170 -> SPM170CL: 'ACCEPT  ' or 'CANCEL  '.
8. SPM170CL -> MENU16 -> OPTIONS: job queue name (option 8228).
9. SPM170CL -> job queue: SPM171JQ job with from date, to date, school mode,
   member name (scheduled or immediate); MSGJOBQ displays the job status.
10. SPM171JQ (not staged) -> WRKDLC member (read) -> registration fee detail
    tables (read) -> CSV file by email to the requester.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection Screen (SPM170FM)
Display file control: 24 x 80, message line at row 24, KEEP, BLINK, PRINT
enabled, control functions CF01/CF02/CF04/CF07. Record format SCRN1.

| Position | Field | Type | Display | Business meaning / conditions |
|---|---|---|---|---|
| 1,20 | CTLCTR | char 40 | Output, reverse | Centre title, filled from the menu control file at start-up (BR-019) |
| 1,65 / 1,71 | (label) SCDATE | numeric 8 | Output, highlight | System date with century (DDMMYYYY), set by the INIT subroutine |
| 2,65 / 2,71 | (label) TIME | (system) | Output, underline | System time |
| 2,20 | (literal) | char | Output, reverse | "Sch Reg Fee Details Download By - Date" (module title) |
| 6,10 / 6,23 | WTRNUM | numeric 3 | Key-in, underline | School number (3 digits); blank = all authorised schools; hidden + protected when the multi-school mode is active; reverse + protected + cursor-positioned on the school validation error |
| 6,28 | WTRNAM | char 40 | Output, underline | School name line: "(Blank = all)" / "(Blank = all authorised schools)" / "Multi-selected" / school name |
| 9,10 / 9,30 | VFRDT | numeric 8 | Key-in, underline | Date From (DDMMYYYY); highlighted on date-from errors |
| 9,42 / 9,46 | VTODT | numeric 8 | Key-in, underline | Date To (DDMMYYYY); highlighted on date-to errors |
| 13,10 / 13,30 | WWRUND | numeric 8 | Key-in, underline | Run at Date (DDMMYYYY); highlighted on run-date errors; blank = immediate run |
| 14,10 / 14,30 | WRUNTM | numeric 6 | Key-in, underline | Run at Time (HHMMSS); highlighted on run-time errors |
| 18,10 | (literal) | char | Output, yellow | "Note: Receive Data in CSV format thru email" |
| 21,10 | ERROR | char 60 | Output, highlight | Validation/error message line (program message table, section 17) |
| 22,2 | CTLSCR | char 78 | Output | Screen control string, filled from the menu control file (BR-019) |
| 23,x | (literals) | char | Output | "Cmd 01 = Return", "Cmd 02 = Multi School", "Cmd 07 = Accept Selections" |

Note: the display file's own TEXT reads "Event performance reporting selection
screen" -- a copy artifact that does not match this module (see section 23.4).

## 15. Reports
The interactive program produces no print output. The module's delivered
artifact is a CSV file emailed to the requesting user, produced by the batch
job SPM171JQ (screen note: "Note: Receive Data in CSV format thru email").
SPM171JQ is not staged; its report content and layout are Unable to determine
from source code.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs
| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SPM170 | SPM170CL | Main program (this module) | Available (staged) |
| MBRGET | SPM170CL | Next available work-file member name (MBRROLL counter) | Available (staged, real content) |
| ADDMBR | SPM170CL | Add the work-file member to WRKDLC (ADDPFM with retry) | Available (staged, real content) |
| ZAPMBR | SPM170CL | Delete the work-file member on cancel (RMVM with retry) | Available (staged, real content) |
| MENU16 | SPM170CL | Look up menu option 8228 (job queue name) from the OPTIONS file | Available (staged, real content) |
| SPM171JQ | SPM170CL (via SBMJOB) | Batch extraction and CSV email of registration fee details | Not found |
| MSGJOBQ | SPM170CL | Job-queue status message display (parameter 'SPM171JQ') | Available (CTLSRC) |
| SST632 | SPM170 | School multi-selection subfile (Cmd 02); writes selections to WRKDLC | Available (staged, real content) |
| SGM527 | SPM170 | School access authority check (staff number + school code) | Available (staged, real content) |
| DAT507 | SPM170 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| SGM525 | SPM170 | Validate DDMMYYYY calendar date (returns Y when invalid) | Available (staged, real content) |
| DAT506 | SPM170 | Validate date within allowed year range (OPTIONX 9911/9912) | Available (staged, real content) |
| DAT505 | SPM170 | Convert DDMMYYYY to six-digit date plus century | Available (staged, real content) |
| IDATE | SPM170 | Validate six-digit date (format 'SYS') | Available (staged, real content) |
| DATCHG | SPM170 | Date format conversion (SYS to YMD with century) | Not found (staged stub only) |
| DATGET | SPM170 | Retrieve current system date | Not found (staged stub only) |
| DATE10 | SPM170 | System date with century (DDMMYYYY) | Available (CTLSRC) |

### 16.2 Display Files
| File | Used by | Record format | Availability |
|---|---|---|---|
| SPM170FM | SPM170 | SCRN1 (selection screen) | Available (staged in module) |
| SST632FM | SST632 | multi-school selector subfile | Available (staged, _SUBPROGRAMS) |

## 17. Error Handling
- Screen-level: every validation failure copies the message from the program
  E-table (ERR, 17 declared, 16 listed) into the 60-character error line
  (row 21), sets the field-highlight condition for the offending field, and
  re-displays the screen (section 10 lists all messages and triggers). The
  DAT506 year-range failure uses the utility's own 34-character message
  ("Year MUST be within <from> and <to>.") instead of a table message.
- Prerequisite failures (errors 15/16) re-display on every pass; the only exit
  is Cmd 01 (cancel).
- Controller-level: no error checking around the MBRGET/ADDMBR setup, the
  MENU16 option lookup, or the SBMJOB submission; a failed queue submission is
  visible only through the subsequent MSGJOBQ status display.
- The MENUCTL chain error is ignored (title fields simply stay blank on
  failure); the MENUPRF/GLCNTL/SYSEMP/TBLSTR chains are all checked.
- Messages 03, 04 and 10 are declared in the E-table but never referenced
  (leftover).

## 18. Security
- Entry authorisation: the controller (SPM170CL) contains no SGM580, GETUSR or
  other user-group check. This deviates from the standard SGM580 school-user
  gate of the system and is flagged as a deviation; entry access is enforced
  by the calling menu and by IBM i object authority.
- School-level authorisation: SPM170 calls SGM527 (staff number + school code)
  for single-school selections; a result other than 'Y' is rejected (error 02).
  SGM527 returns 'Y' when the user/school authority record (SCHUAL) exists; its
  sales-team (MKTSLP) / active-school (TBLSTX) section mixes C*-commented lines
  with '|' column 1-5 change markers that do not disable a line under the
  strict fixed-format rule (section 23.4). In multi-select mode SST632 filters
  the school list through an active-school (TBLSTX) chain and calls SGM527; its
  older SCHUAL file declaration and chain are commented out (section 23.4). In
  all-authorised-schools mode no per-school check is made by the staged
  interactive code.
- Prerequisite records: employee master record (error 16) and non-blank email
  address (error 15) gate the whole module because the result is delivered by
  email.
- The signed-in user profile is read from the system window (I-spec on the SDS
  window); no user name/password handling occurs in this module.

## 19. Program Call Hierarchy
> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu S656 Reg Fee Details Download By Date] --> CLP[SPM170CL]
    CLP --> MBRGET[MBRGET]
    CLP --> ADDMBR[ADDMBR]
    CLP --> RPG[SPM170]
    CLP --> MENU16[MENU16]
    CLP --> MSGJOBQ[MSGJOBQ]
    CLP --> ZAPMBR[ZAPMBR]
    CLP --> SBMJOB[SBMJOB to job queue]
    SBMJOB --> JQ[SPM171JQ batch job, not staged]
    RPG --> SST632[SST632]
    RPG --> SGM527[SGM527]
    RPG --> DAT507[DAT507]
    RPG --> SGM525[SGM525]
    RPG --> DAT506[DAT506]
    RPG --> DAT505[DAT505]
    RPG --> IDATE[IDATE]
    RPG --> DATCHG[DATCHG, staged stub]
    RPG --> DATGET[DATGET, staged stub]
    RPG --> DATE10[DATE10]
    IDATE --> DATCHG2[DATCHG, via IDATE]
    DAT506 --> OPTIONX[OPTIONX, not staged]
    MENU16 --> OPTIONS[OPTIONS file]
```

| Caller | Callee | Level |
|---|---|---|
| Menu S656 | SPM170CL | 0 |
| SPM170CL | MBRGET, ADDMBR, SPM170, MENU16, MSGJOBQ, ZAPMBR | 1 |
| SPM170CL | SPM171JQ (via SBMJOB, asynchronous) | 1 (job) |
| SPM170 | SST632, SGM527, DAT507, SGM525, DAT506, DAT505, IDATE, DATCHG, DATGET, DATE10 | 2 |
| IDATE | DATCHG | 3 |
| MENU16 | (chains OPTIONS) | 2 (file) |
| DAT506 | (chains OPTIONX) | 3 (file) |

## 20. Component Dependency Diagram
> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SPM170CL controller] --> RPG[SPM170 selection program]
    CLP --> MBRU[MBRGET member counter]
    CLP --> ADDU[ADDMBR member add]
    CLP --> ZAPU[ZAPMBR member delete]
    CLP --> MEN16U[MENU16 option lookup]
    CLP --> MSGU[MSGJOBQ status display]
    CLP --> JOB[SPM171JQ batch job, not staged]
    RPG --> SST[SST632 multi-school selector]
    RPG --> AUTH[SGM527 school authority]
    RPG --> DATEU[Date utilities DAT507 SGM525 DAT506 DAT505 IDATE DATCHG DATGET DATE10]
    CLP --> F1[OPTIONS via MENU16, MBRROLL via MBRGET]
    RPG --> F2[WRKDLC TBLSTR SYSEMP GLCNTL MENUPRF MENUCTL]
    SST --> F3[WRKDLC TBLSTR TBLSTX SCHUAL MENUPRF MENUCTL]
    JOB --> F4[WRKDLC member plus registration fee tables, not staged]
```

## 21. Logical Architecture
- Synchronous tier (user session): menu -> CL controller -> RPG screen
  program -> utility programs and file chains. The user session never touches
  the registration fee detail tables.
- Asynchronous tier (batch): the configured job queue runs SPM171JQ, which
  reads the work-file member and the registration fee detail tables and emails
  the CSV to the requester.
- Configuration tier: OPTIONS (option 8228 job queue name), OPTIONX (options
  9911/9912 year range), MENUPRF/GLCNTL/SYSEMP (requester context).
- State handoff: the run's WRKDLC member plus the one-character school mode
  are the only durable handoff from the user session to the batch job; the
  member name is a job parameter.

## 22. Diagram Index
| Figure | Subject | Mermaid source in this doc | Rendered file |
|---|---|---|---|
| Figure 1 | Process Flow | Section 5.2 (and BR wiki section 5) | diagrams/fig1_process_flow.jpg |
| Figure 2 | Component Dependency | Section 20 | diagrams/fig2_component_graph.jpg |
| Figure 3 | Call Hierarchy | Section 19 | diagrams/fig3_call_hierarchy.jpg |
| Figure 4 | ERD | Section 12.11 (and Section 9A) | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity
SPM170 is a medium-complexity selection program: one screen, three
subroutines (INIT, WRTDTA, CHKSTR), and six sequential validation blocks
(employee/email, school, date from, date to, date order, run date, run time)
all implemented with goto-back-to-screen error handling. The controller is
small but owns the non-trivial run lifecycle (member reservation, accept/
cancel, scheduled vs immediate submission, session loop). Column 1-5 change
markers (dates such as "18101", "|", "JK") make the active-vs-retired boundary
non-obvious in the callee sources.

### 23.2 Notable Patterns
- Columns 1-5 are used as change markers (e.g. "18101", "12012", "|", "JK").
  Per the project's fixed-format rule, a line is commented out ONLY when
  column 7 is '-' or '*'. SPM170.RPG has zero column 7 '-' lines; its 96
  column 7 '*' lines are descriptive comments, and every C-spec line with a
  column 7 'C' operation is active code.
- The controller follows the system's standard batch-download CLP pattern:
  MBRGET/ADDMBR/OVRDBF member reservation, SPM17x interactive program, MENU16
  option-8228 job queue lookup, SBMJOB to a JQ program, MSGJOBQ status,
  ZAPMBR on cancel, DLTOVR FILE(*ALL) cleanup.
- The MSGJOBQ call is made two ways: positionally (`CALL MSGJOBQ 'SPM171JQ '`)
  on the scheduled path (CLP line 62) and with the PARM keyword
  (`CALL MSGJOBQ PARM('SPM171JQ  ')`) on the immediate path (line 70), with
  different trailing-space counts in the parameter -- an observed quirk,
  functionally equivalent.
- The run date/time validation derives minutes as (time DIV 100) and seconds
  as the full six-digit time value, then rejects each when greater than 59; as
  written this accepts only 00:00:01-00:00:59 (BR-013) -- an apparent defect
  in the staged listing.
- E-tables hold the screen messages: DSC (3 x 45 chars, school name line) and
  ERR (17 x 60 chars declared, 16 listed); the E-table section is introduced
  by the "** DSC" / "** ERR" marker lines (lines 409-413).
- The display file defines CF04 although the program has no Cmd 04 handling;
  CF01/CF02/CF07 map to Cmd 01/02/07 as labelled on the screen.

### 23.3 Missing Documentation
- SPM171JQ (batch extraction/email program) is not staged; its specification,
  CSV layout, email mechanics and member cleanup are Unable to determine from
  source code.
- File definitions not staged: SYSEMP, TBLSTX, MKTSLP, OPTIONX, MBRROLL; their
  exact fields are Unable to determine from source code.
- DATGET and DATCHG are staged as 3-line placeholder stubs; their exact
  behaviour and the 'SYS' date layout are Unable to determine from source
  code.
- The staged TBLSTR definition (JDA "MMS Store Table", key STRNUM) does not
  match the two-field chain key list (staff number + school number) used by
  SPM170/SST632; the production school table definition is not the staged one.
- The staged WRKDLC definition (JDA "Delivery Charge Work File") shows that
  the file is shared for multiple purposes; the production definition is
  assumed to match this usage.

### 23.4 Commented-out / removed code
- SPM170.RPG column-7 audit: 0 lines have '-' in column 7, 96 lines have '*'
  in column 7. There is no commented-out (retired) code in the RPG; the '*'
  lines are descriptive comments (program header, section banners, inline
  notes, subroutine banners). The final block (lines 409-429) is the E-table
  definition for the DSC/ERR message fields, not commented-out code.
- SPM170CL.CLP contains one commented-out statement: line 43,
  `/* GOTO INTERACT */` -- a retired branch to an INTERACT label that no
  longer exists in the controller. The remaining CLP comments are the header
  banner (lines 1-8) and the section note "RETRIEVE OPTION VALUE TO DETERMINE
  THE NAME OF THE JOBQ" (line 45).
- In the CALLEE sources (SGM527, SST632), earlier school-authority logic
  (sales team/staff chain authority via MKTSLP, direct SCHUAL chains, the
  SGM527 call inside SST632, TBLSTX filter conditions) appears with "}" marks
  in columns 1-5 and 'C*' style prefixes. Per the project parsing rule the
  'C*'-prefixed lines (column 8 '*' on a C-spec) and SST632's commented-out
  SCHUAL file declaration are comments, while the '|' change-marked operation
  lines remain active lines under the strict fixed-format rule (e.g. SGM527's
  active TBLSTX chain per its change note "Only Check TBLSTX since only chk
  access auth", SST632's TBLSTX filter and its SGM527 call); the intended
  effective filter is ambiguous and its role is marked Unable to determine
  from source code where it affects behaviour.
- Header notes: SPM170CL.CLP and SPM170.RPG both carry "PROGRAM NAME
  SPM170CL / SPM170, WRITTEN ON 27 Nov 2018, PROGRAMMER Janice Tay".

## Appendix A: Dependency Inventory

### A.1 Database Files
| File | Availability |
|---|---|
| SPM170FM | Available (staged in module) |
| WRKDLC | Available (staged in _SUBPROGRAMS, JDA "Delivery Charge Work File" definition) |
| SYSEMP | Not found (file definition not staged; referenced by SPM170) |
| GLCNTL | Available (staged in _SUBPROGRAMS) |
| MENUPRF | Available (staged in _SUBPROGRAMS) |
| MENUCTL | Available (staged in _SUBPROGRAMS) |
| TBLSTR | Available (staged in _SUBPROGRAMS, JDA "MMS Store Table" definition) |
| OPTIONS | Available (staged in _SUBPROGRAMS; used by MENU16) |
| OPTIONX | Not found (file definition not staged; used by DAT506) |
| MBRROLL | Not found (file definition not staged; used by MBRGET) |
| SCHUAL | Available (staged in _SUBPROGRAMS; used by SGM527/SST632) |
| TBLSTX | Not found (file definition not staged; referenced by SGM527/SST632) |
| MKTSLP | Not found (file definition not staged; referenced by SGM527) |
| SST632FM | Available (staged in _SUBPROGRAMS; used by SST632) |

### A.2 Programs
| Program | Availability |
|---|---|
| SPM170CL | Available (staged in module) |
| SPM170 | Available (staged in module) |
| SPM171JQ | Not found |
| MBRGET | Available (staged, real content) |
| ADDMBR | Available (staged, real content) |
| ZAPMBR | Available (staged, real content) |
| MENU16 | Available (staged, real content) |
| MSGJOBQ | Available (CTLSRC) |
| SST632 | Available (staged, real content) |
| SGM527 | Available (staged, real content) |
| DAT507 | Available (CTLSRC) |
| SGM525 | Available (staged, real content) |
| DAT506 | Available (staged, real content) |
| DAT505 | Available (staged, real content) |
| IDATE | Available (staged, real content) |
| DATCHG | Not found (3-line stub) |
| DATGET | Not found (3-line stub) |
| DATE10 | Available (CTLSRC) |

### A.3 Display Files
| File | Availability |
|---|---|
| SPM170FM | Available (staged in module) |
| SST632FM | Available (staged in _SUBPROGRAMS) |

### A.4 Printer Files
| File | Availability |
|---|---|
| (none in staged source) | n/a |
| SPM171JQ output (CSV by email) | Not found (report job not staged) |

### A.5 Summary
- In-module staged source: SPM170CL, SPM170, SPM170FM.
- Available shared/callee programs: MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ,
  SST632, SGM527, DAT507, SGM525, DAT506, DAT505, IDATE, DATE10.
- Not found: SPM171JQ (batch job), DATCHG (stub), DATGET (stub), SYSEMP /
  TBLSTX / MKTSLP / OPTIONX / MBRROLL (file definitions).

## Appendix B: Source Code Listing
### B.1 Source File Index
| File | Lines | Staged path |
|---|---|---|
| SPM170CL.CLP | 76 | 01_SOURCE_FILE\SPM170CL_Reg_Fee_Details_Download_By_Date\SPM170CL.CLP |
| SPM170.RPG | 429 | 01_SOURCE_FILE\SPM170CL_Reg_Fee_Details_Download_By_Date\SPM170.RPG |
| SPM170FM.DSPF | 99 | 01_SOURCE_FILE\SPM170CL_Reg_Fee_Details_Download_By_Date\SPM170FM.DSPF |

Full text is in the staged source folder. This module's RPG column-7 audit: 0
lines have '-' in column 7, 96 lines have '*' in column 7.

## Appendix C: Prompt Version History
| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch, sections 9-11; shared standard S401-S450 sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM170CL.CLP
| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Get next work-file member name | _SUBPROGRAMS\MBRGET.rpg (Available) |
| ADDMBR | Add the member to WRKDLC | _SUBPROGRAMS\ADDMBR.clp (Available) |
| SPM170 | Selection screen program | module (Available) |
| MENU16 | Look up option 8228 (job queue name) | SST930_Print_Student_IU_Transaction\MENU16.rpg (Available) |
| SPM171JQ (via SBMJOB) | Batch extraction and CSV email | Not found |
| MSGJOBQ | Job-queue status display | _SUBPROGRAMS\MSGJOBQ (Available, CTLSRC) |
| ZAPMBR | Delete the member on cancel | _SUBPROGRAMS\ZAPMBR.clp (Available) |

### D.2 SPM170.RPG
| CALL target | Purpose | Where staged |
|---|---|---|
| SST632 | Multi-school selector (Cmd 02) | _SUBPROGRAMS\SST632.rpg (Available) |
| SGM527 | School access authority check | _SUBPROGRAMS\SGM527.rpg (Available) |
| DAT507 | Date conversion DMY to YMD | _SUBPROGRAMS\DAT507.rpg (Available, CTLSRC) |
| SGM525 | DDMMYYYY calendar date check | _SUBPROGRAMS\SGM525.rpg (Available) |
| DAT506 | Year range check (OPTIONX) | _SUBPROGRAMS\DAT506.rpg (Available) |
| DAT505 | DDMMYYYY to six-digit date + century | _SUBPROGRAMS\DAT505.rpg (Available) |
| IDATE | Six-digit calendar date check (format SYS) | _SUBPROGRAMS\IDATE.rpg (Available) |
| DATCHG | Date format conversion SYS to YMD | _SUBPROGRAMS\DATCHG.rpg (Not found, 3-line stub) |
| DATGET | Current system date | _SUBPROGRAMS\DATGET.clp (Not found, 3-line stub) |
| DATE10 | System date with century | _SUBPROGRAMS\DATE10.rpg (Available, CTLSRC) |
