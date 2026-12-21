# SPM153 -- Exam Receipt In Advance Listing

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S652 |
| Menu name | Exam Receipt In Advance Listing |
| Entry program (CLP) | SPM153CL |
| Interactive program | SPM153 |
| Display file | SPM153FM |
| Batch report program | SPM154JQ (submitted job name EXM_RIA) |
| Source staged folder | 01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing |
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

This module implements the "Exam Receipt In Advance Listing" menu option
(S652). A user opens a single selection screen where they choose:

- the school scope: a directly entered school number (checked for existence
  and the user's authority), a set of schools picked from the shared
  multi-school selection (Cmd 02), or none (blank = all authorised schools);
- the report date as at (pre-filled with today; the report is only available
  from 01/05/2016 because exam periods start from 01/04/2016);
- at least one of the two report options (1. Details by School and/or 2.
  Summary By School, Exam Grade, marked with X);
- the answer (Y/N) to "To receive data in EXCEL format by- email Y/N ?"
  (Y is checked against an e-mail address on the user's employee record);
- optionally a Run at Date / Run at Time to schedule the report job (both
  start blank, so the natural path is an immediate run).

The CL wrapper (SPM153CL) performs NO access check in the staged source (no
SGM580, no GETUSR, no SGM527 at entry -- a deviation from sibling listing
modules; access is enforced by the calling menu and IBM i object authority).
It allocates a private per-run member of the work file WRKDLC (MBRGET,
ADDMBR, OVRDBF) so the screen's school selection is carried to the batch job
in isolation, then runs the interactive program (SPM153). The interactive
program validates every selection on the screen and loops until the user
cancels (Cmd 01, key KA, cancel code 'CANCEL  ') or accepts (Cmd 07, key KG,
cancel code 'ACCEPT  '). On accept the CL wrapper looks up the job queue name
from system option 8228 (via MENU16) and submits the batch listing program
SPM154JQ as job EXM_RIA to that queue, passing the report date, both report
flags, the school flag, the work file member name, and the download flag --
scheduled at the entered date and time when the run-at date is non-zero,
otherwise immediately -- then notifies the user via MSGJOBQ. On cancel the
CL wrapper deletes the per-run work file member (ZAPMBR). In both paths all
file overrides are cleared (DLTOVR *ALL). The actual listing and the Excel
e-mail delivery are produced by SPM154JQ, whose source is not staged for
this module.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SPM153CL.CLP | 76 | 01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing\SPM153CL.CLP |
| SPM153.RPG | 408 | 01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing\SPM153.RPG |
| SPM153FM.DSPF | 109 | 01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing\SPM153FM.DSPF |

Companion batch member SPM154JQ: Not found (no staged source anywhere in
01_SOURCE_FILE).

### 1.2 Scope

In scope: the CL wrapper, the interactive selection program, the display
file, the validation logic, and the job submission logic, all as traceable
from the staged source. Out of scope (marked "Unable to determine from
source code" where relevant): the batch listing program SPM154JQ (report
content, layout, data files, school scoping of an unselected-schools run,
Excel e-mail mechanism), the staged-placeholder utilities DATGET/DATCHG
internals, and the file definitions SYSEMP and TBLSTX (referenced only via
the non-staged-definition programs SGM670 and SST632).

## 2. Program Overview

### 2.1 SPM153CL.CLP (CL wrapper, 76 lines)

| Attribute | Value |
|---|---|
| Function | Allocate the per-run work file member; run the selection program; resolve job queue; submit/schedule the batch job; announce submission; clean up on cancel |
| Type | CL program (OPM) |
| Authorization | NONE in the staged source (no SGM580/GETUSR/SGM527) -- deviation from sibling listing modules; access is enforced by the calling menu and IBM i object authority (observation O12) |
| Files | WRKDLC (via the member-utility programs MBRGET/ADDMBR/ZAPMBR and an OVRDBF to the per-run member) |
| Commands/programs | CALL MBRGET, CALL ADDMBR, OVRDBF, CALL SPM153, IF/GOTO, CHGVAR, CALL MENU16, SBMJOB (SPM154JQ, job EXM_RIA), CALL MSGJOBQ, CALL ZAPMBR, DLTOVR |

Declared variables: &CANCOD (*CHAR 8), &REP1 (*CHAR 1), &REP2 (*CHAR 1),
&MTRNUM (*CHAR 1), &MBR1 (*CHAR 8), &DWNLDD (*CHAR 1), &XRUNDT (*DEC 6 0),
&XRUNTM (*DEC 6 0), &XSCHDT (*CHAR 6), &XSCHTM (*CHAR 6), &ASDT (*DEC 8 0),
&ASDTC (*CHAR 8), &RUNQ (*CHAR 8), &CTLQS (*DEC 4 0), &CTLQDS (*CHAR 60),
&CTLQST (*CHAR 1), &CTLQNV (*DEC 10 3), &CTLQED (*CHAR 1), &CTLQAL (*CHAR
10).

### 2.2 SPM153.RPG (interactive program, 408 lines)

| Attribute | Value |
|---|---|
| Function | Single selection screen: school selection (direct entry or multi-select), report options, report date as at, Excel download answer, optional run-at date/time; write the selection to the per-run work file; return accept/cancel |
| Type | OPM RPG (fixed format; H-spec header dated 6 Sep 2016, modified 190825) |
| Display file | SPM153FM (F-spec CF E WORKSTN; also declares a PRINT attribute not referenced by any output specification -- observation O13) |
| Other files | MENUCTL (IF E DISK UC), TBLSTR (IF E K), MENUPRF (IF E K), WRKDLC (UF E K A -- append) |
| Calls | SST632, SGM527, SGM670, DAT507 (x2), SGM525, DAT506 (x2), DAT505, IDATE, DATCHG (x2), DATGET, DATE10 |
| Subroutines | INIT (start-up initialisation), CHKSTR (direct-entry school check), WRTDTA (write selection to the per-run work file) |
| Output | none (no output specifications) |

H-spec header (verbatim, excluding non-printable sequence-area bytes):

    PROGRAM     : SPM153
    WRITTEN ON  :  6 Sep 2016
    PROGRAMMER  : Janice Tay
    Note        : Report is NOT AVAILABLE Before 1/5/2016
                  Exam period only start from 1/4/2016

     Date   Name   Description
    190825  TAYLH  Include download data in Excel format
                   SSR request from AFD Jaty

### 2.3 SPM153FM.DSPF (display file, 109 lines)

24 x 80 (DSPSIZ 24 80 *DS3), CHGINPDFT(CS), PRINT attribute (unused --
observation O13), KEEP, BLINK, MSGLOC(24), one record format SCRN1, control
functions CF01, CF02 and CF07. DDS TEXT reads 'Event performance reporting
selection screen' (mismatch with the module -- observation O13). Message
tables merged in the E-spec: TTL (1 entry x 40), DSC (3 entries x 45), ERR
(15 entries x 60). Fields (row:col): 'SPM153' (1:3); CTLCTR (40A O 1:20,
reverse video); "Date:" (1:65) + SCDATE (8Y 0 O 1:71, dd/mm/yyyy display);
TITLE (40A O 2:20, reverse video); CTLSCR (78A O 2:2, affected by indicator
22); "Time:" (2:65) + TIME (O 2:71); "School.....:" (5:10), WTRNUM (3Y 0 B
5:23, Z edit, indicator 21 = reverse video + protected, indicator 22 =
display-only + protected, underlined when 22 off), WTRNAM (40A O 5:28,
pink); "Report Date As At:" (8:10) + WASDT (8Y 0 B 8:30, dd/mm/yyyy display,
indicator 26); "Report(s) Include" (10:10) + "(X)" (10:29); WREP1 (1A B
12:30, indicator 27) + "1. Details by School" (12:32); WREP2 (1A B 13:30,
indicator 28) + "2. Summary By School, Exam Grade" (13:32); "To receive data
in EXCEL format by- email Y/N ?" (15:10-15:57) + WDWNLD (1A B 15:58,
indicator 29); "Run at Date.......:" (18:10) + WWRUND (8Y 0 B 18:30,
dd/mm/yyyy display, indicator 31) + "(DD/MM/YYYY)" (18:42); "Run at
Time.......:" (19:10) + WRUNTM (6Y 0 B 19:30, hh:mm:ss display, indicator
32) + "(HH:MM:SS)" (19:42); ERROR (60A O 21:10, high intensity, indicator
21); "Cmd 01 = Return" (23:2) / "Cmd 02 = Multi School" (23:26) / "Cmd 07 =
Accept Selections" (23:54).

Parameter handoff (CL wrapper to interactive program):

| # | Name (RPG) | CLP variable | Type | Meaning |
|---|---|---|---|---|
| 1 | ZASDT | &ASDT | numeric 8 0 | Report date as at; 0 on entry, returned in year-month-day form after the DAT507 conversion |
| 2 | WREP1 | &REP1 | char 1 | "1. Details by School" flag (X or blank) |
| 3 | WREP2 | &REP2 | char 1 | "2. Summary By School, Exam Grade" flag (X or blank) |
| 4 | MTRNUM | &MTRNUM | char 1 | School selection flag: 'Y' when school(s) selected, 'N' when none (blank on entry) |
| 5 | WRUNDT | &XRUNDT | numeric 6 0 | Run at Date in 6-digit system form (0 = immediate run) |
| 6 | WRUNTM | &XRUNTM | numeric 6 0 | Run at Time (HHMMSS; 0 = not scheduled) |
| 7 | CANCOD | &CANCOD | char 8 | Run outcome: 'ACCEPT  ' or 'CANCEL  ' |
| 8 | WDWNLD | &DWNLDD | char 1 | Excel download answer (Y or N) |

Batch handoff (CL wrapper to SPM154JQ, as job EXM_RIA): report date
(&ASDTC, character 8, year-month-day), report flag 1 (char 1), report flag 2
(char 1), school flag (char 1), work file member name (&MBR1, char 8),
download flag (char 1). The run-at date/time are NOT passed as job
parameters; scheduling is done exclusively via SBMJOB SCDDATE/SCDTIME
(observation O9).

## 3. Functional Specification

### 3.1 Purpose

Let an authorized user request a listing, as at a chosen date, of
examination fee receipts received in advance -- details by school, summary
by school and exam grade, or both -- limited to one directly entered school,
a set of multi-selected schools, or (blank) all schools, with optional
delivery of the data in Excel format by e-mail, running immediately or at a
scheduled future date and time. See section 8 (Business Rules wiki, section
1) for the full purpose statement.

### 3.2 Selection screen

One screen (SPM153FM, 24 x 80, green-screen text 'Event performance
reporting selection screen'; on-screen title "Exam Receipt In Advance
Listing"): program reference 'SPM153' top left, control line row 1, current
system date top right, title and control line row 2, the School field with
its description line, the Report Date As At field (pre-filled with today),
the two report options under "Report(s) Include", the Excel download
question, the Run at Date / Run at Time block (both blank at start), the
error line (row 21), and the command help line "Cmd 01 = Return / Cmd 02 =
Multi School / Cmd 07 = Accept Selections".

### 3.3 User commands

| Cmd | Key | On-screen prompt | Action |
|---|---|---|---|
| Cmd 01 | KA | 'Cmd 01 = Return' | Cancel: cancel code 'CANCEL  ' returned; controller deletes the per-run work file member; no job submitted |
| Cmd 02 | KB | 'Cmd 02 = Multi School' | Call the shared multi-school selection (SST632); on selection the screen switches to multi-selected mode (indicator 22) and the selection is written to the per-run work file by SST632 |
| Cmd 07 | KG | 'Cmd 07 = Accept Selections' | Run full validation; on success the per-run work file is written (direct entry) and cancel code 'ACCEPT  ' returned; controller submits the report job |

The display file defines control functions CF01, CF02 and CF07. The RPG
reacts to the three key indicators KA (Return), KB (Multi School) and KG
(Accept Selections) that the command-function definitions drive (CHGINPDFT
CS).

### 3.4 What the module does with the selections

On accept (Cmd 07) with all validations passing:

- The interactive program runs WRTDTA: in direct-entry mode (indicator 22
  off), a directly entered school (non-zero) is written as one record to the
  per-run WRKDLC member (school flag set to 'Y'); when no school number is
  present the school flag is set to 'N'. In multi-selected mode (indicator
  22 on) WRTDTA writes nothing -- the records were written by SST632 itself.
- The interactive program returns cancel code 'ACCEPT  ' together with the
  report date as at (year-month-day form), both report flags, the school
  flag, the run-at date/time, and the download answer.
- The controller looks up system option 8228 (MENU16) for the job queue
  name.
- The controller converts the report date to character and submits SPM154JQ
  as job EXM_RIA to that queue, passing &ASDTC, &REP1, &REP2, &MTRNUM,
  &MBR1, &DWNLDD; when &XRUNDT is non-zero the SBMJOB carries
  SCDDATE/SCDTIME (scheduled start), otherwise it is immediate.
- The controller displays the job-queued confirmation (MSGJOBQ, job
  reference 'EXM_RIA').

The only file written by the staged parts of this module is the per-run
WRKDLC member.

### 3.5 Cancel behaviour

On Cmd 01 the interactive program returns cancel code 'CANCEL  '; the
controller goes to its END1 label and deletes the per-run work file member
(ZAPMBR 'WRKDLC' &MBR1) so no leftover member remains, then falls through to
the common end (DLTOVR FILE(*ALL), ENDPGM). No job is submitted.

## 4. Logical Application Structure

### 4.1 CL wrapper SPM153CL (step sequence)

1. CALL MBRGET PARM(&MBR1): obtain a free member name.
2. CALL ADDMBR PARM('WRKDLC' &MBR1): add that member to the WRKDLC work file.
3. OVRDBF FILE(WRKDLC) MBR(&MBR1): override the file to the per-run member.
4. CALL SPM153 PARM(&ASDT &REP1 &REP2 &MTRNUM &XRUNDT &XRUNTM &CANCOD
   &DWNLDD).
5. If &CANCOD = 'CANCEL  ': GOTO END1 (work file member deletion).
6. (Commented-out line: /* GOTO INTERACT */ -- observation O9.)
7. CHGVAR &CTLQS = 8228; CALL MENU16 PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV
   &CTLQED &CTLQAL); job queue = &CTLQAL stored into &RUNQ.
8. CHGVAR &ASDTC = &ASDT (numeric to character 8).
9. If &XRUNDT = 0: GOTO SCREEN1 (immediate submission).
10. Else: &XSCHDT = char(&XRUNDT), &XSCHTM = char(&XRUNTM); SBMJOB
    CMD(CALL PGM(SPM154JQ) PARM(&ASDTC &REP1 &REP2 &MTRNUM &MBR1 &DWNLDD))
    JOB(EXM_RIA) JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM);
    CALL MSGJOBQ 'EXM_RIA  '; GOTO END.
11. SCREEN1: the same SBMJOB without schedule attributes (immediate);
    CALL PGM(MSGJOBQ) PARM('EXM_RIA   '); GOTO END.
12. END1: CALL ZAPMBR PARM('WRKDLC  ' &MBR1).
13. END: DLTOVR FILE(*ALL); ENDPGM.

### 4.2 Interactive program SPM153 (structure)

- Startup: OPEN MENUCTL; CHAIN MENUCTL under the indicator condition 1 with
  failure indicator 99 (not tested); CLOSE MENUCTL (observation O1). CHAIN
  MENUPRF by the sign-on USERID: on a hit the user's internal user number
  (MENUSR) is taken into INUSR#; on a miss (indicator 97) INUSR# is zeroed.
  EXSR INIT.
- INIT subroutine: WTRNUM = 0; STRNAM, TITLE blanked; TITLE = TTL,1
  ("Exam Receipt In Advance Listing"); WTRNAM = DSC,2 ("(Blank = all
  authorised schools)"); MTRNUM blanked. Fetch the system date (DATGET ->
  QDATE), convert it to century + YMD (DATCHG -> XCENT/XDATE), fetch the
  century-inclusive screen date (DATE10 -> SCDATE), convert the screen date
  to year-month-day form (DAT507 -> SYSDAT), and pre-fill the Report Date As
  At field (WASDT = SCDATE) -- observation O5.
- Screen loop (tag START; EXFMT on SCRN1): blank the error line; SETOF 21 23;
  clear indicators 25-32 (MOVEA '00000000' *IN,25); then:
  - Cmd 01 (KA): cancel code 'CANCEL  ', GOTO ENDPGM.
  - Cmd 02 (KB): CALL SST632 PARM(*BLANK MTRNUM). When SST632 returns
    MTRNUM = 'Y' (one or more schools selected): WTRNUM = 0, WTRNAM = DSC,3
    ("Multi-selected"), SETON 22 (multi-selected mode: school field
    display-only, direct-entry check skipped). Otherwise: SETOF 22, WTRNAM =
    DSC,2, MTRNUM = 'N'.
  - When indicator 22 is off (direct-entry mode): EXSR CHKSTR:
    - WTRNUM = 0: WTRNAM = DSC,2 ("(Blank = all authorised schools)").
    - WTRNUM not zero: chain TBLSTR by WTRNUM; on a miss load message 01,
      set indicator 21, GOTO START; on a hit WTRNAM = STRNAM, then CALL
      SGM527 (INUSR#, WTRNUM -> OUTCDA); when OUTCDA is not 'Y' load message
      02, set indicator 21, GOTO START.
  - Validate the report date as at: WASDT = 0 -> message 09 + indicator 26 +
    re-display; convert WASDT day-month-year to year-month-day (DAT507 ->
    ZASDT); ZASDT on or before 20160501 -> message 11 + indicator 26 +
    re-display (observation O6); SGM525 flags the date -> message 10 +
    indicator 26 + re-display; DAT506 flags the date -> utility message +
    indicator 26 + re-display.
  - Validate the report options: WREP1 not 'X' AND WREP2 not 'X' -> message
    03 + indicators 27/28 + re-display (at least one option is required;
    either or both is accepted).
  - Validate the download answer: WDWNLD not 'Y' and not 'N' -> message 12 +
    indicator 29 + re-display. When WDWNLD = 'Y': CALL SGM670 (e-mail
    presence); when the result is not 'Y' message 13 is loaded -- but as
    coded there is no field lock and no re-display jump, so the check is
    advisory (observation O2).
  - Validate the schedule (initially WRUNCN = 0, WRUNDT = 0): when WWRUND =
    0 and WRUNTM = 0, jump to SKIP (immediate-run path). Otherwise: WWRUND =
    0 -> message 05 + indicator 31; convert the screen date to 6-digit form
    (DAT505 -> WRUNCN/WRUNDT); IDATE flags the date -> message 05 +
    indicator 31; DAT506 flags the date -> utility message (ERRMSG) +
    indicator 31; convert to century + YMD (DATCHG -> SCHCEN/SCHDAT);
    schedule century less than system century, or equal century with
    schedule date before system date -> message 06 + indicator 31; WRUNTM =
    0 -> message 07 + indicator 32; WRUNTM outside 0 to 235959, minutes
    (value divided by 100) greater than 59, seconds (remainder) greater than
    59, or (schedule date = today and time before the system time) ->
    message 08 + indicator 32 (observation O7).
  - Tag SKIP: if the Cmd 07 key (KG) is not set, GOTO START (re-display).
  - Cmd 07 (KG): EXSR WRTDTA; cancel code 'ACCEPT  '; GOTO ENDPGM.
- WRTDTA subroutine: when indicator 22 is off (direct-entry mode): WTRNUM
  not zero -> MTRNUM = 'Y', WSTORE = WTRNUM, chain WRKDLC; on a miss
  WRITER the record (when a record already exists on the key it is left
  unchanged -- observation O4). WTRNUM = 0 -> MTRNUM = 'N'. When indicator 22
  is on (multi-selected mode) nothing is written here (SST632 already wrote
  the selected schools).
- ENDPGM: SETON LR; RETRN.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. User selects "Exam Receipt In Advance Listing" from the menu; SPM153CL
   starts.
2. SPM153CL allocates a new member of the WRKDLC work file (MBRGET, ADDMBR)
   and overrides the file to it (OVRDBF).
3. SPM153 displays the selection screen: Report Date As At pre-filled with
   today, the school area showing "(Blank = all authorised schools)", the
   two report options, the Excel download question, and blank Run at Date /
   Run at Time.
4. The user may enter a school number directly (existence and authority
   checked) or press Cmd 02 for the multi-school selection (only selectable,
   user-authorized schools are listed; the chosen schools are written into
   the per-run work file by SST632).
5. The user marks at least one report option with X, answers the Excel
   download question (Y requires an e-mail address on the employee record;
   the check is advisory), and optionally gives a Run at Date and Run at
   Time.
6. The user presses Cmd 07 (Accept Selections).
7. SPM153 validates everything; on any failure it shows the message, locks
   the affected field(s) and re-displays the screen (the e-mail check is the
   one exception: message only, no lock -- observation O2).
8. On a fully passing accept SPM153 writes a directly entered school (if
   any) to the per-run work file and returns 'ACCEPT  ' with the validated
   values.
9. SPM153CL retrieves the job queue from option 8228 (MENU16), converts the
   report date, submits SPM154JQ as job EXM_RIA (immediately, or scheduled
   when the run-at date is non-zero), and sends the MSGJOBQ notification.
10. Cmd 01 at any time: SPM153 returns 'CANCEL  '; SPM153CL deletes the
    per-run work file member.
11. In all paths SPM153CL clears all file overrides and ends; the batch job
    EXM_RIA later produces the listing(s) and the optional Excel e-mail
    delivery (SPM154JQ not staged).

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

| # | Condition (as written in source) | Outcome |
|---|---|---|
| D1 | CLP: &CANCOD = 'CANCEL  ' | END1: delete per-run work file member (ZAPMBR) |
| D2 | Cmd 01 (KA) | Cancel code 'CANCEL  '; ENDPGM |
| D3 | Cmd 02 (KB): SST632 returns MTRNUM = 'Y' | WTRNUM = 0, WTRNAM = "Multi-selected", SETON 22 (multi-selected mode) |
| D4 | Cmd 02 (KB): SST632 returns MTRNUM not 'Y' | SETOF 22, WTRNAM = "(Blank = all authorised schools)", MTRNUM = 'N' |
| D5 | Indicator 22 off (direct-entry mode) | EXSR CHKSTR runs; when on it is skipped |
| D6 | CHKSTR: WTRNUM = 0 | WTRNAM = "(Blank = all authorised schools)" |
| D7 | CHKSTR: WTRNUM not zero, TBLSTR chain miss | Message 01, indicator 21, re-display |
| D8 | CHKSTR: SGM527 result not 'Y' | Message 02, indicator 21, re-display |
| D9 | WASDT = 0 | Message 09, indicator 26, re-display |
| D10 | ZASDT <= 20160501 (converted report date) | Message 11, indicator 26, re-display |
| D11 | SGM525 flags the report date | Message 10, indicator 26, re-display |
| D12 | DAT506 flags the report date | Utility message, indicator 26, re-display |
| D13 | WREP1 not 'X' AND WREP2 not 'X' | Message 03, indicators 27/28, re-display |
| D14 | WDWNLD not 'Y' and not 'N' | Message 12, indicator 29, re-display |
| D15 | WDWNLD = 'Y' and SGM670 result not 'Y' | Message 13 shown; NO lock, no forced re-display (advisory -- O2) |
| D16 | WWRUND = 0 AND WRUNTM = 0 | Skip all schedule checks (immediate-run path, tag SKIP) |
| D17 | WWRUND = 0 (schedule path) | Message 05, indicator 31, re-display |
| D18 | IDATE flags the converted run-at date | Message 05, indicator 31, re-display |
| D19 | DAT506 flags the run-at date | Utility message, indicator 31, re-display |
| D20 | Schedule century < system century, or equal with schedule date before system date | Message 06, indicator 31, re-display |
| D21 | WRUNTM = 0 (schedule path) | Message 07, indicator 32, re-display |
| D22 | WRUNTM < 0 or > 235959 | Message 08, indicator 32, re-display |
| D23 | Minutes (value / 100) > 59 or seconds (remainder) > 59 | Message 08, indicator 32, re-display |
| D24 | Schedule date = today and time before system time | Message 08, indicator 32, re-display |
| D25 | Cmd 07 (KG) not set after validation | Re-display (GOTO START) |
| D26 | Cmd 07 (KG) set after full validation | EXSR WRTDTA; cancel code 'ACCEPT  '; ENDPGM |
| D27 | WRTDTA: indicator 22 off and WTRNUM not zero | MTRNUM = 'Y'; WSTORE = WTRNUM; chain WRKDLC, WRITER on a miss |
| D28 | WRTDTA: indicator 22 off and WTRNUM = 0 | MTRNUM = 'N' |
| D29 | CLP: &XRUNDT = 0 | Immediate SBMJOB (label SCREEN1); else SBMJOB with SCDDATE/SCDTIME |

## 7. State Transitions

| State | Event | Next state |
|---|---|---|
| CLP_SETUP | member allocated, override set, screen program started | SCREEN |
| SCREEN (AWAITING INPUT) | Cmd 01 (KA) | END_C (cancel: ZAPMBR, DLTOVR, ENDPGM) |
| SCREEN (AWAITING INPUT) | Cmd 02 (KB) | MULTI (SST632), back to SCREEN |
| SCREEN (AWAITING INPUT) | any other input, Cmd 07 not pressed | SCREEN (re-display) |
| SCREEN (AWAITING INPUT) | Cmd 07, validation failed | SCREEN (message + field lock, re-display) |
| SCREEN (AWAITING INPUT) | Cmd 07, validation passed | JOB_SUBMIT (cancel code 'ACCEPT  ') |
| JOB_SUBMIT | CLP: &XRUNDT = 0 | SUBMIT_IMM (SBMJOB without schedule) |
| JOB_SUBMIT | CLP: &XRUNDT not zero | SUBMIT_SCHED (SBMJOB SCDDATE/SCDTIME) |
| SUBMIT_IMM / SUBMIT_SCHED | MSGJOBQ done | END_A (DLTOVR *ALL, ENDPGM) |

## 8. Business Rules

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

## 9. User Stories

# Exam Receipt In Advance Listing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam
Receipt In Advance Listing module (SPM153CL/SPM153) from the perspective of
the people who use it. Stories are written in plain business language,
grouped by theme, so that business stakeholders, product owners, and testers
can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Receipt In Advance Listing (S652) |
| Primary Program | SPM153 |
| Controller | SPM153CL |
| Batch report generator | SPM154JQ (submitted as job EXM_RIA) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Examinations / Receipts |
| Primary Users | Authorized users of the calling menu (no in-program entry check found in the staged source) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM153CL.CLP, SPM153.RPG, SPM153FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen |
| Epic 2: Choosing the Criteria | US-002, US-003, US-004 | School selection, report date as at, report options and Excel download |
| Epic 3: Scheduling | US-005 | Optional run at date/time for the report job |
| Epic 4: Accepting or Cancelling | US-006 | Accept after full validation, or cancel (work file cleaned up) |
| Epic 5: Job Submission | US-007 | Controller submission of the batch listing job and announcement |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Exam Receipt In Advance Listing" (S No 652; option number not confirmed from
source). The staged controller performs no program-access call (no SGM580, no
GETUSR, no SGM527 at entry): access is enforced by the calling menu and by
IBM i object authority on the programs and files. This is a deviation from
sibling listing modules (for example S651, which gates entry with SGM580) and
is reported in Known Gaps.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM153CL |

---

## Epic 1: Access

---

### US-001 | Open the Exam Receipt In Advance Listing Selection Screen

**As a** authorized user of the Music School Administration menu,
**I want to** open the "Exam Receipt In Advance Listing" selection screen,
**so that** I can arrange a listing of examination fee receipts received in
advance as at a chosen date.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then no in-program entry check is
  performed in the staged source (no SGM580, no GETUSR, no SGM527 at entry);
  whether I may open the module is enforced by the calling menu and by IBM i
  object authority. This deviation from sibling modules is reported in Known
  Gaps.
- Given the module starts, then the controller allocates a private per-run
  member of the school-selection work file (WRKDLC) before the screen opens,
  so that my selection will be carried to the batch job without affecting
  anyone else's.
- Given the screen opens, then it shows the program reference 'SPM153', the
  title "Exam Receipt In Advance Listing", the current date and time, the
  school area showing "(Blank = all authorised schools)", the Report Date As
  At pre-filled with today's date, the two unmarked report options "1.
  Details by School" and "2. Summary By School, Exam Grade", the Excel
  download question "To receive data in EXCEL format by- email Y/N ?", and
  blank Run at Date and Run at Time fields.
- Given I am on the screen, then no job is submitted until I press Cmd 07
  (Accept Selections) with a fully valid selection.

**Business Rules Covered:** BR-001, BR-002 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen title: 'Event performance
reporting selection screen' -- likely copy text from a related module; the
on-screen title is "Exam Receipt In Advance Listing")

Row 1 shows the program reference 'SPM153' at column 3, a control line at
column 20 (reverse video), "Date:" at column 65 and the current system date
at column 71. Row 2 shows the title "Exam Receipt In Advance Listing" at
column 20 (reverse video) and a control line at column 2; "Time:" at column
65 and the current system time at column 71. Command labels at row 23:
'Cmd 01 = Return' at column 2, 'Cmd 02 = Multi School' at column 26, and
'Cmd 07 = Accept Selections' at column 54 (red). The red error line is at
row 21.

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose Which Schools the Listing Covers

**As a** authorized user,
**I want to** limit the listing to a school I type in, to a set of schools I
pick from a multi-school selection, or leave the choice blank,
**so that** the listing covers exactly the schools I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the school area blank and do not run the multi-school
  selection, then the screen shows "(Blank = all authorised schools)" and the
  listing is requested for the full scope (the actual scope applied by the
  batch job: Unable to determine from source code -- SPM154JQ not staged).
- Given I type a school number directly and that number is not in the school
  master, then "School selected does not exist." is shown and the school
  fields are locked until I correct the value.
- Given I type a school number directly that exists but I am not authorized
  for, then "You are not authorised to access this school." is shown and the
  school fields are locked.
- Given I press Cmd 02 (Multi School), then the shared multi-school
  selection opens listing only schools that carry the selectable indicator
  and for which I hold school access authority; the schools I mark are
  written into the private per-run work file (one record per selected
  school) and the screen school line changes to "Multi-selected".
- Given the multi-school selection returns no selection, then the screen
  school line reverts to "(Blank = all authorised schools)" and the school
  flag will be 'N'; note that a previously typed school number is NOT
  cleared by a no-selection multi-select run and is re-validated on accept
  (as-coded behaviour, see Known Gaps).
- Given I selected at least one school (direct entry or multi-select) when I
  accept, then the school flag returned to the controller is 'Y' and the
  batch job is passed the name of the per-run work file member carrying the
  selected school number(s).

**Business Rules Covered:** BR-003 to BR-006 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen.
"School.....:" at row 5, column 10; the school number field at row 5,
column 23 (3-digit number, zero decimals, zero-suppress display, blank-
allowed; highlighted and locked while a school error is shown; display-only
after a multi-select); the school description line at row 5, column 28
("(Blank = all authorised schools", or the school name, or "Multi-selected").

---

### US-003 | Choose the Report Date As At

**As a** authorized user,
**I want to** choose the date as at which the exam receipts in advance are
listed,
**so that** the listing reflects the receipts position at exactly the date I
need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen opens, then the Report Date As At field is pre-filled with
  today's date.
- Given I leave the Report Date As At blank (zero) and press Cmd 07, then
  "Report date as at must not be blank !" is shown and the field is locked.
- Given I enter a value that is not a real day/month/year calendar date,
  then "Report date as at must be in YYYYMM format." is shown and the field
  is locked (the message text is stale relative to the full DDMMYYYY check --
  see Known Gaps).
- Given I enter a report date on or before 01/05/2016, then "Report date as
  at must be >= 01/5/2016." is shown and the field is locked; note the coded
  check rejects 01/05/2016 itself (the earliest accepted date is 02/05/2016)
  -- reported as coded.
- Given the report date is outside the allowed system year range, then the
  message supplied by the shared year-range program is shown and the field is
  locked.
- Given I enter a valid report date, then it is accepted and, on Accept, is
  passed to the listing job in year-month-day form.

**Business Rules Covered:** BR-007 to BR-011 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen. "Report
Date As At:" at row 8, column 10 with the report date field at row 8, column
30 (day/month/year display; highlighted and locked while a report-date error
is shown).

---

### US-004 | Choose the Report Options and the Excel Download

**As a** authorized user,
**I want to** choose which report(s) the run produces and whether the data
is also delivered to me in Excel format by e-mail,
**so that** the run produces exactly the report content I need in the
delivery form I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 07 and neither report option contains 'X', then "At
  least one report must be selected." is shown and both option fields are
  locked.
- Given I mark "1. Details by School" with 'X' and leave the other option
  blank, then the details-by-school listing is requested and the selection is
  accepted.
- Given I mark "2. Summary By School, Exam Grade" with 'X' and leave the
  other option blank, then the summary by school and exam grade listing is
  requested and the selection is accepted.
- Given I mark both options with 'X', then both listings are requested (the
  source imposes no restriction on combining them).
- Given I answer the Excel download question with anything other than 'Y' or
  'N' (including blank), then "Please enter 'Y'-Yes or 'N'-No for download
  data." is shown and the answer field is locked.
- Given I answer 'Y' and my employee record has no e-mail address, then
  "You do not have email address in employee master." is shown; as coded the
  answer field is NOT locked and the run can still be accepted (the check is
  advisory -- see Known Gaps).
- Given I answer 'Y' and my employee record has an e-mail address, then the
  download flag is accepted and passed to the batch job (the e-mail delivery
  itself is produced by the batch program: Unable to determine from source
  code -- SPM154JQ not staged).

**Business Rules Covered:** BR-012 to BR-014 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen. "Report(s)
Include" at row 10, column 10; "(X)" at row 10, column 29; the details
option box at row 12, column 30 with the label "1. Details by School" at
column 32 (highlighted and locked while an option error is shown); the
summary option box at row 13, column 30 with the label "2. Summary By School,
Exam Grade" at column 32 (highlighted and locked while an option error is
shown). "To receive data in EXCEL format by- email Y/N ?" at row 15, columns
10 to 57; the answer field at row 15, column 58 (highlighted and locked
while a download error is shown).

---

## Epic 3: Scheduling

---

### US-005 | Optionally Schedule the Run for a Later Date and Time

**As a** authorized user,
**I want to** either run the listing now or schedule it for a later date and
time,
**so that** the report is produced at a time that suits the examination
process.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both the Run at Date and the Run at Time blank (their
  initial state), then no schedule validation runs and, on Accept, the job is
  submitted for immediate processing.
- Given I enter a Run at Time but leave the Run at Date blank, then
  "Invalid Run at Date entered." is shown and the date field is locked.
- Given I enter a Run at Date but leave the Run at Time at 0, then "Run at
  Time can only be 0 if the Run at Date is blank." is shown and the time
  field is locked.
- Given I enter a Run at Date that is not a real calendar date, then
  "Invalid Run at Date entered." is shown and the date field is locked; given
  the date is outside the allowed year range, then the message supplied by
  the shared year-range program is shown and the date field is locked.
- Given I enter a Run at Date earlier than today, then "Run at Date cannot be
  before Current Date." is shown and the date field is locked; today and
  later dates are accepted.
- Given I enter a Run at Time outside 00:00:00 to 23:59:59, or a minute or
  second component greater than 59, then "Invalid Run at Time entered." is
  shown and the time field is locked.
- Given the Run at Date is today and the Run at Time is strictly earlier than
  the current system time, then "Invalid Run at Time entered." is shown and
  the time field is locked; a time equal to the system time is accepted.

**Business Rules Covered:** BR-015 to BR-018 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen. "Run at
Date.......:" at row 18, column 10 with the date field at row 18, column 30
(day/month/year display) and the format hint "(DD/MM/YYYY)" at column 42
(highlighted and locked while a run-at-date error is shown); "Run at
Time.......:" at row 19, column 10 with the time field at row 19, column 30
(hh:mm:ss display) and the format hint "(HH:MM:SS)" at column 42
(highlighted and locked while a run-at-time error is shown).

---

## Epic 4: Accepting or Cancelling

---

### US-006 | Accept the Selection or Cancel the Run

**As a** authorized user,
**I want to** accept my selection to start the listing run, or return to
discard it,
**so that** I control whether and when the report job is submitted, and no
leftover temporary data remains if I change my mind.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept Selections),
  then a directly entered school (if any) is written into the private per-run
  work file, and the selections (report date as at, both report flags, the
  school flag 'Y' or 'N', the Excel download answer, and any schedule
  date/time) are handed to the controller for job submission.
- Given I press Cmd 07 while any validation is failing, then the screen
  re-displays the relevant error with the affected field(s) locked; Accept is
  processed only after a pass in which every check succeeds.
- Given I press Cmd 01 (Return) at any time, then the module closes, no job
  is submitted, and the controller deletes the private per-run work file
  member so no leftover temporary data remains.
- Given I press Cmd 02, then the multi-school selection opens (see US-002);
  on a plain Return there the per-run work file is cleared and the screen
  reverts to "(Blank = all authorised schools)".

**Business Rules Covered:** BR-002, BR-019 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Exam Receipt In Advance Listing -- selection screen. Command
labels at row 23: 'Cmd 01 = Return' at column 2, 'Cmd 02 = Multi School' at
column 26, 'Cmd 07 = Accept Selections' at column 54 (red). The error line
(red, high intensity) is at row 21; affected fields are shown in pink and
locked until the error is cleared.

---

## Epic 5: Job Submission

---

### US-007 | Have the Report Job Submitted and Announced Automatically

**As a** authorized user,
**I want to** the accepted selection to be turned into a batch job
automatically,
**so that** I do not need any further steps and I am informed that the job
has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program
SPM154JQ is not staged; report contents, layout, school scoping of an
unselected-schools run, and the Excel e-mail mechanism cannot be documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured job queue name from system option 8228 (via the shared
  option-lookup program) and submits the batch listing program SPM154JQ as
  job EXM_RIA on that queue, passing the report date as at, both report
  flags, the school flag, the name of my private per-run work file member,
  and the Excel download answer.
- Given I gave a Run at Date and Run at Time, then the job is scheduled to
  start at that date and time; given I did not (both fields blank), then the
  job is released to the job queue for immediate processing.
- Given the job is submitted (immediately or scheduled), then a confirmation
  message about the submitted job is displayed (shared job-queue message
  program, job reference 'EXM_RIA').
- Given the job runs, then it produces the details-by-school and/or summary
  exam receipt-in-advance listing(s) for the requested date and school scope,
  and, when requested, delivers the data in Excel format by e-mail: the
  report contents, layout, the actual school scope of an unselected-schools
  run, and the e-mail mechanism are all Unable to determine from source code
  (SPM154JQ not staged).
- Given the run ends (accept or cancel path), then all file overrides are
  cleared by the controller.

**Business Rules Covered:** BR-019 to BR-021 (Business Rules Wiki, section 4)

#### User Interface

None -- the submission happens after the screen closes; the user returns to
the menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch listing program not staged | SPM154JQ is not in staging: the report content, layout, the actual school scope of a "no school selected" run, and the Excel e-mail delivery mechanism cannot be documented. | US-007 |
| No in-program entry authorization | The staged CLP performs no access check (no SGM580/GETUSR/SGM527 at entry); entry protection depends entirely on the calling menu and object authority. Deviation from sibling listing modules (e.g. S651 gates with SGM580). | US-001 |
| Stale or mismatched message texts | Message 10 says "YYYYMM format" for a full DDMMYYYY date check; message 11 says ">= 01/5/2016" but the check rejects 01/05/2016 itself; message 04 ("Please use 'X' only") is defined but never used. | US-003, US-004 |
| E-mail check is advisory (not blocking) | When the Excel download is answered 'Y' but my employee record has no e-mail address, the message is shown but the answer field is not locked and the run can still be accepted; whether the batch job then delivers anything is not documented (SPM154JQ not staged). | US-004 |
| Stale direct-entry school can be re-submitted | After a Cmd 02 multi-select returns no selection, a previously typed school number is not cleared; on accept it is re-validated and written to the work file (school flag 'Y') even though the screen shows "(Blank = all authorised schools)". As-coded behaviour. | US-002, US-006 |
| Date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable. | US-001, US-005 |
| Screen text mismatch | The display-file screen text reads 'Event performance reporting selection screen' (likely copy text from a related module); the on-screen title is "Exam Receipt In Advance Listing". | US-001 |
| Pre-filled report date | The screen starts with today's date in Report Date As At and blank run-at date/time; the natural accept path is an immediate run. As-coded behaviour, reported as-is. | US-003, US-005 |
| Option 8228 undocumented | The job queue for the listing job comes from system option 8228; the option's description is not staged. | US-007 |

---

## Considerations for Modernisation

1. **Recover or rebuild SPM154JQ** (the batch report generator) so the
   end-to-end report behaviour -- content, layout, school scoping of an
   unselected-schools run, and the Excel e-mail delivery -- is known.
2. **Add or confirm an entry access check.** Sibling listing modules gate
   entry with SGM580; this module's staged CLP does not. Decide whether the
   menu + object authority is the intended control and document it, or add
   the standard check.
3. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native IBM i date/time handling.
4. **Decide whether the e-mail-address check should block the run** (as
   coded it is advisory only), and reword the stale report-date messages to
   match the coded checks.
5. **Clear the direct school field after a no-selection multi-select** so a
   stale school number cannot be silently re-submitted.
6. **Correct the display-file screen text** to match the module, and remove
   the unused PRINT attribute declaration.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing\SPM153FM.DSPF*

## 9A. Embedded ERD (Business View)

# Exam Receipt In Advance Listing

## Entity Relationship Diagram (Business View)

> **Module:** Exam Receipt In Advance Listing (SPM153CL / SPM153)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** MENUCTL, MENUPRF, TBLSTR, WRKDLC, SCHUAL (via SGM527/SST632), OPTIONS (read via MENU16), SYSEMP (via SGM670); SPM153FM (display file, not an entity)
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
| USER | (signed-in user; no file of the module's own -- resolved through MENUPRF) | User ID | Signed-in user; internal user number used in the in-program school authority checks and the e-mail check; submits one report job request per accept |
| USER_PREFERENCE | MENUPRF | MENPRF | Preference record keyed on the user id; supplies the user's internal user number (MENUSR) used in SGM527 authority checks and the SGM670 e-mail check |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record read once at start; the two same-named control lines fill the screen control lines |
| SCHOOL | TBLSTR | STRNUM | School/store master table; a directly entered school number must exist here, and the school name is displayed from it |
| SCHOOL_AUTHORITY | SCHUAL | SCHNUM + STRNUM | User + school access authority records; checked by SGM527 for a direct entry and inside SST632 for the multi-select list |
| SCHOOL_SELECTION | WRKDLC (per-run member) | WSTORE + WDEPT | The selected school number(s) for this run, written by the screen (direct entry) or by SST632 (multi-select) and handed to the batch job by member name; the only file this module writes |
| SYSTEM_OPTION | OPTIONS (read via MENU16) | Option number | Option 8228 names the job queue for the listing job |
| EMPLOYEE | SYSEMP (read via SGM670) | Unable to determine from source code (file definition not staged; SGM670 chains by company + staff number) | Employee master record; must contain an e-mail address when the Excel download is requested |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted selection: report date, details flag, summary flag, school flag, work file member name, download flag, schedule, job queue |
| EXAM_RECEIPT | Unable to determine from source code | Unable to determine from source code | The examination fee receipt-in-advance records that the batch job SPM154JQ lists for the requested date and school scope |

Note: the only data file this module writes is SCHOOL_SELECTION (the per-run
member of WRKDLC). No master file is updated.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| USER_PREFERENCE : "preference record chained at entry; supplies internal user number"
    USER ||--o| MENU_CONTROL : "menu control record chained at entry"
    USER ||--o| SCHOOL : "direct entry: school must exist and be authorized"
    USER ||--o{ SCHOOL_AUTHORITY : "user holds school access authority records"
    SCHOOL ||--o{ SCHOOL_AUTHORITY : "school appears on the authority records"
    USER ||--o{ SCHOOL_SELECTION : "selections written to the per-run work file member"
    SCHOOL ||--o{ SCHOOL_SELECTION : "selected school numbers are stored here"
    USER ||--o| EMPLOYEE : "employee record must hold the email address for Excel download"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accept"
    SCHOOL_SELECTION ||--o| REPORT_JOB_REQUEST : "per-run member name travels as a job parameter"
    REPORT_JOB_REQUEST ||--o{ EXAM_RECEIPT : "report date and school scope narrow the receipt records read"

    USER {
        string USER_ID PK
        numeric INTERNAL_USER_NO
    }

    USER_PREFERENCE {
        string USER_ID PK
        numeric INTERNAL_USER_NO
    }

    MENU_CONTROL {
        string CONTROL_LINE_1
        string CONTROL_LINE_2
    }

    SCHOOL {
        numeric SCHOOL_NO PK
        string SCHOOL_NAME
    }

    SCHOOL_AUTHORITY {
        numeric USER_NO PK
        numeric SCHOOL_NO PK
        numeric ACCESS_LEVEL
        string DEFAULT_FLAG
    }

    SCHOOL_SELECTION {
        numeric STORE_NO PK
        numeric DEPT_NO PK
        numeric TOTAL_CHARGES
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK
        string OPTION_VALUE
    }

    EMPLOYEE {
        numeric COMPANY_NO
        numeric STAFF_NO
        string EMAIL_ADDRESS
    }

    REPORT_JOB_REQUEST {
        string REPORT_DATE
        string DETAILS_FLAG
        string SUMMARY_FLAG
        string SCHOOL_FLAG
        string WORKFILE_MEMBER
        string DOWNLOAD_FLAG
        string SCHEDULE_DATE
        string SCHEDULE_TIME
        string JOB_QUEUE
    }

    EXAM_RECEIPT {
        string RECORD_LAYOUT
    }
```

The attributes of EXAM_RECEIPT are a placeholder: the physical file and its
layout are not staged, so no field names are claimed (see section 6). The
TOTAL_CHARGES attribute of SCHOOL_SELECTION is the only other WRKDLC field
besides the key that this module's file definition carries (a shared file --
see section 5, note 2); it is not written by this module.

## 3. Entity Definitions

### 3.1 USER (signed-in user; no file of the module's own)

The signed-in AS/400 user. There is no entry access check in the staged
source (no SGM580/GETUSR/SGM527 at entry); the user id is read from the
sign-on environment and chained into MENUPRF at start.

| Field | Type | Business meaning |
|---|---|---|
| USER_ID | char 10 | Signed-in AS/400 user ID (used as the MENUPRF key at start) |
| INTERNAL_USER_NO | numeric 5 0 | The user's internal user number (from MENUPRF); passed to SGM527 for school authority checks and to SGM670 for the e-mail check |

### 3.2 USER_PREFERENCE (MENUPRF)

User preference file, keyed on the user profile. Chained once at program
start by the user id; the internal user number is taken from the record (or
zero if there is no record). Available (CTLSRC); file definition staged
(MENUPRF.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| USER_ID (MENPRF) | char 10 | Key -- user profile (user id) |
| INTERNAL_USER_NO (MENUSR) | numeric 5 0 | User number used in the school authority and e-mail checks |
| (other fields: MENDEF, MENJBD, MENPRQ, MENUJQ, MENCMP) | as staged | Present in the staged file definition but not referenced by this module |

### 3.3 MENU_CONTROL (MENUCTL)

Menu control file. Read once at program start (open, conditional chain,
close); no MENUCTL field is referenced by name anywhere in the staged
program, except that the file's two same-named control lines (CTLCTR, CTLSCR)
are merged with the same-named display-file fields and fill the two screen
control lines. Available (CTLSRC); file definition staged (MENUCTL.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE_1 (CTLCTR) | char 40 | First screen control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | char 78 | Second screen control line (row 2) |
| (other fields, e.g. CTLNAM, CTLSHT, CTLUS1-5) | as staged | Present in the staged file definition but not referenced by this module |

### 3.4 SCHOOL (TBLSTR)

School/store master table. A directly entered school number must exist here;
on a hit the school name is displayed on the screen. The multi-select list
(SST632) instead lists from the school extension table TBLSTX (see 3.9 note).
Available (MMSRC/CTLSRC); file definition staged (TBLSTR.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| SCHOOL_NO (STRNUM) | numeric 3 0 | Key -- school/store number (the value the user types in the school field) |
| SCHOOL_NAME (STRNAM) | char | School name displayed next to the school field |
| (other fields) | as staged | Present in the staged file definition but not referenced by this module |

### 3.5 SCHOOL_AUTHORITY (SCHUAL)

User + school access authority records ("User Access Level Control"),
keyed on user number + store number. Consulted by the shared authority
program SGM527 (direct entry path) and inside SST632 (multi-select list).
Available; file definition staged (SCHUAL.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| USER_NO (SCHNUM) | numeric 5 0 | Key part 1 -- internal user number |
| SCHOOL_NO (STRNUM) | numeric 3 0 | Key part 2 -- store/school number |
| ACCESS_LEVEL (SCHALN) | numeric 1 0 | User access level for that school |
| DEFAULT_FLAG (SCHDFS) | char 1 | Default flag |

(SGM527 also consults the market/sales-plan and school-extension tables when
SCHUAL has no direct hit; those files are not part of this module's staged
source.)

### 3.6 SCHOOL_SELECTION (WRKDLC, per-run member)

The selected school number(s) for this run. WRKDLC is a shared work file
("Delivery Charge Work File"); the controller allocates a fresh member of it
before the screen opens and overrides the file to that member, so this run's
selections are private. The screen writes a directly entered school (one
record); SST632 writes one record per multi-selected school. The member name
is passed to the batch job on accept; on cancel the member is deleted.
Available; file definition staged (WRKDLC.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| STORE_NO (WSTORE) | numeric 3 0 | Key part 1 -- carries the selected school number in this module's use (column heading "Billing Store" in the shared definition) |
| DEPT_NO (WDEPT) | numeric 3 0 | Key part 2 -- second key field of the shared definition ("Billing Dept"); the staged module source sets only the store field for a direct entry (the department value is Unable to determine from source code) |
| TOTAL_CHARGES (WCHARG) | numeric 9 2 | Part of the shared file layout ("Total Charges"); not written by this module |
| (other fields: WCAMTD, WCAMTT, WCAMTO) | as staged | Part of the shared file layout; not written by this module |

### 3.7 SYSTEM_OPTION (OPTIONS, read via MENU16)

System options table, read via the shared option-lookup program MENU16
(staged in the SST930 module folder). File definition staged (OPTIONS.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| OPTION_NO | numeric | Option number; 8228 names the job queue for the listing job |
| OPTION_VALUE (CTLQAL) | char 10 | The value stored into the job-queue variable (in the staged OPTIONS definition this is the field labelled alarm-queue-name) |

The business meaning of option 8228 is maintained outside this module's
source.

### 3.8 EMPLOYEE (SYSEMP, read via SGM670)

Employee master record, consulted only when the Excel download is answered
'Y': the shared e-mail check (SGM670) finds the user's employee record (via
the company control record and the staff number from the user preference)
and returns whether an e-mail address is present. File definition NOT staged
(SYSEMP.pf not in staging); the fields below are those referenced in the
staged SGM670 source.

| Field | Type | Business meaning |
|---|---|---|
| COMPANY_NO | as used by SGM670 | Company key part for the lookup (from the company control record GLCNTL, staged) |
| STAFF_NO | as used by SGM670 | Staff number (from the user preference record) |
| EMAIL_ADDRESS (EMPMAL) | as used by SGM670 | Employee e-mail address; must be present for a 'Y' download answer |

### 3.9 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to the batch job
SPM154JQ (job EXM_RIA). No record is written to any data file (the school
selection itself lives in the per-run WORKFILE_MEMBER); the remaining values
travel as job parameters plus the job schedule attributes.

| Field | Type | Business meaning |
|---|---|---|
| REPORT_DATE | char 8 | The report date as at, in year-month-day form |
| DETAILS_FLAG | char 1 | "1. Details by School" listing requested (X) |
| SUMMARY_FLAG | char 1 | "2. Summary By School, Exam Grade" listing requested (X) |
| SCHOOL_FLAG | char 1 | 'Y' when school(s) are selected (direct entry or multi-select); 'N' when none |
| WORKFILE_MEMBER | char 10 | Name of the per-run WRKDLC member carrying the selected school number(s) |
| DOWNLOAD_FLAG | char 1 | 'Y' = deliver the data in Excel format by e-mail, 'N' = no |
| SCHEDULE_DATE | char 6 | Job start date (only when a schedule is given) |
| SCHEDULE_TIME | char 6 | Job start time (only when a schedule is given) |
| JOB_QUEUE | char 10 | Target job queue name (from option 8228) |

Note on the multi-select school source: SST632 lists its schools from the
school extension table TBLSTX (selectable indicator) -- TBLSTX.pf is not
staged, so TBLSTX is treated as Not found for this build.

### 3.10 EXAM_RECEIPT (physical file Unable to determine from source code)

The examination fee receipt-in-advance records that the batch job SPM154JQ
reads and lists for the requested report date and school scope. The physical
file is referenced only indirectly (by a program whose source is not staged),
so its name and layout are Unable to determine from source code. The single
diagram attribute RECORD_LAYOUT is a placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- USER_PREFERENCE | One-to-one | The preference record is chained once at start by the user id; its internal user number is used in the in-program authority and e-mail checks (zero if no record) |
| USER -- MENU_CONTROL | One-to-one (at entry) | The menu control record is read once when the screen program starts; its two same-named control lines populate the screen control lines |
| USER -- SCHOOL | One-to-one (at entry) | A directly entered school number must exist in the school master and be authorized for the user (SGM527); the school name is then displayed |
| USER -- SCHOOL_AUTHORITY | One-to-many | The user's school access authority records, consulted by SGM527 (direct entry) and by SST632 (multi-select list) |
| SCHOOL -- SCHOOL_AUTHORITY | One-to-many | Each school appears on the authority records of the users authorized for it |
| USER -- SCHOOL_SELECTION | One-to-many (per run) | The user's selection(s) for this run are written to the private per-run work file member by the screen (direct entry) or by SST632 (multi-select) |
| SCHOOL -- SCHOOL_SELECTION | One-to-many | Each selected school number is stored as a record of the per-run work file member |
| USER -- EMPLOYEE | One-to-one | The user's employee record must hold an e-mail address when the Excel download is answered 'Y' (checked via SGM670) |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| USER -- REPORT_JOB_REQUEST | One-to-many | Each Accept by the user creates one report job request carrying the selection and the schedule |
| SCHOOL_SELECTION -- REPORT_JOB_REQUEST | One-to-one | The per-run member name travels as a job parameter so the batch job reads exactly the schools selected for this run |
| REPORT_JOB_REQUEST -- EXAM_RECEIPT | One-to-many | The requested report date and school scope narrow the set of exam receipt-in-advance records the batch job reads and lists (the receipt file itself is not staged) |

## 5. Key Design Notes

1. **Request-and-submit module with a private per-run work file.** Unlike the
   sibling S651 (which writes no data file at all), this module creates a
   per-run member of the shared work file WRKDLC, overrides the file to it,
   writes the school selection(s) there, and hands the member name to the
   batch job. On cancel the member is deleted; all file overrides are cleared
   at the end of the controller.
2. **WRKDLC is a shared file, reused here.** The staged definition of WRKDLC
   is "Delivery Charge Work File" (key billing store + billing department,
   plus four charge fields). This module uses only the store key field to
   carry school numbers; the charge fields are part of the shared layout but
   are not written here.
3. **The batch job owns the data access.** All reading of exam receipt data
   happens in SPM154JQ, which is not staged; the EXAM_RECEIPT entity is shown
   as a logical consumer with an undetermined layout.
4. **Job queue target is external configuration.** The value of system option
   8228 (read via MENU16) determines the batch job queue; it is maintained
   outside this module's source.
5. **Authorization is in-program, not at entry.** There is no entry access
   check in the staged CLP; instead the module enforces school-level
   authorization in-program (SGM527 on a directly entered school; SST632's
   list pre-filtered to selectable, authorized schools). The internal user
   number comes from MENUPRF, not from an access-check return value.
6. **No foreign-key enforcement anywhere.** The preference chain, the school
   master chain, the authority checks, the option lookup, and the job
   submission are all unenforced lookups; all validation in the module is
   user-input validation on the screen.

## 6. Known Gaps and Migration Notes

- **SPM154JQ is not staged.** The physical exam receipt file, its layout, and
  the school scoping of a "no school selected" run cannot be documented; the
  EXAM_RECEIPT entity is therefore a placeholder (Unable to determine from
  source code).
- **SYSEMP.pf and TBLSTX.pf are not staged.** The employee master (used by
  SGM670 for the e-mail check) and the school extension table (used by
  SST632 for the multi-select list) have no staged file definitions; their
  fields are described only as referenced by the staged calling programs, and
  TBLSTX is treated as Not found for this build.
- **DATGET and DATCHG are staged as 3-line placeholders** (treated as Not
  found for this build); the system-date fetch/conversion behaviour they
  provide is inferred, not verifiable from staged source.
- **Staged file definitions:** MENUCTL.pf, MENUPRF.pf, TBLSTR.pf, WRKDLC.pf,
  SCHUAL.pf, OPTIONS.pf and GLCNTL.pf are staged in _SUBPROGRAMS;
  SPM153FM.DSPF is staged with this module. No other file definitions are
  involved in the staged source.
- **Menu control key:** the file is externally described and chained without
  any visible key field; the key used for the chain is Unable to determine
  from source code.
- **Migration notes:** on a modern platform this module becomes a thin
  request form plus a scheduled batch submission with a per-run selection
  context; the shared date utilities (DATGET, DATCHG, DATE10, DAT505, DAT506,
  DAT507, SGM525, IDATE) map directly to native date/time handling, the
  option-8228 job-queue lookup maps to a configuration setting, and the
  reused WRKDLC work file maps to a dedicated per-run selection table.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing); Business View v2 standard |

## 10. Validation Rules

All validations run in the interactive program on every screen pass; a
failure loads the message into the error line (row 21), sets the affected
field highlight/lock indicator, and re-displays the screen (GOTO START).
Indicator housekeeping per pass: after EXFMT the program blanks the error
line, SETOF 21/23, and zeroes indicators 25-32 (MOVEA '00000000' *IN,25);
indicator 21 is also cleared by SETOF 21. Accept is processed only after a
pass in which every check succeeds -- except the e-mail check (V9), which as
coded neither locks the field nor forces a re-display (observation O2).

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) |
|---|---|---|---|---|
| V1 | Directly entered school exists (indicator 22 off, school number not zero) | CHAIN TBLSTR by WTRNUM (failure indicator 99) | "School selected does not exist." (ERR 01) | School (21) |
| V2 | Directly entered school authorized for the user | CALL SGM527 (INUSR#, WTRNUM); result not 'Y' | "You are not authorised to access this school." (ERR 02) | School (21) |
| V3 | Report date as at entered | Zero test on WASDT | "Report date as at must not be blank !" (ERR 09) | Report date (26) |
| V4 | Report date after the 2016 cutoff | DAT507 conversion then ZASDT less-than-or-equal 20160501 test | "Report date as at must be >= 01/5/2016." (ERR 11; rejects 01/05/2016 itself -- observation O6) | Report date (26) |
| V5 | Report date a real calendar date | SGM525 on the day/month/year value | "Report date as at must be in YYYYMM format." (ERR 10; stale wording -- observation O7) | Report date (26) |
| V6 | Report date within allowed year range | DAT506 (supplies its own message into ERROR) | Utility-provided message | Report date (26) |
| V7 | At least one report option marked X | WREP1 not 'X' AND WREP2 not 'X' (error only when neither is X) | "At least one report must be selected." (ERR 03) | Both options (27, 28) |
| V8 | Download answer is Y or N | WDWNLD not 'Y' and not 'N' | "Please enter 'Y'-Yes or 'N'-No for download data." (ERR 12) | Download answer (29) |
| V9 | Download Y requires an e-mail address on the employee record | WDWNLD = 'Y': CALL SGM670; result not 'Y' | "You do not have email address in employee master." (ERR 13) | None -- message only, no lock, no re-display jump (advisory -- observation O2) |
| V10 | Run at Date blank while Run at Time entered | Zero test on WWRUND (schedule path) | "Invalid Run at Date entered." (ERR 05) | Run at Date (31) |
| V11 | Run at Date calendar validity | DAT505 conversion then IDATE (system format) | "Invalid Run at Date entered." (ERR 05) | Run at Date (31) |
| V12 | Run at Date year range | DAT506 | Utility-provided message | Run at Date (31) |
| V13 | Run at Date not before today | Century then date compare with system date (DATCHG-converted) | "Run at Date cannot be before Current Date." (ERR 06) | Run at Date (31) |
| V14 | Run at Time zero with Run at Date present | Zero test on WRUNTM | "Run at Time can only be 0 if the Run at Date is blank." (ERR 07) | Run at Time (32) |
| V15 | Run at Time range | Less-than 0 or greater-than 235959 test | "Invalid Run at Time entered." (ERR 08) | Run at Time (32) |
| V16 | Run at Time minutes component | WRUNTM divided by 100, quotient stored in a two-digit field so the high-order digits truncate -- the comparison against 59 therefore tests the minute component only (a time such as 123456 passes) | "Invalid Run at Time entered." (ERR 08) | Run at Time (32) |
| V17 | Run at Time seconds component | WRUNTM moved into a two-digit field (equivalent to the remainder modulo 100, i.e. the second component), compared against 59 | "Invalid Run at Time entered." (ERR 08) | Run at Time (32) |
| V18 | Same-day Run at Time not in the past | Schedule date equals today and time less than system time (TIME -> QTIME) | "Invalid Run at Time entered." (ERR 08) | Run at Time (32) |

Notes: the school checks (V1, V2) run only in direct-entry mode (indicator
22 off); in multi-selected mode the authority restriction is applied inside
SST632's school list. The schedule checks (V10 to V18) are skipped entirely
when both the Run at Date and the Run at Time are zero (immediate-run path).
Thirteen message-table entries are defined; twelve are used by active code
(ERR 04 "Please use 'X' only" is unused -- observation O8).

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | Sign-on user id (I-spec into the program status data area, columns 254-263); internal user number INUSR# (5 0) chained from MENUPRF (zero when no preference record) |
| Menu control record | MENUCTL record read at start; same-named CTLCTR/CTLSCR fields fill the screen control lines (observation O1) |
| School master record | TBLSTR record for a directly entered school (existence + name display) |
| School authority | Verified via SGM527 (direct entry) and inside SST632 (multi-select list) against SCHUAL-type authority data |
| School selection record | WRKDLC per-run member record (WSTORE = selected school number; WDEPT unchanged); written by WRTDTA (direct entry) or by SST632 (multi-select) |
| System option 8228 | OPTIONS row read via MENU16; value stored into the job-queue variable &RUNQ (observation O10) |
| Report request | Report date as at (numeric 8 0, returned as YYYYMMDD), Details flag (WREP1), Summary flag (WREP2), school flag (MTRNUM Y/N), download flag (WDWNLD Y/N) |
| Schedule request | Run at date (WWRUND, 8Y 0, blank at start) + run at time (WRUNTM, HHMMSS); the 6-digit schedule date parameter (WRUNDT) is zero unless a valid date was entered |
| Run outcome | Cancel code: 'CANCEL  ' = cancel, 'ACCEPT  ' = accept |
| Report job | Job EXM_RIA running SPM154JQ on the option-8228 job queue, with report date, both report flags, school flag, work file member name and download flag as parameters |

## 12. Database Analysis

This module reads four files directly and writes one (the per-run work file
member); additional files are reached through the called programs.

### 12.1 SPM153FM (display file)

Workstation display file (F-spec CF E WORKSTN), one record format SCRN1.
Also declares a PRINT attribute that no output specification in the staged
selection program references, plus KEEP and BLINK (observation O13).

### 12.2 MENUCTL (menu control file)

Input file, externally described (UC). OPEN, CHAIN (indicator condition 1,
failure indicator 99 not tested), CLOSE at program start (observation O1).
The file's same-named CTLCTR (40A) and CTLSCR (78A) fields are what fill the
two screen control lines. Available (CTLSRC); file definition staged
(MENUCTL.pf in _SUBPROGRAMS).

### 12.3 MENUPRF (user preference file)

Input file, keyed (K). CHAIN by the sign-on USERID at startup: on a hit the
internal user number MENUSR is moved into INUSR#; on a miss (indicator 97)
INUSR# is zeroed. The internal user number drives the SGM527 authority check
and (via SGM670) the e-mail lookup. Available (CTLSRC); file definition
staged (MENUPRF.pf in _SUBPROGRAMS).

### 12.4 TBLSTR (school master)

Input file, keyed (K). CHAIN by the directly entered school number in CHKSTR
(failure indicator 99 -> message 01); on a hit STRNAM is moved into the
school description field. Available (MMSRC/CTLSRC); file definition staged
(TBLSTR.pf in _SUBPROGRAMS).

### 12.5 WRKDLC (per-run work file)

Output file, keyed (K), append (A): UF E K A. The CLP allocates a fresh
member (MBRGET/ADDMBR) and overrides the file to it (OVRDBF) before the
program runs. WRTDTA chains by the entered school number (failure indicator
99 -> WRITER; on a hit the existing record is left unchanged). SST632 (called
from this program) writes one record per multi-selected school into the same
member and clears it on a plain Return. The member name travels to the batch
job as a parameter; on cancel the CLP deletes the member (ZAPMBR). The
staged definition is the shared "Delivery Charge Work File" (key WSTORE +
WDEPT plus charge fields); this module uses only the key fields
(observation O4).

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full entity relationship diagram and entity definitions are in section
9A (Embedded ERD), which is the complete standalone ERD embedded verbatim.

## 13. Data Flow

```
Menu
  |
  v
SPM153CL
  |  MBRGET -> &MBR1 (free member name)
  |  ADDMBR('WRKDLC' &MBR1)
  |  OVRDBF FILE(WRKDLC) MBR(&MBR1)
  |
  |  CALL SPM153 (&ASDT, &REP1, &REP2, &MTRNUM, &XRUNDT, &XRUNTM,
  |               &CANCOD, &DWNLDD)
  v
SPM153 (screen loop)
  |  reads:  SPM153FM (display), MENUCTL (chain at start - O1),
  |          MENUPRF (chain USERID -> INUSR#), TBLSTR (chain WTRNUM)
  |  writes: WRKDLC (per-run member: one record for a direct entry;
  |          SST632 writes the multi-selected schools)
  |  calls:  SST632 (Cmd 02), SGM527 (school authority),
  |          SGM670 (email presence, advisory)
  |          DATGET, DATCHG, DATE10, DAT507 (startup)
  |          DAT507, SGM525, DAT506 (report date checks)
  |          DAT505, IDATE, DAT506, DATCHG (schedule checks)
  |  returns: &CANCOD = 'CANCEL  ' / 'ACCEPT  ', &ASDT (YYYYMMDD),
  |           &REP1, &REP2, &MTRNUM (Y/N), &XRUNDT, &XRUNTM, &DWNLDD
  |
  v
SPM153CL (continued)
  |  &CANCOD = 'CANCEL  ' -> END1: ZAPMBR('WRKDLC  ' &MBR1)
  |  MENU16 option 8228 -> &RUNQ (from &CTLQAL)
  |  &ASDTC = char(&ASDT)
  |  &XRUNDT = 0 -> SBMJOB CMD(CALL PGM(SPM154JQ)
  |                   PARM(&ASDTC &REP1 &REP2 &MTRNUM &MBR1 &DWNLDD))
  |                 JOB(EXM_RIA) JOBQ(&RUNQ)                  (immediate)
  |  else        -> same SBMJOB + SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
  |  MSGJOBQ ('EXM_RIA  ' / 'EXM_RIA   ')
  |  END: DLTOVR FILE(*ALL)
  v
SPM154JQ (batch, not staged) -> exam receipt-in-advance listing(s)
                                 + optional Excel delivery by e-mail
```

## 14. User Interface Analysis

Screen SPM153FM (24 x 80, DSPSIZ 24 80 *DS3, CHGINPDFT CS, PRINT attribute
unused, KEEP, BLINK, MSGLOC(24); control functions CF01/CF02/CF07 defined).
DDS TEXT reads 'Event performance reporting selection screen' (mismatch --
observation O13); the on-screen title is "Exam Receipt In Advance Listing".

Layout:

| Row | Content |
|---|---|
| 1 | 'SPM153' label (col 3), control line (CTLCTR, 40A, reverse video, col 20), "Date:" (col 65) and the current system date with century (SCDATE, col 71, dd/mm/yyyy display) |
| 2 | Control line (CTLSCR, 78A, col 2; affected by indicator 22), title "Exam Receipt In Advance Listing" (reverse video, col 20), "Time:" (col 65) and the current system time (TIME, col 71) |
| 5 | "School.....:" (col 10), School number (3-digit numeric, Z edit, col 23), School description (40A, col 28: blank = all hint / school name / "Multi-selected") |
| 8 | "Report Date As At:" (col 10), Report date (8-digit numeric, dd/mm/yyyy display, col 30) |
| 10 | "Report(s) Include" (col 10), "(X)" (col 29) |
| 12 | Details option box (1 char, col 30) + "1. Details by School" (col 32) |
| 13 | Summary option box (1 char, col 30) + "2. Summary By School, Exam Grade" (col 32) |
| 15 | "To receive data in EXCEL format by- email Y/N ?" (cols 10-57), answer field (1 char, col 58) |
| 18 | "Run at Date.......:" (col 10), Run at Date (8-digit numeric, dd/mm/yyyy display, col 30), "(DD/MM/YYYY)" (col 42) |
| 19 | "Run at Time.......:" (col 10), Run at Time (6-digit numeric, hh:mm:ss display, col 30), "(HH:MM:SS)" (col 42) |
| 21 | Error message line (ERROR, 60A, high intensity, col 10) |
| 23 | "Cmd 01 = Return" (col 2) / "Cmd 02 = Multi School" (col 26) / "Cmd 07 = Accept Selections" (col 54) |

Fields and indicators:

| Field | Type | Mode | Highlight / lock indicator(s) |
|---|---|---|---|
| School number (WTRNUM) | 3Y 0 | Input (blank allowed) | 21 (reverse video + protected); 22 (display-only + protected in multi-selected mode); underlined when 22 off |
| School description (WTRNAM) | 40A | Output | pink; underlined when 22 off |
| Report date (WASDT) | 8Y 0 | Input | 26 |
| Details option (WREP1) | 1A | Input | 27 |
| Summary option (WREP2) | 1A | Input | 28 |
| Download answer (WDWNLD) | 1A | Input | 29 |
| Run at Date (WWRUND) | 8Y 0 | Input | 31 |
| Run at Time (WRUNTM) | 6Y 0 | Input | 32 |
| System date (SCDATE) | 8Y 0 | Output | row 1 |
| System time (TIME) | char | Output | row 2 |
| Title (TITLE) | 40A | Output | row 2, reverse video (set from TTL,1) |
| Error line (ERROR) | 60A | Output | row 21, high intensity, indicator 21 |
| Control lines (CTLCTR, CTLSCR) | 40A / 78A | Output | reverse video / affected by indicator 22; populated by the MENUCTL chain (observation O1) |

Key map:

| Key indicator | On-screen command | Program effect |
|---|---|---|
| KA | Cmd 01 Return | Cancel (cancel code 'CANCEL  ') |
| KB | Cmd 02 Multi School | Call SST632 multi-school selection |
| KG | Cmd 07 Accept Selections | Validate; on success EXSR WRTDTA and cancel code 'ACCEPT  ' |

## 15. Reports

| Item | Value |
|---|---|
| Report job name | EXM_RIA |
| Report program | SPM154JQ (source not staged) |
| Job queue | From system option 8228 (MENU16 lookup; the option-table field stored into the job-queue variable is the one labelled alarm-queue-name in the staged MENU16 source -- observation O10) |
| Timing | Immediate (run-at date zero) or scheduled (SCDDATE/SCDTIME) |
| Input parameters | Report date (char 8, YYYYMMDD), report flag 1 (char 1), report flag 2 (char 1), school flag (char 1, Y/N), per-run work file member name (char 8), download flag (char 1) |
| Formats requested | 1. Details by School and/or 2. Summary By School, Exam Grade (at least one; either or both) |
| School scope | Per-run WRKDLC member when the school flag is Y; when N, what the job actually covers is Unable to determine from source code |
| Excel delivery | Download flag Y requests data in Excel format by e-mail; mechanism Unable to determine from source code |
| Spool files / layout | Unable to determine from source code (SPM154JQ not staged) |

## 16. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| Menu (invokes SPM153CL) | Inbound | Entry point |
| Excel data file / e-mail attachment produced by SPM154JQ | Outbound (indirect) | Optional download delivery (not staged: Unable to determine from source code) |

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Direction | Purpose |
|---|---|---|---|
| MBRGET | SPM153CL | Outbound call | Obtain a free WRKDLC member name |
| ADDMBR | SPM153CL | Outbound call | Add the member to WRKDLC |
| SPM153 | SPM153CL | Outbound call | The interactive selection program |
| MENU16 | SPM153CL | Outbound call | Option 8228 lookup (job queue name) |
| SPM154JQ | SPM153CL (SBMJOB) | Outbound command | Submits the batch listing job (job EXM_RIA), immediate or scheduled |
| MSGJOBQ | SPM153CL | Outbound call | User notification that the job was queued |
| ZAPMBR | SPM153CL | Outbound call | Delete the per-run work file member on cancel |
| SST632 | SPM153 | Outbound call | Multi-school selection; writes the selection to the per-run work file |
| SGM527 | SPM153 | Outbound call | School access authority check (direct entry) |
| SGM670 | SPM153 | Outbound call | E-mail address presence check (advisory) |
| DATGET | SPM153 | Outbound call | System date fetch |
| DATCHG | SPM153 (x2) | Outbound call | Date format conversion (system form to YMD with century) |
| DATE10 | SPM153 | Outbound call | Century-inclusive screen date |
| DAT507 | SPM153 (x2) | Outbound call | Date format conversion (DMY to YMD) |
| SGM525 | SPM153 | Outbound call | Calendar date validity (report date) |
| DAT506 | SPM153 (x2) | Outbound call | Year-range check (supplies its own message) |
| DAT505 | SPM153 | Outbound call | 8-digit to 6-digit date conversion (schedule) |
| IDATE | SPM153 | Outbound call | Calendar date validity (schedule date) |

### 16.2 Display Files

| Display file | Used by | Purpose |
|---|---|---|
| SPM153FM | SPM153 | The single selection screen (SCRN1); declares an unused PRINT attribute (observation O13) |

No printer files are referenced by any staged member of this module (the
listing output is produced by the non-staged SPM154JQ).

## 17. Error Handling

- Screen-level: all user-entry errors are handled in the validation loop
  (section 10): message on the error line (row 21), affected field(s)
  locked, re-display. The single exception is the e-mail check (V9), which
  shows its message without a lock or re-display (observation O2). No
  message is spooled or logged by the interactive program.
- MENUCTL chain failure (indicator 99): no explicit handling in the active
  code; the program continues. Effect Unable to determine from source code
  (observation O1).
- MENUPRF chain failure (indicator 97): handled -- the internal user number
  is set to 0. With INUSR# = 0 the SGM527 authority check is passed a user
  number of 0 (an authority miss, message 02, is the expected outcome for a
  direct school entry; the multi-select list filter is SST632's own).
- TBLSTR / WRKDLC chain misses: handled (message 01 / WRITER).
- Job submission: the CLP does not test SBMJOB completion status; the
  MSGJOBQ call informs the user. The two MSGJOBQ calls pass slightly
  different job-reference strings ('EXM_RIA  ' on the scheduled path,
  'EXM_RIA   ' on the immediate path -- observation O11).
- Cancel path: the per-run work file member is deleted (ZAPMBR); all
  overrides are cleared (DLTOVR *ALL). Accept path: the member is kept and
  its name is passed to the batch job; overrides are still cleared (the
  batch job runs under its own job and re-establishes any needed override
  from the member-name parameter: internals Unable to determine from source
  code).
- No error recovery or retry logic exists in the staged source.

## 18. Security

- CL wrapper: there is NO program-access call in the staged CLP (no SGM580,
  no GETUSR, no SGM527 at entry). Access is enforced by the calling menu and
  by IBM i object authority on the programs and files. This is a deviation
  from sibling listing modules (e.g. S651 SPM798CL gates entry with SGM580)
  and is flagged as a business risk (observation O12).
- In-program school authorization (active code): a directly entered school
  must exist in TBLSTR and must pass SGM527 (internal user number + school
  number). The multi-school selection (SST632) lists only schools with the
  selectable indicator for which the user has authority (SGM527 is called
  inside SST632).
- E-mail check: SGM670 verifies an e-mail address on the user's employee
  record when the Excel download is answered 'Y'; the check is advisory
  (message only -- observation O2).
- Data sensitivity: the listing covers examination fee receipt (financial)
  data. The scope of a run with no school selected, and of the Excel e-mail
  delivery, is enforced (if at all) in the batch program SPM154JQ, whose
  source is not staged: Unable to determine from source code. Flagged as a
  business risk in the embedded Business Rules wiki (section 8, section 11)
  and in the User Stories (section 9, Known Gaps).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M["Menu"] --> CL["SPM153CL (CL entry)"]
    CL --> S1["MBRGET + ADDMBR + OVRDBF (per-run WRKDLC member)"]
    CL --> R["SPM153 (interactive RPG)"]
    R --> R1["OPEN / CHAIN / CLOSE MENUCTL (chain result unused - O1)"]
    R --> R2["INIT: MENUPRF chain, DATGET, DATCHG, DATE10, DAT507"]
    R --> R3["Cmd 02: SST632 (multi-school select, writes WRKDLC)"]
    R --> R4["CHKSTR: TBLSTR chain, SGM527 (school authority)"]
    R --> R5["VALIDATE: DAT507, SGM525, DAT506 (report date)"]
    R --> R6["VALIDATE: SGM670 (email check, advisory)"]
    R --> R7["VALIDATE: DAT505, IDATE, DAT506, DATCHG (schedule)"]
    R --> R8["WRTDTA: WRKDLC chain + write (direct entry)"]
    CL --> S3["MENU16 (option 8228 to job queue)"]
    CL --> S4["SBMJOB: SPM154JQ (job EXM_RIA, immediate or scheduled)"]
    CL --> S5["MSGJOBQ (user notification)"]
    CL --> S6["ZAPMBR (delete member on cancel) + DLTOVR *ALL"]
```

Hierarchy table:

| Level | Program | Called by | Purpose |
|---|---|---|---|
| 0 | SPM153CL | Menu | Entry / orchestration |
| 1 | MBRGET | SPM153CL | Free member name |
| 1 | ADDMBR | SPM153CL | Add member to WRKDLC |
| 1 | SPM153 | SPM153CL | Selection screen |
| 1 | MENU16 | SPM153CL | Option 8228 lookup |
| 1 | SPM154JQ | SPM153CL (SBMJOB, job) | Batch listing (not staged) |
| 1 | MSGJOBQ | SPM153CL | Job-queued notification |
| 1 | ZAPMBR | SPM153CL | Delete member on cancel |
| 2 | SST632 | SPM153 | Multi-school selection |
| 2 | SGM527 | SPM153 | School authority check |
| 2 | SGM670 | SPM153 | E-mail presence check |
| 2 | DATGET | SPM153 | System date (staged placeholder) |
| 2 | DATCHG (x2) | SPM153 | Date conversion (staged placeholder) |
| 2 | DATE10 | SPM153 | Screen date with century |
| 2 | DAT507 (x2) | SPM153 | Date format conversion |
| 2 | SGM525 | SPM153 | Calendar date validity |
| 2 | DAT506 (x2) | SPM153 | Year-range check |
| 2 | DAT505 | SPM153 | 8-digit to 6-digit date |
| 2 | IDATE | SPM153 | Calendar date validity |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M["Menu (invocation)"] --> CL["SPM153CL (CL wrapper)"]
    CL --> W["WRKDLC (per-run member: MBRGET, ADDMBR, OVRDBF, ZAPMBR)"]
    CL --> R["SPM153 (interactive RPG)"]
    CL --> U1["MENU16 (option 8228)"]
    CL --> U2["MSGJOBQ (notification)"]
    CL --> J["SBMJOB: SPM154JQ (batch listing, not staged)"]
    R --> F1["SPM153FM (display screen)"]
    R --> F2["MENUCTL (control record)"]
    R --> F3["MENUPRF (internal user number)"]
    R --> F4["TBLSTR (school master)"]
    R --> F5["WRKDLC (school selection records)"]
    R --> U3["SST632 (multi-school select)"]
    R --> U4["SGM527 (school authority), SGM670 (email check)"]
    R --> U5["Date utilities: DATGET, DATCHG, DATE10, DAT505, DAT506, DAT507, SGM525, IDATE"]
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SPM153FM) with three processed key
  commands (Cmd 01 Return, Cmd 02 Multi School, Cmd 07 Accept Selections).
- Application logic: a validated screen loop (SPM153) with three
  subroutines (INIT, CHKSTR, WRTDTA) that converts user input into a
  normalized run request (report date, two report flags, school flag,
  download flag, schedule, outcome code) plus work-file records.
- Orchestration: the CL wrapper owns the work-file member lifecycle
  (allocate/override/delete), job queue resolution (option 8228 via MENU16),
  job submission (immediate or scheduled), and the user notification
  (MSGJOBQ). There is no access gate in the wrapper (observation O12).
- Batch: the listing is produced asynchronously by SPM154JQ in job EXM_RIA
  (not staged); the school selection reaches it through the per-run WRKDLC
  member named in the parameter list.
- Lookup services: shared date utilities provide the screen header date/time
  and all date validation; MENUCTL provides the screen control lines;
  MENUPRF provides the internal user number; SST632/SGM527/SGM670 provide
  school-selection, authority, and e-mail services.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5.2 (also embedded Business Rules wiki section 5) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and Section 12.6 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

### 23.1 Code Complexity

- The interactive program is a single screen loop (408 staged lines, 116 of
  them full-line '*' comments, 0 '-' commented-out lines) with three
  subroutines (INIT, CHKSTR, WRTDTA), five validation groups (school, report
  date, report options, download answer, schedule) and three exit keys.
  Moderate complexity -- higher than the sibling S651 because of the
  school-selection paths and the work-file write.
- The CL wrapper follows the SPM listing-module pattern (MENU16 option 8228,
  SBMJOB immediate/scheduled, MSGJOBQ) plus the full work-file member
  lifecycle (MBRGET/ADDMBR/OVRDBF/ZAPMBR/DLTOVR), but WITHOUT the SGM580
  access gate that sibling modules run first (observation O12).

### 23.2 Notable Patterns

- O1 (MENUCTL chain populates the screen control lines): the menu-control
  file is OPENed, CHAINed under the indicator condition 1 with failure
  indicator 99 (not tested), and CLOSEd at start. The staged file definition
  (MENUCTL.pf) carries fields CTLCTR (40A) and CTLSCR (78A); the display
  file defines output fields with the same names and sizes (CTLCTR row 1,
  CTLSCR row 2). In OPM, same-named fields of program files are merged into
  one program field, so this chain is what fills the two screen control
  lines; no other field of the chained record is referenced.
- O2 (e-mail check is advisory): in the WDWNLD = 'Y' branch, when SGM670
  returns a result that is not 'Y' the program only loads message 13 into
  the error line -- there is NO SETON of the field-lock indicator and NO
  GOTO START. Validation therefore continues and, if Cmd 07 was pressed,
  the run is still accepted with download flag 'Y'. Recorded exactly as the
  source reads.
- O3 (stale direct-entry school can be re-submitted): when Cmd 02 returns
  with no selection, the program sets indicator 22 off, shows "(Blank = all
  authorised schools)" and sets the school flag to 'N', but does NOT clear
  the previously typed school number (WTRNUM). CHKSTR then re-validates the
  stale number, and WRTDTA on accept re-sets the school flag to 'Y' and
  writes the stale school to the work file. As-coded behaviour.
- O4 (shared work file reused; write on miss only): WRKDLC's staged
  definition is the "Delivery Charge Work File" (key WSTORE + WDEPT plus
  four charge fields); this module carries school numbers in the key field
  only. WRTDTA chains the key and writes only on a miss (indicator 99), so
  an existing record on the key is left unchanged.
- O5 (report date pre-filled with today; schedule blank): INIT sets the
  screen Report Date field from the century-inclusive system date and leaves
  both run-at fields zero, so the natural accept path is an immediate run.
  This is the inverse of sibling S651, where the schedule date is
  pre-filled. As-coded behaviour.
- O6 (2016 cutoff is exclusive): the converted report date is tested
  "less than or equal 20160501", so 01/05/2016 itself is rejected even
  though message 11 reads ">= 01/5/2016"; the earliest accepted date is
  02/05/2016. The H-spec note ("Report is NOT AVAILABLE Before 1/5/2016")
  suggests the intent may have been to reject dates strictly before
  01/05/2016. Recorded exactly as coded.
- O7 (stale date-format message wording): message 10 ("Report date as at
  must be in YYYYMM format.") is shown for failures of the full day/month/
  year calendar check (SGM525) and year-range check; the source comment on
  the block reads "In valid DDMMYYYY format". Reported as found.
- O8 (report-option rule and unused message): the option check is
  "WREP1 not 'X' AND WREP2 not 'X'", i.e. at least one option must be X
  (either or both is accepted) -- matching message 03. There is no check
  restricting the option fields to 'X' only, and message 04 ("Please use 'X'
  only") is defined in the ERR table but never referenced by active code.
- O9 (sequence-area change markers; commented-out blocks): the staged
  SPM153.RPG has 0 lines with '-' in column 7; 116 lines have '*' in column
  7 (header documentation, inline C* comments, and two genuinely
  commented-out blocks: the old all-schools write loop, lines 291-307, and
  the old CHAINSCHUAL variant plus a nested IF, lines 322 and 338-341).
  Non-printable change markers appear in the sequence-number area (columns
  1-5) on ACTIVE lines: '19085' (line 35 PLIST download parameter; lines
  132/137/139 download validation branch), '|' (lines 133-136, 140-146,
  319-321, 332-337, 342-344), '--' (line 345), 'tlh--' (lines 287, 291),
  '04046' (lines 288, 292, 358), '11012'/'12012' (lines 318, 322, 332,
  338-341). Per the column-7 rule these are change markers on ACTIVE code,
  not comment markers. The CLP uses /* */ block comments and /**** divider
  lines only; its line 45 (/* GOTO INTERACT */) is commented out.
- O10 (option 8228 mapping): the CLP comment says option 8228 is used to
  "determine the Name of the JOBQ"; the staged MENU16 source stores the
  option-table field labelled alarm-queue-name into the value variable
  (&CTLQAL, char 10), which is then moved to &RUNQ (char 8). The resulting
  physical job queue depends on the MENU16 option-table layout (Unable to
  determine from source code).
- O11 (MSGJOBQ reference strings differ): the scheduled path calls
  "CALL MSGJOBQ 'EXM_RIA  '" (two trailing spaces) and the immediate path
  calls "CALL PGM(MSGJOBQ) PARM('EXM_RIA   ')" (three trailing spaces).
  Recorded as written.
- O12 (no entry access check): the CLP contains no access-check call at all
  (contrast the sibling S651 SPM798CL: SGM580 with 'SCH'/level 1/'SPM798'
  before the screen). Whether this is intentional (menu + object authority
  deemed sufficient) is Unable to determine from source code.
- O13 (display-file oddities): the DDS TEXT reads 'Event performance
  reporting selection screen' (likely copy text from a related module); the
  file declares a PRINT attribute that no output specification uses; KEEP
  and BLINK are set; MSGLOC(24) places the message line at row 24.
- O14 (staged file column shift): the staged SPM153.RPG reads as if one
  leading column was dropped relative to standard fixed format: the format
  character (C/F/E/H/I) sits in the 6th staged column and the first
  operation/comment column in the 7th. All logic in this document was
  traced on the staged text as it reads; in the true fixed format the line
  meanings are unchanged.

### 23.3 Missing Documentation

- SPM154JQ: no staged source; report content, layout, data files, school
  scoping of an unselected-schools run, and the Excel e-mail mechanism are
  undocumented (Unable to determine from source code).
- DATGET / DATCHG: staged only as 3-line placeholders; treated as Not found
  for this build (behaviour inferred from standard usage).
- SYSEMP.pf and TBLSTX.pf: file definitions not staged (used indirectly via
  SGM670 and SST632/SGM527).
- Option 8228: description not staged.
- MENUCTL chain key: the file is externally described; the key used for the
  entry chain is not visible in the staged source.

### 23.4 Commented-out / removed code

Column-7 audit of SPM153.RPG: 0 lines have '-' in column 7; 116 lines have
'*' in column 7. Of those, all but two groups are documentation (program
header, inline comments); the commented-out CODE blocks are: (1) lines
291-307, the old WRTDTA variant that, when no school was selected, walked
the whole school master (TBLSTR), checked each school against SCHUAL and
wrote every authorized school into WRKDLC (change markers tlh--/04046) --
replaced by the current single-school write plus the 'N' flag; (2) line 322
(a nested IF in CHKSTR) and lines 338-341 (the old direct CHAINSCHUAL
authority variant, change markers 11012/12012) -- replaced by the SGM527
call; and (3) line 128 (C* MOVE *BLANKS ERROR, a stray reset). The CLP's
commented-out line 45 (/* GOTO INTERACT */) suggests an earlier interactive
submission variant. Modification history for these removals is otherwise not
documented in the source headers.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| MENUCTL | SPM153 | Control record read at start (fills screen control lines - O1) | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| MENUPRF | SPM153 | Internal user number (chain by user id at start) | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| TBLSTR | SPM153 | School master: existence check and name display (direct entry) | Available (MMSRC/CTLSRC); file definition staged (TBLSTR.pf in _SUBPROGRAMS) |
| WRKDLC | SPM153, SST632 (member allocated by SPM153CL) | Per-run school selection work file handed to the batch job | Available; file definition staged (WRKDLC.pf in _SUBPROGRAMS) |
| SCHUAL | SGM527, SST632 (called by SPM153) | School access authority (one reference in SPM153's own source is commented out - see 23.4) | Available; file definition staged (SCHUAL.pf in _SUBPROGRAMS) |
| OPTIONS | MENU16 (called by SPM153CL) | Option 8228 = job queue name | Available (CTLSRC); file definition staged (OPTIONS.pf in _SUBPROGRAMS) |
| SYSEMP | SGM670 (called by SPM153) | Employee master (e-mail address check) | Not found (file definition not staged) |
| GLCNTL | SGM670 (called by SPM153) | Company control record (company number for the employee lookup) | Available; file definition staged (GLCNTL.pf in _SUBPROGRAMS) |
| TBLSTX | SST632, SGM527 (called by SPM153) | School extension table (selectable-school indicator) | Not found (file definition not staged) |

### A.2 Programs

| Program | Used by | Purpose | Availability |
|---|---|---|---|
| SPM153 | SPM153CL | Interactive selection program | Available (SCSRC) - this module, staged |
| SPM153CL | Menu | CL wrapper (work file lifecycle, job submission) | Available (SCSRC) - this module, staged |
| SPM154JQ | SPM153CL (SBMJOB) | Batch exam receipt-in-advance listing job (EXM_RIA) | Not found |
| MBRGET | SPM153CL | Free work file member name | Available (staged, _SUBPROGRAMS - real content) |
| ADDMBR | SPM153CL | Add member to WRKDLC | Available (staged, _SUBPROGRAMS - real content) |
| ZAPMBR | SPM153CL | Delete member on cancel | Available (staged, _SUBPROGRAMS - real content) |
| MENU16 | SPM153CL | Option 8228 lookup (job queue) | Available (staged, SST930 module folder - real content) |
| MSGJOBQ | SPM153CL | User job-queue notification | Available (CTLSRC) |
| SST632 | SPM153 | Multi-school selection (writes WRKDLC) | Available (staged, _SUBPROGRAMS - real content) |
| SGM527 | SPM153 | School authority check | Available (staged, _SUBPROGRAMS - real content) |
| SGM670 | SPM153 | E-mail presence check | Available (staged, _SUBPROGRAMS - real content) |
| DATGET | SPM153 | System date fetch | Not found (staged copy is a 3-line placeholder) |
| DATCHG | SPM153 (x2) | Date format conversion | Not found (staged copy is a 3-line placeholder) |
| DATE10 | SPM153 | Century-inclusive screen date | Available (CTLSRC; staged with real content) |
| DAT507 | SPM153 (x2) | Date format conversion | Available (CTLSRC; staged with real content) |
| SGM525 | SPM153 | Calendar date validity check | Available (staged, _SUBPROGRAMS - real content) |
| DAT506 | SPM153 (x2) | Year-range check | Available (staged with real content) |
| DAT505 | SPM153 | 8-digit to 6-digit date conversion | Available (staged with real content) |
| IDATE | SPM153 | Calendar date validity | Available (staged with real content) |

### A.3 Display Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM153FM | SPM153 | Selection screen (unused PRINT portion - O13) | Available (SCSRC) - this module, staged |

### A.4 Printer Files

None referenced by any staged member of this module. The listing output is
produced by SPM154JQ, which is not staged: its printer file(s) are
Unable to determine from source code.

### A.5 Summary

- Staged and available: SPM153CL, SPM153, SPM153FM (this module); MBRGET,
  ADDMBR, ZAPMBR, SST632, SGM527, SGM670, DATE10, DAT507, SGM525, DAT505,
  DAT506, IDATE, MENU16 (staged, SST930 folder); file definitions MENUCTL,
  MENUPRF, TBLSTR, WRKDLC, SCHUAL, OPTIONS, GLCNTL; MSGJOBQ (CTLSRC).
- Not found: SPM154JQ (batch listing job), DATGET (3-line placeholder),
  DATCHG (3-line placeholder), SYSEMP.pf (file definition), TBLSTX.pf (file
  definition).

Not-found programs for this module: **SPM154JQ** (the batch listing
program), **DATGET** and **DATCHG** (staged only as 3-line placeholders;
treated as Not found per the batch missing-source rule). Not-found file
definitions: **SYSEMP**, **TBLSTX**.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM153CL.CLP | 76 | 01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing\SPM153CL.CLP |
| SPM153.RPG | 408 | 01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing\SPM153.RPG |
| SPM153FM.DSPF | 109 | 01_SOURCE_FILE\SPM153CL_Exam_Receipt_In_Advance_Listing\SPM153FM.DSPF |

Note: the full text of each file is in the staged source folder listed
above; it is not reproduced in this document. Non-printable bytes in the
sequence-number area (columns 1-5) of the staged RPG are shown as '?' when
viewed in editors; see observation O9 and O14.

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) + S401-S450 shared standard (sections 1-8) + S601-S765 batch rules (sections 9-11); markdown-only build (no images, no docx) |

## Appendix D: Program Call Matrix

### D.1 Calls made by SPM153CL

| Call target | Type | Purpose | Where staged |
|---|---|---|---|
| MBRGET | CALL | Free WRKDLC member name | _SUBPROGRAMS (real content) |
| ADDMBR | CALL | Add member to WRKDLC | _SUBPROGRAMS (real content) |
| OVRDBF | command | Override WRKDLC to the per-run member | system command |
| SPM153 | CALL | Interactive selection program | this module |
| MENU16 | CALL | Option 8228 lookup (job queue) | SST930 module folder (MENU16.rpg, real content) |
| SPM154JQ | SBMJOB (job EXM_RIA) | Batch listing, immediate or scheduled | Not found |
| MSGJOBQ | CALL (x2) | Job-queued notification | CTLSRC (known-available utility) |
| ZAPMBR | CALL | Delete per-run member on cancel | _SUBPROGRAMS (real content) |
| DLTOVR *ALL | command | Clear all file overrides at end | system command |
| CHGVAR / IF / GOTO | command | Variable conversions and branching only | system command |

### D.2 Calls made by SPM153 (RPG CALLs)

| Call target | Count | Purpose | Where staged |
|---|---|---|---|
| SST632 | 1 | Multi-school selection (Cmd 02) | _SUBPROGRAMS (real content) |
| SGM527 | 1 | School authority check (direct entry) | _SUBPROGRAMS (real content) |
| SGM670 | 1 | E-mail presence check (advisory) | _SUBPROGRAMS (real content) |
| DATGET | 1 | System date fetch | Not found (3-line placeholder) |
| DATCHG | 2 | System date to YMD; schedule date to century + YMD | Not found (3-line placeholder) |
| DATE10 | 1 | Screen date with century | _SUBPROGRAMS (real content) |
| DAT507 | 2 | Screen date to DMY; report date DMY to YMD | _SUBPROGRAMS (real content) |
| SGM525 | 1 | Report date calendar validity | _SUBPROGRAMS (real content) |
| DAT506 | 2 | Report date year range; schedule date year range | _SUBPROGRAMS (real content) |
| DAT505 | 1 | Schedule date 8-digit to 6-digit | _SUBPROGRAMS (real content) |
| IDATE | 1 | Schedule date calendar validity | _SUBPROGRAMS (real content) |

### D.3 File access by SPM153

| File | Access | Where |
|---|---|---|
| SPM153FM | Workstation display (EXFMT SCRN1) | screen loop |
| MENUCTL | OPEN, conditional CHAIN (failure indicator 99 not tested), CLOSE | startup (observation O1) |
| MENUPRF | CHAIN by sign-on USERID (failure indicator 97 -> INUSR# = 0) | startup |
| TBLSTR | CHAIN by WTRNUM (failure indicator 99 -> message 01) | CHKSTR subroutine |
| WRKDLC | CHAIN by WTRNUM (failure indicator 99 -> WRITER) | WRTDTA subroutine (member overridden by SPM153CL) |
