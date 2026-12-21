# SPM798 -- Month-End Exam Receipt Listing

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S651 |
| Menu name | Month-End Exam Receipt Listing |
| Entry program (CLP) | SPM798CL |
| Interactive program | SPM798 |
| Display file | SPM798FM |
| Batch report program | SPM799JQ (submitted job name SPM799JQ) |
| Source staged folder | 01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing |
| Document date | 2026-12-20 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD) and section 12 |

No rendered images are produced for this module (markdown-only build).

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full standalone Business Rules Wiki embedded)
9. User Stories (full standalone User Stories embedded)
9A. Embedded ERD (Business View) (full standalone ERD embedded)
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

This module implements the "Month-End Exam Receipt Listing" menu option
(S651). A user opens a single selection screen where they choose:

- the reporting year and month (six-digit yyyymm value),
- one or both report formats (Summary By School,Exam Grade and/or Detail By
  School,Payer,Exam Grade, marked with X),
- optionally a Run at Date / Run at Time to schedule the report job (the
  Run at Date is pre-filled with today's date and the Run at Time with 0, so
  an immediate run requires clearing the date -- observation O2).

The CL wrapper (SPM798CL) first performs the program access check (SGM580,
school user type 'SCH', minimum level 1, program 'SPM798'); on a cancel code
other than 'OK' it ends silently without showing any screen. On success it
runs the interactive program (SPM798). The interactive program validates
every selection on the screen and loops until the user cancels (Cmd 01, key
KA) or accepts (Cmd 07, key KG). On accept the CL wrapper looks up the print
job queue name from system option 8228 (via MENU16) and submits the batch
listing program SPM799JQ as job SPM799JQ to that queue, passing the internal
user number, the year/month, and the two format flags -- scheduled at the
entered date and time when both are non-zero, otherwise immediately -- then
notifies the user via MSGJOBQ. The module writes no data file (no working
files, unlike sibling listing modules). The actual listing is produced by
SPM799JQ, whose source is not staged for this module.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SPM798CL.CLP | 83 | 01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing\SPM798CL.CLP |
| SPM798.RPG | 295 | 01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing\SPM798.RPG |
| SPM798FM.DSPF | 78 | 01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing\SPM798FM.DSPF |

Companion batch member SPM799JQ: Not found (no staged source anywhere in
01_SOURCE_FILE).

### 1.2 Scope

In scope: the CL wrapper, the interactive selection program, the display
file, the validation logic, and the job submission logic, all as traceable
from the staged source. Out of scope (marked "Unable to determine from
source code" where relevant): the batch listing program SPM799JQ (report
content, layout, data files, school scoping), SGM580's on-screen failure
presentation, and the staged-placeholder utilities DATGET/DATCHG internals.

## 2. Program Overview

### 2.1 SPM798CL.CLP (CL wrapper, 83 lines)

| Attribute | Value |
|---|---|
| Function | Access gate; run the selection program; resolve job queue; submit/schedule the batch job; announce submission |
| Type | CL program (OPM) |
| Authorization | SGM580 with PARM('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, &PRGNM='SPM798', &CANCOD, &STRNUM, &SPELVL); ends if &CANCOD not 'OK' |
| Files | none |
| Commands/programs | RTVUSRPRF, CALL SGM580, CALL SPM798, CHGVAR, CALL MENU16, SBMJOB (SPM799JQ), CALL MSGJOBQ |

Declared variables: &MINLVL (1 0, value 1), &INNBR (5 0), &INNBRC (char 5),
&STRNUM (3 0), &SPELVL (1 0), &ASUSR (char 10), &PRGNM (char 8, value
'SPM798'), &USRLVL (1 0), &CANCOD (char 2), &KEY1 (char 2), &YYMM (6 0),
&YYMMC (char 6), &JOBQ (char 10), &CTLQS (4 0), &CTLQDS (char 60), &CTLQST
(char 1), &CTLQNV (10 3), &CTLQED (char 1), &CTLQAL (char 10), &XRUNDT (6
0), &XRUNTM (6 0), &XSCHDT (char 6), &XSCHTM (char 6).

### 2.2 SPM798.RPG (interactive program, 295 lines)

| Attribute | Value |
|---|---|
| Function | Single selection screen: collect and validate year/month, report options, optional run-at date/time |
| Type | OPM RPG (fixed format; H-spec header dated 13/04/2004, modified 1/12/2005) |
| Display file | SPM798FM (F-spec E WORKSTN; also declares a PRINT portion not referenced by any output specification -- observation O5) |
| Other files | MENUCTL (F-spec IF E DISK UC -- externally described; open/chain/close at start, observation O1) |
| Calls | DATGET, DATCHG (x2), DATE10, DAT507 (x2), SGM525, DAT506 (x2), DAT505, IDATE |
| Output | none (no output specifications) |

H-spec header (verbatim):

    PROGRAM NAME  :  SPM798
    DATE WRITTEN  :  13/04/2004
    WRITTEN BY    :  TeeCH
    DESCRIPTION   :  Print School Examination Payment Screen
    Modified By   :  TeeCH
    Modified Date :  1/12/2005
    Description   :  Allow Printing By Option of Summary and
                     Detail report

### 2.3 SPM798FM.DSPF (display file, 78 lines)

24 x 80 (DSPSIZ 24 80 *DS3), CHGINPDFT(CS), PRINT attribute (unused --
observation O5), one record format SCRN1, control functions CF01, CF07 and
CF02. Fields: CTLCTR (40A O row 1 col 18, reverse video), SYSDAT (8Y 0 O row
1 col 70, DMY display), TIME (char 6 O row 2 col 70), YYMM (6Y 0 B row 7
col 38, Z edit, indicator 21 = reverse video + protected), OPT1 (1A B row 10
col 16, indicator 24), OPT2 (1A B row 11 col 16, indicator 25), XXRUND (8Y
0 B row 15 col 38, DMY display, indicator 22 = reverse video + underline +
protected), XRUNTM (6Y 0 B row 16 col 38, hh:mm:ss display, indicator 23),
ERROR (60A O row 20 col 11, high intensity), CTLSCR (78A O row 21 col 2).
Fixed text: 'SPM798' (row 1), title "  Examination Receipt Listing
Printing  " (row 2), "To Print Examination Listing For" (row 5), "Year /
Month.......:" + "(yyyymm)" (row 7), "Report To Print:" (row 9), "Summary By
School,Exam Grade" (row 10), "Detail By School,Payer,Exam Grade" (row 11),
"Schedule Date/Time:" (row 14), "Run at Date.........:" + "(dd/mm/yyyy)"
(row 15), "Run at Time.........:" + "(hh:mm:ss)" (row 16), "Cmd 01 =
Return" / "Cmd 07 = Accept Print" (row 22).

Parameter handoff (CL wrapper to interactive program):

| # | Name (RPG) | CLP variable | Type | Meaning |
|---|---|---|---|---|
| 1 | INNUMB | &INNBR | numeric 5 0 | Internal user number (returned by SGM580); received but never used in the staged RPG (observation O6) |
| 2 | XCMDKY | &KEY1 | char 2 | Command key result: KA = cancel, KG = accept |
| 3 | YYMM | &YYMM | numeric 6 0 | Reporting year/month (yyyymm) as entered |
| 4 | XRUNDT | &XRUNDT | numeric 6 0 | Run at Date in 6-digit system form (pre-filled with today at start; replaced by the validated date when one is entered -- observation O3) |
| 5 | XRUNTM | &XRUNTM | numeric 6 0 | Run at Time (HHMMSS; 0 = not scheduled) |
| 6 | OPT1 | &OPT1 | char 1 | Summary By School,Exam Grade flag (X or blank) |
| 7 | OPT2 | &OPT2 | char 1 | Detail By School,Payer,Exam Grade flag (X or blank) |

Batch handoff (CL wrapper to SPM799JQ, as job SPM799JQ): internal number
(character 5), year/month (character 6), summary flag (char 1), detail flag
(char 1). The run-at date/time are NOT passed to the job; scheduling is done
exclusively via SBMJOB SCDDATE/SCDTIME (observation O9).

## 3. Functional Specification

### 3.1 Purpose

Let an authorized user request a printed listing of school examination fee
receipts for a chosen year and month, in summary format (by school and exam
grade), in detail format (by school, payer and exam grade), or both, running
immediately or at a scheduled future date and time. See section 8 (Business
Rules wiki, section 1) for the full purpose statement.

### 3.2 Selection screen

One screen (SPM798FM, 24 x 80, green-screen title 'Examination Receipt
Listing Printing'): program reference 'SPM798' top left, current system date
and time top right, the Year/Month field, the two report option fields under
"Report To Print:", the Schedule Date/Time block (Run at Date pre-filled
with today, Run at Time 0), the error line (row 20), the control lines (row
1, row 21), and the command help line "Cmd 01 = Return / Cmd 07 = Accept
Print".

### 3.3 User commands

| Cmd | Key | On-screen prompt | Action |
|---|---|---|---|
| Cmd 01 | KA | 'Cmd 01 = Return' | Cancel: command key KA returned; controller ends; no job submitted |
| Cmd 02 | (CF02 defined) | (no on-screen prompt; no handler in the staged RPG) | Effect Unable to determine from source code (observation O4) |
| Cmd 07 | KG | 'Cmd 07 = Accept Print' | Run full validation; on success command key KG returned; controller submits the report job |

The display file defines control functions CF01, CF07 and CF02 only. The
RPG reacts to the two key indicators KA (Return) and KG (Accept Print) that
the command-function definitions drive (CHGINPDFT CS).

### 3.4 What the module does with the selections

On accept (Cmd 07) with all validations passing:

- The interactive program returns command key KG together with the validated
  year/month (as entered), the 6-digit run-at date, the run-at time, and the
  two format flags.
- The controller looks up system option 8228 (MENU16) for the job queue
  name.
- The controller converts the user number and year/month to character and
  submits SPM799JQ as job SPM799JQ to that queue, passing &INNBRC, &YYMMC,
  &OPT1, &OPT2; when both &XRUNDT and &XRUNTM are non-zero the SBMJOB
  carries SCDDATE/SCDTIME (scheduled start), otherwise it is immediate.
- The controller displays the job-queued confirmation (MSGJOBQ 'SPM799JQ').

No file is written or updated by any staged part of this module.

### 3.5 Cancel behaviour

On Cmd 01 the interactive program returns command key KA; the controller
ends the program immediately. There is nothing to clean up: the module
creates no working-file members, sets no file overrides, and writes no other
data.

## 4. Logical Application Structure

### 4.1 CL wrapper SPM798CL (step sequence)

1. RTVUSRPRF: read the current user id (&ASUSR).
2. CALL SGM580 PARM('SCH', &ASUSR, &MINLVL, &INNBR, &USRLVL, &PRGNM,
   &CANCOD, &STRNUM, &SPELVL) with &MINLVL = 1 and &PRGNM = 'SPM798' (the
   program name matches this module's interactive program; no variation).
3. If &CANCOD is not 'OK': GOTO END (silent end; no screen, no job).
4. CALL SPM798 PARM(&INNBR &KEY1 &YYMM &XRUNDT &XRUNTM &OPT1 &OPT2).
5. If &KEY1 = 'KA' (cancel): GOTO END (no job, no cleanup needed).
6. Else (accept): CHGVAR &CTLQS = 8228; CALL MENU16 PARM(&CTLQS &CTLQDS
   &CTLQST &CTLQNV &CTLQED &CTLQAL); job queue = &CTLQAL (&JOBQ).
7. Convert &INNBR to &INNBRC (char 5), &YYMM to &YYMMC (char 6), &XRUNDT to
   &XSCHDT (char 6), &XRUNTM to &XSCHTM (char 6).
8. If &XRUNDT and &XRUNTM are both non-zero: SBMJOB CMD(CALL PGM(SPM799JQ)
   PARM(&INNBRC &YYMMC &OPT1 &OPT2)) JOB(SPM799JQ) JOBQ(&JOBQ)
   SCDDATE(&XSCHDT) SCDTIME(&XSCHTM); otherwise the same SBMJOB without
   schedule attributes (immediate).
9. CALL MSGJOBQ PARM('SPM799JQ'); END.

### 4.2 Interactive program SPM798 (structure)

- Startup: OPEN MENUCTL; CHAIN MENUCTL under the indicator condition 1 with
  failure indicator 99 (not tested); CLOSE MENUCTL (observation O1). Fetch
  the system date (DATGET -> QDATE), convert it to century + YMD (DATCHG ->
  XCENT/XDATE), fetch the century-inclusive screen date (DATE10 -> SYSDAT).
  Initialize: screen Run at Date field XXRUND = SYSDAT (today, observation
  O2), Run at Time XRUNTM = 0, 6-digit run-at date parameter XRUNDT = QDATE
  (today, observation O3). Fetch the system time (TIME -> screen TIME field).
  Convert the screen date to day-month-year form (DAT507 -> CURDTE) and
  derive the current YYYYMM (CURYM, unused thereafter).
- Screen loop (tag START; EXFMT on SCRN1): clear the field-highlight
  indicator group 21-25 and blank the error line; then:
  - Cmd 01 (KA): set command key KA, GOTO END.
  - Validate Year/Month: zero -> message 01 + lock 21; otherwise build the
    first-of-month date (year/month + day 01) and check it: calendar
    validity via SGM525 (failure -> message 06 + lock 21), year range via
    DAT506 (failure -> utility message + lock 21).
  - Validate options: OPT1 not blank and not 'X' -> message 08 + lock 24;
    OPT2 not blank and not 'X' -> message 08 + lock 25; both blank ->
    message 07 + locks 24/25.
  - Schedule validation (skipped when XXRUND and XRUNTM are both zero):
    XXRUND zero -> message 02 + lock 22; otherwise convert the screen date
    to 6-digit form (DAT505 -> XRUNDT/XRUNCN), calendar validity via IDATE
    (failure -> message 02 + lock 22), year range via DAT506 (failure ->
    utility message + lock 22), convert to century + YMD (DATCHG ->
    SCHCEN/SCHDAT), not-before-today compare (failure -> message 03 + lock
    22); XRUNTM zero -> message 04 + lock 23; range 0 to 235959, minutes
    (value divided by 100) and seconds (remainder) each 59 or less, and
    same-day time after the system time -- all failures -> message 05 +
    lock 23 (observation O7).
  - Tag SKIP: if the Cmd 07 key (KG) is not set, GOTO START (re-display).
  - Cmd 07 (KG): set command key KG; tag END: set the return indicator and
    RETURN.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. User selects "Month-End Exam Receipt Listing" from the menu; SPM798CL
   starts.
2. SPM798CL checks access via SGM580 ('SCH', level 1, 'SPM798'). A cancel
   code other than 'OK' ends the run silently.
3. SPM798 displays the selection screen (Year/Month, report options, Run at
   Date pre-filled with today, Run at Time 0).
4. The user enters the Year/Month, marks the option(s), and either clears
   the pre-filled Run at Date (immediate run) or gives a valid Run at Date
   and Run at Time (scheduled run).
5. The user presses Cmd 07 (Accept Print).
6. SPM798 validates everything; on any failure it shows the message, locks
   the affected field(s) and re-displays the screen.
7. On a fully passing accept SPM798 returns command key KG with the
   validated values.
8. SPM798CL retrieves the job queue from option 8228 (MENU16), converts the
   parameters, submits SPM799JQ as job SPM799JQ (immediately, or scheduled
   when both schedule values are non-zero), and sends the MSGJOBQ
   notification.
9. The batch job SPM799JQ later produces the spooled listing(s) (content and
   layout not in staged source).

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

| # | Condition (as written in source) | Outcome |
|---|---|---|
| D1 | SGM580 cancel code not 'OK' (CLP) | Silent end; no screen, no job |
| D2 | Cmd 01 (KA) | Command key KA; controller ends; no job |
| D3 | YYMM = 0 | Message 01, lock 21, re-display |
| D4 | SGM525 flags the derived first-of-month date | Message 06, lock 21, re-display |
| D5 | DAT506 flags the derived first-of-month date | Utility message, lock 21, re-display |
| D6 | OPT1 not blank and not 'X' | Message 08, lock 24, re-display |
| D7 | OPT2 not blank and not 'X' | Message 08, lock 25, re-display |
| D8 | OPT1 and OPT2 both blank | Message 07, locks 24/25, re-display |
| D9 | XXRUND = 0 AND XRUNTM = 0 | Skip all schedule checks (immediate run path) |
| D10 | XXRUND = 0 (time entered) | Message 02, lock 22, re-display |
| D11 | IDATE flags the converted run-at date | Message 02, lock 22, re-display |
| D12 | DAT506 flags the run-at date | Utility message, lock 22, re-display |
| D13 | Run-at century less than system century, or equal century with run-at date before system date | Message 03, lock 22, re-display |
| D14 | XRUNTM = 0 | Message 04, lock 23, re-display |
| D15 | XRUNTM < 0 or > 235959 | Message 05, lock 23, re-display |
| D16 | Minutes (value / 100) > 59 or seconds (remainder) > 59 | Message 05, lock 23, re-display |
| D17 | Run-at date = today and run-at time less than system time | Message 05, lock 23, re-display |
| D18 | Cmd 07 (KG) not set after validation | Re-display |
| D19 | Cmd 07 (KG) set after full validation | Command key KG; controller submits job |
| D20 | CLP: &XRUNDT and &XRUNTM both non-zero | SBMJOB scheduled (SCDDATE/SCDTIME); otherwise immediate SBMJOB |

## 7. State Transitions

| State | Event | Next state |
|---|---|---|
| CLP_AUTH | SGM580 cancel code 'OK' | SCREEN |
| CLP_AUTH | SGM580 cancel code not 'OK' | END |
| SCREEN (AWAITING INPUT) | Cmd 01 (KA) | END (cancel, no job) |
| SCREEN (AWAITING INPUT) | any other input, Cmd 07 not pressed | SCREEN (re-display) |
| SCREEN (AWAITING INPUT) | Cmd 07, validation failed | SCREEN (message + field lock, re-display) |
| SCREEN (AWAITING INPUT) | Cmd 07, validation passed | JOB_SUBMIT (command key KG) |
| JOB_SUBMIT | SBMJOB done (immediate or scheduled) | NOTIFY |
| NOTIFY | MSGJOBQ done | END |

## 8. Business Rules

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

## 9. User Stories

# Month-End Exam Receipt Listing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Month-End
Exam Receipt Listing module (SPM798CL/SPM798) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Month-End Exam Receipt Listing (S651) |
| Primary Program | SPM798 |
| Controller | SPM798CL |
| Batch report generator | SPM799JQ (submitted as job SPM799JQ) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Examinations / Receipts |
| Primary Users | School / finance administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM798CL.CLP, SPM798.RPG, SPM798FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check) |
| Epic 2: Choosing the Criteria | US-002, US-003 | Year/month selection, report format options |
| Epic 3: Scheduling | US-004 | Optional run at date/time for the report job |
| Epic 4: Accepting or Cancelling | US-005 | Accept after full validation, or cancel |
| Epic 5: Job Submission | US-006 | Controller submission of the batch listing job and announcement |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Month-End Exam Receipt Listing" (S No 651; option number not confirmed from
source). Entry is protected by the standard school-user access check (user
group 'SCH', minimum access level 1, program name 'SPM798').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM798CL |

---

## Epic 1: Access

---

### US-001 | Open the Month-End Exam Receipt Listing Selection Screen

**As a** school or finance administration user,
**I want to** open the "Examination Receipt Listing Printing" screen,
**so that** I can arrange a month-end examination receipt listing run.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SPM798'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SPM798', the title "Examination Receipt Listing Printing", the current
  date and time, a blank Year/Month field with the format hint "(yyyymm)",
  the two unmarked report options "Summary By School,Exam Grade" and "Detail
  By School,Payer,Exam Grade", the Run at Date pre-filled with today's date,
  and the Run at Time at 0.
- Given I am on the screen, then nothing is printed until I press Cmd 07
  (Accept Print) with a fully valid selection.

**Business Rules Covered:** BR-001 (entry access check), BR-008 (schedule
date pre-filled with today) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Month-End Exam Receipt Listing -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen title: 'Examination Receipt
Listing Printing')

Header row 1 shows the program reference 'SPM798' at column 2, a control line
at column 18, "Date.:" at column 63 and the current system date at column 70.
Row 2 shows the title "  Examination Receipt Listing Printing  " at column
18, "Time.:" at column 63 and the current system time at column 70. Command
labels: 'Cmd 01 = Return' at row 22 column 2 and 'Cmd 07 = Accept Print' at
row 22 column 59 (red). The red error line is at row 20.

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Year and Month for the Listing

**As a** school or finance administration user,
**I want to** choose the year and month that the listing reports on,
**so that** the month-end examination receipt listing covers exactly the
period I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave Year/Month blank and press Cmd 07 (Accept Print), then
  "Printing Year / Month must not be blank !" is shown and the field is
  locked until a value is entered.
- Given I enter a value that cannot form a real calendar month (for example a
  month number above 12), then "Year/Month must be in YYYYMM format." is
  shown and the field is locked.
- Given the year is outside the allowed range, then the message supplied by
  the shared year-range program is shown and the field is locked.
- Given I enter a valid year/month, then it is accepted and, on Accept, is
  passed to the listing job as the reporting period.

**Business Rules Covered:** BR-002, BR-003, BR-004 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Month-End Exam Receipt Listing -- selection screen (green-screen
title: 'Examination Receipt Listing Printing'). "To Print Examination Listing
For" at row 5; "Year / Month.......:" label at row 7, column 16 with the
Year/Month field at row 7, column 38 (6-digit number, zero decimals,
zero-suppress display, blank-allowed) and the format hint "(yyyymm)" at
column 47.

---

### US-003 | Choose Which Report Formats to Print

**As a** school or finance administration user,
**I want to** choose the summary listing, the detail listing, or both,
**so that** the run produces exactly the reports I need for the month-end
close.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark neither option with 'X' and press Cmd 07, then "Please select
  at least one option !" is shown and both option fields are locked.
- Given I mark an option with anything other than 'X', then "Please select by
  'X' only !" is shown and that option field is locked.
- Given I mark the Summary option only, then only the summary listing
  (grouped by school and exam grade) is requested.
- Given I mark the Detail option only, then only the detail listing (by
  school, payer and exam grade) is requested.
- Given I mark both options, then both listings are requested (the source
  imposes no restriction on combining them).

**Business Rules Covered:** BR-005, BR-006, BR-007 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Month-End Exam Receipt Listing -- selection screen (green-screen
title: 'Examination Receipt Listing Printing'). "Report To Print:" at row 9,
column 16; the summary option box at row 10, column 16 with the label
"Summary By School,Exam Grade" at column 19; the detail option box at row 11,
column 16 with the label "Detail By School,Payer,Exam Grade" at column 19.

---

## Epic 3: Scheduling

---

### US-004 | Optionally Schedule the Report Run for a Later Date and Time

**As a** school or finance administration user,
**I want to** either run the listing now or schedule it for a later date and
time,
**so that** the report is produced at a time that suits the month-end
process.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I clear the pre-filled Run at Date and leave the Run at Time at 0,
  then no schedule validation runs and, on Accept, the job is submitted
  immediately.
- Given I press Cmd 07 with the pre-filled today's date and the time still at
  0, then "Run at Time can only be 0 if the Run at Date is blank." is shown
  and the time field is locked (a time is required whenever a date is
  present).
- Given I enter a Run at Time but leave the Run at Date blank, then
  "Invalid Run at Date entered." is shown and the date field is locked.
- Given I enter a Run at Date that is not a real calendar date, then
  "Invalid Run at Date entered." is shown and the date field is locked; given
  the date is outside the allowed year range, then the message supplied by
  the shared year-range program is shown and the date field is locked.
- Given I enter a Run at Date earlier than today, then "Run at Date cannot be
  before Current Date." is shown and the date field is locked; today and
  later dates are accepted.
- Given I enter a Run at Time after 23:59:59, or a minute or second component
  greater than 59, then "Invalid Run at Time entered." is shown and the time
  field is locked.
- Given the Run at Date is today and the Run at Time is not after the current
  system time, then "Invalid Run at Time entered." is shown and the time
  field is locked.

**Business Rules Covered:** BR-009 to BR-014 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Month-End Exam Receipt Listing -- selection screen (green-screen
title: 'Examination Receipt Listing Printing'). "Schedule Date/Time:" at row
14, column 16; "Run at Date.........:" label at row 15, column 16 with the
date field at row 15, column 38 (day/month/year display) and the format hint
"(dd/mm/yyyy)" at column 49; "Run at Time.........:" label at row 16, column
16 with the time field at row 16, column 38 (hh:mm:ss display) and the format
hint "(hh:mm:ss)" at column 49.

---

## Epic 4: Accepting or Cancelling

---

### US-005 | Accept the Selection or Cancel the Run

**As a** school or finance administration user,
**I want to** accept my selection to start the listing run, or return to
discard it,
**so that** I control whether and when the report job is submitted.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept Print), then
  the screen closes and the selections (year/month, the two format flags, and
  the schedule date/time) are handed to the controller for job submission.
- Given I press Cmd 07 while any validation is failing, then the screen
  re-displays the relevant error with the affected field(s) locked; Accept is
  processed only after a pass in which every check succeeds.
- Given I press Cmd 01 (Return) at any time, then the module closes, no job
  is submitted, and no temporary data is left behind (this module uses no
  working files).
- Given I press Cmd 02, then the display file defines this command but the
  staged program contains no handling for it; its effect is Unable to
  determine from source code (see Known Gaps).

**Business Rules Covered:** BR-015, BR-017 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Month-End Exam Receipt Listing -- selection screen (green-screen
title: 'Examination Receipt Listing Printing'). Command labels at row 22:
'Cmd 01 = Return' at column 2, 'Cmd 07 = Accept Print' at column 59 (red).
The error line (red, high intensity) is at row 20; affected fields are shown
reverse video and locked until the error is cleared.

---

## Epic 5: Job Submission

---

### US-006 | Have the Report Job Submitted and Announced Automatically

**As a** school or finance administration user,
**I want to** the accepted selection to be turned into a batch job
automatically,
**so that** I do not need any further steps and I am informed that the job
has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program
SPM799JQ is not staged; report contents and layout cannot be documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured print job queue name from system option 8228 (via the shared
  option-lookup program) and submits the batch listing program SPM799JQ as
  batch job SPM799JQ on that queue, passing my internal user number, the
  year/month, and the two format flags.
- Given I gave a Run at Date and Run at Time, then the job is scheduled to
  start at that date and time; given I did not (date cleared), then the job
  is released to the job queue for immediate processing.
- Given the job is submitted, then a confirmation message about the submitted
  job is displayed (shared job-queue message program, message source
  'SPM799JQ').
- Given the job runs, then it produces the summary and/or detail exam receipt
  listing(s) for the requested year/month; the report contents and layout:
  Unable to determine from source code (SPM799JQ not staged).
- Given the listing covers financial (exam fee receipt) data for all schools,
  then whether the listing is restricted to the schools I am authorized for
  is: Unable to determine from source code (no in-program school filter in
  the staged source; the batch program is not staged).

**Business Rules Covered:** BR-015, BR-016, BR-018 (Business Rules Wiki,
section 4)

#### User Interface

None -- the submission happens after the screen closes; the user returns to
the menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Report program not staged | SPM799JQ is not in staging; report contents, layout, and whether the listing is restricted to the user's authorized schools cannot be documented. | US-006 |
| No in-program school authorization | The internal user number is passed to the screen program but never used there; unlike some sibling listing modules, this module's staged source has no per-school authority filter. | US-006 |
| Staged date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable. | US-001, US-004 |
| Cmd 02 defined but unhandled | The display file defines command function 02, but the staged program has no handler for it; its effect is Unknown. | US-005 |
| Menu control record chained but unused | The program reads a menu control record at start (its two same-named control lines fill the screen control lines); any other contribution is Unknown. | US-001 |
| Display file declares a print portion | The display file declaration includes a print portion, but no output specification in the staged selection program references it; the actual listing is produced by the batch program. | US-001 |
| Pre-filled schedule date | The screen starts with today's date in Run at Date and 0 in Run at Time; accepting without editing is rejected (a time is required when a date is present). As-coded behaviour, reported as-is. | US-004, US-005 |
| Option 8228 undocumented | The job queue for the listing job comes from system option 8228; the option's description is not staged. | US-006 |

---

## Considerations for Modernisation

1. **Recover or rebuild SPM799JQ** (the batch report generator) so the
   end-to-end report behaviour, including school scoping, is known.
2. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native IBM i date/time handling.
3. **Decide the fate of Cmd 02** (wire it to the intended function or remove
   the command-function definition).
4. **Remove or explain the unused display-file print portion** and the menu
   control record read if it is not needed.
5. **Clarify the authorization model** for the listing scope: the internal
   user number is available at entry but unused in the screen program; decide
   whether the report should be restricted to the user's authorized schools.
6. **Reconsider the pre-filled schedule date** so that the "run now" default
   is not rejected by the time-required rule.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing\SPM798FM.DSPF*

## 9A. Embedded ERD (Business View)

# Month-End Exam Receipt Listing

## Entity Relationship Diagram (Business View)

> **Module:** Month-End Exam Receipt Listing (SPM798CL / SPM798)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MENUCTL, OPTIONS (read via MENU16); SPM798FM (display file, not an entity)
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
| USER | (resolved by SGM580; no file in this module) | User ID | Signed-in user; entry access gate; internal user number passed to the batch job |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record read once at start; the two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS | Option number | Option 8228 names the print job queue for the listing job |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted selection: user number, year/month, summary flag, detail flag, schedule, job queue |
| EXAM_RECEIPT | Unable to determine from source code | Unable to determine from source code | The examination fee receipt records that the batch job SPM799JQ lists for the requested year/month |

Note: this module writes no data file. The only "record" it creates is the
parameter set (REPORT_JOB_REQUEST) handed to the batch job, plus the job
schedule attributes.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| MENU_CONTROL : "menu control record chained at entry"
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accept"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    REPORT_JOB_REQUEST ||--o{ EXAM_RECEIPT : "year and month selection scopes the receipt records read"

    USER {
        string USER_ID PK
        numeric INTERNAL_USER_NO
        numeric USER_LEVEL
        numeric SCHOOL_NO
    }

    MENU_CONTROL {
        string CONTROL_LINE_1
        string CONTROL_LINE_2
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK
        string OPTION_VALUE
    }

    REPORT_JOB_REQUEST {
        string USER_NO
        string YEAR_MONTH
        string SUMMARY_FLAG
        string DETAIL_FLAG
        string SCHEDULE_DATE
        string SCHEDULE_TIME
        string JOB_QUEUE
    }

    EXAM_RECEIPT {
        string RECORD_LAYOUT
    }
```

The single attribute of EXAM_RECEIPT is a placeholder: the physical file and
its layout are not staged, so no field names are claimed (see section 6).

## 3. Entity Definitions

### 3.1 USER (resolved by SGM580; no physical file in this module)

The signed-in AS/400 user. Resolved at entry by the access check SGM580
(user group 'SCH', minimum access level 1, program name 'SPM798').

| Field | Type | Business meaning |
|---|---|---|
| USER_ID | char 10 | Signed-in AS/400 user ID (read by the controller) |
| INTERNAL_USER_NO | numeric 5 0 | Internal user number returned by the access check; passed to the batch job |
| USER_LEVEL | numeric 1 0 | User access level returned by the access check |
| SCHOOL_NO | numeric 3 0 | School number returned by the access check (not used further by the staged module source) |

### 3.2 MENU_CONTROL (MENUCTL)

Menu control file. Read once at program start (open, conditional chain,
close); no MENUCTL field is referenced by name anywhere in the staged
program, except that the file's two same-named control lines (CTLCTR, CTLSCR)
are merged with the same-named display-file fields and fill the two screen
control lines. Available (CTLSRC); file definition staged (MENUCTL.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE_1 (CTLCTR) | char 40 | First screen control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | char 78 | Second screen control line (row 21) |
| (other fields, e.g. CTLNAM, CTLSHT, CTLUS1-5) | as staged | Present in the staged file definition but not referenced by this module |

### 3.3 SYSTEM_OPTION (OPTIONS)

System options table, read via the shared option-lookup program MENU16
(staged in the SST930 module folder). File definition staged (OPTIONS.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| OPTION_NO | numeric | Option number; 8228 = print job queue name for the listing job (per the controller comment) |
| OPTION_VALUE | char 10 | The option-table value stored into the job-queue variable (in the staged MENU16 source the field stored is the one labelled alarm-queue-name) |

The business meaning of option 8228 is maintained outside this module's
source.

### 3.4 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to the batch job SPM799JQ.
No record is written to any file; the values travel as job parameters plus
the job schedule attributes.

| Field | Type | Business meaning |
|---|---|---|
| USER_NO | char 5 | Internal user number (numeric-to-character conversion in the controller) |
| YEAR_MONTH | char 6 | The reporting year and month as entered (yyyymm) |
| SUMMARY_FLAG | char 1 | Summary By School,Exam Grade listing requested (X or blank) |
| DETAIL_FLAG | char 1 | Detail By School,Payer,Exam Grade listing requested (X or blank) |
| SCHEDULE_DATE | char 6 | Job start date (only when a schedule is given) |
| SCHEDULE_TIME | char 6 | Job start time (only when a schedule is given) |
| JOB_QUEUE | char 10 | Target print job queue name (from option 8228) |

### 3.5 EXAM_RECEIPT (physical file Unable to determine from source code)

The examination fee receipt records that the batch job SPM799JQ reads and
lists for the requested year and month. The physical file is referenced only
indirectly (by a program whose source is not staged), so its name and layout
are Unable to determine from source code. The single diagram attribute
RECORD_LAYOUT is a placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- MENU_CONTROL | One-to-one (at entry) | The menu control record is read once when the screen program starts; its two same-named control lines populate the screen control lines |
| USER -- REPORT_JOB_REQUEST | One-to-many | Each Accept by the user creates one report job request carrying that user's internal number and selections |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| REPORT_JOB_REQUEST -- EXAM_RECEIPT | One-to-many | The requested year/month scopes the set of exam receipt records the batch job reads and lists (the receipt file itself is not staged) |

## 5. Key Design Notes

1. **Pure request-and-submit module.** This module writes no data file at
   all: no master update, no working file, no scratch member. The only
   "record" is the parameter set handed to the batch job, plus the job
   schedule attributes. (This is simpler than sibling listing modules such as
   S649, which create per-user working-file members for school/code
   selections.)
2. **The batch job owns the data access.** All reading of exam receipt data
   happens in SPM799JQ, which is not staged; the EXAM_RECEIPT entity is shown
   as a logical consumer with an undetermined layout.
3. **Job queue target is external configuration.** The value of system option
   8228 (read via MENU16) determines the batch job queue; it is maintained
   outside this module's source.
4. **Single access gate.** Authorization happens once at entry (SGM580, user
   group 'SCH', minimum level 1, program 'SPM798'); the screen program
   receives the internal user number but does not use it, so no per-record or
   per-school authorization is visible in the staged source.
5. **No foreign-key enforcement anywhere.** The menu control read, the option
   lookup, and the job submission are all unenforced lookups; all validation
   in the module is user-input validation on the screen.

## 6. Known Gaps and Migration Notes

- **SPM799JQ is not staged.** The physical exam receipt file, its layout, and
  the school scoping of the listing cannot be documented; the EXAM_RECEIPT
  entity is therefore a placeholder (Unable to determine from source code).
- **DATGET and DATCHG are staged as 3-line placeholders** (treated as Not
  found for this build); the system-date fetch/conversion behaviour they
  provide is inferred, not verifiable from staged source.
- **Staged file definitions:** MENUCTL.pf and OPTIONS.pf are staged in
  _SUBPROGRAMS; SPM798FM.DSPF is staged with this module. No other file
  definitions are involved in the staged source.
- **Menu control key:** the file is externally described and chained without
  any visible key field; the key used for the chain is Unable to determine
  from source code.
- **Migration notes:** on a modern platform this module becomes a thin
  request form plus a scheduled batch submission; the shared date utilities
  (DATGET, DATCHG, DATE10, DAT505, DAT506, DAT507, SGM525, IDATE) map
  directly to native date/time handling, and the option-8228 job-queue
  lookup maps to a configuration setting.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing); Business View v2 standard |
## 10. Validation Rules

All validations run in the interactive program on every screen pass; a
failure loads the message into the error line (row 20), sets the affected
field highlight/lock indicator, and re-displays the screen. The field
indicators (21 Year/Month, 22 Run at Date, 23 Run at Time, 24 summary
option, 25 detail option) are cleared before each display pass (indicator
group 21-25 zeroed after every EXFMT).

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) |
|---|---|---|---|---|
| V1 | Year/Month blank (zero) | Zero test | "Printing Year / Month must not be blank !" (ERR 01) | Year/Month (21) |
| V2 | Year/month forms a real calendar month | First-of-month date built and checked by SGM525 | "Year/Month must be in YYYYMM format." (ERR 06) | Year/Month (21) |
| V3 | Year/month within allowed year range | DAT506 on the derived first-of-month date | Utility-provided message | Year/Month (21) |
| V4 | Summary option not blank and not X | Character test | "Please select by 'X' only !" (ERR 08) | Summary option (24) |
| V5 | Detail option not blank and not X | Character test | "Please select by 'X' only !" (ERR 08) | Detail option (25) |
| V6 | At least one option selected | Both options blank test | "Please select at least one option !" (ERR 07) | Both options (24, 25) |
| V7 | Run at Date blank while Run at Time entered | Zero test (schedule path) | "Invalid Run at Date entered." (ERR 02) | Run at Date (22) |
| V8 | Run at Date calendar validity | DAT505 conversion then IDATE (system format) | "Invalid Run at Date entered." (ERR 02) | Run at Date (22) |
| V9 | Run at Date year range | DAT506 | Utility-provided message | Run at Date (22) |
| V10 | Run at Date not before today | Century then date compare with system date (DATCHG-converted) | "Run at Date cannot be before Current Date." (ERR 03) | Run at Date (22) |
| V11 | Run at Time zero with Run at Date present | Zero test | "Run at Time can only be 0 if the Run at Date is blank." (ERR 04) | Run at Time (23) |
| V12 | Run at Time range | 000000 to 235959 test | "Invalid Run at Time entered." (ERR 05) | Run at Time (23) |
| V13 | Run at Time minutes component | Whole time value divided by 100, must be 59 or less (observation O7) | "Invalid Run at Time entered." (ERR 05) | Run at Time (23) |
| V14 | Run at Time seconds component | Remainder after division by 100, must be 59 or less (observation O7) | "Invalid Run at Time entered." (ERR 05) | Run at Time (23) |
| V15 | Same-day Run at Time not in the past | Date equals today and time less than system time | "Invalid Run at Time entered." (ERR 05) | Run at Time (23) |

The schedule checks (V7 to V15) are skipped entirely when both the Run at
Date and the Run at Time are zero (immediate run path). All eight
message-table entries are used by active code; there are no unused messages
in this program.

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | Job user id (RTVUSRPRF, system); internal user number returned by SGM580 (5 0) |
| Menu control record | MENUCTL record read at start; same-named CTLCTR/CTLSCR fields fill the screen control lines (observation O1) |
| System option 8228 | OPTIONS row read via MENU16; value stored into the 10-char job-queue variable (observation O10) |
| Reporting period | Year/Month (numeric 6 0, yyyymm as entered on screen) |
| Report format request | Summary flag (OPT1, X or blank) / Detail flag (OPT2, X or blank) |
| Schedule request | Run at date (screen field XXRUND, 8Y 0, pre-filled with today) + run at time (XRUNTM, HHMMSS); the 6-digit schedule date parameter (XRUNDT) pre-filled with today's system date (observation O3) |
| Run outcome | Command key KA = cancel, KG = accept |
| Report job | Job SPM799JQ running SPM799JQ on the option-8228 job queue, with user number, year/month and the two format flags as parameters |

## 12. Database Analysis

This module touches only two files in its staged source; no file is written
or updated.

### 12.1 SPM798FM (display file)

Workstation display file (F-spec E WORKSTN), one record format SCRN1. Also
declares a PRINT attribute that no output specification in the staged
selection program references (observation O5).

### 12.2 MENUCTL (menu control file)

Input file, externally described (UC). OPEN, CHAIN (indicator condition 1,
failure indicator 99 not tested), CLOSE at program start (observation O1).
The file's same-named CTLCTR (40A) and CTLSCR (78A) fields are what fill the
two screen control lines. Available (CTLSRC); file definition staged
(MENUCTL.pf in _SUBPROGRAMS).

### 12.3 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full entity relationship diagram and entity definitions are in section
9A (Embedded ERD), which is the complete standalone ERD embedded verbatim.

## 13. Data Flow

```
Menu
  |
  v
SPM798CL
  |  RTVUSRPRF -> &ASUSR (user id)
  |  SGM580 ('SCH', &ASUSR, 1, 'SPM798', ...) -> &INNBR, &USRLVL, &CANCOD
  |  &CANCOD <> 'OK' -> end (no screen, no job)
  |
  |  CALL SPM798 (&INNBR, &KEY1, &YYMM, &XRUNDT, &XRUNTM, &OPT1, &OPT2)
  v
SPM798 (screen loop)
  |  reads:  SPM798FM (display), MENUCTL (chain at start - O1)
  |  writes: (none)
  |  calls:  DATGET, DATCHG, DATE10, DAT507 (startup)
  |          SGM525, DAT506 (year/month checks)
  |          DAT505, IDATE, DAT506, DATCHG (schedule date/time checks)
  |  returns: &KEY1 = KA (cancel) / KG (accept), &YYMM, &XRUNDT,
  |           &XRUNTM, &OPT1, &OPT2
  |
  v
SPM798CL (continued)
  |  &KEY1 = 'KA' -> end (no job, no cleanup)
  |  MENU16 option 8228 -> job queue name (&JOBQ)
  |  character conversion of &INNBR, &YYMM, &XRUNDT, &XRUNTM
  |  SBMJOB CMD(CALL PGM(SPM799JQ)
  |           PARM(&INNBRC &YYMMC &OPT1 &OPT2))
  |         JOB(SPM799JQ) JOBQ(&JOBQ)
  |         [SCDDATE/SCDTIME when both schedule values non-zero]
  |  MSGJOBQ ('SPM799JQ')
  |  end
  v
SPM799JQ (batch, not staged) -> spooled listing(s)
```

## 14. User Interface Analysis

Screen SPM798FM (24 x 80, DSPSIZ 24 80 *DS3, CHGINPDFT CS, PRINT attribute
unused; control functions CF01/CF07/CF02 defined; key labels as shown on the
help line). Green-screen title: 'Examination Receipt Listing Printing'.

Layout:

| Row | Content |
|---|---|
| 1 | 'SPM798' label (col 2), control-centre display field (CTLCTR, 40A, reverse video, col 18), "Date.:" (col 63) and the current system date with century (SYSDAT, col 70, dd/mm/yyyy display) |
| 2 | Title "  Examination Receipt Listing Printing  " (reverse video, col 18), "Time.:" (col 63) and the current system time (TIME, col 70) |
| 5 | "To Print Examination Listing For" (underlined) |
| 7 | "Year / Month.......:" (col 16)  Year/Month (6-digit numeric, Z edit, col 38)  "(yyyymm)" (col 47) |
| 9 | "Report To Print:" (underlined) |
| 10 | Summary option box (1 char, col 16) + "Summary By School,Exam Grade" (col 19) |
| 11 | Detail option box (1 char, col 16) + "Detail By School,Payer,Exam Grade" (col 19) |
| 14 | "Schedule Date/Time:" (underlined) |
| 15 | "Run at Date.........:" (col 16)  Run at Date (8-digit numeric, dd/mm/yyyy display, col 38)  "(dd/mm/yyyy)" (col 49) |
| 16 | "Run at Time.........:" (col 16)  Run at Time (6-digit numeric, hh:mm:ss display, col 38)  "(hh:mm:ss)" (col 49) |
| 20 | Error message line (ERROR, 60A, high intensity) |
| 21 | Second control line (CTLSCR, 78A) |
| 22 | "Cmd 01 = Return" (col 2) / "Cmd 07 = Accept Print" (col 59, red) |

Fields and indicators:

| Field | Type | Mode | Highlight / lock indicator(s) |
|---|---|---|---|
| Year/Month (YYMM) | 6Y 0 | Input | 21 (reverse video + protected) |
| Summary option (OPT1) | 1A | Input | 24 (reverse video + protected) |
| Detail option (OPT2) | 1A | Input | 25 (reverse video + protected) |
| Run at Date (XXRUND) | 8Y 0 | Input | 22 (reverse video + underline + protected) |
| Run at Time (XRUNTM) | 6Y 0 | Input | 23 (reverse video + underline + protected) |
| System date (SYSDAT) | 8Y 0 | Output | row 1 |
| System time (TIME) | char 6 | Output | row 2 |
| Error line (ERROR) | 60A | Output | row 20, high intensity |
| Control lines (CTLCTR, CTLSCR) | 40A / 78A | Output | reverse video / white; populated by the MENUCTL chain (observation O1) |

Key map:

| Key indicator | On-screen command | Program effect |
|---|---|---|
| KA | Cmd 01 Return | Cancel (command key KA) |
| (CF02) | Cmd 02 (no on-screen prompt) | No handler in the staged RPG; effect Unable to determine from source code (observation O4) |
| KG | Cmd 07 Accept Print | Validate; on success command key KG |

## 15. Reports

| Item | Value |
|---|---|
| Report job name | SPM799JQ |
| Report program | SPM799JQ (source not staged) |
| Job queue | From system option 8228 (MENU16 lookup; the option-table field stored into the job-queue variable is the one labelled alarm-queue-name in the staged MENU16 source -- observation O10) |
| Timing | Immediate (Run at Time zero) or scheduled (SCDDATE/SCDTIME) |
| Input parameters | Internal number (char 5), year/month (char 6, yyyymm), Summary flag (char 1), Detail flag (char 1) |
| Formats requested | Summary By School,Exam Grade and/or Detail By School,Payer,Exam Grade (either or both) |
| Reporting period | The entered year/month (single month; month-end close listing) |
| Spool files / layout | Unable to determine from source code (SPM799JQ not staged) |

## 16. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| Menu (invokes SPM798CL) | Inbound | Entry point |

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Direction | Purpose |
|---|---|---|---|
| SGM580 | SPM798CL | Outbound call | Program access check (type 'SCH', minimum level 1, program 'SPM798') |
| SPM798 | SPM798CL | Outbound call | The interactive selection program |
| MENU16 | SPM798CL | Outbound call | Option 8228 lookup (job queue name) |
| SPM799JQ | SPM798CL (SBMJOB) | Outbound command | Submits the batch listing job, immediate or scheduled |
| MSGJOBQ | SPM798CL | Outbound call | User notification that job SPM799JQ was submitted |
| DATGET | SPM798 | Outbound call | System date fetch |
| DATCHG | SPM798 (x2) | Outbound call | Date format conversion (system form to YMD) |
| DATE10 | SPM798 | Outbound call | Century-inclusive screen date |
| DAT507 | SPM798 (x2) | Outbound call | Date format conversion (YMD to DMY and DMY to DMY) |
| SGM525 | SPM798 | Outbound call | Calendar date validity (year/month check) |
| DAT506 | SPM798 (x2) | Outbound call | Year-range check (supplies its own message) |
| DAT505 | SPM798 | Outbound call | 8-digit to 6-digit date conversion (schedule) |
| IDATE | SPM798 | Outbound call | Calendar date validity (schedule date) |

### 16.2 Display Files

| Display file | Used by | Purpose |
|---|---|---|
| SPM798FM | SPM798 | The single selection screen (SCRN1); declares an unused PRINT portion (observation O5) |

No printer files are referenced by any staged member of this module (the
listing spool is produced by the non-staged SPM799JQ).

## 17. Error Handling

- Screen-level: all user-entry errors are handled in the validation loop
  (section 10): message on the error line (row 20), affected field(s)
  locked, re-display. No message is spooled or logged by the interactive
  program.
- MENUCTL chain failure (indicator 99): no explicit handling in the active
  code; the program continues. Effect Unable to determine from source code
  (observation O1).
- Job submission: the CLP does not test SBMJOB completion status; the
  MSGJOBQ call informs the user. (MSGJOBQ is a CTLSRC utility; behaviour
  Unable to determine from source code beyond the call.)
- Cancel path: nothing to clean up (no working files, no overrides, no
  scratch data). Accept path: likewise no cleanup.
- No error recovery or retry logic exists in the staged source.

## 18. Security

- CL wrapper: authorization is performed up front via SGM580 with
  PARM('SCH', user id, minimum level 1, 'SPM798', ...) -- the program name
  passed matches this module's interactive program name (no variation). On a
  cancel code other than 'OK' the wrapper ends silently (no message, no
  screen, no job). This is the only program-access gate in the module.
- In-program: none. The interactive program receives the internal user
  number (INNUMB) but never uses it; no per-school or per-record
  authorization exists in the staged source of this module (observation O6).
- Data sensitivity: the listing covers examination fee receipt (financial)
  data. Per-school restriction, if any, would have to be enforced in the
  batch listing program SPM799JQ, whose source is not staged: Unable to
  determine from source code. Flagged as a business risk in the embedded
  Business Rules wiki (section 8, section 11) and in the User Stories
  (section 9, Known Gaps).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M["Menu"] --> CL["SPM798CL (CL entry)"]
    CL --> S1["RTVUSRPRF (current user id)"]
    CL --> S2["SGM580 (access check: SCH, level 1, SPM798)"]
    CL --> R["SPM798 (interactive RPG)"]
    R --> R1["OPEN / CHAIN / CLOSE MENUCTL (chain result unused - O1)"]
    R --> R2["INIT: DATGET, DATCHG, DATE10, DAT507, TIME"]
    R --> R3["VALIDATE: SGM525, DAT506 (year/month)"]
    R --> R4["VALIDATE: DAT505, IDATE, DAT506, DATCHG (schedule)"]
    CL --> S3["MENU16 (option 8228 to job queue)"]
    CL --> S4["SBMJOB: SPM799JQ (job SPM799JQ, immediate or scheduled)"]
    CL --> S5["MSGJOBQ (user notification)"]
```

Hierarchy table:

| Level | Program | Called by | Purpose |
|---|---|---|---|
| 0 | SPM798CL | Menu | Entry / orchestration |
| 1 | SGM580 | SPM798CL | Access check |
| 1 | SPM798 | SPM798CL | Selection screen |
| 1 | MENU16 | SPM798CL | Option 8228 lookup |
| 1 | SPM799JQ | SPM798CL (SBMJOB, job) | Batch listing (not staged) |
| 1 | MSGJOBQ | SPM798CL | Job-queued notification |
| 2 | DATGET | SPM798 | System date (staged placeholder) |
| 2 | DATCHG (x2) | SPM798 | Date conversion (staged placeholder) |
| 2 | DATE10 | SPM798 | Screen date with century |
| 2 | DAT507 (x2) | SPM798 | Date format conversion |
| 2 | SGM525 | SPM798 | Calendar date validity |
| 2 | DAT506 (x2) | SPM798 | Year-range check |
| 2 | DAT505 | SPM798 | 8-digit to 6-digit date |
| 2 | IDATE | SPM798 | Calendar date validity |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M["Menu (invocation)"] --> CL["SPM798CL (CL wrapper)"]
    CL --> R["SPM798 (interactive RPG)"]
    CL --> U1["SGM580 (access check)"]
    CL --> U2["MENU16 (option 8228)"]
    CL --> U3["MSGJOBQ (notification)"]
    CL --> J["SBMJOB: SPM799JQ (batch listing, not staged)"]
    R --> F1["SPM798FM (display screen)"]
    R --> F2["MENUCTL (control record)"]
    R --> U4["Date utilities: DATGET, DATCHG, DATE10, DAT505, DAT506, DAT507, SGM525, IDATE"]
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SPM798FM) with two processed key
  commands (Cmd 01 Return, Cmd 07 Accept Print) and one unhandled defined
  command (Cmd 02 -- observation O4).
- Application logic: a validated screen loop (SPM798) that converts user
  input into a normalized run request (year/month, two format flags,
  schedule date/time, outcome key).
- Orchestration: the CL wrapper owns the access gate (SGM580), job queue
  resolution (option 8228 via MENU16), job submission (immediate or
  scheduled), and the user notification (MSGJOBQ).
- Batch: the listing is produced asynchronously by SPM799JQ in job
  SPM799JQ (not staged).
- Lookup services: shared date utilities provide the screen header date/time
  and all date validation; MENUCTL provides the screen control lines.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5.2 (also embedded Business Rules wiki section 5) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and Section 12.3 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

### 23.1 Code Complexity

- The interactive program is a single linear screen loop (295 staged lines,
  83 of them full-line comments) with two validation groups (year/month and
  options; schedule date/time) and two exit keys. No subroutines, no
  working-storage file I/O beyond the MENUCTL chain. Complexity is low.
- The CL wrapper is the standard SPM listing-module pattern (SGM580 gate,
  MENU16 option 8228, SBMJOB immediate/scheduled, MSGJOBQ), minus the
  working-file member lifecycle present in sibling modules.

### 23.2 Notable Patterns

- O1 (MENUCTL chain populates the screen control lines): the menu-control
  file is OPENed, CHAINed under the indicator condition 1 with failure
  indicator 99 (not tested), and CLOSEd at start. The staged file definition
  (MENUCTL.pf) carries fields CTLCTR (40A) and CTLSCR (78A); the display
  file defines output fields with the same names and sizes (CTLCTR row 1,
  CTLSCR row 21). In OPM, same-named fields of program files are merged into
  one program field, so this chain is what fills the the two screen control
  lines; no other field of the chained record is referenced.
- O2 (screen Run at Date pre-filled with today): at program start the screen
  Run at Date field (XXRUND) is set from the system date (DATE10) and the
  Run at Time field is zeroed. Consequence: pressing Accept Print without
  any editing fails the "time required when date present" check (message
  04); the user must clear the date to run immediately, or enter a future
  time/date to schedule. Reported as found.
- O3 (6-digit schedule date parameter pre-filled with today): the XRUNDT
  output parameter is initialized to today's system date (QDATE) at start
  and is only replaced by the DAT505 conversion when a schedule date is
  entered and validated. The CLP schedules the job only when BOTH &XRUNDT
  and &XRUNTM are non-zero, so the no-date path (time zero) still results in
  an immediate submission. Recorded as found.
- O4 (Cmd 02 defined but unhandled): the display file defines control
  function CF02, but the staged RPG contains no handler for a Cmd 02 key;
  only KA (Cmd 01) and KG (Cmd 07) are processed. Effect Unable to determine
  from source code.
- O5 (unused print portion): the display file declaration includes the PRINT
  attribute, but no output specification in the staged selection program
  references it; the actual listings are produced by the batch program
  SPM799JQ.
- O6 (user number received but unused): the first PARM (INNUMB, the SGM580
  internal user number) is never referenced anywhere in the staged RPG.
  Unlike sibling listing modules (e.g. S649 SPM796, which filters schools
  via SGM527), this module performs no in-program school authorization; any
  scoping of the listing to the user's authorized schools would have to be
  in SPM799JQ, which is not staged (Unable to determine from source code).
- O7 (run-at-time component tests): the "minutes" test divides the whole
  HHMMSS value by 100 (the field is left with the remainder) and compares to
  59; the "seconds" test compares that remainder to 59. As written, a
  well-formed hh:mm:ss value always passes these two component tests, and
  the effective constraint is the 0 to 235959 range test plus the same-day
  not-in-the-past test. The same idiom appears in sibling listing modules.
  Recorded exactly as the source reads.
- O8 (sequence-area change markers; no commented-out code): the staged
  SPM798.RPG has 83 lines with '*' in column 7 (all documentation header
  lines and inline C* comments) and 0 lines with '-' in column 7 -- there is
  NO commented-out code in this program. Non-printable change markers appear
  in the sequence-number area (columns 1-5) on the active START TAG line
  (line 88) and the active END TAG line (line 280), and trailing '-----'
  markers appear at the ends of lines 277 and 279 (active comment lines next
  to the KG handler). These are change markers on ACTIVE code, not comment
  markers. The CLP uses /* */ block comments and /**** divider lines only.
- O9 (schedule values not passed to the job): the CLP takes &XRUNDT/&XRUNTM
  back from the RPG and uses them only for the SBMJOB SCDDATE/SCDTIME
  decision; the JQ parameter list is &INNBRC, &YYMMC, &OPT1, &OPT2 only.
  Recorded as written.
- O10 (option 8228 mapping): the CLP comment says option 8228 is used to
  "determine the Name of the JOBQ"; the staged MENU16 source stores the
  option-table field labelled alarm-queue-name into the value variable. The
  resulting physical job queue depends on the MENU16 option-table layout
  (Unable to determine from source code).
- O11 (staged file column shift): the staged SPM798.RPG reads as if one
  leading column was dropped relative to standard fixed format: the format
  character (C/F/E/H/I/O) sits in the 6th staged column and the first
  operation/comment column in the 7th. All logic in this document was traced
  on the staged text as it reads; in the true fixed format the line
  meanings are unchanged.

### 23.3 Missing Documentation

- SPM799JQ: no staged source; report content, layout, data files, and school
  scoping are undocumented (Unable to determine from source code).
- DATGET / DATCHG: staged only as 3-line placeholders; treated as Not found
  for this build (behaviour inferred from standard usage).
- Option 8228: description not staged.
- MENUCTL chain key: the file is externally described; the key used for the
  entry chain is not visible in the staged source.

### 23.4 Commented-out / removed code

None. Column-7 audit of SPM798.RPG: 0 lines have '-' in column 7 (no
commented-out code); 83 lines have '*' in column 7, all of which are
documentation (program header block) and inline C* explanatory comments.
Sequence-area markers (columns 1-5) on lines 88, 277, 279 and 280 sit on
active code lines and do not comment anything out (observation O8).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| MENUCTL | SPM798 | Control record read at start (fills screen control lines - O1) | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| OPTIONS | MENU16 (called by SPM798CL) | Option 8228 = print job queue name | Available (CTLSRC); file definition staged (OPTIONS.pf in _SUBPROGRAMS) |

### A.2 Programs

| Program | Used by | Purpose | Availability |
|---|---|---|---|
| SPM798 | SPM798CL | Interactive selection program | Available (SCSRC) - this module, staged |
| SPM798CL | Menu | CL wrapper (auth, job submission) | Available (SCSRC) - this module, staged |
| SPM799JQ | SPM798CL (SBMJOB) | Batch exam receipt listing job | Not found |
| SGM580 | SPM798CL | Program access check | Available (staged, _SUBPROGRAMS - SAVED) |
| MENU16 | SPM798CL | Option 8228 lookup (job queue) | Available (staged, SST930 module folder - real content) |
| MSGJOBQ | SPM798CL | User job-queue notification | Available (CTLSRC) |
| DATGET | SPM798 | System date fetch | Not found (staged copy is a 3-line placeholder) |
| DATCHG | SPM798 (x2) | Date format conversion | Not found (staged copy is a 3-line placeholder) |
| DATE10 | SPM798 | Century-inclusive screen date | Available (CTLSRC; staged with real content) |
| DAT507 | SPM798 (x2) | Date format conversion | Available (CTLSRC; staged with real content) |
| SGM525 | SPM798 | Calendar date validity check | Available (staged, _SUBPROGRAMS - real content) |
| DAT506 | SPM798 (x2) | Year-range check | Available (staged with real content) |
| DAT505 | SPM798 | 8-digit to 6-digit date conversion | Available (staged with real content) |
| IDATE | SPM798 | Calendar date validity | Available (staged with real content) |

### A.3 Display Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM798FM | SPM798 | Selection screen (unused PRINT portion - O5) | Available (SCSRC) - this module, staged |

### A.4 Printer Files

None referenced by any staged member of this module. The listing spool is
produced by SPM799JQ, which is not staged: its printer file(s) are
Unable to determine from source code.

### A.5 Summary

- Staged and available: SPM798CL, SPM798, SPM798FM (this module); SGM580,
  DATE10, DAT507, SGM525, DAT505, DAT506, IDATE, MENUCTL (definition),
  OPTIONS (definition), MENU16 (staged, SST930 folder); MSGJOBQ (CTLSRC).
- Not found: SPM799JQ (batch listing job), DATGET (3-line placeholder),
  DATCHG (3-line placeholder).

Not-found programs for this module: **SPM799JQ** (the batch listing
program), **DATGET** and **DATCHG** (staged only as 3-line placeholders;
treated as Not found per the batch missing-source rule).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM798CL.CLP | 83 | 01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing\SPM798CL.CLP |
| SPM798.RPG | 295 | 01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing\SPM798.RPG |
| SPM798FM.DSPF | 78 | 01_SOURCE_FILE\SPM798CL_MonthEnd_Exam_Receipt_Listing\SPM798FM.DSPF |

Note: the full text of each file is in the staged source folder listed
above; it is not reproduced in this document. Non-printable bytes in the
sequence-number area (columns 1-5) of the staged RPG are shown as '?' when
viewed in editors; see observation O8 and O11.

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) + S401-S450 shared standard (sections 1-8) + S601-S765 batch rules (sections 9-11); markdown-only build (no images, no docx) |

## Appendix D: Program Call Matrix

### D.1 Calls made by SPM798CL

| Call target | Type | Purpose | Where staged |
|---|---|---|---|
| SGM580 | CALL | Access check ('SCH', level 1, 'SPM798') | _SUBPROGRAMS (SGM580.rpg, SAVED) |
| SPM798 | CALL | Interactive selection program | this module |
| MENU16 | CALL | Option 8228 lookup (job queue) | SST930 module folder (MENU16.rpg, real content) |
| SPM799JQ | SBMJOB (job) | Batch listing, immediate or scheduled | Not found |
| MSGJOBQ | CALL | Job-queued notification | CTLSRC (known-available utility) |
| RTVUSRPRF | command | Read current user id | system command |
| CHGVAR / OVRDBF-family | command | Variable conversions only (no file overrides in this CLP) | system command |

### D.2 Calls made by SPM798 (RPG CALLs)

| Call target | Count | Purpose | Where staged |
|---|---|---|---|
| DATGET | 1 | System date fetch | Not found (3-line placeholder) |
| DATCHG | 2 | System date to YMD; schedule date to century + YMD | Not found (3-line placeholder) |
| DATE10 | 1 | Screen date with century | _SUBPROGRAMS (real content) |
| DAT507 | 2 | Screen date to DMY; month date YMD to DMY | _SUBPROGRAMS (real content) |
| SGM525 | 1 | Month date calendar validity | _SUBPROGRAMS (real content) |
| DAT506 | 2 | Month date year range; schedule date year range | _SUBPROGRAMS (real content) |
| DAT505 | 1 | Schedule date 8-digit to 6-digit | _SUBPROGRAMS (real content) |
| IDATE | 1 | Schedule date calendar validity | _SUBPROGRAMS (real content) |

### D.3 File access by SPM798

| File | Access | Where |
|---|---|---|
| SPM798FM | Workstation display (EXFMT SCRN1) | screen loop |
| MENUCTL | OPEN, conditional CHAIN (failure indicator 99 not tested), CLOSE | startup (observation O1) |
