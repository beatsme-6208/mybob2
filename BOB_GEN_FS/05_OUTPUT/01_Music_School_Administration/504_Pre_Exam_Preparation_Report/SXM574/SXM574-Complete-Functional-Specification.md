# SXM574 -- Pre_Exam Preparation Report
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** Music School Administration -- Examination | **Menu S No:** 504
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400

---

## Diagram Files

The following diagrams are represented in this document as mermaid source blocks with
placeholders; rendered images are to be created separately.

| Figure | File | Section | Status |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | 5.2 | to be rendered separately (mermaid source in section 5.2) |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | 20 | to be rendered separately (mermaid source in section 20) |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | 19 | to be rendered separately (mermaid source in section 19) |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | 9A.5 / 12.1 | to be rendered separately (mermaid source in section 9A.5) |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Pre_Exam Preparation Report module (SXM574CL/SXM574, batch job SXM574JQ running
reports SXM575 and SXM576, menu S No 504) produces printed preparation summaries for an
upcoming examination. For a selected school (or all schools), exam period (YYYYMM), and
examination code, it aggregates the candidate exam application records into one of two
projections: "By School By Grade" (candidate count and total examination duration per
school and grade, with per-school sub-totals and a grand total -- SXM575) and "By
Teaching Teacher" (candidate count per school, teacher, and grade -- SXM576). The user
may tick one or both reports; the CL controller submits SXM574JQ as a background print
job on a system-option-driven job queue, and the job manages a private work-file member
(WRKEAN) per run so concurrent jobs do not mix data. The "By Teaching Teacher" option is
enabled only for head-office profiles (user's school 150 with a flagged SCHUALL1 record).
SXM574, SXM574JQ, SXM575, and SXM576 never write to any master database file.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SXM574CL | CLP | 72 | BIBASSRC/SCSRC | CL controller -- auth, screen call, batch submission |
| SXM574 | RPG OPM | 312 | BIBASSRC/SCSRC | Selection screen, validation, report-type check |
| SXM574FM | DDS DSPF | 99 | BIBASSRC/SCSRC | Display file (SCRN1 single selection screen) |
| SXM574JQ | CLP | 59 | BIBASSRC/SCSRC | Batch job controller -- work-file member management + report calls |
| SXM575 | RPG OPM | 252 | BIBASSRC/SCSRC | Report 1 program (By School By Grade) |
| SXM575RP | DDS PRTF | 182 | BIBASSRC/SCSRC | Report 1 printer file (132-column page, HEADER/DETAIL/SUBTOT/GRDTOT/FOOTER) |
| SXM576 | RPG OPM | 245 | BIBASSRC/SCSRC | Report 2 program (By Teaching Teacher) |
| SXM576RP | DDS PRTF | 133 | BIBASSRC/SCSRC | Report 2 printer file (132-column page, HEADER/DETAIL/FOOTER) |
| TBLSTR | DDS PF | -- | BIBASSRC/MMSRC | School/Store Master (reference; staged) |
| SCHUAL | DDS PF | 9 | BIBASSRC (staged) | User Access Level Control (reference; chain commented out) |
| STCMST | DDS PF | -- | BIBASSRC (staged in SST930 folder) | Teacher Master (report 2 reference) |

### 1.2 Scope

This document covers all eight staged members of the module: SXM574CL, SXM574,
SXM574FM, SXM574JQ, SXM575, SXM575RP, SXM576, SXM576RP. Not staged (marked "Not found"
in Appendix A): SXMEAPL2/SXMEAPL3, SGMEXML1, SGMEXM, SGMGRD, SGMDUR, SCHUALL1, SXMTCH,
WRKEAN/WRKEANL3/WRKEANL4 file definitions, and SXM505 (exam code search). Callee
programs SGM580, MENU16, MSGJOBQ, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR, SGM526, SGM527,
SGM525, DATE10, DAT507, SST508 are catalogued in Appendix A.

---

## 2. Program Overview

### 2.1 SXM574CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SXM574CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 72 |
| Purpose | Authenticate, call the selection program, then submit the batch job and show job status |
| Entry Parameters | None (user profile via RTVUSRPRF) |
| External Calls | SGM580 (auth), SXM574 (screen), MENU16 (option lookup), SBMJOB (SXM574JQ), MSGJOBQ (job status) |
| Auth Check | SGM580 called with MINLVL=1 and PRGNM='SXM574'; if CANCOD not 'OK', program exits |
| Batch Submission | SBMJOB CMD(CALL PGM(SXM574JQ) PARM(&INNBRC &STRC &PERC &EXMC &TYPE)) JOB(SXM574JQ) JOBQ(&JOBQ), where &JOBQ comes from MENU16 option 8228 |

### 2.2 SXM574 -- Selection Screen (OPM RPG)

| Attribute | Value |
|---|---|
| Program Name | SXM574 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 312 |
| Purpose | Collect and validate school/store, exam period, exam code, and report tick(s); run the head-office gate scan; return a continue/exit code to the controller |
| Entry Parameters | INNUMB (5,0), STRNO (3,0), PERIOD (6,0), EXMNUM (6,0), TYPE (1A), KEY1 (2A) -- all passed by reference |
| Subroutines | None (in-line validation; startup gate scan is a tag/DO loop, not a BEGSR) |
| Files Accessed | MENUCTL (read), SCHUAL (read; chain commented out), SCHUALL1 (read), SXMEAPL2 (read), SGMEXML1 (read), TBLSTR (read) |
| External Calls | DATE10, SGM526, SXM505, DAT507, SGM525; SGM527 (commented out) |

### 2.3 SXM574FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SXM574FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 99 |
| Record Formats | SCRN1 (selection, 24x80) |
| Screen Title | "Print Pre Examination Perparation - Report" (row 2; source spelling of "Preparation") |
| Command Keys | CF01 (Return), CF02 (Srch Store), CF03 (Srch Exam Code), CF07 (Accept) |
| Other Attributes | KEEP, PRINT, MSGLOC(24), ROLLUP(88), ROLLDOWN(89), CHGINPDFT |
| Indicator-Conditional Display | Ind 14: BYTCH disabled (ND) / print (PR); ind 21: STRNO RI+PC; ind 22: PERIOD RI+PC; ind 23: EXAM RI+PC; ind 24: BYPER RI+PC; ind 25: BYTCH RI+PC |

### 2.4 SXM574JQ -- Batch Job Controller (CL)

| Attribute | Value |
|---|---|
| Program Name | SXM574JQ |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 59 |
| Purpose | Manage a private WRKEAN work-file member for the job; run SXM575 and/or SXM576 per the report type; clean up |
| Entry Parameters | &INNBRC (5A), &STRC (3A), &PERC (6A), &EXMC (6A), &RTYPE (1A) |
| External Calls | MBRGET, ADDMBR, ADDLFMBR, SXM575, SXM576, ZAPMBR |
| Notes | &INNBRC is received but not forwarded to the report programs (they take STRC/PERC/EXMC only) |

### 2.5 SXM575 -- Report 1 Program (OPM RPG, batch)

| Attribute | Value |
|---|---|
| Program Name | SXM575 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 252 |
| Purpose | Aggregate application records to the private WRKEANL3 member (candidate count + duration minutes per school and grade) and print the "By School By Grade" report with sub-totals and grand total |
| Entry Parameters | STRC (3A), PERC (6A), EXMC (6A) |
| Subroutines | INIT, OVRFLW, PRTDTA, RTRDTA |
| Files Accessed | MENUCTL (read), SGMGRD (read), TBLSTR (read), SXMEAPL3 (read), SGMEXM (read), SGMDUR (read), WRKEANL3 (update), SXM575RP (printer) |
| External Calls | DATE10 |

### 2.6 SXM575RP -- Report 1 Printer File

| Attribute | Value |
|---|---|
| File Name | SXM575RP |
| File Type | DDS Printer File (PRTF) |
| Library | BIDEVPGM (print destination) |
| Lines | 182 |
| Record Formats | HEADER, DETAIL, SUBTOT, GRDTOT, FOOTER |
| Page Size | 132 columns (DEVTYPE *SCS), TEXT "Pre Examination Preparation Report" |

### 2.7 SXM576 -- Report 2 Program (OPM RPG, batch)

| Attribute | Value |
|---|---|
| Program Name | SXM576 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 245 |
| Purpose | Aggregate application records to the private WRKEANL4 member (candidate count per school, teacher, type, grade) and print the "By Teaching Teacher" report (no totals) |
| Entry Parameters | STRC (3A), PERC (6A), EXMC (6A) |
| Subroutines | INIT, OVRFLW, PRTDTA, RTRDTA |
| Files Accessed | MENUCTL (read), STCMST (read), SXMTCH (read), SGMGRD (read), TBLSTR (read), SXMEAPL3 (read), SGMEXM (read), WRKEANL4 (update), SXM576RP (printer) |
| External Calls | DATE10, SST508 |

### 2.8 SXM576RP -- Report 2 Printer File

| Attribute | Value |
|---|---|
| File Name | SXM576RP |
| File Type | DDS Printer File (PRTF) |
| Library | BIDEVPGM (print destination) |
| Lines | 133 |
| Record Formats | HEADER, DETAIL, FOOTER |
| Page Size | 132 columns (DEVTYPE *SCS), TEXT "Pre Examination Preparation Report-By Teacher" |

---

## 3. Functional Specification

### 3.1 SXM574CL -- User Authentication, Screen Call, and Batch Submission

| Field | Description |
|---|---|
| Function Name | SXM574CL -- Controller |
| Description | Authenticates the user, runs the selection screen, and on acceptance submits the SXM574JQ batch job |
| Trigger | Called from menu option |
| Inputs | None -- user profile retrieved via RTVUSRPRF |
| Processing | 1. RTVUSRPRF to get &ASUSR. 2. CALL SGM580 PARM('SCH', &ASUSR, MINLVL=1, &INNBR, &USRLVL, 'SXM574', &CANCOD, &STRNUM, &SPELVL). 3. IF &CANCOD *NE 'OK' GOTO END. 4. CALL SXM574 PARM(&INNBR &STRNUM &PERIOD &EXMNUM &TYPE &KEY1) -- by reference; SXM574 fills &PERIOD, &EXMNUM, &TYPE, and &KEY1 ('KA' on Cmd01; blank on success). 5. IF &KEY1 *EQ 'KA' GOTO END. 6. CHGVAR &CTLQS = 8228; CALL MENU16 PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL) -- print job queue name from system option 8228 into &JOBQ. 7. Convert &PERIOD/&STRNUM/&EXMNUM/&INNBR to character (&PERC/&STRC/&EXMC/&INNBRC). 8. SBMJOB CMD(CALL PGM(SXM574JQ) PARM(&INNBRC &STRC &PERC &EXMC &TYPE)) JOB(SXM574JQ) JOBQ(&JOBQ). 9. CALL MSGJOBQ PARM('SXM574JQ'). |
| Outputs | Background job SXM574JQ submitted; job status displayed |
| Programs Called | SGM580, SXM574, MENU16, MSGJOBQ (plus SBMJOB command) |
| Error Conditions | If CANCOD not 'OK', program exits silently; if user pressed Cmd01, program ends without submitting |

### 3.2 SXM574 -- Mainline Processing (Startup Gate Scan, Initial Setup)

| Field | Description |
|---|---|
| Function Name | Mainline |
| Description | Runs the one-time head-office gate scan on the user's school access list, chains MENUCTL, retrieves date/time, pre-fills the school name, enters the SCRN1 loop |
| Trigger | Called by SXM574CL with six by-reference parameters |
| Inputs | INNUMB, STRNO, PERIOD (0), EXMNUM (0), TYPE (blank), KEY1 (blank) |
| Processing | 1. Build the RTRREC key list (STRNO, PERIOD) for the later SXMEAPL2 gate. 2. Gate scan: SETLL SCHUALL1 on key (INNUMB, STRNO); sequential READ loop (ind 96): if any record has SCHDFS = 'Y' and the record's school number (STRNUM) = 150, SETON indicator 14 (this enables the "By Teaching Teacher" option in the display file) and exit the loop. The indicator is set at most once per session and is never reset. 3. CHAIN MENUCTL key 1 (99 on error). 4. CALL DATE10 -> SCDATE; TIME -> TTIME. 5. Pre-fill school: SETOF 94; CHAIN TBLSTR on STRNO; found -> STRDSC = STSHRT; not found -> STRDSC blank. 6. EXFMT SCRN1; enter key routing loop. |
| Files Used | SCHUALL1 (SETLL/READ), MENUCTL (chain), TBLSTR (chain) |
| Programs Called | DATE10 |
| Notes | SCHUAL file is declared (08032-stamped, chain commented out) -- the original gate file was replaced by SCHUALL1 in the 08/03/2012 modification ("Include check for sales team/staff file for user access stores") |

### 3.3 SXM574 -- SCRN1 Command Key Routing

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Routing |
| Description | Routes Cmd01 (exit), Cmd02 (store search), Cmd03 (exam code search), Cmd07 (validate + continue); clears field highlights and the error row on each pass |
| Trigger | Each EXFMT SCRN1 return |
| Inputs | Indicators *IN(KA)=CF01, *IN(KB)=CF02, *IN(KC)=CF03, *IN(KG)=CF07 |
| Processing | On each return: reset ind 21/28 highlights and clear ERROR. CF01: MOVEL 'KA' KEY1, GOTO END (controller exits without submitting). CF02: CALL SGM526 PARM INNUMB, STRNO; STRNO zero -> STRDSC = ERR,1 ("ALL SCHOOL"); else CHAIN TBLSTR (ind 89): found -> STRDSC = STSHRT; not found -> STRDSC = ERR,1 ("ALL SCHOOL" literal; see Technical Observations); return to START. CF03: CALL SXM505 PARM EXAM; EXAM blank -> EXMDSC blank; else CHAIN SGMEXML1 (ind 95): found -> EXMNUM = SXMNUM, EXMDSC = SXMNAM; return to START. CF07: full validation chain (section 3.4). Not CF07 -> GOTO START (re-display). |
| Programs Called | SGM526 (CF02), SXM505 (CF03) |

### 3.4 SXM574 -- Cmd07 Validation Chain

| Field | Description |
|---|---|
| Function Name | Cmd07 Validation |
| Description | Validates every selection element before allowing the reports to be submitted |
| Trigger | SCRN1 return where Cmd07 is active |
| Processing | 1. FOUND cleared. 2. STRNO zero -> STRDSC = ERR,1 ("ALL SCHOOL"; SETON 21 is commented out, so no highlight); validation continues. 3. STRNO nonzero: CHAIN TBLSTR (ind 99): found -> STRDSC = STSHRT; not found -> ERR,2, SETON 21, back to SCRN1. 4. Authority block: SETOF 96; (commented: KEYSTR CHAIN SCHUAL; commented: CALL SGM527 PARM INNUMB, OUTNMA(50), STRNO, OUTNMB(30), OUTCDA(1)); active: OUTCDA *NE 'Y' -> ERR,3, SETON 21, back to SCRN1. 5. PERIOD zero -> ERR,4, SETON 22, back to SCRN1; else build day-01 date (TEMMM = PERIOD, TEMDD = 01) -> XYYMM (YMD) -> DAT507 YMD->DMY -> ZYYMM; SGM525 calendar check -> ERRFDT = 'Y' -> ERR,6, SETON 22, back to SCRN1. 6. Candidates-exist gate, wrapped in STRNO IFNE 0 (skipped for All School selections): SETLL SXMEAPL2 on key (STRNO, PERIOD) + READE: record read -> FOUND = 'Y', GOTO OUT; end of file -> a second (unreachable) READE, then FOUND blank -> ERR,5, SETON 22, back to SCRN1. 7. OUT tag: EXAM blank -> ERR,7, SETON 23, back to SCRN1; else CHAIN SGMEXML1 (ind 95): found -> EXMNUM = SXMNUM, EXMDSC = SXMNAM; not found -> EXMNUM = 0, EXMDSC blank, ERR,8, SETON 23, back to SCRN1. 8. Report selection: BYPER blank AND BYTCH blank -> ERR,9, SETON 24 and 25; BYPER not blank and not 'X' -> ERR,9, SETON 24; BYTCH not blank and not 'X' -> ERR,9, SETON 25. 9. If Cmd07 not active -> GOTO START (re-display). 10. Both 'X' -> TYPE = '3', GOTO END; BYPER only -> TYPE = '1'; BYTCH only -> TYPE = '2'. On success KEY1 is left blank (the MOVEL 'KG' KEY1 statement after the branches is unreachable dead code; the controller only tests for 'KA'). 11. END: SETON LR. |
| Files Used | TBLSTR (chain), SCHUAL (chain commented out), SXMEAPL2 (SETLL/READE), SGMEXML1 (chain) |
| Programs Called | DAT507, SGM525, SGM527 (commented out) |
| Error Codes | ERR,1 - ERR,9 |

### 3.5 SXM574JQ -- Batch Job Controller (work-file member management)

| Field | Description |
|---|---|
| Function Name | SXM574JQ |
| Description | Creates a private WRKEAN member for the job, runs the requested report program(s) against private logical members, and cleans everything up |
| Trigger | Submitted by SXM574CL as background job SXM574JQ |
| Inputs | &INNBRC (5A, not forwarded), &STRC (3A), &PERC (6A), &EXMC (6A), &RTYPE (1A: '1' candidates report, '2' teacher report, '3' both) |
| Processing | 1. CALL MBRGET PARM(&MBR) -- next available member name. 2. CALL ADDMBR PARM('WRKEAN' &MBR); OVRDBF WRKEAN MBR(&MBR). 3. RTYPE '1': CALL ADDLFMBR PARM('WRKEANL3' 'WRKEAN' &MBR); OVRDBF WRKEANL3 MBR(&MBR); CALL SXM575 PARM(&STRC &PERC &EXMC); CALL ZAPMBR PARM('WRKEANL3' &MBR). 4. RTYPE '2': same sequence on WRKEANL4 calling SXM576. 5. RTYPE '3': the '1' sequence followed by the '2' sequence (SXM575 first, then SXM576). 6. CALL ZAPMBR PARM('WRKEAN  ' &MBR); DLTOVR FILE(*ALL); ENDPGM. |
| Files Used | WRKEAN, WRKEANL3, WRKEANL4 (via OVRDBF to the private member) |
| Programs Called | MBRGET, ADDMBR, ADDLFMBR, SXM575, SXM576, ZAPMBR |

### 3.6 SXM575 -- Report 1 Program (By School By Grade)

| Field | Description |
|---|---|
| Function Name | SXM575 |
| Description | Aggregates candidate counts and examination durations per school and grade, then prints the report with per-school sub-totals and a grand total |
| Trigger | Called by SXM574JQ (RTYPE '1' or '3') |
| Inputs | STRC (3A), PERC (6A), EXMC (6A) -- converted to STRNO/PERIOD/EXMNUM |
| Processing | 1. CHAIN SGMEXM on EXMNUM: found -> EXAM = SXMSNM, EXMDSC = SXMNAM; not found -> both blank (header fields). 2. Clear WRKEANL3: sequential READ + DELET to end of file. 3. RTRDTA: SETLL SXMEAPL3 on PERIOD; READE loop: a) School filter: STRNO zero -> STRNO1 = SXESTR (record's own school); STRNO nonzero -> skip records where SXESTR <> STRNO, STRNO1 = STRNO. b) Skip records where SXESTS <> 'A'. c) CHAIN SGMGRD on SXGRDN: not found -> skip; found but SXMNUM <> EXMNUM -> skip. d) CHAIN SGMDUR on SXGRDN: not found -> skip (grades without a duration are excluded from this report). e) CHAIN WRKEANL3 on key (STRNO1, zeroed fillers, SXGRDN): found -> WCAN# + 1, WXRDIC += SXDDUR, UPDATR; not found -> create line (WXSSTR = STRNO or SXESTR, WXGRDN, SXEPER = PERIOD, WCAN# = 1, WXRDIC = SXDDUR). 4. INIT: OPEN/CHAIN/CLOSE MENUCTL, CALL DATE10 -> SCDATE, LINENO = 0. 5. PRTDTA: WRITEHEADER; SETLL WRKEANL3 to *LOVAL; READ loop: CHAIN SGMGRD -> GRADE = SXMGNM or blank; school grouping: first line -> WTRNO = WXSSTR; same school as previous line -> WTRNO = 0 and blank centre name; new school -> OVRFLW + WRITESUBTOT (previous school's totals) and reset school accumulators. Per line: HDUR = WXRDIC DIV 60 (round half-up); accumulate school totals (SCAN#/MSDUR/HSDUR) and grand totals (GCAN#/MGDUR/HGDUR); WTRNO nonzero -> CHAIN TBLSTR -> EXMCTR = STSHRT or blank; OVRFLW; WRITEDETAIL; LINENO + 1. After the loop: OVRFLW + WRITESUBTOT (final school). 6. Mainline tail: OVRFLW; WRITEGRDTOT; OVRFLW; WRITEFOOTER ("**** END OF REPORT ****"). |
| Files Used | MENUCTL, SGMEXM, SGMGRD, SGMDUR, TBLSTR, SXMEAPL3 (SETLL/READE), WRKEANL3 (read/update), SXM575RP (WRITE) |
| Programs Called | DATE10 |
| Notes | The scan runs from the first record at-or-above the selected period to the end of file; there is no per-record period re-check (see Technical Observations) |

### 3.7 SXM576 -- Report 2 Program (By Teaching Teacher)

| Field | Description |
|---|---|
| Function Name | SXM576 |
| Description | Aggregates candidate counts per school, teacher, teacher type, and grade, then prints the report with teacher names (no totals) |
| Trigger | Called by SXM574JQ (RTYPE '2' or '3') |
| Inputs | STRC (3A), PERC (6A), EXMC (6A) -- converted to STRNO/PERIOD/EXMNUM |
| Processing | 1. CHAIN SGMEXM on EXMNUM (same as SXM575). 2. Clear WRKEANL4: sequential READ + DELET to end of file. 3. RTRDTA: SETLL SXMEAPL3 on PERIOD; READE loop: a) School filter (same as SXM575). b) Skip records where SXESTS <> 'A'. c) CHAIN SGMGRD on SXGRDN: not found -> skip; found but SXMNUM <> EXMNUM -> skip. (No SGMDUR check.) d) CHAIN WRKEANL4 on key (STRNO1, SXETCH, SXETTY, SXGRDN): found -> WCAN# + 1, UPDATR; not found -> create line (WXSSTR = STRNO1, WXGRDN, SXEPER = PERIOD, WCAN# = 1, WXETCH = SXETCH, WXETTY). 4. INIT: same as SXM575. 5. PRTDTA: WRITEHEADER; SETLL WRKEANL4 to *LOVAL; READ loop: CHAIN SGMGRD -> GRADE or blank; school repeat suppression via XTRNO: first line or new school -> WTRNO = WXSSTR; same school -> WTRNO = 0 and blank centre name; WTRNO nonzero -> CHAIN TBLSTR -> EXMCTR = STSHRT or blank. Teacher name: WXETTY = '1' -> CHAIN STCMST (found -> CALL SST508 PARM STFNAM(12), STLNAM(16), STONAM(16), TNAME; not found -> TNAME blank); other type -> CHAIN SXMTCH (found -> CALL SST508 PARM SXFNAM(12), SXLNAM(16), SXONAM(16), TNAME; not found -> TNAME blank). OVRFLW; WRITEDETAIL; LINENO + 1. 6. Mainline tail: OVRFLW; WRITEFOOTER ("**** END OF REPORT ****") -- no sub-totals, no grand total. |
| Files Used | MENUCTL, SGMEXM, SGMGRD, TBLSTR, STCMST, SXMTCH, SXMEAPL3 (SETLL/READE), WRKEANL4 (read/update), SXM576RP (WRITE) |
| Programs Called | DATE10, SST508 |
| Notes | The RPG header comment reads "ByExaminer" -- a copy artefact; the report title in SXM576RP is "Pre-Examination Preparation Report-By Teaching Teacher" |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication (SXM574CL) | Verify user identity; gate entry | IBM i user profile | Authenticated user number + school number; go/no-go | SGM580 |
| Head-office gate (SXM574 startup) | One-time scan of the user's school access list; enable the teacher report option for store-150 flagged profiles | INNUMB, STRNO | Indicator 14 (BYTCH typeable or not) | SCHUALL1 |
| Screen Controller (SXM574) | Drive SCRN1; route command keys | User keystrokes | Screen display, searches, validation | MENUCTL, DATE10, TBLSTR |
| Store/Code Search | Open shared searches and fill fields | CF02/CF03 | STRNO/EXAM filled | SGM526, SXM505, TBLSTR, SGMEXML1 |
| Selection Validator | Validate school, authority, period, candidate existence, code, report ticks | SCRN1 fields | Pass or ERR,1-9 | TBLSTR, SCHUAL (by design), SXMEAPL2, SGMEXML1, SGM525, DAT507 |
| Batch Submitter (SXM574CL) | Resolve print queue; submit SXM574JQ; show status | TYPE/STRNO/PERIOD/EXMNUM/INNBR from SXM574 | Background job SXM574JQ | MENU16, SBMJOB, MSGJOBQ |
| Work-file Job Manager (SXM574JQ) | Create/remove the private WRKEAN member; dispatch report programs | STRC/PERC/EXMC/RTYPE | Private logical members for the run | MBRGET, ADDMBR, ADDLFMBR, ZAPMBR |
| Report Engine 1 (SXM575) | Aggregate to WRKEANL3; print By School By Grade | STRC/PERC/EXMC | Printed report via SXM575RP | SXM575RP, SGMEXM, SGMGRD, SGMDUR, TBLSTR, SXMEAPL3, DATE10 |
| Report Engine 2 (SXM576) | Aggregate to WRKEANL4; print By Teaching Teacher | STRC/PERC/EXMC | Printed report via SXM576RP | SXM576RP, SGMEXM, SGMGRD, STCMST, SXMTCH, TBLSTR, SXMEAPL3, DATE10, SST508 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **SXM574CL** retrieves the user profile, calls SGM580 (minimum level 1). On failure it
   exits silently.
2. It calls **SXM574** with six by-reference parameters.
3. **SXM574** runs the head-office gate scan on SCHUALL1 (indicator 14), chains MENUCTL,
   gets date/time, pre-fills the school short name from TBLSTR, and displays SCRN1.
4. **Key routing:** Cmd01 sets KEY1='KA' and returns (nothing submitted). Cmd02 opens
   the store search (SGM526). Cmd03 opens the exam code search (SXM505). Cmd07 runs the
   validation chain.
5. **Validation:** school zero or exists -> authority flag test -> period not zero ->
   period valid month -> (specific school only) candidates exist at or above
   school+period -> exam code not blank -> exam code exists -> one or both report
   options ticked with 'X'.
6. On full success with Cmd07: TYPE = '1'/'2'/'3', KEY1 left blank, return to the
   controller.
7. **SXM574CL** resolves the print job queue (MENU16 option 8228), submits SXM574JQ as
   background job SXM574JQ, and calls MSGJOBQ for the job status.
8. **SXM574JQ** obtains a private WRKEAN member (MBRGET/ADDMBR/OVRDBF), builds the
   logical member(s) needed for the type (ADDLFMBR/OVRDBF), calls SXM575 and/or SXM576,
   and removes the members (ZAPMBR + DLTOVR *ALL).
9. Each report program clears its work file, aggregates the application records
   (RTRDTA), and prints (PRTDTA) with a page header after every 50 lines and the
   "**** END OF REPORT ****" footer.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Pre_Exam Preparation Report] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> Z[Program ends silently, return to menu]
    B -- authorised --> C[Scan user school access list SCHUALL1: store 150 with flag SCHDFS=Y enables the By Teaching Teacher option]
    C --> D[Pre-fill school from SGM580 result, look up short name in TBLSTR]
    D --> E[SCRN1 selection screen opens]
    E --> F{User action on SCRN1}
    F -- Cmd01 Return --> G[Exit without submitting]
    F -- Cmd02 Srch Store --> H[SGM526 store search; zero shows ALL SCHOOL, otherwise validate in TBLSTR] --> E
    F -- Cmd03 Srch Exam Code --> I[SXM505 exam code search; resolve code to exam number and name in SGMEXML1] --> E
    F -- Cmd07 Accept --> J{School zero or exists in TBLSTR}
    J -- not exist --> K[Error: Store / School not exist, please check] --> E
    J -- zero or yes --> L{User authorised for this school}
    L -- no --> M[Error: not authorised to access this school] --> E
    L -- yes --> N{Exam period present and valid month}
    N -- no --> O[Error: period blank or invalid date] --> E
    N -- yes --> P{Specific school and records exist at or above school and period}
    P -- no --> Q[Error: no candidate found for this period] --> E
    P -- yes --> R{Exam code present and exists}
    R -- no --> S[Error: exam code blank or not found] --> E
    R -- yes --> T{One or both options ticked with X}
    T -- no --> U[Error: please select by X only] --> E
    T -- yes --> V[Report type 1, 2, or 3; return to controller]
    V --> W[Get print job queue name via MENU16 option 8228]
    W --> X[SBMJOB: run SXM574JQ as background job]
    X --> Y1[MBRGET + ADDMBR: private WRKEAN member]
    Y1 --> Y2{Report type}
    Y2 -- 1 or 3 --> Y3[Aggregate to WRKEANL3, run SXM575 By School By Grade, ZAPMBR]
    Y2 -- 2 or 3 --> Y4[Aggregate to WRKEANL4, run SXM576 By Teaching Teacher, ZAPMBR]
    Y3 --> Y5[ZAPMBR work member, DLTOVR *ALL]
    Y4 --> Y5
    Y5 --> Y6[Show job status via MSGJOBQ] --> G
```

---

## 6. Decision Logic

### 6.1 Cmd07 Validation Chain (SXM574)

| Step | Condition | Action |
|---|---|---|
| 1 | STRNO zero | STRDSC = ERR,1 "ALL SCHOOL" (no highlight; SETON 21 commented out); continue |
| 2 | STRNO nonzero, CHAIN TBLSTR not found | ERR,2, ind 21, re-display |
| 3 | STRNO nonzero, CHAIN TBLSTR found | STRDSC = STSHRT |
| 4 | OUTCDA *NE 'Y' (flag never assigned in staged source) | ERR,3, ind 21, re-display |
| 5 | PERIOD zero | ERR,4, ind 22, re-display |
| 6 | SGM525 calendar check fails | ERR,6, ind 22, re-display |
| 7 | STRNO nonzero: no SXMEAPL2 record read at or above (STRNO, PERIOD) | ERR,5, ind 22, re-display |
| 8 | STRNO zero (All School) | Candidates-exist gate skipped entirely |
| 9 | EXAM blank | ERR,7, ind 23, re-display |
| 10 | CHAIN SGMEXML1 not found | ERR,8, ind 23, re-display |
| 11 | BYPER blank and BYTCH blank | ERR,9, inds 24+25, re-display |
| 12 | BYPER not blank and not 'X' | ERR,9, ind 24, re-display |
| 13 | BYTCH not blank and not 'X' | ERR,9, ind 25, re-display |
| 14 | Both 'X', Cmd07 active | TYPE = '3', return to controller (KEY1 blank) |
| 15 | BYPER only 'X' | TYPE = '1', return to controller |
| 16 | BYTCH only 'X' | TYPE = '2', return to controller |

### 6.2 Report Type Dispatch (SXM574JQ)

| TYPE | Sequence | Reports Printed |
|---|---|---|
| '1' | ADDLFMBR WRKEANL3 + OVRDBF + CALL SXM575 + ZAPMBR WRKEANL3 | By School By Grade only |
| '2' | ADDLFMBR WRKEANL4 + OVRDBF + CALL SXM576 + ZAPMBR WRKEANL4 | By Teaching Teacher only |
| '3' | The '1' sequence followed by the '2' sequence | Both, candidates report first |

### 6.3 Report Record Filter (SXM575 / SXM576, RTRDTA)

| Condition | Action |
|---|---|
| STRNO (selection) zero | Keep record; line school = record's SXESTR |
| STRNO nonzero and SXESTR <> STRNO | Skip record |
| STRNO nonzero and SXESTR = STRNO | Keep record; line school = STRNO |
| SXESTS <> 'A' | Skip record |
| CHAIN SGMGRD on SXGRDN not found | Skip record |
| CHAIN SGMGRD found but SXMNUM <> EXMNUM | Skip record |
| CHAIN SGMDUR on SXGRDN not found (SXM575 only) | Skip record |
| All pass | Aggregate into WRKEANL3 (SXM575) or WRKEANL4 (SXM576) |

> The scan is positioned by PERIOD (SETLL SXMEAPL3) and runs to the end of the file;
> there is no per-record period re-check, so the exact selectivity depends on the
> SXMEAPL3 key layout and contents, which are not staged (see Known Gaps).

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Startup gate scan | SXM574 start | MENUCTL chain, date, school pre-fill |
| SCRN1 selection (initial) | First EXFMT | Waiting for user input |
| SCRN1 selection | Cmd01 | Return to controller (KEY1='KA') -- program ends, nothing submitted |
| SCRN1 selection | Cmd02/Cmd03 | Search, then SCRN1 |
| SCRN1 selection | Cmd07 with validation error | SCRN1 with error |
| SCRN1 selection | Cmd07 all checks passed | Return to controller (TYPE set, KEY1 blank) |
| Controller | Return from SXM574 (not KA) | MENU16 lookup, SBMJOB SXM574JQ, MSGJOBQ, end |
| Batch job SXM574JQ | Running | Work-file member created; SXM575/SXM576 per type; members removed; end |
| Report SXM575/SXM576 | Running | Work file cleared, RTRDTA aggregation, PRTDTA print loop, footer, end |

---

## 8. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SXM574CL) retrieves the IBM i user profile and calls SGM580
(school type 'SCH', minimum access level 1, program name 'SXM574') before launching
SXM574. If the check fails, the program ends silently with no message.

Source: SXM574CL.CLP lines 37-40 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM 'SXM574' &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END; &MINLVL VALUE(1)).

---

### BR-002: The User's Own School Is Pre-filled at Startup

**Rule:** When the access check (SGM580) returns a school number, that number is loaded
into the School/Store field before the screen first opens. The school's short name is
looked up in the School/Store Master and shown next to the number; if the lookup fails
the description is left blank. The screen shows the hint "(Blanks = All School)" next to
the field.

Source: SXM574.RPG line 36 (PARM STRNO from the controller), lines 77-81 (SETOF 94; STRNO CHAIN TBLSTR; found -> MOVEL STSHRT STRDSC; not found -> MOVEL *BLANKS STRDSC); SXM574FM.DSPF line 96 ('(Blanks = All School)').

---

### BR-003: A Blank School/Store Means "All School"

**Rule:** The user may leave the School/Store field blank; when the field is zero the
description "ALL SCHOOL" is shown in the description field. In the reports, a blank
selection includes every active school (each printed under its own school number); a
non-blank selection restricts the reports to that school only.

**Business Impact:**
- Cmd02 search returning zero: the description shows "ALL SCHOOL" (informational, not an
  error).
- Cmd07 with a zero school: the description shows "ALL SCHOOL" and validation continues
  (the period, exam code, and report selection are still validated); the candidates-exist
  gate (BR-007) is skipped.

Source: SXM574.RPG lines 102-105 (KB: STRNO IFEQ *ZERO -> MOVEL ERR,1 STRDSC, where ERR,1 is the literal "ALL SCHOOL"), lines 149-153 (Cmd07: STRNO IFEQ *ZERO -> MOVEL ERR,1 STRDSC), line 214 (gate wrapped in STRNO IFNE 0); SXM574.RPG O table line 304 (ERR,1 = 'ALL SCHOOL'); SXM575.RPG lines 199-206 and SXM576.RPG lines 201-208 (report school filter: selection zero -> every record kept, grouped by the record's own school; non-zero -> records for other schools skipped).

---

### BR-004: Selected School Must Exist in the School/Store Master

**Rule:** A non-zero School/Store number must exist in the School/Store Master (TBLSTR).
On Cmd07 the field is validated; the Cmd02 search result is also checked against the
master, but with a weaker outcome (see Business Impact).

**Business Impact:**
- Cmd02 result not found: the school description field is set to the literal "ALL
  SCHOOL" (the ERR,1 message is reused in this branch); no error message is displayed
  and no row is highlighted. The value is only rejected later on Cmd07.
- Cmd07 value not found: "Store / School not exist, please check !" is shown in the
  error row with the school row highlighted.

Source: SXM574.RPG lines 106-121 (KB: SETOF 89; STRNO CHAIN TBLSTR; found -> MOVEL STSHRT STRDSC; not found -> MOVEL ERR,1 STRDSC, where ERR,1 is the literal 'ALL SCHOOL'), lines 155-165 (Cmd07: SETOF 99; STRNO CHAIN TBLSTR; found -> MOVEL STSHRT STRDSC; not found -> MOVEL ERR,2 ERROR, SETON 21).

---

### BR-005: Access Authority Check Per Selected School

**Rule:** Before the report can be submitted, the program checks whether the user is
authorised for the selected school. The original implementation (still visible,
commented out with a 08032 stamp) chained the User School Access file (SCHUAL) on user
number plus school number and called the shared school access check (SGM527). In the
staged source the SCHUAL chain and the SGM527 call are commented out, but the test on
the resulting flag (OUTCDA) remains active; a failed test shows "You are not authorised
to access this school."

**Business Impact:**
- Fail: "You are not authorised to access this school." is shown on SCRN1 with the
  school row highlighted.
- As staged, the flag (OUTCDA) is never assigned anywhere in the program and is not
  declared in the staged source, so the effective runtime outcome of this check: Unable
  to determine from source code.

Source: SXM574.RPG lines 167-181 (SETOF 96; commented KEYSTR CHAIN SCHUAL and CALL SGM527 PARM INNUMB, OUTNMA(50), STRNO, OUTNMB(30), OUTCDA(1); active: OUTCDA IFNE 'Y' -> MOVEL ERR,3 ERROR, SETON 21).

---

### BR-006: Exam Period Is Required and Must Be a Valid Month

**Rule:** The Exam Period (YYYYMM) must not be zero and must represent a real calendar
month. The month is expanded to its first day and validated as a calendar date.

**Business Impact:**
- Fail (zero): "Exam Period must not be blank !"
- Fail (invalid month): "Invalid date keyed in !"

Source: SXM574.RPG lines 183-212 (PERIOD IFEQ *ZERO -> ERR,4, SETON 22; build TEMMM=PERIOD, TEMDD=01, MOVEL to XYYMM (YMD), Z-ADD 0 ZYYMM (DMY), CALL DAT507 YMD->DMY, CALL SGM525 calendar check -> ERRFDT='Y' -> ERR,6, SETON 22).

---

### BR-007: Candidates Must Exist for the Selected Period

**Rule:** Before the report can proceed (specific-school selections only), the program
confirms that exam application data exists for the selected school and period by
positioning to the first exam application record (SXMEAPL2) at or above the key
(school, period) and reading it. If a record is read, the selection passes; if no record
at or above the key exists, the selection is rejected. For an All School selection
(School/Store blank) this check is skipped entirely.

**Business Impact:**
- Fail: "No candidate found for this PERIOD !"

**Note:** the source does not verify that the read record's school/period exactly equals
the selection, so records for a later period (same school) or a later school also
satisfy the gate as staged. A second READE after a failed first READE is unreachable (the
file is already at end of file).

Source: SXM574.RPG lines 214-232 (block wrapped in STRNO IFNE 0; RTRREC key = STRNO + PERIOD; SETLL SXMEAPL2; READE SXMEAPL2 98; record read -> MOVEL 'Y' FOUND, GOTO OUT; no record -> second, unreachable READE, then ERR,5, SETON 22).

---

### BR-008: Examination Code Is Required and Must Exist

**Rule:** The Examination Code (8-character alpha code) must not be blank and must exist
in the Examination Master (SGMEXML1). When found, the internal exam number and the exam
name are loaded and used to drive the reports.

**Business Impact:**
- Fail (blank): "Examination Code must not be blank !"
- Fail (not found): "Examination Code not found, please check !" (the internal exam
  number and name are cleared first)

Source: SXM574.RPG lines 236-255 (EXAM IFEQ *BLANKS -> ERR,7, SETON 23; SETOF 95; EXAM CHAIN SGMEXML1; found -> EXMNUM=SXMNUM, EXMDSC=SXMNAM; not found -> EXMNUM=0, MOVEL *BLANKS EXMDSC, ERR,8, SETON 23).

---

### BR-009: The "By Teaching Teacher" Report Is a Head-Office Option

**Rule:** At startup (before the screen first opens) the program scans the User School
Access file (SCHUALL1, keyed by internal user number and school number) for the signed-on
user. If any access record carries the flag SCHDFS = 'Y' and the record's school number
(STRNUM) is 150 (head-office education store), an internal indicator (14) is set. The
"Summary Report By Teaching Teachers" field on the screen (BYTCH) is declared with a
disabled (ND) display attribute unless that indicator is set, so only such users can
enter 'X' in it. The "Summary Report By Examination Candidates" field (BYPER) is
available to all authorised users. The indicator is set at most once per session and is
never cleared, even if the user later searches for a different school.

**Business Impact:**
- Users without the head-office profile can request report 1 only (or report 1 plus
  nothing else); attempting to tick both is impossible because the BYTCH field is not
  typeable.
- The exact business meaning of the SCHDFS flag: Unable to determine from source code.

Source: SXM574.RPG lines 46-67 (KEYSTR key list INNUMB + STRNO; SETLL SCHUALL1; READ loop ind 96; SCHDFS IFEQ 'Y' AND STRNUM ANDEQ 150 -> SETON 14, GOTO OUTR); SXM574FM.DSPF lines 81-85 and 92 (BYTCH: N14 DSPATR(ND), N14 DSPATR(PR)) versus BYPER (lines 93-95, no disabled attribute).

---

### BR-010: Report Selection Uses 'X' Ticks, One or Both Reports

**Rule:** The user selects which report(s) to print by typing 'X' in the option field(s):
only "Summary Report By Examination Candidates", only "Summary Report By Teaching
Teachers", or both. An empty selection, or any value other than 'X' or blank in a ticked
field, is rejected.

**Business Impact:**
- Fail: "Please select by 'X' only !" with the offending option field(s) highlighted
  (both fields highlighted when neither is selected; the specific field when a value is
  invalid).
- Success: the internal report type is set to 1 (candidates only), 2 (teachers only), or
  3 (both) and the controller submits the batch job.

Source: SXM574.RPG lines 257-294 (BYPER blank AND BYTCH blank -> ERR,9, SETON 24 and 25; BYPER not blank and not 'X' -> ERR,9, SETON 24; BYTCH not blank and not 'X' -> ERR,9, SETON 25; NKG GOTO START; both 'X' -> TYPE='3'; BYPER only -> TYPE='1'; BYTCH only -> TYPE='2').

---

### BR-011: The Report Runs as a Background Batch Job

**Rule:** Only when Cmd07 (Accept) is pressed and every validation has passed does the
screen program return without the "return" marker. The CL controller then submits
SXM574JQ as a background job (job name SXM574JQ) to a print job queue whose name is
obtained from the system options (option value 8228 via MENU16), passing the user number,
school, period, exam number, and report type. After submission the shared job status
program (MSGJOBQ) is called for job SXM574JQ. If the user pressed Cmd01 (Return)
instead, the controller ends without submitting anything.

**Business Impact:**
- The user is not blocked by the print run; job status can be seen via MSGJOBQ.
- The print job queue name is a system-wide option; if option 8228 is not maintained,
  the job queue used: Unable to determine from source code (MENU16 option table not
  staged).

Source: SXM574.RPG lines 89-92 (Cmd01: MOVEL 'KA' KEY1, GOTO END), lines 298-299 (END: SETON LR); SXM574CL.CLP lines 46-69 (CALL SXM574; IF &KEY1 *EQ 'KA' GOTO END; CHGVAR &CTLQS 8228; CALL MENU16 PARM(...); CHGVAR &JOBQ &CTLQAL; SBMJOB CMD(CALL PGM(SXM574JQ) PARM(&INNBRC &STRC &PERC &EXMC &TYPE)) JOB(SXM574JQ) JOBQ(&JOBQ); CALL MSGJOBQ PARM('SXM574JQ')).

---

### BR-012: Each Batch Job Uses a Private Work-File Member

**Rule:** SXM574JQ obtains a next-available member name from the shared work-file member
locator (MBRGET), adds that member to the WRKEAN work file (ADDMBR), and overrides the
work file to the private member before building the logical files (ADDLFMBR + OVRDBF for
WRKEANL3/WRKEANL4) and calling the report programs. After the reports run, the logical
members and the base member are removed (ZAPMBR) and all overrides are deleted (DLTOVR
*ALL). Two concurrent jobs therefore cannot interfere with each other's aggregation
data.

Source: SXM574JQ.CLP lines 18-58 (CALL MBRGET PARM(&MBR); CALL ADDMBR PARM('WRKEAN' &MBR); OVRDBF WRKEAN MBR(&MBR); per type: ADDLFMBR + OVRDBF + CALL SXM575/SXM576 + ZAPMBR; final CALL ZAPMBR PARM('WRKEAN  ' &MBR); DLTOVR FILE(*ALL)).

---

### BR-013: Report Type 1 -- By School By Grade (SXM575)

**Rule:** The "By School By Grade" report prints, for the selected exam period and
examination, one line per school and examination grade with the number of candidates and
the total examination duration in minutes and hours. Records are aggregated into the
private work file WRKEANL3 keyed by (school, grade plus zeroed fillers):

- The work file is cleared at program start (sequential read + delete to end of file).
- The exam application records (SXMEAPL3) are read from the first record of the selected
  period in file order to the end of the file (no per-record period re-check).
- Records are kept only when: the school matches the selection (blank selection keeps
  all schools, BR-003), the record status is 'A' (active), the grade exists in the Grade
  Master, the record's exam number equals the selected examination, and a duration exists
  for the grade in the Grade Duration file (grades without a duration are excluded from
  this report).
- Candidate counts and durations (in minutes, from the Grade Duration file) are summed
  per school and grade.
- On print: one line per school/grade with the school number and centre short name shown
  on the first line of each school group (repeated school lines show a blank school
  number and name); a "Sub-Total :" line per school group (candidate count, total
  minutes, total hours); a "Grand-Total:" line at the end of the report.
- Hours are computed per line as minutes divided by 60 (rounded to nearest, half-up); the
  Sub-Total/Grand-Total hours columns sum these per-line hour values, which may differ
  from total-minutes divided by 60.
- A page header is reprinted after 50 printed lines.

Source: SXM575.RPG lines 45-50 (work-file clear), lines 188-248 (RTRDTA: SETLL SXMEAPL3 PERIOD; school filter lines 199-206; SXESTS IFNE 'A' skip lines 208-210; SGMGRD chain lines 212-217; SGMDUR chain lines 221-222; WRKEANL3 chain lines 226-244), lines 120-184 (PRTDTA: school grouping, WRITESUBTOT on group change and at end, WXRDIC DIV 60 HR 155H, SCAN#/MSDUR/HSDUR and GCAN#/MGDUR/HGDUR accumulation, OVRFLW LINENO IFGT 50), lines 79-82 (OVRFLW, WRITEGRDTOT, OVRFLW, WRITEFOOTER); SXM575RP.PRTF HEADER/DETAIL/SUBTOT/GRDTOT/FOOTER record formats, 132-column page, library BIDEVPGM.

---

### BR-014: Report Type 2 -- By Teaching Teacher (SXM576)

**Rule:** The "By Teaching Teacher" report prints, for the selected exam period and
examination, one line per school, teaching teacher, and examination grade with the
number of candidates. Records are aggregated into the private work file WRKEANL4 keyed
by (school, teacher number, teacher type, grade):

- The work file is cleared at program start (sequential read + delete to end of file).
- The same extraction and filters apply as BR-013, except the Grade Duration check is
  not performed (durations are not part of this report).
- On print: the school number and centre short name are shown on the first line of each
  school group (repeated school lines show a blank school number and name); for each line
  the teacher name is resolved by teacher type: type '1' looks up the Teacher Master
  (STCMST), any other type looks up the Teaching Teacher Master (SXMTCH); the three name
  parts are concatenated by the shared name utility (SST508); if the lookup fails the
  name is left blank. The business meaning of the teacher type codes: Unable to determine
  from source code (only '1' versus other is distinguished by the source).
- No sub-total or grand-total lines are printed; the report ends with "**** END OF
  REPORT ****". A page header is reprinted after 50 printed lines.

Source: SXM576.RPG lines 51-56 (work-file clear), lines 190-241 (RTRDTA: same filters without the SGMDUR check; WRKEANL4 keyed by STRNO1 + SXETCH + SXETTY + SXGRDN), lines 117-186 (PRTDTA: XTRNO school repeat suppression; WXETTY IFEQ '1' -> CHAIN STCMST else CHAIN SXMTCH; CALL SST508 PARM (STFNAM/STLNAM/STONAM or SXFNAM/SXLNAM/SXONAM), TNAME; not found -> TNAME blanks); SXM576RP.PRTF HEADER/DETAIL/FOOTER record formats, 132-column page, library BIDEVPGM.

---

### BR-015: Report Headers and Footers

**Rule:** Both reports print a header on the first page and on every overflow page:
program ID, the controller title from the System Control file (MENUCTL), the signed-on
user ID, the system date (with century, via DATE10) and time, the title ("Pre-Examination
Preparation Report-By School By Grade" or "Pre-Examination Preparation Report-By
Teaching Teacher"), "For Period:" with the selected period, "Examination:" with the exam
code and exam name (resolved from the examination register SGMEXM by internal number;
left blank if the lookup fails), and the page number. Both reports end with the footer
line "**** END OF REPORT ****".

Source: SXM575.RPG / SXM576.RPG (CHAIN SGMEXM 93 -> EXAM=SXMSNM, EXMDSC=SXMNAM else blanks; INIT: OPEN/CHAIN/CLOSE MENUCTL, CALL DATE10 -> SCDATE; OVRFLW: LINENO IFGT 50 -> WRITEHEADER); SXM575RP.PRTF / SXM576RP.PRTF HEADER and FOOTER record formats.

---

### BR-016: The Module Is Read-Only Against Master Data

**Rule:** No master file is updated, inserted, or deleted by any program in this module.
SXM574 performs only read/chain access. SXM575 and SXM576 write only to the private
WRKEAN work-file members (created and removed by SXM574JQ) and to the printer file.

Source: SXM574.RPG file declarations (all disk files input-only), SXM575.RPG / SXM576.RPG (writes limited to WRKEANL3 / WRKEANL4 and the PRINTER file).

---

## 9. User Stories

### US-001 | Secure Access to Pre_Exam Preparation Report

**As a** school administration user,
**I want to** be sure that only authorised staff can open the Pre_Exam Preparation
Report module,
**so that** examination preparation data is protected from unauthorised users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (minimum access level 1), then only
  authorised users are allowed in. Everyone else is turned away before the screen is
  shown, with no error message.
- Given an authorised user passes the access check and the check returned a school
  number, then the selection screen opens with that school pre-filled and the school's
  short name shown.
- Given the user leaves the school field blank, then the description shows "ALL SCHOOL"
  and the reports will cover every active school.

**Business Rules Covered:** BR-001 (access check required), BR-002 (own school
pre-filled), BR-003 (blank means all school)

#### User Interface

No screen is presented during the access check. If the user passes, the selection screen
opens immediately (green-screen title: "Print Pre Examination Perparation - Report",
DDS record format: SCRN1). If the user does not pass, the system returns quietly to the
calling menu.

---

### US-002 | Select the School, Exam Period, Examination Code, and Report(s)

**As a** school administration user,
**I want to** specify which school (or all schools), exam period, examination code, and
summary report(s) I need,
**so that** the printed preparation summaries cover precisely what I am planning for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a school number that exists, then the school's short name appears next to
  the number.
- Given I press Cmd02, then a store search opens; if the returned number is zero the
  description shows "ALL SCHOOL"; if the returned number exists, the school's short name
  is shown.
- Given the Cmd02 search returns a number that does not exist, then the description
  field shows the "ALL SCHOOL" text (no error is displayed at this step); the selection
  is only rejected when I press Cmd07.
- Given I press Cmd03, then an exam code search opens; when I select a code, its
  internal number and name appear below the code field.
- Given I type an exam period that is not a valid month (YYYYMM), then "Invalid date
  keyed in !" is shown.
- Given no exam application data exists for my chosen school and period, then "No
  candidate found for this PERIOD !" is shown.
- Given I type an examination code that does not exist, then "Examination Code not
  found, please check !" is shown.
- Given I type 'X' in one or both report option fields and press Cmd07, then exactly
  that report (or both, in that order) is queued for printing.
- Given I tick nothing, or type anything other than 'X' in an option field, then
  "Please select by 'X' only !" is shown and the offending option field(s) are
  highlighted.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-006, BR-007, BR-008, BR-010

#### User Interface

**Screen:** Pre_Exam Preparation Report (green-screen title: "Print Pre Examination
Perparation - Report", DDS record format: SCRN1). Fields: School/Store number (row 5)
with short name (row 5, hint "(Blanks = All School)"), Examination Period YYYYMM (row 7,
hint "( YYYYMM )"), Examination Code (row 9) with resolved exam number and name (rows
9-10), and two report options (row 14 "Summary Report By Examination Candidates", row
16 "Summary Report By Teaching Teachers", under the heading "'X' To Select Report To
Print:"). Action keys: Cmd01 (Return), Cmd02 (Srch Store), Cmd03 (Srch Exam Code),
Cmd07 (Accept). The date and time appear at the top right.

---

### US-003 | Submit the Preparation Reports as a Background Job

**As a** school administration user,
**I want to** submit the preparation reports and be able to continue working while they
print,
**so that** I am not tied to the screen while the reports run.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 with a fully valid selection, then the system submits a background
  job named SXM574JQ to the configured print job queue.
- Given the job is submitted, then the system shows the job status via the shared job
  message program.
- Given I press Cmd01 instead of Cmd07, then nothing is submitted and I return to the
  menu.
- Given I requested the candidates report (or both), then the "By School By Grade"
  report prints: one line per school and grade with the candidate count and total
  duration in minutes and hours, a Sub-Total line per school, and a Grand-Total line at
  the end.
- Given I requested the teacher report (or both), then the "By Teaching Teacher" report
  prints: one line per school, teacher (number, type, name), and grade with the
  candidate count; no totals.
- Given I requested both reports, then the candidates report prints first and the
  teacher report immediately follows in the same job.
- Given the same selection is submitted twice at once by two users, then each job works
  on its own private copy of the aggregation work file and the results do not mix.
- Given both reports run, then each prints a page header (user, date, time, period, exam
  code and name, page number) on the first page and after every 50 lines, and ends with
  "**** END OF REPORT ****".

**Business Rules Covered:** BR-011 (background job submission), BR-012 (private work
file), BR-013 (report 1 content), BR-014 (report 2 content), BR-015 (headers and
footers)

#### User Interface

No screen is shown while the job runs; the job status message comes from the shared
program MSGJOBQ after submission.

**Note for Business Owners:** the exact destination print queue is set by system option
8228 (looked up via MENU16), which is not staged. Unable to determine from source code
which queue is configured in production.

---

### US-004 | Head-Office Access to the Teacher Workload View

**As a** head-office examination staff member,
**I want to** be able to request the "Summary Report By Teaching Teachers" view,
**so that** I can see how many candidates each teaching teacher is responsible for ahead
of the examination.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given my user profile is a head-office profile (the access check returned school 150
  and my school access list carries the required flag), when the screen opens, then the
  "Summary Report By Teaching Teachers" option is available for me to tick.
- Given I am not a head-office profile, when the screen opens, then the "Summary Report
  By Teaching Teachers" option is not typeable; I can only request the "Summary Report
  By Examination Candidates" view.
- Given the availability is decided when the screen opens, then it does not change if I
  later search for a different school.
- Given the business meaning of the access-list flag used for this gate, then: Unable to
  determine from source code.

**Business Rules Covered:** BR-009 (head-office gate for the teacher report)

#### User Interface

On SCRN1, row 14 shows "Summary Report By Examination Candidates" (always available) and
row 16 shows "Summary Report By Teaching Teachers" (available only to head-office
profiles). No additional screen is involved.

---

### US-005 | Clear Error Guidance When the Selection Cannot Be Processed

**As a** school administration user,
**I want to** see a clear error when my selection is incomplete, invalid, or not
authorised,
**so that** I can correct my entry instead of wondering why nothing happens.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given my selected school does not exist in the school register, then "Store / School
  not exist, please check !" is shown and the school row is highlighted.
- Given I am not authorised for the selected school (per the authority check as staged),
  then "You are not authorised to access this school." is shown.
- Given my exam period is blank, then "Exam Period must not be blank !" is shown and the
  period row is highlighted.
- Given my examination code is blank, then "Examination Code must not be blank !" is
  shown and the exam code row is highlighted.
- Given I select no report, then "Please select by 'X' only !" is shown with both
  option fields highlighted.
- Given an error is shown, then the screen stays open so I can correct the entry and
  press Cmd07 again.

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-007, BR-008, BR-010

#### User Interface

Errors appear in the red message row (row 19) of SCRN1, with the related field row
highlighted. For Cmd02 school search failures the message appears in the school
description field instead.

---

## 9A. Embedded ERD (Business View)

> **Note:** Full ERD also available as SXM574-ERD.md. Embedded below in full.

### 9A.1 Entity Overview

| Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Application | SXMEAPL2 / SXMEAPL3 (orderings) | School + Period (SXMEAPL2); period-first ordering (SXMEAPL3, inferred) | Central -- candidates-exist gate (SXM574) and report extraction (SXM575/SXM576) |
| Examination Master | SGMEXML1 | Exam Code | Read-only -- code to internal exam number + name (screen) |
| Examination | SGMEXM | Exam Number | Read-only -- internal number to code + name (report header) |
| Grade Master | SGMGRD | Grade Number | Read-only -- grade filter (must belong to selected exam) and grade name |
| Grade Duration | SGMDUR | Grade Number | Read-only -- exam duration in minutes (report 1 only) |
| School/Store | TBLSTR | STRNUM | Read-only -- school validation and names |
| User School Access | SCHUALL1 | User Number + School Number | Read-only -- startup scan for the head-office gate (SCHDFS flag, store 150) |
| User School Access (original) | SCHUAL | SCHNUM + STRNUM | Read-only (by design) -- commented-out authority path (08032) |
| Teacher | STCMST | Teacher Number | Read-only -- teacher name for type '1' (report 2) |
| Teaching Teacher | SXMTCH | Teacher Number | Read-only -- teacher name for other types (report 2) |
| Work File (report 1) | WRKEAN / WRKEANL3 | School + Grade + fillers (aggregation key) | Per-job private -- candidate count and duration minutes per school and grade |
| Work File (report 2) | WRKEAN / WRKEANL4 | School + Teacher + Type + Grade (aggregation key) | Per-job private -- candidate count per school, teacher, grade |
| System Control | MENUCTL | (none; positional) | Screen and report header text |

### 9A.2 Entity Definitions

Field-level detail below is limited to fields provable from the staged program sources
(SXM574.RPG, SXM575.RPG, SXM576.RPG, SXM575RP.PRTF, SXM576RP.PRTF) because the physical
file definitions for most files are not staged.

#### 9A.2.1 Exam Application (SXMEAPL2 / SXMEAPL3)

> **Gap:** the physical file sources and key layouts are not staged. The SXMEAPL3
> ordering is inferred from the SETLL-by-period + sequential read in the report
> programs.

| Field | Business meaning | Notes |
|---|---|---|
| SchoolNumber (STRNO) | School number | part of SXMEAPL2 key (RTRREC) |
| ExamPeriod (PERIOD) | Exam period YYYYMM | part of SXMEAPL2 key (RTRREC); SETLL key for SXMEAPL3 |
| ReportSchool (SXESTR) | School the record reports under (zero = all-school master) | drives the report school grouping |
| Status (SXESTS) | Record status | only 'A' (active) records are reported |
| ExamNumber (SXMNUM) | Internal exam number | must equal the selected exam number |
| GradeNumber (SXGRDN) | Grade number | resolved via Grade Master; aggregation key part |
| TeacherNumber (SXETCH) | Teaching teacher number | report 2 column; aggregation key part |
| TeacherType (SXETTY) | Teacher type flag | '1' -> Teacher Master, other -> Teaching Teacher Master |

#### 9A.2.2 Examination Master (SGMEXML1)

> **Gap:** the physical file source is not staged; fields below are provable from the
> program usage.

| Field | Business meaning | Notes |
|---|---|---|
| ExamCode (EXAM) | 8-character exam code | key; typed/searched on SCRN1 row 9 |
| ExamNumber (SXMNUM) | Internal numeric exam number | loaded into EXMNUM; passed to the batch job |
| ExamName (SXMNAM) | Exam description | shown on SCRN1 row 10 |

#### 9A.2.3 Examination (SGMEXM)

> **Gap:** file definition not staged. Provable fields: exam number (lookup), exam code
> (SXMSNM), exam name (SXMNAM). Read-only; SXM575/SXM576 chain it to print the exam
> code and name in the report header (blanks if not found).

#### 9A.2.4 Grade Master (SGMGRD)

> **Gap:** file definition not staged. Provable fields: grade number (SXGRDN lookup),
> exam number (SXMNUM), grade name (SXMGNM). Read-only; the reports chain it to keep
> only grades of the selected exam and to print the grade name.

#### 9A.2.5 Grade Duration (SGMDUR)

> **Gap:** file definition not staged. Provable fields: grade number (SXGRDN lookup),
> duration minutes (SXDDUR). Read-only; SXM575 chains it on the grade number and uses
> the duration in minutes as the report's duration base. Records whose grade has no
> duration are excluded from report 1.

#### 9A.2.6 School/Store (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (staged; MMSRC).

| Field | Type | Business meaning |
|---|---|---|
| SchoolNumber (STRNUM) | Numeric 3,0 | Primary key; entered on SCRN1 row 5 |
| SchoolName (STRNAM) | Character 30 | Full name (not used by this module) |
| ShortName (STSHRT) | Character 8 | Short name on the screen (row 5) and in both reports |

#### 9A.2.7 User School Access (SCHUALL1)

> **Gap:** file definition not staged. Provable fields: user number (INNUMB lookup),
> school number (STRNO lookup), store number in record (STRNUM), default flag (SCHDFS).
> Scanned once at startup by SXM574 for the head-office gate: a record with the default
> flag 'Y' for a user whose scan is positioned at school 150 enables the "By Teaching
> Teacher" report option.

#### 9A.2.8 User School Access (SCHUAL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf` (staged). Used by the original (08032)
per-school authority check; the chain and the SGM527 call are commented out in the
staged source.

| Field | Type | Business meaning |
|---|---|---|
| UserNumber (SCHNUM) | Numeric 5,0 | PK part 1 |
| SchoolNumber (STRNUM) | Numeric 3,0 | PK part 2 |
| UserAccessLevel (SCHALN) | Numeric 1,0 | Access level per school |
| DefaultFlag (SCHDFS) | Character 1 | Default flag |

#### 9A.2.9 Teacher (STCMST) and Teaching Teacher (SXMTCH)

> **Gap:** SXMTCH definition not staged (the SXM576 header notes a 2011 recompile after
> its address fields grew from 30 to 40 characters); STCMST is staged in another module
> folder (01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf). Registers of
> teacher names (three name components each); report 2 selects the register by teacher
> type ('1' -> STCMST with STFNAM/STLNAM/STONAM, other -> SXMTCH with SXFNAM/SXLNAM/
> SXONAM) and assembles the display name via SST508 into a 40-character field.

#### 9A.2.10 Work File (WRKEAN + WRKEANL3 / WRKEANL4)

> **Gap:** file definitions not staged. Aggregation keys and fields below are provable
> from the KLIST/WRITER/UPDATR usage in SXM575/SXM576.

| Field | Business meaning | Notes |
|---|---|---|
| SchoolNumber (WXSSTR) | School the line reports under | WRKEANL3 key part 1 (30); WRKEANL4 key part 1 (30) |
| GradeNumber (WXGRDN) | Grade number | WRKEANL3 key part 6; WRKEANL4 key part 4 |
| TeacherNumber (WXETCH) | Teacher number | WRKEANL4 key part 2 |
| TeacherType (WXETTY) | Teacher type | WRKEANL4 key part 3 |
| ExamPeriod (SXEPER) | Exam period of the line | carried from the application record |
| CandidateCount (WCAN#) | Candidates aggregated on the line | incremented per application record |
| TotalDurationMinutes (WXRDIC) | Duration minutes aggregated on the line | report 1 only; from Grade Duration |

The WRKEANL3 key also carries three zeroed filler parts (EDATE, ENR1, ENR2, ENR3) used
in the program's chain key list; WRKEANL4 chains on (school, teacher, type, grade).

#### 9A.2.11 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| SystemNameCentred (CTLCTR) | Character 40 | Centred system name in screen and report headers |
| ScreenTitle (CTLSCR) | Character 78 | Screen footer title |

### 9A.3 Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign keys.

| ID | From | To | Type | Status | Description |
|---|---|---|---|---|---|
| R-001 | Exam Application | Examination Master | Many-to-one | Confirmed | SXM574 resolves the code to the internal exam number; the reports keep only records whose exam number equals the selected one. |
| R-002 | Exam Application | Examination (SGMEXM) | One-to-one (reverse) | Confirmed | SXM575/SXM576 chain SGMEXM on the internal exam number to print the code and name in the header. |
| R-003 | Exam Application | School/Store | Many-to-one | Confirmed | School number part of the SXMEAPL2 key; SXM574 validates the selection against TBLSTR; reports print the centre short name. |
| R-004 | Exam Application | Grade Master | Many-to-one | Confirmed | Grade must exist and belong to the selected exam (SXMNUM match); grade name printed. |
| R-005 | Grade Duration | Grade Master | One-to-one (optional) | Confirmed | SXM575 skips records whose grade has no duration record; SXM576 does not use durations. |
| R-006 | Exam Application | Teacher / Teaching Teacher | Many-to-one, conditional | Confirmed | Teacher type flag selects STCMST ('1') or SXMTCH (other); name assembled by SST508 (report 2 only). |
| R-007 | Exam Application | Work File (report 1) | One-to-many (aggregation) | Confirmed | Per-job counts of candidates and duration minutes per school and grade. |
| R-008 | Exam Application | Work File (report 2) | One-to-many (aggregation) | Confirmed | Per-job counts of candidates per school, teacher, type, and grade. |
| R-009 | User School Access (SCHUALL1) | School/Store | Many-to-one | Confirmed | Startup scan for the head-office gate (store 150 + SCHDFS='Y'). |
| R-010 | User School Access (SCHUAL) | School/Store | Many-to-one | Confirmed | Original authority reference; chain commented out in staged source (08032). |
| R-011 | SXM574 (module) | Exam Application (SXMEAPL2) | Read-only scan | Confirmed | SETLL/READE at (school, period) to confirm application data exists before submission (specific-school selections only). |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | No master file is written; SXM574 performs only read/chain access, and SXM575/SXM576 write only to the private WRKEAN members and the printer files. |
| Per-job private work file | SXM574JQ creates a private member of WRKEAN (MBRGET + ADDMBR + OVRDBF), builds the logical files WRKEANL3/WRKEANL4 on it (ADDLFMBR + OVRDBF), and removes everything after the reports (ZAPMBR + DLTOVR *ALL), so concurrent jobs do not mix data. |
| Aggregation before print | Both reports first aggregate the application records into work-file lines (count, plus duration minutes for report 1) and then print the aggregated lines -- the report is a projection, not a record listing. |
| Status filter | Only records with status 'A' (active) are aggregated. |
| Two name registers | Report 2 teacher names come from one of two registers selected by a 1-character type flag on the application record. |
| Head-office gate | The teacher report option is indicator-gated in the display file and set from a one-time SCHUALL1 scan (store 150 + SCHDFS='Y'); the indicator is never cleared during the session. |
| Page break at 50 lines | OVRFLW reprints the header after every 50 printed lines on the 132-column page. |
| Scan has no period stop | Both reports read from the first record at-or-above the selected period to end of file without a per-record period re-check. |
| MENUCTL positional access | No key field; chained on key 1. |

### 9A.5 ERD Diagram (fig4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION {
        numeric SchoolNumber
        numeric ExamPeriod
        numeric ReportSchool
        char Status
        numeric ExamNumber FK
        numeric GradeNumber FK
        numeric TeacherNumber
        char TeacherType
    }
    EXAMINATION_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    EXAMINATION {
        numeric ExamNumber PK
        string ExamCode
        string ExamName
    }
    GRADE_MASTER {
        numeric GradeNumber PK
        numeric ExamNumber FK
        string GradeName
    }
    GRADE_DURATION {
        numeric GradeNumber PK
        numeric DurationMinutes
    }
    SCHOOL_STORE {
        numeric SchoolNumber PK
        string SchoolName
        string ShortName
    }
    TEACHER {
        numeric TeacherNumber PK
        string TeacherName
    }
    TEACHING_TEACHER {
        numeric TeacherNumber PK
        string TeacherName
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        numeric SchoolNumber PK
        numeric StoreNumber
        char DefaultFlag
    }
    WORK_FILE_SCHOOL_GRADE {
        numeric SchoolNumber PK
        numeric GradeNumber PK
        numeric CandidateCount
        numeric TotalDurationMinutes
    }
    WORK_FILE_TEACHER_GRADE {
        numeric SchoolNumber PK
        numeric TeacherNumber PK
        char TeacherType PK
        numeric GradeNumber PK
        numeric CandidateCount
    }
    EXAM_APPLICATION }o--|| EXAMINATION_MASTER : "applies for exam"
    EXAM_APPLICATION }o--|| SCHOOL_STORE : "taken at school"
    EXAM_APPLICATION }o--|| GRADE_MASTER : "sits grade"
    GRADE_DURATION ||--o| GRADE_MASTER : "duration for grade"
    EXAM_APPLICATION }o--o| TEACHER : "examined by teacher type 1"
    EXAM_APPLICATION }o--o| TEACHING_TEACHER : "taught by other teacher types"
    EXAM_APPLICATION ||--o{ WORK_FILE_SCHOOL_GRADE : "aggregated by school and grade"
    EXAM_APPLICATION ||--o{ WORK_FILE_TEACHER_GRADE : "aggregated by school teacher and grade"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_STORE : "grants access to"
```

---

## 10. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Store search result exists (Cmd02) | CHAIN TBLSTR not found | STRDSC = ERR,1 "ALL SCHOOL" literal (no error flag; defect -- see section 23) |
| V-002 | School exists (Cmd07) | STRNO nonzero, CHAIN TBLSTR not found | ERR,2 "Store / School not exist, please check !" (ind 21) |
| V-003 | Authority flag is 'Y' | OUTCDA *NE 'Y' | ERR,3 "You are not authorised to access this school." (ind 21) |
| V-004 | Exam Period not zero | PERIOD = 0 | ERR,4 "Exam Period must not be blank !" (ind 22) |
| V-005 | Exam Period valid month (SGM525) | Calendar check fails | ERR,6 "Invalid date keyed in !" (ind 22) |
| V-006 | Candidates exist for school + period (specific school selection only) | No SXMEAPL2 record read at or above (STRNO, PERIOD) | ERR,5 "No candidate found for this PERIOD !" (ind 22) |
| V-007 | Examination Code not blank | EXAM blank | ERR,7 "Examination Code must not be blank !" (ind 23) |
| V-008 | Examination Code exists (SGMEXML1) | CHAIN not found | ERR,8 "Examination Code not found, please check !" (ind 23) |
| V-009 | Report selection ticks | 0 ticked, or any ticked value not 'X' | ERR,9 "Please select by 'X' only !" (inds 24/25 as appropriate) |

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Exam Application | Candidate exam application record | school, period, report school, status, exam number, grade, teacher number/type | SXMEAPL2/3 | Existence gate (SXM574); report aggregation (SXM575/576) |
| Examination Master | Exam code register | exam code, exam number, exam name | SGMEXML1 | Code resolution on the screen |
| Examination | Exam number register | exam number, exam code, exam name | SGMEXM | Report header fields |
| Grade Master | Grade register per exam | grade number, exam number, grade name | SGMGRD | Record filter; grade name in reports |
| Grade Duration | Duration per grade | grade number, duration minutes | SGMDUR | Report 1 duration base |
| School/Store | School register | STRNUM, STRNAM, STSHRT | TBLSTR | School validation and names |
| User School Access | Per-school user access | INNUMB, STRNO, STRNUM, SCHDFS | SCHUALL1, SCHUAL | Head-office gate; authority design (chain commented out) |
| Name Registers | Teacher names (two registers) | three name components each | STCMST, SXMTCH | Report 2 teacher name via SST508 |
| Work File Aggregations | Per-job report projections | school, grade, teacher, type, candidate count, duration minutes | WRKEAN, WRKEANL3, WRKEANL4 | Aggregation and print source |
| System Control | Screen and report header | CTLCTR, CTLSCR | MENUCTL | Header display |

---

## 12. Database Analysis

### 12.1 ERD Diagram

See section 9A.5 (Figure 4 -- ERD), embedded in full in section 9A. Physical layouts
staged: TBLSTR (MMSRC), SCHUAL. Not staged: SXMEAPL2, SXMEAPL3, SGMEXML1, SGMEXM,
SGMGRD, SGMDUR, SCHUALL1, SXMTCH, WRKEAN, WRKEANL3, WRKEANL4 (STCMST is staged in the
SST930 module folder).

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup (CL) | IBM i user profile | SGM580 auth check | Authenticated user number, school number |
| Head-office gate (RPG) | INNUMB, STRNO | SETLL/READ SCHUALL1; SCHDFS='Y' and STRNUM=150 test | Indicator 14 (BYTCH typeable) |
| Screen setup (RPG) | INNUMB, STRNO | MENUCTL chain, DATE10, TBLSTR chain | Screen header, date, school short name |
| SCRN1 display | (none) | EXFMT SCRN1 | STRNO, PERIOD, EXAM, BYPER, BYTCH from user |
| Store search (CF02) | INNUMB, STRNO | SGM526; TBLSTR chain | STRNO/STRDSC updated |
| Exam search (CF03) | EXAM | SXM505; SGMEXML1 chain | EXAM/EXMNUM/EXMDSC updated |
| Cmd07 validation | all SCRN1 fields | TBLSTR, authority flag, SGM525/DAT507, SXMEAPL2 scan (specific school), SGMEXML1, tick check | Pass (KEY1 blank, TYPE, PERIOD, EXMNUM) or error |
| Batch submission (CL) | TYPE, PERIOD, EXMNUM, STRNO, INNBR | MENU16 option 8228; SBMJOB SXM574JQ; MSGJOBQ | Background job SXM574JQ |
| Work-file setup (JQ) | STRC, PERC, EXMC, RTYPE | MBRGET/ADDMBR/OVRDBF; ADDLFMBR/OVRDBF per type | Private WRKEAN member + logical members |
| Aggregation (SXM575/576) | Private logical member | SETLL/READE SXMEAPL3; master lookups; WRKEANL3/4 chain/create | Aggregated work-file lines |
| Report print (SXM575/576) | Aggregated lines | SETLL *LOVAL, READ; lookups; OVRFLW paging | Printed report (SXM575RP / SXM576RP) |
| Cleanup (JQ) | (none) | ZAPMBR members; DLTOVR *ALL | Clean job environment |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection (SXM574FM, record format: SCRN1)

**Screen identifier:** `SXM574` (row 1, column 2, WHITE)
**Title:** "Print Pre Examination Perparation - Report" (row 2, columns 18+, Reverse Image; source spelling of "Preparation")
**Screen size:** 24 rows x 80 columns, DS3; MSGLOC(24); KEEP; PRINT

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 1 | SXM574 | Literal | WHITE |
| 1 | 18 | CTLCTR (40A) | Output | System name centred (Reverse Image, WHITE) |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date, EDTWRD, HIGHLIGHT, YELLOW |
| 2 | 18 | 'Print Pre Examination Perparation - Report' | Literal | Reverse Image, WHITE |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | YELLOW |
| 4 | 15 | 'To Print Listing For:' | Literal | Underline, YELLOW |
| 5 | 15 | 'School / Store....:' | Literal | WHITE |
| 5 | 35 | STRNO (3Y,0) | Input/Output | *IN21: Reverse Image + PC; EDTCDE(Z), TURQUOISE |
| 5 | 39 | STRDSC (20A) | Output | School short name, PINK |
| 6 | 39 | '(Blanks = All School)' | Literal | BLUE |
| 7 | 15 | 'Examination Period:' | Literal | WHITE |
| 7 | 35 | PERIOD (6Y,0) | Input/Output | YYYYMM; *IN22: Reverse Image + PC; EDTCDE(Z), TURQUOISE |
| 7 | 43 | '( YYYYMM )' | Literal | GREEN |
| 9 | 15 | 'Examination Code..:' | Literal | WHITE |
| 9 | 35 | EXAM (8A) | Input/Output | *IN23: Reverse Image + PC; TURQUOISE |
| 9 | 44 | EXMNUM (6Y,0) | Output | Internal exam number, EDTCDE(Z) |
| 10 | 35 | EXMDSC (40A) | Output | Exam name, PINK |
| 12 | 15 | ''X' To Select Report To Print:' | Literal | Underline, YELLOW |
| 14 | 15 | BYPER (1A) | Input/Output | *IN24: Reverse Image + PC; TURQUOISE |
| 14 | 17 | 'Summary Report By Examination Candidates' | Literal | GREEN |
| 16 | 15 | BYTCH (1A) | Input/Output | *IN25: Reverse Image + PC; N14: Disabled (ND) / Print (PR); TURQUOISE |
| 16 | 17 | 'Summary Report By Teaching Teachers' | Literal | GREEN |
| 19 | 11 | ERROR (60A) | Output | RED |
| 21 | 2 | CTLSCR (78A) | Output | Screen footer, Underline, WHITE |
| 22 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 22 | 31 | 'Cmd 02 = Srch Store' | Literal | WHITE |
| 22 | 57 | 'Cmd 03 = Srch Exam Code' | Literal | WHITE |
| 23 | 31 | 'Cmd 07 = Accept' | Literal | HIGHLIGHT, BLUE, RED |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Exit (KEY1='KA'); nothing submitted |
| CF02 | KB | Store search (SGM526) |
| CF03 | KC | Exam code search (SXM505) |
| CF07 | KG | Accept -- validate and return to controller for batch submission |

---

## 15. Reports

| Report | Program | Trigger | Type | Description |
|---|---|---|---|---|
| Pre-Examination Preparation Report - By School By Grade | SXM575 (SXM575RP) | SCRN1 BYPER tick -- submitted as background job via SXM574CL/SXM574JQ | Batch print, 132-column page | One line per school and grade: Centre (number + short name on group's first line), Grade, No. Of Candidates, Total Duration Minutes, Hours. "Sub-Total :" line per school; "Grand-Total:" line at the end. Header shows user, date, time, title, period, examination code + name, page number. Page breaks after 50 lines; footer "**** END OF REPORT ****". |
| Pre-Examination Preparation Report - By Teaching Teacher | SXM576 (SXM576RP) | SCRN1 BYTCH tick (head-office profiles only) -- submitted as background job via SXM574CL/SXM574JQ | Batch print, 132-column page | One line per school, teacher, and grade: Centre (number + short name on group's first line), Teaching Teacher Number, Type, Name, Grade, No. Of Candidates. No sub-totals or grand total. Header and page-break behaviour as report 1; footer "**** END OF REPORT ****". |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| SGM580 | SXM574CL | School User authentication (MINLVL=1, PRGNM='SXM574') | Available (SCSRC) |
| MENU16 | SXM574CL | System option lookup (print job queue, option 8228) | Available (CTLSRC) |
| MSGJOBQ | SXM574CL | Job status message for SXM574JQ | Available (CTLSRC) |
| MBRGET | SXM574JQ | Next available work-file member name | Available (staged in _SUBPROGRAMS; live library unconfirmed) |
| ADDMBR | SXM574JQ | Add member to WRKEAN | Available (staged in _SUBPROGRAMS; live library unconfirmed) |
| ADDLFMBR | SXM574JQ | Add logical member on the private WRKEAN member | Available (staged in _SUBPROGRAMS; live library unconfirmed) |
| ZAPMBR | SXM574JQ | Remove work-file members | Available (staged in _SUBPROGRAMS; live library unconfirmed) |
| SXM575 | SXM574JQ | Report 1: By School By Grade | Available (companion, staged) |
| SXM576 | SXM574JQ | Report 2: By Teaching Teacher | Available (companion, staged) |
| DATE10 | SXM574, SXM575, SXM576 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM574 | Date format conversion (month validation) | Available (CTLSRC) |
| SGM525 | SXM574 | Calendar date validation | Available (staged in _SUBPROGRAMS) |
| SGM526 | SXM574 (CF02) | Store search | Available (staged in _SUBPROGRAMS) |
| SXM505 | SXM574 (CF03) | Exam code search | Not found (not staged) |
| SGM527 | SXM574 (authority) | School access check | Available (staged in _SUBPROGRAMS); call commented out in staged source |
| SST508 | SXM576 | Name assembly (teacher) | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| SXM574FM | SXM574 | Selection screen (SCRN1) |
| SGM526FM | SGM526 | Store search display |

### 16.3 Printer Files

| File | Program | Purpose |
|---|---|---|
| SXM575RP | SXM575 | By School By Grade report (HEADER/DETAIL/SUBTOT/GRDTOT/FOOTER, 132 columns) |
| SXM576RP | SXM576 | By Teaching Teacher report (HEADER/DETAIL/FOOTER, 132 columns) |

---

## 17. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "ALL SCHOOL" | STRNO zero on Cmd02 result or Cmd07 -- informational; also (defect) shown for a Cmd02 result not in TBLSTR | SCRN1 description field (STRDSC); on Cmd07 no highlight (SETON 21 commented out) |
| ERR,2 | "Store / School not exist, please check !" | CHAIN TBLSTR not found on Cmd07 | SCRN1 row 19, ind 21 |
| ERR,3 | "You are not authorised to access this school." | OUTCDA *NE 'Y' (flag never assigned in staged source) | SCRN1 row 19, ind 21 |
| ERR,4 | "Exam Period must not be blank !" | PERIOD zero | SCRN1 row 19, ind 22 |
| ERR,5 | "No candidate found for this PERIOD !" | No SXMEAPL2 record read at or above (STRNO, PERIOD) -- specific-school selections only | SCRN1 row 19, ind 22 |
| ERR,6 | "Invalid date keyed in !" | SGM525 calendar check fails | SCRN1 row 19, ind 22 |
| ERR,7 | "Examination Code must not be blank !" | EXAM blank | SCRN1 row 19, ind 23 |
| ERR,8 | "Examination Code not found, please check !" | CHAIN SGMEXML1 not found | SCRN1 row 19, ind 23 |
| ERR,9 | "Please select by 'X' only !" | 0 report options ticked, or a ticked value not exactly 'X' | SCRN1 row 19, inds 24/25 as appropriate |

ERR,10-ERR,15 declared in the array (15 elements) but never assigned in SXM574. The
report programs (SXM575/SXM576) do not define error messages; invalid master lookups
result in blank header/name fields rather than errors.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 auth in SXM574CL (MINLVL=1, PRGNM='SXM574') | Silent exit on failure |
| Per-school authority | Flag test OUTCDA = 'Y'; original SCHUAL chain + SGM527 call commented out (08032) | Effective behaviour as staged: Unable to determine from source code |
| Head-office gate | BYTCH option enabled only when the one-time SCHUALL1 scan finds SCHDFS='Y' at store 150 (indicator 14) | Business meaning of SCHDFS: Unable to determine from source code |
| Write authority | None against master files; SXM575/SXM576 write only to the private WRKEAN members and the printer files | -- |
| Delete | Work-file members created by the job are removed by the job itself (ZAPMBR); DLTOVR *ALL restores file overrides | No user-facing delete |
| Batch submission | SBMJOB to a system-option-driven job queue (option 8228) | Queue name not confirmable from staging |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CLP[SXM574CL] --> AUTH[SGM580 auth]
    CLP --> MAIN[SXM574 selection]
    CLP --> MENU[MENU16 option 8228]
    CLP --> JOBQ[MSGJOBQ job status]
    CLP --> BATCH[SXM574JQ, via SBMJOB]
    MAIN --> D10[DATE10]
    MAIN --> S26[SGM526 store search, CF02]
    MAIN --> S505[SXM505 exam search, CF03]
    MAIN --> D507[DAT507]
    MAIN --> S525[SGM525 date validation]
    MAIN --> S527[SGM527, commented out]
    BATCH --> MBR[MBRGET]
    BATCH --> ADD[ADDMBR]
    BATCH --> LFM[ADDLFMBR]
    BATCH --> R1[SXM575 report 1]
    BATCH --> R2[SXM576 report 2]
    BATCH --> ZAP[ZAPMBR]
    R1 --> D10b[DATE10]
    R2 --> D10c[DATE10]
    R2 --> S508[SST508 name assembly]
```

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| SXM574CL | SGM580 | Authentication | Entry |
| SXM574CL | SXM574 | Selection screen | After auth |
| SXM574CL | MENU16 | Print job queue lookup | After return (not KA) |
| SXM574CL | SXM574JQ (SBMJOB) | Batch job run | After return (not KA) |
| SXM574CL | MSGJOBQ | Job status | After submission |
| SXM574 | DATE10 / SGM526 / SXM505 / DAT507 / SGM525 | Setup, searches, validation | As per keys/loop |
| SXM574JQ | MBRGET / ADDMBR / ADDLFMBR / SXM575 / SXM576 / ZAPMBR | Work-file member lifecycle and report dispatch | Job run |
| SXM575 | DATE10 | Report date | Report run |
| SXM576 | DATE10 / SST508 | Report date and teacher names | Report run |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM574CL] --> MAIN[SXM574 RPG]
    MAIN --> FM[SXM574FM DSPF]
    MAIN --> APL2[SXMEAPL2]
    MAIN --> EXM[SGMEXML1]
    MAIN --> TBL[TBLSTR]
    MAIN --> SCH1[SCHUAL, commented chain]
    MAIN --> SCH11[SCHUALL1, gate scan]
    CLP --> JOB[SXM574JQ CL]
    JOB --> WK1[WRKEAN / WRKEANL3]
    JOB --> WK2[WRKEAN / WRKEANL4]
    JOB --> R1[SXM575 RPG]
    JOB --> R2[SXM576 RPG]
    R1 --> PRT1[SXM575RP PRTF]
    R2 --> PRT2[SXM576RP PRTF]
    R1 --> APL3[SXMEAPL3]
    R2 --> APL3
    R1 --> MASTERS1[SGMEXM, SGMGRD, SGMDUR, TBLSTR]
    R2 --> MASTERS2[SGMEXM, SGMGRD, STCMST, SXMTCH, TBLSTR]
    CLP --> AUTH[SGM580]
    CLP --> MENU16[MENU16]
    CLP --> MSG[MSGJOBQ]
    MAIN --> UTILS[DATE10, DAT507, SGM525, SGM526, SXM505, SGM527]
    JOB --> WKUTIL[MBRGET, ADDMBR, ADDLFMBR, ZAPMBR]
    R2 --> SST508[SST508]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| SXM574CL | CLP | Controller | Available |
| SXM574 | RPG OPM | Selection screen | Available |
| SXM574FM | DSPF | Display file | Available |
| SXM574JQ | CLP | Batch job controller | Available (companion) |
| SXM575 | RPG OPM | Report 1 program | Available (companion) |
| SXM575RP | PRTF | Report 1 printer file | Available (companion) |
| SXM576 | RPG OPM | Report 2 program | Available (companion) |
| SXM576RP | PRTF | Report 2 printer file | Available (companion) |
| TBLSTR | PF | School/Store Master | Available (MMSRC) |
| SCHUAL | PF | User Access Level Control | Available (staged) |
| SCHUALL1 | PF | User School Access (gate) | Not found (not staged) |
| SXMEAPL2 | LF (inferred) | Candidates-exist gate | Not found (not staged) |
| SXMEAPL3 | LF (inferred) | Report extraction ordering | Not found (not staged) |
| SGMEXML1 | LF | Examination Master | Not found (not staged) |
| SGMEXM | PF | Examination register | Not found (not staged) |
| SGMGRD | PF | Grade Master | Not found (not staged) |
| SGMDUR | PF | Grade Duration | Not found (not staged) |
| STCMST | PF | Teacher Master | Available (staged in SST930 folder) |
| SXMTCH | PF | Teaching Teacher Master | Not found (not staged) |
| WRKEAN | PF | Work file (base) | Not found (not staged) |
| WRKEANL3 | LF | Report 1 aggregation | Not found (not staged) |
| WRKEANL4 | LF | Report 2 aggregation | Not found (not staged) |
| MENUCTL | PF | System Control | Available (CTLSRC) |
| SGM580 / MENU16 / MSGJOBQ / DATE10 / DAT507 | RPG/CLP | Auth, options, job status, dates | Available (CTLSRC/SCSRC) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | RPG/CLP | Work-file member utilities | Available (_SUBPROGRAMS; live library unconfirmed) |
| SGM525 / SGM526 / SGM527 / SST508 | RPG | Validation, search, access, names | Available (_SUBPROGRAMS) |
| SXM505 | RPG | Exam code search | Not found |

---

## 21. Logical Architecture

SXM574CL/SXM574/SXM574JQ/SXM575/SXM576 follows the standard JDA multi-part pattern:

**Tier 1 -- Controller (CLP):** SXM574CL handles authentication (SGM580), calls the
screen program, then performs the batch submission (MENU16 queue lookup + SBMJOB) and
job status (MSGJOBQ). It is the only component that submits a job.

**Tier 2 -- Selection Program (OPM RPG):** SXM574 contains all screen logic, the
head-office gate scan, searches, and validation. It communicates the outcome back through
by-reference parameters (KEY1='KA' on exit; TYPE/PERIOD/EXMNUM on success, KEY1 left
blank) rather than returning a cancel code.

**Tier 3 -- Batch Job Controller (CL):** SXM574JQ is a work-file lifecycle manager: it
creates a private WRKEAN member, dispatches the report program(s) per the report type,
and cleans up. It holds no business logic beyond the dispatch.

**Tier 4 -- Report Programs (OPM RPG, batch):** SXM575 and SXM576 are standalone report
programs that aggregate the application data into their private work-file logical member
and print. They are independent of the screen program (separate parameters, no shared
files beyond the database).

**Shared Utilities:** DATE10, DAT507, SGM525, SGM526, SGM527, SST508, MENU16, MSGJOBQ,
MBRGET, ADDMBR, ADDLFMBR, ZAPMBR.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow |
| Figure 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependency graph |
| Figure 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Program call hierarchy |
| Figure 4 | diagrams/fig4_erd.jpg | 9A.5 / 12.1 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| SXM574CL source lines | 72 |
| SXM574 RPG source lines | 312 |
| SXM574JQ source lines | 59 |
| SXM575 RPG source lines | 252 |
| SXM576 RPG source lines | 245 |
| SXM574 subroutines | 0 (in-line validation; gate scan is a tag/DO loop) |
| SXM575 subroutines | 4 (INIT, OVRFLW, PRTDTA, RTRDTA) |
| SXM576 subroutines | 4 (INIT, OVRFLW, PRTDTA, RTRDTA) |
| SXM574 external calls | 5 active (DATE10, SGM526, SXM505, DAT507, SGM525); SGM527 commented out |
| SXM574JQ external calls | 6 (MBRGET, ADDMBR, ADDLFMBR, SXM575, SXM576, ZAPMBR) |
| SXM575 external calls | 1 (DATE10) |
| SXM576 external calls | 2 (DATE10, SST508) |
| SXM574 files accessed | 5 + workstation (MENUCTL, SCHUAL, SCHUALL1, SXMEAPL2, SGMEXML1, TBLSTR) |
| SXM575 files accessed | 7 + printer (MENUCTL, SGMGRD, TBLSTR, SXMEAPL3, SGMEXM, SGMDUR, WRKEANL3, SXM575RP) |
| SXM576 files accessed | 8 + printer (MENUCTL, STCMST, SXMTCH, SGMGRD, TBLSTR, SXMEAPL3, SGMEXM, WRKEANL4, SXM576RP) |
| Indicators (SXM574) | *IN14, *IN21, *IN22, *IN23, *IN24, *IN25, *IN28 (cleared, unused), *IN89, *IN94, *IN95, *IN96, *IN98, *IN99, KA, KB, KC, KG, LR |
| Error messages | 9 assigned in SXM574 (of 15); ERR,1 also reused as the Cmd02 not-found description |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Partly commented authority block | As in SXM535/SXM538: the 08032-stamped CHAIN SCHUAL and CALL SGM527 are commented out while the active test `OUTCDA IFNE 'Y'` remains; OUTCDA is not declared in the staged source. The staged member as-is would not pass compile-time name resolution; the live member may differ. |
| 08032 modification | 08/03/2012 (Janice Tay): "Include check for sales team/staff file for user access stores" -- the gate file changed from SCHUAL to SCHUALL1, and the head-office indicator-14 logic was introduced. |
| Undeclared fields in staged SXM574 | XYYMM, ZYYMM, ERRFDT, FOUND, OUTCDA are used in active code but not declared in the staged DS spec; only TEMDAT/TEMMM/TEMDD are declared. Same pattern as SXM538; the live member may differ. |
| Unreachable 'KG' assignment | Line 296 MOVEL 'KG' KEY1 sits after every success branch already GOTO END; the success path leaves KEY1 blank. SXM574CL only tests KEY1 for 'KA', so the contract still works -- but the dead line is misleading. |
| ERR,1 reuse in Cmd02 | The Cmd02 not-found branch (line 118) writes ERR,1 ("ALL SCHOOL") into STRDSC instead of an error message (the original ERR,1-to-ERROR + SETON 23 lines are commented out). A non-existent store therefore displays as "ALL SCHOOL" and is only rejected at Cmd07. |
| Candidates gate wrapped in STRNO IFNE 0 | The SXMEAPL2 existence check (lines 214-232) only runs for specific-school selections; All School selections skip it entirely. |
| Dead second READE | Line 223 READE after a failed first READE at end of file is unreachable in effect (the file is already at EOF). |
| Report scan has no period stop | SXM575/SXM576 SETLL by period and read to end of file with no per-record period re-check; later-period records would be included if present in SXMEAPL3. |
| Hours rounding | Report 1 divides minutes by 60 per line (round half-up) and the Sub-Total/Grand-Total hours columns sum the per-line rounded values; totals can differ from exact hours. |
| Copied header artefacts | SXM574 RPG header NOTE reads "Print Pre Exmaination Report" (typo); the screen title reads "Perparation"; SXM576 RPG header reads "ByExaminer" while the report title is "By Teaching Teacher". |
| SETOF 35 in both reports | Indicator 35 is set at startup in SXM575 (line 36) and SXM576 (line 36) but no reference to it is visible in the staged source. |
| &INNBRC not forwarded | SXM574JQ receives &INNBRC but SXM575/SXM576 take only STRC/PERC/EXMC; the user number is unused by the report programs. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SXMEAPL2 / SXMEAPL3 | Not staged; key layouts and the report scan selectivity cannot be confirmed |
| SGMEXML1, SGMEXM, SGMGRD, SGMDUR, SCHUALL1, SXMTCH | Not staged; fields inferred from program usage |
| WRKEAN / WRKEANL3 / WRKEANL4 | Not staged; keys inferred from KLIST usage |
| SXM505 | Not staged; search behaviour unknown |
| MENU16 option 8228 | Option table not staged; destination queue unknown |
| SCHDFS flag and teacher type codes | No in-source documentation; business meaning unknown |

### 23.4 Commented-out / removed code

- SXM574 lines 51, 54: original `SETLL SCHUAL` / `READE SCHUAL` replaced by SCHUALL1
  (08032 stamp).
- SXM574 line 61: `MOVEL 'Y' ALLOWA` commented out inside the gate scan.
- SXM574 lines 116-117: `MOVEL ERR,1 ERROR` / `SETON 23` commented out in the Cmd02
  not-found branch (replaced by `MOVEL ERR,1 STRDSC`).
- SXM574 line 152: `SETON 21` commented out in the Cmd07 zero-school branch.
- SXM574 lines 168-174, 180: `KEYSTR CHAIN SCHUAL`, `MOVEL *BLANK OUTCDA`, `CALL SGM527
  PARM INNUMB, OUTNMA(50), STRNO, OUTNMB(30), OUTCDA(1)`, `96 DO` / `ENDDO` commented
  out (08032 stamp); active `OUTCDA IFNE 'Y'` test remains.
- SXM575 line 167: `WXSSTR CHAIN TBLSTR 57` commented out (active line chains WTRNO1).
- SXM574 line 296: `MOVEL 'KG' KEY1` unreachable dead code.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| SXMEAPL2 | Unknown | LF (inferred) | Candidates-exist gate (specific school) | Not found |
| SXMEAPL3 | Unknown | LF (inferred) | Report extraction ordering | Not found |
| SGMEXML1 | Unknown | LF | Examination Master | Not found |
| SGMEXM | Unknown | PF | Examination register (report header) | Not found |
| SGMGRD | Unknown | PF | Grade Master | Not found |
| SGMDUR | Unknown | PF | Grade Duration | Not found |
| TBLSTR | BIBASSRC/MMSRC | PF | School/Store Master | Available (MMSRC) |
| STCMST | BIBASSRC (staged) | PF | Teacher Master | Available (staged in SST930 folder) |
| SXMTCH | Unknown | PF | Teaching Teacher Master | Not found |
| SCHUALL1 | Unknown | PF | User School Access (head-office gate) | Not found |
| SCHUAL | BIBASSRC (staged) | PF | User Access Level Control | Available |
| WRKEAN | Unknown | PF | Work file (base) | Not found |
| WRKEANL3 | Unknown | LF | Report 1 aggregation | Not found |
| WRKEANL4 | Unknown | LF | Report 2 aggregation | Not found |
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control | Available (CTLSRC) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| SXM574CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| SXM574 | BIBASSRC/SCSRC | RPG OPM | Selection screen | Available |
| SXM574JQ | BIBASSRC/SCSRC | CLP | Batch job controller | Available (companion) |
| SXM575 | BIBASSRC/SCSRC | RPG OPM | Report 1 | Available (companion) |
| SXM576 | BIBASSRC/SCSRC | RPG OPM | Report 2 | Available (companion) |
| SGM580 | BIBASSRC/SCSRC | RPG OPM | Auth gate | Available |
| MENU16 | BIBASSRC/CTLSRC | CLP/RPG | Option lookup | Available (CTLSRC) |
| MSGJOBQ | BIBASSRC/CTLSRC | CLP/RPG | Job status | Available (CTLSRC) |
| DATE10 | BIBASSRC/CTLSRC | RPG OPM | Date utility | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | RPG OPM | Date format | Available (CTLSRC) |
| MBRGET | BIBASSRC (staged) | RPG OPM | Next work-file member name | Available (staged in _SUBPROGRAMS; live library unconfirmed) |
| ADDMBR | BIBASSRC (staged) | CL | Add member to physical file | Available (staged in _SUBPROGRAMS; live library unconfirmed) |
| ADDLFMBR | BIBASSRC (staged) | CL | Add member to logical file | Available (staged in _SUBPROGRAMS; live library unconfirmed) |
| ZAPMBR | BIBASSRC (staged) | CL | Remove member from file | Available (staged in _SUBPROGRAMS; live library unconfirmed) |
| SGM525 | BIBASSRC (staged) | RPG OPM | Calendar validation | Available |
| SGM526 | BIBASSRC (staged) | RPG OPM | Store search | Available |
| SXM505 | Unknown | RPG OPM | Exam code search | Not found |
| SGM527 | BIBASSRC (staged) | RPG OPM | School access check | Available (call commented out) |
| SST508 | BIBASSRC (staged) | RPG OPM | Name assembly | Available |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| SXM574FM | BIBASSRC/SCSRC | SXM574 | Available |
| SGM526FM | BIBASSRC (staged) | SGM526 | Available |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| SXM575RP | BIDEVPGM (print) | SXM575 | Available |
| SXM576RP | BIDEVPGM (print) | SXM576 | Available |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 4 | 11 | 15 |
| Programs | 18 | 1 (SXM505) | 19 |
| Display Files | 2 | 0 | 2 |
| Printer Files | 2 | 0 | 2 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Staged Path | Notes |
|---|---|---|---|---|
| SXM574CL | CLP | 72 | 01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\SXM574CL.CLP | Controller with batch submission |
| SXM574 | RPG OPM | 312 | 01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\SXM574.RPG | Selection screen; 08032 stamps; header typo "Exmaination" |
| SXM574FM | DDS DSPF | 99 | 01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\SXM574FM.DSPF | SCRN1; title typo "Perparation"; last TS 20031017 TEECH |
| SXM574JQ | CLP | 59 | 01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\SXM574JQ.CLP | Work-file member management; 05 SEP 2003 TEECH |
| SXM575 | RPG OPM | 252 | 01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\SXM575.RPG | Report 1; 04/09/2003 TEECH |
| SXM575RP | DDS PRTF | 182 | 01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\SXM575RP.PRTF | 132-column report; TS 20030905 TEECH |
| SXM576 | RPG OPM | 245 | 01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\SXM576.RPG | Report 2; header says "ByExaminer"; 18 Feb 2011 recompile note (SXMTCH address fields 30->40) |
| SXM576RP | DDS PRTF | 133 | 01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\SXM576RP.PRTF | 132-column report; TS 20030908 TEECH |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2: menu-name title, full BR/US embedding, embedded ERD (section 9A), mermaid-only diagrams |

---

## Appendix D: Program Call Matrix

### D.1 SXM574CL (5 called programs/commands)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, 'SXM574', &CANCOD, &STRNUM, &SPELVL | Authentication |
| 2 | SXM574 | &INNBR, &STRNUM, &PERIOD, &EXMNUM, &TYPE, &KEY1 (by reference) | Selection screen |
| 3 | MENU16 | 8228, &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Print job queue name |
| 4 | SXM574JQ (via SBMJOB) | &INNBRC, &STRC, &PERC, &EXMC, &TYPE | Report batch job |
| 5 | MSGJOBQ | 'SXM574JQ' | Job status message |

### D.2 SXM574 (5 active external calls; 1 commented)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | DATE10 | SCDATE | Current date |
| CF02 | SGM526 | INNUMB, STRNO | Store search |
| CF03 | SXM505 | EXAM | Exam code search |
| Cmd07 validation | DAT507 | XYYMM, 'YMD', 'DMY', ZYYMM | Month date conversion |
| Cmd07 validation | SGM525 | ZYYMM, ERRFDT | Calendar month check |
| Cmd07 authority | SGM527 | INNUMB, OUTNMA(50), STRNO, OUTNMB(30), OUTCDA(1) | School access check (commented out) |

### D.3 SXM574JQ (6 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | MBRGET | &MBR | Next available member name |
| 2 | ADDMBR | 'WRKEAN', &MBR | Add base member |
| 3 | ADDLFMBR | 'WRKEANL3'/'WRKEANL4', 'WRKEAN', &MBR | Add logical member on the private member |
| 4 | SXM575 | &STRC, &PERC, &EXMC | Report 1 (RTYPE '1'/'3') |
| 5 | SXM576 | &STRC, &PERC, &EXMC | Report 2 (RTYPE '2'/'3') |
| 6 | ZAPMBR | 'WRKEANL3'/'WRKEANL4'/'WRKEAN  ', &MBR | Remove members |

### D.4 SXM575 (1 external call)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| INIT | DATE10 | SCDATE | Report date |

### D.5 SXM576 (2 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| INIT | DATE10 | SCDATE | Report date |
| PRTDTA (teacher) | SST508 | STFNAM(12)/STLNAM(16)/STONAM(16) or SXFNAM(12)/SXLNAM(16)/SXONAM(16), TNAME | Teacher name assembly |

### D.6 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 19 (SXM574CL, SXM574, SXM574JQ, SXM575, SXM576, SGM580, MENU16, MSGJOBQ, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR, SGM525, SGM526, SXM505, SGM527, DATE10, DAT507, SST508) |
| Programs available | 18 of 19 (SXM505 not found) |
| Total database files | 15 (4 available, 11 not found) |
| Total display files | 2 |
| Total printer files | 2 |

---

*End of SXM574 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\**
*Document standard: Business View v2 | December 2026*
