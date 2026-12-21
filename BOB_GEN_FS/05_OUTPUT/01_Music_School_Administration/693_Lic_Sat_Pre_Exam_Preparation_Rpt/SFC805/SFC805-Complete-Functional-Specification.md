# SFC805 -- Lic/Sat Pre-Exam Preparation Rpt

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S693 |
| Menu name | Lic/Sat Pre-Exam Preparation Rpt |
| Entry program (CLP) | SFC805CL |
| Interactive program | SFC805 |
| Display file | SFC805FM |
| Batch job program | SFC805JQ -- submitted by SBMJOB after accept (job name SFC805JQ); not staged, so the report content is Unable to determine from source code |
| Source staged folder | 01_SOURCE_FILE\SFC805CL_LicSat_PreExam_Preparation_Rpt |
| Document date | 2026-12-21 |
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

This module implements the "Lic/Sat Pre-Exam Preparation Rpt" menu option
(S693): an authorized school user chooses the criteria for the Licensee/
Satellite (franchise) pre-exam preparation report -- an exam centre (optional,
blank = all), an examination period (YYYYMM), an examination code, and which
of the two summary reports to print (by examination candidates and/or by
teaching teachers) -- and, on accept, a batch job is submitted to generate the
report.

On the screen (SFC805) the user:

- sees the examination period (six digits, YYYYMM, mandatory) and can edit it;
- optionally chooses an exam centre (a licensee/satellite school) by keying it
  or with Cmd 02 (Srch Store, via the school-enquiry program SFC667); leaving
  it blank means the report covers all exam centres;
- chooses an examination code by keying it or with Cmd 03 (Srch Exam Code, via
  the exam-code selection program SXM505); this is mandatory;
- marks with X the summary report(s) to print: "Summary Report By Examination
  Candidates" and/or "Summary Report By Teaching Teachers" (at least one);
- accepts with Cmd 07 (which returns the chosen report type: 1, 2 or 3) or
  cancels with Cmd 01.

The CL wrapper (SFC805CL) first performs the program access check via SGM580
with user group 'SCH', minimum access level 1 and PRGNM = 'SFC805' -- the
program's own name; there is no cross-naming quirk in this CLP. On a cancel
code other than 'OK' it ends silently without showing any screen. On an accept
return from the screen (an outcome other than 'KA'), the controller resolves
the job queue configured for the menu (option 8228 via the menu-option program
MENU16), submits the batch job SFC805JQ to that job queue with the institution,
exam centre, period, exam number and report type as parameters, and then calls
the shared job-queue announcer MSGJOBQ for 'SFC805JQ'. The report itself is
produced by SFC805JQ, whose source is not staged: its filters, layout and spool
behaviour are Unable to determine from source code. The module writes no master
data file from the staged members; the only staged side effect is the batch-job
submission.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SFC805CL.CLP | 72 | 01_SOURCE_FILE\SFC805CL_LicSat_PreExam_Preparation_Rpt\SFC805CL.CLP |
| SFC805.RPG | 286 | 01_SOURCE_FILE\SFC805CL_LicSat_PreExam_Preparation_Rpt\SFC805.RPG |
| SFC805FM.DSPF | 97 | 01_SOURCE_FILE\SFC805CL_LicSat_PreExam_Preparation_Rpt\SFC805FM.DSPF |

Companion batch job SFC805JQ: Not found (no staged source anywhere in
01_SOURCE_FILE). The exam-code search program SXM505: Not found. The
school-enquiry program SFC667: Available (staged in
SFC667CL_LicensesSatellite_School_Enquiry). The menu-option program MENU16:
Available (staged in SST930_Print_Student_IU_Transaction).

Staged-file byte note: the staged SFC805.RPG contains 26 non-ASCII bytes
(invalid high bytes in the sequence-number area, columns 2 and 5 of 26 lines --
legacy SEU change markers, so the affected lines remain active code, not
comments; ground truth verified: 286 lines, 64 column-7 '*' comment lines, 0
column-7 '-' lines). Those bytes have been replaced with '~' in the Appendix B
listing to keep this document ASCII-only; they are the only deviation from the
raw staged bytes. The staged CLP and DSPF are byte-clean ASCII.

### 1.2 Scope

In scope: the CL wrapper, the interactive selection program, the display file,
the validation logic, and the batch-job submission wiring, all as traceable
from the staged source. Out of scope (marked "Unable to determine from source
code" where relevant): the batch report generator SFC805JQ (report filters,
layout, spool), the exam-code search screen SXM505, SGM580's on-screen failure
presentation, and the internal layouts of the unstaged files SFCMST, SFRUAL,
SXMEAPL2 and SGMEXML1.

## 2. Program Overview

### 2.1 SFC805CL.CLP (CL wrapper, 72 lines)

| Attribute | Value |
|---|---|
| Function | Access gate; run the selection program; on accept resolve the job queue, submit the batch job SFC805JQ and announce its queue status |
| Type | CL program (OPM) |
| Authorization | SGM580 with PARM('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, &PRGNM='SFC805', &CANCOD, &STRNUM, &SPELVL); ends if &CANCOD not 'OK'. &PRGNM carries the program's own name -- no cross-naming quirk |
| Files | none directly |
| Commands/programs | RTVUSRPRF, CALL SGM580, CALL SFC805, IF/GOTO, CHGVAR (x5), CALL MENU16, SBMJOB (CALL SFC805JQ), CALL MSGJOBQ |

Declared variables: &FLAG (char 1), &INCNTR (dec 8, value 0), &MINLVL (1 0,
value 1), &NAME (char 30), &INNBR (5 0, value 0), &INNBRC (char 5), &CMD (char
1), &STRNUM (3 0), &EXMNUM (6 0), &EXMC (char 6), &STRC (char 3), &PERIOD (6
0), &PERC (char 6), &TYPE (char 1), &KEY1 (char 2), &SPELVL (1 0), &ASUSR
(char 10), &PRGNM (char 8, value 'SFC805'), &USRLVL (1 0), &CANCOD (char 2),
&JOBQ (char 10), &CTLQS (4 0), &CTLQDS (char 60), &CTLQST (char 1), &CTLQNV
(10 3), &CTLQED (char 1), &CTLQAL (char 10).

Flow: retrieve the signed-in user (RTVUSRPRF into &ASUSR); SGM580 access check,
GOTO END unless &CANCOD = 'OK'; CALL SFC805 PARM(&INNBR &STRNUM &PERIOD
&EXMNUM &TYPE &KEY1) -- the screen returns the institution, the chosen exam
centre, the period, the exam number, the report type (1/2/3) and the outcome
marker (&KEY1). IF &KEY1 = 'KA' (the user returned with Cmd 01) GOTO END -- no
job is submitted. Otherwise: CHGVAR &CTLQS VALUE(8228); CALL MENU16
PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL) -- the menu-option
program returns the option's value into &CTLQAL (the job queue name); CHGVAR
&JOBQ VALUE(&CTLQAL). Then the numeric selection values are converted to their
character forms (&PERC from &PERIOD, &STRC from &STRNUM, &EXMC from &EXMNUM,
&INNBRC from &INNBR). Finally SBMJOB CMD(CALL PGM(SFC805JQ)
PARM(&INNBRC &STRC &PERC &EXMC &TYPE)) JOB(SFC805JQ) JOBQ(&JOBQ) submits the
batch job, and CALL MSGJOBQ PARM('SFC805JQ') announces the job's queue status.
The END label is ENDPGM.

There is no MONMSG, no return-code check on MENU16/SBMJOB/MSGJOBQ, and no
work-file allocation (no MBRGET/ADDMBR/OVRDBF) anywhere in this controller --
the job runs on the resolved job queue, not in the user's interactive job.

### 2.2 SFC805.RPG (interactive program, OPM RPG, 286 lines)

| Attribute | Value |
|---|---|
| Header | PROGRAM NAME SFC805; WRITTEN BY TAYLH; MODIFIED ON 02 Nov 2018; NOTE "Print Lic/Sat Pre Exmaination Report" (source spelling) |
| Type | OPM RPG (fixed format); 286 lines, 64 column-7 '*' comment lines, 0 column-7 '-' lines (no commented-out code); 26 invalid high bytes in columns 2 and 5 of the sequence-number area are legacy change markers, not comment markers |
| Files | SFC805FMCF (E WORKSTN), MENUCTL (I E, unkeyed), SCHUALL1 (I E K), SFRUAL (I E K), SFCMST (I E K), SXMEAPL2 (I E K), SGMEXML1 (I E K) |
| E-table | ERR (1 x 15 x 60) screen-message array, referenced ERR,1..ERR,9 via comma notation; nine messages defined (01-09) |
| Structures | SDS with QJOBN (244-253) and QUSER (254-263); DS TEMDAT (1-80) with overlapping subfields TEMMM (1-60) and TEMDD (7-80) for the first-of-month date build (see O1) |
| Entry parameters | INNUMB (5 0), STRNO, PERIOD, EXMNUM, TYPE (1), KEY1 (2) -- matching the CL wrapper |
| Key lists | KEYSTR (INNUMB, STRNO) for SFRUAL; RTRREC (STRNO, PERIOD) for SXMEAPL2 |
| Calls | DATE10, SFC667, SXM505, DAT507, SGM525 |

Processing outline (all references to source lines of SFC805.RPG):

1. Line 47: CHAIN MENUCTL under the literal key 1 (miss indicator 99 not
   tested) -- the menu control record read once at start; not a gate.
2. Lines 51-53: CALL DATE10 returns the current date with century (SCDATE
   for the header); the OPM TIME operation fills TTIME (6 chars), but the
   display file's row-2 named area is TIME, so that area is never filled (O3).
3. Lines 55-56: the centre parameter is zeroed (Z-ADD 0 STRNO) and the centre
   description defaults to message 1 ("Blank for all Exam Centre"). The value
   passed in by the controller is therefore discarded (O2).
4. Lines 58-70: the franchise scan. SETOF 96; SETLL/READE SCHUALL1 on the
   institution number (INNUMB); per record, if the franchise flag SCHDFS = 'Y'
   and the school code STRNUM = 150, SETON indicator 14 and GOTO START. A
   commented-out remnant "MOVEL 'Y' ALLOWA" sits on line 66 (O11). If no match
   is found the code falls through to START with indicator 14 off.
5. Line 72: START tag. Line 73: EXFMT SCRN1; line 74: MOVEA '0000000' *IN,21
   (clear indicators 21-28); line 75: MOVEA '0000000' *IN,28 (clear 28-35);
   line 76: blank the error line.
6. Lines 79-82: Cmd 01 (key KA): MOVEL 'KA' KEY1, GOTO END (cancel).
7. Lines 86-109: Cmd 02 (key KB, Srch Store): zero STRNO; CALL SFC667 PARM
   STRNO and ZFLOCN. If STRNO = 0, blank STRDSC and GOTO START. Otherwise
   CHAIN SFCMST: found -> copy SFFRDS to STRDSC and GOTO START; not found ->
   blank STRDSC, ERR,2, lock indicator 21, GOTO START.
8. Lines 113-128: Cmd 03 (key KC, Srch Exam Code): CALL SXM505 PARM EXAM. If
   EXAM blank, blank EXMDSC and GOTO START. Otherwise CHAIN SGMEXML1: found ->
   copy SXMNUM to EXMNUM and SXMNAM to EXMDSC. GOTO START.
9. Lines 130-155: Validate Exam Centre. MOVEL *BLANK FOUND; MOVEL *BLANKS
   STRDSC; if STRNO = 0, copy message 1 to STRDSC (centre = all, no error). If
   STRNO not zero: CHAIN SFCMST (not found -> ERR,2, lock 21, GOTO START; found
   -> copy SFFRDS to STRDSC); then Validate Authorise Lic/Sat: SETOF 96,
   CHAIN SFRUAL on KEYSTR (INNUMB, STRNO) (not found -> ERR,3, lock 21, GOTO
   START).
10. Lines 159-188: Validate Exam Period. If PERIOD = 0, ERR,4, lock 22, GOTO
    START. Otherwise build the first-of-month date (Z-ADD 0 TEMDAT/TEMMM/TEMDD;
    Z-ADD PERIOD TEMMM; Z-ADD 01 TEMDD; Z-ADD TEMDAT XYYMM 80 YMD; Z-ADD 0
    ZYYMM 80 DMY; CALL DAT507 XYYMM YMD -> ZYYMM DMY), then CALL SGM525 on ZYYMM
    (DMY) into ERRFDT (failure -> ERR,6, lock 22, GOTO START).
11. Lines 190-205: candidate existence. If STRNO not zero AND PERIOD not zero:
    SETLL/READE SXMEAPL2 on RTRREC (STRNO, PERIOD); a hit sets FOUND = 'Y' and
    GOTO OUT. If FOUND is blank, ERR,5, lock 22, GOTO START.
12. Line 207: OUT tag.
13. Lines 209-229: Validate Exam Code. If EXAM blank, ERR,7, lock 23, GOTO
    START. Otherwise CHAIN SGMEXML1: found -> copy SXMNUM to EXMNUM and SXMNAM
    to EXMDSC; not found -> zero EXMNUM, blank EXMDSC, ERR,8, lock 23, GOTO
    START.
14. Lines 231-250: Validate report type. If BYPER blank AND BYTCH blank, ERR,9,
    lock 24 and 25, GOTO START. If BYPER not blank and not 'X', ERR,9, lock 24,
    GOTO START. If BYTCH not blank and not 'X', ERR,9, lock 25, GOTO START.
15. Line 252: NKG (Cmd 07 not pressed) GOTO START.
16. Lines 254-270: determine the report type. If BYPER not blank AND BYTCH
    not blank, TYPE = '3' (both), GOTO END. If BYPER not blank, TYPE = '1'
    (candidates), GOTO END. If BYTCH not blank, TYPE = '2' (teachers), GOTO
    END. The trailing MOVEL 'KG' KEY1 (line 270) is unreachable: every valid
    accept path has already returned, so on accept KEY1 stays blank and the
    controller's IF &KEY1 *EQ 'KA' test treats blank as 'not cancelled' (O6).
17. Line 272: END tag: SETON LR.
18. Lines 277-286: the message-table block (the 'O* T A B L E S' banner and the
    '**' line are the structural markers of the E-table section, not
    commented-out code) holding the nine message strings listed in section 17.

### 2.3 SFC805FM.DSPF (display file, 97 lines)

A single control record SCRN1 in a 24x80 file (DSPSIZ(24 80 *DS3), CHGINPDFT,
MSGLOC(24), file-level PRINT attribute unused by any output specification,
ROLLUP(88) and ROLLDOWN(89) function keys defined but not used by the staged
program). CF07, CF01, CF02 and CF03 are defined; KEEP is set.

Key mapping: *INKA = F1 = "Cmd 01 = Return", *INKB = F2 = "Cmd 02 = Srch
Store", *INKC = F3 = "Cmd 03 = Srch Exam Code", *INGK = F7 = "Cmd 07 =
Accept". Green-screen title: 'Print Lic/Sat Pre Exam Preparation-Rpt'.

Layout:

| Row | Content |
|---|---|
| 1 | 'SFC805' (col 3, white); CTLCTR control line (reverse video, col 18, REFFLD CTLCTR MENUCTL); 'Date:' (col 65); SCDATE 8Y0 dd/mm/yyyy (col 71, yellow high intensity) |
| 2 | title reverse video (col 18); 'Time:' (col 65); time area (col 71, yellow high intensity) |
| 4 | 'To Print Listing For:' (col 15) |
| 5 | 'Exam Centre.......:' (col 15); STRNO 3Y0 (col 35, EDTCDE(Z), reverse video + cursor under indicator 21); STRDSC 40A centre name (col 41, pink) |
| 7 | 'Examination Period:' (col 15); PERIOD 6Y0 (col 35, EDTCDE(Z), reverse video + cursor under indicator 22); '( YYYYMM )' (col 43) |
| 9 | 'Examination Code..:' (col 15); EXAM 8A (col 35, cyan, reverse video + cursor under indicator 23); EXMNUM 6Y0 (col 44, EDTCDE(Z)) |
| 10 | EXMDSC 40A exam name (col 35, pink) |
| 12 | ' 'X' To Select Report To Print:' (col 15) |
| 14 | BYPER 1A (col 15, cyan, reverse video + cursor under indicator 24; hidden under indicator 14); 'Summary Report By Examination Candidates' (col 17, green) |
| 16 | BYTCH 1A (col 15, cyan, reverse video + cursor under indicator 25; hidden under indicator 14); 'Summary Report By Teaching Teachers' (col 17, green) |
| 19 | ERROR 60A message line (col 11, red) |
| 21 | CTLSCR control line (col 2, REFFLD CTLSCR MENUCTL, underline) |
| 22 | 'Cmd 01 = Return' (col 2); 'Cmd 02 = Srch Store' (col 31); 'Cmd 03 = Srch Exam Code' (col 57) |
| 23 | 'Cmd 07 = Accept' (col 31, red, blink, high intensity) |

Indicator usage: 14 (report-type option display gate -- options hidden when
not set), 21 (Exam Centre lock), 22 (Examination Period lock), 23 (Examination
Code lock), 24 (by-candidates option lock), 25 (by-teachers option lock), 89
(SFCMST chain miss at Cmd 02), 95 (SGMEXML1 chain miss at Cmd 03 and at
validation), 96 (SCHUALL1 end-of-file at start and SFRUAL chain miss), 98
(SXMEAPL2 end-of-file), 99 (MENUCTL chain miss, not tested; also the SFCMST
validate-miss test).

## 3. Functional Specification

| Item | Value |
|---|---|
| Module function | Select the criteria for the Licensee/Satellite pre-exam preparation report and submit a batch job to generate it |
| Trigger | Menu option "Lic/Sat Pre-Exam Preparation Rpt" (S693) |
| Entry | SFC805CL (authenticates via SGM580 and calls SFC805) |
| Inputs | Exam centre (3-digit, optional, blank = all), examination period (6-digit YYYYMM, mandatory), examination code (8A, mandatory), report-type marks (X on by-candidates / by-teachers) |
| Outputs | On accept: the report type (1, 2 or 3) returned to the controller, which submits the batch job SFC805JQ to the menu's job queue; the report is spooled by SFC805JQ (not staged) |
| Files written | none (master); the only staged side effect is the SBMJOB submission |
| Files read | SCHUALL1, SFCMST, SFRUAL, SXMEAPL2, SGMEXML1, MENUCTL (screen); + INVDAT via DATE10, and the files of the unstaged SXM505 and SFC805JQ |
| Programs called | SGM580, SFC805, MENU16, SFC805JQ (SBMJOB), MSGJOBQ (controller); DATE10, SFC667, SXM505, DAT507, SGM525 (screen) |
| Batch job | Yes -- SBMJOB submits job SFC805JQ to the job queue resolved from menu option 8228 (MENU16), then MSGJOBQ announces the queue status |

Feature list:

1. Access-gated single selection screen (BR-001).
2. Interactive screen; only the report is a batch job (BR-002).
3. Header date and time via DATE10 (BR-003).
4. Institution franchise scan gates the report-type selection (BR-004).
5. Exam centre optional (blank = all), must exist and be authorized when
   entered (BR-005).
6. Cmd 02 (Srch Store) searches the centre via SFC667 (BR-006).
7. Cmd 03 (Srch Exam Code) searches the code via SXM505 (BR-007).
8. Examination period mandatory and must be a real calendar month (BR-008).
9. At least one candidate must exist for the centre and period (BR-009).
10. Examination code mandatory and must exist in the exam master (BR-010).
11. Report-type selection: at least one, each must be X; type 1/2/3 (BR-011).
12. Cmd 07 returns the chosen report type; Cmd 01 cancels (BR-012).
13. On accept the controller resolves the job queue, submits SFC805JQ and
    announces it via MSGJOBQ (BR-013).

## 4. Logical Application Structure

Three-layer structure typical of the Yamaha listing/report family:

1. Controller layer -- SFC805CL: authentication (SGM580), launch of the
   screen, and -- on accept -- job-queue resolution (MENU16), batch-job
   submission (SBMJOB SFC805JQ) and queue-status announcement (MSGJOBQ).
2. Presentation/validation layer -- SFC805 + SFC805FM: one screen; all data
   reads are existence/authorization checks and display enrichment; no
   master-file writes.
3. Report layer -- SFC805JQ: receives the accepted criteria and report type
   and produces the report on the job queue. Unable to determine from source
   code (not staged).

| Component | Kind | Responsibility |
|---|---|---|
| SFC805CL | CL | Gate, launch, resolve job queue, submit the batch job, announce the queue |
| SFC805 | OPM RPG | Screen loop; franchise scan; centre/period/candidate/code/report-type validation; accept/cancel key |
| SFC805FM | DSPF | Screen layout; CF01/CF02/CF03/CF07; field locks; the two report-type options (indicator-14 gated) |
| SFC805JQ | Batch job (not staged) | Produce the pre-exam preparation report for the chosen criteria |
| Shared utilities | CL/RPG | SGM580 auth; MENU16 job-queue option; MSGJOBQ queue announcer; DATE10/DAT507/SGM525 dates; SFC667 centre search; SXM505 code search |

## 5. Process Flow

### 5.1 Numbered Flow

1. Menu invokes SFC805CL.
2. RTVUSRPRF + SGM580 ('SCH', level 1, 'SFC805'); a non-OK cancel ends the run
   silently.
3. CALL SFC805: MENUCTL control read; DATE10 date setup; centre zeroed and
   defaulted to "all"; the institution franchise scan (SCHUALL1) decides
   whether the report-type options are shown.
4. EXFMT SCRN1; the user chooses or keys the exam centre (Cmd 02 via SFC667),
   the examination period, the examination code (Cmd 03 via SXM505), and marks
   the report type(s) with X.
5. Every keypress: KA cancels first; otherwise the centre, period, candidate,
   code and report-type validations run in source order; on failure the message
   shows, the field locks, the screen re-displays.
6. Cmd 07 (F7) with all validations passing returns the chosen report type
   (1, 2 or 3); the outcome marker carries the cancel value only after Cmd
   01 (F1), which cancels (on accept it stays blank).
7. Back in the CLP: a 'KA' return ends the run (no job); otherwise MENU16
   resolves the job queue (option 8228), SBMJOB submits SFC805JQ with the
   criteria and type, and MSGJOBQ announces the queue status.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu S693: Lic/Sat Pre-Exam Preparation Rpt"] --> B["Controller SFC805CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC805"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no job"]
    D -- "yes" --> F["Screen SFC805: header date via DATE10; franchise scan decides whether the report-type options are shown"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: cancel outcome, no job submitted"]
    G -- "no" --> I["Validate centre, period, candidate existence, exam code, report selection; lock and re-display on failure"]
    I -- "validation fails" --> J["Error message shown, affected field locked, re-display"]
    J --> F
    I -- "pass" --> K{"Cmd 07 Accept pressed"}
    K -- "no" --> F
    K -- "yes" --> L["Chosen report type 1, 2 or 3 returned to the controller"]
    L --> M["Resolve job queue via MENU16 option 8228"]
    M --> N["SBMJOB SFC805JQ with institution, centre, period, exam, type to the job queue"]
    N --> O["MSGJOBQ announces the SFC805JQ job-queue status; report produced by the batch job, Unable to determine from source code"]
```

## 6. Decision Logic

Key conditional decisions, in execution order:

| Decision | Condition | True path | False path |
|---|---|---|---|
| Access granted | &CANCOD = 'OK' from SGM580 | run screen | end (END) |
| Franchise gate | SCHUALL1 record with flag 'Y' and code 150 | set indicator 14 (show report options) | fall through to START (options hidden) |
| Screen outcome | &KEY1 = 'KA' after SFC805 returns | end (END, no job) | submit job |
| Cmd 02 centre returned | SFC667 returns a non-zero centre | CHAIN SFCMST (name fill or error) | blank the field, re-display |
| Cmd 03 code returned | SXM505 returns a non-blank code | CHAIN SGMEXML1 (number/name fill) | blank the name, re-display |
| Centre entered | STRNO not zero | CHAIN SFCMST + CHAIN SFRUAL | default description to "all", skip both |
| Centre exists | SFCMST chain hit | name filled | ERR,2 + lock 21, re-display |
| Centre authorized | SFRUAL chain hit on (institution, centre) | continue | ERR,3 + lock 21, re-display |
| Period entered | PERIOD not zero | build and check the first-of-month date | ERR,4 + lock 22, re-display |
| Real month | SGM525 accepts the first-of-month date | continue | ERR,6 + lock 22, re-display |
| Candidate exists | SXMEAPL2 has a record for (centre, period) -- only when both are set | continue to OUT | ERR,5 + lock 22, re-display |
| Code entered | EXAM not blank | CHAIN SGMEXML1 | ERR,7 + lock 23, re-display |
| Code exists | SGMEXML1 chain hit | number/name filled | ERR,8 + lock 23, re-display |
| Report selected | at least one option marked; each mark is X | continue | ERR,9 + lock, re-display |
| Accepted | indicator KG (F7) set | determine type 1/2/3, return | re-display (NKG -> START) |
| Both options | BYPER not blank AND BYTCH not blank | TYPE = '3' | (see next rows) |
| Candidates only | BYPER not blank | TYPE = '1' | (see next row) |
| Teachers only | BYTCH not blank | TYPE = '2' | fall through to accept marker |

The validations run on every keypress in source order (centre, period,
candidate, code, report type); only the Cmd 01 (KA) branch precedes them, and
the accept test (NKG) sits after all of them.

## 7. State Transitions

The module is a single-screen request followed by a batch-job submission; its
state model:

| State | Trigger | Next state |
|---|---|---|
| ENTRY | menu invocation | AUTH |
| AUTH | SGM580 cancel not OK | END (silent) |
| AUTH | SGM580 OK | SCREEN (date, centre default, franchise scan first) |
| SCREEN (awaiting input) | any key | VALIDATING |
| VALIDATING | validation error | SCREEN (message + field locks) |
| VALIDATING | key KA | JOB_CHECK (with 'KA') |
| VALIDATING | valid, other key than KG | SCREEN |
| VALIDATING | valid, key KG (F7) | JOB_CHECK (type set; KEY1 stays blank) |
| JOB_CHECK | outcome 'KA' | END (no job) |
| JOB_CHECK | outcome not 'KA' | SUBMIT (MENU16 job queue + SBMJOB + MSGJOBQ) |
| SUBMIT | job submitted and announced | END |

No persistent state is kept between runs: no master file is written and no work
member is created; the only staged effect is the submitted batch job.

## 8. Business Rules

# Lic/Sat Pre-Exam Preparation Rpt

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Lic/Sat Pre-Exam Preparation Rpt module
(menu S693: controller program SFC805CL, interactive program SFC805, display
file SFC805FM) in plain business language. It is one of four module documents;
the companion documents are the User Stories, the ERD, and the Complete
Functional Specification (which embeds this wiki in full).

The module lets an authorized school user select the criteria for the
Licensee/Satellite Pre-Exam Preparation Report: an exam centre (optional --
blank means all exam centres), an examination period (YYYYMM), an examination
code, and which of the two summary reports to print (by examination candidates
and/or by teaching teachers). The staged selection screen collects and
validates the choice and returns the chosen report type(s) to the controller;
the controller then submits a batch job (SFC805JQ) to a configurable job queue
and announces the job-queue status. SFC805JQ, which actually assembles and
prints the report, is not staged, so the report-generation half of the module
is documented only as far as the staged controller's call wiring proves.

Source basis: staged members SFC805CL.CLP (72 lines), SFC805.RPG (286 lines),
SFC805FM.DSPF (97 lines) in
01_SOURCE_FILE\SFC805CL_LicSat_PreExam_Preparation_Rpt. No live system access
was used; wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence-number area (columns 1-5) carries
house change markers that are stored as invalid high bytes in the staged copy
(the Complete Functional Specification Appendix B listing shows them as '~').
Those markers are not comment markers; a line is a comment only when column 7
is '*'. Ground truth verified for SFC805.RPG: 286 lines, 64 comment lines
(column 7 = '*'), 0 commented-out code lines (column 7 = '-'). The 26 affected
bytes sit in columns 2 and 5 of the sequence-number area on 26 lines; every
affected line remains active code.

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

The Lic/Sat Pre-Exam Preparation Rpt menu option produces a preparation report
for Licensee/Satellite (franchise) examination centres before an examination.
The user is presented with a single selection screen on which they:

- see the examination period (six digits, YYYYMM) -- mandatory;
- optionally choose an exam centre (a licensee/satellite school), either by
  keying it or via Cmd 02 (Search Store, through the school-enquiry program
  SFC667); leaving it blank means the report covers all exam centres;
- choose an examination code, either by keying it or via Cmd 03 (Search Exam
  Code, through the exam-code selection program SXM505) -- mandatory;
- mark with X the summary report(s) to print: "Summary Report By Examination
  Candidates" and/or "Summary Report By Teaching Teachers" -- at least one
  must be marked;
- accept with Cmd 07, or return with Cmd 01.

On accept, the controller submits a batch job (SFC805JQ) to the job queue
configured for the menu (option 8228 via the menu-option program MENU16),
passes it the institution, exam centre, period, exam number and the chosen
report type (1 = by candidates, 2 = by teachers, 3 = both), and then calls the
shared job-queue announcer MSGJOBQ to report the submitted job's status. The
staged screen program is read-only with respect to every master file: it
performs no update; the report is produced entirely by the batch job, whose
source is not staged.

| Program | Type | Purpose |
|---|---|---|
| SFC805CL | CL controller | access check (SGM580); run the selection screen; on accept resolve the job queue (MENU16), submit the batch job SFC805JQ and announce it (MSGJOBQ) |
| SFC805 | Interactive RPG | one selection screen: validate the exam centre, period, exam code and report-type selection; return the chosen report type and outcome to the controller |
| SFC805FM | Display file | the selection screen (title "Print Lic/Sat Pre Exam Preparation-Rpt"); legends Cmd 01 = Return, Cmd 02 = Srch Store, Cmd 03 = Srch Exam Code, Cmd 07 = Accept |
| SFC805JQ | Batch job program (submitted by the controller) | assembles and prints the pre-exam preparation report for the chosen criteria. Source not staged: content and layout are Unable to determine from source code |

## 2. How to Access This Module

This module is offered as menu option "Lic/Sat Pre-Exam Preparation Rpt"
(S No 693) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SFC805'); a user who fails the check never sees the screen. The
selection screen runs in the user's interactive job; only the report
generation is submitted as a separate batch job (SFC805JQ) after the user
accepts.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 693) | (option number not confirmed from source) | SFC805CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SFC805-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Lic/Sat Pre-Exam Preparation Rpt Selection Screen | P0 | BR-001, BR-002, BR-003, BR-004 |
| US-002 | Choose the Exam Centre, Period, Exam Code and Report Type | P0 | BR-005 to BR-011 |
| US-003 | Accept to Submit the Report Job, or Return | P0 | BR-012, BR-013 |
| US-004 | Have the Pre-Exam Preparation Report Generated in Batch | P1 | BR-013 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SFC805'. If the check does not return OK, the controller ends
immediately: no screen, no job, and no message raised by the controller
itself (the failure presentation is the shared check program's own). The
program name passed to the check matches this module's own program name -- no
cross-naming quirk.

Source: SFC805CL.CLP -- RTVUSRPRF followed by CALL PGM(SGM580) PARM('SCH'
&ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1,
&PRGNM = 'SFC805'; IF &CANCOD *NE 'OK' THEN GOTO CMDLBL(END).

### BR-002: The screen is interactive; only the report is a batch job

Unlike a fully synchronous module, this controller runs the selection screen
in the user's interactive job, but -- after the user accepts -- submits the
report as a separate batch job (SBMJOB) and then announces the job-queue
status (MSGJOBQ). There is no work-file allocation (no MBRGET/ADDMBR/OVRDBF)
in this controller: the job is submitted to the job queue configured for the
menu and runs independently of the user's session.

Source: SFC805CL.CLP -- CALL PGM(SFC805); IF &KEY1 *EQ 'KA' THEN GOTO END
(cancel); otherwise CHGVAR &CTLQS 8228; CALL PGM(MENU16) PARM(&CTLQS &CTLQDS
&CTLQST &CTLQNV &CTLQED &CTLQAL); CHGVAR &JOBQ &CTLQAL; SBMJOB
CMD(CALL PGM(SFC805JQ) PARM(&INNBRC &STRC &PERC &EXMC &TYPE)) JOB(SFC805JQ)
JOBQ(&JOBQ); CALL PGM(MSGJOBQ) PARM('SFC805JQ').

### BR-003: The screen date is shown in the header (the time area displays blank)

At start the screen program calls the shared date program DATE10 to fill the
current system date (with century) shown on row 1. For the row-2 time area
the program computes the current time into an internal field via the OPM time
operation, but the display file's named area for that position carries a
different name, so the time area is not filled and displays blank on every
pass (a cosmetic defect as coded; see the Complete Functional Specification,
Technical Observations). These header values are display-only; they are not
used in any selection or validation.

Source: SFC805.RPG -- CALL 'DATE10' PARM SCDATE (with century) and the OPM
TIME operation into TTIME; SFC805FM.DSPF rows 1-2 (the row-2 named area is
TIME, which does not match TTIME, so the area is not filled).

### BR-004: The user's institution franchise status gates the report-type selection

At start the screen program scans the signed-in institution's school records
(SCHUALL1) keyed by the institution number returned by the access check. If it
finds a school record that is flagged as a franchise (franchise flag = 'Y')
and carries the school code 150, it sets an internal indicator that makes the
two report-type selection options (by candidates / by teachers) visible on the
screen; if no such record is found, those selection options are not displayed.
The precise business meaning of the franchise flag and the code 150 is part of
the franchise/licensee gating and is Unable to determine from source code
(SCHUALL1's staged definition is a logical file; the field semantics are not
stated here).

Source: SFC805.RPG -- SETLL/READE SCHUALL1 on the institution number; per
record, if the franchise flag equals 'Y' and the school code equals 150, set
indicator 14 and go to the screen; SFC805FM.DSPF shows the two report-type
fields under the not-14 indicator.

### BR-005: The exam centre is optional; if entered it must exist and the user must be authorized for it

The exam centre (a licensee/satellite school) is optional: leaving it blank
means the report covers all exam centres (the centre description defaults to
"Blank for all Exam Centre" and no error is raised). When an exam centre is
entered (non-zero), it is chained to the franchise master (SFCMST): a miss is
rejected with "Exam centre does not exist, please check." and the centre field
is locked; a hit fills the centre name shown beside the field. In addition,
the (institution, exam centre) pair is chained to the franchise-authorization
file (SFRUAL): a miss is rejected with "You are not authorised to access this
exam centre." and the centre field is locked.

Source: SFC805.RPG -- blank branch copies message 1 into the centre
description; non-zero branch: CHAIN SFCMST (miss = message 2 + lock), then
CHAIN SFRUAL on the (institution, centre) key (miss = message 3 + lock).

### BR-006: Cmd 02 (Srch Store) searches the exam centre through the school-enquiry program

Cmd 02 (Srch Store, F2) resets the exam centre to zero and calls the
school-enquiry program SFC667, which returns the chosen centre number (and its
location) into the screen fields. If the user cancels that search (a zero is
returned), the centre field is simply blanked and the screen re-displays. If a
centre is returned, it is chained to the franchise master: a hit fills the
centre name; a miss shows "Exam centre does not exist, please check." and
locks the field. The returned centre is then subject to the same existence and
authorization validation as a keyed centre (BR-005) on the next screen pass.

Source: SFC805.RPG -- key KB block: zero the centre, CALL 'SFC667' PARM
centre and location; if zero, blank the description and re-display; otherwise
CHAIN SFCMST (found: copy the franchise description; not found: message 2 +
lock). SFC667 is staged (SFC667CL_LicensesSatellite_School_Enquiry); what that
program presents is outside this module's staged members.

### BR-007: Cmd 03 (Srch Exam Code) searches the examination code through the exam-code selection program

Cmd 03 (Srch Exam Code, F3) calls the examination-code selection program
SXM505, which returns the chosen exam code into the screen field. If the user
cancels that search (a blank is returned), the exam-name area is blanked and
the screen re-displays. When a code is returned, it is chained to the exam
master lookup (SGMEXML1): on a hit the exam number and exam name are filled.
The returned code is then re-validated on the next screen pass (BR-010).
SXM505 is not staged: the selection screen it presents is Unable to determine
from source code.

Source: SFC805.RPG -- key KC block: CALL 'SXM505' PARM exam; if blank, blank
the name and re-display; otherwise CHAIN SGMEXML1 and, on a hit, copy the exam
number and exam name.

### BR-008: The examination period is mandatory and must form a real calendar month

The examination period (six digits, YYYYMM) is mandatory on every screen pass:
a blank (zero) period is rejected with "Exam Period must not be blank." and
the period field is locked. A non-zero period is converted to the first day of
that month and checked by the shared calendar-validity program SGM525; an
invalid month is rejected with "Invalid date keyed in." and the period field
is locked.

Source: SFC805.RPG -- zero test (message 4 + lock); otherwise build the
first-of-month date and CALL 'SGM525' (failure = message 6 + lock).

### BR-009: At least one candidate must exist for the chosen exam centre and period

When both an exam centre and an examination period are supplied (centre
non-zero and period non-zero), the program positions the examination
application file (SXMEAPL2) on the (centre, period) key and reads forward; if
at least one record exists, the check passes. If no record is found, the run
is rejected with "No candidate found for this PERIOD." and the period field is
locked. When the exam centre is blank, this candidate-existence check is
skipped.

Source: SFC805.RPG -- when the centre is non-zero and the period is non-zero:
SETLL/READE SXMEAPL2 on the (centre, period) key; a hit sets an internal
"found" flag and proceeds; otherwise (not found) message 5 + lock.

### BR-010: The examination code is mandatory and must exist in the exam master

The examination code (eight characters) is mandatory: a blank code is rejected
with "Examination Code must not be blank." and the code field is locked. A
non-blank code is chained to the exam master lookup (SGMEXML1): a hit fills
the exam number and exam name displayed on the screen; a miss zeroes the exam
number, blanks the name, is rejected with "Examination Code not found, please
check." and locks the code field.

Source: SFC805.RPG -- blank test (message 7 + lock); otherwise CHAIN SGMEXML1
(found: copy the exam number and name; not found: zero the number, blank the
name, message 8 + lock).

### BR-011: At least one report type must be selected, and each must be marked with X

The user selects which summary report(s) to print with two one-character
options: "Summary Report By Examination Candidates" and "Summary Report By
Teaching Teachers". At least one must be marked; if both are blank the screen
is rejected with "Please select by 'X' only." and both option fields are
locked. Any option that is marked must carry exactly 'X'; a non-X, non-blank
mark is rejected with the same message and the offending option field is
locked. On accept the chosen option(s) determine the report type returned to
the controller: candidates only = type 1, teachers only = type 2, both = type
3.

Source: SFC805.RPG -- the by-candidates field blank AND the by-teachers field
blank -> message 9 + lock both; by-candidates non-blank and not 'X' -> message
9 + lock; by-teachers non-blank and not 'X' -> message 9 + lock; on accept the
type is set to '3' (both), '1' (candidates) or '2' (teachers).

### BR-012: Cmd 07 (Accept) hands back the chosen report type; Cmd 01 (Return) cancels

On Cmd 07 (Accept, F7), after every validation passes, the chosen report
type (1, 2 or 3) is set and the screen returns to the controller, which then
submits the batch job (BR-013). The outcome marker carries the cancel value
only after Cmd 01; on accept it is left blank, and the controller's test for
the cancel value treats blank as "not cancelled" and proceeds to submit. On
Cmd 01 (Return, F1) at any time, the screen ends with the cancel outcome; the
controller then ends the run without submitting any job. Any other keypress
(including plain Enter) re-runs the validations and re-displays the screen.

Source: SFC805.RPG -- key KA branch sets the outcome to the cancel marker and
returns; the accept path sets the type (3, 1 or 2) and returns on each
branch -- the trailing assign of a 'KG' accept marker is unreachable dead
code (line 270), so on accept the outcome marker stays blank.
SFC805CL.CLP -- IF &KEY1 *EQ 'KA' THEN GOTO END (no job on cancel).

### BR-013: On accept the controller submits the report job to the menu's job queue and announces it

After an accepted return, the controller looks up the job queue configured for
the menu (menu-option program MENU16 with option number 8228), converts the
numeric selection values to their character forms, submits the batch job
SFC805JQ (job name SFC805JQ) to that job queue with the institution number,
exam centre, examination period, exam number and report type as parameters,
and then calls the shared job-queue announcer MSGJOBQ for 'SFC805JQ' to report
the submitted job's queue status. SFC805JQ is not staged: how the report is
assembled, filtered, laid out and spooled is Unable to determine from source
code.

Source: SFC805CL.CLP -- CHGVAR &CTLQS 8228; CALL PGM(MENU16); CHGVAR &JOBQ
&CTLQAL; CHGVAR for the character forms; SBMJOB CMD(CALL PGM(SFC805JQ)
PARM(&INNBRC &STRC &PERC &EXMC &TYPE)) JOB(SFC805JQ) JOBQ(&JOBQ); CALL
PGM(MSGJOBQ) PARM('SFC805JQ').

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Lic/Sat Pre-Exam Preparation Rpt" from the menu; the
   controller SFC805CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SFC805'). If the check does not return OK, the run ends silently.
3. The selection screen program chains the menu control record, calls DATE10
   for the header date, and scans the institution's school records (SCHUALL1)
   to determine whether the report-type selection options are shown.
4. The user chooses or keys the exam centre (Cmd 02 via SFC667, optional,
   blank = all), the examination period (YYYYMM), and the examination code
   (Cmd 03 via SXM505, mandatory), and marks the report type(s) with X. Every
   keypress validates the centre, period, candidate existence, code and
   report selection, showing errors and locking the failing field.
5. Cmd 07 (Accept) with all validations passing returns the chosen report
   type (1, 2 or 3) to the controller (the outcome marker carries the cancel
   value only after Cmd 01; on accept it stays blank). Cmd 01 (Return) ends
   the screen with the cancel outcome and nothing is submitted.
6. On accept, the controller resolves the job queue (MENU16, option 8228),
   submits the batch job SFC805JQ with the chosen criteria and report type,
   and announces the job-queue status (MSGJOBQ). The report itself is
   produced by SFC805JQ: Unable to determine from source code.

```mermaid
flowchart TD
    A["Menu S693: Lic/Sat Pre-Exam Preparation Rpt"] --> B["Controller SFC805CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC805"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no job"]
    D -- "yes" --> F["Screen SFC805: header date via DATE10; franchise scan decides whether the report-type options are shown"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: cancel outcome, no job submitted"]
    G -- "no" --> I["Validate centre, period, candidate existence, exam code, report selection; lock and re-display on failure"]
    I -- "validation fails" --> J["Error message shown, affected field locked, re-display"]
    J --> F
    I -- "pass" --> K{"Cmd 07 Accept pressed"}
    K -- "no" --> F
    K -- "yes" --> L["Chosen report type 1, 2 or 3 returned to the controller"]
    L --> M["Resolve job queue via MENU16 option 8228"]
    M --> N["SBMJOB SFC805JQ with institution, centre, period, exam, type to the job queue"]
    N --> O["MSGJOBQ announces the SFC805JQ job-queue status; report produced by the batch job, Unable to determine from source code"]
```

## 6. Validation Rules

All validations run in the screen program on every keypress after the screen
is displayed (they are not gated on the accept key); a failure loads the
message onto the red error line, locks the affected field, and re-displays the
screen. The field locks are cleared before each display pass.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Exam centre exists (when entered) | Centre not in the franchise master SFCMST | "Exam centre does not exist, please check."; centre locked |
| V2 | User authorized for the centre (when entered) | (Institution, centre) not in the franchise-authorization file SFRUAL | "You are not authorised to access this exam centre."; centre locked |
| V3 | Exam period entered | Period blank (zero) | "Exam Period must not be blank."; period locked |
| V4 | Period forms a real calendar month | First-of-month date checked by SGM525 | "Invalid date keyed in."; period locked |
| V5 | Candidate exists for centre and period (when both entered) | No record in SXMEAPL2 for the (centre, period) key | "No candidate found for this PERIOD."; period locked |
| V6 | Exam code entered | Code blank | "Examination Code must not be blank."; code locked |
| V7 | Exam code exists (when entered) | Code not in the exam master SGMEXML1 | "Examination Code not found, please check."; code locked |
| V8 | Report type selected | Both options blank | "Please select by 'X' only."; both options locked |
| V9 | Report option valid | An option marked with anything other than X | "Please select by 'X' only."; the offending option locked |

The accept test (Cmd 07) runs only after a pass in which every check above
succeeds; on a successful accept the report type is returned. Cancel (Cmd 01)
is handled before any of the above.

## 7. Data Entities

| Entity (physical/logical file) | Description | Rule |
|---|---|---|
| Franchise school (SCHUALL1) | The signed-in institution's school records; a franchise flag and a school code gate the report-type selection | BR-004; logical definition staged (SCHUALL1.lf) |
| Franchise master (SFCMST) | Licensee/satellite school master: centre number and name | Centre existence check and name fill (BR-005, BR-006); definition not staged |
| Franchise authorization (SFRUAL) | Authorization of a user's institution to a given centre | Centre authorization check (BR-005); definition not staged |
| Exam application (SXMEAPL2) | Examination applications keyed by (centre, period) | Candidate-existence check (BR-009); definition not staged |
| Exam master (SGMEXML1) | Exam code, number and name | Cmd 03 lookup (BR-007), code validation (BR-010); definition not staged |
| Report job (SFC805JQ output) | The generated pre-exam preparation report | Produced by the batch job, not staged (BR-013) |
| Menu control (MENUCTL) | Control record read once at start | Screen control lines; not a gate (BR-003 area) |

Note: this module writes no master data file from the staged members. The only
side effect staged here is the submission of the batch job SFC805JQ; the
report it produces is outside the staged source.

## 8. External Interfaces

### Programs Called by This Module

Controller (SFC805CL):

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program 'SFC805') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SFC805 | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | Resolve the job queue from the menu option (8228) | Available (SCSRC) -- staged in SST930_Print_Student_IU_Transaction |
| SFC805JQ | Batch report generator (submitted by SBMJOB) | Not found |
| MSGJOBQ | Announce the submitted job's queue status | Available (CTLSRC; staged, _SUBPROGRAMS) |

Screen program (SFC805):

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Current system date with century (header) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SFC667 | Exam centre (school) search (Cmd 02) | Available (SCSRC) -- staged in SFC667CL_LicensesSatellite_School_Enquiry |
| SXM505 | Examination code search (Cmd 03) | Not found |
| DAT507 | Date format conversion (YMD to DMY) for the period check | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SGM525 | Calendar date validity check (day/month/year) | Available (staged with real content in _SUBPROGRAMS) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC805FM | SFC805 | The selection screen (display file) | Available (SCSRC) -- staged with this module |
| MENUCTL | SFC805 | Screen control lines | Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SCHUALL1 | SFC805 | Institution's school records (franchise gate) | Available; definition staged (SCHUALL1.lf in _SUBPROGRAMS) |
| SFCMST | SFC805 | Franchise master (centre existence) | Not found (file definition not staged) |
| SFRUAL | SFC805 | Franchise authorization (centre access) | Not found (file definition not staged) |
| SXMEAPL2 | SFC805 | Exam applications (candidate existence) | Not found (file definition not staged) |
| SGMEXML1 | SFC805 | Exam master lookup (exam code validation) | Not found (file definition not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SFC805' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Enter an exam centre | The (institution, centre) pair must exist in the franchise-authorization file SFRUAL | A real per-centre authorization check exists in the staged screen program (message 3); a centre not in SFRUAL cannot be selected |
| Submit the report job | No password, ticket, or re-check in the staged source | The batch job SFC805JQ is not staged: its internal checks are Unable to determine from source code |

Notes:

- The CLP auth pattern is SGM580 with the exact PRGNM 'SFC805' (the module's
  own program name; no cross-naming quirk), minimum level 1, group 'SCH'.
  The signed-in user ID is retrieved with RTVUSRPRF immediately before the
  check.
- Unlike a purely listing module, this one does submit a batch job
  (SBMJOB SFC805JQ) after accept and announces it (MSGJOBQ); the job queue is
  the one configured for the menu (option 8228 via MENU16).
- The menu-control chain on the screen is not a gate (its miss indicator is
  never tested).
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
parentheses after the text in the source). Text is verbatim from the source.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 1 | Blank for all Exam Centre | Centre left blank: defaults the centre description to "all exam centres" (not an error) |
| 2 | Exam centre does not exist, please check. | Entered/searched centre not in the franchise master SFCMST |
| 3 | You are not authorised to access this exam centre. | The (institution, centre) pair not in the franchise-authorization file SFRUAL |
| 4 | Exam Period must not be blank. | Period left blank |
| 5 | No candidate found for this PERIOD. | No exam-application record for the (centre, period) |
| 6 | Invalid date keyed in. | The period does not form a real calendar month (SGM525 failure) |
| 7 | Examination Code must not be blank. | Code left blank |
| 8 | Examination Code not found, please check. | Entered code not in the exam master SGMEXML1 |
| 9 | Please select by 'X' only. | No report type marked, or a report option marked with anything other than X |

All nine defined messages are referenced by the staged screen program (there
are no dead message strings in this module's message table).

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Report generator not staged | SFC805JQ (the batch job that assembles, filters, lays out and spools the pre-exam preparation report) is not staged; every aspect of the report content is Unable to determine from source code | BR-013; US-004 |
| Exam-code search not staged | SXM505 (Cmd 03 exam-code selection) is not staged; the screen it presents cannot be documented | BR-007; US-002 |
| Master file definitions not staged | SFCMST, SFRUAL, SXMEAPL2 and SGMEXML1 layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | BR-005 to BR-010 |
| Franchise gate constants opaque | The franchise flag value 'Y' and the school code 150 that enable the report-type selection are not explained in the staged source; their business meaning is Unable to determine from source code | BR-004; US-001 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | BR-005 to BR-011 |
| Period first-of-month construction overlaps | As staged, the date-build subfields overlap so that writing day 01 overwrites the year-month digits; under literal column semantics the derived date would be invalid and every period rejected. The identical idiom exists in the working sibling module SST959 (S690), so this is most likely a staging artifact and the live system treats the date as the first of the entered month. Actual runtime behaviour: Unable to determine from source code | BR-008; US-002 |
| Job-queue status unchecked | The controller submits the job and calls MSGJOBQ but does not check whether the submission succeeded; a failed submission surfaces through MSGJOBQ only | BR-013; US-003 |
| Staged RPG sequence-area markers corrupted | Columns 2 and 5 change markers are invalid bytes in the staged copy (shown as '~' in the Complete Functional Specification Appendix B); the logic was verified from column 7 onward (286 lines, 64 comment lines, 0 commented-out lines) | all |

## 12. Considerations for Modernisation

1. **Recover or rebuild SFC805JQ** (and, if needed, SXM505) so the report
   pipeline -- selection filters, report layout, spool destination and the two
   report variants (by candidates / by teachers) -- is documented before any
   replacement is scoped.
2. **Run accept-only validations on accept**, so a plain Enter never produces
   error messages.
3. **Document or remove the franchise gate constants** (the franchise flag
   value 'Y' and the school code 150) that decide whether the report-type
   selection is available, or derive them from a maintained configuration.
4. **Check the job submission result** (SBMJOB) and surface a failed
   submission to the user, rather than relying only on the MSGJOBQ announcer.
5. **Replace the shared date utilities** (DATE10, DAT507, SGM525) and the
   overlapping-subfield date construction with native IBM i date handling.
6. **Stage the master file definitions** (SFCMST, SFRUAL, SXMEAPL2, SGMEXML1)
   so the field-level behaviour of the centre, authorization, candidate and
   exam-code checks can be fully documented.

---

## 9. User Stories

# Lic/Sat Pre-Exam Preparation Rpt

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Lic/Sat
Pre-Exam Preparation Rpt module (SFC805CL/SFC805) from the perspective of the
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
| Module | Lic/Sat Pre-Exam Preparation Rpt (S693) |
| Primary Program | SFC805 |
| Controller | SFC805CL |
| Display file | SFC805FM |
| Batch job program | SFC805JQ -- submitted by SBMJOB after accept; not staged, so the report content is Unable to determine from source code |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Licensee/Satellite (franchise) examination preparation |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC805CL.CLP, SFC805.RPG, SFC805FM.DSPF (staged) |

---

## Story Map Overview

The 4 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check and franchise gate) |
| Epic 2: Choosing the Criteria | US-002 | Exam centre, examination period, examination code and the report-type selection |
| Epic 3: Selecting and Accepting | US-003 | Accept to submit the report job, or return without submitting |
| Epic 4: Report Generation | US-004 | The batch job generates the pre-exam preparation report |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Lic/Sat Pre-Exam Preparation Rpt" (S No 693; option number not confirmed from
source). Entry is protected by the standard school-user access check (user
group 'SCH', minimum access level 1, program name 'SFC805').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SFC805CL |

---

## Epic 1: Access

---

### US-001 | Open the Lic/Sat Pre-Exam Preparation Rpt Selection Screen

**As a** school administration user,
**I want to** open the "Lic/Sat Pre-Exam Preparation Rpt" selection screen,
**so that** I can prepare the pre-exam preparation report for a Licensee/
Satellite exam centre.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SFC805'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SFC805', the title "Print Lic/Sat Pre Exam Preparation-Rpt", the current
  date in the header (the time area is displayed blank as coded), the
  "Exam Centre.......:", "Examination Period:" and "Examination Code..:"
  fields, and the legends 'Cmd 01 = Return', 'Cmd 02 = Srch Store',
  'Cmd 03 = Srch Exam Code' and 'Cmd 07 = Accept'.
- Given the screen opens, then the current system date is shown in the header
  (filled by the shared date program DATE10).
- Given my institution does not hold a qualifying franchise school record,
  note the gate: the two report-type selection options ("Summary Report By
  Examination Candidates" and "Summary Report By Teaching Teachers") are shown
  only when the institution's school scan finds a franchise record flagged as
  a franchise (flag 'Y') with the school code 150; otherwise those options are
  not displayed. The business meaning of the flag and code 150 is Unable to
  determine from source code.
- Given I am on the screen, then nothing is submitted until I press Cmd 07
  (Accept) with all validations passing.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (interactive
screen, report as a batch job), BR-003 (header date), BR-004 (franchise gate)
-- Business Rules Wiki section 4

#### User Interface

**Screen:** Lic/Sat Pre-Exam Preparation Rpt -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen title: 'Print Lic/Sat Pre Exam
Preparation-Rpt')

Row 1 shows the program reference 'SFC805' at column 3, a control line at
column 18, "Date:" at column 65 and the current date with century at column 71
(dd/mm/yyyy). Row 2 shows the reverse-video title at column 18 and "Time:" at
column 65 with the time area at column 71. Row 4 shows "To Print Listing For:".
Row 5 carries the exam-centre field with its name; row 7 the examination
period (with "( YYYYMM )"); row 9 the examination code and its name. Row 12
shows "'X' To Select Report To Print:"; row 14 the "Summary Report By
Examination Candidates" option; row 16 the "Summary Report By Teaching
Teachers" option. The red error line is at row 19; a second control line sits
at row 21. Command legends: 'Cmd 01 = Return' at row 22 column 2,
'Cmd 02 = Srch Store' at row 22 column 31, 'Cmd 03 = Srch Exam Code' at row 22
column 57 and 'Cmd 07 = Accept' at row 23 column 31.

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Exam Centre, Period, Exam Code and Report Type

**As a** school administration user,
**I want to** choose the exam centre, the examination period, the examination
code and which report(s) to print,
**so that** the pre-exam preparation report targets exactly the examination
I mean.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen is open, then the exam centre is optional: leaving it blank
  means the report covers all exam centres (the centre name shows "Blank for
  all Exam Centre" and no error is raised).
- Given I press Cmd 02 (Srch Store), then the school-enquiry program SFC667
  opens; if it returns a centre, the centre name is shown beside the field; if
  it returns nothing, the field is simply blanked. (What SFC667 itself presents
  is outside this module's staged members.)
- Given I enter or select an exam centre that is not in the franchise master,
  then "Exam centre does not exist, please check." is shown and the centre
  field is locked.
- Given I enter or select an exam centre for which my institution is not
  authorized, then "You are not authorised to access this exam centre." is
  shown and the centre field is locked.
- Given I leave the examination period blank, then "Exam Period must not be
  blank." is shown and the period field is locked.
- Given I enter a period that does not form a real calendar month, then
  "Invalid date keyed in." is shown and the period field is locked.
- Given I enter both a centre and a period for which no candidate exists,
  then "No candidate found for this PERIOD." is shown and the period field is
  locked (this check is skipped when the centre is blank).
- Given I leave the examination code blank, then "Examination Code must not be
  blank." is shown and the code field is locked.
- Given I press Cmd 03 (Srch Exam Code), then the exam-code selection program
  SXM505 opens; when it returns a code, the exam number and name are shown.
  (What SXM505 itself presents is Unable to determine from source code -- not
  staged.)
- Given I enter an exam code that is not in the exam master, then
  "Examination Code not found, please check." is shown and the code field is
  locked.
- Given I mark no report type, then "Please select by 'X' only." is shown and
  both option fields are locked; given I mark a report option with anything
  other than X, then the same message is shown and that option field is
  locked.

**Business Rules Covered:** BR-005 (centre optional, exists, authorized),
BR-006 (Cmd 02 school search), BR-007 (Cmd 03 exam-code search), BR-008
(period mandatory and valid), BR-009 (candidate exists), BR-010 (code
mandatory and exists), BR-011 (report-type selection) -- Business Rules Wiki
section 4

#### User Interface

**Fields:** 'Exam Centre.......:' with the 3-digit centre at row 5 column 35
(zero-decimal) and the centre name at column 41 (pink); 'Examination Period:'
with the 6-digit period at row 7 column 35 and "( YYYYMM )" at column 43;
'Examination Code..:' with the 8-character code at row 9 column 35, the exam
number at column 44 and the exam name at row 10 column 35 (pink). The report
type options are "'X' To Select Report To Print:" (row 12), "Summary Report By
Examination Candidates" (row 14, one-character X field at column 15) and
"Summary Report By Teaching Teachers" (row 16, one-character X field at column
15). Error text appears on the red line at row 19.

---

## Epic 3: Selecting and Accepting

---

### US-003 | Accept to Submit the Report Job, or Return

**As a** school administration user,
**I want to** accept my chosen criteria to have the report job submitted, or
return without submitting,
**so that** I control exactly when the pre-exam preparation report is
generated.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given all criteria are valid and I press Cmd 07 (Accept), then the chosen
  report type is determined and returned to the controller: candidates only
  maps to type 1, teachers only to type 2, and both to type 3.
- Given I press Cmd 07 with a validation failure still present, then the
  error is shown, the affected field is locked, and the screen re-displays
  without submitting anything.
- Given I press Cmd 01 (Return) at any time, then the module ends with the
  cancel outcome and no job is submitted.
- Given all criteria are valid and I press any other key, then the screen
  simply re-displays.

**Business Rules Covered:** BR-012 (Cmd 07 returns the chosen report type;
Cmd 01 cancels), BR-011 (report-type mapping) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Accept' legend is at row 23 column 31 and 'Cmd 01 = Return' at
row 22 column 2.

---

## Epic 4: Report Generation

---

### US-004 | Have the Pre-Exam Preparation Report Generated in Batch

**As a** school administration user,
**I want the pre-exam preparation report to be generated in batch after I
accept,
**so that** the report for the chosen examination centre, period, exam and
report type is produced without blocking my session.

**Priority:** P1 -- Should Have | **Confidence:** Low-Medium (the report
generator SFC805JQ is not staged)

#### Acceptance Criteria

- Given I accept with valid criteria, then the controller resolves the job
  queue configured for the menu (menu option 8228 via the menu-option program
  MENU16) and submits the batch job SFC805JQ to that job queue, passing the
  institution number, exam centre, examination period, exam number and report
  type as the job's parameters.
- Given the job is submitted, then the controller calls the shared
  job-queue announcer MSGJOBQ for 'SFC805JQ' to report the submitted job's
  queue status.
- Given the report itself is required, note the gap: SFC805JQ is not staged,
  so how the report is filtered, laid out and spooled for each report type is
  Unable to determine from source code.
- Given I returned from the screen (Cmd 01), then no job is submitted at all.

**Business Rules Covered:** BR-013 (job queue resolution, SBMJOB submission,
MSGJOBQ announcement; report content not staged) -- Business Rules Wiki
section 4

#### User Interface

No further screen: the report is generated by the batch job after the screen
is accepted. The only on-screen feedback staged here is the MSGJOBQ
job-queue announcement for the submitted job.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| Report generator not staged | SFC805JQ (the batch job that assembles, filters, lays out and spools the pre-exam preparation report) is not staged; every aspect of the report content is Unable to determine from source code | US-004 |
| Exam-code search not staged | SXM505 (Cmd 03 exam-code selection) is not staged; the screen it presents cannot be documented | US-002 |
| Master file definitions not staged | SFCMST, SFRUAL, SXMEAPL2 and SGMEXML1 layouts are not in staging; field lists beyond the names referenced by this program cannot be documented | US-002 |
| Franchise gate constants opaque | The franchise flag value 'Y' and the school code 150 that enable the report-type selection are not explained in the staged source; their business meaning is Unable to determine from source code | US-001 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | US-002 |
| Period first-of-month construction overlaps | As staged, the date-build subfields overlap so that writing day 01 overwrites the year-month digits; under literal column semantics the derived date would be invalid and every period rejected. The identical idiom exists in the working sibling module SST959 (S690), so this is most likely a staging artifact; runtime behaviour is Unable to determine from source code | US-002 |
| Job-queue status unchecked | The controller submits the job and calls MSGJOBQ but does not check whether the submission succeeded | US-003 |

---

## Considerations for Modernisation

1. **Recover or rebuild SFC805JQ** (and, if needed, SXM505) so the report
   pipeline -- selection filters, report layout, spool destination and the two
   report variants (by candidates / by teachers) -- is documented before any
   replacement is scoped.
2. **Run accept-only validations on accept**, so a plain Enter never produces
   error messages.
3. **Document or remove the franchise gate constants** (the franchise flag
   value 'Y' and the school code 150) or derive them from a maintained
   configuration.
4. **Check the job submission result** (SBMJOB) and surface a failed
   submission to the user.
5. **Replace the shared date utilities** (DATE10, DAT507, SGM525) and the
   overlapping-subfield date construction with native IBM i date handling.
6. **Stage the master file definitions** (SFCMST, SFRUAL, SXMEAPL2, SGMEXML1)
   so the field-level behaviour of the checks can be fully documented.

---

## 9A. Embedded ERD (Business View)

# Lic/Sat Pre-Exam Preparation Rpt

## Entity Relationship Diagram (Business View)

> **Module:** Lic/Sat Pre-Exam Preparation Rpt (SFC805CL / SFC805)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SCHUALL1, SFCMST, SFRUAL, SXMEAPL2, SGMEXML1, MENUCTL
> (all read); SFC805JQ (the batch report generator, output not staged);
> SFC805FM (display file, not an entity)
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
| FRANCHISE_SCHOOL | SCHUALL1 | Institution number (SETLL positions on the institution number from the access check) | The signed-in institution's school records; a franchise flag and a school code (150) gate whether the report-type selection is shown |
| FRANCHISE_MASTER | SFCMST | Centre number (3 digits) | Exam-centre existence check and centre-name fill |
| FRANCHISE_AUTHORIZATION | SFRUAL | (Institution number, centre number) | Authorizes the user's institution to the entered exam centre |
| EXAM_APPLICATION | SXMEAPL2 | (Centre number, period) | Candidate-existence check for the chosen centre and period |
| EXAM_MASTER | SGMEXML1 | Exam code | Exam code, number and name; Cmd 03 lookup and code validation |
| REPORT_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted selection: institution, centre, period, exam number and report type, handed to the batch job |
| REPORT_OUTPUT | (SFC805JQ spooled report) | n/a | The generated pre-exam preparation report; produced by the unstaged batch job |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |

Note: this module writes no master data file from the staged members. The only
staged side effect is the submission of the batch job SFC805JQ; the report it
produces (REPORT_OUTPUT) is outside the staged source: Unable to determine
from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    FRANCHISE_SCHOOL ||--o| FRANCHISE_MASTER : "the scanned franchise school matches a centre in the master"
    FRANCHISE_MASTER }o--|| FRANCHISE_AUTHORIZATION : "a centre is authorized for an institution"
    FRANCHISE_MASTER ||--o{ EXAM_APPLICATION : "one centre holds examination applications per period"
    EXAM_MASTER ||--o| REPORT_REQUEST : "the entered exam code filters the report"
    FRANCHISE_MASTER ||--o| REPORT_REQUEST : "the entered centre scopes the report"
    EXAM_APPLICATION ||--o| REPORT_REQUEST : "a candidate must exist for the centre and period"
    MENU_CONTROL ||--o| REPORT_REQUEST : "control record read once at start"
    REPORT_REQUEST ||--|| REPORT_OUTPUT : "SFC805JQ produces the report for the chosen criteria"

    FRANCHISE_SCHOOL {
        numeric INSTITUTION_NO "INNUMB 5 0, the signed-in institution from SGM580"
        char FRANCHISE_FLAG "SCHDFS, must be Y for the gate"
        numeric SCHOOL_CODE "STRNUM, must equal 150 for the gate"
    }

    FRANCHISE_MASTER {
        numeric CENTRE_NO_PK "STRNO 3 0, the exam centre"
        string CENTRE_NAME "SFFRDS, shown beside the centre field"
    }

    FRANCHISE_AUTHORIZATION {
        numeric INSTITUTION_NO "INNUMB, part of the authorization key"
        numeric CENTRE_NO "STRNO, part of the authorization key"
    }

    EXAM_APPLICATION {
        numeric CENTRE_NO "STRNO, part of the key"
        numeric PERIOD "6 0, part of the key"
    }

    EXAM_MASTER {
        string EXAM_CODE_PK "EXAM 8A, the entered exam code"
        numeric EXAM_NO "SXMNUM 6 0, returned to the controller"
        string EXAM_NAME "SXMNAM, shown on screen"
    }

    REPORT_REQUEST {
        numeric INSTITUTION_NO "INNUMB 5 0"
        numeric CENTRE_NO "STRNO 3 0, zero means all exam centres"
        numeric PERIOD "6 0, YYYYMM"
        numeric EXAM_NO "EXMNUM 6 0"
        char REPORT_TYPE "1 by candidates, 2 by teachers, 3 both"
    }

    REPORT_OUTPUT {
        string CONTENT "produced by SFC805JQ, Unable to determine from source code"
    }

    MENU_CONTROL {
        string CONTROL_LINE "same-named fields fill the screen control lines"
    }
```

## 3. Entity Definitions

### 3.1 FRANCHISE_SCHOOL (SCHUALL1)

Logical file SCHUALL1, input, externally described, keyed. The program
positions with SETLL on the institution number (the 5-digit institution number
returned by the access check) and reads forward; per record it tests the
franchise flag (SCHDFS) for 'Y' and the school code (STRNUM) for 150.
Referenced fields: the institution-number key, SCHDFS (franchise flag, 1A),
STRNUM (school code, compared to 150). Role: the franchise gate that decides
whether the report-type selection options are displayed. Definition staged
(SCHUALL1.lf in _SUBPROGRAMS); the full key and remaining fields are Unable to
determine from source code.

### 3.2 FRANCHISE_MASTER (SFCMST)

Physical file SFCMST, input, externally described, keyed by the 3-digit centre
number. Referenced fields: STRNO (centre number, 3 0, the key), SFFRDS
(franchise description / centre name, shown beside the centre field). Role:
existence check for an entered exam centre (both for a keyed centre and for a
centre returned by Cmd 02) and the centre-name fill. Definition Not found.

### 3.3 FRANCHISE_AUTHORIZATION (SFRUAL)

Physical file SFRUAL, input, externally described, keyed by the (institution
number, centre number) pair. The program CHAINs on this two-part key only when
an exam centre has been entered; a miss means the user's institution is not
authorized for that centre. Definition Not found: no other fields are
referenced by the staged program.

### 3.4 EXAM_APPLICATION (SXMEAPL2)

Physical file SXMEAPL2, input, externally described, keyed by (centre number,
period). Referenced fields: STRNO (centre number, 3 0) and PERIOD (6 0), which
form the two-part key used by SETLL/READE. Role: the candidate-existence check
-- when both a centre and a period are supplied, at least one record must
exist for that key. Definition Not found.

### 3.5 EXAM_MASTER (SGMEXML1)

Lookup file SGMEXML1, input, externally described, keyed by the exam code.
The program CHAINs on the entered exam code at Cmd 03 time and again at
validation time; on a hit the exam number (SXMNUM, 6 0) and exam name (SXMNAM)
are read. Role: Cmd 03 lookup and the exam-code validation. Definition Not
found.

### 3.6 REPORT_REQUEST (no physical file -- logical parameter set)

The accepted selection handed to the batch job: the institution number
(5 0, from the access check), the exam centre (3 0, zero meaning all exam
centres), the examination period (6 0, YYYYMM), the exam number (6 0) and the
report type (1 = by candidates, 2 = by teachers, 3 = both). This parameter set
is the whole "record" of the module's request side; the controller converts the
numeric values to character form before submitting the job.

### 3.7 REPORT_OUTPUT (SFC805JQ spooled report)

The pre-exam preparation report produced by the batch job SFC805JQ for the
chosen criteria. SFC805JQ is not staged: the report's content, filters, layout
and spool destination are Unable to determine from source code. The staged
evidence for the output is the SBMJOB submission and the MSGJOBQ announcement
for the job name 'SFC805JQ'.

### 3.8 MENU_CONTROL (MENUCTL)

Control file read once at start: CHAIN under the literal key 1 (miss indicator
99 never tested). Same-named fields merge into the display file's control
lines (rows 1 and 22). Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

## 4. Relationship Descriptions

- FRANCHISE_SCHOOL to FRANCHISE_MASTER (one-to-zero-or-one): the franchise
  scan reads the institution's school records; a franchise school corresponds
  to a centre in the franchise master.
- FRANCHISE_MASTER to FRANCHISE_AUTHORIZATION (many-to-one): a centre is
  authorized for a given institution; the authorization record is keyed by the
  (institution, centre) pair.
- FRANCHISE_MASTER to EXAM_APPLICATION (one-to-many): one centre holds many
  examination-application records, one per period.
- EXAM_MASTER to REPORT_REQUEST (one-to-zero-or-one): the entered exam code is
  the request's exam filter and must exist in the exam master.
- FRANCHISE_MASTER to REPORT_REQUEST (one-to-zero-or-one): the entered centre
  scopes the report; blank means all centres.
- EXAM_APPLICATION to REPORT_REQUEST (one-to-zero-or-one): when a centre and
  period are supplied, a candidate record must exist for that key.
- MENU_CONTROL to REPORT_REQUEST (one-to-zero-or-one): the control record is
  read once at start of every run.
- REPORT_REQUEST to REPORT_OUTPUT (one-to-one): on accept, SFC805JQ produces
  the report for the chosen criteria (content Unable to determine from source
  code).

## 5. Key Design Notes

- Read-only with respect to all master files: the staged screen program only
  CHAINs, SETLLs and READs; no UPDATE, INSERT or DELETE appears anywhere in
  the staged source.
- The only staged side effect is the submission of the batch job SFC805JQ (and
  the MSGJOBQ announcement); the report itself is produced outside the staged
  source.
- The exam centre is optional: a blank centre (zero) means all exam centres and
  skips both the authorization check and the candidate-existence check.
- The report type (1, 2 or 3) is derived from the two X-selection options on
  accept; it is the only value the screen contributes to the report content
  alongside the institution, centre, period and exam number.
- The franchise gate (SCHUALL1 flag 'Y' and code 150) is a display-level gate:
  it decides whether the report-type selection options are visible, not whether
  the report can be submitted.

## 6. Known Gaps and Migration Notes

- File definitions SFCMST, SFRUAL, SXMEAPL2 and SGMEXML1 are not staged: field
  lists beyond the names referenced by this program, and all key structures
  beyond the observed usage, are Unable to determine from source code.
- SCHUALL1's staged definition is a logical file (SCHUALL1.lf); the underlying
  physical file and the meaning of the franchise flag (SCHDFS) and the school
  code (STRNUM = 150) are not stated in the staged source.
- SFC805JQ (the report generator) and SXM505 (the exam-code search) are not
  staged: the report content and the search screen cannot be documented.
- Exam-period date construction: as staged, the subfields TEMMM (columns 1-60)
  and TEMDD (columns 7-80) of the 80-digit date field overlap, so the day-01
  write overwrites the year-month digits; the identical idiom in the working
  sibling module SST959 suggests a staging artifact. Migration to native IBM i
  date handling removes the risk entirely.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SFC805CL_LicSat_PreExam_Preparation_Rpt); Business View v2 standard |

---

## 10. Validation Rules

All validations run in the screen program on every screen pass after EXFMT
(they are not gated on the accept key -- O5); a failure loads the message onto
the red error line (row 19), sets the affected field lock indicator, and
re-displays the screen. The field lock indicators (21 Exam Centre, 22 Exam
Period, 23 Exam Code, 24 by-candidates option, 25 by-teachers option) are
cleared before each display pass (MOVEA '0000000' *IN,21 and
*IN,28 after every EXFMT; the error line is blanked at the same point).

The Cmd 02 and Cmd 03 branches may return to START directly after their own
lookup (centre name fill, error, or blank), so the full validation set runs on
the following screen pass.

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) |
|---|---|---|---|---|
| V1 | Exam Centre exists (when entered) | STRNO non-zero; CHAIN SFCMST | "Exam centre does not exist, please check." (ERR 02) | Exam Centre (21) |
| V2 | User authorized for the Centre (when entered) | CHAIN SFRUAL on (INNUMB, STRNO) | "You are not authorised to access this exam centre." (ERR 03) | Exam Centre (21) |
| V3 | Exam Period entered | PERIOD zero test | "Exam Period must not be blank." (ERR 04) | Exam Period (22) |
| V4 | Period forms a real calendar month | First-of-month date (day 01) built and checked by SGM525 | "Invalid date keyed in." (ERR 06) | Exam Period (22) |
| V5 | Candidate exists for Centre and Period (when both entered) | SETLL + READE SXMEAPL2 on (STRNO, PERIOD) | "No candidate found for this PERIOD." (ERR 05) | Exam Period (22) |
| V6 | Exam Code entered | EXAM blank test | "Examination Code must not be blank." (ERR 07) | Exam Code (23) |
| V7 | Exam Code exists (when entered) | CHAIN SGMEXML1 by the code | "Examination Code not found, please check." (ERR 08) | Exam Code (23) |
| V8 | Report type selected | BYPER blank AND BYTCH blank | "Please select by 'X' only." (ERR 09) | both options (24, 25) |
| V9 | Report option valid | An option marked with anything other than X | "Please select by 'X' only." (ERR 09) | the marked option (24 or 25) |

After V9, the accept test runs (NKG, line 252): if Cmd 07 (KG) was not
pressed, the screen simply re-displays; if it was, the report type is set
(both = 3, candidates = 1, teachers = 2) and the program returns. Cancel
(Cmd 01 / KA) is handled before all of the above.

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | AS/400 user id retrieved by the controller (RTVUSRPRF); the institution number INNUMB (5 0) returned by SGM580 is passed in as the entry parameter; SDS fields QJOBN (244-253) and QUSER (254-263) are available but not read by the staged logic |
| Exam Centre | SFCMST row keyed by the 3-digit centre: centre number STRNO, centre name SFFRDS |
| Centre authorization | SFRUAL row keyed by (INNUMB, STRNO); a miss blocks the entered centre |
| Exam | SGMEXML1 row keyed by the 8-character code EXAM: exam number SXMNUM (6 0), exam name SXMNAM |
| Candidate existence | SXMEAPL2 rows keyed by (STRNO, PERIOD); at least one row must exist when a centre and period are both supplied |
| Franchise school record | SCHUALL1 row for the institution (SETLL on INNUMB): franchise flag SCHDFS ('Y') and school code STRNUM (compared to 150) gate the report-type options (indicator 14) |
| Selection window | PERIOD (6 0, YYYYMM) and the derived first-of-month date (XYYMM / ZYYMM) |
| Run outcome | KEY1 = 'KA' (cancel) / blank (accept); TYPE = 1, 2 or 3 |
| Report request | Institution, centre (0 = all), period, exam number and report type -- the SBMJOB parameter set of SFC805JQ |
| Menu control record | MENUCTL record CHAINed under key 1 at start; same-named CTLCTR/CTLSCR fields fill the screen control lines (O4) |

## 12. Database Analysis

The staged source reads seven files and writes none.

### 12.1 SFC805FM (display file)

Workstation display file (F-spec E WORKSTN, file reference SFC805FMCF), single
record SCRN1. The file-level PRINT attribute is referenced by no output
specification in the staged program; ROLLUP(88) and ROLLDOWN(89) are defined
but not used.

### 12.2 MENUCTL (menu control file)

Input, externally described (UC), unkeyed; CHAIN under the literal key 1 at
start (miss indicator 99 not tested). Same-named CTLCTR / CTLSCR fields fill
the screen control lines (rows 1 and 21). Available (CTLSRC); definition
staged (MENUCTL.pf in _SUBPROGRAMS).

### 12.3 SCHUALL1 (franchise school records)

Input, externally described, keyed. SETLL + READE on the institution number
(INNUMB) at start; per record the franchise flag (SCHDFS) is tested for 'Y'
and the school code (STRNUM) for 150; a match sets indicator 14 and proceeds
to the screen. Logical definition staged (SCHUALL1.lf in _SUBPROGRAMS);
fields beyond the referenced ones are Unable to determine from source code.

### 12.4 SFCMST (franchise master)

Input, externally described, keyed by the 3-digit centre (STRNO). CHAINed at
Cmd 02 time (indicator 89) and at validation time (indicator 99); on a hit
SFFRDS (centre name) is read. Definition Not found: beyond the referenced
fields the layout and full key are Unable to determine from source code.

### 12.5 SFRUAL (franchise authorization)

Input, externally described, keyed by the (INNUMB, STRNO) pair. CHAINed only
when an exam centre has been entered (indicator 96); a miss blocks the centre.
Definition Not found (no other fields referenced).

### 12.6 SXMEAPL2 (exam application file)

Input, externally described, keyed by (STRNO, PERIOD). SETLL + READE for the
candidate-existence check when a centre and period are both supplied
(indicator 98). Definition Not found (no other fields referenced).

### 12.7 SGMEXML1 (exam master lookup)

Input, externally described, keyed by the exam code (EXAM). CHAINed at Cmd 03
time and again at validation time (indicator 95); on a hit SXMNUM (6 0) and
SXMNAM are read. Definition Not found.

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full entity relationship diagram and entity definitions are in section
9A (Embedded ERD), which is the complete standalone ERD embedded verbatim.

Second-level reads inside called utilities: INVDAT (DATE10); the files of the
staged SFC667; and the files of the unstaged SXM505 and SFC805JQ.

## 13. Data Flow

```
Menu
  |
  v
SFC805CL
  |  RTVUSRPRF -> &ASUSR (user id)
  |  SGM580 ('SCH', &ASUSR, 1, 'SFC805', ...) -> &INNBR, &USRLVL, &CANCOD
  |  &CANCOD <> 'OK' -> end (no screen, no job)
  |
  |  CALL SFC805 (&INNBR, &STRNUM, &PERIOD, &EXMNUM, &TYPE, &KEY1)
  v
SFC805 (screen loop)
  |  reads:  SFC805FM (display), MENUCTL (control lines), SCHUALL1
  |          (franchise gate), SFCMST (centre existence + name), SFRUAL
  |          (centre authorization), SXMEAPL2 (candidate existence),
  |          SGMEXML1 (exam code check + number/name)
  |  writes: (none)
  |  calls:  DATE10 (date), SFC667 (centre search Cmd 02), SXM505
  |          (code search Cmd 03), DAT507 + SGM525 (period check)
  |  returns: &STRNUM (centre, 0 = all), &PERIOD, &EXMNUM,
  |           &TYPE = 1/2/3, &KEY1 = 'KA' (cancel) / blank (accept)
  |
  v
SFC805CL (continued)
  |  &KEY1 = 'KA' -> end (no job)
  |  CHGVAR &CTLQS 8228
  |  CALL MENU16 -> &CTLQAL (the option's job queue name)
  |  CHGVAR &JOBQ &CTLQAL
  |  CHGVAR &PERC/&STRC/&EXMC/&INNBRC (character forms)
  |  SBMJOB CMD(CALL PGM(SFC805JQ) PARM(&INNBRC &STRC &PERC &EXMC &TYPE))
  |           JOB(SFC805JQ) JOBQ(&JOBQ)
  |  CALL MSGJOBQ PARM('SFC805JQ')
  |  END: ENDPGM
  v
SFC805JQ (asynchronous batch job, not staged)
      -> pre-exam preparation report on the resolved job queue:
         Unable to determine from source code
```

## 14. User Interface Analysis

Screen SFC805FM (24 x 80, DSPSIZ 24 80 *DS3, CHGINPDFT, MSGLOC(24), PRINT
attribute unused, ROLLUP(88)/ROLLDOWN(89) unused). Key mapping: *INKA = F1 =
"Cmd 01 = Return", *INKB = F2 = "Cmd 02 = Srch Store", *INKC = F3 = "Cmd 03 =
Srch Exam Code", *INGK = F7 = "Cmd 07 = Accept". Green-screen title:
'Print Lic/Sat Pre Exam Preparation-Rpt'.

Layout:

| Row | Content |
|---|---|
| 1 | 'SFC805' (col 3, white); CTLCTR control line (reverse video, col 18, REFFLD CTLCTR MENUCTL); 'Date:' (col 65); SCDATE 8Y0 dd/mm/yyyy (col 71, yellow high intensity) |
| 2 | title reverse video (col 18); 'Time:' (col 65); the time named area (col 71, yellow high intensity) -- never filled by the program (O3) |
| 4 | 'To Print Listing For:' (col 15, underline, yellow) |
| 5 | 'Exam Centre.......:' (col 15); STRNO 3Y0 (col 35, EDTCDE(Z), cyan, reverse video + cursor under indicator 21); STRDSC 40A centre name (col 41, pink) |
| 7 | 'Examination Period:' (col 15); PERIOD 6Y0 (col 35, EDTCDE(Z), cyan, reverse video + cursor under indicator 22); '( YYYYMM )' (col 43, green) |
| 9 | 'Examination Code..:' (col 15); EXAM 8A (col 35, cyan, reverse video + cursor under indicator 23); EXMNUM 6Y0 (col 44, EDTCDE(Z)) |
| 10 | EXMDSC 40A exam name (col 35, pink) |
| 12 | 'X' To Select Report To Print:' (col 15, underline, yellow) |
| 14 | BYPER 1A (col 15, cyan, reverse video + cursor under indicator 24; hidden under indicator 14); 'Summary Report By Examination Candidates' (col 17, green; hidden under indicator 14) |
| 16 | BYTCH 1A (col 15, cyan, reverse video + cursor under indicator 25; hidden under indicator 14); 'Summary Report By Teaching Teachers' (col 17, green; hidden under indicator 14) |
| 19 | ERROR 60A message line (col 11, red) |
| 21 | CTLSCR control line (col 2, REFFLD CTLSCR MENUCTL, underline) |
| 22 | 'Cmd 01 = Return' (col 2); 'Cmd 02 = Srch Store' (col 31); 'Cmd 03 = Srch Exam Code' (col 57) |
| 23 | 'Cmd 07 = Accept' (col 31, red, blink, high intensity) |

Behaviour notes: the two report-type options and their labels are hidden
(DSPATR(ND)) under indicator 14, which the program sets only when the
institution's SCHUALL1 scan finds a record with the franchise flag 'Y' and
school code 150. KEEP is set, so keyed values stay displayed across passes.
Error indicators are cleared after every EXFMT (MOVEA *IN,21 and *IN,28), so
a corrected re-entry shows no stale locks. The time named area (row 2, col 71)
is never filled because the program's time field (TTIME) does not match the
display file's named area (TIME): O3.

## 15. Reports

This module produces no report of its own: the display file's PRINT attribute
is unused, and the program contains no printer file and no output
specifications other than the message table block (section 17). The output of
the module is the pre-exam preparation report generated by the batch job
SFC805JQ, submitted on accept to the job queue resolved by MENU16 (menu
option 8228). Its content, filters, layout and spool destination for the three
report types (1 = by examination candidates, 2 = by teaching teachers,
3 = both) are all Unable to determine from source code (SFC805JQ not staged).
The only report-related evidence in the staged source is the screen title
"Print Lic/Sat Pre Exam Preparation-Rpt", the report-type selection
("'X' To Select Report To Print:" and the two summary labels), the SBMJOB
SFC805JQ wiring, and the MSGJOBQ announcement.

## 16. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SFC805CL | Access check (user group 'SCH', minimum level 1, program 'SFC805') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SFC805 | SFC805CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | SFC805CL | Resolve the job queue from the menu option (8228) | Available (SCSRC) -- staged in SST930_Print_Student_IU_Transaction |
| SFC805JQ | SFC805CL (SBMJOB) | Batch report generator | Not found |
| MSGJOBQ | SFC805CL | Announce the submitted job's queue status | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DATE10 | SFC805 | Current system date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SFC667 | SFC805 | Exam centre (school) search (Cmd 02) | Available (SCSRC) -- staged in SFC667CL_LicensesSatellite_School_Enquiry |
| SXM505 | SFC805 | Exam code search (Cmd 03) | Not found |
| DAT507 | SFC805 | Date format conversion (YMD to DMY) for the period check | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SGM525 | SFC805 | Calendar date validity check (day/month/year) | Available (staged with real content in _SUBPROGRAMS) |

Second-level calls made by the staged utilities: DATE10 reads INVDAT; SFC667
(staged in SFC667CL_LicensesSatellite_School_Enquiry) reads its own files;
SXM505 and SFC805JQ are not staged.

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC805FM | SFC805 | The selection screen (display file; declares a PRINT attribute no staged output specification references) | Available (SCSRC) -- staged with this module |
| MENUCTL | SFC805 | Control record read once at start | Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SCHUALL1 | SFC805 | Institution's school records (franchise gate) | Available; definition staged (SCHUALL1.lf in _SUBPROGRAMS) |
| SFCMST | SFC805 | Franchise master (centre existence + name) | Not found (file definition not staged) |
| SFRUAL | SFC805 | Franchise authorization (centre access) | Not found (file definition not staged) |
| SXMEAPL2 | SFC805 | Exam applications (candidate existence) | Not found (file definition not staged) |
| SGMEXML1 | SFC805 | Exam master lookup (code validation + number/name) | Not found (file definition not staged) |
| INVDAT | DATE10 (second level) | Internal date source of DATE10 | Available; definition staged (SST930_Print_Student_IU_Transaction) |

## 17. Error Handling

- Message presentation: all validation failures MOVEL the message from the
  ERR E-table (block at RPG lines 275-286; the 'O* T A B L E S' and '**'
  lines are the structural markers of the table section, not commented-out
  code) into the 60-char ERROR field shown red on row 19, then SETON the
  field lock indicator(s) and GOTO START. The table defines nine texts, 01-09,
  and all nine are referenced by the staged program.
- Message inventory (verbatim, item number in parentheses): 1 "Blank for all
  Exam Centre" (the blank-centre default text, not an error); 2 "Exam centre
  does not exist, please check."; 3 "You are not authorised to access this
  exam centre."; 4 "Exam Period must not be blank."; 5 "No candidate found for
  this PERIOD."; 6 "Invalid date keyed in."; 7 "Examination Code must not be
  blank."; 8 "Examination Code not found, please check."; 9 "Please select by
  'X' only."
- Utility-supplied text: SGM580's rejection presentation is its own (the
  controller ends silently on a non-OK code); MSGJOBQ presents the
  job-queue status of 'SFC805JQ' on its own screen.
- Unchecked conditions: the MENUCTL chain sets indicator 99 without testing
  it; there is no file-status or program-status handling anywhere in the RPG;
  the CLP has no MONMSG and no return-code checks around SGM580, MENU16,
  SBMJOB or MSGJOBQ -- a failed job submission surfaces through the MSGJOBQ
  announcement only (O7).
- Recovery: none needed -- the staged source creates no work members and no
  overrides, so there is nothing to clean up on any exit path.

## 18. Security

Layer 1 (menu entry): SGM580 with user group 'SCH', minimum access level 1,
program 'SFC805' -- its own name, so there is no cross-naming quirk like the
SWS556/SGM664 pattern seen in some sibling modules. Failure = silent end. The
signed-in user id is retrieved with RTVUSRPRF immediately before the check.

Layer 2 (data scope): the staged screen contains a real per-centre
authorization check: when an exam centre is entered, the (institution,
centre) pair is CHAINed to SFRUAL and a miss raises message 3 and locks the
centre field. The menu-control chain on the screen is not a gate (its miss
indicator is never tested).

Layer 3 (report job): no password, ticket, or re-check in the staged source;
the batch job SFC805JQ is submitted to the resolved job queue after accept and
announced by MSGJOBQ, but its internal checks are Unable to determine from
source code (program not staged).

Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU["Music School Administration menu S693"] --> CLP["SFC805CL"]
    CLP --> SGM580["SGM580 access check"]
    CLP --> RPG["SFC805 interactive RPG"]
    CLP --> MENU16["MENU16 job queue lookup, option 8228"]
    CLP --> SFC805JQ["SFC805JQ batch report job via SBMJOB, not staged"]
    CLP --> MSGJOBQ["MSGJOBQ queue status announcement"]
    RPG --> DATE10["DATE10 date with century"]
    RPG --> SFC667["SFC667 centre search, Cmd 02"]
    RPG --> SXM505["SXM505 exam code search, Cmd 03, not staged"]
    RPG --> DAT507["DAT507 date conversion"]
    RPG --> SGM525["SGM525 date validity"]
```

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M["Menu invocation"] --> CL["SFC805CL CL wrapper"]
    CL --> R["SFC805 interactive RPG"]
    CL --> U1["SGM580 access check"]
    CL --> U2["MENU16 job queue lookup"]
    CL --> B["SFC805JQ batch report job, not staged"]
    CL --> U3["MSGJOBQ queue announcement"]
    R --> F1["SFC805FM display screen"]
    R --> F2["MENUCTL control record"]
    R --> F3["SCHUALL1 franchise gate"]
    R --> F4["SFCMST franchise master"]
    R --> F5["SFRUAL centre authorization"]
    R --> F6["SXMEAPL2 candidate existence"]
    R --> F7["SGMEXML1 exam master lookup"]
    R --> U4["Date helpers: DATE10, DAT507, SGM525"]
    R --> U5["SFC667 centre search / SXM505 code search"]
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SFC805FM) with four recognized
  commands (Cmd 01 Return, Cmd 02 Srch Store, Cmd 03 Srch Exam Code, Cmd 07
  Accept), two report-type X options that are display-gated by indicator 14,
  and no subfile.
- Application logic: a single validated screen loop (SFC805) that turns user
  input into an accepted report request (institution, centre, period, exam
  number, type); all data access is read-only existence/authorization
  checking and display enrichment.
- Orchestration: the CL wrapper owns the access gate (SGM580), the screen
  call, and -- on accept -- the job-queue resolution (MENU16), the batch-job
  submission (SBMJOB SFC805JQ) and the queue-status announcement (MSGJOBQ).
- Report: produced asynchronously by SFC805JQ on the resolved job queue (not
  staged): Unable to determine from source code.
- Lookup services: shared date utilities (DATE10, DAT507, SGM525); MENUCTL
  for the screen control lines; SFC667/SXM505 for the centre and code
  searches.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5.2 (also embedded Business Rules wiki section 5) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and Section 12.8 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

### 23.1 Code Complexity

- The interactive program is a single screen loop (286 staged lines, 64
  column-7 '*' comment lines, 0 column-7 '-' lines -- no commented-out code),
  seven file references, no subroutines and five utility calls. Complexity is
  low; the densest logic is the period validation and the candidate-existence
  scan.
- The CL wrapper is the standard Yamaha listing family pattern (SGM580 gate,
  screen call, and on accept MENU16 job-queue lookup, SBMJOB, MSGJOBQ) --
  unlike the synchronous sibling SST959 (S690), this module submits an
  asynchronous batch job for the report.

### 23.2 Notable Patterns and Defects

- O1 (overlapping date-build subfields): the first-of-month construction
  (lines 164-175) uses TEMDAT (columns 1-80), TEMMM (columns 1-60) and TEMDD
  (columns 7-80) -- overlapping subfields. Z-ADD PERIOD into TEMMM writes the
  year-month at columns 55-60, but the following Z-ADD 01 into TEMDD
  (columns 7-80) zeros columns 7-78, overwriting the year-month digits; under
  literal column semantics the derived date would be 00000001 (invalid) and
  SGM525 would reject every period with message 6. The identical idiom exists
  in the working sibling module SST959 (S690), so the staged layout is most
  likely a staging artifact and the live system treats the date as the first
  of the entered month. Actual runtime behaviour: Unable to determine from
  source code.
- O2 (entry centre discarded): the exam centre passed in from the controller
  is zeroed at start (Z-ADD 0 STRNO, line 55) and the centre description
  defaults to message 1 ("Blank for all Exam Centre"); the centre must always
  be re-entered or searched on the screen.
- O3 (time area never filled): the display file's row-2 time area is the named
  space TIME (DSPF line 32). The program fills TTIME via the OPM TIME
  operation (line 53), but the names differ, so the named space is not filled
  and the area displays blank on every pass. Cosmetic defect; as-coded. (The
  sibling SST959 has the same blank area but no TIME operation at all.)
- O4 (MENUCTL chain populates the screen control lines): CHAIN under the
  literal key 1 with failure indicator 99 (not tested). Same-named CTLCTR /
  CTLSCR fields merge with the display file's control lines (rows 1 and 21).
  The staged MENUCTL definition shows no key field; the chain key structure
  is Unable to determine from source code.
- O5 (validations run on every keypress): the accept-key test (NKG at line
  252) sits after all validations; only the KA (cancel) branch precedes them.
  A plain Enter on an invalid screen therefore raises errors even though the
  user did not request acceptance. The Cmd 02 and Cmd 03 branches additionally
  GOTO START directly after their own lookups, so the full validation set runs
  on the following pass.
- O6 (unreachable accept marker): the trailing MOVEL 'KG' KEY1 (line 270) is
  unreachable -- every valid-accept path has already set TYPE (3/1/2) and
  GOTO END. On accept KEY1 therefore remains blank, and the controller's test
  IF &KEY1 *EQ 'KA' treats blank as "not cancelled" and submits the job. The
  logic works, but the 'KG' marker is dead code.
- O7 (no result checks in the CLP): no MONMSG and no return-code checks around
  SGM580, MENU16, SBMJOB or MSGJOBQ; a failed job submission surfaces through
  the MSGJOBQ announcement only. The CLP also declares &FLAG, &INCNTR, &NAME
  and &CMD, none of which is referenced in the staged flow.
- O8 (unused display attributes): SFC805FM declares PRINT at file level and
  ROLLUP(88)/ROLLDOWN(89), none of which is used by the staged program; the
  message-table block (lines 275-286) is an E-table section, not print output.
- O9 (staged-file marker bytes): 26 non-ASCII bytes in SFC805.RPG (invalid
  high bytes in columns 2 and 5 of 26 lines) are legacy SEU change marks in
  the sequence-number area. Per the fixed-format rule they do not make any
  line a comment: every affected line remains active code. Appendix B shows
  them as '~' to keep this document ASCII-only. The staged CLP and DSPF are
  byte-clean ASCII.
- O10 (indicator hygiene): MOVEA '0000000' *IN,21 (clears 21-28) and
  MOVEA '0000000' *IN,28 (clears 28-35) run after every EXFMT; indicators
  26-35 are never used. In use: 14, 21-25 and the chain indicators 89/95/96/98/99.
- O11 (franchise gate constants and dead remnant): the franchise flag value
  'Y' (SCHDFS) and the school code 150 (STRNUM) that set indicator 14 are not
  explained in the staged source; their business meaning is Unable to
  determine from source code. A comment-line remnant on line 66 (MOVEL 'Y'
  ALLOWA; ALLOWA is otherwise unused) records a prior version of this gate.
- O12 (header note typo): the RPG header note reads "Print Lic/Sat Pre
  Exmaination Report" (source spelling); the display title is spelled
  correctly ("Pre Exam Preparation-Rpt"). The DSPF was regenerated 02 Nov 2018
  (REL-V7R3M0), matching the RPG modification date.

## Appendix A: Dependency Inventory

### A.1 Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SFC805CL | Menu | CL controller (this module) | Available (SCSRC) -- staged with this module |
| SGM580 | SFC805CL | Program access check ('SCH', minimum level 1, 'SFC805') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SFC805 | SFC805CL | Interactive entry program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | SFC805CL | Job-queue lookup for menu option 8228 | Available (SCSRC) -- staged in SST930_Print_Student_IU_Transaction |
| SFC805JQ | SFC805CL (SBMJOB) | Batch report generator | Not found |
| MSGJOBQ | SFC805CL | Job-queue status announcement for the submitted job | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DATE10 | SFC805 | Screen date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SFC667 | SFC805 | Exam centre (school) search (Cmd 02) | Available (SCSRC) -- staged in SFC667CL_LicensesSatellite_School_Enquiry |
| SXM505 | SFC805 | Exam code search (Cmd 03) | Not found |
| DAT507 | SFC805 | Date format conversion (YMD to DMY) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SGM525 | SFC805 | Calendar date validity (day/month/year) | Available (staged with real content in _SUBPROGRAMS) |

### A.2 Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC805FM | SFC805 | Selection screen (display file) | Available (SCSRC) -- staged with this module |
| MENUCTL | SFC805 | Screen control lines | Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SCHUALL1 | SFC805 | Institution's school records (franchise gate) | Available; definition staged (SCHUALL1.lf in _SUBPROGRAMS) |
| SFCMST | SFC805 | Franchise master (centre existence + name) | Not found (definition not staged) |
| SFRUAL | SFC805 | Franchise authorization (centre access) | Not found (definition not staged) |
| SXMEAPL2 | SFC805 | Exam applications (candidate existence) | Not found (definition not staged) |
| SGMEXML1 | SFC805 | Exam master lookup (code validation + number/name) | Not found (definition not staged) |
| INVDAT | DATE10 (second level) | Internal date source of DATE10 | Available; definition staged (SST930_Print_Student_IU_Transaction) |

### A.3 Not-found summary

SFC805JQ (the batch report generator -- the output half of this module), SXM505
(exam code search, Cmd 03) and the file definitions SFCMST, SFRUAL, SXMEAPL2
and SGMEXML1 are not staged. Everything else this module calls or reads is
staged with real content (SGM580, MENU16, MSGJOBQ, DATE10, SFC667, DAT507 and
SGM525 as programs; MENUCTL, SCHUALL1 and INVDAT as file definitions).

## Appendix B: Source Code Listing

Staged folder: 01_SOURCE_FILE\SFC805CL_LicSat_PreExam_Preparation_Rpt.
Legacy SEU change-mark bytes (non-ASCII, columns 2 and 5 of the RPG) are
displayed as '~' so that this document stays ASCII-only; every other byte is
reproduced as staged, including trailing blanks.

### B.1 SFC805CL.CLP (72 lines)

```
/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&EXMNUM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EXMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&STRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&PERIOD) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&PERC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&TYPE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC805')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)


/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/

             CALL       PGM(SFC805) PARM(&INNBR &STRNUM &PERIOD +
                          &EXMNUM &TYPE &KEY1 )

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&PERC) VALUE(&PERIOD)
             CHGVAR     VAR(&STRC) VALUE(&STRNUM)
             CHGVAR     VAR(&EXMC) VALUE(&EXMNUM)
             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)


             SBMJOB     CMD(CALL PGM(SFC805JQ) PARM(&INNBRC &STRC +
                          &PERC &EXMC &TYPE)) JOB(SFC805JQ) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SFC805JQ')

  END:       ENDPGM
/*                                                                   */
```

### B.2 SFC805.RPG (286 lines)

```
    ~H****************************************************************
     H* Program Name : SFC805                                        *
     H* Written By   : TAYLH                                         *
    ~H* MODIFIED ON  : 02 Nov 2018                                   *
    ~H* NOTE         : Print Lic/Sat Pre Exmaination Report          *
    ~H*--------------------------------------------------------------*/
    ~H** Date    Name    Description                                 */
    ~H****************************************************************
     FSFC805FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK
     FSCHUALL1IF  E           K        DISK
     FSFRUAL  IF  E           K        DISK
     FSFCMST  IF  E           K        DISK
     FSXMEAPL2IF  E           K        DISK
     FSGMEXML1IF  E           K        DISK
    ~F****************************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
    ~E****************************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
    ~I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     I*=====================================================================
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C                     PARM           STRNO
     C                     PARM           PERIOD
     C                     PARM           EXMNUM
     C                     PARM           TYPE    1
     C                     PARM           KEY1    2
     C*
     C           KEYSTR    KLIST
     C                     KFLD           INNUMB
     C                     KFLD           STRNO
     C*
     C           RTRREC    KLIST
     C                     KFLD           STRNO
     C                     KFLD           PERIOD
     C*
     C           1         CHAINMENUCTL              99
     C*
    ~C* Get the screen system date with the century inclusive
     C***
     C                     CALL 'DATE10'
     C                     PARM           SCDATE           With Century
     C                     TIME           TTIME   60
     C*
     C                     Z-ADD0         STRNO
     C                     MOVELERR,1     STRDSC
     C*
     C                     SETOF                     96
     C           INNUMB    SETLLSCHUALL1
     C           INNUMB    READESCHUALL1                 96
     C           *IN,96    DOWEQ'0'
     C           SCHDFS    IFEQ 'Y'
     C*Education User
     C           STRNUM    ANDEQ150
     C                     SETON                     14
     C*                    MOVEL'Y'       ALLOWA
     C                     GOTO START
     C                     ENDIF
     C           INNUMB    READESCHUALL1                 96
     C                     ENDDO
     C*
 ~   C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVEA'0000000' *IN,21
     C                     MOVEA'0000000' *IN,28
     C                     MOVEL*BLANKS   ERROR
     C*
    ~C*  Cmd 01 = Return
     C   KA                DO
     C                     MOVEL'KA'      KEY1
     C                     GOTO END                        CMD 01
     C                     ENDDO
     C*
    ~C*
    ~C* Cmd 02 = Search Licensee/Satelite School
     C   KB                DO
     C                     Z-ADD0         STRNO
     C                     CALL 'SFC667'
     C                     PARM           STRNO   30
     C                     PARM           ZFLOCN  30
     C*
     C           STRNO     IFEQ *ZERO
     C                     MOVEL*BLANKS   STRDSC
     C                     GOTO START
     C                     ELSE
     C                     SETOF                     89
     C           STRNO     CHAINSFCMST               89
     C  N89                DO
     C                     MOVELSFFRDS    STRDSC
     C                     GOTO START
     C                     ENDDO
     C   89                DO
     C                     MOVEL*BLANKS   STRDSC
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C                     ENDDO                           Do KB
     C*
    ~C*
    ~C* Cmd 03 = Search Exam Code
     C   KC                DO
     C                     CALL 'SXM505'
     C                     PARM           EXAM
     C*
     C           EXAM      IFEQ *BLANK
     C                     MOVEL*BLANK    EXMDSC
     C                     GOTO START
     C                     ENDIF
     C                     SETOF                     95
     C           EXAM      CHAINSGMEXML1             95
     C  N95                DO
     C                     Z-ADDSXMNUM    EXMNUM
     C                     MOVELSXMNAM    EXMDSC
     C                     ENDDO
     C                     GOTO START
     C                     ENDDO
 ~    *
    ~C* Validate Exam Centre
     C                     MOVEL*BLANK    FOUND
     C*
     C                     MOVEL*BLANKS   STRDSC
     C           STRNO     IFEQ *ZERO
     C                     MOVELERR,1     STRDSC
     C                     ENDIF
     C*
     C           STRNO     IFNE *ZERO
     C           STRNO     CHAINSFCMST               99
     C  N99                MOVELSFFRDS    STRDSC
     C   99                DO
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C*
    ~C* Validate Authorise Lic/Sat
     C                     SETOF                     96
     C           KEYSTR    CHAINSFRUAL               96
     C   96                DO
     C                     MOVELERR,3     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
    ~C*
    ~C* Validate Exam Period
    ~C*
     C           PERIOD    IFEQ *ZERO
     C                     MOVELERR,4     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDPERIOD    TEMMM
     C                     Z-ADD01        TEMDD
     C                     Z-ADDTEMDAT    XYYMM   80        YMD
     C                     Z-ADD0         ZYYMM   80        DMY
     C                     CALL 'DAT507'
     C                     PARM XYYMM     INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           ZYYMM     PARM           OTDATE  80        DMY
     C*
     C*
    ~C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,6     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C*
     C           STRNO     IFNE 0
     C           PERIOD    ANDNE0
     C           RTRREC    SETLLSXMEAPL2
     C           RTRREC    READESXMEAPL2                 98
     C           *IN98     DOWEQ'0'
     C                     MOVEL'Y'       FOUND   1
     C                     GOTO OUT
     C           RTRREC    READESXMEAPL2                 98
     C                     ENDDO
     C*
     C           FOUND     IFEQ *BLANK
     C                     MOVELERR,5     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C*
 ~   C           OUT       TAG
     C*
    ~C* Valida Exam Code
     C           EXAM      IFEQ *BLANKS
     C                     MOVELERR,7     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ELSE
     C*
     C                     SETOF                     95
     C           EXAM      CHAINSGMEXML1             95
     C  N95                DO
     C                     Z-ADDSXMNUM    EXMNUM
     C                     MOVELSXMNAM    EXMDSC
     C                     ENDDO
     C   95                DO
     C                     Z-ADD0         EXMNUM
     C                     MOVEL*BLANKS   EXMDSC
     C                     MOVELERR,8     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
     C           BYPER     IFEQ *BLANK
     C           BYTCH     ANDEQ*BLANK
     C                     MOVELERR,9     ERROR
     C                     SETON                     2425
     C                     GOTO START
     C                     ENDIF
     C*
     C           BYPER     IFNE *BLANK
     C           BYPER     ANDNE'X'
     C                     MOVELERR,9     ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ENDIF
     C*
     C           BYTCH     IFNE *BLANK
     C           BYTCH     ANDNE'X'
     C                     MOVELERR,9     ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF
     C*
     C  NKG                GOTO START
     C*
     C           BYPER     IFNE *BLANK
     C           BYTCH     ANDNE*BLANK
     C                     MOVEL'3'       TYPE
     C                     GOTO END
     C                     ENDIF
     C*
     C           BYPER     IFNE *BLANK
     C                     MOVEL'1'       TYPE
     C                     GOTO END
     C                     ENDIF
     C*
     C           BYTCH     IFNE *BLANK
     C                     MOVEL'2'       TYPE
     C                     GOTO END
     C                     ENDIF
     C*
     C                     MOVEL'KG'      KEY1
     C*
 ~   C           END       TAG
     C                     SETON                     LR
     C*
     O* T A B L E S
     O*=====================================================================
**
Blank for all Exam Centre                                   01
  Exam centre does not exist, please check.                 02
  You are not authorised to access this exam centre.        03
               Exam Period must not be blank.               04
             No candidate found for this PERIOD.            05
                  Invalid date keyed in.                    06
             Examination Code must not be blank.            07
             Examination Code not found, please check.      08
                Please select by 'X' only.                  09
```

### B.3 SFC805FM.DSPF (97 lines)

```
     A*%%TS  SD  20181102  135510  TAYLH       REL-V7R3M0  5770-WDS
     A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
     A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT
     A                                      MSGLOC(24)
     A                                      PRINT
     A                                      ROLLUP(88)
     A                                      ROLLDOWN(89)
     A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
     A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1
     A*%%TS  SD  20181102  135510  TAYLH       REL-V7R3M0  5770-WDS
     A                                      CF07
     A                                      CF01
     A                                      CF02
     A                                      CF03
     A                                      KEEP
     A                                  1  3'SFC805'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A            CTLSCR    R        O 21  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                 23 31'Cmd 07 = Accept'
     A                                      DSPATR(HI)
     A                                      DSPATR(BL)
     A                                      COLOR(RED)
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A            ERROR         60A  O 19 11COLOR(RED)
     A            PERIOD         6Y 0B  7 35
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A                                      COLOR(TRQ)
     A                                  4 15'To Print Listing For:'
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A                                 22 31'Cmd 02 = Srch Store'
     A                                      COLOR(WHT)
     A                                  7 15'Examination Period:'
     A                                      COLOR(WHT)
     A                                  5 15'Exam Centre.......:'
     A                                      COLOR(WHT)
     A            STRNO          3Y 0B  5 35
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A                                      EDTCDE(Z)
     A            STRDSC        40A  O  5 41COLOR(PNK)
     A                                  9 15'Examination Code..:'
     A                                      COLOR(WHT)
     A            EXAM           8A  B  9 35
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            EXMNUM         6Y 0O  9 44EDTCDE(Z)
     A            EXMDSC        40A  O 10 35COLOR(PNK)
     A                                 22 57'Cmd 03 = Srch Exam Code'
     A                                      COLOR(WHT)
     A                                 12 15'''X'' To Select Report To Print:'
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A            BYTCH          1A  B 16 15COLOR(TRQ)
     A  25                                  DSPATR(RI)
     A  25                                  DSPATR(PC)
     A N14                                  DSPATR(ND)
     A N14                                  DSPATR(PR)
     A                                 14 17'Summary Report By Examination Cand-
     A                                      idates'
     A                                      COLOR(GRN)
     A                                 16 17'Summary Report By Teaching Teacher-
     A                                      s'
     A                                      COLOR(GRN)
     A N14                                  DSPATR(ND)
     A            BYPER          1A  B 14 15COLOR(TRQ)
     A  24                                  DSPATR(RI)
     A  24                                  DSPATR(PC)
     A                                  7 43'( YYYYMM )'
     A                                      COLOR(GRN)
     A                                  2 18'Print Lic/Sat Pre Exam Preparation-
     A                                       Rpt  '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
```

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard | Notes |
|---|---|---|---|
| 1.0 | earlier project sessions | Original technical prompt series (RPG-Reverse-Engineering-Prompt.md, prompt-user-stories.txt, DB2_ERD_Generation_Prompt.md, prompt-convert-logical-v2.txt) | Superseded by v2 for this batch |
| 2.0 | December 2026 | BUSINESS_VIEW_PROMPT.md (v2 Business View) + S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 1-10 | Business View v2: menu name as title, no RPG field names in prose, markdown-only build (mermaid blocks, no images, no docx), ASCII-only, "Unable to determine from source code." rule, fixed-format col-7 comment rule (this module: 286 lines, 64 col-7 '*', 0 col-7 '-') |

## Appendix D: Program Call Matrix

### D.1 Outbound calls

| Target | Caller | Kind | Notes |
|---|---|---|---|
| SGM580 | SFC805CL | Outbound call | Program access check ('SCH', minimum level 1, 'SFC805') |
| SFC805 | SFC805CL | Outbound call | Interactive entry program (this module); returns the institution, centre, period, exam number, report type and the outcome marker |
| MENU16 | SFC805CL | Outbound call | Job-queue lookup for menu option 8228; returns the queue name into &CTLQAL |
| SFC805JQ | SFC805CL | SBMJOB (asynchronous) | Batch report generator; result not checked. Program Not found in staging |
| MSGJOBQ | SFC805CL | Outbound call | Announce the job-queue status of 'SFC805JQ' |
| DATE10 | SFC805 | Outbound call | Screen date with century |
| SFC667 | SFC805 | Outbound call | Exam centre (school) search (Cmd 02) |
| SXM505 | SFC805 | Outbound call | Exam code search (Cmd 03). Program Not found in staging |
| DAT507 | SFC805 | Outbound call | Date format conversion for the period check |
| SGM525 | SFC805 | Outbound call | Calendar validity of the derived first-of-month date |

One SBMJOB (SFC805JQ) and one MSGJOBQ in this module: the report runs
asynchronously on the resolved job queue -- unlike the synchronous sibling
SST959 (S690), which submits no job.

### D.2 File I/O

| File | Program(s) | Access |
|---|---|---|
| SFC805FM | SFC805 | EXFMT SCRN1 |
| MENUCTL | SFC805 | CHAIN (key 1) at start |
| SCHUALL1 | SFC805 | SETLL + READE (institution number) at start |
| SFCMST | SFC805 | CHAIN (centre) at Cmd 02 and at validation |
| SFRUAL | SFC805 | CHAIN (institution, centre) at validation |
| SXMEAPL2 | SFC805 | SETLL + READE (centre, period) for candidate existence |
| SGMEXML1 | SFC805 | CHAIN (exam code) at Cmd 03 and at validation |

Total CALL statements traced: 5 in SFC805CL (SGM580, SFC805, MENU16, SFC805JQ
via SBMJOB, MSGJOBQ) and 5 in SFC805 (DATE10, SFC667, SXM505, DAT507, SGM525);
9 synchronous calls plus 1 asynchronous job submission.
