# SPM012 -- School Deposit Listing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this document |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 (also in the Business Rules Wiki, section 5, embedded in section 8) |
| Figure 2 -- Component Dependency Graph | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Program Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.6 and Section 9A |

## Table of Contents

1. Executive Summary (1.1 Source Files Analyzed, 1.2 Scope)
2. Program Overview (2.1 SPM012CL.CLP, 2.2 SPM012.RPG, 2.3 SPM012FM.DSPF)
3. Functional Specification (3.1-3.5)
4. Logical Application Structure
5. Process Flow (5.1 Narrative, 5.2 Diagram)
6. Decision Logic
7. State Transitions
8. Business Rules (complete Business Rules Wiki embedded)
9. User Stories (complete User Stories embedded)
9A. Embedded ERD (Business View) (complete ERD embedded)
10. Validation Rules
11. Business Objects
12. Database Analysis (12.1-12.6, including ERD diagram)
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces (16.1 Program Calls, 16.2 Display Files)
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations (23.1-23.4)
Appendix A: Dependency Inventory (A.1-A.5)
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

SPM012 is the interactive half of the **School Deposit Listing** module (menu
S653). A user scopes a deposit listing print by school (one entered school, a
multi-school selection, or all schools), chooses one or two report types (Details
By School, Student # and/or Summary By School), confirms a report date as at
(default today), and optionally schedules the print for a later date and time.
The controller (SPM012CL) prepares a private temporary work-file member for the
selections, submits the batch job SPM013JQ (immediately, or scheduled) to the job
queue defined by system option 8228, and displays the job-queue status message.
The batch program SPM013JQ is not staged; the printed report content is therefore
not documented (Unable to determine from source code).

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SPM012CL.CLP | 76 | 01_SOURCE_FILE\SPM012CL_School_Deposit_Listing\SPM012CL.CLP |
| SPM012.RPG | 375 (108 column-7 '*' comment lines; 0 column-7 '-' lines) | 01_SOURCE_FILE\SPM012CL_School_Deposit_Listing\SPM012.RPG |
| SPM012FM.DSPF | 104 (record format SCRN1) | 01_SOURCE_FILE\SPM012CL_School_Deposit_Listing\SPM012FM.DSPF |

Staged companion sources read for interface and availability context: SGM525.rpg,
SGM527.rpg, SST632.rpg (+SST632FM.dspf), TBLSTR.pf, MENUPRF.pf, MENUCTL.pf,
WRKDLC.pf (all under 01_SOURCE_FILE\_SUBPROGRAMS).

### 1.2 Scope

In scope: the controller, the selection/validation program, the selection screen,
the work-file hand-off, the batch job submission, and all staged dependencies.
Out of scope (not staged): the batch report program SPM013JQ and its report
layout, the MKTSLP and TBLSTX file definitions, the SCHUAL field list, and the
behaviour of the stubbed date utilities DATGET/DATCHG.

## 2. Program Overview

### 2.1 SPM012CL.CLP (controller, 76 lines)

Written 11 Mar 2009 by Janice Tay ("CL for SPM012"). Sequence:

1. Allocate the next work-file member name (CALL MBRGET) and add it to file
   WRKDLC (CALL ADDMBR 'WRKDLC' &MBR1); override WRKDLC to that member (OVRDBF).
2. CALL SPM012 with seven parameters: report date as at (numeric 8 0), report 1
   flag, report 2 flag, school-selection flag, run-at date (6 0), run-at time
   (6 0), and a 8-character cancel/accept code.
3. If the returned code is 'CANCEL  ', delete the work-file member (CALL ZAPMBR)
   and jump to the end.
4. Read system option 8228 via CALL MENU16 to obtain the batch job queue name.
5. If the run-at date is non-zero, submit the job SCHEDULED:
   SBMJOB CMD(CALL PGM(SPM013JQ) PARM(&ASDTC &REP1 &REP2 &MTRNUM &MBR1))
   JOB(SPM013JQ) JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM).
   Otherwise submit IMMEDIATELY (same command without SCDDATE/SCDTIME).
6. CALL MSGJOBQ with parameter 'SPM013JQ' (job-queue status message).
7. DLTOVR FILE(*ALL) and ENDPG.

Note: there is a commented-out line '/* GOTO INTERACT */' (line 44) -- no other
commented-out CL logic. The CLP performs NO authorisation call (no SGM580, no
GETUSR) -- see Section 18.

### 2.2 SPM012.RPG (main program, 375 lines)

OPM RPG. File specifications (column 7 verified):

| File | Access | Purpose |
|---|---|---|
| SPM012FM | CF WORKSTN | Selection screen |
| MENUCTL | IF DISK | System control record (OPEN, CHAIN key 1, CLOSE at start) |
| TBLSTR | IF DISK | School (store) master lookup |
| MENUPRF | IF DISK | User menu profile lookup by signed-in user ID |
| *SCHUAL | (commented out, change 12012) | Formerly direct user-school access check -- replaced by SGM527 call |
| WRKDLC | UF DISK (A) | Temporary work file for selected schools |

Program structure: entry PLIST (7 parameters), MENUCTL control-record read,
MENUPRF chain by user ID (found: profile key field INUSR# = ADDMENUSR; not
found: INUSR# = 0), subroutine INIT (defaults), main screen loop at START tag,
subroutines CHKSTR (school validation + SGM527 authority check) and WRTDTA (work
file write), ENDPGM (return). D-spec-free program; message literals TTL (1), DSC
(2-3) and ERR (1-10) defined in the E/I-spec areas.

### 2.3 SPM012FM.DSPF (display file, 104 lines)

Single record format SCRN1, 24x80, command functions CF01, CF02, CF04, CF07,
change-in-progress default (CHGINPDFT(CS)), message location line 24. Fields:
title (literal 'School Deposit Listing'), centered system name (from MENUCTL),
system date and time display, school name + school number, report date as at,
two report checkboxes with labels, run-at date, run-at time, error line, screen
control line (from MENUCTL), and command-key help lines. The DDS TEXT label
reads 'Event performance reporting selection screen' -- a carried-over label,
see Section 23.3.

## 3. Functional Specification

### 3.1 Controller run (SPM012CL)

The controller's job is to wrap the interactive session in a guaranteed-lifetime
temporary work-file member and to submit the resulting batch job. It does not
validate anything itself and does not check user authority. On cancel it removes
the member and ends; on accept it resolves the job queue, submits (immediately or
scheduled) and confirms via the job-queue message. All file overrides are
released at the end (DLTOVR *ALL).

### 3.2 Selection screen and input (SCRN1)

The screen (green-screen title: 'Event performance reporting selection screen')
shows: the title "School Deposit Listing"; the system date (with century, via
DATE10) and the current system time; the school field, whose display shows either
the entered school's name, "(Blank = all authorised schools)" when blank, or
"Multi-selected" after a multi selection (the numeric school field becomes
write-protected in that state); the Report Date As At field (DD/MM/YYYY, default
today); the two report checkboxes "1. Details By School, Student #" and "2.
Summary By School" (enter 'X'); optional Run at Date (DD/MM/YYYY) and Run at Time
(HH:MM:SS); an error message line; and the command-key help ("Cmd 01 = Return",
"Cmd 02 = Multi School", "Cmd 07 = Accept Selections", "Cmd 04 = Multi Course
Unit").

Each screen accept re-displays after validation: the error line is cleared first,
then every rule in Section 10 is re-evaluated. Command key 01 (Return) sets the
cancel code and ends the program without validation. Command key 02 (Multi
School) calls SST632; on a completed selection the program shows "Multi-selected"
and write-protects the school number; on an empty selection it restores normal
mode with the blank-selection hint.

### 3.3 School selection and authority (CHKSTR)

The school validation runs only when the school field is in single/blank mode
(not multi-selected). Logic:

1. If the school number is blank: display the hint "(Blank = all authorised
   schools)" and take no further action.
2. Otherwise look up the school number in the school master (TBLSTR) using a key
   built from the user's profile key field and the school number. Not found:
   error "School selected does not exist."
3. Found: display the school name, then call SGM527 with the profile key and the
   school number. SGM527 returns 'Y' when the user-school pair exists in SCHUAL,
   or when the user has a chain-type sales-team/staff record in MKTSLP and the
   school is active in TBLSTX. Any other result: error "You are not authorised to
   access this school."

Users without a MENUPRF record have a zero profile key, which cannot pass the
SGM527 check for a specific school (the check is skipped internally and returns
no pass code).

### 3.4 Date and time validation (main loop)

- Report Date As At: must be non-blank (else error 09); must be a valid calendar
  date per SGM525 (year first four digits, month 1-12, day within the month
  including leap-year February) else error 10; must be within the permitted year
  range per DAT506 (validator supplies the message).
- Run-at date/time (all skipped when both are zero, meaning "run now"): run-at
  date must be present if the time is present (else error 05); the date must be a
  valid date (DAT505 century/date derivation + IDATE system-date check, else
  error 05) and within the year range (DAT506, validator message); the date must
  not be before today (converted to century + YYMMDD via DATCHG and compared with
  the system date, else error 06). Run-at time must be non-zero (else error 07);
  must be a numeric value that forms a valid clock time (0-235959 range, minutes
  0-59, seconds 0-59, else error 08); if the run-at date equals today, the time
  must not be earlier than the current system time (else error 08).

### 3.5 Selection persistence and job submission (WRTDTA + CLP)

When all validation passes: WRTDTA runs once. In single/blank mode: if a school
number was entered, it is written to the work file keyed by store number, but
only if that key is not already present (no duplicate records); the
school-selection flag is set to "specific". If the school was blank, the flag is
set to "all schools". In multi mode (write-protect indicator on) WRTDTA writes
nothing -- SST632 already wrote the selected schools to the work-file member.
The program then returns the accept code. The controller takes the job queue
(option 8228 via MENU16) and submits SPM013JQ with parameters: report date as at
(as 8-character YYYYMMDD), report 1 flag, report 2 flag, school-selection flag
(specific/all), and the work-file member name; scheduled with SCDDATE/SCDTIME
when a run-at date was entered. MSGJOBQ then displays the queue status.

## 4. Logical Application Structure

- Entry layer: menu option S653 -> SPM012CL (controller). No program-level
  authorisation at this layer (menu + IBM i object authority only).
- Session layer: SPM012 (selection, validation, authority check via SGM527,
  work-file write). Reads MENUCTL (context), MENUPRF (user profile), TBLSTR
  (school master); writes WRKDLC (work file member).
- Authority layer: SGM527 (shared) reads SCHUAL, MKTSLP, TBLSTX. Multi-select
  subfile SST632 (shared) also uses TBLSTX and SGM527.
- Scheduling layer: MENU16 (option 8228 -> job queue), SBMJOB (immediate or
  scheduled), MSGJOBQ (status).
- Report layer: SPM013JQ (batch) -- not staged; reads the work-file member named
  in its parameters; report output Unable to determine from source code.
- Housekeeping layer: MBRGET / ADDMBR / ZAPMBR (work-file member lifecycle),
  DATE10 / DAT507 / SGM525 / DAT505 / DAT506 / IDATE / DATCHG / DATGET (date
  services).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu S653 invokes SPM012CL. The controller obtains the next available
   work-file member name (MBRGET), adds the member to WRKDLC (ADDMBR) and
   overrides WRKDLC to that member.
2. SPM012 reads the system control record (MENUCTL key 1), chains the user menu
   profile by the signed-in user ID (MENUPRF), initialises defaults (report date
   as at = today; screen date via DATE10; system date via DATGET/DATCHG) and
   enters the selection screen loop.
3. The user works the screen: Cmd 01 cancels (cancel code returned); Cmd 02
   opens the multi-school subfile SST632 (selections written to the work file by
   the subfile; the screen shows "Multi-selected" and write-protects the school
   number); otherwise the user enters the school number, report date as at,
   report checkboxes and optional run-at date/time.
4. On every accept, the error line is cleared and validation runs: school
   existence (TBLSTR) and authority (SGM527) for a specific school; report date
   as at (non-blank, SGM525 calendar check, DAT506 year range); at least one
   report checkbox marked 'X'; run-at date (presence, validity, year range, not
   before today); run-at time (non-zero with a date, valid clock time, not in the
   past for today). Any failure displays the message and re-shows the screen.
5. When validation passes, WRTDTA writes the single school to the work file (if
   entered and not already present) and sets the specific/all-schools flag; the
   accept code is returned.
6. The controller reads option 8228 (MENU16) for the job queue, submits SPM013JQ
   immediately or at the run-at date/time, displays the MSGJOBQ status, releases
   overrides and ends. On cancel it deletes the member (ZAPMBR) and ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S653 School Deposit Listing] --> B[Controller allocates temp work file member]
    B --> C[Selection screen: school, report date as at, report types, run at date and time]
    C --> D{Command key 01 Return}
    D -->|yes| E[Cancel: work file member removed, no job submitted]
    D -->|no| F{Command key 02 Multi School}
    F -->|yes| G[Multi-school selection subfile SST632, selections written to work file]
    G --> C
    F -->|no| H{Validate selections}
    H -->|error| I[Show error message, screen stays open]
    I --> C
    H -->|all valid| J[Single school written to work file if any, accept returned]
    J --> K{Run at date entered}
    K -->|no| L[Submit batch job SPM013JQ immediately]
    K -->|yes| M[Schedule batch job SPM013JQ at run at date and time]
    L --> N[Show job queue status message, release overrides, end]
    M --> N
```

## 6. Decision Logic

| # | Decision point | Condition | True path | False path |
|---|---|---|---|---|
| 1 | Controller: cancel code? | Returned code = 'CANCEL  ' | ZAPMBR member, release overrides, end | Continue to job submission |
| 2 | Controller: scheduled run? | Run-at date non-zero | SBMJOB with SCDDATE/SCDTIME | SBMJOB immediately |
| 3 | Screen: command key 01? | Cmd 01 pressed | Cancel code set, program ends | Continue |
| 4 | Screen: command key 02? | Cmd 02 pressed | Call SST632 multi-select | Continue |
| 5 | Multi-select result | SST632 returns 'Y' | "Multi-selected", school number write-protected, specific flag | Normal mode, blank hint, all-schools flag |
| 6 | School mode | Multi-select indicator off | Run CHKSTR school validation | Skip CHKSTR (SST632 wrote the schools) |
| 7 | CHKSTR: school blank? | School number = 0 | Show blank hint, no checks | Continue |
| 8 | CHKSTR: school exists? | TBLSTR lookup found | Show school name, run SGM527 | Error 01, re-show screen |
| 9 | CHKSTR: authority? | SGM527 returns 'Y' | Pass | Error 02, re-show screen |
| 10 | Report date as at blank? | Field = 0 | Error 09, re-show screen | Continue date checks |
| 11 | Report date as at valid? | SGM525 ok | Continue | Error 10, re-show screen |
| 12 | Report date year range | DAT506 ok | Continue | Validator message, re-show screen |
| 13 | Report selected? | WREP1='X' or WREP2='X' | Pass | Error 03, re-show screen |
| 14 | Run-at both zero? | Date=0 and time=0 | Skip schedule validation (run now) | Validate run-at date and time |
| 15 | Run-at date present? | Date <> 0 | Validity + range + not-past checks | Error 05, re-show screen |
| 16 | Run-at time rules | Non-zero, valid clock time, not past for today | Pass | Errors 07/08, re-show screen |
| 17 | Acceptance gate | No error indicator active (KG) | WRTDTA + accept code + end | Re-show screen |
| 18 | WRTDTA: school entered? | School <> 0 (single mode) | Write school to work file if new, specific flag | All-schools flag |

## 7. State Transitions

Work-file member lifecycle (per run):

| State | Event | Next state |
|---|---|---|
| (none) | Controller starts: MBRGET + ADDMBR | member exists, WRKDLC overridden |
| member exists | User cancels (Cmd 01) | member deleted (ZAPMBR), overrides released |
| member exists | User accepts, job submitted | member kept; name passed to SPM013JQ; overrides released |

School selection state on the screen:

| State | Event | Next state |
|---|---|---|
| Blank (all schools) | School number entered and validated | Single school (name shown) |
| Single school | Cmd 02, multi selection confirmed | Multi-selected (write-protected) |
| Multi-selected | Cmd 02, no selection confirmed | Blank / single mode restored |

Batch job state (controller view):

| State | Event | Next state |
|---|---|---|
| Pending submission | Run-at date blank | submitted to job queue (SPM013JQ) |
| Pending submission | Run-at date entered | scheduled in job queue for run-at date/time |
| submitted / scheduled | MSGJOBQ display | run complete (job outcome: Unable to determine from source code) |

## 8. Business Rules (complete Business Rules Wiki embedded below; identical to SPM012-Business-Rules-Wiki.md)

# School Deposit Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S653 | Primary Program: SPM012 | Controller: SPM012CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **School Deposit
Listing** module (menu S653). The module lets an authorised user request a print of
the school deposit listing, scoped by school (one school, several schools, or all
schools) and by a "report date as at". The user selects the report type(s) and may
either run the listing immediately or schedule it for a later date and time.

The interactive part of the module collects and validates the selections only. The
actual listing is produced by a separate batch program (SPM013JQ) that is submitted
to a batch job queue; the source of SPM013JQ is not staged, so the content and layout
of the printed reports cannot be determined from source code.

The content is derived strictly from the staged source:

- `SPM012CL.CLP` (controller, 76 lines)
- `SPM012.RPG` (main program, 375 lines; 0 column-7 '-' lines, 108 column-7 '*'
  comment lines)
- `SPM012FM.DSPF` (display file, 104 lines, one record format SCRN1)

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
12. Modification History (Commented-Out Code)
13. Considerations for Modernisation

## 1. System Overview

**School Deposit Listing** is a batch-print request module of the Music School
Administration System. Deposits collected by the schools are tracked per student, and
the deposit listing is a financial record the school keeps. The module itself does
not print anything on the interactive terminal:

1. The controller prepares a private, temporary work-file member (WRKDLC) that will
   hold the selected schools, then opens the selection screen.
2. The main program shows one screen (green-screen title: 'Event performance
   reporting selection screen' -- see Known Gaps, the label is a carried-over text)
   with the school selection, the report date as at, the report type checkboxes and
   optional run-at date and time.
3. All input is validated on screen; errors are shown in a red/blue message line and
   the screen is kept until the selections are complete.
4. On acceptance, the single school selection (if any) is written to the work file,
   and the controller obtains the batch job queue name from a system option
   (option 8228 via program MENU16).
5. The controller submits a batch job that calls program **SPM013JQ** with the
   report date as at, the two report selections, the school-selection flag and the
   work-file member name. If a run-at date and time were entered, the job is
   scheduled for that date/time; otherwise it is submitted immediately.
6. The controller calls program MSGJOBQ (parameter 'SPM013JQ'), a job-queue status
   message display, then releases all file overrides and ends.

The interactive screen is titled "School Deposit Listing" and offers two report
types: "1. Details By School, Student #" and "2. Summary By School". The command
hints shown on screen are "Cmd 01 = Return", "Cmd 02 = Multi School", "Cmd 04 =
Multi Course Unit" and "Cmd 07 = Accept Selections" (only Cmd 01 and Cmd 02 are
actioned by the program -- see Known Gaps).

## 2. How to Access This Module

- Menu option S653 "School Deposit Listing" calls controller program **SPM012CL**.
- The controller does NOT call any program-level authorisation program (no SGM580,
  no GETUSR in the staged CLP) -- access to the entry point is enforced by the
  calling menu and by IBM i object authority. This deviates from the common
  SGM580 pattern used by sibling listing modules and is flagged in Section 9.
- School-level authorisation IS enforced inside the main program: when a specific
  school number is entered, the signed-in user's authority for that school is checked
  by program SGM527 (user-school access pair in the user-school access file, or
  "chain" sales-team/staff access to an active school).
- On entry, the controller creates a temporary work-file member (programs MBRGET and
  ADDMBR against file WRKDLC) and overrides the file to that member. On cancel, the
  member is removed (program ZAPMBR).

| Menu | Option | Called Program |
|---|---|---|
| S653 | School Deposit Listing | SPM012CL |

## 3. User Stories

The full user stories are in `SPM012-User-Stories.md`. Summary:

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the School Deposit Listing module | P0 | BR-001, BR-012 |
| US-002 | Be protected from schools I am not authorised for | P0 | BR-003 |
| US-003 | Request the listing for a single school | P0 | BR-002, BR-004, BR-010 |
| US-004 | Request the listing for several schools at once | P1 | BR-002, BR-010 |
| US-005 | Request the listing for all schools | P1 | BR-002 |
| US-006 | Choose the report types and the report date as at | P0 | BR-005, BR-006 |
| US-007 | Run the listing immediately | P0 | BR-007, BR-011 |
| US-008 | Schedule the listing for a later date and time | P1 | BR-007, BR-008, BR-011 |
| US-009 | Cancel without submitting anything | P0 | BR-009, BR-012 |
| US-010 | Get confirmation that the batch job was submitted | P1 | BR-011 |

## 4. Business Rules

### BR-001: The listing is produced by a batch job, not on screen
The interactive session only collects and validates the selections. The print is
performed by a separate batch program (SPM013JQ) submitted to a batch job queue.
Source: SPM012CL.CLP (SBMJOB CALL PGM(SPM013JQ)), SPM012.RPG (no print file open).

### BR-002: School scope is one of -- one school, several schools, or all schools
The user may enter one school number (which is then validated), may use the
"Multi School" command to pick one or more schools from a selection subfile, or may
leave the school field blank to request all schools. The choice is passed to the
batch job as a single flag: "specific/multi schools" (the chosen schools travel in
the temporary work file) or "all schools" (no work-file entries needed).
Source: SPM012.RPG (screen loop, CHKSTR, WRTDTA); SPM012CL.CLP (parameter list).

### BR-003: A specific school can only be requested if the user is authorised for it
When a school number is entered, the program checks the signed-in user's authority
for that school via program SGM527. Authority exists when the user-school pair is
present in the user-school access file, or when the user holds "chain"
(sales-team/staff) access and the school is active for that business. If the check
does not pass, the module rejects the school with the message "You are not
authorised to access this school." A blank (all-schools) selection does not trigger
this per-school check in the staged source.
Source: SPM012.RPG CHKSTR (SGM527 call and result check); SGM527.rpg (SCHUAL chain,
MKTSLP chain-access loop, TBLSTX active flag).

### BR-004: An entered school number must exist in the school master
An entered school number is looked up in the school (store) master table. If it is
not found, the module rejects it with "School selected does not exist."
Source: SPM012.RPG CHKSTR (lookup of the entered school number in the school
master; not-found error).

### BR-005: At least one report type must be selected, with 'X' only
Two report types are offered: "1. Details By School, Student #" and "2. Summary By
School". At least one of the two boxes must contain 'X'; otherwise the selection is
rejected with "At least one report must be selected." (The error text "Please use
'X' only" exists in the program's message table but is not triggered by any active
code path.)
Source: SPM012.RPG (report-selection check; ERR message table 03 and 04).

### BR-006: The report date as at is mandatory and must be a valid date
The "Report Date As At" field defaults to the current date. It may not be blank,
must be a valid calendar date (day/month/year), and must fall within the permitted
year range maintained by the system date-range validator (DAT506).
Source: SPM012.RPG (defaulting in INIT; blank check; SGM525 calendar check; DAT506
year-range check).

### BR-007: Running immediately is the default; a run-at date must not be in the past
If both the run-at date and run-at time are blank, the batch job is submitted
immediately. If a run-at date is entered, it must be a valid date, must be within
the permitted year range, and may not be before the current date. A run-at date
without a time is rejected.
Source: SPM012.RPG (schedule validation block); SPM012CL.CLP (scheduled SBMJOB with
SCDDATE/SCDTIME only when the run-at date is non-zero).

### BR-008: The run-at time must be valid and, for today, in the future
When a run-at date is entered, the run-at time must be entered too (a time of zero
is rejected when a date is present). The time must be a valid HH:MM:SS value between
00:00:00 and 23:59:59 (minutes and seconds each 0-59). If the run-at date is the
current date, the run-at time must not be earlier than the current system time.
Source: SPM012.RPG (run-at time validation block, including comparison against the
system time).

### BR-009: A temporary work-file member is created up front and cleaned up on cancel
Before the screen is shown, the controller allocates a new member in the temporary
work file WRKDLC (next available name via MBRGET, member added via ADDMBR, file
overridden to that member). If the user cancels, the controller deletes the member
(ZAPMBR) and leaves without submitting any job. On acceptance the member survives
and its name is passed to the batch job, which uses it to read the selected schools.
Source: SPM012CL.CLP (MBRGET / ADDMBR / OVRDBF / ZAPMBR / parameter passing).

### BR-010: The selected school(s) are stored in the temporary work file
For a single entered school, the school number is written into the work file keyed
by store/school number, but only if that number is not already present (no
duplicates). For a multi-school selection, the schools are written by the selection
subfile (SST632) itself; the main program adds nothing in that mode.
Source: SPM012.RPG WRTDTA; SST632.rpg (per staged README: writes selected stores to
WRKDLC multi-member).

### BR-011: The batch job queue comes from a system option, and submission is confirmed
The controller reads system option 8228 via program MENU16 to obtain the job queue
name, submits the job under the name SPM013JQ, and then displays the job-queue
status message (program MSGJOBQ, parameter 'SPM013JQ').
Source: SPM012CL.CLP (CHGVAR 8228, MENU16, SBMJOB, MSGJOBQ).

### BR-012: Return (Cmd 01) cancels the whole run
Pressing the Return command key (Cmd 01) abandons the selections: the program
returns a cancel code, the controller removes the temporary work-file member,
releases file overrides and ends without submitting a job.
Source: SPM012.RPG (command-key 01 handling, cancel code set); SPM012CL.CLP (cancel
code test, ZAPMBR, early exit).

## 5. Process Flow

1. Menu S653 calls the controller. The controller obtains the next work-file member
   name, adds the member to the temporary work file, and overrides the file to that
   member.
2. The controller calls the main program, which loads the system control record,
   resolves the signed-in user's profile, initialises defaults (report date as at =
   today, screen date/time shown) and displays the selection screen.
3. On screen, the user may: press Cmd 01 (cancel); press Cmd 02 to open the
   multi-school selection subfile; or enter/confirm the school number, the report
   date as at, the report type boxes and the optional run-at date/time.
4. Every screen accept re-runs validation: school existence and authority, report
   date as at (mandatory, valid calendar date, year range), at least one report
   type, and the run-at date/time rules. Any failure shows the corresponding error
   message and re-displays the screen.
5. When validation passes, the single-school selection (if any) is written to the
   work file and an acceptance code is returned to the controller.
6. The controller determines the job queue (system option 8228), then either
   schedules the batch job SPM013JQ at the run-at date/time (when a run-at date was
   entered) or submits it immediately.
7. The controller shows the job-queue status message, releases all file overrides
   and ends.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S653 School Deposit Listing] --> B[Controller allocates temp work file member]
    B --> C[Selection screen: school, report date as at, report types, run at date and time]
    C --> D{Command key 01 Return}
    D -->|yes| E[Cancel: work file member removed, no job submitted]
    D -->|no| F{Command key 02 Multi School}
    F -->|yes| G[Multi-school selection subfile SST632, selections written to work file]
    G --> C
    F -->|no| H{Validate selections}
    H -->|error| I[Show error message, screen stays open]
    I --> C
    H -->|all valid| J[Single school written to work file if any, accept returned]
    J --> K{Run at date entered}
    K -->|no| L[Submit batch job SPM013JQ immediately]
    K -->|yes| M[Schedule batch job SPM013JQ at run at date and time]
    L --> N[Show job queue status message, release overrides, end]
    M --> N
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Entered school number exists in the school master | School number | "School selected does not exist." -- screen kept open |
| User is authorised for the entered school (SGM527) | School number + signed-in user | "You are not authorised to access this school." -- screen kept open |
| Report date as at is not blank | Report date as at | "Report date as at must not be blank !" -- screen kept open |
| Report date as at is a valid calendar date (DD/MM/YYYY) | Report date as at | "Report date as at must be in YYYYMM format." (message text as in source) -- screen kept open |
| Report date as at is within the permitted year range | Report date as at | Validator-supplied message -- screen kept open |
| At least one report type marked 'X' | Report type boxes 1 and 2 | "At least one report must be selected." -- screen kept open |
| Run-at date is present whenever run-at time is present | Run-at date | "Invalid Run at Date entered." -- screen kept open |
| Run-at date is a valid date within the year range | Run-at date | "Invalid Run at Date entered." or validator-supplied message -- screen kept open |
| Run-at date is not before the current date | Run-at date | "Run at Date cannot be before Current Date." -- screen kept open |
| Run-at time is not zero when a run-at date is entered | Run-at time | "Run at Time can only be 0 if the Run at Date is blank." -- screen kept open |
| Run-at time is a valid HH:MM:SS (00:00:00-23:59:59) | Run-at time | "Invalid Run at Time entered." -- screen kept open |
| Run-at time is not in the past when the run-at date is today | Run-at time vs system time | "Invalid Run at Time entered." -- screen kept open |

Note: the acceptance gate that blocks the screen while any validation error is
active is a computed indicator (KG) referenced in the source; its exact composition
(indicator definition) is not present in the staged member, so the precise set of
blocking conditions is taken from the control flow. See Known Gaps.

## 7. Data Entities

Business entities touched by this module (physical names in parentheses):

| Business Entity | Physical File | Role in this module |
|---|---|---|
| School (store) master | TBLSTR | Existence check and name display for an entered school number |
| User menu profile | MENUPRF | Resolves the signed-in user's profile key for the authority check |
| System control record | MENUCTL | Supplies the screen system name and control text (single record) |
| User-school access | SCHUAL | Authority pairs (user, school) used by SGM527 -- not opened directly by this program (its file reference is commented out) |
| Sales team / staff access | MKTSLP | "Chain" access used by SGM527 -- file definition not staged |
| School activity | TBLSTX | Active-school flag used by SGM527 and the multi-select subfile -- file definition not staged |
| Temporary work selection | WRKDLC | Temporary file holding the selected schools for the batch job |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| MBRGET | Next available work-file member name (controller) | Available (JDA source staged) |
| ADDMBR | Add member to the temporary work file (controller) | Available (JDA source staged) |
| ZAPMBR | Delete the work-file member on cancel (controller) | Available (JDA source staged) |
| SPM012 | Main selection/validation program (controller) | Available (SCSRC, staged) |
| MENU16 | Read system option 8228 -- batch job queue name (controller) | Available (staged) |
| MSGJOBQ | Job-queue status message display (controller) | Available (CTLSRC) |
| SPM013JQ | Batch report job that prints the deposit listing (controller) | Not found -- no staged source |
| SST632 | Multi-school selection subfile (main program) | Available (staged, real content) |
| SGM527 | School access authority check (main program) | Available (CTLSRC, staged) |
| DATE10 | System date with century for screen display (main program) | Available (CTLSRC) |
| DAT507 | Date format conversion DMY to YMD (main program) | Available (CTLSRC) |
| SGM525 | Calendar-date validity check for report date as at (main program) | Available (CTLSRC, staged) |
| DAT506 | Permitted year-range check (main program) | Available (CTLSRC, staged) |
| DAT505 | Century/date derivation for run-at date (main program) | Available (CTLSRC, staged) |
| IDATE | System-date check for run-at date (main program) | Available (CTLSRC, staged) |
| DATCHG | Date format conversion SYS to YMD (main program) | Not found -- staged as 3-line placeholder only |
| DATGET | Retrieve system date (main program) | Not found -- staged as 3-line placeholder only |

### Database Files Used

| File | Role | Availability |
|---|---|---|
| SPM012FM | Selection screen (display file) | Available (staged) |
| MENUCTL | System control record (single record) | Available (definition staged) |
| MENUPRF | User menu profile lookup by user ID | Available (definition staged) |
| TBLSTR | School (store) master lookup | Available (definition staged) |
| WRKDLC | Temporary work file for selected schools | Available (definition staged) |
| SCHUAL | User-school access pairs (used by SGM527; direct reference in this program is commented out) | Available (definition staged) |
| MKTSLP | Sales team/staff access (used by SGM527) | Not found |
| TBLSTX | School activity flag (used by SGM527, SST632) | Not found |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | Menu authority + IBM i object authority | The staged CLP performs NO program-level authorisation call (no SGM580, no GETUSR). This deviates from the family pattern and is flagged below. |
| Enter a specific school number | User-school authority via SGM527 | Passes when the user-school pair exists in the user-school access file (SCHUAL) or when the user has chain (sales-team/staff) access and the school is active. Users without a menu-profile record (MENUPRF) fail this check for any specific school. |
| Select multi-school | Per-school authority inside SST632 | The staged SST632 checks the active-school flag and calls SGM527 itself. |
| Leave the school field blank (all schools) | None in the staged interactive source | No per-school authority check runs for the all-schools selection in SPM012. Whether the batch job restricts output by user authority cannot be determined from source code (SPM013JQ not staged) -- see Known Gaps. |

**Risk note:** The absence of a CLP-level authorisation check (SGM580/GETUSR)
combined with the unchecked all-schools path means the effective boundary for an
"all schools" listing depends on menu access and on the (unprovable) behaviour of
the batch job. This should be reviewed with the business owner.

## 10. Error Messages

Messages are quoted verbatim from the source message table (ERR 01-10) of SPM012.RPG.

| Message (verbatim) | When Shown |
|---|---|
| School selected does not exist. | An entered school number is not found in the school master |
| You are not authorised to access this school. | SGM527 does not confirm the user's authority for the entered school |
| At least one report must be selected. | Neither report type box contains 'X' |
| Please use 'X' only | Defined in the message table but not triggered by any active code path |
| Invalid Run at Date entered. | Run-at date missing while a run-at time is present, or run-at date invalid |
| Run at Date cannot be before Current Date. | Run-at date earlier than today |
| Run at Time can only be 0 if the Run at Date is blank. | Run-at time zero while a run-at date is present |
| Invalid Run at Time entered. | Run-at time out of range, minutes/seconds out of range, or in the past for today |
| Report date as at must not be blank ! | Report date as at left blank |
| Report date as at must be in YYYYMM format. | Report date as at fails the calendar-date check. Note: the validation actually performed is a DD/MM/YYYY calendar check (SGM525); the "YYYYMM" wording in the message is carried over and is inconsistent with the check. |

Additionally, the year-range validator (DAT506) can supply its own message text for
the report date as at and for the run-at date.

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch report not staged | SPM013JQ has no staged source. The content, layout, sort order and any per-user restriction of the two printed reports (Details By School Student #, Summary By School) are: Unable to determine from source code. | US-007, US-008 |
| All-schools path has no visible access check | Leaving the school field blank does not run the per-school authority check in the staged interactive program. Any restriction of an all-schools report to the user's authorised schools would have to happen inside SPM013JQ, which cannot be verified. | US-005 |
| Acceptance gate definition absent | The computed indicator that blocks acceptance while a validation error is active (KG) has no definition in the staged member. Its intended effect (any error keeps the screen open) is clear from control flow, but the exact indicator set is: Unable to determine from source code. | All stories |
| Profile key fields not staged | The 50-character profile key fields used for the menu-profile and authority lookups (INUSR# / ADDMENUSR) have no staged definition (the staged MENUCTL definition appears truncated, with no key). The exact key fields of the profile lookup are: Unable to determine from source code. | US-002 |
| School lookup key composition | The program looks up the school master with a two-field key (profile key + school number) while the staged school-master definition is keyed on school number alone; the effective keying in production is: Unable to determine from source code. | US-002, US-003 |
| Date utilities partially stubbed | DATGET and DATCHG are staged only as 3-line placeholders; their exact behaviour cannot be verified from staging (their intended purpose -- system date retrieval and format conversion -- is clear from the call context). | US-006, US-007, US-008 |
| Carried-over screen text | The screen definition's text label reads 'Event performance reporting selection screen', which does not match this module; and the on-screen hints "Cmd 04 = Multi Course Unit" and "Cmd 07 = Accept Selections" have no corresponding action in the staged program (acceptance happens automatically once validation passes). Cosmetic, but confusing for users. | US-001 |

## 12. Modification History (Commented-Out Code)

Verified against column 7 of the staged SPM012.RPG (0 lines with '-' in column 7;
108 lines with '*' in column 7). Markers in columns 1-5 (for example '~', 's', 'H',
'|', 'tlh--', '07046', '11012', '12012') sit on ACTIVE code lines whose column 7 is
a space; they are change markers, not comment markers.

| Change / Area | What the source shows |
|---|---|
| 110112 (TAYLH, per program header) | Added the sales-team/staff-file check for user store access: the SGM527 call in the school validation is active code (change marker '11012' in the sequence-number area). |
| 12012 | The direct user-school access file reference (SCHUAL) in the file specifications is commented out (column 7 = '*'), and the old inline access-check block inside the school validation (chain to SCHUAL and related branches) is commented out -- replaced by the SGM527 call. |
| Work-write subroutine, block of 16 lines | A commented-out block (column 7 = '*') containing the old logic that would have walked the school master and the user-school access file to write multiple schools into the work file. Superseded by the current single-school write / multi-select subfile approach. |
| Single line | One commented-out line that cleared the screen error message after a report-selection error (column 7 = '*'). |
| 'tlh--' / '07046' markers | Active lines carrying personal change markers (the "no school entered" branch that sets the all-schools flag). |

No commented-out code was silently ignored; nothing in the program is disabled by
a '-' comment.

## 13. Considerations for Modernisation

1. Reintroduce a consistent entry-point authorisation (the family SGM580 pattern, or
   equivalent) in the controller, and decide explicitly how an "all schools" listing
   should be restricted to the user's authorised schools (enforced in the batch job
   or on the selection screen).
2. Stage SPM013JQ (and its report file) so the report content, layout and any
   security behaviour can be documented and tested.
3. Restore the missing indicator specification (KG) or replace the computed
   indicator gate with explicit validation-result handling; this removes the need to
   infer the acceptance gate from control flow.
4. Replace the 1990s-style temporary work-file hand-off (MBRGET/ADDMBR/OVRDBF/
   ZAPMBR plus a member name passed to a batch job) with a parameter file or a
   proper application-owned selection table, and guarantee cleanup on abnormal
   termination as well as on cancel.
5. Fix the carried-over screen label ('Event performance reporting selection
   screen') and remove or implement the dead command-key hints (Cmd 04, Cmd 07);
   align the "YYYYMM" error wording with the actual DD/MM/YYYY date validation.
6. Stage or document the date utility stubs (DATGET, DATCHG) and the MKTSLP /
   TBLSTX file definitions so the authority chain is fully traceable.
7. Consolidate the two report types (details and summary) into a single modern
   reporting service with explicit scoping parameters (school list, as-at date,
   report flags) and standard job-queue selection.

## 9. User Stories (complete User Stories embedded below; identical to SPM012-User-Stories.md)

# School Deposit Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document lists the user stories for the **School Deposit Listing** module
(menu S653). The module requests a print of the school deposit listing: the user
scopes the listing by school (one, several, or all), chooses the report types
(detailed by school and student, and/or a summary by school), sets the report date
as at, and either runs the listing immediately or schedules it for a later date and
time. The print itself is produced by a background batch job (program SPM013JQ,
source not staged).

Stories are written in plain business language. Acceptance criteria are testable
and traceable to the staged source (SPM012CL.CLP, SPM012.RPG, SPM012FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S653 -- School Deposit Listing |
| Primary Program | SPM012 |
| Controller | SPM012CL |
| Menu | S653 (School Deposit Listing) |
| Business Area | School finance reporting |
| Access Level | No program-level auth in controller (menu + object authority); school-level authority check via SGM527 for specific schools |
| Source Files | SPM012CL.CLP (76 lines), SPM012.RPG (375 lines), SPM012FM.DSPF (104 lines) |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Entry and Security | US-001, US-002 | Getting into the module safely |
| Epic 2: Selecting the Listing Scope | US-003, US-004, US-005, US-006 | Choosing schools, reports and date |
| Epic 3: Scheduling, Submission and Cancellation | US-007, US-008, US-009, US-010 | Running now, running later, backing out |

## How to Access This Module

Menu option S653 "School Deposit Listing" calls the controller program SPM012CL.
The controller prepares a private temporary work file for the selections and opens
the selection screen. The staged controller performs no program-level
authorisation call (no SGM580, no GETUSR); entry is protected by the calling menu
and by IBM i object authority, while school-level access is enforced inside the
main program for any specific school chosen.

| Menu | Option | Called Program |
|---|---|---|
| S653 | School Deposit Listing | SPM012CL |

## Epic 1: Entry and Security

### US-001 | Open the School Deposit Listing module
As a school finance user, I want to open the School Deposit Listing selection
screen from the menu, so that I can request a deposit listing print.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given I am at the menu, when I choose option S653, then a screen titled
  "School Deposit Listing" is displayed showing the current system date and time.
- Given the screen is displayed, when I look at it, then it shows a school field
  (with the hint "(Blank = all authorised schools)"), a Report Date As At field
  pre-filled with today's date, two report checkboxes, Run at Date and Run at Time
  fields, and a command-key help line.
- Given the screen is displayed, when I use the command keys, then Cmd 01 returns
  (cancels) and Cmd 02 opens the multi-school selection.

Business Rules Covered: BR-001, BR-012

User Interface: School Deposit Listing, Key Entry mode
(green-screen title: 'Event performance reporting selection screen' -- carried-over
label; see Known Gaps). Fields: School, Report Date As At, report checkboxes
(1. Details By School, Student # / 2. Summary By School), Run at Date, Run at
Time. Action keys: Cmd 01 Return, Cmd 02 Multi School (Cmd 04 and Cmd 07 hints are
displayed but not actioned by the program).

### US-002 | Be protected from schools I am not authorised for
As a school finance user, I want the system to reject any school I am not
authorised for, so that I cannot request a deposit listing outside my access
rights.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given I enter a school number that does not exist in the school master, when I
  accept the screen, then the message "School selected does not exist." is shown
  and the screen stays open.
- Given I enter an existing school number that I am not authorised for, when I
  accept the screen, then the message "You are not authorised to access this
  school." is shown and the screen stays open (authorisation is checked via the
  user-school access check SGM527).
- Given I enter a school I am authorised for, when I accept the screen, then no
  authorisation error is shown and the school name is displayed next to the school
  field.

Business Rules Covered: BR-003, BR-004

## Epic 2: Selecting the Listing Scope

### US-003 | Request the listing for a single school
As a school finance user, I want to enter one school number, so that the listing
covers exactly that school.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given I enter a valid, authorised school number, when I accept the screen and
  all other validations pass, then the school is recorded in the temporary work
  file (without duplicating an already-present entry) and the run is marked as
  school-specific.
- Given the school field is blank, when I accept the screen, then the run is
  marked as all-schools and nothing is added to the work file by the main program.

Business Rules Covered: BR-002, BR-004, BR-010

### US-004 | Request the listing for several schools at once
As a school finance user, I want to pick several schools with the multi-school
selection, so that one listing covers all of them.

- Priority: P1 (Should Have) | Confidence: High

Acceptance Criteria:
- Given I press Cmd 02, when I complete the multi-school selection subfile and
  confirm a selection, then the screen returns with the school display reading
  "Multi-selected", the school number field becomes read-only, and the selected
  schools are written to the temporary work file by the subfile.
- Given I press Cmd 02, when I back out without selecting any school, then the
  screen returns in normal (single/blank) mode with the school name showing the
  blank-selection hint.

Business Rules Covered: BR-002, BR-010

### US-005 | Request the listing for all schools
As a head-office finance user, I want to leave the school field blank, so that the
listing covers all schools.

- Priority: P1 (Should Have) | Confidence: Medium

Acceptance Criteria:
- Given the school field is blank, when I accept the screen and the other
  validations pass, then the run is marked as all-schools.
- Note for Business Owners: the staged interactive program performs no per-school
  access check on the all-schools path; any restriction of the resulting report to
  my authorised schools would have to happen inside the batch job, whose source is
  not staged (Unable to determine from source code).

Business Rules Covered: BR-002

### US-006 | Choose the report types and the report date as at
As a school finance user, I want to choose which deposit report(s) to print and
for which "as at" date, so that the print reflects exactly the position I need.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given I leave both report checkboxes empty, when I accept the screen, then the
  message "At least one report must be selected." is shown and the screen stays
  open.
- Given I mark one or both report checkboxes with X, when I accept the screen,
  then that selection is passed to the batch job.
- Given I leave the Report Date As At blank, when I accept the screen, then the
  message "Report date as at must not be blank !" is shown.
- Given I enter a date that is not a valid calendar date, when I accept the
  screen, then the format error message is shown and the screen stays open.
- Given the field was left at its default, when I open the screen, then the
  Report Date As At shows today's date.

Business Rules Covered: BR-005, BR-006

## Epic 3: Scheduling, Submission and Cancellation

### US-007 | Run the listing immediately
As a school finance user, I want the print job to be submitted at once when I
leave the run-at fields blank, so that I get the listing without extra steps.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given all validations pass and the Run at Date and Run at Time are both blank,
  when the screen is accepted, then a batch job named SPM013JQ is submitted
  immediately to the system batch job queue (queue taken from system option 8228)
  and a job-queue status message is displayed.

Business Rules Covered: BR-007, BR-011

### US-008 | Schedule the listing for a later date and time
As a school finance user, I want to schedule the print for a later date and time,
so that I can batch the print with other end-of-month reports.

- Priority: P1 (Should Have) | Confidence: High

Acceptance Criteria:
- Given I enter a Run at Date in the past, when I accept the screen, then the
  message "Run at Date cannot be before Current Date." is shown.
- Given I enter a Run at Date without a Run at Time (or a zero time), when I
  accept the screen, then an error message is shown (invalid run-at date, or
  "Run at Time can only be 0 if the Run at Date is blank.").
- Given I enter a Run at Time that is not a valid clock time, when I accept the
  screen, then "Invalid Run at Time entered." is shown.
- Given I enter today's date with a time earlier than now, when I accept the
  screen, then "Invalid Run at Time entered." is shown.
- Given a valid future date and time, when I accept the screen, then the batch
  job SPM013JQ is scheduled for that date and time and the job-queue status
  message is displayed.

Business Rules Covered: BR-007, BR-008, BR-011

### US-009 | Cancel without submitting anything
As a school finance user, I want to back out of the selection, so that no print
job is created and no leftover data remains.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given I am at the selection screen, when I press Cmd 01 (Return), then the
  module ends without submitting a job and the temporary work-file member created
  for this run is deleted.

Business Rules Covered: BR-009, BR-012

### US-010 | Get confirmation that the batch job was submitted
As a school finance user, I want to see a confirmation that my print job was
accepted into the batch queue, so that I know the listing is on its way.

- Priority: P1 (Should Have) | Confidence: High

Acceptance Criteria:
- Given the selection is accepted, when the controller finishes submitting the
  job, then a job-queue status message for job SPM013JQ is displayed.

Business Rules Covered: BR-011

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch report not staged | The content, layout and any security restriction of the printed reports cannot be verified (SPM013JQ source not staged). | US-007, US-008 |
| All-schools path unchecked | The blank-school (all schools) selection runs no per-school access check in the staged interactive program; whether the report is restricted to authorised schools in the batch job is unprovable. | US-005 |
| No controller-level authorisation | The controller makes no SGM580/GETUSR call; entry depends on menu and object authority. Deviation from the family pattern -- to be reviewed. | US-001 |
| Acceptance gate definition absent | The indicator that keeps the screen open while an error is active is not defined in the staged source; behaviour is inferred from control flow. | All stories |
| Date utility stubs | DATGET and DATCHG are staged as placeholders; their exact behaviour cannot be verified. | US-006, US-007, US-008 |

## Considerations for Modernisation

1. Add an explicit entry-point authorisation to the controller (or confirm the
   menu-level control is sufficient by design) and decide how all-schools reports
   are restricted to authorised schools.
2. Replace the temporary work-file hand-off to the batch job with a parameter or
   selection table that is guaranteed to be cleaned up even after abnormal
   termination.
3. Fix the carried-over screen label and the dead command-key hints (Cmd 04,
   Cmd 07); make acceptance an explicit action if the business expects Cmd 07.
4. Align the report-date error wording ("YYYYMM") with the actual DD/MM/YYYY
   validation, or change the validation to match the wording -- pick one.
5. Provide a modern scheduling experience (date/time picker, next-run
   confirmation, job status lookup) instead of a batch-queue message line.

## 9A. Embedded ERD (Business View) (complete ERD embedded below; identical to SPM012-ERD.md)

# School Deposit Listing
## Entity Relationship Diagram (Business View)
> **Module:** School Deposit Listing (SPM012CL / SPM012)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** TBLSTR, MENUPRF, MENUCTL, WRKDLC, SCHUAL (MKTSLP, TBLSTX referenced by called programs -- definitions not staged)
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
| School Master | TBLSTR | School Number | Existence check and name lookup for an entered school number |
| User Menu Profile | MENUPRF | Profile ID (user ID) | Resolves the signed-in user's profile key for the authority check |
| System Control | MENUCTL | (single record, fixed key) | Supplies screen system name and control text |
| User-School Access | SCHUAL | User key + School Number pair | Authority pairs consumed by SGM527 (SPM012's direct reference is commented out) |
| Work Selection (temporary) | WRKDLC | Store/School Number | Temporary list of schools passed to the batch job |
| Sales Team/Staff Access | MKTSLP | User key | "Chain" access consumed by SGM527 -- definition not staged |
| School Activity | TBLSTX | School Number | Active-school flag consumed by SGM527 and SST632 -- definition not staged |

## 2. ERD Diagrams

### Figure 4 -- School Deposit Listing ERD

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ USER_SCHOOL_ACCESS : "authorised for"
    USER_MENU_PROFILE ||--o{ USER_SCHOOL_ACCESS : "supplies user key"
    SCHOOL_MASTER ||--o{ WORK_SELECTION : "picked for this run"
    SCHOOL_MASTER ||--o{ SCHOOL_ACTIVITY : "activity status"
    SALES_TEAM_ACCESS ||--o{ SCHOOL_ACTIVITY : "chain access scoped to"

    SCHOOL_MASTER {
        string SchoolNumber PK
        string SchoolName
        number RegionNumber
        string ShortName
        string AddressLine1
        string PhoneNumber
    }
    USER_MENU_PROFILE {
        string ProfileID PK
        string DefaultMenu
        string DefaultJobDescription
        number UserNumber
    }
    SYSTEM_CONTROL {
        string SystemName
        string SystemNameCentered
        string ScreenName
    }
    USER_SCHOOL_ACCESS {
        string UserKey
        string SchoolNumber
    }
    WORK_SELECTION {
        number StoreSchoolNumber PK
    }
    SALES_TEAM_ACCESS {
        string UserKey PK
        string AccessType
    }
    SCHOOL_ACTIVITY {
        string SchoolNumber PK
        string ActiveFlag
    }
```

Note: SYSTEM_CONTROL is a single-record control entity shown for context; it has
no key relationship to the other entities in this module.

## 3. Entity Definitions

### 3.1 School Master (TBLSTR)

The school (store) master -- one record per school. The module uses it to verify
that an entered school number exists and to display the school name. The
staged definition is the "MMS Store Table" with many fields; only the fields
relevant to this module are listed.

| Field | Type | Business meaning |
|---|---|---|
| School Number (STRNUM) | 3S 0 | Unique school/store number (key) |
| School Name (STRNAM) | 30A | School name, shown next to the school field on screen |
| Short Name (STSHRT) | 8A | Short name of the school |
| Region Number (REGNUM) | 3 0 | Region the school belongs to |
| Address Line 1 (STADD1) | 30A | Postal address line 1 |
| Store Phone No (STPHON) | 20A | School phone number |

### 3.2 User Menu Profile (MENUPRF)

One record per menu user, keyed on the profile ID (the signed-in user ID). The
module chains this file at start-up to resolve the user's profile key value, which
is then used in the school authority check.

| Field | Type | Business meaning |
|---|---|---|
| Profile ID (MENPRF) | 10A | User profile identifier (key) -- the signed-in user ID is chained against it |
| Default Menu (MENDEF) | 6A | User's default menu |
| Default Job Description (MENJBD) | 10A | Default job description |
| Override Output Queue (MENPRQ) | 10A | User's output-queue override |
| User Override Job Queue (MENUJQ) | 10A | User's job-queue override |
| Default G/L Company (MENCMP) | 3S 0 | Default general-ledger company |
| User Number (MENUSR) | 5 0 | Numeric user number |

Note: the 50-character profile key fields used by the program (INUSR# / ADDMENUSR)
have no staged definition; the staged MENUCTL definition appears truncated (no key
section). See Known Gaps.

### 3.3 System Control (MENUCTL)

Single-record system control file. The program opens it, reads the one record
(fixed key) and closes it; it supplies the screen system name text and the screen
control line.

| Field | Type | Business meaning |
|---|---|---|
| System Name (CTLNAM) | 40A | System name |
| System Name Centered (CTLCTR) | 40A | System name for centered screen display (shown at top of the screen) |
| Short Name (CTLSHT) | 10A | System short name |
| Screen Name (CTLSCR) | 78A | Screen control text (shown at the bottom of the screen) |

### 3.4 User-School Access (SCHUAL)

Pairs of user and school that grant access. Consumed by the authority-check
program SGM527 (a user-school pair found here grants access directly). SPM012's
own direct reference to this file is commented out in the staged source (change
12012); the check now happens inside SGM527.

| Field | Type | Business meaning |
|---|---|---|
| User Key | (not staged) | User identifier part of the pair |
| School Number | (not staged) | School the user may access |

Field-level definition: Unable to determine from source code (file definition not
staged with field list for this module's context).

### 3.5 Work Selection -- temporary (WRKDLC)

Temporary multi-member work file used to hand the selected schools from the
interactive session to the batch job. The controller creates a private member per
run; the main program (single-school mode) or the multi-select subfile (multi mode)
writes one record per selected school, keyed by store/school number. The staged
definition ("Delivery Charge Work File") shows the structure:

| Field | Type | Business meaning |
|---|---|---|
| Billing Store (WSTORE) | 3 0 | Selected school/store number (key) -- the only field this module populates |
| Billing Dept (WDEPT) | 3 0 | Department -- not used by this module |
| Total Charges (WCHARG) | 9 2 | Charge amount -- not used by this module |
| Type D/T/O Charges (WCAMTD, WCAMTT, WCAMTO) | 9 2 each | Charge breakdown -- not used by this module |

### 3.6 Sales Team/Staff Access (MKTSLP) -- referenced via SGM527

Holds sales-team/staff access records. SGM527 walks the user's records and grants
access when the record type is "chain" (C) and the school is active in TBLSTX.
Definition not staged: field-level detail Unable to determine from source code.
Access types seen in the staged SGM527 source: C (chain); R (region) and D
(district) and S (store) branches are present but commented out in the current
version.

### 3.7 School Activity (TBLSTX) -- referenced via SGM527 / SST632

Holds the active flag per school (STBSCI, "Y" = active). Used by SGM527 to gate
chain access and by the multi-select subfile SST632 to offer only active schools.
Definition not staged: field-level detail Unable to determine from source code.

## 4. Relationship Descriptions

- SCHOOL_MASTER ||--o{ USER_SCHOOL_ACCESS ("authorised for"): each school can be
  authorised to many users; each user-school pair references one school. Consumed
  by SGM527 when a specific school number is entered.
- USER_MENU_PROFILE ||--o{ USER_SCHOOL_ACCESS ("supplies user key"): the
  signed-in user's profile record (chained by user ID at start-up) supplies the
  profile key that participates in the authority lookup. Users without a profile
  record get a zero key and therefore fail any specific-school authority check.
- SCHOOL_MASTER ||--o{ WORK_SELECTION ("picked for this run"): each selected
  school written to the temporary work file exists in the school master; a run can
  pick many schools (or none, for an all-schools run).
- SCHOOL_MASTER ||--o{ SCHOOL_ACTIVITY ("activity status"): each school has an
  activity record; chain access and the multi-select list depend on the active
  flag.
- SALES_TEAM_ACCESS ||--o{ SCHOOL_ACTIVITY ("chain access scoped to"): a
  chain-type sales-team/staff record authorises every school that is active.

## 5. Key Design Notes

1. The authority model is two-level: (a) a direct user-school pair in SCHUAL, or
   (b) a chain-type sales-team/staff record in MKTSLP combined with the school's
   active flag in TBLSTX. Both checks live in the shared program SGM527; SPM012
   only calls it and reacts to the Y/other result.
2. The hand-off to the batch job is deliberately side-channel: a per-run member of
   a temporary work file (WRKDLC) plus a one-character flag ("specific/multi"
   versus "all schools"). The member name itself travels as a job parameter.
3. The school-master reference in SPM012 uses a two-field key (profile key +
   school number) against a staged school-master definition keyed on school number
   alone; the effective keying in production is Unable to determine from source
   code.
4. MENUCTL and MENUPRF are read-only lookups for the screen and the user; WRKDLC
   is the only file the module writes to.
5. SCHUAL is intentionally NOT opened by the current SPM012 (file reference
   commented out, change 12012) -- access checking was consolidated into SGM527 in
   2012 (change 110112).

## 6. Known Gaps and Migration Notes

- MKTSLP and TBLSTX definitions are not staged; their field lists are: Unable to
  determine from source code.
- The SCHUAL definition staged in the subprogram set is used by SGM527, not by
  SPM012; field-level detail for this module's context is: Unable to determine
  from source code.
- INUSR# / ADDMENUSR (50-character profile key fields) have no staged definition;
  the staged MENUCTL definition appears truncated (no key section).
- On migration: replace the WRKDLC member hand-off with an explicit selection
  parameter or table; keep SCHUAL/MKTSLP/TBLSTX checks inside a single shared
  authority service (as SGM527 already is); carry the "all schools" semantics as an
  explicit scope parameter with a defined restriction rule.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for S653 School Deposit Listing, from staged source SPM012CL_School_Deposit_Listing |
## 10. Validation Rules

All rules run on every screen accept (after the error line is cleared); a failure
displays the message on the error line and re-displays the screen.

| Rule | Field | Check | Source of check | Message on failure |
|---|---|---|---|---|
| School exists | School number | Lookup in TBLSTR (key: profile key + school number) | SPM012 CHKSTR | "School selected does not exist." |
| School authorised | School number + user | SGM527 returns 'Y' (SCHUAL pair or chain access to active school) | SPM012 CHKSTR / SGM527 | "You are not authorised to access this school." |
| Report date as at entered | Report date as at | Non-blank | SPM012 | "Report date as at must not be blank !" |
| Report date as at valid | Report date as at | Valid calendar date DD/MM/YYYY (leap-year aware) | SGM525 | "Report date as at must be in YYYYMM format." (verbatim; wording inconsistent with the check) |
| Report date year range | Report date as at | Within permitted year range | DAT506 | Validator-supplied message |
| Report selected | Report checkboxes | At least one box = 'X' | SPM012 | "At least one report must be selected." |
| Run-at date present | Run-at date | Non-zero when run-at time is non-zero | SPM012 | "Invalid Run at Date entered." |
| Run-at date valid | Run-at date | Valid date + year range | DAT505 / IDATE / DAT506 | "Invalid Run at Date entered." or validator message |
| Run-at date not past | Run-at date | Century + date >= system century + date | SPM012 (DATCHG conversion) | "Run at Date cannot be before Current Date." |
| Run-at time present | Run-at time | Non-zero when run-at date is entered | SPM012 | "Run at Time can only be 0 if the Run at Date is blank." |
| Run-at time valid | Run-at time | 0-235959, minutes 0-59, seconds 0-59 | SPM012 | "Invalid Run at Time entered." |
| Run-at time not past (today) | Run-at time | If run-at date = today, time >= system time | SPM012 | "Invalid Run at Time entered." |

## 11. Business Objects

| Business object | Representation in this module |
|---|---|
| Deposit listing run request | The seven parameters SPM012 returns to the controller: report date as at, report 1 flag, report 2 flag, school-selection flag (specific/all), run-at date, run-at time, cancel/accept code |
| Selected school set | Records in the per-run WRKDLC member (one per school, keyed by store number); empty for an all-schools run |
| School (authorised) | TBLSTR record confirmed by existence lookup; authority confirmed by SGM527 |
| User context | MENUPRF record for the signed-in user ID (profile key value) plus the system date |
| Batch job descriptor | Job name SPM013JQ, job queue from option 8228, optional schedule date/time |

## 12. Database Analysis

### 12.1 TBLSTR (School Master)

Keyed on school number (STRNUM, 3S 0). Read-only in this module: one lookup per
screen accept when a specific school is entered; supplies the school name for
display. Full field list in the staged TBLSTR.pf ("MMS Store Table").

### 12.2 MENUPRF (User Menu Profile)

Keyed on profile ID (MENPRF, 10A); chained once at start-up with the signed-in
user ID. Read-only. The resolved 50-character profile key field (INUSR#/
ADDMENUSR) is used as the first key component of the TBLSTR lookup and as the
user argument of SGM527. Field-level definitions of INUSR#/ADDMENUSR are not
staged (the staged MENUCTL definition appears truncated, without a key section):
Unable to determine from source code.

### 12.3 MENUCTL (System Control)

Single record, chained with the fixed key 1 right after the OPEN, then the file
is CLOSEd. Read-only. Supplies the centered system name and the screen control
line text shown on the screen.

### 12.4 WRKDLC (Temporary Work Selection)

Unique file keyed on store number (WSTORE), multi-member; overridden to a
per-run member created by the controller. The module writes at most one record
(single-school mode, only when the key is new). All other fields (department,
charge amounts) are not used by this module.

### 12.5 SCHUAL (User-School Access)

NOT opened by the current SPM012 -- its F-spec is commented out (change 12012).
It is opened by SGM527, which chains the (user, school) pair directly as the
first authority path. Field list for this module's context: Unable to determine
from source code.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ USER_SCHOOL_ACCESS : "authorised for"
    USER_MENU_PROFILE ||--o{ USER_SCHOOL_ACCESS : "supplies user key"
    SCHOOL_MASTER ||--o{ WORK_SELECTION : "picked for this run"
    SCHOOL_MASTER ||--o{ SCHOOL_ACTIVITY : "activity status"
    SALES_TEAM_ACCESS ||--o{ SCHOOL_ACTIVITY : "chain access scoped to"

    SCHOOL_MASTER {
        string SchoolNumber PK
        string SchoolName
        number RegionNumber
        string ShortName
        string AddressLine1
        string PhoneNumber
    }
    USER_MENU_PROFILE {
        string ProfileID PK
        string DefaultMenu
        string DefaultJobDescription
        number UserNumber
    }
    SYSTEM_CONTROL {
        string SystemName
        string SystemNameCentered
        string ScreenName
    }
    USER_SCHOOL_ACCESS {
        string UserKey
        string SchoolNumber
    }
    WORK_SELECTION {
        number StoreSchoolNumber PK
    }
    SALES_TEAM_ACCESS {
        string UserKey PK
        string AccessType
    }
    SCHOOL_ACTIVITY {
        string SchoolNumber PK
        string ActiveFlag
    }
```

## 13. Data Flow

1. Signed-in user ID (system-provided) -> MENUPRF chain -> profile key value
   (INUSR#) used for the TBLSTR lookup key and the SGM527 call.
2. System date: DATGET -> DATCHG (SYS to century + YYMMDD) for run-at-date
   comparisons; DATE10 -> screen date (with century); DAT507 -> report date
   default (DMY to YMD).
3. User input (school, date as at, reports, run-at date/time) -> validation
   (TBLSTR, SGM527->SCHUAL/MKTSLP/TBLSTX, SGM525, DAT505, DAT506, IDATE, DATCHG)
   -> error message or acceptance.
4. Accepted school (single) -> WRKDLC member record (WSTORE). Accepted multi
   selection -> WRKDLC member records (written by SST632).
5. Accepted parameters -> controller -> SPM013JQ job parameters (date as at as
   8-character YYYYMMDD, report flags, specific/all flag, member name) -> batch
   report (content: Unable to determine from source code).
6. Option 8228 (MENU16) -> job queue name -> SBMJOB; job name -> MSGJOBQ status.

## 14. User Interface Analysis

Screen: SCRN1 of SPM012FM (24x80). (green-screen title: 'Event performance
reporting selection screen' -- carried-over label; the visible title field reads
"School Deposit Listing").

| Area (line:col) | Item | Type | Business meaning / behaviour |
|---|---|---|---|
| 1:20 | TITLE | Display (40A) | Literal title "School Deposit Listing" |
| 1:2 | CTLCTR | Display | Centered system name (MENUCTL) |
| 1:65 | Date: / SCDATE | Display (8Y, DD/MM/YYYY edit) | Current system date with century (DATE10) |
| 2:65 | Time: / TIME | Display (HH:MM:SS) | Current system time |
| 6:10 / 6:23 | School.....: / WTRNUM | Input (3Y, Z edit) | School number; blank = all schools; write-protected after multi-select |
| 6:28 | WTRNAM | Display (40A) | School name, or "(Blank = all authorised schools)", or "Multi-selected" |
| 9:10 / 9:30 | Report Date As At: / WASDT | Input (8Y, DD/MM/YYYY) | Report date as at; default today; mandatory |
| 12:10-14:33 | Report(s) Include (X) | Static + 2 inputs (1A each) | Box 1: "1. Details By School, Student #" (WREP1); Box 2: "2. Summary By School" (WREP2); enter 'X' |
| 18:10 / 18:30 | Run at Date.......: / WWRUND | Input (8Y, DD/MM/YYYY) | Optional; blank + blank time = run immediately |
| 19:10 / 19:30 | Run at Time.......: / WRUNTM | Input (6Y, HH:MM:SS) | Optional; required when run-at date entered |
| 21:10 | ERROR | Display (60A, blue/highlight) | Validation error message line |
| 22:2 | CTLSCR | Display (78A) | Screen control text (MENUCTL) |
| 23:2 / 23:26 / 23:54 | Command help | Static | "Cmd 01 = Return", "Cmd 02 = Multi School", "Cmd 07 = Accept Selections" |
| 24:26 | Command help | Static | "Cmd 04 = Multi Course Unit" |

Command functions defined: CF01, CF02, CF04, CF07. Only Cmd 01 and Cmd 02 are
tested in the staged RPG code; Cmd 04 and Cmd 07 have no corresponding handling
(acceptance occurs automatically once validation passes on a normal accept).
Screen size: 24 lines x 80 columns.

## 15. Reports

The module submits one batch job (SPM013JQ) that produces the deposit listing.
Two report types can be selected and are passed to the job as flags:

| Report | Label on screen | Content |
|---|---|---|
| Report 1 | 1. Details By School, Student # | Unable to determine from source code (SPM013JQ not staged) |
| Report 2 | 2. Summary By School | Unable to determine from source code (SPM013JQ not staged) |

Selections are independent (both may be marked). Scope: the work-file member
(specific/multi schools) or all schools (blank selection), for the given report
date as at. No printer file is staged with this module; the report layout and
sort order are: Unable to determine from source code.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Purpose | Where staged / availability |
|---|---|---|---|
| MBRGET | SPM012CL | Next available work-file member name | 01_SOURCE_FILE\_SUBPROGRAMS (JDA) -- Available |
| ADDMBR | SPM012CL | Add member to WRKDLC | 01_SOURCE_FILE\_SUBPROGRAMS (JDA) -- Available |
| SPM012 | SPM012CL | Selection/validation main program | this folder -- Available |
| ZAPMBR | SPM012CL | Delete member on cancel | 01_SOURCE_FILE\_SUBPROGRAMS (JDA) -- Available |
| MENU16 | SPM012CL | Option 8228 -> job queue name | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction -- Available |
| SPM013JQ | SPM012CL (SBMJOB) | Batch deposit listing report | not staged -- Not found |
| MSGJOBQ | SPM012CL | Job-queue status message | CTLSRC -- Available |
| SST632 | SPM012 | Multi-school selection subfile | 01_SOURCE_FILE\_SUBPROGRAMS -- Available |
| SGM527 | SPM012 (CHKSTR) | School authority check | 01_SOURCE_FILE\_SUBPROGRAMS (CTLSRC) -- Available |
| DATE10 | SPM012 (INIT) | System date with century for screen | CTLSRC -- Available |
| DAT507 | SPM012 (INIT, main loop) | DMY to YMD date conversion | CTLSRC -- Available |
| SGM525 | SPM012 (main loop) | Calendar-date validity check | 01_SOURCE_FILE\_SUBPROGRAMS (CTLSRC) -- Available |
| DAT506 | SPM012 (main loop, x2) | Permitted year-range check | 01_SOURCE_FILE\_SUBPROGRAMS (CTLSRC) -- Available |
| DAT505 | SPM012 (main loop) | Century/date derivation for run-at date | 01_SOURCE_FILE\_SUBPROGRAMS (CTLSRC) -- Available |
| IDATE | SPM012 (main loop) | System-date validity check | 01_SOURCE_FILE\_SUBPROGRAMS (CTLSRC) -- Available |
| DATCHG | SPM012 (main loop, INIT) | Date format conversion SYS to YMD | staged 3-line placeholder only -- Not found |
| DATGET | SPM012 (INIT) | Retrieve system date | staged 3-line placeholder only -- Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SPM012FM | SCRN1 (24x80) | SPM012 (workstation) |
| SST632FM | (staged with SST632) | SST632 (callee -- multi-select subfile) |

## 17. Error Handling

- All validation errors are non-fatal: the message is displayed on the screen
  error line (indicators set per rule: school errors 21/23; report-date-as-at
  errors 26; report-selection errors 27/28; run-at-date errors 31; run-at-time
  errors 32), the screen is re-displayed, and the user corrects and re-accepts.
  The error line is cleared at the start of each accept cycle.
- Cancel (Cmd 01) is not an error: it returns a distinct cancel code and the
  controller performs cleanup (ZAPMBR) without submitting a job.
- The acceptance gate is a computed indicator (KG): when no error indicator is
  active, the work-file write runs and the accept code is returned. The KG
  indicator definition is absent from the staged member (see Section 23.3).
- No EXFMT/exception handler (EXCPT) is present; no program-level error recovery
  beyond screen re-display exists in SPM012.
- CLP level: no error handling beyond the cancel-code branch; ADDMBR includes its
  own retry logic (staged JDA source).

## 18. Security

- Entry point: the staged CLP contains NO authorisation call (no SGM580, no
  GETUSR, no SGM527). Access to the module is therefore enforced by the calling
  menu and by IBM i object authority. This is a DEVIATION from the common
  family pattern (SGM580 in the CLP) and is flagged for business review.
- School-level authorisation (in-RPG): for every specific school entered, SGM527
  is called with the user's profile key and the school number; the school is
  accepted only when the user-school pair exists in SCHUAL or the user has
  chain-type sales-team/staff access (MKTSLP) and the school is active
  (TBLSTX). Users without a MENUPRF record fail this check for any specific
  school (zero profile key).
- Multi-school selection: SST632 enforces per-school authority itself (staged
  source: active-school check via TBLSTX plus SGM527 call).
- All-schools (blank) selection: no per-school authority check runs in the staged
  interactive program; whether SPM013JQ restricts the all-schools report to the
  user's authorised schools is: Unable to determine from source code.
- Work-file member: private per run (named by MBRGET); the member name is passed
  to the batch job as a parameter, so a job run by another user could in
  principle reference it -- no further restriction is visible in the staged
  source.

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S653 School Deposit Listing] --> CLP[SPM012CL controller]
    CLP --> MBR[MBRGET]
    CLP --> ADM[ADDMBR]
    CLP --> RPG[SPM012 selection and validation]
    CLP --> M16[MENU16 option 8228 job queue]
    CLP --> SBM[SBMJOB submit]
    SBM --> JQ[SPM013JQ batch report job]
    CLP --> MJQ[MSGJOBQ status message]
    CLP --> ZAP[ZAPMBR on cancel]
    RPG --> S632[SST632 multi-school subfile]
    RPG --> S527[SGM527 school authority check]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> S525[SGM525]
    RPG --> D506[DAT506]
    RPG --> D505[DAT505]
    RPG --> IDT[IDATE]
    RPG --> DCHG[DATCHG]
    RPG --> DGET[DATGET]
    S632 --> TBX[TBLSTX active flag]
    S632 --> S527b[SGM527]
    S527 --> SCH[SCHUAL user-school pairs]
    S527 --> MKT[MKTSLP sales team access]
    S527 --> TBX2[TBLSTX active flag]
```

| Level | Program | Called programs |
|---|---|---|
| 0 | Menu S653 | SPM012CL |
| 1 | SPM012CL | MBRGET, ADDMBR, SPM012, ZAPMBR, MENU16, SPM013JQ (via SBMJOB), MSGJOBQ |
| 2 | SPM012 | SST632, SGM527, DATE10, DAT507, SGM525, DAT506, DAT505, IDATE, DATCHG, DATGET |
| 2 | SST632 | SGM527 (+ TBLSTX read) |
| 3 | SGM527 | (none -- file reads only: SCHUAL, MKTSLP, TBLSTX) |
| 1 (batch) | SPM013JQ | Not staged -- calls Unable to determine from source code |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    UI[SPM012FM selection screen] --> RPG[SPM012 session program]
    CLP[SPM012CL controller] --> RPG
    RPG --> AUTH[SGM527 authority check]
    AUTH --> A1[SCHUAL]
    AUTH --> A2[MKTSLP]
    AUTH --> A3[TBLSTX]
    RPG --> VAL[Date services: DATE10 DAT507 SGM525 DAT505 DAT506 IDATE DATCHG DATGET]
    RPG --> S632[SST632 multi-select]
    RPG --> WK[WRKDLC work file member]
    CLP --> WK
    CLP --> HC[MBRGET ADDMBR ZAPMBR member housekeeping]
    CLP --> SUB[Menu option and queue: MENU16 option 8228]
    CLP --> JOB[SPM013JQ batch report]
    JOB --> WK
    JOB --> OUT[Report output: Unable to determine from source code]
```

## 21. Logical Architecture

- Presentation: one 24x80 green-screen selection form (SCRN1) plus the shared
  multi-school subfile (SST632FM) reached via a command key.
- Session logic: OPM RPG program SPM012 with a single screen loop and three
  subroutines (INIT, CHKSTR, WRTDTA); all business checks inline except
  authority (SGM527) and multi-select (SST632).
- Services: shared date/format utilities (DATE10, DAT505, DAT506, DAT507, SGM525,
  IDATE, DATCHG, DATGET) and job-queue utilities (MENU16, MSGJOBQ).
- Persistence: read-only master/control files (MENUCTL, MENUPRF, TBLSTR, plus
  SGM527's SCHUAL/MKTSLP/TBLSTX); the only write target is the per-run WRKDLC
  member.
- Batch: OPM job SPM013JQ submitted to a configurable job queue (option 8228),
  immediately or scheduled (SCDDATE/SCDTIME), reading the selections from the
  named WRKDLC member.

## 22. Diagram Index

| Figure | Title | Section | Rendered file |
|---|---|---|---|
| 1 | Process Flow | 5.2 (also section 8, Business Rules Wiki 5) | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency Graph | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Program Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.6 and 9A | diagrams/fig4_erd.jpg |

All four figures exist in this document as mermaid source blocks and are to be
rendered separately; no images are embedded in this document.

## 23. Technical Observations

### 23.1 Code Complexity

Moderate and well-structured for OPM: one screen loop with a long but linear
validation sequence, two small subroutines (CHKSTR, WRTDTA), and a thin CLP
wrapper. The run-at date/time validation block (about 100 lines) is the longest
section. No recursion, no subfiles in SPM012 itself (multi-select is delegated to
SST632). Complexity hotspot: the interplay of computed indicator KG with the
error indicators 21/23/26/27/28/31/32, where the KG definition is not visible in
the staged member.

### 23.2 Notable Patterns

- Work-file hand-off pattern: MBRGET -> ADDMBR -> OVRDBF before the session;
  ZAPMBR on cancel; member name passed to the batch job as a parameter. Same
  pattern as sibling listing controllers.
- Option-driven job queue: MENU16 with option 8228 selects the batch queue.
- Authority consolidated in SGM527 (2012 change): the program stopped opening
  SCHUAL directly and delegates the whole authority decision (including the
  sales-team/staff chain-access extension) to the shared check program.
- Indicator-based screen locking: a computed indicator (KG) gates acceptance
  rather than an explicit error counter.
- Fixed-format change markers in columns 1-5 (for example '~', 's', 'H', '|',
  'tlh--', '07046', '11012', '12012') on ACTIVE code lines (column 7 = space);
  these are NOT commented-out code. Column 7 was verified for every line before
  any "commented out" claim in this document.

### 23.3 Missing Documentation

- SPM013JQ (batch report) is not staged: report content, layout, sort order,
  printer file and any per-user restriction are all: Unable to determine from
  source code.
- KG indicator: no K-spec/I-spec in the staged member; the exact indicator
  composition is: Unable to determine from source code.
- INUSR# / ADDMENUSR: no staged definition; the staged MENUCTL.pf appears
  truncated (no key section, no 50-character field): Unable to determine from
  source code.
- MKTSLP and TBLSTX definitions not staged (used by SGM527/SST632): field-level
  detail Unable to determine from source code.
- DATGET and DATCHG staged only as 3-line placeholders: exact behaviour Unable to
  determine from source code.

### 23.4 Commented-out / removed code

Verified: 0 lines with '-' in column 7; 108 lines with '*' in column 7.

| Location | Commented-out code | Interpretation |
|---|---|---|
| F-spec area, line 15 | '12012F*SCHUAL IF E K DISK' (column 7 = '*') | Direct SCHUAL access removed in change 12012; authority moved into SGM527 (per header change 110112: "Include check for sales team/staff file for user access stores") |
| CHKSTR, lines 309-312 | Old access-check block: chain to SCHUAL, SETOF indicator 21 branch, ELSE marker (column 7 = '*') | Superseded by the active SGM527 call (lines 303-308, column 7 = space, ACTIVE) |
| WRTDTA, lines 263-278 | 16-line block: walk TBLSTR, chain SCHUAL, write each school to the work file (column 7 = '*') | Old "write all user schools" logic; superseded by single-school write + SST632 multi-select |
| Main loop, line 119 | 'C* MOVE *BLANKS ERROR' (column 7 = '*') | Cleared-error line after the report-selection check; cosmetic |
| CLP, line 44 | '/* GOTO INTERACT */' | Remnant of a former interactive/branching path |

Active lines that look like comments but are NOT (column 7 = space): line 259
('tlh--' marker, WTRNUM = 0 branch), line 260 ('07046' marker, all-schools flag),
lines 304-308 and 313-316 ('|' and '--' markers, the active SGM527 call and its
error branch).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability | Used by |
|---|---|---|
| TBLSTR | Available (definition staged, MMSRC/CTLSRC family) | SPM012 (school lookup) |
| MENUPRF | Available (CTLSRC, definition staged) | SPM012 (user profile) |
| MENUCTL | Available (CTLSRC, definition staged) | SPM012 (control record) |
| WRKDLC | Available (temporary work file, definition staged) | SPM012CL / SPM012 / SPM013JQ |
| SCHUAL | Available (definition staged) | SGM527 (SPM012's direct reference commented out) |
| MKTSLP | Not found | SGM527 (chain access) |
| TBLSTX | Not found | SGM527, SST632 (active flag) |

### A.2 Programs

| Program | Availability | Called by |
|---|---|---|
| SPM012 | Available (SCSRC, staged) | SPM012CL |
| SPM013JQ | Not found | SPM012CL (SBMJOB) |
| SGM527 | Available (CTLSRC, staged) | SPM012, SST632 |
| SGM525 | Available (CTLSRC, staged) | SPM012 |
| SST632 | Available (staged, real content) | SPM012 |
| DATE10 | Available (CTLSRC) | SPM012 |
| DAT507 | Available (CTLSRC) | SPM012 |
| DAT505 | Available (CTLSRC, staged) | SPM012 |
| DAT506 | Available (CTLSRC, staged) | SPM012 |
| IDATE | Available (CTLSRC, staged) | SPM012 |
| DATGET | Not found (3-line placeholder staged) | SPM012 |
| DATCHG | Not found (3-line placeholder staged) | SPM012 |
| MBRGET | Available (JDA, staged) | SPM012CL |
| ADDMBR | Available (JDA, staged) | SPM012CL |
| ZAPMBR | Available (JDA, staged) | SPM012CL |
| MENU16 | Available (staged) | SPM012CL |
| MSGJOBQ | Available (CTLSRC) | SPM012CL |

### A.3 Display Files

| File | Availability | Used by |
|---|---|---|
| SPM012FM | Available (staged) | SPM012 |
| SST632FM | Available (staged with SST632) | SST632 |

### A.4 Printer Files

| File | Availability | Used by |
|---|---|---|
| (none staged) | Not found | SPM013JQ report output: Unable to determine from source code |

### A.5 Summary

- Staged and available: 13 programs, 5 database files, 2 display files.
- Not found: SPM013JQ (batch job), DATGET and DATCHG (placeholder-only),
  MKTSLP and TBLSTX (file definitions), report printer file.

## Appendix B: Source Code Listing

| File | Lines | Staged path |
|---|---|---|
| SPM012CL.CLP | 76 | 01_SOURCE_FILE\SPM012CL_School_Deposit_Listing\SPM012CL.CLP |
| SPM012.RPG | 375 | 01_SOURCE_FILE\SPM012CL_School_Deposit_Listing\SPM012.RPG |
| SPM012FM.DSPF | 104 | 01_SOURCE_FILE\SPM012CL_School_Deposit_Listing\SPM012FM.DSPF |

Full text is in the staged source folder; no source is reproduced inline in this
document.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md), S601-S765 batch instructions (md only, mermaid source in-line, no image rendering) |

## Appendix D: Program Call Matrix

SPM012CL.CLP:

| Target | Purpose | Where staged |
|---|---|---|
| MBRGET | Next work-file member name | _SUBPROGRAMS (JDA) |
| ADDMBR | Add member to WRKDLC | _SUBPROGRAMS (JDA) |
| SPM012 | Interactive selection/validation | this folder |
| ZAPMBR | Delete member on cancel | _SUBPROGRAMS (JDA) |
| MENU16 | Option 8228 -> job queue | SST930 folder |
| SPM013JQ | Batch report (SBMJOB) | Not found |
| MSGJOBQ | Queue status message | CTLSRC |

SPM012.RPG:

| Target | Purpose | Where staged |
|---|---|---|
| MENUCTL | Control record (file, key 1) | _SUBPROGRAMS |
| MENUPRF | User profile chain (file) | _SUBPROGRAMS |
| TBLSTR | School master chain (file) | _SUBPROGRAMS |
| WRKDLC | Work-file write (file) | _SUBPROGRAMS |
| SST632 | Multi-school subfile | _SUBPROGRAMS |
| SGM527 | School authority check | _SUBPROGRAMS |
| DATE10 | Screen date | CTLSRC |
| DAT507 | Date conversion | CTLSRC |
| SGM525 | Calendar check | _SUBPROGRAMS |
| DAT506 | Year-range check (x2) | _SUBPROGRAMS |
| DAT505 | Century/date derivation | _SUBPROGRAMS |
| IDATE | System-date check | _SUBPROGRAMS |
| DATCHG | Format conversion (x2) | placeholder only -- Not found |
| DATGET | System date | placeholder only -- Not found |
