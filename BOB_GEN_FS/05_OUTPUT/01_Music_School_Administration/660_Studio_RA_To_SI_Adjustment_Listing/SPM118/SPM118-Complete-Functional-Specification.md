# SPM118 -- Studio RA To SI Adjustment Listing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Status | Mermaid source in this document |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 (also in the embedded Business Rules Wiki, section 5) |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.9 (also in the embedded ERD, section 9A) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (complete Business Rules Wiki embedded)
9. User Stories (complete User Stories embedded)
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

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SPM118CL.CLP | 72 | 01_SOURCE_FILE\SPM118CL_Studio_RA_To_SI_Adjustment_Listing\SPM118CL.CLP |
| SPM118.RPG | 387 | 01_SOURCE_FILE\SPM118CL_Studio_RA_To_SI_Adjustment_Listing\SPM118.RPG |
| SPM118FM.DSPF | 103 | 01_SOURCE_FILE\SPM118CL_Studio_RA_To_SI_Adjustment_Listing\SPM118FM.DSPF |

Column 7 audit of SPM118.RPG: 0 lines have '-' in column 7, 104 lines have '*'
in column 7 (descriptive comments). Change markers ("tlh--", "12012", "|",
"--") appear in columns 1-5 of ACTIVE lines (column 7 space) and are not
comment markers.

### 1.2 Scope

The **Studio RA To SI Adjustment Listing** (menu S660) is a batch-print
request module. A user selects a report month (YYYYMM), a school scope (blank
= all authorised schools, a single school number, or a multi-school
selection), and which of two report layouts to include (report 1 "Details by
School,Student/Payee#", report 2 "Summary By School"); optionally the user
schedules the run for a later date and time. On acceptance the controller
submits a batch job (job name SDO_RACI, program SPM119JQ) to the job queue
named by system option 8228, passing the selections and a per-run work file
member name. The listing itself is produced by SPM119JQ, which is **not
staged**; its layout is outside this specification. Companion sources staged
in other folders (SST632, SGM525, SGM527, DATE10, DAT505, DAT506, IDATE,
MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ and the file definitions TBLSTR,
MENUPRF, MENUCTL, WRKDLC, OPTIONS) were read to document interfaces; their
internal behaviour is summarised only where needed.

## 2. Program Overview

### 2.1 SPM118CL -- CL Controller

OPM CL program (72 lines, written 11 Mar 2013, Janice Tay). Responsibilities:

1. Generate a unique work file member name (MBRGET) and create it in the
   work file WRKDLC (ADDMBR); override WRKDLC to that member (OVRDBF).
2. Call the selection screen program SPM118 with seven parameters (report
   month, two report flags, school-scope flag, run date, run time, and a
   two-character return command code).
3. If the return code is 'KA' (Return): remove the work file member (ZAPMBR)
   and end.
4. Otherwise: fetch the batch job queue name from system option 8228 (MENU16),
   submit the batch job (SBMJOB) that calls SPM119JQ with the report month,
   report flags, school-scope flag, and work file member name -- scheduled
   with SCDDATE/SCDTIME when a run date/time was entered, otherwise
   immediate -- under job name SDO_RACI; then call MSGJOBQ for the job-queue
   status display.
5. Clear all file overrides (DLTOVR FILE(*ALL)) and end.

The controller performs **no user authority check** (no SGM580, GETUSR, or
SGM527 call); see section 18.

### 2.2 SPM118 -- Selection Screen RPG

OPM fixed-format RPG (387 lines, written 11 Mar 2013, Janice Tay). File
spec: SPM118FM (workstation display), MENUCTL (ifc, disk, external
description), TBLSTR (ifc, keyed, disk), MENUPRF (ifc, keyed, disk), WRKDLC
(update, keyed, disk). Entry parameter list: report month (numeric 6 0),
report 1 flag (char 1), report 2 flag (char 1), school-scope flag (char 1),
run at date (numeric 6 0), run at time, and cancel/accept code (char 2).

Structure: initialisation subroutine (INIT), one interactive loop over
record format SCRN1 (EXFMT) with command-key routing (Cmd 01 Return, Cmd 02
Multi School, Cmd 07 Accept Selections), validation blocks (school via
subroutine CHKSTR; report month; report selection; run date/time), an accept
branch that runs subroutine WRTDTA (write the school selection to the work
file) and returns 'OK', and a message E-table (11 messages, TTL title text,
DSC caption text).

### 2.3 SPM118FM -- Display File

DDS display file (103 lines, one record format SCRN1, 24 x 80). Control
functions CF01, CF02, CF07; KEEP; BLINK; PRINT; MSGLOC(24); control-spaced
input default (CHGINPDFT(CS)). Fields: school number and school name display,
title, report month, two one-character report flags, run at date, run at
time, error line, system date, system time, and two same-named heading fields
(CTLCTR, CTLSCR) matching MENUCTL. Static text: green-screen title "Event
performance reporting selection screen", the "School", "Report Month..",
"Report(s) Include", "1. Details by School,Student/Payee#", "2. Summary By
School", "Run at Date......", "Run at Time......" labels with format hints,
and the command hints "Cmd 01 = Return", "Cmd 02 = Multi School", "Cmd 07 =
Accept Selections".

## 3. Functional Specification

### 3.1 SPM118CL -- Work Member Preparation and Program Launch

The controller declares the parameter variables (report month 6 0, report
flags, school-scope flag, run date/time, cancel code, member name, option
look-up and control-queue variables). It then:

1. CALL MBRGET PARM(&MBR1) -- MBRGET reads the roll counter file MBRROLL and
   returns a unique member name (letter 'M' plus a running number),
   incrementing or creating the counter record.
2. CALL ADDMBR PARM('WRKDLC' &MBR1) -- ADDMBR (JDA utility) adds the member
   to WRKDLC, retrying up to eight times on file-busy conditions.
3. OVRDBF FILE(WRKDLC) MBR(&MBR1) -- the rest of the job (including the
   called programs) sees only this member of WRKDLC.
4. CALL SPM118 with the seven parameters; the report month, report flags,
   school-scope flag, and run date/time start at zero/blank.

### 3.2 SPM118 -- Initialisation

Before the first screen display the program:

1. Opens, chains, and closes MENUCTL (chain error 99 not tested); the chained
   record feeds the same-named display fields (system name centered, screen
   name) via normal display processing.
2. Chains MENUPRF on the signed-in user profile (from the system
   description): when the user has no preference record, the user number
   field is loaded from the record area used for that purpose; when a record
   exists the user number is zeroed. This user number is later the first part
   of the school table lookup key (the exact field derivation is a fixed
   offset read; see Known Gaps for the parts not traceable).
3. Runs the INIT subroutine: clears the school number and name, loads the
   title "Studio RA Adj To SI Listings" and the caption "(Blank = all
   authorised schools)", sets the school-scope flag to 'N', retrieves the
   system date (DATGET), converts it to YMD form with century (DATCHG), loads
   the screen date with century (DATE10), and derives the current system
   year/month (DAT507 to YMD, then divide by 100) used for the report-month
   upper bound.

### 3.3 SPM118 -- SCRN1 Command Key Routing

Each display pass blanks the error line and clears the run-related field
indicators. Then:

- **Cmd 01 (Return):** the return command code is set to 'KA' and the program
  ends. The controller removes the work file member and submits nothing.
- **Cmd 02 (Multi School):** the multi-school selector program SST632 is
  called with a blank selection flag and the school-scope flag. If SST632
  returns 'Y' (at least one school selected): the school number field is
  cleared, the school line shows "Multi-selected" (DSC caption 3), and the
  school fields become write-protected (indicator 22). If SST632 returns
  anything else: the write-protect is released, the caption reverts to "(Blank
  = all authorised schools)", and the school-scope flag is reset to 'N'. The
  staged SST632 clears the (overridden) WRKDLC work file and writes each
  selected school number into it.
- **Cmd 07 (Accept Selections):** after all validation for the pass has
  passed, the WRTDTA subroutine stores the selection (3.7) and the return
  command code is set to 'OK'; the program ends and the controller submits
  the batch job (3.8).
- Any other input (no accept, no return): control loops back to the screen.

### 3.4 SPM118 -- School Selection and Validation (CHKSTR)

When the screen is not in multi-school mode (write-protect off), the CHKSTR
subroutine runs:

- **School number blank:** the caption "(Blank = all authorised schools)" is
  placed on the school line; the scope will be "all authorised schools".
- **School number present:** the school table TBLSTR is looked up with a two
  part key (user number, school number).
  - Not found: message 01 "School selected does not exist." is shown and the
    screen re-displays.
  - Found: the school name is shown; the authority check runs: the output
    flag is blanked and program SGM527 is called with the user number and the
    school number. If SGM527 does not return 'Y', message 02 "You are not
    authorised to access this school." is shown and the screen re-displays.
    (Per the staged SGM527: no record in SCHUAL = authorised by default;
    otherwise the sales-team/staff chain test against TBLSTX decides.)

### 3.5 SPM118 -- Report Month Validation

- Zero/blank: message 09 "Report month must not be blank !"; re-display.
- The month is converted to the first day of that month (YYYYMMDD), then to
  DDMMYYYY form (DAT507), and validated as a calendar date by SGM525; an
  impossible month gives message 10 "Report month must be in YYYYMM format.";
  re-display.
- DAT506 validates the year against the allowed from/to year system options
  (9911/9912); out of range, the DAT506 message "Year MUST be within <from>
  and <to>." is placed on the error line; re-display.
- The report month is compared with the current system year/month; a later
  month gives message 11 "Report month must be <= system month."; re-display.

### 3.6 SPM118 -- Run At Date/Time Validation

- Both run date and run time zero: all date/time validation is skipped
  (immediate run).
- Run date zero while run time present: message 05 "Invalid Run at Date
  entered."; re-display.
- Run date present: converted (DAT505) to six-digit date plus century;
  validated as a calendar date (IDATE, format 'SYS') -- invalid gives message
  05; validated for year range (DAT506) -- out of range gives the DAT506
  message; converted to YMD with century (DATCHG) and compared with the
  current century and date -- an earlier date gives message 06 "Run at Date
  cannot be before Current Date."; re-display on any failure.
- Run time zero (with a run date present): message 07 "Run at Time can only
  be 0 if the Run at Date is blank."; re-display.
- Run time outside 0-235959, or failing the staged minutes/seconds checks
  (time DIV 100 and the full time value each tested for greater than 59; see
  Business Rules BR-012 for the defect observation), gives message 08
  "Invalid Run at Time entered."; re-display.
- If the run date is the current date and the run time is not later than the
  current system time: message 08; re-display.

### 3.7 SPM118 -- Accept and Work File Write (WRTDTA)

On Cmd 07 with all validations passed, the WRTDTA subroutine:

- **Not in multi-school mode:**
  - school number present: the school-scope flag is set to 'Y', the store
    field of a work file record is set to the school number, and the work
    file (overridden member) is looked up; if the record is not present it is
    written (a new record in the per-run member);
  - school number blank: the school-scope flag is set to 'N' (all authorised
    schools) and nothing is written.
  - (A former loop that wrote every school from the school table is commented
    out in the staged source -- see 23.4.)
- **In multi-school mode:** the subroutine does nothing further; the selected
  schools are already in the work file (written by SST632) and the scope flag
  remains 'Y'.

The program then returns 'OK' to the controller.

### 3.8 SPM118CL -- Job Submission and Confirmation

After SPM118 returns (non-'KA'):

1. CHGVAR option number 8228; CALL MENU16 -- MENU16 chains the OPTIONS file
   on the option number and returns the option's description, type, numeric
   value, edit code, and alpha value; the alpha value (CTLQAL, 10 characters)
   is used as the job queue name.
2. The report month is converted to character form.
3. If the run date is zero: SBMJOB immediately -- CMD(CALL PGM(SPM119JQ)
   PARM(<report month char> <report 1 flag> <report 2 flag> <scope flag>
   <work file member name>)) JOB(SDO_RACI) JOBQ(<option 8228 queue>).
   Otherwise the run date and run time are converted to character form and
   the same SBMJOB is issued with SCDDATE (run date) and SCDTIME (run time).
4. CALL MSGJOBQ -- the job-queue status display. The parameter differs by
   path: 'SPM119JQ ' (the program name) on the scheduled path and 'SDO_RACI
   ' (the job name) on the immediate path; the staged MSGJOBQ controller does
   not declare the parameter length and its display file (MSGJOBFM) is not
   staged, so the exact display is "Unable to determine from source code."
5. DLTOVR FILE(*ALL) clears the file overrides; ENDPGM.

## 4. Logical Application Structure

- **Entry:** menu option S660 "Studio RA To SI Adjustment Listing" calls
  SPM118CL.
- **Controller layer (SPM118CL):** work member preparation (MBRGET, ADDMBR,
  OVRDBF), launch of the screen program, job queue resolution (MENU16), job
  submission (SBMJOB of SPM119JQ), confirmation display (MSGJOBQ), cleanup
  (ZAPMBR on cancel, DLTOVR always).
- **Interactive layer (SPM118 + SPM118FM):** one selection screen (SCRN1)
  with validation; multi-school selection delegated to SST632; school
  authority delegated to SGM527; date validation delegated to SGM525, DAT505,
  IDATE, DAT506, DATCHG, DATGET, DATE10, DAT507.
- **Hand-off artifact:** the per-run WRKDLC member (unique name) carrying the
  selected school(s).
- **Batch layer (not staged):** SPM119JQ reads the selections and the work
  file member and produces the listing report(s).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects menu option S660; the controller runs.
2. The controller generates a unique WRKDLC member name (MBRGET), creates the
   member (ADDMBR), and overrides WRKDLC to it.
3. The controller calls SPM118. SPM118 initialises (MENUCTL chain, MENUPRF
   user number, title/caption, system date and current month) and displays
   the selection screen.
4. The user enters the school (blank, number, or Cmd 02 multi-selection),
   the report month (YYYYMM), the report 'X' marks, and optionally the run at
   date/time.
5. On each pass the program validates: school existence and authority (single
   school only), report month (present, valid, year range, not future), at
   least one report marked, and the run date/time pairing and ranges. Any
   failure shows the corresponding message and re-displays the screen.
6. Cmd 01 at any time ends with 'KA': the controller removes the work member
   and ends (no job).
7. Cmd 07 with all validations passed writes the school selection to the work
   member (single school) or relies on the schools already written (multi /
   blank scope), and returns 'OK'.
8. The controller looks up the job queue name (option 8228 via MENU16) and
   submits the SPM119JQ job (name SDO_RACI) immediately or at the scheduled
   date/time, with the report month, report flags, scope flag, and work
   member name as parameters.
9. The controller calls MSGJOBQ for the job-queue status display, clears the
   file overrides, and ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S660 Studio RA To SI Adjustment Listing] --> B[Controller SPM118CL]
    B --> C[Create unique WRKDLC work member, override file]
    C --> D[Run selection screen SPM118]
    D --> E{Cmd 01 Return}
    E -- yes --> F[Return command KA, remove work member, end]
    E -- no --> G{School blank, single, or multi-selected}
    G -- single --> H{School exists in school table}
    H -- no --> D
    H -- yes --> I{User authorised for school}
    I -- no --> D
    I -- yes --> J{Report month present, valid YYYYMM, in year range}
    G -- blank or multi --> J
    J -- no --> D
    J -- yes --> K{Report month not later than current month}
    K -- no --> D
    K -- yes --> L{At least one report marked X}
    L -- no --> D
    L -- yes --> M{Run date and run time both blank}
    M -- yes --> N[Skip run date and time validation]
    M -- no --> O{Run date present, valid, in year range, not before today}
    O -- no --> D
    O -- yes --> P{Run time present, in range, not in the past}
    P -- no --> D
    P -- yes --> Q{Cmd 07 Accept Selections}
    N --> Q
    Q -- no --> D
    Q -- yes --> R[Write school selection to work file, return command OK]
    R --> S[Controller: fetch job queue name from option 8228 via MENU16]
    S --> T{Run date and time non-zero}
    T -- yes --> U[Submit SPM119JQ job SDO_RACI scheduled with SCDDATE and SCDTIME]
    T -- no --> V[Submit SPM119JQ job SDO_RACI immediately]
    U --> W[Call MSGJOBQ job status display, clear overrides, end]
    V --> W
```

## 6. Decision Logic

### 6.1 School Selection Mode

| School field state | Condition | Effect |
|---|---|---|
| Blank | number zero, not multi | No existence/authority check; scope flag 'N' (all authorised schools); no work file write |
| Single school | number non-zero, not multi | Existence check in TBLSTR; SGM527 authority check; on accept the school is written to the work member; scope flag 'Y' |
| Multi-selected | Cmd 02 returned a selection | Write-protected fields, caption "Multi-selected"; schools held in the work member by SST632; scope flag 'Y' |

### 6.2 Report Month Validity

Present (non-zero) AND valid first-of-month calendar date (SGM525) AND year
within the allowed range (DAT506) AND not later than the current system
month. Any failure re-displays with the matching message (09 / 10 / DAT506 /
11).

### 6.3 Run At Date/Time Pairing

| Run at Date | Run at Time | Result |
|---|---|---|
| Blank | Blank | All date/time validation skipped; immediate job submission |
| Blank | Present | Error 05 (invalid run at date) |
| Present | Blank/zero | Error 07 (time can only be 0 if date blank) |
| Present | Present | Full date checks (valid, year range, not past) and time checks (range, staged minute/second checks, not past when date is today) |

### 6.4 Job Scheduling vs Immediate

Run date zero (which, after validation, implies run time zero) = immediate
SBMJOB. Run date non-zero = SBMJOB with SCDDATE (run date, DDMMYY character)
and SCDTIME (run time, HHMMSS character). In both cases: job name SDO_RACI,
queue from option 8228, parameters as in 3.8.

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| START (initialisation) | first entry | SCREEN (first display) |
| SCREEN | Cmd 01 | CANCELLED (return 'KA'; controller removes work member, ends) |
| SCREEN | validation failure | SCREEN (error line set, re-display) |
| SCREEN | Cmd 02 with selection | SCREEN (multi-selected, write-protected) |
| SCREEN | Cmd 02 without selection | SCREEN (caption back to blank = all) |
| SCREEN | Cmd 07, all validation passed | ACCEPTED (work file written, return 'OK') |
| ACCEPTED | controller: run date zero | SUBMITTED-IMMEDIATE (SBMJOB now) |
| ACCEPTED | controller: run date present | SUBMITTED-SCHEDULED (SBMJOB SCDDATE/SCDTIME) |
| SUBMITTED-* | MSGJOBQ display | ENDED (overrides cleared) |

## 8. Business Rules

The complete Business Rules Wiki is embedded verbatim below (identical to
`SPM118-Business-Rules-Wiki.md`).

---

# Studio RA To SI Adjustment Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S660 | Primary Program: SPM118 | Controller: SPM118CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Studio RA To
SI Adjustment Listing** module (menu S660). The module lets a user request the
print of the studio receipts-in-advance (RA) to studio income (SI) adjustment
listing for one report month, for a single school, several schools, or all
authorised schools (school field left blank). The user selects the report
month, which report layout(s) to include (details by school/student/payee
number, and/or summary by school), and may optionally schedule the batch print
job for a later date and time; otherwise the print job is submitted to the
batch queue immediately. The actual listing is produced by a separate batch
program (SPM119JQ, submitted as job name SDO_RACI), whose source is not staged.

The content is derived strictly from the staged source:

- `SPM118CL.CLP` (controller, 72 lines)
- `SPM118.RPG` (main program, 387 lines; zero column 7 '-' lines, 104 column 7
  '*' comment lines)
- `SPM118FM.DSPF` (display file, 103 lines, one record format SCRN1)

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

**Studio RA To SI Adjustment Listing** is a batch-print request module of the
Music School Administration System. The module itself does not print anything
on the interactive terminal:

1. The controller prepares a unique, per-run member in the shared work file
   (program MBRGET generates the member name, ADDMBR creates it, and the file
   is overridden to that member for the run). The controller then runs the
   selection screen program SPM118.
2. SPM118 displays one screen with a school selection (blank, a single school
   number, or a multi-school selection via Cmd 02), a mandatory report month
   (YYYYMM), two report checkboxes (report 1 "Details by School,Student/
   Payee#", report 2 "Summary By School"), and optional Run at Date and Run at
   Time fields.
3. The user either returns (Cmd 01) or accepts the selections (Cmd 07) after
   all validation passes.
4. On acceptance, SPM118 writes the selected school into the per-run work file
   (or flags "all schools") and returns; the controller then obtains the batch
   job queue name from a system option (option 8228 via program MENU16) and
   submits a batch job that calls the listing program **SPM119JQ** (job name
   SDO_RACI) with the report month, the two report flags, the school-scope
   flag, and the work file member name. If a run date and time were entered,
   the job is scheduled for that date/time; otherwise it is submitted
   immediately.
5. The controller then calls program MSGJOBQ, a job-queue status message
   display.
6. On Cancel, the controller removes the per-run work file member (ZAPMBR).
   In both cases the file overrides are cleared before the controller ends.

The interactive screen shows the title "Studio RA Adj To SI Listings" (row 2)
under the green-screen heading "Event performance reporting selection screen"
(row 1), with the system date and time in the header, and the command hints
"Cmd 01 = Return", "Cmd 02 = Multi School" and "Cmd 07 = Accept Selections".

## 2. How to Access This Module

- Menu option S660 "Studio RA To SI Adjustment Listing" calls controller
  program **SPM118CL**.
- The controller performs **no program-level user authority check** (no SGM580,
  GETUSR, or SGM527 call in the staged controller). Access is enforced by the
  calling menu and by IBM i object authority. This is a deviation from the
  SGM580 pattern used by most sibling modules (see BR-001).
- The controller then creates a unique per-run member of the work file
  WRKDLC, overrides the file to that member, and calls program **SPM118** with
  the (initially blank/zero) report month, report flags, school-scope flag,
  run date/time, and a two-character return command code.
- If SPM118 returns command code 'KA' (Return), the controller removes the
  work file member and ends without submitting any job.
- Otherwise the controller looks up the batch job queue name (program
  **MENU16**, system option 8228), submits the print batch job **SPM119JQ**
  (scheduled or immediate, section BR-013), and calls program **MSGJOBQ** for
  the job-queue status display.

## 3. User Stories

Full stories with acceptance criteria are in `SPM118-User-Stories.md`.

- US-001 | Understand that no program-level authority gate exists in this
  module
- US-002 | Choose the report month and have it validated
- US-003 | Select a single school and have it checked for existence and
  my authority
- US-004 | Select several schools at once with the multi-school selector
- US-005 | Leave the school field blank to run for all authorised schools
- US-006 | Choose which report layout(s) to include
- US-007 | Schedule the print job for a later date and time
- US-008 | Have the print job submitted to the correct batch queue and see
  confirmation
- US-009 | Cancel out without submitting any print job

## 4. Business Rules

### BR-001: No Controller-Level User Authority Check (Deviation)
The staged controller contains no call to a user authority program (no SGM580,
GETUSR, or SGM527). There is therefore no program-level gate before the screen
is shown; entry access is enforced by the calling menu and by IBM i object
authority on the programs and files. This differs from the SGM580 pattern
used by most sibling listing modules.
Source: SPM118CL.CLP (no auth statement present, lines 9-36).

### BR-002: A Unique Per-Run Work File Member Is Created Before The Screen
Before the selection screen is shown, the controller asks program MBRGET for a
unique member name (a letter followed by a running number, from a roll counter
file), asks program ADDMBR to create that member in the work file WRKDLC, and
overrides WRKDLC to that member for the rest of the job. The screen program
uses the overridden work file to hand the school selection to the batch job.
If the user cancels, the controller removes the member (ZAPMBR). In every
case the controller clears all file overrides (DLTOVR) before ending.
Source: SPM118CL.CLP lines 31-33, 70-71; MBRGET.rpg, ADDMBR.clp, ZAPMBR.clp
(staged).

### BR-003: School Selection Is Single, Multi, Or All Authorised Schools
The school field accepts three modes:
- **Blank** -- the listing runs for all schools the user is authorised for;
  the field caption reads "(Blank = all authorised schools)" and the
  controller is told the scope is "all" (school-scope flag 'N').
- **Single school** -- the user types a school number; the number must exist
  in the school table (BR-004) and the user must be authorised for it
  (BR-005). On acceptance the school is written to the per-run work file and
  the scope flag is 'Y'.
- **Multi school** -- Cmd 02 opens the multi-school selection program SST632;
  if at least one school is selected, the screen shows "Multi-selected" on the
  school line, the school field becomes write-protected, and the selected
  schools are held in the per-run work file by SST632 (staged SST632 clears
  and populates the same work file). The scope flag passed to the controller
  is 'Y'.
Source: SPM118.RPG lines 58-71 (Cmd 02 handling), 256-289 (WRTDTA write
subroutine); SST632.rpg (staged, work file clear/write logic).

### BR-004: An Entered School Must Exist In The School Table
When a single school number is typed (and the screen is not in multi-school
mode), the number is looked up in the school table (TBLSTR, the store/school
master table). If no matching school is found, the message "School selected
does not exist." is shown and the screen re-displays. When a school is found,
its name is shown beside the number.
Source: SPM118.RPG lines 293-309 (CHKSTR subroutine, TBLSTR chain, error 01).

### BR-005: The User Must Be Authorised For An Entered School
For a single typed school that exists in the school table, the user's
authority for that school is checked by program SGM527 (user number plus
school number). If SGM527 does not return 'Y' (authorised), the message "You
are not authorised to access this school." is shown and the screen
re-displays. Per the staged SGM527 source, a user with no record in the
school-user authority file (SCHUAL) is authorised by default; a user with an
SCHUAL record must additionally pass the sales-team/staff chain test against
the school table extension (TBLSTX).
Source: SPM118.RPG lines 313-326 (SGM527 call, error 02); SGM527.rpg (staged,
SCHUAL/TBLSTX logic).

### BR-006: The Report Month Is Mandatory, In YYYYMM Form, And In The Allowed
### Year Range
The report month is a six-digit value in YYYYMM form:
- if it is zero/blank, "Report month must not be blank !" is shown;
- the value is converted to the first day of that month and checked as a
  calendar date by program SGM525; an impossible month (for example 13) is
  rejected with "Report month must be in YYYYMM format.";
- the year must fall inside the allowed year range maintained in system
  options (from-year 9911, to-year 9912, read by program DAT506); out of range
  shows the DAT506 message "Year MUST be within <from> and <to>."
Source: SPM118.RPG lines 79-116 (zero check, first-of-month build, DAT507,
SGM525, DAT506).

### BR-007: The Report Month Must Not Be Later Than The Current Month
The report month is compared with the current system year/month (derived at
start-up from the system date). A report month later than the current month is
rejected with "Report month must be <= system month."
Source: SPM118.RPG lines 117-122 (comparison with system YYYYMM); INIT
subroutine lines 333-368 (system month derivation via DATE10, DAT507).

### BR-008: At Least One Report Must Be Selected With 'X'
Two report layouts are offered: report 1 "Details by School,Student/Payee#"
and report 2 "Summary By School". The user marks the layout(s) required with
the letter 'X'. If neither report is marked, "At least one report must be
selected." is shown. (The message table also defines "Please use 'X' only" as
message 04, but the staged program never displays message 04 -- see Known
Gaps.)
Source: SPM118.RPG lines 123-129 (X check, error 03); SPM118.RPG E-table
lines 376-387 (message 04 defined).

### BR-009: Immediate Run Requires Both Run At Date And Run At Time Blank
If both the Run at Date and the Run at Time are zero (blank), all run
date/time validation is skipped and, on acceptance, the controller submits the
print job immediately (no scheduling). This is the only combination that
produces an immediate submission.
Source: SPM118.RPG lines 134-139 (skip branch); SPM118CL.CLP lines 53, 63-66.

### BR-010: The Run At Date Is Mandatory When A Run At Time Is Present
If the Run at Date is zero/blank while a run time has been entered, the screen
shows "Invalid Run at Date entered."
Source: SPM118.RPG lines 143-146 (date blank error, error 05).

### BR-011: The Run At Date Must Be A Valid Calendar Date In The Allowed Year
### Range And Not In The Past
When the Run at Date is present:
- it is converted (DAT505) from DDMMYYYY to a six-digit date plus century;
- it must be a valid calendar date (program IDATE, format 'SYS'); if invalid,
  "Invalid Run at Date entered." is shown;
- it must be inside the allowed year range (program DAT506); if out of range,
  the DAT506 message "Year MUST be within <from> and <to>." is shown;
- it must not be before the current system date: the run date is converted to
  YMD form with century (DATCHG) and compared against the current century and
  current YMD date; a run date in an earlier century, or in the same century
  but on an earlier day, is rejected with "Run at Date cannot be before
  Current Date."
Source: SPM118.RPG lines 149-199 (DAT505, IDATE, DAT506, DATCHG, century/date
comparisons).

### BR-012: The Run At Time Must Be In Range, Not Zero, And In The Future
When the Run at Date is present, the Run at Time (six digits,
HH:MM:SS) is validated as follows:
- it must not be zero, otherwise "Run at Time can only be 0 if the Run at
  Date is blank." is shown;
- it must not be negative and must not exceed 23:59:59, otherwise "Invalid
  Run at Time entered.";
- the staged code then derives minutes as (time DIV 100) and seconds as the
  full time value, rejecting each when greater than 59 ("Invalid Run at Time
  entered."). As written, these two checks reject any time whose hour or
  minute part is non-zero (for example 09:00:00 gives minute test value 900
  and second test value 90000, both greater than 59). The only times that pass
  the staged logic are of the form 00:00:SS with SS 00-59 (and 00:00:00 is
  caught earlier by the zero check). See Known Gaps -- this looks like a
  defect in the staged listing; the exact production behaviour is "Unable to
  determine from source code.";
- if the run date equals the current system date, the run time must be later
  than the current system time; otherwise "Invalid Run at Time entered." is
  shown.
Source: SPM118.RPG lines 203-238 (zero check, range check, DIV 100 / Z-ADD
tests, past-time comparison against system time).

### BR-013: On Acceptance The Selection Is Stored And The Job Is Submitted To
### The Batch Queue, Scheduled Or Immediate
When the user presses Cmd 07 (Accept Selections) and all validation has
passed:
1. the program writes the selection to the per-run work file: for a single
   school, a work record holding the school number is added if not already
   present, and the school-scope flag is 'Y'; for a blank school, the
   scope flag is 'N' (all authorised schools) and nothing is written; in
   multi-school mode the selected schools are already in the work file
   (written by SST632) and the scope flag is 'Y' (BR-003);
2. the program returns command code 'OK' to the controller, which:
   - looks up the batch job queue name: system option 8228 is fetched via
     program MENU16 (which chains the OPTIONS file on the option number) and
     the alpha value is used as the job queue name;
   - submits the batch job: SBMJOB CMD(CALL PGM(SPM119JQ) PARM(<report month
     as characters> <report 1 flag> <report 2 flag> <school-scope flag>
     <work file member name>)) JOB(SDO_RACI) JOBQ(<job queue from option
     8228>);
   - when the run date (and time) are non-zero, the job is additionally
     scheduled with SCDDATE (run date) and SCDTIME (run time); otherwise it
     is submitted immediately;
3. the controller then calls program MSGJOBQ for the job-queue status display.
Note the parameter difference: on the scheduled path the parameter passed to
MSGJOBQ is the program name 'SPM119JQ '; on the immediate path it is the job
name 'SDO_RACI  '. The listing program SPM119JQ itself is not staged; the
layout of the listing it produces is "Unable to determine from source code."
Source: SPM118.RPG lines 244-251 (accept branch); SPM118CL.CLP lines 46-68
(option 8228 lookup, SBMJOB, MSGJOBQ).

### BR-014: Returning From The Screen Submits Nothing And Cleans Up
Cmd 01 (Return) at any point before acceptance sets the returned command code
to 'KA' and ends the program; the controller then removes the per-run work
file member (ZAPMBR) and ends without submitting any job. The screen
re-displays (looping back to the start) on every validation failure, so the
user can correct the input and retry.
Source: SPM118.RPG lines 50-52 (Return branch); SPM118CL.CLP lines 38-40, 70.

### BR-015: The Menu Control File Is Chained At Start-Up And Drives The
### Screen Heading Fields
On start-up the program opens, chains, and closes the menu control file
(MENUCTL); the chain error condition (99) is not tested, so a failed chain
does not stop the program. The display file carries two output fields with
the same names as MENUCTL fields (system name centered, at row 1; screen
name, at row 22), which are populated by the normal display processing from
the chained record. The exact record found by the chain (no explicit key
operand is coded) and the resulting displayed text are "Unable to determine
from source code."
Source: SPM118.RPG lines 35-37; SPM118FM.DSPF lines 22, 34 (CTLCTR, CTLSCR
fields); MENUCTL.pf (staged).

### BR-016: Validation Errors Are Shown On The Fixed Error Line And The Screen
### Redraws
Every validation failure copies the corresponding message from the program's
message table (messages 01-11, section 10) into the screen error line (row
21), sets a field-condition indicator (school, report month, report selection,
run date, or run time), and re-displays the screen. Indicators 25-32 are
cleared at the start of every screen pass, before the error line is blanked;
the school-error indicator (21) is not cleared by the staged code, so its
highlight persists until a later multi-school selection changes the field
state (see Technical Observations in the Functional Specification).
Source: SPM118.RPG lines 46-48 (clear + blank), and each validation branch
(SETON 21/23/27/31/32); SPM118FM.DSPF (CF01-CF28 conditions, ERROR field).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S660 Studio RA To SI Adjustment Listing] --> B[Controller SPM118CL]
    B --> C[Create unique WRKDLC work member, override file]
    C --> D[Run selection screen SPM118]
    D --> E{Cmd 01 Return}
    E -- yes --> F[Return command KA, remove work member, end]
    E -- no --> G{School blank, single, or multi-selected}
    G -- single --> H{School exists in school table}
    H -- no --> D
    H -- yes --> I{User authorised for school}
    I -- no --> D
    I -- yes --> J{Report month present, valid YYYYMM, in year range}
    G -- blank or multi --> J
    J -- no --> D
    J -- yes --> K{Report month not later than current month}
    K -- no --> D
    K -- yes --> L{At least one report marked X}
    L -- no --> D
    L -- yes --> M{Run date and run time both blank}
    M -- yes --> N[Skip run date and time validation]
    M -- no --> O{Run date present, valid, in year range, not before today}
    O -- no --> D
    O -- yes --> P{Run time present, in range, not in the past}
    P -- no --> D
    P -- yes --> Q{Cmd 07 Accept Selections}
    N --> Q
    Q -- no --> D
    Q -- yes --> R[Write school selection to work file, return command OK]
    R --> S[Controller: fetch job queue name from option 8228 via MENU16]
    S --> T{Run date and time non-zero}
    T -- yes --> U[Submit SPM119JQ job SDO_RACI scheduled with SCDDATE and SCDTIME]
    T -- no --> V[Submit SPM119JQ job SDO_RACI immediately]
    U --> W[Call MSGJOBQ job status display, clear overrides, end]
    V --> W
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Single school entered must exist in the school table | 01 "School selected does not exist." |
| V02 | User must be authorised for a single school entered (SGM527) | 02 "You are not authorised to access this school." |
| V03 | At least one report must be selected with 'X' | 03 "At least one report must be selected." |
| V04 | Run at Date: present when a run time is entered; must be a valid calendar date | 05 "Invalid Run at Date entered." |
| V05 | Run at Date must be inside the allowed year range | DAT506 message ("Year MUST be within ...") |
| V06 | Run at Date must not be before the current system date | 06 "Run at Date cannot be before Current Date." |
| V07 | Run at Time: must be present when the run date is entered | 07 "Run at Time can only be 0 if the Run at Date is blank." |
| V08 | Run at Time must be in range 00:00:00-23:59:59 (plus the staged DIV/Z-ADD checks, see BR-012) | 08 "Invalid Run at Time entered." |
| V09 | If the run date is today, the run time must be after the current system time | 08 "Invalid Run at Time entered." |
| V10 | Report month must not be zero/blank | 09 "Report month must not be blank !" |
| V11 | Report month must form a valid calendar first-of-month date | 10 "Report month must be in YYYYMM format." |
| V12 | Report month year must be inside the allowed year range | DAT506 message |
| V13 | Report month must not be later than the current system month | 11 "Report month must be <= system month." |

## 7. Data Entities

Business names; physical file names in parentheses:

- School (TBLSTR) -- the store/school master table; a typed school number is
  checked for existence here and the school name is displayed from it
- School User Authority (SCHUAL, via SGM527) -- user-to-school authority
  pairs; no record means authorised by default
- User Menu Preference (MENUPRF) -- per-user preference record (default menu,
  job description, output queue, user's job queue override, company, user
  number); the user number is used as part of the school table key
- Menu Control (MENUCTL) -- system/screen heading text; chained at start-up
  (BR-015)
- Work Selection (WRKDLC) -- shared multi-member work file; a unique member
  per run carries the selected school number (single school mode) or the
  multi-selected school list (SST632 mode); record text in the staged file
  definition is "Delivery Charge Work File"
- System Options (OPTIONS) -- option 8228: batch job queue name for the print
  job (read by MENU16)
- System Option Year Range (OPTIONX) -- option 9911 (from year) and 9912 (to
  year) for date range validation (read by DAT506)
- Print Run Request (in-session screen data) -- report month, report flags,
  school selection, run at date, run at time
- Batch Print Job (SPM119JQ, job name SDO_RACI, on the job queue) -- the
  submitted job carrying report month, report flags, school-scope flag, and
  work file member name
- Studio RA To SI Adjustment Listing (report produced by SPM119JQ) -- layout
  "Unable to determine from source code."

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| MBRGET | SPM118CL | Generate unique work file member name (roll counter) | Available (staged, real content) |
| ADDMBR | SPM118CL | Create the unique member in WRKDLC (retry logic) | Available (staged, real content) |
| SPM118 | SPM118CL | Main selection screen program (this module) | Available (staged) |
| MENU16 | SPM118CL | Look up system option 8228 (job queue name) in the OPTIONS file | Available (staged, real content) |
| SPM119JQ | SPM118CL (via SBMJOB) | Batch listing program for the studio RA to SI adjustment listing | Not found |
| MSGJOBQ | SPM118CL | Job-queue status message display (parameter 'SPM119JQ ' or 'SDO_RACI  ') | Available (CTLSRC family, staged) |
| ZAPMBR | SPM118CL | Remove the per-run WRKDLC member on cancel | Available (staged, real content) |
| SST632 | SPM118 | Multi-school selection screen; maintains the selected school list in the WRKDLC work file | Available (staged, real content) |
| SGM527 | SPM118 | Check the user's authority for a single school entered (SCHUAL/TBLSTX) | Available (staged, real content) |
| SGM525 | SPM118 | Validate DDMMYYYY calendar date format (report month check) | Available (staged, real content) |
| DAT507 | SPM118 | Date format conversion (YMD to DMY and back) | Available (CTLSRC) |
| DAT506 | SPM118 | Validate date within allowed year range (OPTIONX 9911/9912) | Available (staged, real content) |
| DAT505 | SPM118 | Convert DDMMYYYY to DDMMYY plus century (run date) | Available (staged, real content) |
| IDATE | SPM118 | Validate six-digit date (format 'SYS') | Available (staged, real content) |
| DATCHG | SPM118 | Date format conversion (SYS to/from YMD) | Not found (staged stub only) |
| DATGET | SPM118 | Retrieve current system date (CYYMMDD) | Not found (staged stub only) |
| DATE10 | SPM118 | System date with century (DDMMYYYY) for the screen header | Available (CTLSRC) |

### Database Files Used

| File | Use in this module |
|---|---|
| SPM118FM | Display (record SCRN1, entry screen) |
| MENUCTL | Read (chained at start-up; drives screen heading fields, BR-015) |
| TBLSTR | Read (school existence check and school name display) |
| MENUPRF | Read (user preference record; user number used in the school table key) |
| WRKDLC | Update (unique per-run member: selected school(s) handed to the batch job) |
| OPTIONS | Read (by MENU16 -- option 8228 job queue name) |
| OPTIONX | Read (by DAT506 -- year range options 9911/9912) |
| SCHUAL | Read (by SGM527 -- school authority check) |
| MBRROLL | Read/Update (by MBRGET -- member name roll counter) |

## 9. Security and Authorization

- Entry authorisation: **none at controller level.** The staged SPM118CL
  contains no SGM580, GETUSR, or SGM527 call. Access is enforced by the
  calling menu and by IBM i object authority on the programs and files. This
  is a deviation from the SGM580 pattern used by sibling modules (BR-001) and
  is flagged as a business risk in section 11.
- School-scope authorisation: when a single school number is typed, SGM527
  checks the user's authority for that school (SCHUAL authority file plus the
  sales-team/staff chain test); a not-authorised school is rejected with
  "You are not authorised to access this school." A user with no SCHUAL
  record is treated as authorised by default (per staged SGM527).
- The user's internal user number (from the user menu preference record
  MENUPRF) is used as the first part of the school table lookup key.
- There is no further audit or password handling visible in the staged source
  of this module.

## 10. Error Messages

Messages as defined in the program's message table (number, text, typical
trigger):

| # | Text |
|---|---|
| 01 | School selected does not exist. |
| 02 | You are not authorised to access this school. |
| 03 | At least one report must be selected. |
| 04 | Please use 'X' only |
| 05 | Invalid Run at Date entered. |
| 06 | Run at Date cannot be before Current Date. |
| 07 | Run at Time can only be 0 if the Run at Date is blank. |
| 08 | Invalid Run at Time entered. |
| 09 | Report month must not be blank ! |
| 10 | Report month must be in YYYYMM format. |
| 11 | Report month must be <= system month. |

Plus, from the date range utility DAT506 (staged): "Year MUST be within
<from> and <to>." (from/to filled from system options 9911/9912).

Message 04 is defined in the message table but is never displayed by the
staged program logic (see Known Gaps).

## 11. Known Gaps and Business Risks

- **No controller-level authority check.** Unlike sibling modules that gate on
  SGM580, this module relies entirely on the calling menu and IBM i object
  authority (BR-001). If the menu entry is ever exposed more broadly, no
  program-level check will stop unauthorised use.
- **SPM119JQ (batch listing program) is not staged.** The layout, content, and
  printer routing of the studio RA to SI adjustment listing (both report
  1 details and report 2 summary) are "Unable to determine from source code."
- **DATGET and DATCHG are staged only as 3-line stubs.** DATGET presumably
  returns the system date in CYYMMDD form and DATCHG converts between date
  formats; their exact internal behaviour is "Unable to determine from source
  code."
- **Run time validation logic appears defective in the staged listing**
  (BR-012): the minutes test computes (time DIV 100), i.e. the HHMM part, and
  rejects it when greater than 59; the seconds test assigns the full HHMMSS
  value and rejects it when greater than 59. As written, any time with a
  non-zero hour or minute (for example 09:00:00) fails with "Invalid Run at
  Time entered." The expected logic (MOD 100 extractions) is not present in
  the staged code; the exact production behaviour is "Unable to determine
  from source code."
- **Message 04 ("Please use 'X' only") is defined but never displayed** by the
  staged program; only message 03 is used for the no-report-selected case.
- **System option 8228 (job queue name) is data-driven.** If the option record
  is missing, MENU16 leaves the alpha value blank and SBMJOB receives a blank
  job queue name (the default job queue would then be used). The option
  content is not visible in the staged source.
- **Job queue failure is silent.** Neither the MENU16 lookup nor the SBMJOB
  submission has an error check in the controller; if the job cannot be
  queued, the user only sees what MSGJOBQ subsequently reports. The staged
  MSGJOBQ controller passes a job name parameter to a display file (MSGJOBFM)
  that is not staged; the exact status display content is "Unable to
  determine from source code." Also, the staged MSGJOBQ does not declare the
  length of its name parameter, and the controller passes the program name on
  the scheduled path but the job name on the immediate path.
- **Work file WRKDLC is shared.** The record definition text is "Delivery
  Charge Work File" and the file carries additional charge fields not used by
  this module; it is protected against collisions by the unique per-run member
  plus file override, and the member is removed only on the cancel path (the
  member of a completed or scheduled run remains in the file for later
  removal by the batch job or by maintenance -- not verifiable from staged
  source).
- **MENUCTL chain has no explicit key and its error is unhandled** (BR-015);
  the heading text actually displayed is "Unable to determine from source
  code."
- **School table key mismatch.** The staged TBLSTR file definition has a
  single key (school number), while the program looks schools up with a two
  part key (user number plus school number, the same key pattern SGM527
  uses). The production file key or a keyed view is not visible in the staged
  source; the exact match behaviour is "Unable to determine from source code."
- **Stale heading text.** The green-screen heading on the entry screen reads
  "Event performance reporting selection screen" while the program title is
  "Studio RA Adj To SI Listings"; the batch job is named SDO_RACI. This
  suggests the module was copied from another listing module and re-titled;
  the heading text and job name are as staged and are not corrected by the
  program.

## 12. Modification History (Commented-Out Code)

This RPG contains **zero** column 7 '-' lines, so there is no commented-out
(retired) code marked with a column 7 dash; nothing is documented as removed
on that basis. The 104 column 7 '*' lines are descriptive comments (program
header, section banners, inline notes such as "Validate entered data",
"Validate report month", "Validate report month <= system month", "Validate
report(s) selected", "to skip validation if run at date & time are zero",
"to validate run at date", "to validate run at date year", "to validate run
at date <= current date", "To validate run at time").

Change markers appear in columns 1-5 of ACTIVE code lines (column 7 is a
space on those lines, so the code is in force, not commented out):
- markers "tlh--" on the "all schools" branch of the work-file write and its
  closing line (WRTDTA);
- markers "12012" on the school zero-check, the school table chain block, and
  the SGM527 block in CHKSTR;
- "|" markers on the SGM527 call block and surrounding lines in CHKSTR, and
  on the blank-school name lines.

One block in the work-file write subroutine IS commented out (column 7 '*'
on its lines, markers "12012"/"tlh--" in columns 1-5): a former loop that
read the school table and wrote every school to the work file. In the staged
source it is inactive; the current behaviour for a blank school is simply to
pass the "all authorised schools" scope flag to the controller.

A second commented-out span sits in CHKSTR (column 7 '*' lines, markers
"12012" and "|"): a former school-authority lookup variant (an alternative
ELSE branch and a chain against a school-authority keyed view) that was
replaced by the direct SGM527 call, which is the active logic documented in
BR-005.

CLP comments are the /* */ banner blocks (header) and the notes "RETRIEVE
OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ" and "GOTO INTERACT"; no
retired CL statements are present.

Header note (RPG lines 1-7): program name SPM118, written 11 Mar 2013,
programmer Janice Tay. Display file history (SPM118FM header comments):
earlier build 07/10/1991 (TRACY), 14:23:14 build (QPGMR), rebuild
20/03/2013 (TAYLH).

## 13. Considerations for Modernisation

- Add the standard school-user authority check (SGM580 or equivalent) to the
  controller, aligning this module with its siblings, so access does not
  depend on the calling menu alone.
- Fix or confirm the run time validation (BR-012): extract minutes and
  seconds with MOD 100 so that normal clock times (for example 09:00:00) are
  accepted.
- Correct the green-screen heading ("Event performance reporting selection
  screen") and the batch job name (SDO_RACI) to match the studio RA to SI
  module, or document them intentionally.
- Add error handling around the MENU16 lookup and the SBMJOB submission, and
  show the user a clear failure message when the job cannot be queued.
- Remove the dead message 04 or use it when a report field contains a value
  other than 'X' or blank.
- Remove or document the purpose of the start-up MENUCTL chain (explicit key,
  handled error) or drop it.
- Centralise the date format conversions (DATGET/DATCHG/DAT505/DAT507/IDATE)
  into one dated utility so that the 'SYS' format is defined in a single
  place.
- Stage SPM119JQ (and its printer file) so the report layout can be
  documented; bringing the batch listing under the same documentation standard
  would complete the module specification.
- Consider replacing the shared multi-member work file hand-off with a
  job-specific parameter list or temporary file to reduce coupling between
  the screen program and the batch job.


## 9. User Stories

The complete User Stories document is embedded verbatim below (identical to
`SPM118-User-Stories.md`).

---

# Studio RA To SI Adjustment Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Studio RA To SI Adjustment
Listing** module (menu S660, program SPM118 / controller SPM118CL). Every
story is traceable to the staged source (`SPM118CL.CLP`, `SPM118.RPG`,
`SPM118FM.DSPF`). Acceptance criteria are written to be testable against the
documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S660 -- Studio RA To SI Adjustment Listing |
| Primary Program | SPM118 |
| Controller | SPM118CL |
| Menu | S660 Studio RA To SI Adjustment Listing |
| Access Level | None at controller level (menu + IBM i object authority only); per-school check via SGM527 for a typed school |
| Source Files | SPM118CL.CLP (72L), SPM118.RPG (387L), SPM118FM.DSPF (103L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and Security | US-001, US-002 |
| Epic 2: Choosing Schools | US-003, US-004, US-005 |
| Epic 3: Choosing Reports and Scheduling | US-006, US-007 |
| Epic 4: Submission and Confirmation | US-008, US-009 |

## How to Access This Module

Menu option S660 "Studio RA To SI Adjustment Listing" runs controller
SPM118CL. The controller prepares a unique per-run work file member and opens
a single screen (green-screen title: 'Event performance reporting selection
screen') carrying the title "Studio RA Adj To SI Listings". The screen offers:
a School field (blank, a school number, or a multi-school selection via
Cmd 02), a Report Month field (YYYYMM), two report choices ("1. Details by
School,Student/Payee#" and "2. Summary By School"), an optional Run at Date
(DD/MM/YYYY) and Run at Time (HH:MM:SS), and the command hints "Cmd 01 =
Return", "Cmd 02 = Multi School", "Cmd 07 = Accept Selections". The system
date and time are shown in the header.

## Epic 1: Entry and Security

### US-001 | Understand that no program-level authority gate exists in this
### module
As a **school administration user**, I want to know exactly what access
controls apply before this listing can be requested, so that I can rely on
the right safeguards.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I run menu option S660, when the controller starts, then it performs
  no program-level user authority check (no SGM580/GETUSR call in the staged
  controller).
- Given I am signed in, when I select the menu option, then entry depends on
  the calling menu and on IBM i object authority (flagged as a deviation from
  sibling modules).
- Given I type a single school number, when the screen validates, then my
  authority for that school is checked and a not-authorised school is
  rejected with "You are not authorised to access this school."
Business Rules Covered: BR-001, BR-005
Notes for Business Owners: the absence of a controller-level gate is a
documented deviation; see Known Gaps.

### US-002 | Choose the report month and have it validated
As a **school administration user**, I want to state which month the studio
RA to SI adjustment listing should cover, so that I get the right financial
period.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given the entry screen, when I enter the Report Month as six digits in
  YYYYMM form, then the value is accepted when valid.
- Given a blank/zero report month, when the screen validates, then "Report
  month must not be blank !" is shown and I can re-enter.
- Given an impossible month (for example month 13), when the screen
  validates, then "Report month must be in YYYYMM format." is shown.
- Given a year outside the allowed year range (system options 9911 to 9912),
  when the screen validates, then "Year MUST be within <from> and <to>." is
  shown.
- Given a report month later than the current month, when the screen
  validates, then "Report month must be <= system month." is shown.
- Given a valid report month, when I accept, then it is passed to the batch
  listing job.
Business Rules Covered: BR-006, BR-007, BR-013

## Epic 2: Choosing Schools

### US-003 | Select a single school and have it checked for existence and my
### authority
As a **school administration user**, I want to limit the listing to one
school by typing its number, so that I get a school-specific report.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I type a school number, when the screen validates, then the number is
  looked up in the school table.
- Given the school does not exist, when the screen validates, then "School
  selected does not exist." is shown and I can re-enter.
- Given the school exists, when the screen validates, then the school name is
  shown beside the number and my authority for the school is checked.
- Given I am not authorised for the school, when the screen validates, then
  "You are not authorised to access this school." is shown.
- Given a valid, authorised school, when I accept, then the school is stored
  for the batch job and the listing covers that school only.
Business Rules Covered: BR-003, BR-004, BR-005, BR-013

### US-004 | Select several schools at once with the multi-school selector
As a **school administration user**, I want to pick several schools in one
pass, so that one print job covers all of them.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given I press Cmd 02 (Multi School), when the selector opens, then I can
  choose one or more schools.
- Given I select at least one school, when I return to the screen, then the
  school line shows "Multi-selected", the school field is write-protected,
  and the selected schools are held for the batch job.
- Given I make no selection in the selector, when I return to the screen,
  then the school field reverts to the "(Blank = all authorised schools)"
  state.
- Given "Multi-selected", when I accept, then the batch job covers the
  selected schools.
Business Rules Covered: BR-003, BR-013

### US-005 | Leave the school field blank to run for all authorised schools
As a **school administration user**, I want to leave the school field blank
to run the listing for all schools I am authorised for, so that I get a full
picture without extra effort.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given the school field is blank, when the screen validates, then no school
  existence or authority check is made for a specific school.
- Given a blank school field, when I accept, then the batch job is told the
  scope is "all authorised schools" and no school is written to the work
  file by the screen program.
Business Rules Covered: BR-003, BR-013

## Epic 3: Choosing Reports and Scheduling

### US-006 | Choose which report layout(s) to include
As a **school administration user**, I want to choose the details report, the
summary report, or both, so that I print exactly what I need.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given the entry screen, when I mark report 1 ("Details by
  School,Student/Payee#") and/or report 2 ("Summary By School") with the
  letter 'X', then those layout(s) are included in the batch job.
- Given I mark neither report, when the screen validates, then "At least one
  report must be selected." is shown and I can re-enter.
- Given at least one marked report, when I accept, then the report choices
  are passed to the batch job.
Business Rules Covered: BR-008, BR-013

### US-007 | Schedule the print job for a later date and time
As a **school administration user**, I want to enter a future Run at Date and
Run at Time so that the listing is printed by the batch system at a
convenient moment.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given I leave both the Run at Date and the Run at Time blank, when I
  accept, then the job is submitted immediately to the batch queue.
- Given I enter a Run at Time but leave the Run at Date blank, when the
  screen validates, then "Invalid Run at Date entered." is shown.
- Given I enter a Run at Date, when the screen validates, then it must be a
  valid calendar date in the allowed year range and not before the current
  date; failures show "Invalid Run at Date entered." or "Run at Date cannot
  be before Current Date." (or the year range message).
- Given I enter a Run at Date but leave the Run at Time zero, when the
  screen validates, then "Run at Time can only be 0 if the Run at Date is
  blank." is shown.
- Given I enter an out-of-range Run at Time (or one already past on the
  current date), when the screen validates, then "Invalid Run at Time
  entered." is shown. (See Business Rules BR-012 for the defect observation
  on the staged minute/second checks.)
- Given a valid run date and time, when I accept, then the controller
  schedules the batch job for that date and time.
Business Rules Covered: BR-009, BR-010, BR-011, BR-012, BR-013

## Epic 4: Submission and Confirmation

### US-008 | Have the print job submitted to the correct batch queue and see
### confirmation
As a **school administration user**, I want the print job to go to the job
queue configured for this purpose, with a confirmation display, so that I
know the request was taken.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I accept with Cmd 07, when the controller submits, then it looks up
  system option 8228 (via MENU16) and uses its value as the batch job queue
  name.
- Given the submission, when the job is queued, then it runs the listing
  program SPM119JQ (job name SDO_RACI) with the report month, the two report
  flags, the school-scope flag, and the per-run work file member name; the
  report layouts themselves are produced by that batch program (not staged).
- Given both run date and time are blank, when the job is queued, then it
  runs immediately; otherwise it runs at the scheduled date and time.
- Given the job is queued, when the controller finishes, then it displays the
  job-queue status (MSGJOBQ).
Business Rules Covered: BR-013

### US-009 | Cancel out without submitting any print job
As a **school administration user**, I want to leave the module at any point
without submitting a print job, so that a mistaken entry cannot trigger a
batch run.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I press Cmd 01 (Return) at any time before acceptance, when the
  module ends, then no job is submitted and the per-run work file member is
  removed.
- Given a validation failure, when the screen re-displays, then no job has
  been submitted; I can correct the input and retry.
Business Rules Covered: BR-014

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No controller authority check | The module has no SGM580/GETUSR gate; access depends on the calling menu and object authority (deviation from sibling modules) | US-001 |
| Batch listing not staged | SPM119JQ is not staged; the actual report layouts (details, summary) and printer routing cannot be documented | US-008 |
| Run time validation defect | As staged, run times with non-zero hours/minutes (e.g. 09:00:00) fail validation; only 00:00:SS appears to pass the staged checks | US-007 |
| Job queue option is data | Option 8228 names the batch queue; if missing/blank, behaviour falls back to the default queue; queue submission failures are not checked | US-008 |
| Stale heading and job name | The screen heading says "Event performance reporting selection screen" and the job is named SDO_RACI, both apparently inherited from a copied module | US-008 |
| Shared work file | The hand-off work file (WRKDLC) is shared; per-run isolation relies on a unique member name and file override | US-003, US-004, US-005, US-008 |

## Considerations for Modernisation

1. Add the standard school-user authority check (SGM580 or equivalent) to the
   controller so the module is gated like its siblings.
2. Fix the run time minute/second extraction (use MOD 100) so normal clock
   times can be scheduled.
3. Correct the green-screen heading and job name to match the studio RA to SI
   module.
4. Add error checking around the job queue lookup and job submission with a
   clear user-facing failure message.
5. Stage SPM119JQ and its printer file so the report layouts can be
   documented and tested.
6. Replace the shared work file hand-off with a job-specific parameter list
   or temporary object to reduce coupling.


## 9A. Embedded ERD (Business View)

The complete ERD document is embedded verbatim below (identical to
`SPM118-ERD.md`).

---

# Studio RA To SI Adjustment Listing
## Entity Relationship Diagram (Business View)
> **Module:** Studio RA To SI Adjustment Listing (SPM118CL / SPM118)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPM118FM (display), MENUCTL, TBLSTR, MENUPRF, WRKDLC, OPTIONS, OPTIONX (via utilities), SCHUAL (via SGM527), MBRROLL (via MBRGET)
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
| School | TBLSTR | School number | Store/school master table; a typed school number is checked for existence here and the school name is displayed |
| School User Authority | SCHUAL (via SGM527) | User number + school code | User-to-school authority pairs; no record means authorised by default (per staged SGM527) |
| User Menu Preference | MENUPRF | User profile | Per-user preferences; the user number is used as part of the school table lookup key |
| Menu Control | MENUCTL | Control key (not explicit in staged code) | System/screen heading text chained at start-up; drives the screen heading fields |
| Work Selection | WRKDLC | Store number + department | Shared multi-member work file; a unique per-run member carries the selected school(s) to the batch job |
| System Option | OPTIONS | Option number (8228) | Batch job queue name for the print job (read by MENU16) |
| Year Range Option | OPTIONX | Option number (9911 / 9912) | Allowed from-year and to-year for date validation (read by DAT506) |
| Print Run Request | in-session screen data | n/a (not stored) | The user's selection: report month, report flags, school selection, run at date/time |
| Batch Print Job | job entry SPM119JQ (job name SDO_RACI) | Job name SDO_RACI | The submitted job carrying report month, report flags, school-scope flag, work file member name |
| Studio RA To SI Adjustment Listing | report produced by SPM119JQ | n/a (not staged) | The printed output; layout "Unable to determine from source code." |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL ||--o{ SCHOOL_USER_AUTHORITY : "restricted by"
    USER_MENU_PREFERENCE ||--o{ SCHOOL : "keys lookup for"
    SCHOOL_USER_AUTHORITY ||--o| PRINT_RUN_REQUEST : "gates school choice on"
    MENU_CONTROL ||--o| PRINT_RUN_REQUEST : "heads the screen for"
    PRINT_RUN_REQUEST ||--o| WORK_SELECTION : "stores schools in"
    PRINT_RUN_REQUEST ||--o| BATCH_PRINT_JOB : "requests"
    BATCH_PRINT_JOB }o--|| JOB_QUEUE : "queued on"
    SYSTEM_OPTION ||--o| JOB_QUEUE : "names"
    BATCH_PRINT_JOB ||--o| STUDIO_RA_TO_SI_LISTING : "produces"
    PRINT_RUN_REQUEST }o--|| YEAR_RANGE_OPTION : "checked against"

    SCHOOL {
        numeric SchoolNumber
        string SchoolName
        string ShortName
    }
    SCHOOL_USER_AUTHORITY {
        numeric UserNumber
        numeric SchoolCode
    }
    USER_MENU_PREFERENCE {
        string UserProfile
        numeric UserNumber
        string DefaultMenu
        string UsersJobQueue
        string DefaultJobDescription
    }
    MENU_CONTROL {
        string SystemNameCentered
        string ScreenName
        string ShortName
    }
    WORK_SELECTION {
        numeric StoreNumber
        numeric Department
        numeric TotalCharges
    }
    SYSTEM_OPTION {
        numeric OptionNumber
        string JobQueueName
    }
    YEAR_RANGE_OPTION {
        numeric OptionNumber
        numeric FromYear
        numeric ToYear
    }
    PRINT_RUN_REQUEST {
        numeric ReportYearMonth
        string Report1Flag
        string Report2Flag
        string SchoolScopeFlag
        date RunAtDate
        time RunAtTime
        string ReturnCommand
    }
    BATCH_PRINT_JOB {
        string JobName
        numeric ReportYearMonth
        string Report1Flag
        string Report2Flag
        string SchoolScopeFlag
        string WorkFileMember
        date ScheduleDate
        time ScheduleTime
    }
    JOB_QUEUE {
        string JobQueueName
    }
    STUDIO_RA_TO_SI_LISTING {
        string Report1DetailsBySchoolStudent
        string Report2SummaryBySchool
    }
```

## 3. Entity Definitions

### 3.1 School (TBLSTR)

Staged file definition text: "MMS Store Table". The program uses only the
key and the name fields.

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | Numeric (3) | School/store number; the key the user's typed school is looked up with |
| STRNAM | Char (30) | School/store name; displayed beside the typed number when found |
| (other fields) | various | Store master attributes (address, phone, region, flags...); not used by this module |

Note: the staged file definition carries a single key (school number), while
the program looks schools up with a two part key (user number plus school
number); see Known Gaps.

### 3.2 School User Authority (SCHUAL, via SGM527)

| Field | Type | Business meaning |
|---|---|---|
| User number | Char (50) | The user's internal number (from the user menu preference record) |
| School code | Char (30) | The school the authority entry applies to |

Per the staged SGM527: a user with no SCHUAL record is authorised by default;
a user with a record must pass the sales-team/staff chain test (TBLSTX with
the "is accessible school" flag) to be authorised.

### 3.3 User Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | Char (10) | User profile (key) |
| MENDEF | Char (6) | Default menu |
| MENJBD | Char (10) | Default job description |
| MENPRQ | Char (10) | Output queue override |
| MENUJQ | Char (10) | User's job queue override |
| MENCMP | Numeric (3) | Default G/L company |
| MENUSR | Numeric (5) | User number; used by the module as the first part of the school table lookup key |

### 3.4 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | Char (40) | System name |
| CTLCTR | Char (40) | System name centered; displayed at row 1 of the screen (same-named display field) |
| CTLSHT | Char (10) | Short name |
| CTLSCR | Char (78) | Screen name; displayed at row 22 of the screen (same-named display field) |
| CTLUS1-CTLUS5 | Char (10) | Fastpath user names 01-05; not used by this module |

### 3.5 Work Selection (WRKDLC)

Staged file definition text: "Delivery Charge Work File" (shared work file;
only the store number field is used by this module).

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | Numeric (3) | Selected school number (single school mode) or each multi-selected school (SST632 mode); first key field |
| WDEPT | Numeric (3) | Billing department; second key field; not set by this module (initial value) |
| WCHARG | Numeric (9,2) | Total charges; not used by this module |
| WCAMTD | Numeric (9,2) | Type D charges; not used by this module |
| WCAMTT | Numeric (9,2) | Type T charges; not used by this module |
| WCAMTO | Numeric (9,2) | Type O charges; not used by this module |

The controller creates a unique member (MBRGET/ADDMBR) and overrides the file
to it for the run; the member name is passed to the batch job.

### 3.6 System Option (OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 8228 | Numeric | Menu option number looked up by MENU16 |
| CTLQAL / Job queue name | Char (10) | Alpha value used by the controller as the SBMJOB job queue name |

### 3.7 Year Range Option (OPTIONX)

| Field | Type | Business meaning |
|---|---|---|
| Option 9911 | Numeric | From-year control record; value = minimum allowed year |
| Option 9912 | Numeric | To-year control record; value = maximum allowed year |

Used by DAT506 when validating the report month and the run at date. The
OPTIONX file definition is not staged; the option numbers are taken from the
staged DAT506 usage documented in sibling modules.

### 3.8 Print Run Request (in-session screen data)

| Field | Type | Business meaning |
|---|---|---|
| Report year/month | Numeric (6) | Report month in YYYYMM form (mandatory, not later than current month) |
| Report 1 flag | Char (1) | 'X' = include "Details by School,Student/Payee#" |
| Report 2 flag | Char (1) | 'X' = include "Summary By School" |
| School scope flag | Char (1) | 'Y' = school(s) selected (single or multi), 'N' = all authorised schools |
| Run at date | Numeric (8) | Run at date in DDMMYYYY; zero = immediate run |
| Run at time | Numeric (6) | Run at time in HHMMSS; zero = immediate run |
| Return command | Char (2) | 'KA' = Return, 'OK' = Accept Selections |

### 3.9 Batch Print Job (SPM119JQ, job name SDO_RACI)

| Field | Type | Business meaning |
|---|---|---|
| Job name | Char | SDO_RACI (fixed in the controller); program SPM119JQ |
| PARM 1 (report month) | Char (6) | Report month in YYYYMM form |
| PARM 2 (report 1 flag) | Char (1) | 'X' = include details report |
| PARM 3 (report 2 flag) | Char (1) | 'X' = include summary report |
| PARM 4 (school scope flag) | Char (1) | 'Y' = schools in the work file member, 'N' = all authorised schools |
| PARM 5 (work file member) | Char (8) | Unique WRKDLC member holding the selected school(s) |
| SCDDATE / SCDTIME | Char (6) | Scheduled date (DDMMYY) / time (HHMMSS) -- only when run date and time are both non-zero |

### 3.10 Studio RA To SI Adjustment Listing (report)

| Field | Type | Business meaning |
|---|---|---|
| Report 1 | layout | "Details by School,Student/Payee#" -- produced by SPM119JQ; "Unable to determine from source code." (not staged) |
| Report 2 | layout | "Summary By School" -- produced by SPM119JQ; "Unable to determine from source code." (not staged) |

## 4. Relationship Descriptions

- **SCHOOL -- SCHOOL_USER_AUTHORITY:** authority entries restrict which
  schools a user with SCHUAL records may select; a user with no entries is
  authorised by default (per staged SGM527).
- **USER_MENU_PREFERENCE -- SCHOOL:** the user number from the preference
  record is the first part of the two part key used to look the typed school
  up in the school table.
- **SCHOOL_USER_AUTHORITY -- PRINT_RUN_REQUEST:** when a single school is
  typed, the authority check (SGM527) gates the selection before acceptance.
- **MENU_CONTROL -- PRINT_RUN_REQUEST:** the menu control file is chained at
  start-up before the first screen; the system name centered and screen name
  fields are displayed via same-named display fields (the chain key is not
  explicit in the staged code).
- **PRINT_RUN_REQUEST -- WORK_SELECTION:** on acceptance, a single selected
  school is written to the per-run work file member (multi-selected schools
  are already there, written by the multi-school selector); a blank school
  writes nothing and passes the "all authorised schools" scope flag.
- **PRINT_RUN_REQUEST -- BATCH_PRINT_JOB:** on Cmd 07 acceptance the in-session
  selection becomes one batch job; the report month, report flags, school
  scope flag, and work file member name are passed as job parameters; the run
  date/time serve only to schedule the job.
- **SYSTEM_OPTION -- JOB_QUEUE:** option 8228 names the batch job queue the
  job is submitted to; the option is data-driven and not visible in the staged
  source.
- **BATCH_PRINT_JOB -- JOB_QUEUE:** the job SDO_RACI is placed on the queue,
  either immediately or at the scheduled date/time.
- **BATCH_PRINT_JOB -- STUDIO_RA_TO_SI_LISTING:** the batch program produces
  the listing; its layout is outside the staged source.
- **PRINT_RUN_REQUEST -- YEAR_RANGE_OPTION:** the report month (and the run at
  date) are validated against the from/to year options 9911/9912 by DAT506.

## 5. Key Design Notes

- This module stores no business data: it reads master/control files, converts
  a one-screen selection into a per-run work file member plus a queued batch
  job. All "entities" other than the master and option files are either
  session data or job-queue artifacts.
- The hand-off to the batch job is a shared multi-member work file (WRKDLC):
  per-run isolation comes from a unique member name (roll counter) plus a file
  override; the member name travels as a job parameter.
- Entity names in the diagram are business terms; physical file names appear
  in the overview table and definitions only, per the Business View v2
  standard.
- The report itself (studio RA to SI adjustment listing) is produced by the
  batch program SPM119JQ, which is not staged; the report entity is therefore
  descriptive only.
- The display file SPM118FM contributes the one-screen input surface (record
  SCRN1); it is a presentation object, not a stored entity.

## 6. Known Gaps and Migration Notes

- SPM119JQ is not staged; the report layout, printer routing, and any files it
  reads or writes are "Unable to determine from source code."
- The file definitions (DDS) for OPTIONS, OPTIONX, SCHUAL, and MBRROLL are not
  staged in this module's folder (OPTIONS.pf is staged elsewhere; OPTIONX,
  SCHUAL and MBRROLL are referenced only through the staged utility programs);
  only the records referenced by the staged code (option 8228, options
  9911/9912, user/school authority pairs, roll counter) are documented.
- The staged TBLSTR definition has a single key (school number) while the
  module looks schools up with a two part key (user number plus school
  number); the production key or keyed view is not visible in the staged
  source.
- The MENUCTL chain key is not explicit in the staged code; the heading text
  actually displayed is "Unable to determine from source code."
- The 'SYS' date format used with IDATE/DATCHG for the run date is defined in
  DATCHG, which is a staged stub; its exact six-digit layout is "Unable to
  determine from source code."

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SPM118CL.CLP, SPM118.RPG, SPM118FM.DSPF |


## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Single school entered must exist in the school table | 01 "School selected does not exist." |
| V02 | User must be authorised for a single school entered (SGM527) | 02 "You are not authorised to access this school." |
| V03 | At least one report must be selected with 'X' | 03 "At least one report must be selected." |
| V04 | Run at Date: present when a run time is entered; must be a valid calendar date | 05 "Invalid Run at Date entered." |
| V05 | Run at Date must be inside the allowed year range | DAT506 message ("Year MUST be within ...") |
| V06 | Run at Date must not be before the current system date | 06 "Run at Date cannot be before Current Date." |
| V07 | Run at Time: must be present when the run date is entered | 07 "Run at Time can only be 0 if the Run at Date is blank." |
| V08 | Run at Time must be in range 00:00:00-23:59:59 (plus the staged DIV/Z-ADD checks, see BR-012) | 08 "Invalid Run at Time entered." |
| V09 | If the run date is today, the run time must be after the current system time | 08 "Invalid Run at Time entered." |
| V10 | Report month must not be zero/blank | 09 "Report month must not be blank !" |
| V11 | Report month must form a valid calendar first-of-month date | 10 "Report month must be in YYYYMM format." |
| V12 | Report month year must be inside the allowed year range | DAT506 message |
| V13 | Report month must not be later than the current system month | 11 "Report month must be <= system month." |

## 11. Business Objects

| Business object | Where it lives | Meaning |
|---|---|---|
| Print run request | In-session (SCRN1 fields) | Report month, report 1/2 flags, school selection, run at date/time; validated and returned to the controller |
| Work selection record | WRKDLC, unique per-run member | The selected school number (single school mode) or the multi-selected school list (SST632 mode) handed to the batch job |
| Work member name | Controller variable (from MBRGET) | Unique WRKDLC member name; travels as the last job parameter |
| Job submission | Job queue named by option 8228 | SPM119JQ under job name SDO_RACI, with report month, report flags, scope flag, member name; immediate or scheduled |
| Job status display | MSGJOBQ screen (MSGJOBFM, not staged) | Confirmation of the queued job; exact content "Unable to determine from source code." |
| Listing report | Produced by SPM119JQ (not staged) | Report 1 details by school/student/payee; report 2 summary by school |

## 12. Database Analysis

### 12.1 SPM118FM -- Display File

One record format (SCRN1), 24 x 80, control functions CF01/CF02/CF07, KEEP,
BLINK, PRINT, MSGLOC(24), CHGINPDFT(CS). Presentation only; see section 14.

### 12.2 MENUCTL -- Menu Control

Fields (staged definition): system name (40), system name centered (40,
displayed at row 1 via the same-named display field), short name (10), screen
name (78, displayed at row 22 via the same-named display field), fastpath
user names 01-05 (10 each). Chained at start-up without an explicit key
operand; chain error 99 not tested (section 3.2).

### 12.3 TBLSTR -- School (Store) Master

Staged definition text: "MMS Store Table" (JDA-derived store master used as
the school table). Key in the staged definition: school number (3 digits).
Fields used by this module: school number (key), school name (30, displayed).
The program looks schools up with a two part key (user number part, school
number); see 23.2 for the key observation.

### 12.4 MENUPRF -- User Menu Preference

Staged definition (unique on user profile): user profile (10, key), default
menu (6), default job description (10), output queue override (10), user's
job queue override (10), default G/L company (3), user number (5). The
program chains it on the signed-in user profile; when no record exists the
user number field value is copied into the school lookup key field, and when
a record exists the key field is zeroed (as staged, the key field is zero in
both branches; the business intent of the non-zero branch is "Unable to
determine from source code.").

### 12.5 WRKDLC -- Shared Work File

Staged definition (unique on store number + department; record text
"Delivery Charge Work File"): store number (3), billing department (3), total
charges (9 2), type D charges (9 2), type T charges (9 2), type O charges
(9 2). This module uses only the store number; the department and charge
fields are not set by it. Per-run isolation via a unique member (MBRGET/
ADDMBR) plus OVRDBF; the member is removed on cancel (ZAPMBR).

### 12.6 OPTIONS / OPTIONX -- System Options

OPTIONS (staged definition elsewhere in the repo): option records looked up
by MENU16; option 8228's alpha value is the batch job queue name for this
module. OPTIONX (not staged): per the staged DAT506 usage, options 9911 (from
year) and 9912 (to year) bound the allowed years for the report month and the
run date.

### 12.7 SCHUAL -- School User Authority (via SGM527)

Staged in the SST930 module folder. User-to-school authority pairs (user
number, school code). Per the staged SGM527: no record = authorised by
default; a record triggers the sales-team/staff chain test (TBLSTX, not
staged) for the school.

### 12.8 MBRROLL -- Member Name Roll Counter (via MBRGET)

Not staged. Referenced by the staged MBRGET: a counter record chained on a
fixed key, incremented (or written), and converted to a member name
('M' plus the running number).

### 12.9 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL ||--o{ SCHOOL_USER_AUTHORITY : "restricted by"
    USER_MENU_PREFERENCE ||--o{ SCHOOL : "keys lookup for"
    SCHOOL_USER_AUTHORITY ||--o| PRINT_RUN_REQUEST : "gates school choice on"
    MENU_CONTROL ||--o| PRINT_RUN_REQUEST : "heads the screen for"
    PRINT_RUN_REQUEST ||--o| WORK_SELECTION : "stores schools in"
    PRINT_RUN_REQUEST ||--o| BATCH_PRINT_JOB : "requests"
    BATCH_PRINT_JOB }o--|| JOB_QUEUE : "queued on"
    SYSTEM_OPTION ||--o| JOB_QUEUE : "names"
    BATCH_PRINT_JOB ||--o| STUDIO_RA_TO_SI_LISTING : "produces"
    PRINT_RUN_REQUEST }o--|| YEAR_RANGE_OPTION : "checked against"

    SCHOOL {
        numeric SchoolNumber
        string SchoolName
        string ShortName
    }
    SCHOOL_USER_AUTHORITY {
        numeric UserNumber
        numeric SchoolCode
    }
    USER_MENU_PREFERENCE {
        string UserProfile
        numeric UserNumber
        string DefaultMenu
        string UsersJobQueue
        string DefaultJobDescription
    }
    MENU_CONTROL {
        string SystemNameCentered
        string ScreenName
        string ShortName
    }
    WORK_SELECTION {
        numeric StoreNumber
        numeric Department
        numeric TotalCharges
    }
    SYSTEM_OPTION {
        numeric OptionNumber
        string JobQueueName
    }
    YEAR_RANGE_OPTION {
        numeric OptionNumber
        numeric FromYear
        numeric ToYear
    }
    PRINT_RUN_REQUEST {
        numeric ReportYearMonth
        string Report1Flag
        string Report2Flag
        string SchoolScopeFlag
        date RunAtDate
        time RunAtTime
        string ReturnCommand
    }
    BATCH_PRINT_JOB {
        string JobName
        numeric ReportYearMonth
        string Report1Flag
        string Report2Flag
        string SchoolScopeFlag
        string WorkFileMember
        date ScheduleDate
        time ScheduleTime
    }
    JOB_QUEUE {
        string JobQueueName
    }
    STUDIO_RA_TO_SI_LISTING {
        string Report1DetailsBySchoolStudent
        string Report2SummaryBySchool
    }
```

## 13. Data Flow

1. **In:** the signed-in user profile (system), the master/control records
   (MENUCTL, MENUPRF, TBLSTR, OPTIONS via MENU16, OPTIONX via DAT506, SCHUAL
   via SGM527), and the user's keying on SCRN1.
2. **Screen program processing:** validation of the school selection
   (existence + authority), the report month (presence, format, year range,
   not future), the report marks, and the run date/time; storage of the
   selection into the overridden WRKDLC member (single school mode); return
   of the selections and the return code to the controller.
3. **Controller hand-off:** job parameters (report month as characters,
   report 1 flag, report 2 flag, school-scope flag, work member name) plus
   schedule date/time when applicable, submitted to the job queue named by
   option 8228.
4. **Batch (not staged):** SPM119JQ reads the parameters and the work file
   member and produces the listing report(s); its data flow beyond the
   parameters is "Unable to determine from source code."
5. **Out:** the printed listing (SPM119JQ), the job-queue status display
   (MSGJOBQ), and the removed work member on cancel (ZAPMBR).

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection Screen (SPM118FM, record format: SCRN1)

(green-screen title: 'Event performance reporting selection screen'; program
title shown at row 2: "Studio RA Adj To SI Listings")

| Row | Screen element | Business meaning | Mode |
|---|---|---|---|
| 1 | System name centered (row 1, col 20) | Heading from the menu control file (same-named field) | Display |
| 1 | Date (row 1, col 71, ddmmyyyy) | System date with century | Display |
| 2 | Time (row 2, col 71) | System time | Display |
| 2 | Title (row 2, col 20) | "Studio RA Adj To SI Listings" | Display |
| 5 | School (row 5, col 28, 3 digits) | School number; blank = all authorised schools | Input; write-protected in multi-school mode |
| 5 | School name (row 5, col 35) | Caption "(Blank = all authorised schools)", the school name, or "Multi-selected" | Display |
| 7 | Report Month (row 7, col 28, 6 digits, YYYYMM) | Report month for the listing | Input |
| 10 | "Report(s) Include" label (row 10, col 10) | Section label | Text |
| 11 | Report 1 "Details by School,Student/Payee#" (row 11, col 30, 1 char) | Mark 'X' to include the details report | Input |
| 12 | Report 2 "Summary By School" (row 12, col 30, 1 char) | Mark 'X' to include the summary report | Input |
| 15 | Run at Date (row 15, col 30, 8 digits, dd/mm/yyyy) | Optional schedule date; blank = immediate | Input |
| 17 | Run at Time (row 17, col 30, 6 digits, hh:mm:ss) | Optional schedule time | Input |
| 21 | Error line (row 21, col 10, 60 chars) | Validation message from the message table | Display |
| 22 | Screen name (row 22, col 2, 78 chars) | From the menu control file (same-named field) | Display |
| 23 | Command hints | "Cmd 01 = Return", "Cmd 02 = Multi School", "Cmd 07 = Accept Selections" | Text |

Command keys: Cmd 01 (Return), Cmd 02 (Multi School -- opens the SST632
multi-school selection screen), Cmd 07 (Accept Selections). Field-condition
highlights: school (error), report month (error), report flags (not
selected), run date (error), run time (error); school write-protect in
multi-school mode.

## 15. Reports

| Report | Produced by | Trigger | Content |
|---|---|---|---|
| Details by School,Student/Payee# (report 1) | SPM119JQ (not staged) | Report 1 flag 'X' | Studio RA to SI adjustments in detail, by school, student/payee number -- "Unable to determine from source code." |
| Summary By School (report 2) | SPM119JQ (not staged) | Report 2 flag 'X' | Studio RA to SI adjustments summarised by school -- "Unable to determine from source code." |

Both reports cover the selected report month and the selected school scope.
No printer file for SPM119JQ is staged; printer routing is "Unable to
determine from source code."

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| MBRGET | SPM118CL | Generate unique work file member name (roll counter) | Available |
| ADDMBR | SPM118CL | Create the unique member in WRKDLC (retry logic) | Available |
| SPM118 | SPM118CL | Main selection screen program (this module) | Available |
| MENU16 | SPM118CL | Look up system option 8228 (job queue name) in the OPTIONS file | Available |
| SPM119JQ | SPM118CL (via SBMJOB) | Batch listing program for the studio RA to SI adjustment listing | Not found |
| MSGJOBQ | SPM118CL | Job-queue status message display (parameter 'SPM119JQ ' or 'SDO_RACI  ') | Available (CTLSRC) |
| ZAPMBR | SPM118CL | Remove the per-run WRKDLC member on cancel | Available |
| SST632 | SPM118 | Multi-school selection screen; maintains the selected school list in the WRKDLC work file | Available |
| SGM527 | SPM118 | Check the user's authority for a single school entered (SCHUAL/TBLSTX) | Available |
| SGM525 | SPM118 | Validate DDMMYYYY calendar date format (report month check) | Available |
| DAT507 | SPM118 | Date format conversion (YMD to DMY and back) | Available (CTLSRC) |
| DAT506 | SPM118 | Validate date within allowed year range (OPTIONX 9911/9912) | Available |
| DAT505 | SPM118 | Convert DDMMYYYY to DDMMYY plus century (run date) | Available |
| IDATE | SPM118 | Validate six-digit date (format 'SYS') | Available |
| DATCHG | SPM118 | Date format conversion (SYS to/from YMD) | Not found (staged stub only) |
| DATGET | SPM118 | Retrieve current system date (CYYMMDD) | Not found (staged stub only) |
| DATE10 | SPM118 | System date with century (DDMMYYYY) for the screen header | Available (CTLSRC) |
| MENU13 | MSGJOBQ (utility, one level down) | Screen heading for the job status display | Not found |

"Available" = staged with real content in this repository (module folder,
SST930 folder, or _SUBPROGRAMS); "Available (CTLSRC)" = CTLSRC/MMSRC family
utility staged in _SUBPROGRAMS.

### 16.2 Display Files

| Display file | Used by | Status |
|---|---|---|
| SPM118FM | SPM118 (this module) | Staged (module folder) |
| SST632FM | SST632 (multi-school selector) | Staged (_SUBPROGRAMS) |
| MSGJOBFM | MSGJOBQ (job status display) | Not found (only the MSGJOBQ controller is staged) |

## 17. Error Handling

- **Screen level (SPM118):** every validation failure copies the matching
  message from the program's message table into the error line, sets the
  corresponding field-condition indicator, and re-displays the screen (GOTO
  START). There is no abort path from validation; the user corrects and
  retries, or presses Cmd 01 to leave.
- **Field-condition indicators set by the staged code:** 21 (school error),
  22 (multi-school write-protect), 23 (report month error), 27 (no report
  selected), 31 (run date error), 32 (run time error). Indicators 25-32 are
  cleared at the start of each display pass; indicator 21 is not cleared by
  the staged code, so a school-error highlight persists on later passes until
  the multi-school state changes the field (see 23.2).
- **Subroutine-level chains:** the MENUCTL chain (error 99), the TBLSTR
  chain (error 99 drives the "school does not exist" message), and the
  WRKDLC chain in WRTDTA (error 99 decides write vs skip) are the only
  tested chain conditions.
- **Controller level (SPM118CL):** no MONMSG or error handling; if MBRGET,
  ADDMBR, MENU16, SBMJOB, MSGJOBQ, or ZAPMBR fails, the failure surfaces per
  IBM i defaults. The staged MBRGET/ADDMBR/ZAPMBR utilities carry their own
  retry logic (up to eight attempts on busy-file conditions).
- **Message table:** 11 messages (section 17 of the Business Rules Wiki,
  verbatim in section 10 of this document's embedded wiki); message 04 is
  defined but never displayed by the staged code.

## 18. Security

- **Controller-level authorisation: none.** SPM118CL contains no SGM580,
  GETUSR, or SGM527 call. Entry is enforced by the calling menu and by IBM i
  object authority on SPM118CL, SPM118, and the files. This is a deviation
  from the SGM580 pattern used by most sibling listing modules and is
  flagged as a business risk (BR-001, section 11 of the embedded wiki).
- **School-scope authorisation:** a single typed school is checked for
  existence (school table) and for the user's authority (SGM527: SCHUAL
  authority file plus the sales-team/staff chain test; no SCHUAL record =
  authorised by default). Multi-school selection (SST632) applies its own
  rules per its staged source; the "all authorised schools" scope relies on
  whatever school scope the batch program applies (SPM119JQ not staged).
- **No password or credential handling** is visible in the staged source of
  this module.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S660] --> CLP[SPM118CL]
    CLP --> MBRGET[MBRGET]
    CLP --> ADDMBR[ADDMBR]
    CLP --> RPG[SPM118]
    CLP --> ZAPMBR[ZAPMBR on cancel]
    CLP --> MENU16[MENU16]
    CLP --> MSGJOBQ[MSGJOBQ]
    CLP -.SBMJOB.-> JQ[SPM119JQ job SDO_RACI, not staged]
    RPG --> SST632[SST632]
    RPG --> SGM527[SGM527]
    RPG --> SGM525[SGM525]
    RPG --> DAT507[DAT507]
    RPG --> DAT506[DAT506]
    RPG --> DAT505[DAT505]
    RPG --> IDATE[IDATE]
    RPG --> DATCHG[DATCHG stub]
    RPG --> DATGET[DATGET stub]
    RPG --> DATE10[DATE10]
```

| Level | Program | Called by |
|---|---|---|
| 0 | Menu option S660 | -- |
| 1 | SPM118CL | Menu |
| 2 | SPM118, MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ | SPM118CL |
| 2 | SPM119JQ (job SDO_RACI) | SPM118CL (via SBMJOB, batch) |
| 3 | SST632, SGM527, SGM525, DAT507, DAT506, DAT505, IDATE, DATCHG, DATGET, DATE10 | SPM118 |
| 4 | MENU13, DATE10 (again) | MSGJOBQ |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SPM118CL controller] --> RPG[SPM118 selection screen]
    CLP --> MBRGET[MBRGET unique member name]
    CLP --> ADDMBR[ADDMBR create member]
    CLP --> ZAPMBR[ZAPMBR remove member]
    CLP --> MENU16[MENU16 option lookup]
    CLP --> MSGJOBQ[MSGJOBQ job status]
    CLP -.SBMJOB.-> JQ[SPM119JQ batch listing, not staged]
    RPG --> SST632[SST632 multi-school selector]
    RPG --> SGM527[SGM527 school authority]
    RPG --> SGM525[SGM525 date format check]
    RPG --> DAT507[DAT507 date convert]
    RPG --> DAT506[DAT506 year range]
    RPG --> DAT505[DAT505 date convert]
    RPG --> IDATE[IDATE date validate]
    RPG --> DATCHG[DATCHG date convert, stub]
    RPG --> DATGET[DATGET system date, stub]
    RPG --> DATE10[DATE10 system date with century]
    JQ --> WF[WRKDLC per-run member]
    SST632 --> WF
    RPG --> WF
    MENU16 --> OPT[OPTIONS option 8228]
    DAT506 --> OPTX[OPTIONX options 9911 and 9912]
    SGM527 --> SCHUAL[SCHUAL authority]
    MBRGET --> MBRROLL[MBRROLL roll counter]
```

## 21. Logical Architecture

- **Programming model:** OPM (non-ILE) fixed-format RPG and CL; no D-spec
  section in the RPG; named command-key indicators (KA/KB/KG) are used in the
  C-spec but their naming lines are not present in the staged listing (the
  mapping to the display file's CF01/CF02/CF07 is the evident intent).
- **Layering:** menu (not staged) -- CL controller (work member prep, job
  queue resolution, submission, confirmation, cleanup) -- interactive RPG
  (single screen, validation, selection storage) -- batch program (listing;
  not staged).
- **Batch hand-off:** shared multi-member work file (WRKDLC) with a unique
  per-run member plus five job parameters; schedule via SBMJOB SCDDATE/
  SCDTIME.
- **Configuration:** system option 8228 names the batch job queue (via
  MENU16); options 9911/9912 bound allowed years (via DAT506); MENUCTL/MENUPRF
  drive screen headings and the user number.
- **Master data:** JDA-derived MMS store table (TBLSTR) used as the school
  table; SCHUAL/TBLSTX authority files via SGM527.
- **Utility family:** date utilities (DATGET, DATCHG, DAT505, DAT506, DAT507,
  IDATE, DATE10, SGM525), work member utilities (MBRGET, ADDMBR, ZAPMBR),
  menu utilities (MENU16, MENU13, MSGJOBQ), multi-school selector (SST632),
  school authority (SGM527).

## 22. Diagram Index

| Figure | Title | Section | File (to be rendered) |
|---|---|---|---|
| Figure 1 | Process Flow | 5.2 (and embedded wiki section 5) | diagrams/fig1_process_flow.jpg |
| Figure 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| Figure 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| Figure 4 | ERD | 12.9 (and embedded ERD section 2) | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

The module is low complexity: one screen, one interactive program, and a
straight-line controller. The main volume is the run date/time validation
block (about 110 lines) and the school selection/authority block. No nested
loops, no subfile processing, no printer processing in the staged source.

### 23.2 Notable Patterns

- **No controller authority check** -- deviation from the SGM580 pattern of
  sibling modules (BR-001).
- **Job name differs from program name:** the batch job is submitted as
  SDO_RACI while it calls SPM119JQ; the name does not match this module's
  title (Studio RA To SI) and appears inherited from a copied module.
  Documented as an observed quirk, not an error.
- **Stale green-screen heading:** the DDS screen text reads "Event
  performance reporting selection screen" while the program title is "Studio
  RA Adj To SI Listings" -- consistent with a copy-and-retitle of another
  listing module (inference, flagged).
- **MSGJOBQ parameter inconsistency:** 'SPM119JQ ' (program name) is passed
  on the scheduled path, 'SDO_RACI  ' (job name) on the immediate path; the
  staged MSGJOBQ controller does not declare the parameter length and its
  display file is not staged.
- **Run time minute/second checks** use (time DIV 100) and the full time
  value tested against 59; as staged, only 00:00:SS-type times can pass
  (BR-012 defect observation).
- **Indicator 21 is never cleared** in the staged code; a school-error
  highlight can persist across later display passes.
- **MENUCTL chain:** no explicit key operand, chain error 99 not tested; the
  displayed heading text is "Unable to determine from source code."
- **MENUPRF user number:** as staged, the school lookup key field is zero in
  both branches (record found or not found); the intent of the non-zero
  branch is "Unable to determine from source code."
- **School table key mismatch:** the program chains TBLSTR with a two part
  key (user number part, school number), while the staged TBLSTR definition
  has a single key (school number); the production key or keyed view is not
  visible in the staged source (SGM527 shows the same two-part key pattern
  against keyed views BLSTRL1/BLSTRL2).
- **Work member lifecycle:** the per-run WRKDLC member is removed only on
  cancel; the member of a completed/scheduled run remains until the batch job
  or maintenance removes it (not verifiable from staged source).

### 23.3 Missing Documentation

- SPM119JQ (batch listing program) and its printer file are not staged; the
  report layouts, selection logic, and printer routing are "Unable to
  determine from source code."
- OPTIONX, TBLSTX, MKTSLP, TBLSTRL1, TBLSTRL2, MBRROLL, MSGJOBFM, and MENU13
  are not staged; their definitions are documented only as referenced by the
  staged utilities.
- The content of system option 8228 (job queue name) and options 9911/9912
  (year range) is data, not source; the values are not visible in staging.
- The named command-key indicators (KA/KB/KG) have no visible naming lines in
  the staged listing; their mapping to CF01/CF02/CF07 is the evident intent.

### 23.4 Commented-out / removed code

Column 7 audit of SPM118.RPG: **0 lines have '-' in column 7** (no dash-
marked retired code); 104 lines have '*' in column 7.

- **Descriptive comments (column 7 '*'):** program header, section banners,
  and inline notes ("Validate entered data", "Validate report month",
  "Validate report month <= system month", "Validate report(s) selected",
  "to skip validation if run at date & time are zero", "to validate run at
  date", "to validate run at date year", "to validate run at date <= current
  date", "To validate run at time").
- **Retired block 1 (work-file write subroutine, lines 272-287):** a loop
  that read the school table and wrote every school to the work file (former
  "all schools" mechanism). Column 7 '*' on its lines (markers "12012"/
  "tlh--" in columns 1-5); inactive. Current behaviour for a blank school is
  to pass the "all authorised schools" scope flag only.
- **Retired block 2 (CHKSTR subroutine, lines 319-322):** a former alternative
  branch of the school-authority check (an ELSE branch and a chain against a
  school-authority keyed view). Column 7 '*' on its lines (markers "12012"
  and "|"); inactive. The active logic is the direct SGM527 call.
- **Change markers on ACTIVE code (column 7 space -- in force, NOT commented
  out):** "tlh--" on the all-schools branch of the work-file write and its
  closing line; "12012" on the school zero-check, the school table chain
  block, and the SGM527 block; "|" on the SGM527 call block and the blank-
  school name lines; "--" on an ENDIF line in CHKSTR.
- **CLP:** only /* */ banner and note comments; no retired CL statements.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPM118FM | Display file (record SCRN1) | Available (staged, module folder) |
| MENUCTL | Menu control (screen headings) | Available (CTLSRC family, staged _SUBPROGRAMS) |
| TBLSTR | School (store) master | Available (staged _SUBPROGRAMS) |
| MENUPRF | User menu preference | Available (CTLSRC family, staged _SUBPROGRAMS) |
| WRKDLC | Shared work file (per-run member) | Available (staged _SUBPROGRAMS) |
| OPTIONS | System options (8228 job queue) | Available (staged _SUBPROGRAMS) |
| OPTIONX | Year range options (9911/9912, via DAT506) | Not found |
| SCHUAL | School user authority (via SGM527) | Available (staged SST930 folder) |
| TBLSTX | School table extension (via SGM527) | Not found |
| MKTSLP | Marketing staff (via SGM527) | Not found |
| TBLSTRL1 | Region school list (via SGM527, retired logic) | Not found |
| TBLSTRL2 | District school list (via SGM527, retired logic) | Not found |
| MBRROLL | Member name roll counter (via MBRGET) | Not found |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SPM118CL | Controller (staged entry point) | Available (staged, module folder) |
| SPM118 | Selection screen program | Available (staged, module folder) |
| MBRGET | Unique member name | Available (staged, real content) |
| ADDMBR | Add work file member | Available (staged, real content) |
| ZAPMBR | Remove work file member | Available (staged, real content) |
| MENU16 | System option lookup (8228) | Available (staged, SST930 folder) |
| MSGJOBQ | Job queue status display | Available (CTLSRC family, staged) |
| SPM119JQ | Batch listing program | Not found |
| SST632 | Multi-school selector | Available (staged, real content) |
| SGM527 | School authority check | Available (staged, real content) |
| SGM525 | Date format check | Available (staged, real content) |
| DAT507 | Date conversion | Available (CTLSRC) |
| DAT506 | Year range validation | Available (staged, real content) |
| DAT505 | Date conversion (DDMMYYYY/DDMMYY) | Available (staged, real content) |
| IDATE | Date validation | Available (staged, real content) |
| DATCHG | Date conversion (SYS/YMD) | Not found (staged stub only) |
| DATGET | System date | Not found (staged stub only) |
| DATE10 | System date with century | Available (CTLSRC) |
| MENU13 | Screen heading (called by MSGJOBQ) | Not found |

### A.3 Display Files

| Display file | Used by | Availability |
|---|---|---|
| SPM118FM | SPM118 | Available (staged, module folder) |
| SST632FM | SST632 | Available (staged _SUBPROGRAMS) |
| MSGJOBFM | MSGJOBQ | Not found |

### A.4 Printer Files

No printer file is staged for this module. The SPM119JQ printer file (if any)
is Not found.

### A.5 Summary

- Staged in this module's folder: 3 files (CLP, RPG, DSPF).
- Programs called by the module: 14 (11 Available, 3 Not found: SPM119JQ,
  DATCHG, DATGET).
- Database files referenced: 13 (7 Available, 6 Not found).
- Display files referenced: 3 (2 Available, 1 Not found).
- Printer files: 0 staged.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM118CL.CLP | 72 | 01_SOURCE_FILE\SPM118CL_Studio_RA_To_SI_Adjustment_Listing\SPM118CL.CLP |
| SPM118.RPG | 387 | 01_SOURCE_FILE\SPM118CL_Studio_RA_To_SI_Adjustment_Listing\SPM118.RPG |
| SPM118FM.DSPF | 103 | 01_SOURCE_FILE\SPM118CL_Studio_RA_To_SI_Adjustment_Listing\SPM118FM.DSPF |

Full text is in the staged source folder; no transcription is made in this
document. Companion utilities (SST632, SGM525, SGM527, DATE10, DAT505,
DAT506, IDATE, MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ) and file definitions
(TBLSTR, MENUPRF, MENUCTL, WRKDLC, OPTIONS) are staged in _SUBPROGRAMS or the
SST930 folder and were read for interface documentation only.

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 1.0 | December 2026 | Initial reverse-engineering pass from staged source (S601-S765 batch, batch 6) |
| 2.0 | December 2026 | Business View v2 standard: menu-name titles, business language, mermaid source blocks, no rendered images; column 7 audit applied (0 '-' lines, 104 '*' lines); SPM119JQ and stub utilities marked Not found |

## Appendix D: Program Call Matrix

### D.1 SPM118CL (7 called programs)

| Call target | Purpose | Where staged |
|---|---|---|
| MBRGET | Unique WRKDLC member name | _SUBPROGRAMS (real content) |
| ADDMBR | Create the WRKDLC member | _SUBPROGRAMS (real content) |
| SPM118 | Selection screen program | module folder |
| MENU16 | Option 8228 job queue name | SST930 folder |
| SPM119JQ | Batch listing job (via SBMJOB) | Not staged |
| MSGJOBQ | Job queue status display | _SUBPROGRAMS (CLP only) |
| ZAPMBR | Remove WRKDLC member (cancel path) | _SUBPROGRAMS (real content) |

### D.2 SPM118 (10 external calls)

| Call target | Purpose | Where staged |
|---|---|---|
| SST632 | Multi-school selection (Cmd 02) | _SUBPROGRAMS (real content) |
| SGM527 | School authority check (single school) | _SUBPROGRAMS (real content) |
| SGM525 | Report month calendar check | _SUBPROGRAMS (real content) |
| DAT507 | Date conversion (month build, system month) | _SUBPROGRAMS |
| DAT506 | Year range validation (month, run date) | _SUBPROGRAMS (real content) |
| DAT505 | Run date DDMMYYYY to DDMMYY + century | _SUBPROGRAMS (real content) |
| IDATE | Run date validity (format SYS) | _SUBPROGRAMS (real content) |
| DATCHG | Run date / system date YMD conversion | _SUBPROGRAMS (stub -- Not found) |
| DATGET | System date (INIT) | _SUBPROGRAMS (stub -- Not found) |
| DATE10 | Screen date with century | _SUBPROGRAMS (real content) |

### D.3 Summary Statistics

- Controller (SPM118CL): 7 distinct call targets (including the SBMJOB batch
  call).
- Screen program (SPM118): 10 distinct call targets.
- Total distinct external programs: 17 (shared utilities counted once).
- Files opened by SPM118: 5 (SPM118FM, MENUCTL, TBLSTR, MENUPRF, WRKDLC).
