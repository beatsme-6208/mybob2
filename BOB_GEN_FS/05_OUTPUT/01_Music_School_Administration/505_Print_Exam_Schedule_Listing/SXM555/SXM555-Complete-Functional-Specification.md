# SXM555 -- Print_Exam_Schedule_Listing
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** Music School Administration -- Examination | **Menu S No:** 505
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

The Print_Exam_Schedule_Listing module (SXM555CL/SXM555, batch report SXM556 with printer
file SXM556RP, and the legacy wrapper SXM556CL, menu S No 505) displays and prints the
schedule of one examination schedule batch at a time. On the selection screen the user
enters, searches (SXM558), or rolls (rollup/rolldown keys) to an Examination Batch
number; when a valid batch is loaded, the screen shows the schedule header -- centre,
exam date, studio, examination code and name, schedule and break times, batch status
with description, three examiner slots with resolved names, and creation/update audit
information. Cmd03 opens the shared detailed schedule program (SXM542) in display-only
mode. Cmd07 ("Confirm Print") submits SXM556 as a background job (job name SXM556) to a
system-option-driven print job queue; the job prints a 132-column listing: a page
header with the batch's examination, school, studio, examiners, and highlighted status,
then one line per candidate slot (sequence, candidate name, grade, start/end time,
instrument model, remarks line), skipping voided lines and inserting tea/lunch break
lines where a break ends exactly when a slot starts, ending with "**** END OF REPORT
****". SXM555, SXM556, and SXM556CL never write to any master database file.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SXM555CL | CLP | 57 | BIBASSRC/SCSRC | CL controller -- auth, screen call, batch submission |
| SXM555 | RPG OPM | 467 | BIBASSRC/SCSRC | Selection/detail screen, validation, rollup/rolldown |
| SXM555FM | DDS DSPF | 135 | BIBASSRC/SCSRC | Display file (SCRN1 single selection/detail screen) |
| SXM556 | RPG OPM | 340 | BIBASSRC/SCSRC | Report program (batch) |
| SXM556CL | CLP | 18 | BIBASSRC/SCSRC | Legacy CL wrapper ("TO BE DELETED AWAY") with printer override |
| SXM556RP | DDS PRTF | 190 | BIBASSRC/SCSRC | Report printer file (132-column page, HEADER/DETAIL/BREAK/FOOTER) |
| TBLSTR | DDS PF | -- | BIBASSRC/MMSRC | School/Store Master (reference; staged) |
| TBLFLD | DDS PF | -- | BIBASSRC/MMSRC | Code Table (status description) |
| SCHUAL | DDS PF | 9 | BIBASSRC (staged) | User Access Level Control (reference; chain commented out) |
| STCMST | DDS PF | -- | BIBASSRC (staged in SST930 folder) | Teacher Master (examiner name reference) |

### 1.2 Scope

This document covers all six staged members of the module: SXM555CL, SXM555, SXM555FM,
SXM556, SXM556CL, SXM556RP. Not staged (marked "Not found" in Appendix A): SXM542 (exam
schedule detail display), SPM739 (printer option program), and the file definitions
SXMSDH, SXMSDD, SXMENR, SXMEAP, SGMEXM, SGMGRD, SSTMST, SXMCAN, SXMTCH, SCHUSR. The
search program SXM558 is staged in its own module folder. Callee programs SGM580,
MENU16, MSGJOBQ, DATE10, DAT507, SST508, and SGM527 (call commented out) are catalogued
in Appendix A.

---

## 2. Program Overview

### 2.1 SXM555CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SXM555CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 57 |
| Purpose | Authenticate, call the selection program, then submit the report job and show job status |
| Entry Parameters | None (user profile via RTVUSRPRF) |
| External Calls | SGM580 (auth), SXM555 (screen), MENU16 (option lookup), SBMJOB (SXM556), MSGJOBQ (job status) |
| Auth Check | SGM580 called with MINLVL=1 and PRGNM='SXM555'; if CANCOD not 'OK', program exits |
| Batch Submission | SBMJOB CMD(CALL PGM(SXM556) PARM(&ES#C)) JOB(SXM556) JOBQ(&JOBQ), where &JOBQ comes from MENU16 option 8228 |

### 2.2 SXM555 -- Selection/Detail Screen (OPM RPG)

| Attribute | Value |
|---|---|
| Program Name | SXM555 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 467 |
| Purpose | Collect the Examination Batch number (entry, search, or roll), load and display the full schedule header, open the display-only detail view, validate, and return a continue/exit code to the controller |
| Entry Parameters | INNUMB (5,0), ES# (8,0), KEY1 (2A) -- all passed by reference |
| Subroutines | GETREC (load the schedule record and resolve all screen fields) |
| Files Accessed | MENUCTL (read), STCMST (read), SXMTCH (read), SGMEXM (read), SXMSDH (read), SCHUSR (read), TBLSTR (read), SXMENR (read), TBLFLD (read), SCHUAL (read; chain commented out), SXM555FM (workstation) |
| External Calls | DATE10, DAT507, SXM558, SXM542, SST508; SGM527 (commented out) |

### 2.3 SXM555FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SXM555FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 135 |
| Record Formats | SCRN1 (selection/detail, 24x80) |
| Screen Title | "Print Examination Schedule Listing" (row 2, Reverse Image) |
| Command Keys | CF01 (Return), CF02 (Srch Schedule Batch), CF03 (View Detail), CF07 (Confirm Print) |
| Other Attributes | KEEP, CHGINPDFT, PRINT, MSGLOC(24), ROLLUP(88), ROLLDOWN(89) |
| Indicator-Conditional Display | Ind 21: batch row RI+PC |

### 2.4 SXM556 -- Report Program (OPM RPG, batch)

| Attribute | Value |
|---|---|
| Program Name | SXM556 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 340 |
| Purpose | Print the examination schedule listing for one batch: header, candidate lines (voided lines skipped), break lines, footer |
| Entry Parameters | ES#C (8A) -- batch number as character |
| Subroutines | INIT, OVRFLW, PRTDTA |
| Files Accessed | MENUCTL (read), SGMGRD (read), SSTMST (read), STCMST (read), SXMTCH (read), SXMCAN (read), TBLSTR (read), SXMSDH (read), SXMSDD (read), SXMEAP (read), SGMEXM (read), SXMENR (read), TBLFLD (read), SXM556RP (printer) |
| External Calls | DATE10, DAT507, SST508 |

### 2.5 SXM556CL -- Legacy CL Wrapper

| Attribute | Value |
|---|---|
| Program Name | SXM556CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 18 |
| Purpose | Alternate, non-menu entry: resolve a per-program printer via SPM739, override the SXM556RP device/output queue, and call SXM556 |
| Entry Parameters | &BATCHC (8A) -- batch number as character |
| External Calls | SPM739 (printer option), SXM556 (report) |
| Notes | First line reads "/* TO BE DELETED AWAY */"; passes program name 'SPM589' to SPM739; &PRT01 declared but unused; no staged program calls SXM556CL |

### 2.6 SXM556RP -- Report Printer File

| Attribute | Value |
|---|---|
| File Name | SXM556RP |
| File Type | DDS Printer File (PRTF) |
| Library | BIDEVPGM (print destination) |
| Lines | 190 |
| Record Formats | HEADER, DETAIL, BREAK, FOOTER |
| Page Size | 132 columns (DEVTYPE *SCS), TEXT "Exam Scehdule - Report" (source typo of "Schedule") |

---

## 3. Functional Specification

### 3.1 SXM555CL -- User Authentication, Screen Call, and Batch Submission

| Field | Description |
|---|---|
| Function Name | SXM555CL -- Controller |
| Description | Authenticates the user, runs the selection screen, and on confirmation submits the SXM556 report job |
| Trigger | Called from menu option |
| Inputs | None -- user profile retrieved via RTVUSRPRF |
| Processing | 1. RTVUSRPRF to get &ASUSR. 2. CALL SGM580 PARM('SCH', &ASUSR, MINLVL=1, &INNBR, &USRLVL, 'SXM555', &CANCOD, &STRNUM, &SPELVL). 3. IF &CANCOD *NE 'OK' GOTO END. 4. CALL SXM555 PARM(&INNBR &ES# &KEY1) -- by reference; SXM555 fills &ES# and &KEY1 ('KA' on Cmd01, 'KG' on Cmd07 confirmation). 5. IF &KEY1 *EQ 'KA' GOTO END. 6. CHGVAR &CTLQS = 8228; CALL MENU16 PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL) -- print job queue name from system option 8228 into &JOBQ. 7. Convert &ES# to character (&ES#C). 8. SBMJOB CMD(CALL PGM(SXM556) PARM(&ES#C)) JOB(SXM556) JOBQ(&JOBQ). 9. CALL MSGJOBQ PARM('SXM556'). |
| Outputs | Background job SXM556 submitted; job status displayed |
| Programs Called | SGM580, SXM555, MENU16, MSGJOBQ (plus SBMJOB command) |
| Error Conditions | If CANCOD not 'OK', program exits silently; if the user pressed Cmd01, the program ends without submitting |

### 3.2 SXM555 -- Mainline Processing (Initial Setup)

| Field | Description |
|---|---|
| Function Name | Mainline |
| Description | Chains the System Control file, retrieves date and time, converts the date for display, enters the SCRN1 loop |
| Trigger | Called by SXM555CL with three by-reference parameters |
| Inputs | INNUMB (user number), ES# (0 initially), KEY1 (blank) |
| Processing | 1. MOVEL *BLANKS ADDFLG (field never used afterwards -- see Technical Observations). 2. CHAIN MENUCTL key 1 (99 on error). 3. CALL DATE10 -> SCDATE (century-inclusive date). 4. TIME -> TTIME. 5. CALL DAT507 SCDATE DMY->YMD -> OTDATE; Z-ADD OTDATE CURYMD. 6. EXFMT SCRN1; enter key routing loop at START. |
| Files Used | MENUCTL (chain) |
| Programs Called | DATE10, DAT507 |

### 3.3 SXM555 -- SCRN1 Command Key Routing

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Routing |
| Description | Routes Cmd01 (exit), Cmd02 (batch search), Cmd03 (view detail), rollup/rolldown (batch navigation), and Cmd07 (confirm print); clears the batch-row highlight (indicators 21-28) and the error row on each pass |
| Trigger | Each EXFMT SCRN1 return |
| Inputs | Indicators *IN(KA)=CF01, *IN(KB)=CF02, *IN(KC)=CF03, *IN(KG)=CF07, *IN88=ROLLUP, *IN89=ROLLDOWN |
| Processing | On each return: MOVEA '0000000' *IN,21 (clears indicators 21-28); MOVEL *BLANKS ERROR. Cmd01: MOVEL 'KA' KEY1, GOTO END (controller exits without submitting). Cmd02: Z-ADD *ZERO ES#; CALL SXM558 PARM ES# (batch search); then falls through to the common validation (section 3.4). Cmd03: SETOF 96; (commented: KEYSTR CHAIN SCHUAL; commented: CALL SGM527); active: OUTCDA *NE 'Y' -> ERR,3, SETON 21, GOTO START; then ES# zero -> ERR,1, SETON 21, GOTO START; else CHAIN SXMSDH on ES# (ind 91): found -> MOVEL '2' OPT (display only), CALL SXM542 PARM ES#, RTIME, FRDTE, TODTE, BASE#, OPT, ETYPE, GOTO START; not found -> ERR,2, SETON 21, GOTO START. Rollup (ind 88): SETOF 55; READ SXMSDH 55; if 55 -> Z-ADD 0 ES# (no batch at or above zero); else SETLL SXMSDH ES#, READ SXMSDH 55, ES# = SXSBCH; then GOTO START to the common validation. Rolldown (ind 89): SETOF 55; READP SXMSDH 55; if 55 -> MOVEL *HIVAL ES#; else SETGT SXMSDH ES#, READP SXMSDH 55, ES# = SXSBCH; then GOTO START to the common validation. Cmd07: common validation (section 3.4); on success MOVEL 'KG' KEY1, END: SETON LR. |
| Programs Called | SXM558 (CF02), SXM542 (CF03); SGM527 (commented out) |

### 3.4 SXM555 -- Common Validation and Schedule Load (Cmd07 / Cmd02 / Roll Paths)

| Field | Description |
|---|---|
| Function Name | Common Validation |
| Description | Validates the batch number, loads the schedule record into the screen, and runs the per-school authority test before the print can be confirmed |
| Trigger | After Cmd02 search, after rollup/rolldown, and on Cmd07 |
| Processing | 1. ES# zero -> ERR,1 "Examination Schedule Batch# cannot be blank !", SETON 21, GOTO START. 2. EXSR GETREC (section 3.5): chains SXMSDH on ES#; not found -> all schedule fields cleared, ERR,2, SETON 21, GOTO START. 3. Build key list (INNUMB, STRNO) -- STRNO now holds the schedule record's school (SXSSTR). 4. SETOF 96; (commented: KEYSTR CHAIN SCHUAL; commented: CALL SGM527 PARM INNUMB, OUTNMA(50), STRNO, OUTNMB(30), OUTCDA(1)); active: OUTCDA *NE 'Y' -> ERR,3 "You are not authorised to access this school.", SETON 21, GOTO START. 5. If Cmd07 not active (NKG) -> GOTO START (re-display with the loaded schedule). 6. MOVEL 'KG' KEY1 (only reached when Cmd07 is active and all checks passed). 7. END: SETON LR. |
| Files Used | SXMSDH (chain via GETREC), SCHUAL (chain commented out) |
| Programs Called | SGM527 (commented out) |
| Error Codes | ERR,1 - ERR,3 |

### 3.5 SXM555 -- GETREC Subroutine (Schedule Load and Field Resolution)

| Field | Description |
|---|---|
| Function Name | GETREC (BEGSR) |
| Description | Loads the schedule record for ES# and resolves every screen field from the reference files |
| Trigger | EXSR GETREC from the common validation |
| Processing | 1. SETOF 91; ES# CHAIN SXMSDH 91. 2. Found: STRNO = SXSSTR; CHAIN TBLSTR on STRNO (ind 92): found -> CTRNAM = STSHRT; not found -> CTRNAM blank. 3. DAT507 SXSDTE YMD->DMY -> OTDATE -> SCHDTE (exam date for display). 4. STDNO = SXSSTD; EXMNUM = SXEXMN. 5. CHAIN SGMEXM on EXMNUM (ind 84): found -> EXAM = SXMSNM, EXMDSC = SXMNAM; not found -> both blank. 6. Copy times: SSTIME = SXSSTI, SETIME = SXSETI, TB1STM = SXEB1S, TB1ETM = SXEB1E, LBSTM = SXELCS, LBETM = SXELCE, TB2STM = SXEB2S, TB2ETM = SXEB2E; SCHSTS = SXSSTS. 7. EN1 = SXEEM1; build key list TYPCDE (FLD1, FLD2); FLD1 = 'SXSSTS', FLD2 = SCHSTS; CHAIN TBLFLD (ind 99): found -> STSDSC = TBLDSC; not found -> STSDSC blank. 8. Examiner 1: CHAIN SXMENR on EN1 (ind 93): found -> EXMN1 = SXRTNU, EXMNT1 = SXETTY; not found -> EXMN1 = 0, EXMNT1 blank. If EXMNT1 = '0' -> CHAIN SXMTCH on EXMN1 (ind 98): found -> CALL SST508 PARM SXFNAM, SXLNAM, SXONAM, SNAME(40); EXNER1 = SNAME; not found -> EXNER1 blank; else -> CHAIN STCMST on EXMN1 (ind 97): found -> CALL SST508 PARM STFNAM, STLNAM, STONAM, SNAME(40); EXNER1 = SNAME; not found -> EXNER1 blank. 9. Examiner 2: same pattern on EN2 -> EXMN2/EXMNT2; but in the type '0' branch the resolved name is written to EXNER1 and the not-found blank is written to EXNER1 instead of EXNER2 (copy-paste defect -- see Business Rule BR-007 and Technical Observations). 10. Examiner 3: same pattern on EN3 -> EXMN3/EXMNT3/EXNER3 (correct fields). 11. Audit: CREID = SXHCID, CRETIM = SXHCTI; DAT507 SXHCDT YMD->DMY -> CREDTE; UPDID = SXHUID, UPDTIM = SXHUTI; DAT507 SXHUDT YMD->DMY -> UPDDTE; CHAIN SCHUSR on SXHCID (ind 88): found -> CRENAM = SCHNAM; not found -> CRENAM blank; CHAIN SCHUSR on SXHUID (ind 89): found -> UPDNAM = SCHNAM; not found -> UPDNAM blank. 12. Not found (ind 91): clear every schedule field (STRNO, SNAME, SCHDTE, STDNO, EXMNUM, CTRNAM, EXAM, EXMDSC, all times, SCHSTS, STSDSC, EN1-3, EXMN1-3, EXMNT1-3, EXNER1-3, audit fields, CRENAM, UPDNAM); ERR,2, SETON 21, GOTO START. |
| Files Used | SXMSDH (chain), TBLSTR (chain), SGMEXM (chain), TBLFLD (chain), SXMENR (chain), SXMTCH (chain), STCMST (chain), SCHUSR (chain) |
| Programs Called | DAT507, SST508 |
| Notes | Indicators 88 and 89 are used here as CHAIN SCHUSR not-found indicators while also serving as the ROLLUP/ROLLDOWN key indicators on the display file (dual use -- see Technical Observations) |

### 3.6 SXM556 -- Report Program (Examination Schedule Listing)

| Field | Description |
|---|---|
| Function Name | SXM556 |
| Description | Prints the examination schedule listing for the batch: one page header, candidate lines in file order (voided lines skipped), break lines, and the footer |
| Trigger | Called by SXM555CL (SBMJOB background job) or by SXM556CL |
| Inputs | ES#C (8A) -- converted to ES# (8,0) |
| Processing | 1. INIT: OPEN/CHAIN/CLOSE MENUCTL (key 1); CALL DATE10 -> SCDATE; LINENO = 0. 2. PRTDTA: SETOF 90; ES# CHAIN SXMSDH 90. If not found: the entire print is skipped (no header) and only the footer is written (mainline tail). If found: a) CHAIN TBLSTR on SXSSTR (ind 93): not found -> STSHRT blank. b) DAT507 SXSDTE YMD->DMY -> SCHDTE. c) CHAIN SGMEXM on SXEXMN (ind 95): found -> EXAM = SXMSNM, EXMDSC = SXMNAM; not found -> EXAM/EXMDSC left as-is (blank on first pass). d) Examiner 1: CHAIN SXMENR on SXEEM1 (ind 87): found -> if SXETTY = '1' -> CHAIN STCMST on SXRTNU (ind 89): found -> CALL SST508 PARM STFNAM(12), STLNAM(16), STONAM(16), TNAME(40); EXNER1 = TNAME; not found -> EXNER1 blank; else -> CHAIN SXMTCH on SXRTNU (ind 93): found -> CALL SST508 PARM SXFNAM(12), SXLNAM(16), SXONAM(16), TNAME; EXNER1 = TNAME; not found -> EXNER1 blank; not found in SXMENR -> no name resolution. Examiner 2 and Examiner 3: identical pattern into EXNER2 and EXNER3. e) Status: FLD1 = 'SXSSTS', FLD2 = SXSSTS; CHAIN TBLFLD (ind 99): found -> STEXT = TBLDSC prefixed with two asterisks ("**" + description, built via two CAT operations); not found -> STEXT blank. f) WRITEHEADER. g) SETLL SXMSDD on ES#; AGAIN tag: READE SXMSDD (ind 55); while a record is read: skip the record if SXDSTS = 'V' (voided; GOTO AGAIN). h) Candidate name: CHAIN SXMEAP on SXDAP# (ind 86): not found -> CNAME blank; found -> if SXTYPE = '1' -> CHAIN SSTMST on SXNUMB (ind 91): found -> CALL SST508 PARM SSFNAM, SSLNAM, SSONAM, SNAME; CNAME = SNAME; not found -> CNAME blank; else -> CHAIN SXMCAN on SXNUMB (ind 92): found -> CALL SST508 PARM SXCFNA, SXCLNA, SXCONA, SNAME(40); CNAME = SNAME; not found -> CNAME blank. i) Grade: CHAIN SGMGRD on SXDGRD (ind 94): found -> EXMGRD = SXMGNM; not found -> EXMGRD blank. j) Break lines: if SXEB1S *NE 0 AND SXEB1E = SXDSTI -> STIME = SXEB1S, ETIME = SXEB1E, TEXT1 = "----  Tea Break  ----", OVRFLW, WRITEBREAK, LINENO + 2; same pattern for SXELCS/SXELCE with "---- Lunch Break ----" and for SXEB2S/SXEB2E with the tea break label. k) OVRFLW; WRITEDETAIL (SXDSEQ, CNAME, EXMGRD, SXDSTI, SXDETI, SXDMDL); LINENO + 1; GOTO AGAIN. 3. Mainline tail: OVRFLW; WRITEFOOTER ("**** END OF REPORT ****"); END: SETON LR. |
| Files Used | MENUCTL, SGMEXM, TBLSTR, SXMENR, STCMST, SXMTCH, TBLFLD, SXMSDH (chain), SXMSDD (SETLL/READE), SXMEAP (chain), SSTMST (chain), SXMCAN (chain), SGMGRD (chain), SXM556RP (WRITE) |
| Programs Called | DATE10, DAT507, SST508 |
| Notes | The detail scan runs from the batch position to the end of the file; there is no per-record batch re-check (see Technical Observations) |

### 3.7 SXM556CL -- Legacy CL Wrapper (Alternate Manual Entry)

| Field | Description |
|---|---|
| Function Name | SXM556CL |
| Description | Alternate, non-menu entry point for printing one batch: resolve a per-program printer and override the report output before calling SXM556 |
| Trigger | Called manually with a batch number (no staged caller; header says "TO BE DELETED AWAY") |
| Inputs | &BATCHC (8A) |
| Processing | 1. PGM PARM(&BATCHC). 2. DCL &PRGNAM VALUE('SPM589'). 3. CALL SPM739 PARM(&PRT01 &PRT02 &PRGNAM) -- &PRT01 declared but unused. 4. IF &PRT02 *NE ' ' -> OVRPRTF FILE(SXM556RP) DEV(&PRT02) OUTQ(&PRT02). 5. CALL SXM556 PARM(&BATCHC). 6. ENDPGM. |
| Programs Called | SPM739, SXM556 |
| Error Conditions | If SPM739 returns a blank printer, SXM556 runs against the default SXM556RP routing |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication (SXM555CL) | Verify user identity; gate entry | IBM i user profile | Authenticated user number; go/no-go | SGM580 |
| Screen Controller (SXM555) | Drive SCRN1; route command keys; hold the loaded schedule | User keystrokes | Screen display, searches, navigation | MENUCTL, DATE10, DAT507 |
| Batch Search (Cmd02) | Open the shared batch enquiry | CF02 | ES# filled | SXM558 |
| Schedule Loader (GETREC) | Load SXMSDH and resolve all screen fields | ES# | All SCRN1 output fields | SXMSDH, TBLSTR, SGMEXM, TBLFLD, SXMENR, SXMTCH, STCMST, SCHUSR, SST508 |
| Batch Navigator (rollup/rolldown) | Move to previous/next batch in file order | CF key + ES# | New ES# | SXMSDH |
| Detail Viewer (Cmd03) | Open the shared detail program display-only | CF03 + ES# | Detail session | SXM542 |
| Selection Validator | Validate batch, authority; return continue/exit code | ES#, INNUMB, STRNO | Pass (KEY1='KG') or ERR,1-3 | SCHUAL (by design), SGM527 (commented out) |
| Batch Submitter (SXM555CL) | Resolve print queue; submit SXM556; show status | ES#, KEY1 | Background job SXM556 | MENU16, SBMJOB, MSGJOBQ |
| Report Engine (SXM556) | Print the schedule listing for the batch | ES#C | Printed report via SXM556RP | SXM556RP, SXMSDH, SXMSDD, SXMENR, STCMST, SXMTCH, TBLSTR, SGMEXM, TBLFLD, SXMEAP, SSTMST, SXMCAN, SGMGRD, DATE10, DAT507, SST508 |
| Legacy Printer Wrapper (SXM556CL) | Per-program printer override for manual runs | ES#C | Overridden print device/queue | SPM739 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **SXM555CL** retrieves the user profile, calls SGM580 (minimum level 1). On failure
   it exits silently.
2. It calls **SXM555** with three by-reference parameters.
3. **SXM555** chains MENUCTL, gets date/time, converts the date for display, and
   displays SCRN1.
4. **Key routing:** Cmd01 sets KEY1='KA' and returns (nothing submitted). Cmd02 clears
   the batch field, opens the SXM558 batch search, then runs the common validation.
   Cmd03 runs the authority test, validates the batch, and on success opens SXM542 in
   display-only mode. Rollup/rolldown move the batch number in file order and run the
   common validation.
5. **Common validation:** batch not zero (ERR,1) -> GETREC loads the schedule record
   and resolves all screen fields (ERR,2 and cleared fields if the batch is missing)
   -> authority test on the record's school (ERR,3). If Cmd07 is the active key and all
   checks passed, KEY1='KG' is set and the program returns.
6. **SXM555CL** resolves the print job queue (MENU16 option 8228), submits SXM556 as
   background job SXM556 with the batch number, and calls MSGJOBQ for the job status.
7. **SXM556** initialises (MENUCTL, DATE10), chains the batch header, resolves school,
   exam, examiners, and status, writes the header, then reads the detail lines from the
   batch position to end of file: voided lines skipped, candidate names and grade names
   resolved, break lines inserted where a break ends at a slot's start time. A page
   header reprints after 25 printed lines; the footer ends the report. If the batch
   header is missing, only the footer is printed.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Print_Exam_Schedule_Listing] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> Z[Program ends silently, return to menu]
    B -- authorised --> D[SCRN1 selection screen opens with date and time]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> G[Exit without printing]
    E -- Cmd02 Srch Schedule Batch --> H[Clear batch field, open SXM558 batch search, return batch number] --> V
    E -- Cmd03 View Detail --> P1{Authority check passes}
    P1 -- no --> M1[Error: not authorised to access this school] --> E
    P1 -- yes --> P2{Batch number not zero}
    P2 -- no --> M2[Error: batch number cannot be blank] --> E
    P2 -- yes --> P3{Batch exists in schedule master}
    P3 -- no --> M3[Error: batch number not exist] --> E
    P3 -- yes --> V1[Open SXM542 detail screen in display-only mode] --> E
    E -- Rollup or Rolldown key --> R[Move batch number forward or backward in schedule file, load it] --> V
    E -- Cmd07 Confirm Print --> V
    V --> V2{Batch number not zero}
    V2 -- no --> M2
    V2 -- yes --> V3{Load schedule record and resolve all screen fields}
    V3 -- not found --> M3
    V3 -- loaded --> V4{Authority check passes for the schedule school}
    V4 -- no --> M1
    V4 -- yes, Cmd02 or rollup --> E
    V4 -- yes, Cmd07 active --> W[Return confirmed to controller]
    W --> X[Get print job queue name via MENU16 option 8228]
    X --> Y[SBMJOB: run SXM556 as background job SXM556]
    Y --> Y1[Print header, non-voided candidate lines, and break lines]
    Y1 --> Y2[Footer: END OF REPORT]
    Y --> Y3[Show job status via MSGJOBQ] --> G
```

---

## 6. Decision Logic

### 6.1 SCRN1 Key Routing (SXM555)

| Key | Condition | Action |
|---|---|---|
| CF01 (KA) | always | KEY1='KA'; return to controller (nothing submitted) |
| CF02 (KB) | always | Clear ES#; CALL SXM558; then common validation (section 6.2) |
| CF03 (KC) | always | Authority test (ERR,3); then ES# zero (ERR,1); then CHAIN SXMSDH: found -> SXM542 display-only; not found -> ERR,2 |
| ROLLUP (88) | always | First batch at or above current ES#, or zero if none; then common validation |
| ROLLDOWN (89) | always | Last batch below current ES#, or *HIVAL if at top; then common validation |
| CF07 (KG) | always | Common validation (section 6.2); on success KEY1='KG' |

### 6.2 Common Validation Chain (SXM555)

| Step | Condition | Action |
|---|---|---|
| 1 | ES# zero | ERR,1 "Examination Schedule Batch# cannot be blank !", ind 21, re-display |
| 2 | CHAIN SXMSDH not found (GETREC) | All schedule fields cleared; ERR,2 "Examination Schedule Batch# not exist, please check!", ind 21, re-display |
| 3 | CHAIN SXMSDH found | Schedule fields loaded; continue |
| 4 | OUTCDA *NE 'Y' (flag never assigned in staged source) | ERR,3 "You are not authorised to access this school.", ind 21, re-display |
| 5 | Cmd07 not active (NKG) | GOTO START (re-display with the loaded schedule) |
| 6 | Cmd07 active, all checks passed | MOVEL 'KG' KEY1; END: SETON LR (return to controller for submission) |

### 6.3 Report Line Processing (SXM556, PRTDTA detail loop)

| Condition | Action |
|---|---|
| CHAIN SXMSDH on ES# not found | Skip the entire report; only the footer is printed |
| SXDSTS = 'V' (voided line) | Skip line (no print, no pagination) |
| CHAIN SXMEAP on SXDAP# not found | Candidate name left blank |
| SXMEAP found, SXTYPE = '1' | Candidate name from SSTMST (blank if not found) |
| SXMEAP found, SXTYPE other | Candidate name from SXMCAN (blank if not found) |
| CHAIN SGMGRD on SXDGRD not found | Grade name left blank |
| SXEB1S *NE 0 AND SXEB1E = SXDSTI | Print tea break 1 line before the detail line (LINENO + 2) |
| SXELCS *NE 0 AND SXELCE = SXDSTI | Print lunch break line before the detail line (LINENO + 2) |
| SXEB2S *NE 0 AND SXEB2E = SXDSTI | Print tea break 2 line before the detail line (LINENO + 2) |
| All lines processed | DETAIL line written (LINENO + 1); next detail record |
| LINENO > 25 (before any line) | New page header; LINENO reset to 0 |

> The detail scan is positioned by the batch number (SETLL SXMSDD) and runs to the end
> of the file; there is no per-record batch re-check, so the exact selectivity depends
> on the SXMSDD key layout and contents, which are not staged (see Known Gaps).

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Screen setup (MENUCTL, date, time) | SXM555 start | SCRN1 selection (initial) |
| SCRN1 selection (initial) | First EXFMT | Waiting for user input |
| SCRN1 selection | Cmd01 | Return to controller (KEY1='KA') -- program ends, nothing submitted |
| SCRN1 selection | Cmd02 | Batch search, then SCRN1 with loaded schedule or error |
| SCRN1 selection | Cmd03 | Authority + batch checks, then SXM542 display-only, then SCRN1 |
| SCRN1 selection | Rollup/rolldown | Batch moved in file order, loaded, SCRN1 |
| SCRN1 selection | Cmd07 with validation error | SCRN1 with error |
| SCRN1 selection | Cmd07 all checks passed | Return to controller (KEY1='KG') |
| Controller | Return from SXM555 (not KA) | MENU16 lookup, SBMJOB SXM556, MSGJOBQ, end |
| Report SXM556 | Running | INIT, PRTDTA (header, detail, break lines), OVRFLW, footer, end |

---

## 8. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SXM555CL) retrieves the IBM i user profile and calls the
shared school user access check (SGM580) with school type 'SCH', minimum access level 1,
and program name 'SXM555'. If the check fails, the program ends silently with no
message.

Source: SXM555CL.CLP lines 28-31 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM 'SXM555' &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END; &MINLVL VALUE(1)).

---

### BR-002: Examination Batch Number Is Required

**Rule:** The Examination Batch number field must not be zero before the schedule can be
loaded, viewed, or printed. A zero (or a search that returned zero) is rejected with the
message "Examination Schedule Batch# cannot be blank !".

**Business Impact:**
- After a Cmd02 search that returned zero, the screen shows the "cannot be blank"
  message immediately (the search itself clears the field first, so an aborted search
  leaves the field zero).
- On Cmd03 (View Detail) and Cmd07 (Confirm Print), a zero batch number is rejected with
  the same message and the field row is highlighted.

Source: SXM555.RPG lines 81-83 (KB: Z-ADD *ZERO ES#, CALL SXM558), lines 107-110 (KC block: ES# IFEQ 0 -> ERR,1, SETON 21), lines 162-166 (before Cmd07: ES# IFEQ 0 -> ERR,1, SETON 21); O table line 465 (ERR,1 text).

---

### BR-003: The Batch Must Exist in the Examination Schedule Master

**Rule:** The Examination Batch number must exist in the examination schedule master
(SXMSDH). If it does not, the message "Examination Schedule Batch# not exist, please
check!" is shown, the batch row is highlighted, and all schedule detail fields on the
screen are cleared.

**Business Impact:**
- Applies to Cmd03 (View Detail), Cmd07 (Confirm Print), and Cmd02 (search result)
  flows, because after a search the program runs the same load routine.
- If the report job is ever run with a batch number that no longer exists (for example,
  the batch was voided after submission was accepted), the report program (SXM556)
  prints only the footer line "**** END OF REPORT ****" with no header or detail lines.
  The screen normally prevents this; the batch program has no error message of its own.

Source: SXM555.RPG lines 113-133 (KC: SETOF 91; ES# CHAIN SXMSDH; not found -> ERR,2, SETON 21), lines 168, 198-201 and 408-458 (GETREC: CHAIN SXMSDH; not found -> all fields cleared, ERR,2, SETON 21); SXM556.RPG lines 102-332 (CHAIN SXMSDH 90; if not found the entire print routine is skipped, only the footer is written at line 62); O table line 466 (ERR,2 text).

---

### BR-004: Batch Search Opens the Shared Schedule Batch Enquiry

**Rule:** Cmd02 ("Srch Schedule Batch") first clears the Examination Batch field, then
opens the shared examination schedule batch enquiry (SXM558) which returns a batch
number. The returned number is then validated: a zero is rejected with the "cannot be
blank" message; a nonzero number must exist in the schedule master (BR-003) and must
pass the authority check (BR-008) before the screen is re-displayed.

**Business Impact:**
- The search always starts from a cleared field; the user cannot search "from" the
  current value.
- A search that finds nothing leaves the field zero and the "cannot be blank" message
  is shown.

Source: SXM555.RPG lines 80-85 (KB block: Z-ADD *ZERO ES#, CALL SXM558 PARM ES#), followed by the common validation path at lines 162-189. The SXM558 program source is staged separately in 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry\.

---

### BR-005: Forward and Backward Navigation of Batches (Rollup / Rolldown)

**Rule:** The Examination Batch field has rollup and rolldown keys. The rollup key
moves the batch number forward to the first schedule batch at or above the current
number, or clears the field (zero) if no such batch exists. The rolldown key moves
backward to the last schedule batch below the current number, or sets the field to its
maximum value if the current number is already at or below the first batch. After either
movement the schedule for the new batch number is loaded automatically.

**Business Impact:** the user can walk through every scheduled batch in sequence without
typing or searching.

Source: SXM555FM.DSPF lines 9-10 (ROLLUP(88), ROLLDOWN(89)); SXM555.RPG lines 138-147 (ind 88: SETOF 55; READ SXMSDH 55; if 55 -> Z-ADD 0 ES#; else SETLL SXMSDH ES#, READ SXMSDH 55, ES# = SXSBCH) and lines 149-158 (ind 89: READP SXMSDH 55; if 55 -> MOVEL *HIVAL ES#; else SETGT SXMSDH ES#, READP SXMSDH 55, ES# = SXSBCH), both followed by the common load path.

---

### BR-006: The Screen Displays the Full Schedule Header for the Loaded Batch

**Rule:** When a batch exists, the screen displays: the centre (school number and short
name from the School/Store Master; blank name if the school lookup fails), the exam date
(conversion to day/month/year for display), the studio number, the examination code and
examination name (from the Examination register by internal exam number; both blank if
the lookup fails), the schedule start and end times, tea break 1 start/end, lunch break
start/end, tea break 2 start/end, the batch status code with its description (from the
shared code table TBLFLD keyed on field 'SXSSTS'; blank description if the code is not
maintained), the three examiner slots (each: schedule examiner reference, resolved
examiner number and type from the Examiner Enrolment register; name blank if that
lookup fails; examiner name resolved by type -- type '0' looks up the Teaching Teacher
Master, any other type looks up the Teacher Master; the three name parts are
concatenated by the shared name utility SST508), and the created/updated audit
information (created by user number and name, created date and time; updated by user
number and name, updated date and time; names from the School User register, blank if
the lookup fails).

**Business Impact:** the user sees everything needed to confirm the schedule is correct
before printing. The business meaning of the status code values: Unable to determine
from source code (TBLFLD content is data, not source).

Source: SXM555.RPG GETREC subroutine lines 198-406 (CHAIN SXMSDH; TBLSTR chain lines 205-208; date conversion lines 210-215; SGMEXM chain lines 220-229; break/time copies lines 231-239; TBLFLD chain lines 242-255; examiner 1-3 resolution lines 257-377 using SXMENR chains and SST508; audit copies and SCHUSR chains lines 379-405); SXM555FM.DSPF field layout lines 20-135.

---

### BR-007: Copy-Paste Defect in Examiner 2 Name Resolution (Type '0')

**Rule (defect):** In the screen program, the examiner 2 name resolution for teacher
type '0' (Teaching Teacher Master) writes the resolved name -- and the blank on a
failed lookup -- into the examiner 1 name field instead of the examiner 2 field. The
effect: when examiner 2 has type '0', examiner 1's name is replaced by examiner 2's
name (or cleared), and examiner 2's own name field is left with whatever value it held
before (blank on a fresh load of a new batch, stale value when re-loading after
navigation or search). Examiner 1 and examiner 3 are unaffected.

**Business Impact:** on screen only; the printed report (SXM556) resolves all three
examiner names into the correct fields. The defect is visible to the user only when
examiner 2's type is '0'.

Source: SXM555.RPG lines 309-322 (EXMNT2 IFEQ '0' -> CHAIN SXMTCH -> CALL SST508 -> MOVEL SNAME EXNER1 at line 319, and not-found branch MOVEL *BLANK EXNER1 at line 322 -- both should target EXNER2). Compare the correct pattern at lines 268-295 (examiner 1) and lines 350-377 (examiner 3), and the report program SXM556.RPG lines 156-185 (correct EXNER2 usage).

---

### BR-008: Access Authority Check Per Loaded Schedule

**Rule:** Before the schedule is loaded (after a search) and before the print can be
confirmed (Cmd07), the program checks whether the user is authorised for the school of
the schedule. The original implementation (still visible in the source, commented out
with a 07/03/2012 stamp) chained the User School Access file (SCHUAL) on user number
plus school number and called the shared school access check (SGM527). In the staged
source the SCHUAL chain and the SGM527 call are commented out, but the test on the
resulting flag (OUTCDA) remains active; a failed test shows "You are not authorised to
access this school."

**Business Impact:**
- Fail: "You are not authorised to access this school." is shown on SCRN1 with the
  batch row highlighted.
- The authority check on the Cmd07 path uses the school number of the loaded batch
  record (the key list is built from the user number and the record's school after the
  load routine runs), not the user's own school.
- On the Cmd03 path the check runs before the batch is validated.
- As staged, the flag (OUTCDA) is never assigned anywhere in the program and is not
  declared in the staged source, so the effective runtime outcome of this check:
  Unable to determine from source code. The live member may differ.

Source: SXM555.RPG lines 92-105 (KC block: SETOF 96; commented KEYSTR CHAIN SCHUAL / DO / MOVEL *BLANK OUTCDA / CALL SGM527 / ENDDO; active: OUTCDA IFNE 'Y' -> ERR,3, SETON 21, GOTO START) and lines 168-187 (Cmd07 path: after GETREC; KFLD INNUMB + KFLD STRNO; same commented block; active test); O table line 467 (ERR,3 text); header lines 18-21 (07/03/2012 Janice Tay "Include check for sales team/staff file for user access stores").

---

### BR-009: Cmd03 Opens the Detailed Schedule in Display-Only Mode

**Rule:** Cmd03 ("View Detail") opens the shared examination schedule detail program
(SXM542) restricted to display: the internal option flag is set to '2' (display only,
no input) before the call. The call passes the batch number, and the 08/10/2008
modification added an examination type indicator parameter ('P' practical, 'W' written,
blank for no indication / same as practical). In the staged source no value is assigned
to that parameter before the call, so it is passed blank.

**Business Impact:** the user can page through every candidate line of the batch on the
shared detail screen without being able to change anything. The SXM542 program source is
not staged, so its exact screen layout: Unable to determine from source code.

Source: SXM555.RPG lines 115-127 (N91: MOVEL '2' OPT; CALL SXM542 PARM ES#, RTIME(20), FRDTE(80), TODTE(80), BASE#(30), OPT(1), ETYPE(1); GOTO START); header lines 7-16 (30 Oct 2007 "allow Select or View function"; 08 Oct 2008 "Add additional paramter ... 'P'=Practical,'W'=Written exam, ' '=blank ... same as Practical").

---

### BR-010: Cmd07 ("Confirm Print") Submits the Report as a Background Job

**Rule:** Only when Cmd07 is pressed and the batch number is present, the batch exists
and is loaded, and the authority check passes, does the screen program return the
"confirmed" marker to the controller. The CL controller then looks up the print job
queue name from the system options (option value 8228 via MENU16), submits the report
program SXM556 as a background job (job name SXM556) passing the batch number, and shows
job status via the shared job message program (MSGJOBQ). If the user pressed Cmd01
(Return) instead, the controller ends without submitting anything.

**Business Impact:**
- The user is not blocked by the print run; job status can be seen via MSGJOBQ.
- The print job queue name is a system-wide option; if option 8228 is not maintained,
  the job queue used: Unable to determine from source code (MENU16 option table not
  staged).

Source: SXM555.RPG line 189 (NKG GOTO START -- only Cmd07 active reaches the next line), line 191 (MOVEL 'KG' KEY1), line 194 (SETON LR); SXM555CL.CLP lines 37-55 (CALL SXM555 PARM(&INNBR &ES# &KEY1); IF &KEY1 *EQ 'KA' GOTO END; CHGVAR &CTLQS 8228; CALL MENU16; CHGVAR &JOBQ &CTLQAL; CHGVAR &ES#C &ES#; SBMJOB CMD(CALL PGM(SXM556) PARM(&ES#C)) JOB(SXM556) JOBQ(&JOBQ); CALL MSGJOBQ PARM('SXM556')).

---

### BR-011: Report Content -- Examination Schedule Listing (SXM556)

**Rule:** The report prints, for the selected batch:

- A page header on the first page and after 25 printed lines: program label, system
  name (from the System Control file), signed-on user ID, system date and time,
  "Examination Schedule - " followed by the batch number, the examination code and
  examination name (from the Examination register; blank if the lookup fails), the page
  number, the school number and short name (from the School/Store Master; blank short
  name if the lookup fails), the exam date, the studio number, the three examiner slots
  (reference number plus resolved name -- type '1' from the Teacher Master, any other
  type from the Teaching Teacher Master, names concatenated by SST508, blank on lookup
  failure), the batch status printed in highlight as "**" followed by the code table
  description (blank if the code is not maintained), and the column heading lines
  (S/n, Candidate Name, Exam Grade, Start Time, End Time, Instrument Model,
  Improvisation/Remarks).
- One detail line per schedule line in the batch, in file order: sequence number,
  candidate name, exam grade name, start time, end time, instrument model, and an
  underscore line for Improvisation/Remarks.
- The candidate name is resolved through the Exam Application record of the schedule
  line: if the application's type is '1' the name comes from the Student Master,
  otherwise from the Candidate Master (names concatenated by SST508, 40 characters);
  if the application lookup fails the name is left blank. The business meaning of the
  application type codes: Unable to determine from source code (only '1' versus other
  is distinguished by the source).
- The exam grade name comes from the Grade Master (blank if the grade is not
  maintained).

Source: SXM556.RPG lines 100-334 (PRTDTA: CHAIN SXMSDH 90; TBLSTR lines 105-107; date lines 109-114; SGMEXM lines 116-121; examiners lines 125-216; TBLFLD status lines 218-237 including the double-asterisk prefix at lines 234-235; WRITEHEADER line 239; SETLL SXMSDD line 241; detail loop lines 243-329: candidate lookup lines 249-280, grade lookup lines 282-288, detail write lines 325-327); SXM556RP.PRTF HEADER record lines 6-110, DETAIL record lines 126-143.

---

### BR-012: Voided Schedule Lines Are Not Printed

**Rule:** Schedule lines whose status is 'V' (voided) are skipped by the report program;
they occupy no line on the report and are not counted for pagination. This behaviour
was added on 16 March 2002 (TAYLH, "Skip print voided rec").

**Business Impact:** candidates whose individual schedule line has been voided (for
example by the Void_Exam_Schedule function) do not appear on the printed listing, while
the rest of the batch prints normally.

Source: SXM556.RPG lines 245-247 (020316 stamp: SXDSTS IFEQ 'V' -> GOTO AGAIN), header lines 23-24.

---

### BR-013: Break Lines Are Printed Before the Sitting That Starts After the Break

**Rule:** If the batch header defines a break (tea break 1, lunch break, or tea break 2
with a nonzero start time) and the break's end time equals the start time of a schedule
line, the report prints a break line ("----  Tea Break  ----" or "---- Lunch Break ----"
with the break start and end times) immediately before that schedule line. Tea break 1
and tea break 2 use the tea break label; the lunch break uses the lunch label. Each
break line consumes two lines for pagination purposes.

**Business Impact:** the printed schedule shows the rest periods exactly where they fall
in the day. Breaks defined on the header but not matched by any schedule line's start
time are not printed.

Source: SXM556.RPG lines 292-323 (SXEB1S IFNE 0 AND SXEB1E IFEQ SXDSTI -> TEXT1 = ERR,01 '----  Tea Break  ----', OVRFLW, WRITEBREAK, LINENO + 2; same pattern for SXELCS/SXELCE with ERR,02 '---- Lunch Break ----' and for SXEB2S/SXEB2E with the tea break label); O table lines 339-340; SXM556RP.PRTF BREAK record lines 148-163.

---

### BR-014: Report Page Control

**Rule:** The report uses a 132-column page (printer device type *SCS, library
BIDEVPGM). A new page header is printed whenever the line counter exceeds 25 (detail
lines count 1, break lines count 2). The report ends with the footer line "**** END OF
REPORT ****". If the batch header does not exist, only the footer is printed (see
BR-003).

**Business Impact:** the report is designed for a 132-line printer or a 132-column page
emulation; the page break threshold in the code (25) does not match its comment ("Max 15
line"), so the printed layout depends on the 25-line threshold.

Source: SXM556.RPG lines 89-96 (OVRFLW: LINENO IFGT 25 -> WRITEHEADER, LINENO 0; stale comment "Max 15 line" at line 91), lines 58-62 (mainline: PRTDTA, OVRFLW, WRITEFOOTER); SXM556RP.PRTF line 185 (PAGESIZE(*N 132)), lines 170-177 (FOOTER record).

---

### BR-015: The Module Is Read-Only Against Master Data

**Rule:** No master file is updated, inserted, or deleted by any program in this module.
SXM555 performs only read/chain access. SXM556 reads its input files and writes only to
the printer file SXM556RP. The legacy wrapper SXM556CL only overrides the printer
device/output queue (OVRPRTF) for the duration of the job it starts.

Source: SXM555.RPG file declarations (all disk files input-only), SXM556.RPG (sole output is the PRINTER file SXM556RP, line 39), SXM556CL.CLP line 13 (OVRPRTF FILE(SXM556RP) DEV(&PRT02) OUTQ(&PRT02)).

---

### BR-016: Legacy CL Wrapper for Manual Printing (SXM556CL)

**Rule:** A separate CL program (SXM556CL, first line "/* TO BE DELETED AWAY */") is an
alternate, non-menu entry point: it receives a batch number, calls the shared printer
option program (SPM739) to resolve a per-program printer (passing program name
'SPM589'), and if a printer is returned it overrides the SXM556RP output device and
output queue to it before calling SXM556. The normal, menu-driven route is SXM555CL's
SBMJOB submission; no staged program calls SXM556CL.

**Business Impact:**
- Whether SXM556CL is still reachable in production: Unable to determine from source
  code (no caller staged; the "TO BE DELETED AWAY" comment indicates it is intended for
  removal).
- The program name passed to SPM739 ('SPM589') does not match the module (SXM556),
  which is either intentional reuse of another program's printer option or a copy
  artefact: Unable to determine from source code.

Source: SXM556CL.CLP lines 1-18 (PGM PARM(&BATCHC); DCL &PRGNAM VALUE('SPM589'); CALL SPM739 PARM(&PRT01 &PRT02 &PRGNAM); IF &PRT02 *NE ' ' -> OVRPRTF FILE(SXM556RP) DEV(&PRT02) OUTQ(&PRT02); CALL SXM556 PARM(&BATCHC)).

---

## 9. User Stories

### US-001 | Secure Access to Print_Exam_Schedule_Listing

**As a** school administration user,
**I want to** be sure that only authorised staff can open the Print_Exam_Schedule_
Listing module,
**so that** examination schedule data is protected from unauthorised users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (minimum access level 1), then only
  authorised users are allowed in. Everyone else is turned away before the screen is
  shown, with no error message.
- Given an authorised user passes the access check, then the selection screen opens
  with the current date and time shown at the top right and an empty Examination Batch
  field.

**Business Rules Covered:** BR-001 (access check required)

#### User Interface

No screen is presented during the access check. If the user passes, the selection screen
opens immediately (green-screen title: "Print Examination Schedule Listing", DDS record
format: SCRN1). If the user does not pass, the system returns quietly to the calling
menu.

---

### US-002 | Find and Browse Examination Schedule Batches

**As a** school administration user,
**I want to** enter, search, or step through examination schedule batch numbers and see
each batch's schedule on screen,
**so that** I can find the exact sitting I need and confirm it is set up correctly
before I print it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a batch number and press any action key, when the batch exists, then the
  screen shows the centre (school number and short name), the exam date, the studio,
  the examination code and name, the schedule start and end times, the tea and lunch
  break times, the batch status with its description, and the three examiners (each
  with reference, resolved number, type, and name).
- Given I press Cmd02, then the batch field is cleared and a batch search opens; when I
  select a batch, its schedule is loaded and shown; if the search returns nothing, the
  field stays empty and "Examination Schedule Batch# cannot be blank !" is shown.
- Given I use the rollup key on the batch field, then the system moves to the first
  schedule batch at or above the current number and loads it; if no such batch exists,
  the field is cleared.
- Given I use the rolldown key on the batch field, then the system moves to the last
  schedule batch below the current number and loads it; if the current number is already
  at or below the first batch, the field is set to its maximum value.
- Given the schedule's school cannot be found in the school register, then the short
  name is shown blank (the rest of the schedule still loads).
- Given an examiner's type is '0', then the name is looked up in the teaching teacher
  register; any other type is looked up in the teacher register; if the lookup fails the
  name is shown blank.
- Given the batch status code is not maintained in the code table, then the status
  description is shown blank.
- Given the created/updated user of the batch cannot be found in the user register,
  then that name is shown blank.

**Business Rules Covered:** BR-002 (batch required), BR-003 (batch must exist),
BR-004 (search), BR-005 (rollup/rolldown), BR-006 (screen display), BR-007 (examiner 2
name defect for type '0')

#### User Interface

**Screen:** Print_Exam_Schedule_Listing (green-screen title: "Print Examination Schedule
Listing", DDS record format: SCRN1). Fields: Examination Batch# (row 3, numeric, with
rollup/rolldown keys and row highlight on error), Centre / Date (row 4: school number,
short name, exam date), Examination Studio (row 5), Examination Code with name (row 6),
Schedule Start / End Time (row 8), Tea Break Start/End Time 1 (row 9, yellow), Lunch
Start/End Time (row 10), Tea Break Start/End Time 2 (row 11, yellow), Schedule Batch
Status with description (row 12), three Examiner#/Type/Name rows (rows 13-15), Creation
By with name (row 16), Created Date / Time (row 17), Updated By with name (row 18),
Updated Date / Time (row 19). Action keys: Cmd01 (Return), Cmd02 (Srch Schedule Batch),
Cmd03 (View Detail), Cmd07 (Confirm Print, shown in red). The date and time appear at
the top right.

---

### US-003 | View the Detailed Schedule Before Printing

**As a** school administration user,
**I want to** open the full candidate-by-candidate detail of a schedule batch without
being able to change anything,
**so that** I can confirm every candidate, grade, and time slot before the schedule is
printed.

**Priority:** P0 -- Must Have | **Confidence:** Medium

#### Acceptance Criteria

- Given a valid batch is loaded on the screen and I press Cmd03, then the detailed
  schedule screen opens in display-only mode for that batch.
- Given I open the detail view, when the batch does not exist, then "Examination
  Schedule Batch# not exist, please check!" is shown on the selection screen instead.
- Given I open the detail view, when the batch number is empty, then "Examination
  Schedule Batch# cannot be blank !" is shown.
- Given I do not have authority for the schedule's school (per the authority check as
  staged), then "You are not authorised to access this school." is shown before the
  detail view opens.
- Given the detail view opens, then no field on it can be changed from this module
  (display-only option).
- Given the exact layout of the detail screen, then: Unable to determine from source
  code (the detail program SXM542 is not staged).
- Given the exam type indicator passed to the detail view, then it is always the blank
  value from this module (the practical-equivalent, per the 08/10/2008 modification
  note).

**Business Rules Covered:** BR-002, BR-003, BR-008 (authority), BR-009 (display-only
detail)

#### User Interface

Cmd03 on SCRN1 opens the shared examination schedule detail program (SXM542) in
display-only mode. When the user finishes, control returns to SCRN1 with the schedule
still loaded.

---

### US-004 | Print the Examination Schedule Listing as a Background Job

**As a** school administration user,
**I want to** submit the schedule listing for a batch and be able to continue working
while it prints,
**so that** I get a hard copy for the examination room without being tied to the screen.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid batch is loaded on the screen and I press Cmd07 ("Confirm Print"), then
  the system submits a background job named SXM556 to the configured print job queue and
  shows the job status via the shared job message program.
- Given I press Cmd01 instead of Cmd07, then nothing is submitted and I return to the
  menu.
- Given the report runs, then it prints a header with the program label, system name,
  user, date and time, "Examination Schedule - " plus the batch number, the examination
  code and name, the page number, the school number and short name, the exam date, the
  studio number, the three examiners with names, and the batch status highlighted.
- Given the report runs, then it prints one line per candidate slot of the batch in
  order: sequence number, candidate name, exam grade name, start time, end time,
  instrument model, and a line for improvisation/remarks.
- Given a candidate slot's application type is '1', then the candidate name comes from
  the student register; any other type uses the candidate register; if the application
  record is missing, the name is left blank.
- Given a candidate slot has been voided, then it is not printed at all (the line is
  skipped).
- Given the batch defines a tea break or lunch break and a candidate slot starts exactly
  when the break ends, then a break line ("----  Tea Break  ----" or "---- Lunch Break
  ----" with start and end times) is printed immediately before that slot's line.
- Given the report runs, then a new page header is printed after 25 printed lines and
  the report ends with "**** END OF REPORT ****".
- Given the batch no longer exists when the job runs (for example it was voided after I
  pressed Cmd07), then the report prints only the footer line with no explanation.

**Business Rules Covered:** BR-010 (background job submission), BR-011 (report content),
BR-012 (voided lines skipped), BR-013 (break lines), BR-014 (page control)

#### User Interface

No screen is shown while the job runs; the job status message comes from the shared
program MSGJOBQ after submission.

**Note for Business Owners:** the exact destination print queue is set by system option
8228 (looked up via MENU16), which is not staged. Unable to determine from source code
which queue is configured in production.

---

### US-005 | Clear Error Guidance When a Batch Cannot Be Loaded

**As a** school administration user,
**I want to** see a clear error when the batch I entered is empty, does not exist, or
is not accessible to me,
**so that** I can correct my entry instead of wondering why nothing happens.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given my Examination Batch field is empty and I press Cmd02 (after a search that
  returned nothing), Cmd03, or Cmd07, then "Examination Schedule Batch# cannot be blank
  !" is shown and the batch row is highlighted.
- Given I type a batch number that does not exist, then "Examination Schedule Batch#
  not exist, please check!" is shown, the batch row is highlighted, and all schedule
  detail fields on the screen are cleared.
- Given I am not authorised for the schedule's school (per the authority check as
  staged), then "You are not authorised to access this school." is shown and the batch
  row is highlighted.
- Given an error is shown, then the screen stays open so I can correct the entry and
  try again.
- Given the business outcome of the authority check as the source is staged, then:
  Unable to determine from source code (the tested flag is never assigned in the staged
  source).

**Business Rules Covered:** BR-002, BR-003, BR-008

#### User Interface

Errors appear in the red message row (row 20) of SCRN1, with the batch row (row 3)
highlighted. The highlight and the message are cleared each time the screen is
re-displayed.

---

## 9A. Embedded ERD (Business View)

> **Note:** Full ERD also available as SXM555-ERD.md. Embedded below in full.

### 9A.1 Entity Overview

| Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Schedule | SXMSDH | Batch number (SXSBCH) | Central -- one record per examination schedule batch; the selection key of the whole module |
| Exam Schedule Detail | SXMSDD | Batch-based ordering (inferred) | Candidate slots of a batch; printed one line each by the report |
| Examiner Enrolment | SXMENR | Slot reference (SXEEMn) | Resolves each of the three examiner slots to examiner number and type |
| Exam Application | SXMEAP | Application number (SXDAP#) | Resolves a schedule line to the candidate's type and number |
| Examination | SGMEXM | Internal exam number | Exam code and name for the screen and report header |
| Grade Master | SGMGRD | Grade number | Grade name on the report |
| School/Store | TBLSTR | School number (STRNUM) | Centre number and short name |
| Student | SSTMST | Student number | Candidate name when the application type is '1' |
| Candidate | SXMCAN | Candidate number | Candidate name for other application types |
| Teacher | STCMST | Teacher number | Examiner name for types other than '0' |
| Teaching Teacher | SXMTCH | Teacher number | Examiner name for type '0' |
| School User | SCHUSR | User number | Creator and updater names on the screen |
| User School Access | SCHUAL | User number + School number | Original (commented-out) authority path, 07/03/2012 |
| Code Table | TBLFLD | Field name + Code | Batch status description (field 'SXSSTS') |
| System Control | MENUCTL | (none; positional) | Screen and report header text |

### 9A.2 Entity Definitions

Field-level detail below is limited to fields provable from the staged program sources
(SXM555.RPG, SXM556.RPG, SXM555FM.DSPF, SXM556RP.PRTF) because the physical file
definitions for most files are not staged.

#### 9A.2.1 Exam Schedule (SXMSDH)

> **Gap:** file definition not staged. Fields below are provable from SXM555.RPG (GETREC
> subroutine) and SXM556.RPG (PRTDTA) usage.

| Field | Business meaning | Notes |
|---|---|---|
| BatchNumber (SXSBCH) | Examination schedule batch number (8 digits) | Selection key of the module; CHAIN/SETLL/SETGT/READ key in SXM555; SETLL key in SXM556 |
| SchoolNumber (SXSSTR) | Centre / school number | CHAIN TBLSTR for the short name (screen and report) |
| ExamDate (SXSDTE) | Exam date | Stored YMD, converted to DMY for display (DAT507) |
| StudioNumber (SXSSTD) | Studio number | Screen row 5, report header |
| ExamNumber (SXEXMN) | Internal exam number | CHAIN SGMEXM for code and name |
| ScheduleStart (SXSSTI) | Schedule start time | Screen row 8 |
| ScheduleEnd (SXSETI) | Schedule end time | Screen row 8 |
| TeaBreak1 (SXEB1S / SXEB1E) | Tea break 1 start and end time | Screen row 9; report break-line condition |
| Lunch (SXELCS / SXELCE) | Lunch break start and end time | Screen row 10; report break-line condition |
| TeaBreak2 (SXEB2S / SXEB2E) | Tea break 2 start and end time | Screen row 11; report break-line condition |
| Status (SXSSTS) | Batch status code | CHAIN TBLFLD on field 'SXSSTS'; printed highlighted with a double-asterisk prefix |
| ExaminerSlot1..3 (SXEEM1 / SXEEM2 / SXEEM3) | Examiner slot references | CHAIN SXMENR for number and type |
| CreatedBy (SXHCID) / CreatedTime (SXHCTI) / CreatedDate (SXHCDT) | Audit creation | Name via CHAIN SCHUSR |
| UpdatedBy (SXHUID) / UpdatedTime (SXHUTI) / UpdatedDate (SXHUDT) | Audit update | Name via CHAIN SCHUSR |

#### 9A.2.2 Exam Schedule Detail (SXMSDD)

> **Gap:** file definition not staged; the key layout is not confirmable. The report
> positions with SETLL on the batch number and reads sequentially to end of file, so the
> ordering is inferred to start with the batch number.

| Field | Business meaning | Notes |
|---|---|---|
| (batch key) | Batch number | SETLL key in SXM556 (value ES#) |
| Sequence (SXDSEQ) | S/n on the report | 3 digits |
| ApplicationNumber (SXDAP#) | Exam application reference | CHAIN SXMEAP |
| CandidateNumber (SXNUMB) | Candidate / student number | CHAIN SSTMST or SXMCAN per application type |
| CandidateType (SXTYPE) | Application type flag | '1' -> Student Master, other -> Candidate Master |
| GradeNumber (SXDGRD) | Exam grade number | CHAIN SGMGRD |
| SlotStart (SXDSTI) | Candidate slot start time | Compared with break end times for break lines |
| SlotEnd (SXDETI) | Candidate slot end time | Printed on the report |
| InstrumentModel (SXDMDL) | Instrument model (15 characters) | Printed on the report |
| Status (SXDSTS) | Schedule line status | 'V' (voided) lines are skipped by the report |

#### 9A.2.3 Examiner Enrolment (SXMENR)

> **Gap:** file definition not staged. Provable fields: slot reference (SXEEMn lookup),
> examiner number (SXRTNU), examiner type (SXETTY). Type '0' resolves through the
> Teaching Teacher Master, any other type through the Teacher Master (SXM555.RPG lines
> 268-295, SXM556.RPG lines 129-153). Business meaning of the type codes beyond
> '0'/other: Unable to determine from source code.

#### 9A.2.4 Exam Application (SXMEAP)

> **Gap:** file definition not staged. Provable fields: application number (SXDAP#
> lookup), candidate type (SXTYPE), candidate number (SXNUMB). SXM556.RPG lines 249-280.

#### 9A.2.5 Examination (SGMEXM)

> **Gap:** file definition not staged. Provable fields: exam number (lookup), exam code
> (SXMSNM), exam name (SXMNAM). Read-only; resolved on the screen (SXM555) and in the
> report header (SXM556); blanks if not found.

#### 9A.2.6 Grade Master (SGMGRD)

> **Gap:** file definition not staged. Provable fields: grade number (SXDGRD lookup),
> grade name (SXMGNM). Read-only; blank grade name if not found.

#### 9A.2.7 School/Store (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (staged; MMSRC).

| Field | Type | Business meaning |
|---|---|---|
| SchoolNumber (STRNUM) | Numeric 3,0 | Primary key |
| SchoolName (STRNAM) | Character 30 | Full name (not used by this module) |
| ShortName (STSHRT) | Character 8 | Centre short name on the screen (row 4) and the report header |

#### 9A.2.8 Student (SSTMST)

> **Gap:** file definition not staged. Provable fields: student number (SXNUMB lookup),
> three name components (SSFNAM, SSLNAM, SSONAM) concatenated by SST508 into a 40-character
> display name. Used when the application type is '1'.

#### 9A.2.9 Candidate (SXMCAN)

> **Gap:** file definition not staged. Provable fields: candidate number (SXNUMB lookup),
> three name components (SXCFNA, SXCLNA, SXCONA) concatenated by SST508 into a 40-character
> display name. Used for application types other than '1'. Address fields were widened
> from 30 to 40 characters on 14 Feb 2011 (SXM556 header).

#### 9A.2.10 Teacher (STCMST)

Source: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf` (staged in
another module folder). Provable fields used here: teacher number (SXRTNU lookup), three
name components (STFNAM, STLNAM, STONAM) concatenated by SST508. Used for examiner types
other than '0'.

#### 9A.2.11 Teaching Teacher (SXMTCH)

> **Gap:** file definition not staged. Provable fields: teacher number (SXRTNU lookup),
> three name components (SXFNAM, SXLNAM, SXONAM) concatenated by SST508. Used for
> examiner type '0'. Address fields were widened from 30 to 40 characters on 18 Feb 2011
> (SXM556 header).

#### 9A.2.12 School User (SCHUSR)

> **Gap:** file definition not staged. Provable fields: user number (SXHCID / SXHUID
> lookup), user name (SCHNAM). Names left blank on lookup failure.

#### 9A.2.13 User School Access (SCHUAL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf` (staged). Used by the original
(07/03/2012) per-school authority check; the chain and the SGM527 call are commented out
in the staged source.

| Field | Type | Business meaning |
|---|---|---|
| UserNumber (SCHNUM) | Numeric 5,0 | PK part 1 |
| SchoolNumber (STRNUM) | Numeric 3,0 | PK part 2 |
| UserAccessLevel (SCHALN) | Numeric 1,0 | Access level per school |
| DefaultFlag (SCHDFS) | Character 1 | Default flag |

#### 9A.2.14 Code Table (TBLFLD)

Source: MMSRC (staged per repository inventory). Two-part key: field name (FLD1) + code
value (FLD2), with description TBLDSC. This module looks up field name 'SXSSTS' with the
batch status code to display/print the status description.

#### 9A.2.15 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| SystemNameCentred (CTLCTR) | Character 40 | Centred system name in screen and report headers |
| ScreenTitle (CTLSCR) | Character 78 | Screen footer title |

### 9A.3 Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign keys.

| ID | From | To | Type | Status | Description |
|---|---|---|---|---|---|
| R-001 | Exam Schedule | Exam Schedule Detail | One-to-many | Confirmed | The report SETLLs the detail file on the batch number and prints the lines; the batch number is the logical parent. |
| R-002 | Exam Schedule Detail | Exam Application | Many-to-one | Confirmed | Each schedule line carries an application number; SXM556 chains SXMEAP on it (blank name on failure). |
| R-003 | Exam Application | Student | Conditional one-to-one | Confirmed | SXM556 uses the Student Master when the application type is '1'. |
| R-004 | Exam Application | Candidate | Conditional one-to-one | Confirmed | SXM556 uses the Candidate Master for application types other than '1'. |
| R-005 | Exam Schedule | Examination | Many-to-one | Confirmed | The internal exam number is resolved to code and name on the screen and in the report header. |
| R-006 | Exam Schedule | School/Store | Many-to-one | Confirmed | The centre number is resolved to a short name on the screen and in the report header; blank on lookup failure. |
| R-007 | Exam Schedule Detail | Grade Master | Many-to-one | Confirmed | The grade number is resolved to a grade name on the report; blank on lookup failure. |
| R-008 | Exam Schedule | Examiner Enrolment | One-to-many (3 slots) | Confirmed | Each schedule header carries up to three examiner slot references, each chained to SXMENR for number and type. |
| R-009 | Examiner Enrolment | Teaching Teacher | Conditional many-to-one | Confirmed | Examiner type '0' resolves the name through SXMTCH (SXM555 and SXM556 agree). |
| R-010 | Examiner Enrolment | Teacher | Conditional many-to-one | Confirmed | Any other examiner type resolves the name through STCMST. |
| R-011 | Exam Schedule | School User | Many-to-one (x2) | Confirmed | Creator and updater user numbers are resolved to names on the screen; blanks on failure. |
| R-012 | Exam Schedule | Code Table | Many-to-one | Confirmed | Status code described via TBLFLD field 'SXSSTS'; the report prints the description prefixed with two asterisks. |
| R-013 | User School Access | School/Store | Many-to-one | Confirmed | Original authority reference (SCHUAL chain commented out in staged source, 07/03/2012). |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | No file is written except the printer file SXM556RP; SXM555 and SXM556 are all input-only against the database. |
| Batch as the unit of work | The whole module -- screen, validation, detail view, and report -- is keyed on one Examination Schedule Batch number. |
| Two-level schedule | The schedule is a header (SXMSDH: one per batch) plus detail lines (SXMSDD: one per candidate slot); the report prints the header once and the detail in file order. |
| Voided lines hidden | Detail lines with status 'V' are skipped by the report (02/03/2002 change); they do not appear on the printed listing. |
| Breaks anchored to slot start | A break line is printed before the schedule line whose start time equals the break's end time; breaks not matched by any slot are not printed. |
| Name registers by type flag | Two different type flags drive name resolution: examiner type ('0' -> Teaching Teacher, other -> Teacher) and application type ('1' -> Student, other -> Candidate). |
| All lookups degrade to blanks | Every master lookup that fails leaves the dependent field blank rather than raising an error, except the batch itself (ERR,1/ERR,2). |
| No batch stop in the detail scan | SXM556 positions by batch and reads to end of file without a per-record batch re-check; selectivity depends on the (unstaged) SXMSDD key layout. |
| MENUCTL positional access | No key field; chained on key 1 for the centred system name. |
| Authority path partly commented | The 07/03/2012 per-school authority check has its SCHUAL chain and SGM527 call commented out while the active test on OUTCDA remains; OUTCDA is never assigned in the staged source. |

### 9A.5 ERD Diagram (fig4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE {
        numeric BatchNumber PK
        numeric SchoolNumber FK
        date ExamDate
        numeric StudioNumber
        numeric ExamNumber FK
        time ScheduleStart
        time ScheduleEnd
        time TeaBreak1Start
        time TeaBreak1End
        time LunchStart
        time LunchEnd
        time TeaBreak2Start
        time TeaBreak2End
        char Status
        numeric ExaminerSlot1 FK
        numeric ExaminerSlot2 FK
        numeric ExaminerSlot3 FK
        numeric CreatedBy FK
        numeric UpdatedBy FK
    }
    EXAM_SCHEDULE_DETAIL {
        numeric BatchNumber FK
        numeric Sequence
        numeric ApplicationNumber FK
        numeric CandidateNumber FK
        char CandidateType
        numeric GradeNumber FK
        time SlotStart
        time SlotEnd
        string InstrumentModel
        char Status
    }
    EXAM_ENROLLMENT {
        numeric SlotReference PK
        numeric ExaminerNumber FK
        char ExaminerType
    }
    EXAM_APPLICATION {
        numeric ApplicationNumber PK
        char CandidateType
        numeric CandidateNumber FK
    }
    EXAMINATION {
        numeric ExamNumber PK
        string ExamCode
        string ExamName
    }
    GRADE_MASTER {
        numeric GradeNumber PK
        string GradeName
    }
    SCHOOL_STORE {
        numeric SchoolNumber PK
        string SchoolName
        string ShortName
    }
    STUDENT {
        numeric StudentNumber PK
        string StudentName
    }
    CANDIDATE {
        numeric CandidateNumber PK
        string CandidateName
    }
    TEACHER {
        numeric TeacherNumber PK
        string TeacherName
    }
    TEACHING_TEACHER {
        numeric TeacherNumber PK
        string TeacherName
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        numeric SchoolNumber PK
        numeric AccessLevel
        char DefaultFlag
    }
    CODE_TABLE {
        string FieldName PK
        char CodeValue PK
        string Description
    }
    SYSTEM_CONTROL {
        string SystemName
        string ScreenTitle
    }
    EXAM_SCHEDULE ||--o{ EXAM_SCHEDULE_DETAIL : "contains candidate slots"
    EXAM_SCHEDULE }o--|| EXAMINATION : "sits examination"
    EXAM_SCHEDULE }o--|| SCHOOL_STORE : "held at school"
    EXAM_SCHEDULE }o--o| EXAM_ENROLLMENT : "examiner slots resolved"
    EXAM_SCHEDULE }o--o| CODE_TABLE : "status described by"
    EXAM_SCHEDULE }o--o| SCHOOL_USER : "created and updated by"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "applies under"
    EXAM_SCHEDULE_DETAIL }o--|| GRADE_MASTER : "sits grade"
    EXAM_APPLICATION }o--o| STUDENT : "student when type 1"
    EXAM_APPLICATION }o--o| CANDIDATE : "candidate for other types"
    EXAM_ENROLLMENT }o--o| TEACHING_TEACHER : "examiner of type 0"
    EXAM_ENROLLMENT }o--o| TEACHER : "examiner of other types"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_STORE : "grants access to"
```

---

## 10. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Batch number not zero (after Cmd02 search) | ES# = 0 | ERR,1 "Examination Schedule Batch# cannot be blank !" (ind 21) |
| V-002 | Authority check (Cmd03 path, before batch validation) | OUTCDA *NE 'Y' | ERR,3 "You are not authorised to access this school." (ind 21) |
| V-003 | Batch number not zero (Cmd03 path) | ES# = 0 | ERR,1 (ind 21) |
| V-004 | Batch exists (Cmd03 path, CHAIN SXMSDH) | not found | ERR,2 "Examination Schedule Batch# not exist, please check!" (ind 21) |
| V-005 | Batch number not zero (Cmd07 path) | ES# = 0 | ERR,1 (ind 21) |
| V-006 | Batch exists (Cmd07 path, GETREC CHAIN SXMSDH) | not found | ERR,2, all schedule fields cleared (ind 21) |
| V-007 | Authority check (Cmd07 path, school from the loaded record) | OUTCDA *NE 'Y' | ERR,3 (ind 21) |

Note: the authority check (V-002/V-007) tests a flag that is never assigned in the
staged source -- see BR-008 and section 23.

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Exam Schedule | Examination schedule batch header | batch, school, date, studio, exam number, times, breaks, status, examiner slots, audit | SXMSDH | Selection, screen display, report header |
| Exam Schedule Detail | Candidate slots of a batch | sequence, application number, candidate number/type, grade, slot times, model, status | SXMSDD | Report detail lines |
| Examiner Enrolment | Examiner slot resolution | slot reference, examiner number, examiner type | SXMENR | Examiner name lookup (screen and report) |
| Exam Application | Candidate application record | application number, candidate type, candidate number | SXMEAP | Candidate name lookup (report) |
| Examination | Exam number register | exam number, exam code, exam name | SGMEXM | Screen and report header |
| Grade Master | Grade register | grade number, grade name | SGMGRD | Report grade name |
| School/Store | School register | STRNUM, STRNAM, STSHRT | TBLSTR | Centre short name |
| Name Registers | Student / candidate / teacher / teaching teacher names | three name components each | SSTMST, SXMCAN, STCMST, SXMTCH | Name resolution via SST508 |
| School User | User register | user number, user name | SCHUSR | Audit names on screen |
| User School Access | Per-school user access | SCHNUM, STRNUM, SCHALN, SCHDFS | SCHUAL | Authority design (chain commented out) |
| Code Table | Code descriptions | field name, code, description | TBLFLD | Status description |
| System Control | Screen and report header | CTLCTR, CTLSCR | MENUCTL | Header display |

---

## 12. Database Analysis

### 12.1 ERD Diagram

See section 9A.5 (Figure 4 -- ERD), embedded in full in section 9A. Physical layouts
staged: TBLSTR (MMSRC), TBLFLD (MMSRC), SCHUAL. STCMST is staged in the SST930 module
folder. Not staged: SXMSDH, SXMSDD, SXMENR, SXMEAP, SGMEXM, SGMGRD, SSTMST, SXMCAN,
SXMTCH, SCHUSR.

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup (CL) | IBM i user profile | SGM580 auth check | Authenticated user number |
| Screen setup (RPG) | INNUMB | MENUCTL chain, DATE10, DAT507, TIME | Screen header, date, time |
| SCRN1 display | (none) | EXFMT SCRN1 | ES# from user (or search/roll) |
| Batch search (CF02) | ES# (cleared) | SXM558 | ES# filled |
| Batch navigation (rollup/rolldown) | ES# | READ/SETLL/SETGT/READP SXMSDH | New ES# |
| Common validation | ES#, INNUMB | ES# zero test; GETREC load; authority test | Pass (KEY1='KG') or ERR,1-3 |
| Schedule load (GETREC) | ES# | CHAIN SXMSDH + TBLSTR/SGMEXM/TBLFLD/SXMENR/SXMTCH/STCMST/SCHUSR lookups | All SCRN1 output fields |
| Detail view (CF03) | ES# | SXM542 display-only call | Detail session |
| Batch submission (CL) | ES#, KEY1 | MENU16 option 8228; SBMJOB SXM556; MSGJOBQ | Background job SXM556 |
| Report init (SXM556) | ES#C | MENUCTL, DATE10 | SCDATE, header text |
| Report header (SXM556) | ES# | CHAIN SXMSDH + TBLSTR/SGMEXM/SXMENR/STCMST/SXMTCH/TBLFLD lookups | Printed HEADER |
| Report detail (SXM556) | Detail records | SETLL/READE SXMSDD; SXMEAP/SSTMST/SXMCAN/SGMGRD lookups; break conditions | Printed DETAIL and BREAK lines |
| Report end (SXM556) | (none) | OVRFLW; WRITEFOOTER | Printed FOOTER |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection/Detail (SXM555FM, record format: SCRN1)

**Screen identifier:** `SXM555` (row 1, column 2, WHITE)
**Title:** "Print Examination Schedule Listing" (row 2, Reverse Image, WHITE)
**Screen size:** 24 rows x 80 columns, DS3; MSGLOC(24); KEEP; CHGINPDFT; PRINT;
ROLLUP(88); ROLLDOWN(89)

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 2 | SXM555 | Literal | WHITE |
| 1 | 18 | CTLCTR (40A) | Output | System name centred (Reverse Image, WHITE) |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date, EDTWRD, HIGHLIGHT, YELLOW |
| 2 | 18 | 'Print Examination Schedule Listing' | Literal | Reverse Image, WHITE (spans two DDS lines) |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | YELLOW |
| 3 | 8 | 'Examination Batch#...:' | Literal | WHITE |
| 3 | 31 | ES# (8Y,0) | Input (block) | EDTCDE(Z), TURQUOISE; *IN21: Reverse Image + PC; ROLLUP/ROLLDOWN keys |
| 4 | 8 | 'Centre / Date........:' | Literal | WHITE |
| 4 | 31 | STRNO (3Y,0) | Output | EDTCDE(Z) |
| 4 | 35 | CTRNAM (8A) | Output | Centre short name, BLUE |
| 4 | 44 | SCHDTE (8Y,0) | Output | Exam date, EDTWRD, PINK |
| 5 | 8 | 'Examination Studio...:' | Literal | WHITE |
| 5 | 31 | STDNO (3Y,0) | Output | EDTCDE(Z) |
| 6 | 8 | 'Examination Code.....:' | Literal | WHITE |
| 6 | 31 | EXAM (8A) | Output | Exam code |
| 6 | 40 | EXMDSC (40A) | Output | Exam name, PINK |
| 8 | 8 | 'Schedule Start Time..:' | Literal | WHITE |
| 8 | 31 | SSTIME (4Y,0) | Output | EDTWRD '  :  ' |
| 8 | 43 | 'Schedule End Time..:' | Literal | WHITE |
| 8 | 64 | SETIME (4Y,0) | Output | EDTWRD '  :  ' |
| 9 | 8 | 'Tea Break Start Time1:' | Literal | WHITE |
| 9 | 31 | TB1STM (4Y,0) | Output | EDTWRD '  :  ', YELLOW |
| 9 | 43 | 'Tea Break End Time1:' | Literal | WHITE |
| 9 | 64 | TB1ETM (4Y,0) | Output | EDTWRD '  :  ', YELLOW |
| 10 | 8 | 'Lunch Start Time.....:' | Literal | WHITE |
| 10 | 31 | LBSTM (4Y,0) | Output | EDTWRD '  :  ' |
| 10 | 43 | 'Lunch End Time.....:' | Literal | WHITE |
| 10 | 64 | LBETM (4Y,0) | Output | EDTWRD '  :  ' |
| 11 | 8 | 'Tea Break Start Time2:' | Literal | WHITE |
| 11 | 31 | TB2STM (4Y,0) | Output | EDTWRD '  :  ', YELLOW |
| 11 | 43 | 'Tea Break End Time2:' | Literal | WHITE |
| 11 | 64 | TB2ETM (4Y,0) | Output | EDTWRD '  :  ', YELLOW |
| 12 | 8 | 'Schedule Batch Status:' | Literal | WHITE |
| 12 | 31 | SCHSTS (1A) | Output | Status code, RED |
| 12 | 33 | STSDSC (35A) | Output | Status description, BLUE |
| 13 | 8 | 'Examiner#/Type/Name..:' | Literal | WHITE |
| 13 | 31 | EN1 (8Y,0) | Output | Examiner 1 slot reference, TURQUOISE, EDTCDE(Z) |
| 13 | 40 | EXMN1 (5Y,0) | Output | Examiner 1 number, EDTCDE(Z) |
| 13 | 46 | EXMNT1 (1A) | Output | Examiner 1 type, YELLOW |
| 13 | 48 | EXNER1 (30A) | Output | Examiner 1 name, BLUE |
| 14 | 31 | EN2 (8Y,0) | Output | Examiner 2 slot reference, TURQUOISE, EDTCDE(Z) |
| 14 | 40 | EXMN2 (5Y,0) | Output | Examiner 2 number, EDTCDE(Z) |
| 14 | 46 | EXMNT2 (1A) | Output | Examiner 2 type, YELLOW |
| 14 | 48 | EXNER2 (30A) | Output | Examiner 2 name, BLUE |
| 15 | 31 | EN3 (8Y,0) | Output | Examiner 3 slot reference, TURQUOISE, EDTCDE(Z) |
| 15 | 40 | EXMN3 (5Y,0) | Output | Examiner 3 number, EDTCDE(Z) |
| 15 | 46 | EXMNT3 (1A) | Output | Examiner 3 type, YELLOW |
| 15 | 48 | EXNER3 (30A) | Output | Examiner 3 name, BLUE |
| 16 | 8 | 'Creation By..........:' | Literal | WHITE |
| 16 | 31 | CREID (5Y,0) | Output | EDTCDE(Z) |
| 16 | 37 | CRENAM (40A) | Output | Creator name, PINK |
| 17 | 8 | 'Created Date / Time..:' | Literal | WHITE |
| 17 | 31 | CREDTE (8Y,0) | Output | EDTWRD, BLUE |
| 17 | 42 | CRETIM (6Y,0) | Output | EDTWRD '  :  :  ' |
| 18 | 8 | 'Updated By...........:' | Literal | WHITE |
| 18 | 31 | UPDID (5Y,0) | Output | EDTCDE(Z) |
| 18 | 37 | UPDNAM (40A) | Output | Updater name, PINK |
| 19 | 8 | 'Updated Date / Time..:' | Literal | WHITE |
| 19 | 31 | UPDDTE (8Y,0) | Output | EDTWRD, BLUE |
| 19 | 42 | UPDTIM (6Y,0) | Output | EDTWRD '  :  :  ' |
| 20 | 11 | ERROR (60A) | Output | RED |
| 21 | 2 | CTLSCR (78A) | Output | Screen footer, Underline, WHITE |
| 22 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 22 | 25 | 'Cmd 02 = Srch Schedule Batch' | Literal | WHITE |
| 22 | 60 | 'Cmd 03 = View Detail' | Literal | WHITE |
| 23 | 25 | 'Cmd 07 = Confirm Print' | Literal | RED |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Exit (KEY1='KA'); nothing submitted |
| CF02 | KB | Batch search (SXM558); then common validation |
| CF03 | KC | View detail (SXM542 display-only); authority and batch checks first |
| CF07 | KG | Confirm print -- common validation, then KEY1='KG' to the controller for job submission |
| Rollup | 88 | Next batch at or above current (or zero) |
| Rolldown | 89 | Previous batch (or *HIVAL) |

---

## 15. Reports

| Report | Program | Trigger | Type | Description |
|---|---|---|---|---|
| Examination Schedule Listing | SXM556 (SXM556RP) | SCRN1 Cmd07 -- submitted as background job via SXM555CL/SXM556 | Batch print, 132-column page | Header: program label, system name, user, date, time, "Examination Schedule - " + batch number, examination code + name, page number, school + short name, exam date, studio, three examiners with names, highlighted status ("**" + description), column headings. One DETAIL line per non-voided candidate slot: S/n, Candidate Name, Exam Grade, Start Time, End Time, Instrument Model, underscore remarks line. BREAK lines ("----  Tea Break  ----" / "---- Lunch Break ----" with times) before slots that start when a break ends. Page header reprints after 25 lines; footer "**** END OF REPORT ****". Missing batch -> footer only. |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| SGM580 | SXM555CL | School User authentication (MINLVL=1, PRGNM='SXM555') | Available (SCSRC) |
| MENU16 | SXM555CL | System option lookup (print job queue, option 8228) | Available (CTLSRC) |
| MSGJOBQ | SXM555CL | Job status message for SXM556 | Available (CTLSRC) |
| SXM555 | SXM555CL | Selection/detail screen | Available (companion) |
| SXM556 | SXM555CL (SBMJOB), SXM556CL | Report program | Available (companion) |
| SXM558 | SXM555 (CF02) | Exam schedule batch search | Available (staged in SXM558 module folder) |
| SXM542 | SXM555 (CF03) | Exam schedule detail display (display-only) | Not found (not staged) |
| SPM739 | SXM556CL | Per-program printer option lookup | Not found (not staged) |
| DATE10 | SXM555, SXM556 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM555, SXM556 | Date format conversion (YMD to DMY) | Available (CTLSRC) |
| SST508 | SXM555, SXM556 | Name assembly (examiners, candidates) | Available (staged in _SUBPROGRAMS) |
| SGM527 | SXM555 (authority) | School access check | Available (staged in _SUBPROGRAMS); call commented out in staged source |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| SXM555FM | SXM555 | Selection/detail screen (SCRN1) |

### 16.3 Printer Files

| File | Program | Purpose |
|---|---|---|
| SXM556RP | SXM556 | Examination Schedule Listing (HEADER/DETAIL/BREAK/FOOTER, 132 columns, library BIDEVPGM) |

---

## 17. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Examination Schedule Batch# cannot be blank !" | ES# zero after Cmd02 search, on Cmd03, or before Cmd07 | SCRN1 row 20, ind 21 |
| ERR,2 | "Examination Schedule Batch# not exist, please check!" | CHAIN SXMSDH not found (Cmd03 path, or GETREC on Cmd02/Cmd07/roll paths; GETREC clears all schedule fields) | SCRN1 row 20, ind 21 |
| ERR,3 | "You are not authorised to access this school." | OUTCDA *NE 'Y' (flag never assigned in staged source) | SCRN1 row 20, ind 21 |

SXM556 declares two O-table entries, but they are not error messages -- they are the
break-line labels printed on the report: ERR,01 "----  Tea Break  ----" and ERR,02
"---- Lunch Break ----". The report program has no user-facing error messages; a
missing batch prints only the footer.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 auth in SXM555CL (MINLVL=1, PRGNM='SXM555') | Silent exit on failure |
| Per-school authority | Flag test OUTCDA = 'Y'; original SCHUAL chain + SGM527 call commented out (07/03/2012) | Effective behaviour as staged: Unable to determine from source code |
| Detail view | SXM542 opened with display-only option ('2') | No input possible from this module |
| Write authority | None against master files; SXM556 writes only to the printer file | -- |
| Batch submission | SBMJOB to a system-option-driven job queue (option 8228) | Queue name not confirmable from staging |
| Legacy wrapper | SXM556CL overrides the SXM556RP device/output queue via OVRPRTF for its job | Marked "TO BE DELETED AWAY"; no staged caller |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CLP[SXM555CL] --> AUTH[SGM580 auth]
    CLP --> MAIN[SXM555 selection]
    CLP --> MENU[MENU16 option 8228]
    CLP --> JOBQ[MSGJOBQ job status]
    CLP --> RPT[SXM556 report, via SBMJOB]
    MAIN --> D10[DATE10]
    MAIN --> D507[DAT507]
    MAIN --> S558[SXM558 batch search, CF02]
    MAIN --> S542[SXM542 detail view, CF03]
    MAIN --> S508a[SST508 name assembly]
    MAIN --> S527[SGM527, commented out]
    RPT --> D10b[DATE10]
    RPT --> D507b[DAT507]
    RPT --> S508b[SST508 name assembly]
    CL2[SXM556CL, legacy] --> S739[SPM739 printer option]
    CL2 --> RPT2[SXM556 report]
```

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| SXM555CL | SGM580 | Authentication | Entry |
| SXM555CL | SXM555 | Selection/detail screen | After auth |
| SXM555CL | MENU16 | Print job queue lookup | After return (not KA) |
| SXM555CL | SXM556 (SBMJOB) | Report job run | After return (not KA) |
| SXM555CL | MSGJOBQ | Job status | After submission |
| SXM555 | DATE10 / DAT507 / SXM558 / SXM542 / SST508 | Setup, search, detail, names | As per keys/loop |
| SXM555 | SGM527 | Authority (commented out) | Cmd03 / Cmd07 paths |
| SXM556 | DATE10 / DAT507 / SST508 | Report date, dates, names | Report run |
| SXM556CL | SPM739 / SXM556 | Printer option, report run | Manual entry |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM555CL] --> MAIN[SXM555 RPG]
    MAIN --> FM[SXM555FM DSPF]
    MAIN --> SDH[SXMSDH]
    MAIN --> ENR[SXMENR]
    MAIN --> SCH[SCHUAL, commented chain]
    MAIN --> USR[SCHUSR]
    MAIN --> FLD[TBLFLD]
    MAIN --> EXM[SGMEXM]
    MAIN --> TBL[TBLSTR]
    MAIN --> TCH[SXMTCH]
    MAIN --> TCH2[STCMST]
    CLP --> RPT[SXM556 RPG]
    RPT --> PRT[SXM556RP PRTF]
    RPT --> DTL[SXMSDD]
    RPT --> APPL[SXMEAP]
    RPT --> STD[SSTMST]
    RPT --> CAN[SXMCAN]
    RPT --> GRD[SGMGRD]
    RPT --> ENR2[SXMENR]
    RPT --> TCH3[SXMTCH]
    RPT --> TCH4[STCMST]
    RPT --> TBL2[TBLSTR]
    RPT --> EXM2[SGMEXM]
    RPT --> FLD2[TBLFLD]
    RPT --> SDH2[SXMSDH]
    CLP --> AUTH[SGM580]
    CLP --> MENU16[MENU16]
    CLP --> MSG[MSGJOBQ]
    MAIN --> SEARCH[SXM558]
    MAIN --> DETAIL[SXM542]
    MAIN --> UTILS[DATE10, DAT507, SST508, SGM527]
    RPT --> UTILS2[DATE10, DAT507, SST508]
    CL2[SXM556CL, legacy] --> S739[SPM739]
    CL2 --> RPT
    CLP --> MENU[MENUCTL]
    RPT --> MENU2[MENUCTL]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| SXM555CL | CLP | Controller | Available |
| SXM555 | RPG OPM | Selection/detail screen | Available |
| SXM555FM | DSPF | Display file | Available |
| SXM556 | RPG OPM | Report program | Available (companion) |
| SXM556CL | CLP | Legacy printer wrapper | Available (companion) |
| SXM556RP | PRTF | Report printer file | Available (companion) |
| SXMSDH | PF | Exam Schedule header | Not found (not staged) |
| SXMSDD | PF | Exam Schedule detail | Not found (not staged) |
| SXMENR | PF/LF | Examiner enrolment | Not found (not staged) |
| SXMEAP | PF/LF | Exam application | Not found (not staged) |
| SGMEXM | PF | Examination register | Not found (not staged) |
| SGMGRD | PF | Grade Master | Not found (not staged) |
| SSTMST | PF | Student Master | Not found (not staged) |
| SXMCAN | PF | Candidate Master | Not found (not staged) |
| TBLSTR | PF | School/Store Master | Available (MMSRC) |
| TBLFLD | PF | Code Table | Available (MMSRC) |
| STCMST | PF | Teacher Master | Available (staged in SST930 folder) |
| SXMTCH | PF | Teaching Teacher Master | Not found (not staged) |
| SCHUSR | PF | School User | Not found (not staged) |
| SCHUAL | PF | User Access Level Control | Available (staged) |
| MENUCTL | PF | System Control | Available (CTLSRC) |
| SGM580 / MENU16 / MSGJOBQ / DATE10 / DAT507 | RPG/CLP | Auth, options, job status, dates | Available (CTLSRC/SCSRC) |
| SXM558 | RPG OPM | Batch search | Available (staged in SXM558 module folder) |
| SXM542 | RPG OPM | Detail display | Not found |
| SST508 / SGM527 | RPG | Name assembly, access check | Available (_SUBPROGRAMS) |
| SPM739 | CLP/RPG | Printer option | Not found |

---

## 21. Logical Architecture

SXM555CL/SXM555/SXM556 follows the standard JDA multi-part pattern:

**Tier 1 -- Controller (CLP):** SXM555CL handles authentication (SGM580), calls the
screen program, then performs the batch submission (MENU16 queue lookup + SBMJOB) and
job status (MSGJOBQ). It is the only component that submits a job.

**Tier 2 -- Selection Program (OPM RPG):** SXM555 contains all screen logic: batch
entry/search/navigation, the schedule load routine (GETREC), the display-only detail
call, and validation. It communicates the outcome back through by-reference parameters
(KEY1='KA' on exit; KEY1='KG' on confirmation; ES# carrying the selected batch).

**Tier 3 -- Report Program (OPM RPG, batch):** SXM556 is a standalone report program
that reads the batch header and detail lines, resolves all names and descriptions, and
prints through SXM556RP. It is independent of the screen program (separate parameters,
no shared files beyond the database).

**Legacy wrapper (CL):** SXM556CL is a non-menu alternate entry that overrides the
report printer (SPM739 + OVRPRTF) and calls SXM556 directly; it is marked for deletion.

**Shared Utilities:** DATE10, DAT507, SST508, SGM527 (commented out), MENU16, MSGJOBQ,
SXM558, SXM542, SPM739.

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
| SXM555CL source lines | 57 |
| SXM555 RPG source lines | 467 |
| SXM556 RPG source lines | 340 |
| SXM556CL source lines | 18 |
| SXM555 subroutines | 1 (GETREC) |
| SXM556 subroutines | 3 (INIT, OVRFLW, PRTDTA) |
| SXM555 external calls | 5 active (DATE10, DAT507, SXM558, SXM542, SST508); SGM527 commented out |
| SXM556 external calls | 3 (DATE10, DAT507, SST508) |
| SXM556CL external calls | 2 (SPM739, SXM556) |
| SXM555 files accessed | 10 disk + workstation (MENUCTL, STCMST, SXMTCH, SGMEXM, SXMSDH, SCHUSR, TBLSTR, SXMENR, TBLFLD, SCHUAL, SXM555FM) |
| SXM556 files accessed | 13 disk + printer (MENUCTL, SGMGRD, SSTMST, STCMST, SXMTCH, SXMCAN, TBLSTR, SXMSDH, SXMSDD, SXMEAP, SGMEXM, SXMENR, TBLFLD, SXM556RP) |
| Indicators (SXM555) | *IN21-28 (cleared each pass; 21 used), *IN55, *IN84, *IN88, *IN89, *IN91, *IN92, *IN93, *IN96, *IN97, *IN98, *IN99, KA, KB, KC, KG, LR |
| Indicators (SXM556) | *IN55, *IN86, *IN87, *IN89, *IN90, *IN91, *IN92, *IN93, *IN94, *IN95, *IN99 |
| Error messages | 3 in SXM555 (ERR,1-3); 2 label entries in SXM556 (break labels, not errors) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Partly commented authority block | Same as SXM535/SXM538/SXM574: the 07/03/2012-stamped CHAIN SCHUAL and CALL SGM527 are commented out while the active test `OUTCDA IFNE 'Y'` remains; OUTCDA is not declared in the staged source and is never assigned. The staged member as-is would not pass compile-time name resolution; the live member may differ. |
| 07/03/2012 modification | 07/03/2012 (Janice Tay): "Include check for sales team/staff file for user access stores" -- the same change family as the S503/S504 modules (their stamp reads 08/03/2012). |
| Examiner 2 name copy-paste defect | SXM555 lines 319/322: the type '0' branch for examiner 2 writes the name (and the not-found blank) to EXNER1 instead of EXNER2; examiner 2's field is left stale. Examiner 1/3 and the report program are correct. |
| Dual-use indicators 88/89 | ROLLUP(88)/ROLLDOWN(89) key indicators on the display file are reused as CHAIN SCHUSR not-found indicators inside GETREC; no functional effect visible in the staged source, but the reuse is fragile. |
| KEY1 contract | 'KA' = exit (controller ends), 'KG' = confirmed (controller submits). Unlike SXM574, the success marker is assigned in live, reachable code. |
| Search clears the field | Cmd02 zeroes ES# before calling SXM558, so a failed search leaves the field zero and triggers ERR,1 on the common validation path. |
| Report scan has no batch stop | SXM556 SETLLs SXMSDD by batch and reads to end of file with no per-record batch re-check; later batches' lines would be included if present after the selected batch in file order. |
| OVRFLW comment/code mismatch | The comment at SXM556 line 91 says "Max 15 line"; the code tests LINENO > 25. |
| Unused fields | SXM555 ADDFLG (cleared at start, never used); SXM556 NUM (zeroed at start, never used); SXM556CL &PRT01 (declared, unused). |
| Copy artefacts | SXM556CL header "TO BE DELETED AWAY"; SXM556CL &PRGNAM VALUE('SPM589') (foreign program name in the SPM739 call); SXM556RP TEXT 'Exam Scehdule - Report' (typo of "Schedule"). |
| Status printed with asterisks | The report status text is built as "**" + code table description via two CAT operations (SXM556 lines 231-235) and printed HIGHLIGHT. |
| ETYPE never assigned | The exam type parameter (08/10/2008 modification) is passed to SXM542 but no value is assigned in SXM555, so it is always blank (practical-equivalent). |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SXMSDH / SXMSDD | Not staged; key layouts and the report scan selectivity cannot be confirmed |
| SXMENR, SXMEAP, SGMEXM, SGMGRD, SSTMST, SXMCAN, SCHUSR, SXMTCH | Not staged; fields inferred from program usage |
| SXM542 | Not staged; detail screen layout unknown |
| SPM739 | Not staged; printer option resolution unknown |
| MENU16 option 8228 | Option table not staged; destination queue unknown |
| SCHUAL/OUTCDA authority logic | Commented out as staged; effective behaviour unknown |
| Status code values (TBLFLD 'SXSSTS'), examiner type codes, application type codes | Data-driven; business meaning unknown from source |

### 23.4 Commented-out / removed code

- SXM555 lines 93-95 and 175-177: `KEYSTR CHAIN SCHUAL`, `96 DO`, `MOVEL *BLANK
  OUTCDA` commented out (07032 stamp).
- SXM555 lines 96-99 and 178-181: `CALL SGM527 PARM INNUMB, OUTNMA(50), STRNO,
  OUTNMB(30), OUTCDA(1)` commented out (07032 stamp).
- SXM555 line 105 and 187: `ENDDO` for the commented SCHUAL loop commented out (07032
  stamp).
- No other commented-out business logic found in the staged S505 members.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| SXMSDH | Unknown | PF | Exam Schedule header (primary) | Not found |
| SXMSDD | Unknown | PF | Exam Schedule detail (primary) | Not found |
| SXMENR | Unknown | PF/LF | Examiner enrolment | Not found |
| SXMEAP | Unknown | PF/LF | Exam application | Not found |
| SGMEXM | Unknown | PF | Examination register | Not found |
| SGMGRD | Unknown | PF | Grade Master | Not found |
| SSTMST | Unknown | PF | Student Master | Not found |
| SXMCAN | Unknown | PF | Candidate Master | Not found |
| SXMTCH | Unknown | PF | Teaching Teacher Master | Not found |
| SCHUSR | Unknown | PF | School User | Not found |
| TBLSTR | BIBASSRC/MMSRC | PF | School/Store Master | Available (MMSRC) |
| TBLFLD | BIBASSRC/MMSRC | PF | Code Table | Available (MMSRC) |
| STCMST | BIBASSRC (staged) | PF | Teacher Master | Available (staged in SST930 folder) |
| SCHUAL | BIBASSRC (staged) | PF | User Access Level Control | Available |
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control | Available (CTLSRC) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| SXM555CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| SXM555 | BIBASSRC/SCSRC | RPG OPM | Selection/detail screen | Available |
| SXM556 | BIBASSRC/SCSRC | RPG OPM | Report program | Available (companion) |
| SXM556CL | BIBASSRC/SCSRC | CLP | Legacy printer wrapper | Available (companion) |
| SGM580 | BIBASSRC/SCSRC | RPG OPM | Auth gate | Available |
| MENU16 | BIBASSRC/CTLSRC | CLP/RPG | Option lookup | Available (CTLSRC) |
| MSGJOBQ | BIBASSRC/CTLSRC | CLP/RPG | Job status | Available (CTLSRC) |
| DATE10 | BIBASSRC/CTLSRC | RPG OPM | Date utility | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | RPG OPM | Date format | Available (CTLSRC) |
| SXM558 | BIBASSRC/SCSRC | RPG OPM | Batch search | Available (staged in SXM558 module folder) |
| SXM542 | Unknown | RPG OPM | Detail display | Not found |
| SST508 | BIBASSRC (staged) | RPG OPM | Name assembly | Available (_SUBPROGRAMS) |
| SGM527 | BIBASSRC (staged) | RPG OPM | School access check | Available (call commented out) |
| SPM739 | Unknown | CLP/RPG | Printer option | Not found |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| SXM555FM | BIBASSRC/SCSRC | SXM555 | Available |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| SXM556RP | BIDEVPGM (print) | SXM556 | Available |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 5 | 10 | 15 |
| Programs | 12 | 2 (SXM542, SPM739) | 14 |
| Display Files | 1 | 0 | 1 |
| Printer Files | 1 | 0 | 1 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Staged Path | Notes |
|---|---|---|---|---|
| SXM555CL | CLP | 57 | 01_SOURCE_FILE\SXM555_Print_Exam_Schedule_Listing\SXM555CL.CLP | Controller with batch submission |
| SXM555 | RPG OPM | 467 | 01_SOURCE_FILE\SXM555_Print_Exam_Schedule_Listing\SXM555.RPG | Selection screen; 07032 stamps; examiner 2 defect at lines 319/322 |
| SXM555FM | DDS DSPF | 135 | 01_SOURCE_FILE\SXM555_Print_Exam_Schedule_Listing\SXM555FM.DSPF | SCRN1; last TS 20030822 TEECH |
| SXM556 | RPG OPM | 340 | 01_SOURCE_FILE\SXM555_Print_Exam_Schedule_Listing\SXM556.RPG | Report program; 18/08/2003 TEECH; 020316 void-skip; 2011 SXMCAN/SXMTCH recompile notes |
| SXM556CL | CLP | 18 | 01_SOURCE_FILE\SXM555_Print_Exam_Schedule_Listing\SXM556CL.CLP | Legacy wrapper; "TO BE DELETED AWAY"; SPM739 with 'SPM589' |
| SXM556RP | DDS PRTF | 190 | 01_SOURCE_FILE\SXM555_Print_Exam_Schedule_Listing\SXM556RP.PRTF | 132-column report; TEXT typo "Scehdule"; TS 20110214 TEECH |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2: menu-name title, full BR/US embedding, embedded ERD (section 9A), mermaid-only diagrams |

---

## Appendix D: Program Call Matrix

### D.1 SXM555CL (5 called programs/commands)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, 'SXM555', &CANCOD, &STRNUM, &SPELVL | Authentication |
| 2 | SXM555 | &INNBR, &ES#, &KEY1 (by reference) | Selection/detail screen |
| 3 | MENU16 | 8228, &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Print job queue name |
| 4 | SXM556 (via SBMJOB) | &ES#C | Report batch job |
| 5 | MSGJOBQ | 'SXM556' | Job status message |

### D.2 SXM555 (5 active external calls; 1 commented)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | DATE10 | SCDATE | Current date |
| Mainline / GETREC | DAT507 | SCDATE or SXSDTE/SXHCDT/SXHUDT, 'DMY'/'YMD', 'YMD'/'DMY', OTDATE | Date conversion for display |
| CF02 | SXM558 | ES# (by reference, cleared first) | Batch search |
| CF03 | SXM542 | ES#, RTIME(20), FRDTE(80), TODTE(80), BASE#(30), OPT(1)='2', ETYPE(1) | Detail display (display-only) |
| GETREC | SST508 | SXFNAM/SXLNAM/SXONAM or STFNAM/STLNAM/STONAM, SNAME(40) | Examiner name assembly (6 call sites) |
| Cmd03 / Cmd07 authority | SGM527 | INNUMB, OUTNMA(50), STRNO, OUTNMB(30), OUTCDA(1) | School access check (commented out) |

### D.3 SXM556 (3 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| INIT | DATE10 | SCDATE | Report date |
| PRTDTA | DAT507 | SXSDTE, 'YMD', 'DMY', OTDATE | Exam date conversion |
| PRTDTA | SST508 | STFNAM(12)/STLNAM(16)/STONAM(16) or SXFNAM(12)/SXLNAM(16)/SXONAM(16), TNAME(40); SSFNAM/SSLNAM/SSONAM or SXCFNA/SXCLNA/SXCONA, SNAME(40) | Examiner and candidate name assembly |

### D.4 SXM556CL (2 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SPM739 | &PRT01 (unused), &PRT02, &PRGNAM('SPM589') | Per-program printer option |
| 2 | SXM556 | &BATCHC | Report run |

### D.5 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 14 (SXM555CL, SXM555, SXM556, SXM556CL, SGM580, MENU16, MSGJOBQ, SXM558, SXM542, DATE10, DAT507, SST508, SGM527, SPM739) |
| Programs available | 12 of 14 (SXM542, SPM739 not found) |
| Total database files | 15 (5 available, 10 not found) |
| Total display files | 1 |
| Total printer files | 1 |

---

*End of SXM555 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SXM555_Print_Exam_Schedule_Listing\*
*Document standard: Business View v2 | December 2026*
