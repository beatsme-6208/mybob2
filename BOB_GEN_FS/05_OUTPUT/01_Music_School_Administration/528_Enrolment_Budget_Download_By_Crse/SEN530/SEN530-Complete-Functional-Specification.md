# SEN530 -- Enrolment/Budget Download By Course
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

The following diagrams are referenced by file name. In this Markdown-only batch they are NOT
rendered: each figure exists in this document (and the companion .md documents) as a
placeholder plus a Mermaid source block, to be rendered separately.

| Figure | File | Section | Description | Status |
|---|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 (also BR wiki section 5) | SEN530 main process flow | to be rendered separately -- mermaid source in section 5.2 of this doc |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph | to be rendered separately -- mermaid source in section 20 of this doc |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy | to be rendered separately -- mermaid source in section 19 of this doc |
| Figure 4 | `diagrams/fig4_erd.jpg` | 9A.2 and 12.7 | Entity relationship diagram | to be rendered separately -- mermaid source in section 9A.2 of this doc |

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

SEN530CL/SEN530 is the Enrolment/Budget Download By Course module for the Yamaha Music (Asia)
AS/400 (JDA) Music School Administration system. It lets an authorised user describe one
per-course enrolment/budget download request on a single selection screen (SCRN1): a report
month (YYYYMM) and an optional run-at date and time. There are NO extract-type option
checkboxes: one background job (SEN531JQ) always performs the full by-course extract for the
chosen month, writes a CSV, and e-mails it to a configured recipient.

The interactive part performs collection and validation of the selection, including an ACTIVE
email-address gate: a user without an email address in the employee master (checked via SGM670)
cannot accept any selection -- the screen loops back with ERR,8 on every return. Once the user
accepts (Cmd07), the CL controller looks up the target job queue name from the menu system
(MENU16, option value 8228) and submits ONE background job (SEN531JQ), immediately or
scheduled at the entered date and time. The background job creates per-run work-file members
(WRKDBT, SGPOST1, WORKFILE), opens a keyed query file over the WRKDBT member (WRKDB1), calls
SEN532 (derive previous/lower report months, not staged), calls SEN531 (scan the per-run WRKDBT
member and write per-course CSV rows to WORKFILE), builds the CSV and message stream files via
unstaged helpers (DEV567/DEV584/DEV568), and -- if data exists -- e-mails the CSV via SMLFTPC1
(not staged). A job queue notification (MSGJOBQ) announces the job to the user.

**One source-level anomaly affects the staged code** and is documented in section 23.2: the
run-at time decomposition checks operate on `WRUNTM DIV 100` and a copy of the whole `WRUNTM`
respectively (see section 6.2 note); the literal source would reject most valid times. This
identical pattern exists in SEN522 and SEN506. Unlike the by-School companion module (SEN522),
the "system month + 1" month cap IS correctly implemented in this module, and the email-address
gate IS enforced.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SEN530CL | CLP | 60 | BIBASSRC/SCSRC | CL controller -- parameter hand-off, job queue lookup, SBMJOB submission, MSGJOBQ |
| SEN530 | RPG OPM | 290 | BIBASSRC/SCSRC | Selection screen program (SCRN1) with full validation and the active email gate |
| SEN530FM | DDS DSPF | 70 | BIBASSRC/SCSRC | Display file (SCRN1 selection screen) |
| SEN531 | RPG OPM | 434 | BIBASSRC/SCSRC | Background CSV writer -- scans WRKDBT, writes per-course rows to WORKFILE |
| SEN531JQ | CLP | 125 | BIBASSRC/SCSRC | Background job -- work members, WRKDB1 query file, month derivation call, writer call, CSV/MSG stream files, e-mail, cleanup |

### 1.2 Scope

This document covers all five staged source members of the SEN530 family: the controller, the
selection screen program, the display file, the CSV writer, and the background job. The month
derivation program SEN532 and the CSV/e-mail helpers (DEV567, DEV584, DEV568, SMLFTPC1) are
not staged; their behaviour is documented only as far as the call parameters visible in
SEN531JQ prove. Shared utilities (MENU16, MENU55, MSGJOBQ, MBRGET, ADDMBR, ZAPMBR, DATE10,
DAT505, DAT506, DAT507, DAT508, DATCHG, DATGET, IDATE, SGM525, SGM670) and the course master
SGMCCT and work file WRKDBT are catalogued in Appendix A with their staged/CTLSRC availability.

---

## 2. Program Overview

### 2.1 SEN530CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SEN530CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 60 |
| Purpose | Hands parameters to SEN530, resolves the target job queue name from the menu system, submits the SEN531JQ background job (scheduled or immediate), and sends the MSGJOBQ notification |
| Entry Parameters | None |
| External Calls | SEN530 (selection screen), MENU16 (job queue name lookup, option 8228), SBMJOB SEN531JQ (batch submission), MSGJOBQ (notification) |
| Auth Check | NONE -- the staged controller contains no SGM580 or GETUSR call. Access is enforced by the calling menu and IBM i object authority (the email gate in SEN530 is a capability check, not authorization) |
| Modification Notes | Original 30 Oct 2023 (TAYLH); no subsequent modification notes in the header |

### 2.2 SEN530 -- Selection Screen RPG

| Attribute | Value |
|---|---|
| Program Name | SEN530 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 290 |
| Purpose | Displays SCRN1; enforces the email-address gate (SGM670); validates report month and optional run-at date/time; returns CANCOD 'OK' (accept) or 'KA' (cancel) |
| Entry Parameters | 4 -- report month (6,0), run-at date (6,0), run-at time (6,0), cancel/accept code (2 char) |
| Subroutines | 1 (INIT -- initialise title, system date, system year-month, next-month cap (system month + 1, ACTIVE)) |
| Files Accessed | SEN530FM (workstation), MENUCTL (read chain, header/footer), MENUPRF (read chain by user profile), *USRID SDS (user profile name) |
| External Calls | SGM670 (email check -- ACTIVE, at startup and per return); DATGET, DATCHG, DAT508, DAT507 (initialisation); DAT507, SGM525, DAT506 (month validation); DAT505, IDATE, DAT506, DATCHG (run-at date/time validation) |
| Modification Notes | No modification stamps in the staged header -- the month-cap logic (27062-equivalent) and the email gate (03124-equivalent) are both present and ACTIVE as written on 30 Oct 2023 |

### 2.3 SEN530FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SEN530FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 70 |
| Record Formats | SCRN1 (selection screen, 24x80 DS3) |
| Screen Title | 'School Enrolment/Budget Download By Course' (from SEN530 TTL,1; displayed in TITLE field) |
| File-level Keywords | DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24), PRINT, CF01, CF07 |
| SCRN1 Keywords | TEXT('Event performance reporting selection screen' -- stale), KEEP, BLINK |
| Last Modified | 20231030 103641 TAYLH REL-V7R4M0 (from %%TS stamp in SEN530FM) |

### 2.4 SEN531 -- Background CSV Writer (RPG)

| Attribute | Value |
|---|---|
| Program Name | SEN531 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 434 |
| Description (from header) | Write per-course enrolment counts to WORKFILE for download purpose |
| Entry Parameters | 4 -- WRPYM (report month), WPRVYM (previous month), WLRPYM (lower/derived month), WTITLE (80 char, output -- the title string) |
| Subroutines | 1 (GETDTA -- scan WRKDBT and write CSV rows) |
| Files Accessed | MENUCTL (read chain, header/footer), SGMCCT (read chain by course number), WRKDBT (read, SEQUENTIAL -- per-run member), WORKFILE (output, 512-byte fixed records -- per-run member) |
| External Calls | DATE10 (system date with century), DAT507 (date format) |
| Output | 4 O-spec layouts on WORKFILE: ADDRC0 (title row), ADDRC2 (column header row), ADDRC3 (per-course detail row), ADDTOT (total row) |
| Modification Notes | No modification stamps in the staged header -- divide-by-zero guards are present (IFGT 0) as written on 30 Oct 2023 |

### 2.5 SEN531JQ -- Background Job (CLP)

| Attribute | Value |
|---|---|
| Program Name | SEN531JQ |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 125 |
| Purpose | Batch job body: per-run work members, WRKDB1 query file, month derivation (SEN532), CSV write (SEN531), stream-file build (DEV567/DEV584/DEV568, CPYTOIMPF), no-data guard (CPF2817), e-mail targets (MENU55 options 200/214), e-mail delivery (SMLFTPC1), cleanup |
| Entry Parameters | 1 -- &RPYMC (6 char report month YYYYMM) |
| External Calls | MBRGET, ADDMBR (x3), ZAPMBR (x2 live + 1 commented), OPNQRYF (WRKDB1 over WRKDBT), SEN532 (Not found), SEN531, DEV567, DEV584, DEV568 (x2), MENU55 (x2), SMLFTPC1 -- the DEV*/SMLFTPC1/SEN532 programs are all Not found |
| Modification Notes | 301224 TAYLH: "Temporary stop remove work file WORKFILE" -- the WORKFILE member ZAPMBR is commented out |

---

## 3. Functional Specification

### 3.1 SEN530CL -- Controller: Selection, Submission, Notification

| Field | Description |
|---|---|
| Function Name | SEN530CL -- Controller |
| Description | Runs the selection screen, and if accepted, submits the background download job |
| Trigger | Called from menu option (menu option number not confirmed from source) |
| Inputs | None -- all parameters initialised to zero/blank in the controller |
| Processing | 1. CALL SEN530 PARM(&REPYM &XRUNDT &XRUNTM &CANCOD). 2. IF &CANCOD = 'KA' GOTO END (no job). 3. CHGVAR &CTLQS VALUE(8228); CALL MENU16 PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL); &RUNQ = &CTLQAL (job queue name from menu). 4. &REPYMC = &REPYM (numeric month to character). 5. IF &XRUNDT *EQ 0: GOTO SCREEN1 (immediate submission). ELSE: &XSCHDT = &XRUNDT, &XSCHTM = &XRUNTM; SBMJOB CALL PGM(SEN531JQ) PARM(&REPYMC) JOB(SEN531JQ) JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM); CALL MSGJOBQ 'SEN531JQ '; GOTO END. 6. SCREEN1: SBMJOB ... same command, no schedule; CALL MSGJOBQ 'SEN531JQ  '. 7. END. |
| Outputs | One background job named SEN531JQ on the menu-configured queue; one MSGJOBQ notification |
| Programs Called | SEN530, MENU16, MSGJOBQ; SBMJOB SEN531JQ |
| Error Conditions | None handled in the controller -- validation lives entirely in SEN530. If the menu option value 8228 is missing or empty, the queue resolution behaviour depends on MENU16 -- Unable to determine from source code. |

### 3.2 SEN530 -- Mainline Initialisation

| Field | Description |
|---|---|
| Function Name | Mainline + INIT subroutine |
| Description | Prepare screen header, user context, system date values, the next-month cap, and the email check before the first display |
| Trigger | Called by SEN530CL |
| Inputs | 4 parameters (PLIST): WREPYM, WRUNDT, WRUNTM, CANCOD |
| Processing | 1. OPEN MENUCTL; CHAIN key 1 (system name centred + screen footer); CLOSE. 2. Read user profile from *USRID SDS (columns 254-263); CHAIN MENUPRF by profile name; if found set the 5-digit user number (INUSR#) from MENUSR, if not set it to zero. The retrieved user number is not used further in the staged source. 3. EXSR INIT: copy screen title (TTL,1 'School Enrolment/Budget Download By Course') to TITLE; DATGET for the 6-digit system date; DATCHG SYS to YMD for century/date (XCENT/XDATE); DAT508 for the screen date with century (SCDATE); DAT507 DMY to YMD to build the 8-digit system date (SYSDAT); system year-month WSYSYM = SYSDAT DIV 100. 4. Next-month cap (ACTIVE in this module, lines 270-277): Z-ADD 0 WNXTYM; WSYSYM ADD 1 WNXTYM; TTYM/TTMM built from WNXTYM; IF month part >= 13: ADD 88 WNXTYM (year rollover, e.g. 202613 -> 202701); ENDIF. 5. Email check (ACTIVE, lines 44-50): MOVE *BLANKS QDWNYN; CALL 'SGM670' PARM(QDWNYN); IF QDWNYN IFNE 'Y': MOVEL ERR,8 ERROR (staged for display). |
| Files Used | MENUCTL (chain), MENUPRF (chain), *USRID (SDS read) |
| Programs Called | SGM670, DATGET, DATCHG, DAT508, DAT507 |

### 3.3 SEN530 -- SCRN1 Display and Validation Loop

| Field | Description |
|---|---|
| Function Name | SCRN1 Validation |
| Description | Re-displays SCRN1 on every return and validates, in order: the email gate, then the month, then the schedule |
| Trigger | Each EXFMT SCRN1 return |
| Inputs | WREPYM (6Y,0 YYYYMM), WWRUND (8Y,0 DDMMYYYY), WRUNTM (6Y,0 HHMMSS) |
| Processing | On entry to the loop: blank ERROR, clear error highlights (SETOF 21-23), initialise indicators 25 onward. Then, in order: (1) Cmd01 (KA) -> CANCOD 'KA', end. (2) Email gate (ACTIVE, lines 64-67): QDWNYN IFNE 'Y' -> MOVEL ERR,8 ERROR; GOTO START (screen redisplayed, selection can never be accepted). (3) Month: not zero (ERR,1); builds first-day-of-month date and validates as a real month via DAT507 + SGM525 (ERR,2); validates year range via DAT506 (validator's own message); then the cap: WREPYM IFGT WNXTYM (ERR,3) -- WNXTYM is the correctly computed system month + 1, so any month more than one month ahead fails. (4) Schedule: if run-at date AND time both zero -> SKIP (acceptance gate); if run-at date zero with a time given -> ERR,4; else build 8-digit date (DAT505), validate calendar date (IDATE, ERR,4), validate year range (DAT506, validator's message), and not before today (century then date comparison, ERR,5); then time: zero with a date given -> ERR,6; outside 000001-235959 -> ERR,7; XMINUT (WRUNTM DIV 100) above 59 -> ERR,7; XSECND (copy of whole WRUNTM) above 59 -> ERR,7 (see the note in section 6.2); if the run-at date is today and the time is already past -> ERR,7. Every failure: message in ERROR, offending field highlighted (reverse image + position cursor; the email gate has no highlight), GOTO START (screen redisplayed). |
| Error Messages | ERR,1 to ERR,8 (all reachable in this module -- ERR,8 is shown to users without an email address) |
| Programs Called | DAT507, SGM525, DAT506, DAT505, IDATE, DATCHG |

### 3.4 SEN530 -- Accept / Cancel

| Field | Description |
|---|---|
| Function Name | Acceptance Gate |
| Description | Returns the selection result to the controller |
| Trigger | All validations passed and Cmd07 (KG) pressed; or Cmd01 (KA) pressed at any point |
| Processing | Cmd01 at any point: CANCOD = 'KA', end program (no job). Cmd07 with all validations passed (including the email gate): CANCOD = 'OK', end program. Any non-accepted return (NKG) loops back to the screen; a user failing the email gate can only exit via Cmd01. |
| Outputs | CANCOD = 'KA' or 'OK' |

### 3.5 SEN531JQ -- Background Job Execution

| Field | Description |
|---|---|
| Function Name | SEN531JQ |
| Description | Creates per-run work members, opens the WRKDB1 query file, drives the derivation and writer programs, builds the e-mail stream files, delivers the e-mail, and cleans up |
| Trigger | Submitted by SEN530CL via SBMJOB (job name SEN531JQ) |
| Inputs | &RPYMC (6 char report month YYYYMM) |
| Processing | 1. MBRGET -> &MBR1 (unique member name). 2. ADDMBR + OVRDBF for WRKDBT (with SHARE(*YES)), SGPOST1, and WORKFILE, each on member &MBR1. 3. &RPYM = &RPYMC (character to numeric). 4. CALL SEN532 PARM(&RPYM &PRVYM &LRPYM) -- derives previous and lower report months (Not found). 5. OPNQRYF FILE((WRKDBT)) KEYFLD((WSTELH) (WCLNUM)) OPNID(WRKDB1) -- opens a keyed query file over the per-run WRKDBT member (lines 55-59). 6. CALL SEN531 PARM(&RPYM &PRVYM &LRPYM &TITLE) -- writes the CSV rows and returns the 80-char title. 7. CLOF OPNID(WRKDB1) -- closes the query file. 8. &FTYP = 'CSV'; CALL DEV567 PARM(&TITLE &FTYP &MBR1). 9. CALL DEV584 PARM(&TITLE &FTYP &MBR1 &EMAIL &MSGTX1 &MSGTX2) -- retrieves e-mail/message values. 10. &TYP = 'MSG', &OPT# = 36, &FNAM = &MBR1; CALL DEV568 -> &DOC -> &XDOCM1; CPYTOIMPF SGPOST1 &MBR1 -> &XDOCM1, MBROPT(*ADD), RCDDLM(*CRLF), DTAFMT(*FIXED). 11. &OPT# = 37, &TYP = 'CSV'; CALL DEV568 -> &DOC -> &XDOCMT; CPYTOIMPF WORKFILE &MBR1 -> &XDOCMT, STMFCODPAG(*PCASCII), RCDDLM(*LF), DTAFMT(*FIXED). 12. MONMSG MSGID(CPF2817) EXEC(GOTO END) -- "No records in file" skips the e-mail. 13. MENU55 option 0200 -> &MSGTAR (message target); MENU55 option 0214 -> &ATTTAR (attachment target). 14. &MSGFIL = &XDOCM1; &ATTFIL = &XDOCMT; &ATTTYP = 'CSV'; CALL SMLFTPC1 PARM(&MSGFIL &MSGTAR &ATTTYP &ATTFIL &ATTTAR). 15. END: DLTOVR FILE(*ALL); ZAPMBR SGPOST1 &MBR1; (ZAPMBR WORKFILE &MBR1 -- commented out, 301224); ZAPMBR WRKDBT &MBR1. |
| Outputs | One CSV stream file (per course), one message stream file; one e-mail delivery (if records exist); cleanup of overrides and two work members |
| Programs Called | MBRGET, ADDMBR, ZAPMBR (staged); SEN532, DEV567, DEV584, DEV568, MENU55, SMLFTPC1 (all Not found -- see Appendix A) |
| Error Conditions | The only explicit guard is MONMSG CPF2817 (no records -> skip e-mail). No MONITOR/BEGMON around the CALLs: if SEN532, SEN531, a DEV helper, or SMLFTPC1 terminates abnormally, the remaining statements (including the END cleanup) do not run. Detailed failure behaviour of the unstaged programs is Unable to determine from source code. |

### 3.6 SEN531 -- Per-Course CSV Writer

| Field | Description |
|---|---|
| Function Name | SEN531 (GETDTA subroutine) |
| Description | Scans the per-run WRKDBT member course by course and writes the CSV rows (title, header, one row per qualifying course, total) to the per-run WORKFILE member |
| Trigger | Called by SEN531JQ after SEN532 (and after the WRKDB1 query file is opened) |
| Inputs | WRPYM, WPRVYM (received, not referenced in the staged C-spec), WLRPYM (the derived month shown in the title), WTITLE (output, 80 char) |
| Processing | 1. OPEN/CHAIN 1/CLOSE MENUCTL (header/footer values only -- unlike SEN523, the store number is NOT used). 2. DATE10 -> SCDATE; DAT507 SCDATE DMY to YMD -> SYSDAT; SETON indicator 01 (not referenced further in the staged source). 3. ZRPYM = WLRPYM (the printed month); ZTITLE = MSG,2 ('Enrolment By Course For the month' + ZRPYM) for the CSV title row; WTITLE = MSG,1 ('YMS Enrolment Count By Course For the month') + ZRPYM; WTITLE is returned to SEN531JQ and used for the stream-file names and e-mail (DEV567/DEV584). 4. All per-course (Z*) and total (T*) accumulators are zeroed. 5. EXSR GETDTA: sequential READ loop on WRKDBT to end of file (no SETLL, no keyed access -- the WRKDB1 query file opened by SEN531JQ is not used by SEN531). For each record where ANY of the ten measure fields (WITAMT, WITGST, W181MT, WAINVA, W00AMT, W31AMT, W61AMT, W91AMT, W121MT, W151MT) is non-zero: (a) first qualifying record only: EXCPT ADDRC0 (title row -- ZTITLE + ZRPYM; no store number); EXCPT ADDRC2 (column header row); set indicator 10. (b) ZGBNUM = WCLNUM (course base number); ZGCNUM = WSNUMB (course number); CHAIN SGMCCT by ZGCNUM; if found ZGCSNM = SGCSNM and ZGCDSC = SGCDSC (course short name and description); if not found both columns are written blank. (c) Field mapping: Last Mth = WITGST, New Enrolment = WAINVA, Withdrawl = W00AMT, Graduation/Completion = W31AMT, Transfer In = W61AMT, Transfer Out = W91AMT, Conversion In = W121MT, Conversion Out = W151MT, Last Yr Rpt YM = W181MT, Budget = WITAMT. (d) Number Of Students = Last Mth + New Enrolment - Withdrawl - Graduation/Completion + Transfer In - Transfer Out + Conversion In - Conversion Out. (e) Three percentages (of current vs last month, vs last year, vs budget) -- each computed only if its denominator is non-zero (IFGT 0 guards); otherwise the percentage stays zero. (f) Totals accumulated; EXCPT ADDRC3 (detail row). 6. After the loop, if at least one course row was written (indicator 10): total percentages computed with the same divide-by-zero guards; EXCPT ADDTOT (total row). |
| Outputs | WORKFILE per-run member: 512-byte fixed CSV rows (title, header, detail rows, total row) and the WTITLE string |
| Programs Called | DATE10, DAT507 |
| Error Conditions | No MONITOR/BEGMON and no message handling in SEN531; if WRKDBT or WORKFILE access fails, the job ends abnormally and the SEN531JQ cleanup is skipped. The behaviour is Unable to determine from source code beyond that. |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (SEN530CL) | Drive selection, resolve job queue, submit job, notify | User selection from SEN530 | One SEN531JQ job on the menu-configured queue; MSGJOBQ message | SEN530, MENU16, MSGJOBQ |
| Screen Initialiser (SEN530 mainline + INIT) | Screen header, user context, system date values, month cap, email check | User profile, system clock, employee master (via SGM670) | Title, date, year-month, next-month cap, email gate result for SCRN1 | MENUCTL, MENUPRF, *USRID, SGM670, DATGET, DATCHG, DAT508, DAT507 |
| Email Gate (SEN530 + SGM670) | Block acceptance for users without an employee-master email address | Logged-on user profile | ERR,8 + redisplay until an email address exists | SGM670 |
| Month Validator | Check report month blank/valid/in-range/not-over-cap | WREPYM | Error message + highlight, or pass | SGM525, DAT506, DAT507 |
| Schedule Validator | Check run-at date/time pairing, calendar validity, range, not past | WWRUND, WRUNTM | Error message + highlight, or pass | DAT505, IDATE, DAT506, DATCHG |
| Job Submitter (SEN530CL) | SBMJOB SEN531JQ scheduled or immediate | Validated selection | Background job | MENU16 (queue name) |
| Work-Member Manager (SEN531JQ) | Unique member name; add + override WRKDBT/SGPOST1/WORKFILE; open/close WRKDB1 query file; remove overrides + members at end | MBRGET result | Isolated per-run members | MBRGET, ADDMBR, ZAPMBR, OPNQRYF |
| Month Deriver (SEN532 -- Not found) | Derive previous and lower report months | Report month | Two derived months + (indirectly) the printed month | Unable to determine from source code |
| CSV Writer (SEN531) | Scan WRKDBT; resolve course names; compute counts/percentages; write CSV rows | Per-run WRKDBT member, derived month | Per-run WORKFILE member; title string | SGMCCT, MENUCTL, DATE10, DAT507 |
| Stream-File Builder (SEN531JQ + DEV567/DEV584/DEV568 -- Not found) | Build CSV and message stream files from per-run members | WORKFILE/SGPOST1 members, title | CSV stream file (PC-ASCII, LF), message stream file (CRLF) | Unable to determine from source code |
| E-Mail Delivery (SMLFTPC1 -- Not found) | FTP/e-mail the CSV attachment to the configured targets | Message file, targets from MENU55 200/214, attachment file | E-mail with CSV attachment | Unable to determine from source code |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects Enrolment/Budget Download By Course from the menu. SEN530CL calls SEN530
   with the selection parameters pre-initialised (month zero, no run-at date).
2. SEN530 opens the MENUCTL system control record for the screen header, chains the user
   preference record (MENUPRF) for the logged-on user profile (the resulting user number is
   retrieved but not used further in the staged source), and initialises the screen title
   "School Enrolment/Budget Download By Course", the system date, the system year-month, and
   the next-month cap (system month + 1, with year rollover -- ACTIVE in this module).
3. The email check (SGM670) runs: if the user has no email address in the employee master,
   ERR,8 is staged for display and the screen will loop on every return (the selection can
   never be accepted).
4. SCRN1 is displayed. The user enters the Report Month (YYYYMM) and optionally a Run at
   Date (DD/MM/YYYY) and Run at Time (HH:MM:SS).
5. On each screen return the system validates (in order): email address present (if not,
   ERR,8 and loop); month not blank; month is a valid year-month; month within allowed year
   range; month at most one month after the system month; run-at date/time pairing; run-at
   date valid and in year range; run-at date not before today; run-at time valid and not
   already past when today.
   - Any failure: the relevant error message is shown and the offending field highlighted
     (the email failure has no field highlight); the screen is redisplayed.
6. **Cmd01 (Return):** the selection is abandoned (CANCOD = 'KA'); SEN530CL ends without
   submitting anything.
7. **Cmd07 (Accept Selections), all validations passed:** SEN530 returns CANCOD = 'OK'.
8. SEN530CL looks up the target job queue name from menu option value 8228 (MENU16),
   converts the numeric month to character form, then submits ONE background job:
   - Run-at date given: SBMJOB SEN531JQ scheduled at the entered date and time.
   - No run-at date: SBMJOB SEN531JQ immediately.
9. SEN530CL sends the job queue notification (MSGJOBQ, identifier "SEN531JQ") and ends.
10. The background job SEN531JQ obtains a unique member name (MBRGET) and creates/overrides
    per-run members for WRKDBT (shared), SGPOST1, and WORKFILE, and opens the WRKDB1 query
    file over the WRKDBT member. It calls SEN532 (derive the previous and lower report
    months), then SEN531, which scans the per-run WRKDBT member and writes the CSV rows
    (title, header, one row per course with any movement, total) to the per-run WORKFILE
    member, resolving each course name/description from the course master (SGMCCT). The
    WRKDB1 query file is then closed (it is not used by SEN531).
11. SEN531JQ builds the CSV stream file (PC-ASCII, LF-delimited) and the message stream
    file (CRLF-delimited). If no records were produced (CPF2817), the e-mail step is
    skipped entirely.
12. If data exists: SEN531JQ looks up the e-mail message target (MENU55 option 200) and
    attachment target (MENU55 option 214) and calls SMLFTPC1 to deliver the e-mail with the
    CSV attachment.
13. SEN531JQ removes all file overrides and deletes the WRKDBT and SGPOST1 per-run members.
    The WORKFILE member removal is currently commented out (modification 301224).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Enrolment Budget Download By Course from menu] --> B[SEN530CL calls SEN530 selection screen SCRN1]
    B --> C[SGM670 checks user has email address in employee master]
    C --> D[Enter Report Month, optional Run at Date and Time]
    D --> E{Cmd01 Return pressed}
    E -- yes --> F[CANCOD = KA, controller ends, no job submitted]
    E -- no --> G{User has email address}
    G -- no --> D
    G -- yes --> H{Month valid: not blank, valid YYYYMM, in year range, at most one month ahead}
    H -- no --> D
    H -- yes --> I{Run at Date and Time valid when provided}
    I -- no --> D
    I -- yes --> J{Cmd07 Accept pressed}
    J -- no --> D
    J -- yes --> K[SEN530CL looks up job queue name from menu option 8228 via MENU16]
    K --> L{Run at Date provided}
    L -- yes --> M[SBMJOB SEN531JQ scheduled at entered date and time]
    L -- no --> N[SBMJOB SEN531JQ runs immediately on job queue]
    M --> O[MSGJOBQ notification SEN531JQ]
    N --> O
    O --> P[Batch SEN531JQ creates per-run work members WRKDBT SGPOST1 WORKFILE and opens query file WRKDB1]
    P --> Q[CALL SEN532 to derive previous and lower report months]
    Q --> R[CALL SEN531 to scan WRKDBT and write per-course CSV rows to WORKFILE]
    R --> S[DEV567 DEV584 DEV568 build CSV and message stream files]
    S --> T{Any records produced}
    T -- no --> X[CPF2817 detected, skip email, go to cleanup]
    T -- yes --> U[MENU55 option 200 and 214 give email targets]
    U --> V[SMLFTPC1 FTPs CSV attachment to configured email]
    V --> X
    X --> Y[DLTOVR all, ZAPMBR WRKDBT and SGPOST1, job ends]
```

---

## 6. Decision Logic

### 6.1 Month Validation Order (SCRN1)

| Step | Condition | Action on Failure |
|---|---|---|
| 0 | QDWNYN IFNE 'Y' (user has no email address in the employee master -- checked once at startup via SGM670) | ERR,8 "You do not have email address in employee master." -- no field highlight; screen loops back; selection can never be accepted (BR-006) |
| 1 | WREPYM = 0 (blank) | ERR,1 "Report month must not be blank !"; month highlighted (indicator 23); loop back |
| 2 | Month does not form a real calendar month (built as first-day-of-month via DAT507 YMD to DMY, checked by SGM525) | ERR,2 "Report month must be in YYYYMM format."; month highlighted; loop back |
| 3 | Month outside allowed year range (DAT506) | DAT506's own error message copied to ERROR; month highlighted; loop back |
| 4 | WREPYM greater than WNXTYM -- the "system month + 1" cap (ACTIVE in this module; WNXTYM computed at startup with +88 year rollover when the month part reaches 13) | ERR,3 "Report month must be <= system month + 1 Month."; month highlighted; loop back |

### 6.2 Schedule (Run-at Date / Time) Decision Tree

| Step | Condition | Action on Failure |
|---|---|---|
| 1 | Run-at date = 0 AND run-at time = 0 | No error -- schedule validation skipped entirely (immediate run) |
| 2 | Run-at date = 0 but time not 0 | ERR,4 "Invalid Run at Date entered."; date highlighted |
| 3 | Run-at date given: built via DAT505 (entry + century) and checked by IDATE | ERR,4 "Invalid Run at Date entered."; date highlighted |
| 4 | Run-at date outside year range (DAT506) | Validator message to ERROR; date highlighted |
| 5 | Run-at date century less than system century, OR same century and date before today (DATCHG SYS to YMD of both) | ERR,5 "Run at Date cannot be before Current Date."; date highlighted |
| 6 | Run-at time = 0 while a date was given | ERR,6 "Run at Time can only be 0 if the Run at Date is blank."; time highlighted |
| 7 | Run-at time less than 000001 or greater than 235959 | ERR,7 "Invalid Run at Time entered."; time highlighted |
| 8 | XMINUT (= WRUNTM DIV 100) above 59 | ERR,7; time highlighted |
| 9 | XSECND (= copy of whole WRUNTM) above 59 | ERR,7; time highlighted |
| 10 | Run-at date is today (same century and date as system) AND time earlier than current system time (TIME QTIME) | ERR,7; time highlighted |

> **Source note on steps 8-9:** the source lines are `WRUNTM DIV 100 -> XMINUT` and
> `Z-ADD WRUNTM XSECND` -- there is no MOD (remainder) operation in the staged code. Literally
> read, XMINUT holds the hour-minute part and XSECND holds the whole 6-digit time, so the two
> `IFGT 59` tests would reject any run-at time other than 000001-000059 (00:00:01-00:00:59).
> The intended behaviour (minutes and seconds each 00-59) is evident from the variable names
> and the parallel SEN522/SEN506 sources, but whether the staged source is a defective
> truncation of the original JDA check is Unable to determine from source code. This pattern is
> identical in SEN522 and SEN506 (see those modules' documentation).

### 6.3 Job Submission (SEN530CL)

| Condition | Action |
|---|---|
| CANCOD = 'KA' (Cmd01 in SEN530) | GOTO END -- no job, no notification |
| CANCOD = 'OK' AND run-at date not zero | SBMJOB SEN531JQ on queue from MENU16(8228) with SCDDATE/SCDTIME converted from the entered numeric date/time; then MSGJOBQ |
| CANCOD = 'OK' AND run-at date zero | Branch to SCREEN1: SBMJOB SEN531JQ on the same queue with no schedule (immediate); then MSGJOBQ |

### 6.4 Batch Routing (SEN531JQ)

| Step | Program | Condition |
|---|---|---|
| Work members | MBRGET, ADDMBR/OVRDBF WRKDBT + SGPOST1 + WORKFILE | Always (at job start) |
| Query file | OPNQRYF WRKDB1 over WRKDBT (key WSTELH + WCLNUM) | Always (at job start, before SEN531); closed after SEN531 -- not used by any staged program |
| Month derivation | SEN532 (Not found) | Always |
| CSV write | SEN531 | Always (single extract type; no option flags) |
| Stream files | DEV567, DEV584, DEV568 (Not found) + 2 x CPYTOIMPF | Always |
| E-mail | MENU55 (200, 214) + SMLFTPC1 (Not found) | Only if records produced (CPF2817 not raised) |
| Cleanup | DLTOVR FILE(*ALL), ZAPMBR SGPOST1 + WRKDBT (WORKFILE ZAPMBR commented out) | Always (unless an earlier abnormal end) |

### 6.5 Writer Row Logic (SEN531)

| Condition | Action |
|---|---|
| WRKDBT record where ALL ten measure fields are zero | Record skipped -- no CSV row |
| First qualifying record encountered | Title row (ADDRC0) and column header row (ADDRC2) written once; indicator 10 set |
| Any qualifying record | Course identity set from WCLNUM (Base#) and WSNUMB (Course#); course name/description resolved by CHAIN SGMCCT on WSNUMB (blank if no course match); counts and the three percentages computed (with divide-by-zero guards); detail row (ADDRC3) written; totals accumulated |
| End of WRKDBT with at least one course row written | Total percentages computed (with divide-by-zero guards); total row (ADDTOT) written |
| End of WRKDBT with no qualifying record | No title, no header, no detail, no total row; the per-run WORKFILE member stays empty and the e-mail is skipped by the CPF2817 guard in SEN531JQ |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Initialisation | Program start from SEN530CL | MENUCTL/MENUPRF chains complete; INIT runs (title, date, month cap); SGM670 email check runs; SCRN1 first display |
| SCRN1 input | Each EXFMT return | Validation loop; redisplay with highlights on any failure; ERR,8 loop for users without an email address |
| SCRN1 cancelled | Cmd01 (KA) at any point | CANCOD = 'KA'; SEN530 ends; SEN530CL ends; no job |
| SCRN1 accepted | Cmd07 (KG) with all validations passed (including the email gate) | CANCOD = 'OK'; SEN530 ends |
| Job submitted (scheduled) | SEN530CL with run-at date not zero | SEN531JQ queued on the menu-configured job queue, starts at the entered date and time |
| Job submitted (immediate) | SEN530CL with run-at date zero | SEN531JQ queued on the menu-configured job queue, starts when the queue runs it |
| Batch: work members created | SEN531JQ start | WRKDBT/SGPOST1/WORKFILE overridden to per-run members; WRKDB1 query file open |
| Batch: extracting | SEN532 then SEN531 called | CSV rows written to the per-run WORKFILE member; WRKDB1 closed after SEN531 |
| Batch: no data | CPF2817 raised | E-mail skipped; go to cleanup |
| Batch: data present | MENU55 targets resolved | E-mail delivered via SMLFTPC1; go to cleanup |
| Batch complete | DLTOVR + ZAPMBR executed | Job ends; overrides cleared; WRKDBT and SGPOST1 members removed (WORKFILE member retained) |

---

## 8. Business Rules

The full Business Rules content below is embedded from `SEN530-Business-Rules-Wiki.md`
(section 4). All 23 rules are reproduced in full.

### BR-001: No Program-Level Authentication in the Staged Entry Point

**Rule:** The staged controller (SEN530CL) and main program (SEN530) contain no SGM580 school
user authentication call and no GETUSR group check. Access control is enforced by the calling
menu and by IBM i object authority.

**Business Impact:**
- Any user profile who can reach the menu option and has execute authority on SEN530CL can
  open the module.
- There is no minimum access level check and no school user registration requirement inside
  this module; the email-address gate (BR-006) is the only user-level check.

**Source:** SEN530CL (no SGM580/GETUSR call anywhere in the 60 lines); SEN530 (no auth calls
in F-spec or C-spec).

---

### BR-002: Report Month Is Mandatory

**Rule:** The Report Month (year-month) field must not be zero (blank) when the user tries to
accept the selection.

**Business Impact:**
- Fail: "Report month must not be blank !" is shown and the month field is highlighted.

**Source:** SEN530 lines 70-74 (WREPYM IFEQ *ZERO -> ERR,1, indicator 23, GOTO START).

---

### BR-003: Report Month Must Be a Valid Year-Month

**Rule:** The entered month must represent a real calendar month in year-month format. The
system builds a full date (first day of the month) and validates it with the shared date
validity check.

**Business Impact:**
- Fail: "Report month must be in YYYYMM format." is shown and the month field is highlighted.

**Source:** SEN530 lines 75-97 (WREPYM -> XYYMM YMD, DAT507 YMD->DMY, SGM525 validity check ->
ERR,2, indicator 23).

---

### BR-004: Report Month Must Be Within the Allowed Year Range

**Rule:** The entered month must fall within the year range accepted by the shared year range
validator (DAT506). If it fails, the validator's own error message is displayed.

**Business Impact:**
- Fail: The error message produced by the shared validator is shown verbatim and the month
  field is highlighted.

**Source:** SEN530 lines 99-107 (CALL DAT506 with ZYYMM; ERRFDT 'Y' -> indicator 23, GOTO
START; ERROR text comes back from DAT506).

---

### BR-005: Report Month Must Be At Most One Month After the System Month

**Rule:** The report month must be less than or equal to the system month plus one month. The
cap value is computed at startup: system year-month + 1, with a year-rollover adjustment (if
the month part reaches 13, 88 is added, turning e.g. 202613 into 202701).

**Business Impact:**
- The user may request the current month or the next month; any earlier month is also allowed
  (down to the DAT506 year range). A month more than one month ahead is refused.
- Fail: "Report month must be <= system month + 1 Month." is shown and the month field is
  highlighted.
- Note: unlike the by-School companion module (SEN522), where this check is defective in the
  staged source (the cap variable is never computed), this module's implementation is
  complete and works as intended.

**Source:** SEN530 lines 270-277 (Z-ADD 0 WNXTYM; WSYSYM ADD 1 WNXTYM; TTYM = WNXTYM; TTMM =
month part; WMM IFGE 13 -> ADD 88 WNXTYM -- all ACTIVE); SEN530 line 109 (WREPYM IFGT WNXTYM
-> ERR,3). ERR,3 defined at line 285.

---

### BR-006: The User Must Have an Email Address in the Employee Master

**Rule:** Before the first display, the program calls the shared email-check program (SGM670)
to test whether the user has an email address in the employee master. If the result is not
'Y', the error "You do not have email address in employee master." is placed in the error
area, and on EVERY subsequent screen return the same message is shown and the screen loops
back -- the selection can never be accepted by a user without an email address.

**Business Impact:**
- Users without an email address in the employee master CANNOT use this module at all. This
  is a hard gate (the module e-mails its output, so a reachable email is required).
- This gate is ACTIVE in this module. The by-School companion module (SEN522) has the same
  gate commented out, so the two modules differ in this respect.

**Source:** SEN530 lines 44-50 (MOVE *BLANKS QDWNYN; CALL 'SGM670' PARM(QDWNYN); IFNE 'Y' ->
MOVEL ERR,8 to ERROR -- all ACTIVE at startup) and lines 64-67 (per-return: QDWNYN IFNE 'Y'
-> MOVEL ERR,8 ERROR; GOTO START). ERR,8 defined at line 290.

---

### BR-007: Run-at Date and Run-at Time Are Pairs

**Rule:** The Run at Date and Run at Time fields are both optional, but if one is given the
other must be given too. A run-at time with a blank run-at date, or a run-at date with a zero
run-at time, is refused.

**Business Impact:**
- Fail (time given, date blank): "Run at Time can only be 0 if the Run at Date is blank."
- Fail (date given, time zero): "Invalid Run at Date entered."
- Both fields blank: the job runs immediately (no scheduling).

**Source:** SEN530 lines 118-131 (WWRUND=0 AND WRUNTM=0 -> SKIP; WWRUND=0 with time -> ERR,4
path) and lines 187-191 (WRUNTM=0 -> ERR,6).

---

### BR-008: Run-at Date Must Be a Valid Calendar Date

**Rule:** The entered run-at date (DD/MM/YYYY) must expand to a real calendar date. The system
builds the 8-digit date from the entered day-month-year and century, then checks it with the
shared date validity utility.

**Business Impact:**
- Fail: "Invalid Run at Date entered." is shown and the date field is highlighted.

**Source:** SEN530 lines 133-147 (DAT505 builds WRUNDT, IDATE validates -> ERR,4, indicator
31).

---

### BR-009: Run-at Date Must Be Within the Allowed Year Range

**Rule:** The run-at date must fall within the year range accepted by the shared year range
validator (DAT506).

**Business Impact:**
- Fail: The validator's error message is displayed verbatim and the date field is
  highlighted.

**Source:** SEN530 lines 151-159 (CALL DAT506 with WWRUND; XERROR 'Y' -> ERRMSG into ERROR,
indicator 31).

---

### BR-010: Run-at Date Cannot Be Before the Current Date

**Rule:** The run-at date must not be earlier than today. A scheduled run in the past is
refused.

**Business Impact:**
- Fail: "Run at Date cannot be before Current Date." is shown and the date field is
  highlighted.

**Source:** SEN530 lines 161-183 (SCHCEN/SCHDAT from DATCHG; comparison against XCENT/XDATE
-> ERR,5, indicator 31).

---

### BR-011: Run-at Time Must Be a Valid, Not-Yet-Passed Time

**Rule:** The run-at time must be a whole value between 000001 and 235959 (hours, minutes,
seconds each valid). If the run-at date is today, the run-at time must also be later than the
current system time.

**Business Impact:**
- Fail (zero time with a date given): "Run at Time can only be 0 if the Run at Date is
  blank."
- Fail (out of range, or minutes or seconds above 59, or same-day time already past):
  "Invalid Run at Time entered."

**Source:** SEN530 lines 187-222 (WRUNTM range 0-235959; XMINUT = WRUNTM DIV 100 and XSECND
= copy of whole WRUNTM each checked IFGT 59 -- see the source note in section 6.2;
same-day check WRUNTM ANDLT QTIME -> ERR,6/ERR,7, indicator 32).

**Source note (time decomposition):** the staged code has no MOD (remainder) operation:
XMINUT receives `WRUNTM DIV 100` (the hour-minute part) and XSECND receives a copy of the
whole 6-digit time. Literally read, the two `IFGT 59` tests reject any run-at time other
than 000001-000059 (00:00:01-00:00:59). The intended behaviour is evident from the variable
names and message text ("hours, minutes, seconds each valid"); the identical pattern exists
in SEN522 and SEN506. Whether the staged source is a truncation of the original JDA check is
Unable to determine from source code.

---

### BR-012: A Single Background Job Produces the Whole Extract

**Rule:** The controller submits exactly one background job (SEN531JQ) for a given request.
There are no option flags: the job always performs the full by-course enrolment/budget
extract for the report month and then assembles and e-mails the CSV.

**Business Impact:**
- The user sees a single job name (SEN531JQ) in the job queue, and the output is always the
  complete by-course report for the month.

**Source:** SEN530CL lines 43-58 (SBMJOB CALL PGM(SEN531JQ) PARM(&REPYMC)); SEN531JQ line 10
(single report-month parameter, no option parameters).

---

### BR-013: Per-Run Work Members Are Created and Overridden, Then Cleaned Up

**Rule:** At the start of the job, a unique member name is obtained (MBRGET) and per-run
members are added and file-overridden for three work files: WRKDBT (shared access), SGPOST1,
and WORKFILE. In addition, a query file (WRKDB1) over WRKDBT keyed on Home Tel Number + Class
Number is opened for the writer (see BR-023). At the end, all file overrides are removed
(DLTOVR FILE(*ALL)) and the WRKDBT and SGPOST1 members are removed (ZAPMBR). The WORKFILE
member removal is currently commented out (modification 301224 "Temporary stop remove work
file WORKFILE").

**Business Impact:**
- Each run uses isolated work-file members so concurrent jobs do not overwrite each other.
- Because the WORKFILE member removal is disabled, WORKFILE members accumulate over time
  until the temporary stop is reversed -- a storage-leak risk.

**Source:** SEN531JQ lines 44-56 (MBRGET, ADDMBR + OVRDBF for WRKDBT/SGPOST1/WORKFILE,
OPNQRYF WRKDB1); lines 121-124 (DLTOVR FILE(*ALL); ZAPMBR SGPOST1; ZAPMBR WORKFILE
commented out; ZAPMBR WRKDBT).

---

### BR-014: Derived Months Are Computed by an Unstaged Program

**Rule:** Before the extract runs, the job calls SEN532 passing the report month, which
returns two derived month values (a previous month and a lower/report month). The derived
lower/report month is the month shown in the CSV title. SEN532 is not staged, so the exact
derivation of these two values is Unable to determine from source code.

**Business Impact:**
- The month label on the CSV ("YMS Enrolment Count By Course For the Month <YM>") reflects a
  derived month, not necessarily the month the user entered. The precise relationship is
  Unable to determine from source code.

**Source:** SEN531JQ line 54 (CALL SEN532 PARM(&RPYM &PRVYM &LRPYM)); SEN531 lines 51-57
(ZRPYM = WLRPYM; WTITLE = MSG,1 + ZRPYM). SEN532 not staged.

---

### BR-015: Courses With No Movement Are Skipped; A Total Row Is Written Only If Data Exists

**Rule:** The writer (SEN531) scans the per-run WRKDBT work file record by record. A record
is written as a course row only if at least one of its ten movement/measure fields is
non-zero; records where all ten are zero are skipped. The title row and column-header row are
written once before the first qualifying course row. A total row is written only if at least
one course row was written.

**Business Impact:**
- Courses with no enrolment movement for the period do not appear in the CSV.
- If no course qualifies, the CSV contains no rows and no total row (see BR-016 for the
  no-data e-mail guard).

**Source:** SEN531 lines 97-184 (READ WRKDBT loop; IF any of WITAMT/WITGST/W181MT/WAINVA/
W00AMT/W31AMT/W61AMT/W91AMT/W121MT/W151MT not 0 -> write row); lines 111-115 (first-time
writes ADDRC0 title + ADDRC2 header); lines 187-210 (IF *IN10 -> EXCPT ADDTOT).

---

### BR-016: No E-Mail Is Sent When There Is No Data

**Rule:** After the CSV and message stream files are copied, the job checks for the message
ID CPF2817 ("No records in file"). If it occurs, the job jumps to its end and skips the
e-mail delivery entirely, proceeding straight to cleanup.

**Business Impact:**
- When the extract produces no records, no e-mail is sent; the run simply ends after cleanup.

**Source:** SEN531JQ line 92 (MONMSG MSGID(CPF2817) EXEC(GOTO CMDLBL(END))).

---

### BR-017: The E-Mailed CSV Is Sent via FTP to a Configured Recipient

**Rule:** The job copies the per-run WORKFILE member to a stream file as a PC-ASCII,
LF-delimited fixed-length CSV, and copies the SGPOST1 member to a stream file as a CRLF
message file. It then looks up two target values from the menu system (option 200 for the
message target, option 214 for the attachment target) via MENU55, and calls SMLFTPC1 to FTP
the CSV attachment to the configured e-mail destination. The menu comment says "option# 200 &
201" but the code reads 0200 and 0214.

**Business Impact:**
- The e-mail recipient/targets are menu configuration values, not source constants.
- SMLFTPC1, the MENU55 targets' meaning, and the exact e-mail mechanics are Unable to
  determine from source code (SMLFTPC1 and the target semantics are not staged).

**Source:** SEN531JQ lines 88-119 (CPYTOIMPF WORKFILE -> CSV stream file; MENU55 0200 ->
&MSGTAR; MENU55 0214 -> &ATTTAR; CALL SMLFTPC1 PARM(&MSGFIL &MSGTAR &ATTTYP &ATTFIL
&ATTTAR)).

---

### BR-018: The Course Identity Is Resolved From the Course Master

**Rule:** For each qualifying WRKDBT record, the course number (held in the WRKDBT Student
Number field, WSNUMB) is chained to the SGMCCT course master; if a matching course record
exists, its course short name (SGCSNM) and course description (SGCDSC) are placed in the CSV
"Course" and "Description" columns. The course base number is taken from the WRKDBT Class
Number field (WCLNUM) and shown in the "Base#" column. If no course match exists, the course
and description columns are left blank.

**Business Impact:**
- The human-readable course name and description in the CSV depend on the course master. A
  course number not present in the course master produces blank Course and Description
  columns (the Base# is still shown).
- Note: in this by-course module the WRKDBT fields WCLNUM and WSNUMB are repurposed to carry
  Base# and Course# respectively (their staged "debtor trx" meanings do not apply here).

**Source:** SEN531 lines 117-123 (ZGBNUM = WCLNUM; ZGCNUM = WSNUMB; CHAIN SGMCCT 91; N91:
MOVEL SGCSNM/SGCDSC to ZGCSNM/ZGCDSC); O-spec ADDRC3 (ZGCSNM at col 9, ZGCDSC at col 58,
ZGBNUMP at col 69).

---

### BR-019: Per-Course Counts and Percentages Are Computed With Divide-by-Zero Guards

**Rule:** For each course, the current "Number Of Students" is computed as: last month's
count + new enrolment - withdrawal - graduation/completion + transfer in - transfer out +
conversion in - conversion out. Three percentages are then computed against last month, last
year (same report month), and budget. Each percentage is computed only when its denominator
is non-zero (guard: IFGT 0); if the denominator is zero, the percentage stays zero.

**Business Impact:**
- A course with a zero last-month count, zero last-year count, or zero budget shows 0 in the
  corresponding percentage column rather than an error or a spurious figure.

**Source:** SEN531 lines 140-147 (ZRPACT = ZLACT + ZNWRJ - ZTRM - ZGDCM + ZTFRI - ZTFRO +
ZCOVI - ZCOVO); lines 152-167 (IFGT 0 guards for ZRPPCT/ZLYPCT/ZBGPCT); total-row guards
lines 190-207 (IFGT 0).

---

### BR-020: A Job Queue Message Announces Completion

**Rule:** After submitting the background job, the controller sends a job queue notification
message identifying the job as "SEN531JQ" via the shared message utility (MSGJOBQ).

**Business Impact:**
- The user receives a notification on their job queue when the download job completes.

**Source:** SEN530CL line 49 and line 57 (CALL MSGJOBQ 'SEN531JQ ').

---

### BR-021: The Job Queue Name Comes from the Menu System

**Rule:** The background job is submitted to a job queue whose name is looked up at runtime
from the menu system using option value 8228 (via the MENU16 utility). The queue name is not
hardcoded in this module.

**Business Impact:**
- Changing the target job queue is a menu configuration change, not a source change. If the
  menu option value 8228 is missing or empty, the job queue resolution behaviour depends on
  MENU16 -- Unable to determine from source code.

**Source:** SEN530CL lines 36-40 (CHGVAR &CTLQS VALUE(8228); CALL MENU16; &RUNQ = &CTLQAL).

---

### BR-022: Scheduled vs Immediate Submission

**Rule:** If a run-at date was entered, the job is submitted scheduled at that date and time
(SCDDATE/SCDTIME converted to character form). If no run-at date was entered, the controller
branches to an immediate submission with no schedule.

**Business Impact:**
- Scheduled runs do not start until the given date and time; the user can log off immediately
  after accepting.

**Source:** SEN530CL lines 43-48 (IF &XRUNDT *EQ 0 -> GOTO SCREEN1; else SBMJOB with
SCDDATE/SCDTIME) and lines 53-56 (SCREEN1: SBMJOB without schedule).

---

### BR-023: A Query File Over the Work File Is Opened but Not Used by the Staged Writer

**Rule:** The background job opens a query file (WRKDB1) over the per-run WRKDBT member with
a key of Home Tel Number + Class Number (WSTELH + WCLNUM) before calling the writer, and
closes it afterwards. However, the staged writer (SEN531) declares WRKDBT as a plain
sequential input file and never references the query file name in its F-spec; the query file
is therefore opened and closed but not used by any staged program in this module.

**Business Impact:**
- No observable business effect in the staged source. The query file may be a leftover from
  a keyed-read design, or it may exist to make the keyed access path available for an
  unstaged consumer -- its purpose is Unable to determine from source code.
- During job execution a temporary query file named WRKDB1 exists on the system.

**Source:** SEN531JQ lines 55-59 (OPNQRYF FILE((WRKDBT)) KEYFLD((WSTELH) (WCLNUM))
OPNID(WRKDB1); CLOF OPNID(WRKDB1) after SEN531); SEN531 line 16 (F-spec: FWRKDBT IF E
DISK -- no key, no reference to WRKDB1).

---

## 9. User Stories

The full User Stories content below is embedded from `SEN530-User-Stories.md`. All 5 stories
are reproduced in full.

### US-001 | Open the Module Directly from the Menu

**As a** school administration user who has an email address registered,
**I want to** open the Enrolment/Budget Download By Course module directly from the menu
without an extra sign-in or school user screen,
**so that** I can prepare an enrolment/budget download with a single menu selection.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I have a user profile that can reach the Enrolment/Budget Download By Course menu
  option and I have an email address in the employee master, when I select the menu option,
  then the selection screen opens immediately -- no authentication screen, no access-level
  prompt.
- Given I have no authority to run the module program, when I select the menu option, then
  access is denied by the menu or by IBM i object authority (the module source performs no
  check of its own).
- Given I have NO email address in the employee master, when I press Cmd07 to accept any
  selection, then the system shows "You do not have email address in employee master." and
  redisplay the screen -- the selection can never be accepted; the only exit is Cmd01
  (Return).

**Business Rules Covered:** BR-001 (no program-level authentication in staged entry point),
BR-006 (email-address gate, ACTIVE)

#### User Interface

**Screen:** Enrolment/Budget Download By Course selection screen (green-screen title:
'School Enrolment/Budget Download By Course', DDS record format: SCRN1). The screen opens
with a blank report month and blank run-at date/time. Cmd01 returns to the menu; Cmd07
accepts the selections.

---

### US-002 | Choose a Valid Report Month

**As a** school administration user,
**I want to** enter the month whose enrolment/budget data I want downloaded, and have the
system reject impossible months before I submit,
**so that** I never queue a job for a month that cannot produce data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Report Month blank and press Enter, when the screen validates, then the
  system shows "Report month must not be blank !" and highlights the month field.
- Given I enter a value that is not a real month (for example 202613), when the screen
  validates, then the system shows "Report month must be in YYYYMM format."
- Given I enter a month outside the allowed year range, when the screen validates, then the
  system shows the range error message and highlights the month field.
- Given I enter a month more than one month after the system month (for example the month
  after next), when the screen validates, then the system shows "Report month must be <=
  system month + 1 Month." and highlights the month field.
- Given I enter a past, current, or next month within the allowed year range, when the
  screen validates, then no month error is shown.

**Business Rules Covered:** BR-002 (month mandatory), BR-003 (valid year-month), BR-004
(year range), BR-005 (month cap, system month + 1)

#### User Interface

**Screen:** SCRN1. The Report Month field (row 7) takes 6 digits in YYYYMM format. The
current system date is shown at the top right for reference. The month field is highlighted
(red reverse image) with a cursor placed on it when a month validation fails.

---

### US-003 | Schedule the Download for a Later Date and Time

**As a** school administration user,
**I want to** optionally specify a run-at date and time for the download job, with the
system checking the values are real and in the future,
**so that** I can prepare the request now and have the download run automatically later.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank, then the job is submitted to run
  immediately.
- Given I enter a Run at Date but leave the Run at Time zero, when the screen validates,
  then the system shows "Invalid Run at Date entered."
- Given I enter a Run at Time but leave the Run at Date blank, when the screen validates,
  then the system shows "Run at Time can only be 0 if the Run at Date is blank."
- Given I enter an impossible date (for example 31/02), when the screen validates, then the
  system shows "Invalid Run at Date entered."
- Given I enter a date before today, when the screen validates, then the system shows
  "Run at Date cannot be before Current Date."
- Given I enter a time with minutes or seconds above 59, when the screen validates, then the
  system shows "Invalid Run at Time entered." (Note: as staged, the minutes/seconds checks
  are anomalous and would reject most run-at times -- see BR-011 source note.)
- Given I choose today as the run-at date but a time that has already passed, when the
  screen validates, then the system shows "Invalid Run at Time entered."
- Given I enter a valid future date and time, then the background job is scheduled to start
  at that date and time.

**Business Rules Covered:** BR-007 (date/time pairing), BR-008 (valid date), BR-009 (year
range), BR-010 (not before today), BR-011 (valid, not-yet-past time), BR-022 (scheduled or
immediate submission)

#### User Interface

**Screen:** SCRN1. Run at Date (row 15, DD/MM/YYYY) and Run at Time (row 17, HH:MM:SS) are
both optional. The offending field is highlighted when its validation fails.

---

### US-004 | Have the Per-Course CSV E-Mailed to Me

**As a** school administration user,
**I want to** have the per-course enrolment/budget CSV assembled for my chosen month and
e-mailed to a configured recipient,
**so that** I receive the data without manual file handling.

**Priority:** P0 -- Must Have | **Confidence:** Medium (delivery helpers not staged)

#### Acceptance Criteria

- Given the job runs, then the per-course enrolment counts for the report month are written
  to a CSV with columns for course, course description, base number, last month's count, new
  enrolment, withdrawal, graduation/completion, transfer in/out, conversion in/out, computed
  number of students with percentage, last-year count with percentage, and budget count with
  percentage.
- Given a course's number exists in the course master, then the CSV row shows the course
  short name and course description from the course master; given it does not exist, then
  the Course and Description columns are blank (the Base# is still shown).
- Given a course has no movement for the period (all ten measure fields zero), then that
  course does not appear in the CSV.
- Given at least one course qualifies, then a total row is written at the end of the CSV.
- Given no course qualifies (no records produced), then no e-mail is sent and the job ends
  after cleanup.
- Given records are produced, then the CSV is e-mailed as an attachment to a recipient
  resolved from menu configuration. The exact e-mail mechanics are Unable to determine from
  source code (the delivery helpers are not staged).

**Business Rules Covered:** BR-012 (single background job), BR-013 (per-run work members),
BR-014 (month derivation), BR-015 (skip zero courses + total row), BR-016 (no e-mail when
no data), BR-017 (CSV e-mailed via configured target), BR-018 (course identity from course
master), BR-019 (counts and percentages with divide guards), BR-023 (unused query file
observation)

#### User Interface

No screen is shown while the job runs. The user returns to the menu after pressing Cmd07.
The CSV arrives as an e-mail attachment.

---

### US-005 | Be Told When the Job Finishes

**As a** school administration user,
**I want to** receive a job queue message when the background download job completes,
**so that** I know the download has finished and whether the e-mail was expected.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 with a valid selection, then ONE background job (named SEN531JQ) is
  submitted.
- Given the job is submitted, then a job queue notification message identifying the job as
  "SEN531JQ" is sent for me when the job completes.
- Given the target job queue name is maintained in the menu system, then the job is placed
  on that queue without any change to this module.

**Business Rules Covered:** BR-020 (completion notification), BR-021 (job queue from menu
option 8228), BR-022 (scheduled or immediate submission)

#### User Interface

No screen is shown while the job runs. The user returns to the menu after pressing Cmd07.
The completion message arrives on the user's job queue.

---

## 9A. Embedded ERD (Business View)

The full ERD content below is embedded from `SEN530-ERD.md`. It is reproduced in full:
Entity Overview, the Figure 4 mermaid erDiagram, all Entity Definitions, Relationship
Descriptions, and Key Design Notes.

> **Module:** Enrolment/Budget Download By Course (SEN530CL / SEN530 / SEN531JQ / SEN531)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SEN530FM (DSPF), MENUCTL, MENUPRF, SGMCCT, WRKDBT, WRKDB1 (query file), WORKFILE (not staged as PF), SGPOST1 (not staged)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

The interactive part of this module touches only control/preference files. The business data
flow lives in the background job: per-course enrolment counts are read from a per-run work
file member, course names are resolved from the course master, and CSV rows are written to a
second per-run work file member that is e-mailed.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| System User (IBM i user profile) | *USRID (pseudo file) | user profile name | Identity of the logged-on user; used to chain User Preference |
| User Preference | MENUPRF | IBM i user profile name | Chained read-only at startup; a school user number is retrieved (not used further in staged source) |
| System Control | MENUCTL | control key 1 | Screen header and footer text for SCRN1 |
| Course | SGMCCT | Course Number (SGCNUM) | Course name/description lookup for the CSV (chained by SEN531) |
| Enrolment Count Record | WRKDBT (per-run member) | Class Number + Student Number + Student Type (WCLNUM + WSNUMB + WSTYPE, per staged definition) | Per-course enrolment movement/measure values read by SEN531 to build the CSV |
| Work File Query | WRKDB1 (OPNQRYF query file) | Home Tel Number + Class Number (WSTELH + WCLNUM) | Opened and closed by SEN531JQ around the writer call; not used by any staged program (see Key Design Notes) |
| Enrolment CSV Output | WORKFILE (per-run member) | -- (512-byte fixed records, sequential) | CSV rows written by SEN531; copied to a stream file and e-mailed |
| Download Message | SGPOST1 (per-run member) | -- (not staged) | E-mail message body; copied to a stream file; populator not staged |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE.
> Entity attribute details are limited to what the staged source proves. WRKDBT's staged
> record definition is the "School Debtor Trx" layout; this module repurposes several of
> those fields for course identity and enrolment measures (see Key Design Notes).

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_USER {
        string UserProfileName PK
    }
    USER_PREFERENCE {
        string UserProfileName PK
        string SchoolUserNumber
    }
    SYSTEM_CONTROL {
        string ControlKey PK
        string SystemNameCentred
        string ScreenTitleFooter
    }
    COURSE {
        string CourseNumber PK
        string CourseShortName
        string CourseDescription
    }
    ENROLMENT_COUNT_RECORD {
        string CourseBaseNumber
        string CourseNumber
        string BudgetStudents
        string LastMonthStudents
        string NewEnrolment
        string Withdrawal
        string GraduationCompletion
        string TransferIn
        string TransferOut
        string ConversionIn
        string ConversionOut
        string LastYearStudents
    }
    ENROLMENT_CSV_OUTPUT {
        string CsvRow512 "fixed 512-byte records"
    }
    DOWNLOAD_MESSAGE {
        string Note "SGPOST1 definition not staged"
    }
    SYSTEM_USER ||--o| USER_PREFERENCE : "has at most one preference record"
    COURSE ||--o{ ENROLMENT_COUNT_RECORD : "has zero or more count records in the per-run member"
    ENROLMENT_COUNT_RECORD }o--|| ENROLMENT_CSV_OUTPUT : "each qualifying record becomes one CSV row"
```

> **Rendering note:** The Download Message (SGPOST1) and the Work File Query (WRKDB1) have no
> provable relationship to the other entities from the staged source; the WRKDB1 query file
> is mentioned in the design notes rather than drawn as an entity.

### 9A.3 Entity Definitions

#### 9A.3.1 System User (IBM i user profile, *USRID)

**Purpose:** The IBM i pseudo file that exposes the logged-on user profile. SEN530 reads the
profile name (SDS columns 254-263) to chain the User Preference record. No business
attributes are stored here.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (SDS 254-263) | Identity of the logged-on IBM i user |

#### 9A.3.2 User Preference (MENUPRF)

**Purpose:** One preference record per IBM i user profile. SEN530 chains it by user profile
name at startup and retrieves a numeric value (5 digits) described in the source as the user
number. The staged source never uses this value after retrieval, so its business meaning in
this module is Unable to determine from source code. File definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (key) | Chain key -- the logged-on user profile |
| School User Number | Numeric 5,0 (from source usage) | Retrieved at startup; no further use visible in staged source |

#### 9A.3.3 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Opened, chained on key 1, and closed during startup
of both SEN530 (interactive) and SEN531 (batch writer). Source library: BIBASSRC/CTLSRC.
Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | (key 1) | Single control record |
| System Name Centred | Char 40 (CTLCTR) | Top-of-screen system name on SCRN1 |
| Screen Title Footer | Char 78 (CTLSCR) | Bottom-of-screen footer on SCRN1 |

#### 9A.3.4 Course (SGMCCT)

**Purpose:** The course master ("Course Master File"). SEN531 chains it on the course number
to resolve the course short name and description for the CSV. Source library:
BIBASSRC/SCSRC (staged in `_SUBPROGRAMS`). Read-only. UNIQUE key SGCNUM 6,0. Only two
fields are used by this module.

| Field | Type | Business meaning |
|---|---|---|
| Course Number | Numeric 6,0 (SGCNUM, UNIQUE key) | Course code; chain key from WRKDBT.WSNUMB |
| Course Short Name | Char 8 (SGCSNM) | Course name shown in the CSV "Course" column |
| Course Description | Char 40 (SGCDSC) | Course description shown in the CSV "Description" column |

#### 9A.3.5 Enrolment Count Record (WRKDBT, per-run member)

**Purpose:** A shared multi-member work file (staged record format RWRKDBT, "School Debtor
Trx File") used in this module as a per-run scratch file: SEN531JQ creates a per-run member
and overrides WRKDBT to it (shared access), SEN531 scans it record by record, and the member
is removed (ZAPMBR) at the end. The staged definition's field business meanings are the
"debtor trx" ones; this module REPURPOSES several of those physical fields for course
identity and enrolment measures (see mapping below). Who populates the per-run member is
Unable to determine from source code (presumed SEN532, not staged).

| Field | Type | Business meaning in this module | Staged COLHDG (original meaning) |
|---|---|---|---|
| Class Number | Numeric 8,0 (WCLNUM) | Course Base Number -- shown in the CSV "Base#" column | Class Number |
| Student Number | Numeric 8,0 (WSNUMB) | Course Number -- chain key to the course master | Student Number |
| Teacher Number | Numeric 5,0 (WCJTCH) | (not used by SEN531) | Teacher Number |
| School Number | Packed 3,0 (WTRNUM) | (not used by SEN531) | Store Number |
| Student Start Date | Numeric 8,0 (WSMCSD) | (not used by SEN531) | Student Start Date |
| Student End Date | Numeric 8,0 (WSMCED) | (not used by SEN531) | Student End Date |
| Home Tel Number | Char 20 (WSTELH) | (part of the WRKDB1 query file key; not otherwise used) | Home Tel Number |
| Office Tel Number | Char 20 (WSTELF) | (not used by SEN531) | Office Tel Number |
| Payment Item Code | Numeric 6,0 (WITEMN) | (not used by SEN531) | Payment Item Code |
| Course Base Number | Numeric 3,0 (WGBNUM) | (not used by SEN531) | Course Base Number |
| Item YYYYMM From | Numeric 6,0 (WFYYMM) | (not used by SEN531) | Item YYYYMM From |
| Item YYYYMM To | Numeric 6,0 (WTYYMM) | (not used by SEN531) | Item YYYYMM To |
| Budget No. Of Students | Packed 9,2 (WITAMT) | Budget headcount for the course | Item Amount (original meaning) |
| Last Mth No. Of Student | Packed 9,2 (WITGST) | Last month's active student count | Item GST Amount (original meaning) |
| New Enrolment | Packed 9,2 (WAINVA) | New enrolments / total intake | Term Advance Inv (original meaning) |
| Withdrawal | Packed 9,2 (W00AMT) | Withdrawals | 0-30 days (original meaning) |
| Graduation/Completion | Packed 9,2 (W31AMT) | Graduations/completions | 31-60 days (original meaning) |
| Transfer In | Packed 9,2 (W61AMT) | Transfers in | 61-90 days (original meaning) |
| Transfer Out | Packed 9,2 (W91AMT) | Transfers out | 91-120 days (original meaning) |
| Conversion In | Packed 9,2 (W121MT) | Conversions in | 121-150 days (original meaning) |
| Conversion Out | Packed 9,2 (W151MT) | Conversions out | 151-180 days (original meaning) |
| Last Yr Rpt YM Students | Packed 9,2 (W181MT) | Same-month-last-year active count | >181 days (original meaning) |
| Student Type | Char 1 (WSTYPE) | (part of the staged file key; not used by SEN531) | Student Type |

#### 9A.3.6 Work File Query (WRKDB1, OPNQRYF query file)

**Purpose:** A temporary keyed query file that SEN531JQ opens over the per-run WRKDBT member
before calling the writer (key: Home Tel Number + Class Number, i.e. WSTELH + WCLNUM), and
closes afterwards. The staged writer SEN531 declares WRKDBT as a plain sequential file and
never references WRKDB1, so the query file is opened and closed but used by no staged
program. Its purpose is Unable to determine from source code.

| Field | Type | Business meaning |
|---|---|---|
| (query file key) | WSTELH + WCLNUM | Home Tel Number + Class Number |

#### 9A.3.7 Enrolment CSV Output (WORKFILE, per-run member)

**Purpose:** The per-run output work file. SEN531 writes 512-byte fixed records to it: one
title row, one column-header row, one row per qualifying course, and one total row.
SEN531JQ copies the member to a stream file (PC-ASCII, LF-delimited) which is e-mailed as a
CSV attachment. Definition not staged as a separate PF; the layout is defined by the
O-spec of SEN531.

| Field | Type | Business meaning |
|---|---|---|
| CSV Row | Char 512 (fixed) | Quoted, comma-separated columns: Course, Description, Base#, Last Mth No. Of Student, New Enrolment, Withdrawl, Graduation/Completion, Transfer In, Transfer Out, Conversion In, Conversion Out, Number Of Students, %, Last Yr Rpt YM Students, %, Budget No. Of Students, % |

#### 9A.3.8 Download Message (SGPOST1, per-run member)

**Purpose:** Per-run work file holding the e-mail message body. SEN531JQ creates and
overrides a per-run member, copies it to a stream file (CRLF-delimited), and passes that
file to the e-mail delivery helper. Definition not staged; the populator of the member is
not in the staged source; its field layout is Unable to determine from source code.

| Field | Type | Business meaning |
|---|---|---|
| (not available) | -- | Definition SGPOST1 not found in staged source |

### 9A.4 Relationship Descriptions

All relationships in this module are application-enforced only. There are no database-level
foreign key constraints relevant to the staged source.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | System User | User Preference | *USRID -> MENUPRF | One-to-zero-or-one, read-only | Confirmed | SEN530 chains User Preference (MENUPRF) on the logged-on user profile name. If no record exists, the retrieved user number is set to zero. |
| R-002 | System Control | (selection screen / writer) | MENUCTL -> SCRN1 / SEN531 | One-to-one, read-only | Confirmed | SEN530 and SEN531 chain the single System Control record and display its centred name and footer. |
| R-003 | Course | Enrolment Count Record | SGMCCT <- WRKDBT (per-run member) | One-to-many, application-enforced (chain by course number) | Confirmed (usage) | SEN531 chains SGMCCT on each WRKDBT record's course number (WSNUMB). A course may have zero, one, or many count records in the per-run member; a missing course record leaves the Course and Description columns blank. The WRKDBT staged key (WCLNUM + WSNUMB + WSTYPE) coincides with the course identification fields here, but the chain is on WSNUMB alone. |
| R-004 | Enrolment Count Record | Enrolment CSV Output | WRKDBT -> WORKFILE (per-run member) | Many-to-one (each qualifying record produces one CSV row) | Confirmed (usage) | SEN531 writes one ADDRC3 detail row per qualifying WRKDBT record, plus shared title/header/total rows. |
| R-005 | Enrolment CSV Output | Download Message | WORKFILE <-> SGPOST1 | -- | Unable to determine | Both feed the e-mail (attachment and body) but no field-level relationship is provable from the staged source. |
| R-006 | Work File Query | Enrolment Count Record | WRKDB1 over WRKDBT (per-run member) | Query file view over the work file | Confirmed (unused) | SEN531JQ opens WRKDB1 keyed on WSTELH + WCLNUM around the SEN531 call and closes it after; no staged program performs a keyed read through it. Purpose is Unable to determine from source code. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Per-run work members isolate concurrent jobs | SEN531JQ obtains a unique member name (MBRGET) and adds/overrides WRKDBT, SGPOST1, and WORKFILE members for the duration of the job, then removes the overrides and the WRKDBT/SGPOST1 members. The WORKFILE member removal is commented out (301224 temporary stop), so WORKFILE members accumulate. |
| WRKDBT fields are repurposed | The staged WRKDBT definition is the "School Debtor Trx" layout. This module reads WCLNUM as the course Base# and WSNUMB as the course number, and reads the same physical amount fields (WITAMT, WITGST, WAINVA, W00AMT, W31AMT, W61AMT, W91AMT, W121MT, W151MT, W181MT) as enrolment measures. Migration must not assume the staged COLHDG meanings apply here. |
| No locking in the interactive part | SEN530 performs no CHAIN/READ with update on any business file; the interactive program cannot conflict with other users. |
| WRKDB1 query file unused by staged programs | The query file opened by SEN531JQ is never referenced by SEN531 (sequential READ only). It is a dead access path in the staged source; its purpose is Unable to determine from source code. |
| MENUPRF chain result unused | The retrieved 5-digit user number is not referenced anywhere else in the staged SEN530 source. |
| File definitions missing from staging | MENUPRF, WORKFILE, and SGPOST1 definitions are not staged; SGMCCT and WRKDBT definitions are staged in `_SUBPROGRAMS`. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| WRKDBT/SGPOST1 populators not staged | The per-run members are created empty by ADDMBR; who fills them (presumed SEN532) is not in the staged source. | The source data for every CSV value cannot be confirmed; migration planning requires the populator |
| WORKFILE / SGPOST1 definitions not staged | Only the SEN531 O-spec (512-byte rows) and the stream-file copy parameters prove the output shape. | ERD attributes for the output/message are limited to what usage proves |
| E-mail delivery helpers not staged | SMLFTPC1, DEV567, DEV584, DEV568 are absent; recipient semantics (menu options 200/214) are undocumented. | Delivery behaviour is Unable to determine from source code |
| Month derivation unstaged | SEN532 derives the previous/lower report months shown on the CSV. | The relationship between the entered month and the printed month cannot be documented |
| Unused keyed query file | WRKDB1 is opened and closed every run but no staged program uses it. | Migration should decide whether the keyed access is intended (e.g. for an unstaged consumer) or remove it |
| No database-level integrity | As with the rest of this system, any relationships are application-enforced only. | Migration must re-implement any checks in the target |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Email address (every return) | User must have an email address in the employee master (SGM670) | "You do not have email address in employee master." -- no field highlight; selection can never be accepted |
| V-002 | SCRN1 | Report Month (accept) | Must not be blank (zero) | "Report month must not be blank !" -- month highlighted |
| V-003 | SCRN1 | Report Month | Must form a valid calendar month (YYYYMM) | "Report month must be in YYYYMM format." -- month highlighted |
| V-004 | SCRN1 | Report Month | Must be within the allowed year range (shared validator) | Validator's own message shown -- month highlighted |
| V-005 | SCRN1 | Report Month | Must be at most one month after the system month | "Report month must be <= system month + 1 Month." -- month highlighted |
| V-006 | SCRN1 | Run at Date / Time pairing | Time given with blank date, or date given with zero time | "Invalid Run at Date entered." / "Run at Time can only be 0 if the Run at Date is blank." |
| V-007 | SCRN1 | Run at Date | Must be a valid calendar date (shared date check) | "Invalid Run at Date entered." -- date highlighted |
| V-008 | SCRN1 | Run at Date | Must be within the allowed year range | Shared validator's message shown -- date highlighted |
| V-009 | SCRN1 | Run at Date | Must not be before the current date | "Run at Date cannot be before Current Date." -- date highlighted |
| V-010 | SCRN1 | Run at Time | Must be 000001-235959 with minutes and seconds each 00-59 (see source note in section 6.2) | "Invalid Run at Time entered." -- time highlighted |
| V-011 | SCRN1 | Run at Time (same day) | If run-at date is today, time must be after the current system time | "Invalid Run at Time entered." -- time highlighted |

All validations run on every screen return; the screen is redisplayed with highlights until
the user either cancels (Cmd01) or presses Cmd07 with everything valid. A user without an
email address (V-001) is stuck in the loop and can only cancel.

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Download Selection | The user's request: report month and optional schedule | WREPYM, WWRUND, WRUNTM | SEN530FM (SCRN1) | Validated by SEN530; passed to SEN530CL; month (character) passed to SEN531JQ |
| User Preference | Per-profile settings including a user number | 5-digit user number (key = profile) | MENUPRF | Chained at startup; result unused in staged source |
| System Control | Screen header/footer text | CTLCTR, CTLSCR | MENUCTL | Chained at startup (SEN530 display; SEN531 header) |
| Course | Course master record | SGCNUM, SGCSNM, SGCDSC | SGMCCT | Chained by SEN531 for the CSV course name/description |
| Enrolment Count Record | Per-course movement/measure values for the period | 12 fields (see 9A.3.5) | WRKDBT (per-run member) | Scanned by SEN531; populated by an unstaged program |
| Enrolment CSV Output | The produced CSV rows | 17 columns (see 9A.3.7) | WORKFILE (per-run member) | Written by SEN531; copied and e-mailed by SEN531JQ |
| Download Message | E-mail message body | (not available) | SGPOST1 (per-run member) | Copied by SEN531JQ; populated by an unstaged program |

---

## 12. Database Analysis

### 12.1 SEN530FM -- Display File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Screen Title | TITLE | Char 40 | -- | 'School Enrolment/Budget Download By Course'; output only |
| Report Month | WREPYM | Numeric 6,0 | -- | YYYYMM; input; EDTWRD off (EDTCDE(4)); highlighted when month validation fails |
| System Date (with century) | SCDATE | Numeric 8,0 | -- | Displayed DD/MM/YYYY (EDTWRD) at top right |
| Run at Date | WWRUND | Numeric 8,0 | -- | DDMMYYYY as typed (DD/MM/YYYY EDTWRD); optional |
| Run at Time | WRUNTM | Numeric 6,0 | -- | HHMMSS as typed (HH:MM:SS EDTWRD); optional |
| Error Message | ERROR | Char 60 | -- | Blink + highlight; MSGLOC(24) file-level, field at row 21 col 10 |
| System Name Centred | CTLCTR | Char 40 | -- | From MENUCTL |
| Screen Footer | CTLSCR | Char 78 | -- | From MENUCTL |

### 12.2 MENUCTL -- System Control File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name Centred | CTLCTR | Char 40 | key 1 (single record) | Screen top-of-page centred name |
| Screen Title Footer | CTLSCR | Char 78 | -- | Screen bottom-of-page footer |

### 12.3 MENUPRF -- User Preference File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile Name | (key) | Char | key 1 | Chain key -- logged-on IBM i user profile |
| School User Number | (5 digits from source usage) | Numeric 5,0 | -- | Retrieved at startup; not used further in staged source. File definition not staged -- field name is inferred from usage only. |

### 12.4 SGMCCT -- Course Master File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Number | SGCNUM | Numeric 6,0 | UNIQUE key | Chain key from WRKDBT.WSNUMB |
| Course Short Name | SGCSNM | Char 8 | -- | CSV "Course" column |
| Course Description | SGCDSC | Char 40 | -- | CSV "Description" column |

(Definition staged in `_SUBPROGRAMS\SGMCCT.pf`, "Course Master File"; only these three
fields are used by this module.)

### 12.5 WRKDBT -- Enrolment Count Work File

| Business Field Name (this module) | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Base Number | WCLNUM | Numeric 8,0 | part of staged file key | CSV "Base#" column (ZGBNUM/ZGBNUMP) |
| Course Number | WSNUMB | Numeric 8,0 | part of staged file key | Chain key to SGMCCT (ZGCNUM) |
| Budget No. Of Students | WITAMT | Packed 9,2 | -- | "any non-zero" eligibility check input |
| Last Mth No. Of Student | WITGST | Packed 9,2 | -- | eligibility + CSV column |
| Last Yr Rpt YM Students | W181MT | Packed 9,2 | -- | eligibility + CSV column |
| New Enrolment | WAINVA | Packed 9,2 | -- | eligibility + CSV column |
| Withdrawl | W00AMT | Packed 9,2 | -- | eligibility + CSV column |
| Graduation/Completion | W31AMT | Packed 9,2 | -- | eligibility + CSV column |
| Transfer In | W61AMT | Packed 9,2 | -- | eligibility + CSV column |
| Transfer Out | W91AMT | Packed 9,2 | -- | eligibility + CSV column |
| Conversion In | W121MT | Packed 9,2 | -- | eligibility + CSV column |
| Conversion Out | W151MT | Packed 9,2 | -- | eligibility + CSV column |
| (staged file key field, unused here) | WSTYPE | 1A | UNIQUE key | Student Type |

(Definition staged in `_SUBPROGRAMS\WRKDBT.pf`, record RWRKDBT "School Debtor Trx File";
logical files WRKDBTL5 and WRKDBTL7 also staged. The staged field meanings are the
debtor-trx ones; this module repurposes the class/student-number fields as course identity
and the ten measure fields as enrolment measures -- see 9A.3.5.)

### 12.6 WORKFILE / SGPOST1 / WRKDB1 -- Per-Run Output and Query Files

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| CSV Row | (whole record) | Char 512 fixed | -- | WORKFILE; written by SEN531; layout per SEN531 O-spec; definition not staged |
| Message Body | (whole record) | -- | -- | SGPOST1; definition not staged; contents Unable to determine from source code |
| (query file) | WSTELH + WCLNUM | -- | keyed (OPNQRYF) | WRKDB1; opened/closed by SEN531JQ; unused by staged programs (BR-023) |

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full ERD (entity overview, definitions, relationships, design notes) is embedded in
section 9A above and reproduced there in full; the mermaid erDiagram source is in section
9A.2.

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Controller start | None | SEN530CL initialises parameters to zero/blank | Parameters to SEN530 |
| SEN530 init | User profile (*USRID), system clock, employee master (via SGM670) | MENUCTL chain; MENUPRF chain; SGM670 email check; DATGET/DATCHG/DAT508/DAT507; month-cap computation | Screen title, header/footer, email gate result, system date, system year-month, next-month cap (ACTIVE), screen date |
| SCRN1 display | (none) | EXFMT SCRN1 | User enters month and optional schedule |
| Validation | WREPYM, WWRUND, WRUNTM, QDWNYN | SGM670 result (gate); SGM525/DAT506/DAT507 (month); DAT505/IDATE/DAT506/DATCHG (schedule) | Errors + highlights, or pass |
| Accept | Valid selection | CANCOD = 'OK' | Parameters returned to SEN530CL |
| Queue lookup | Menu option value 8228 | MENU16 | Job queue name (&RUNQ) |
| Job submission | Month (char), optional date/time | SBMJOB SEN531JQ (scheduled or immediate) | Background job on the menu queue |
| Notification | Job identifier 'SEN531JQ' | MSGJOBQ | Job queue message to the user |
| Work members | MBRGET result | ADDMBR + OVRDBF x3; OPNQRYF WRKDB1 | Per-run WRKDBT/SGPOST1/WORKFILE members + query file |
| Month derivation | Report month | SEN532 (Not found) | Previous month, lower/report month |
| CSV write | Per-run WRKDBT member, derived month, SGMCCT, MENUCTL | SEN531 sequential scan + compute + write | Per-run WORKFILE member (CSV rows); title string |
| Stream files | Per-run members, title | DEV567/DEV584/DEV568 (Not found) + CPYTOIMPF x2 | CSV stream file (PC-ASCII, LF); message stream file (CRLF) |
| E-mail (conditional) | Stream files, MENU55 targets 200/214 | SMLFTPC1 (Not found) | E-mail with CSV attachment (skipped on CPF2817) |
| Cleanup | Member name | DLTOVR FILE(*ALL); ZAPMBR x2; CLOF WRKDB1 | Overrides cleared; WRKDBT/SGPOST1 members removed |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Enrolment/Budget Download Selection (SEN530FM, record format: SCRN1)

**Screen identifier:** `SEN530` (column 3, row 1, WHITE)
**Title:** `School Enrolment/Budget Download By Course` (row 2, columns 20-59, Reverse Image
WHITE; from SEN530 TTL,1)
**Screen size:** 24 rows x 80 columns, DS3
**File keywords:** CHGINPDFT(CS), MSGLOC(24), PRINT, CF01, CF07
**SCRN1 keywords:** KEEP, BLINK
**DDS-level TEXT (stale):** 'Event performance reporting selection screen' -- a carried-over
description; the actual screen is the enrolment/budget download selection screen.

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'SEN530' | Literal | Program identifier, WHITE |
| 1 | 20 | CTLCTR (40A) | Output | System name centred, Reverse Image WHITE |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date with century, EDTWRD('  /  /    '), YELLOW underline |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | Current time, HIGHLIGHT YELLOW underline |
| 2 | 20 | TITLE (40A) | Output | Screen title, Reverse Image WHITE |
| 7 | 10 | 'Report Month.:' | Literal | WHITE |
| 7 | 25 | WREPYM (6Y,0) | Input/Output | EDTCDE(4), TEAL underline; *IN23: Reverse Image + Position Cursor |
| 7 | 32 | '(YYYYMM)' | Literal | WHITE |
| 15 | 10 | 'Run at Date..:' | Literal | WHITE |
| 15 | 25 | WWRUND (8Y,0) | Input/Output | EDTWRD('  /  /    '); *IN31: Reverse Image + underline + Position Cursor |
| 15 | 37 | '(DD/MM/YYYY)' | Literal | WHITE |
| 17 | 10 | 'Run at Time..:' | Literal | WHITE |
| 17 | 25 | WRUNTM (6Y,0) | Input/Output | EDTWRD('  :  :  '); *IN32: Reverse Image + underline + Position Cursor |
| 17 | 37 | '(HH:MM:SS)' | Literal | WHITE |
| 21 | 10 | ERROR (60A) | Output | BLINK + HIGHLIGHT |
| 22 | 2 | CTLSCR (78A) | Output | Screen footer from MENUCTL, WHITE |
| 23 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 23 | 54 | 'Cmd 07 = Accept Selections' | Literal | WHITE |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Return to menu -- CANCOD 'KA', no job submitted |
| CF07 | KG | Accept selections -- all validated -> CANCOD 'OK'; job submitted by SEN530CL |

#### SCRN1 Error Highlights

| Indicator | Field Highlighted | Triggered by |
|---|---|---|
| *IN23 | WREPYM (Report Month) | ERR,1 / ERR,2 / ERR,3 / DAT506 year-range failure for the month |
| *IN31 | WWRUND (Run at Date) | ERR,4 / DAT506 year-range failure / ERR,5 |
| *IN32 | WRUNTM (Run at Time) | ERR,6 / ERR,7 |
| (none) | (none) | ERR,8 (email gate) -- message shown in ERROR area, no field highlight, screen loops |

Note: this screen has NO option checkbox fields (unlike the SEN506 screen) -- the extract
type is fixed by the module.

---

## 15. Reports

| Report | Program | Trigger | Type | Description |
|---|---|---|---|---|
| Per-Course Enrolment/Budget CSV | SEN531 (written), SEN531JQ (e-mailed) | Always, on the accepted report month | Background CSV e-mailed as attachment | 512-byte fixed rows; columns per the header row below; title row carries the module title and the derived month |

CSV column layout (from the SEN531 O-spec, 17 columns, quoted comma-separated):

| # | Column (header, ADDRC2 position) | Detail-row source (ADDRC3 position) |
|---|---|---|
| 1 | Course (col 8) | ZGCSNM (SGMCCT course short name; col 9; blank if no course match) |
| 2 | Description (col 27) | ZGCDSC (SGMCCT course description; col 58; blank if no course match) |
| 3 | Base# (col 37) | ZGBNUMP (WRKDBT.WCLNUM, 3,0 packed edit; col 69) |
| 4 | Last Mth No. Of Student (col 64) | ZLACTP (WRKDBT.WITGST; col 84) |
| 5 | New Enrolment (col 81) | ZNWRJP (WRKDBT.WAINVA; col 99) |
| 6 | Withdrawl (col 94) | ZTRMP (WRKDBT.W00AMT; col 114) |
| 7 | Graduation/Completion (col 119) | ZGDMP (WRKDBT.W31AMT; col 129) |
| 8 | Transfer In (col 134) | ZTFRIP (WRKDBT.W61AMT; col 144) |
| 9 | Transfer Out (col 150) | ZTFROP (WRKDBT.W91AMT; col 159) |
| 10 | Conversion In (col 167) | ZCOVIP (WRKDBT.W121MT; col 174) |
| 11 | Conversion Out (col 185) | ZCOVOP (WRKDBT.W151MT; col 187) |
| 12 | Number Of Students (col 207) | ZRPACTP (computed per BR-019; col 200) |
| 13 | % (col 211) | ZRPPCTP (vs last month; col 213) |
| 14 | Last Yr Rpt YM Students (col 238) | ZLYACT (WRKDBT.W181MT) -- output without an explicit numeric edit, unlike the other columns (col 226) |
| 15 | % (col 242) | ZLYPCTP (vs last year; col 239) |
| 16 | Budget No. Of Students (col 268) | ZBGDACP (WRKDBT.WITAMT; col 263) |
| 17 | % (col 272) | ZBGPCTP (vs budget; col 276) |

Row types: title row (ADDRC0 -- ZTITLE 'Enrolment By Course For the month' + ZRPYM at col
41/57; no store number, unlike the SEN523 title row), column header row (ADDRC2), one detail
row per qualifying course (ADDRC3), total row (ADDTOT -- 'Total' at col 31 with blanks at
col 35 and 39, accumulated totals from col 54). No printer file (PRTF) members are staged;
delivery is by e-mail attachment (the SEN530FM file-level PRINT keyword only allows spooling
of the selection screen).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SEN530 | SEN530CL | Selection screen (4 parameters) | Available (staged in this module folder) |
| SEN531JQ | SEN530CL (SBMJOB) | Background download job (1 parameter) | Available (staged in this module folder) |
| SEN531 | SEN531JQ | Per-course CSV writer (4 parameters) | Available (staged in this module folder) |
| SEN532 | SEN531JQ | Derive previous/lower report months | Not found |
| DEV567 | SEN531JQ | Build/prepare CSV (title, type, member) | Not found |
| DEV584 | SEN531JQ | Retrieve e-mail/message text | Not found |
| DEV568 | SEN531JQ (x2) | Build document/stream-file names | Not found |
| SMLFTPC1 | SEN531JQ | FTP CSV attachment to e-mail destination | Not found |
| MENU16 | SEN530CL | Job queue name lookup (option value 8228) | Available (CTLSRC) |
| MENU55 | SEN531JQ (x2) | Menu option value lookup (e-mail targets, options 200/214) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | SEN530CL | Job queue completion notification ('SEN531JQ') | Available (CTLSRC) |
| MBRGET | SEN531JQ | Next available work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | SEN531JQ (x3) | Add per-run member to work file | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | SEN531JQ (x2 live, x1 commented) | Remove per-run work member | Available (staged in _SUBPROGRAMS) |
| DATE10 | SEN531 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | SEN530, SEN531 | Date format conversion (YMD<->DMY) | Available (staged in _SUBPROGRAMS) |
| SGM525 | SEN530 | Date validity check (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | SEN530 | Year range validation (month and run-at date) | Available (staged in _SUBPROGRAMS) |
| DAT505 | SEN530 | Build 8-digit date from day-month-year + century | Available (staged in _SUBPROGRAMS) |
| IDATE | SEN530 | Date validity utility (run-at date) | Available (staged in _SUBPROGRAMS) |
| DATCHG | SEN530 | Date format conversion (SYS->YMD) | Available (staged in _SUBPROGRAMS) |
| DATGET | SEN530 | Retrieve system date (6-digit) | Available (staged in _SUBPROGRAMS) |
| DAT508 | SEN530 | Retrieve system date with century (screen date) | Available (staged in _SUBPROGRAMS) |
| SGM670 | SEN530 (ACTIVE, at startup) | Email address check (active gate, BR-006) | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

| File | Library | Program | Purpose |
|---|---|---|---|
| SEN530FM | BIBASSRC/SCSRC | SEN530 | SCRN1 selection screen |

### 16.3 External E-Mail / FTP Interface

The e-mail delivery is performed by SMLFTPC1 (Not found) using targets resolved at runtime
from menu options 200 (message target) and 214 (attachment target) via MENU55. The actual
e-mail/FTP mechanism, address format, and failure handling are Unable to determine from
source code.

---

## 17. Error Handling

All error messages are stored in a compile-time ERR array in SEN530 (8 elements, 60 characters
each, starting at element 1) and displayed in the ERROR field (row 21, columns 10-69, BLINK +
HIGHLIGHT).

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Report month must not be blank !" | Report Month is zero when the screen is returned | Report Month (*IN23) |
| ERR,2 | "Report month must be in YYYYMM format." | Report Month does not form a valid month | Report Month (*IN23) |
| ERR,3 | "Report month must be <= system month + 1 Month." | Report Month greater than the computed WNXTYM (system month + 1) | Report Month (*IN23) |
| ERR,4 | "Invalid Run at Date entered." | Run at Date missing when time given, or date not a valid calendar date | Run at Date (*IN31) |
| ERR,5 | "Run at Date cannot be before Current Date." | Run at Date is earlier than today | Run at Date (*IN31) |
| ERR,6 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time is zero while a Run at Date was given | Run at Time (*IN32) |
| ERR,7 | "Invalid Run at Time entered." | Run at Time out of range, minutes/seconds checks, or already past when date is today | Run at Time (*IN32) |
| ERR,8 | "You do not have email address in employee master." | User has no email address in the employee master (ACTIVE gate, shown on every return until fixed) | (none) |

DAT506 failures (month year range, run-at date year range) do not use the local ERR array:
the validator returns its own message (up to 34 characters) which is copied verbatim into
the ERROR field.

**Background job error handling:** SEN531JQ has exactly one explicit guard -- MONMSG
MSGID(CPF2817) (no records in file) jumps to END and skips the e-mail. There is no MONITOR/
BEGMON around any CALL: if SEN532, SEN531, a DEV helper, or SMLFTPC1 terminates abnormally,
the remaining statements (including the DLTOVR/ZAPMBR cleanup) do not run. SEN531 itself has
no error handling. Detailed failure behaviour of the unstaged programs is Unable to
determine from source code.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | NONE in staged source -- SEN530CL contains no SGM580 or GETUSR call | Access is enforced by the calling menu and IBM i object authority |
| Access level | No access level check exists in this module | A modernisation should add one (see BR wiki section 12) |
| Email-address gate | ACTIVE in this module | SGM670 is called at startup; its result blocks acceptance of the screen until the user has an email address (BR-006) |
| Record locking | No locking of business records -- the interactive program only displays a selection screen and submits a job | SEN530 chains MENUCTL/MENUPRF read-only; SEN531 reads WRKDBT/SGMCCT read-only |
| File overrides | SEN531JQ creates per-run members and overrides WRKDBT (SHARE(*YES))/SGPOST1/WORKFILE and opens the WRKDB1 query file; clears all overrides (DLTOVR FILE(*ALL)) at the end and removes the WRKDBT/SGPOST1 members | Job-local; the WORKFILE member removal is currently commented out (301224) |
| Job queue | Target queue name from menu option value 8228 (MENU16) | Configuration, not code; invisible to the user |
| E-mail targets | From menu options 200/214 (MENU55) | Configuration, not code; invisible to the user |

---

## 19. Program Call Hierarchy

### Call Hierarchy Diagram

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CL[SEN530CL controller]
    CL --> SEN[SEN530 selection screen SCRN1]
    CL --> M16[MENU16 job queue lookup option 8228]
    CL --> JOBQ[SBMJOB SEN531JQ to menu-configured job queue]
    CL --> MJ[MSGJOBQ notification SEN531JQ]
    SEN --> G670[SGM670 email address check ACTIVE]
    SEN --> D507a[DAT507 date format]
    SEN --> S525[SGM525 month validity]
    SEN --> D506a[DAT506 year range]
    SEN --> D505[DAT505 build run-at date]
    SEN --> IDATE[IDATE date validity]
    SEN --> DCHG[DATCHG date conversion]
    SEN --> DGET[DATGET system date]
    SEN --> D508[DAT508 screen date with century]
    JOBQ --> JQ[SEN531JQ background job]
    JQ --> MBR[MBRGET ADDMBR ZAPMBR work member management]
    JQ --> QRY[OPNQRYF WRKDB1 query file opened and closed]
    JQ --> S532[SEN532 month derivation -- not staged]
    JQ --> S531[SEN531 CSV writer]
    JQ --> DEV[DEV567 DEV584 DEV568 stream file build -- not staged]
    JQ --> M55[MENU55 options 200 and 214]
    JQ --> SMTP[SMLFTPC1 email delivery -- not staged]
    S531 --> SGM[SGMCCT course master lookup]
    S531 --> MENCT[MENUCTL system control CTLSRC]
    S531 --> D10[DATE10 date with century]
    S531 --> D507b[DAT507 date format]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| (menu) | SEN530CL | Module entry | Menu selection |
| SEN530CL | SEN530 | Selection screen with validation | Program entry |
| SEN530 | SGM670 | Email address check (ACTIVE gate) | Startup (once) |
| SEN530 | DAT507 / SGM525 / DAT506 | Month format, validity, year range | Each SCRN1 return |
| SEN530 | DAT505 / IDATE / DAT506 / DATCHG | Run-at date build, validity, year range, today comparison | Each SCRN1 return (when a date is given) |
| SEN530 | DATGET / DATCHG / DAT508 / DAT507 | System date, screen date, system year-month | INIT subroutine (once) |
| SEN530CL | MENU16 | Job queue name (option 8228) | After CANCOD = 'OK' |
| SEN530CL | SBMJOB SEN531JQ | Background job (scheduled or immediate) | After CANCOD = 'OK' |
| SEN530CL | MSGJOBQ | Completion notification ('SEN531JQ') | After SBMJOB |
| SEN531JQ | MBRGET / ADDMBR / ZAPMBR | Per-run work member management | Job start and end |
| SEN531JQ | OPNQRYF / CLOF | WRKDB1 query file open/close | Around the SEN531 call |
| SEN531JQ | SEN532 | Derive previous/lower report months | After work members created |
| SEN531JQ | SEN531 | Write per-course CSV rows | After SEN532 |
| SEN531JQ | DEV567 / DEV584 / DEV568 | Stream-file name/build helpers | After SEN531 |
| SEN531JQ | MENU55 | E-mail targets (options 200, 214) | After stream files built (data present) |
| SEN531JQ | SMLFTPC1 | E-mail delivery with CSV attachment | After MENU55 lookups (data present) |
| SEN531 | SGMCCT (chain) | Course name/description resolution | Each qualifying WRKDBT record |
| SEN531 | DATE10 / DAT507 | System date with century; format | Writer init (once) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SEN530CL[SEN530CL CLP controller] --> SEN530[SEN530 RPG]
    SEN530 --> SEN530FM[SEN530FM DSPF SCRN1]
    SEN530 --> MENUCTL[MENUCTL system control CTLSRC]
    SEN530 --> MENUPRF[MENUPRF user preference CTLSRC]
    SEN530 --> G670[SGM670 email check CTLSRC-area utility]
    SEN530 --> UTILS[Shared date utilities DATGET DATCHG DAT505 DAT506 DAT507 DAT508 SGM525 IDATE]
    SEN530CL --> MENU16[MENU16 CTLSRC]
    SEN530CL --> MSGJOBQ[MSGJOBQ CTLSRC]
    SEN530CL -. submits job .-> SEN531JQ[SEN531JQ CLP batch job]
    SEN531JQ --> WM[MBRGET ADDMBR ZAPMBR work member helpers]
    SEN531JQ --> QRY[OPNQRYF WRKDB1 query file]
    SEN531JQ -. calls .-> SEN532[SEN532 month derivation not staged]
    SEN531JQ --> SEN531[SEN531 RPG CSV writer]
    SEN531JQ -. calls .-> DEV[DEV567 DEV584 DEV568 not staged]
    SEN531JQ --> MENU55[MENU55 option lookup]
    SEN531JQ -. calls .-> SML[SMLFTPC1 email helper not staged]
    SEN531 --> SGMCCT[SGMCCT course master]
    SEN531 --> WRKDBT[WRKDBT work file per-run member]
    SEN531 --> WORKFILE[WORKFILE work file per-run member]
    SEN531JQ --> SGPOST1[SGPOST1 work file per-run member not staged]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| SEN530CL | CLP | Controller | Available (staged) |
| SEN530 | RPG OPM | Selection screen | Available (staged) |
| SEN530FM | DSPF | SCRN1 display file | Available (staged) |
| SEN531 | RPG OPM | Per-course CSV writer | Available (staged) |
| SEN531JQ | CLP | Background job | Available (staged) |
| SEN532 | RPG OPM (presumed) | Month derivation | Not found |
| DEV567 | CLP/RPG (presumed) | CSV stream-file build | Not found |
| DEV584 | CLP/RPG (presumed) | E-mail/message text | Not found |
| DEV568 | CLP/RPG (presumed) | Document/stream-file names | Not found |
| SMLFTPC1 | CLP/RPG (presumed) | E-mail/FTP delivery | Not found |
| WRKDBT | PF (work file, multi-member) | Per-course enrolment measures | Available (staged in _SUBPROGRAMS; definition is the "School Debtor Trx" layout, fields repurposed here) |
| WRKDB1 | query file (OPNQRYF) | Keyed view over WRKDBT | Runtime-generated; unused by staged programs |
| WORKFILE | PF (work file, multi-member) | CSV output | Not found (definition not staged; layout per SEN531 O-spec) |
| SGPOST1 | PF (work file, multi-member) | E-mail message body | Not found |
| SGMCCT | PF (SCSRC) | Course master | Available (staged in _SUBPROGRAMS) |
| MENUCTL | PF (CTLSRC) | System control | Available (CTLSRC) |
| MENUPRF | PF (CTLSRC) | User preference | Available (CTLSRC) -- definition not staged |
| MENU16 | CTLSRC utility | Menu option value lookup | Available (CTLSRC) |
| MENU55 | utility | Menu option value lookup (e-mail targets) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | CTLSRC utility | Job queue notification | Available (CTLSRC) |
| MBRGET / ADDMBR / ZAPMBR | utilities | Work-file member management | Available (staged in _SUBPROGRAMS) |
| DATE10 | CTLSRC utility | Date with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | CTLSRC utility | Date build | Available (staged in _SUBPROGRAMS) |
| DAT506 | CTLSRC utility | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT507 | CTLSRC utility | Date format conversion | Available (staged in _SUBPROGRAMS) |
| DAT508 | CTLSRC utility | System date with century | Available (staged in _SUBPROGRAMS) |
| DATGET | CTLSRC utility | System date (6-digit) | Available (staged in _SUBPROGRAMS) |
| DATCHG | CTLSRC utility | Date format conversion | Available (staged in _SUBPROGRAMS) |
| IDATE | CTLSRC utility | Date validity | Available (staged in _SUBPROGRAMS) |
| SGM525 | utility | Month (DDMMYYYY) validity | Available (staged in _SUBPROGRAMS) |
| SGM670 | utility | Email address check (ACTIVE gate) | Available (staged in _SUBPROGRAMS) |

---

## 21. Logical Architecture

SEN530CL/SEN530 follows the standard JDA two-tier architecture common to the Yamaha Music
(Asia) system, with a third batch tier:

**Tier 1 -- Controller (CLP):** SEN530CL handles parameter hand-off, job queue resolution,
job submission, and notification only. It performs NO authentication and contains no business
logic beyond the submission decision (scheduled vs immediate).

**Tier 2 -- Selection Program (OPM RPG):** SEN530 contains all screen logic, validation, and
the email-address gate. It is a monolithic OPM RPG program with one subroutine (INIT). It
touches no business data -- only the MENUCTL and MENUPRF control files, the *USRID pseudo
file, and the SGM670 email-check call (which reaches the employee master indirectly).

**Tier 3 -- Batch Job (CLP) + Writer (OPM RPG):** SEN531JQ is the batch orchestrator: it
manages per-run work-file members and the WRKDB1 query file, and delegates to SEN532 (month
derivation, unstaged) and SEN531 (CSV writer). SEN531 is the only staged program that
touches business-adjacent data: it reads the per-run WRKDBT member, chains SGMCCT for course
names, and writes the per-run WORKFILE member. The actual population of WRKDBT/SGPOST1 and
all e-mail mechanics live in unstaged programs.

**Shared Utilities:** MENU16, MENU55, MSGJOBQ, MBRGET, ADDMBR, ZAPMBR, SGM670, and ten
shared date utilities (DATE10, DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508, IDATE,
SGM525) are called dynamically.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | SEN530 main process flow (mermaid in 5.2) |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph (mermaid in 20) |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy (mermaid in 19) |
| Figure 4 | `diagrams/fig4_erd.jpg` | 9A.2 | Entity relationship diagram (mermaid in 9A.2) |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total SEN530CL lines | 60 (CLP) |
| Total SEN530 lines | 290 (OPM RPG) |
| Total SEN530FM lines | 70 (DSPF) |
| Total SEN531 lines | 434 (OPM RPG) |
| Total SEN531JQ lines | 125 (CLP) |
| Subroutines in SEN530 | 1 (INIT) |
| Subroutines in SEN531 | 1 (GETDTA) |
| External program calls in SEN530 | 10 distinct (SGM670, DATGET, DATCHG x2 call sites, DAT508, DAT507 x2, SGM525, DAT506 x2, DAT505, IDATE) |
| External program calls in SEN530CL | 3 (SEN530, MENU16, MSGJOBQ) + SBMJOB SEN531JQ |
| External program calls in SEN531JQ | 10 distinct (MBRGET, ADDMBR, ZAPMBR, SEN532, SEN531, DEV567, DEV584, DEV568, MENU55, SMLFTPC1) + 2 CPYTOIMPF + OPNQRYF/CLOF |
| External program calls in SEN531 | 2 (DATE10, DAT507) |
| Files accessed | SEN530FM, MENUCTL, MENUPRF, *USRID (interactive); MENUCTL, SGMCCT, WRKDBT, WORKFILE (batch); SGPOST1 (batch copy); WRKDB1 (batch query file) |
| Error messages | 8 defined, 8 reachable (ERR,8 is reachable via the active email gate) |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns and Defects

| Pattern / Defect | Detail |
|---|---|
| **ANOMALY -- run-at time decomposition** | `XMINUT = WRUNTM DIV 100` and `XSECND = Z-ADD WRUNTM XSECND` (a copy of the whole time; no MOD operation). Literally read, the two `IFGT 59` tests reject every run-at time other than 000001-000059. The identical pattern exists in SEN522 and SEN506; the intended behaviour (per variable names and message text) is "minutes and seconds each 00-59". Whether the staged source is a truncation of the original JDA check is Unable to determine from source code. |
| Month cap implemented (unlike SEN522) | The 27062-equivalent cap computation (WSYSYM ADD 1 WNXTYM + the +88 month-rollover) is ACTIVE in SEN530, so the "system month + 1" check works as intended. The by-School companion module has the same code commented out (defective). |
| Email gate implemented (unlike SEN522) | The 03124-equivalent SGM670 email check is ACTIVE in SEN530 at startup and on every return; users without an employee-master email cannot accept the screen. The by-School companion has the same code commented out. |
| Unused query file (WRKDB1) | SEN531JQ opens a keyed OPNQRYF file (WSTELH + WCLNUM) over the per-run WRKDBT member and closes it after SEN531, but SEN531 reads WRKDBT sequentially and never references WRKDB1. No staged program uses it; purpose is Unable to determine from source code (leftover design or an unstaged consumer). |
| Unused input parameters in SEN531 | WRPYM and WPRVYM are received in the PLIST but never referenced in the staged C-spec; only WLRPYM (as ZRPYM, the printed month) and WTITLE (output) are used. |
| Unused computed values in SEN531 | SYSDAT (DATE10 + DAT507) is computed and indicator 01 is set, but neither is referenced further in the staged source. |
| Unused user-number retrieval | MENUPRF is chained and a 5-digit user number is retrieved, but never used in the staged SEN530 source -- likely a leftover from the email-address gate context or an earlier design. |
| DEV584 outputs not passed to SMLFTPC1 | &EMAIL, &MSGTX1, and &MSGTX2 are returned by DEV584 but are not among the SMLFTPC1 parameters in the staged source; their use is Unable to determine from source code. |
| Stale menu comment in SEN531JQ | The comment above the MENU55 lookups says "to get optione# 200 & 201" (sic); the code actually reads options 0200 and 0214. |
| WORKFILE member not cleaned up | The 301224 "Temporary stop" leaves the per-run WORKFILE member in place after every run; members accumulate (storage-leak risk) until the stop is reversed. |
| No error handling in batch | No MONITOR/BEGMON around the CALLED programs; an abnormal end skips the END cleanup (DLTOVR/ZAPMBR). The CPF2817 guard is the only explicit message check. |
| Stale DDS TEXT | The DDS-level TEXT of SCRN1 still reads "Event performance reporting selection screen" -- carried over from the screen template's origin. |
| WRKDBT field repurposing | WCLNUM (Class Number) carries the course Base# and WSNUMB (Student Number) carries the course number; the ten debtor-trx amount fields carry enrolment measures. The staged definition's meanings do not apply in this module. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SEN532 | Not staged -- the derivation of the previous/lower report months (and hence the printed CSV month) is Unable to determine from source code. |
| DEV567, DEV584, DEV568 | Not staged -- stream-file naming/build and e-mail/message text mechanics are Unable to determine from source code. |
| SMLFTPC1 | Not staged -- e-mail/FTP delivery, address handling, and failure behaviour are Unable to determine from source code. |
| WORKFILE, SGPOST1 (file definitions) | Not staged -- fields and keys cannot be documented; only the SEN531 O-spec and CPYTOIMPF parameters prove the output shape. |
| WRKDBT/SGPOST1 populators | Not in the staged source (presumed SEN532) -- the source data for the CSV values cannot be confirmed. |
| WRKDB1 (query file) | Runtime-generated by OPNQRYF; no definition to stage; unused by staged programs. |
| MENUPRF (file definition) | Not staged -- only chain usage is provable. |
| MENU16 / MSGJOBQ | Available (CTLSRC) per the shared-utility inventory; not staged in this batch's source folder. Handling of a missing menu option value is Unable to determine from source code. |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| SEN530CL line 32 | `GOTO INTERACT` commented out -- a legacy branch no longer used. |
| SEN531JQ line 122 | `CALL ZAPMBR PARM('WORKFILE' &MBR1)` commented out per the 301224 "Temporary stop remove work file WORKFILE" note. |
| SEN530FM lines 2-3 / 11-12 | %%TS history stamps (20231030 103641 TAYLH REL-V7R4M0) -- template provenance of the screen. |

Note: unlike SEN522, the staged SEN530 source contains NO commented-out validation code --
the month-cap computation and the SGM670 email gate are both live (see 23.2).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| SEN530FM | BIBASSRC/SCSRC | DSPF | SCRN1 selection screen | Available |
| MENUCTL | BIBASSRC/CTLSRC | PF | System control (screen header/footer) | Available (CTLSRC) |
| MENUPRF | BIBASSRC/CTLSRC | PF | User preference (chained; result unused) | Available (CTLSRC) -- definition not staged |
| SGMCCT | BIBASSRC/SCSRC | PF | Course master (name/description lookup) | Available (staged in _SUBPROGRAMS) |
| WRKDBT | staged in _SUBPROGRAMS | PF (work file, multi-member) | Per-course enrolment measures (per-run member) | Available (staged) -- definition is the "School Debtor Trx" layout, fields repurposed |
| WRKDBTL5 / WRKDBTL7 | staged in _SUBPROGRAMS | LF | Logical files over WRKDBT | Available (staged) -- not used by this module's staged programs |
| WRKDB1 | runtime (OPNQRYF) | query file | Keyed view (WSTELH + WCLNUM) over the per-run WRKDBT member | Runtime-generated -- unused by staged programs (BR-023) |
| WORKFILE | not staged | PF (work file, multi-member) | CSV output (per-run member) | Not found |
| SGPOST1 | not staged | PF (work file, multi-member) | E-mail message body (per-run member) | Not found |
| *USRID | QSYS | pseudo file | Logged-on user profile | Available (system) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| SEN530CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| SEN530 | BIBASSRC/SCSRC | RPG OPM | Selection screen | Available |
| SEN531 | BIBASSRC/SCSRC | RPG OPM | Per-course CSV writer | Available |
| SEN531JQ | BIBASSRC/SCSRC | CLP | Background job | Available |
| SEN532 | -- | -- | Month derivation | Not found |
| DEV567 | -- | -- | CSV stream-file build | Not found |
| DEV584 | -- | -- | E-mail/message text | Not found |
| DEV568 | -- | -- | Document/stream-file names | Not found |
| SMLFTPC1 | -- | -- | E-mail/FTP delivery | Not found |
| MENU16 | BIBASSRC/CTLSRC | CLP/RPG | Menu option value lookup (8228) | Available (CTLSRC) |
| MENU55 | staged in _SUBPROGRAMS | RPG OPM | Menu option value lookup (200, 214) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | BIBASSRC/CTLSRC | CLP/RPG | Job queue notification | Available (CTLSRC) |
| MBRGET | staged in _SUBPROGRAMS | RPG OPM | Next work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | staged in _SUBPROGRAMS | CLP | Add work-file member | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | staged in _SUBPROGRAMS | CLP | Remove work-file member | Available (staged in _SUBPROGRAMS) |
| DATE10 | BIBASSRC/CTLSRC | CLP | Date with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | BIBASSRC/CTLSRC | RPG OPM | Date build (YYMMDD/DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | BIBASSRC/CTLSRC | RPG OPM | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT507 | BIBASSRC/CTLSRC | RPG OPM | Date format conversion | Available (staged in _SUBPROGRAMS) |
| DAT508 | BIBASSRC/CTLSRC | RPG OPM | System date with century | Available (staged in _SUBPROGRAMS) |
| DATGET | BIBASSRC/CTLSRC | CLP | System date (6-digit) | Available (staged in _SUBPROGRAMS) |
| DATCHG | BIBASSRC/CTLSRC | RPG OPM | Date format conversion | Available (staged in _SUBPROGRAMS) |
| IDATE | BIBASSRC/CTLSRC | RPG OPM | Date validity | Available (staged in _SUBPROGRAMS) |
| SGM525 | BIBASSRC | RPG OPM | DDMMYYYY validity | Available (staged in _SUBPROGRAMS) |
| SGM670 | BIBASSRC | RPG OPM | Email address check | Available (staged in _SUBPROGRAMS) -- called (ACTIVE gate) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| SEN530FM | BIBASSRC/SCSRC | SEN530 | Available |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| (none staged) | -- | -- | No PRTF members staged for this module; output is a CSV e-mailed as an attachment (delivery helper not staged) |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 6 (+1 system pseudo +1 runtime query file) | 2 (WORKFILE, SGPOST1) | 8 |
| Programs | 16 | 5 (SEN532, DEV567, DEV584, DEV568, SMLFTPC1) | 21 |
| Display Files | 1 | 0 | 1 |
| Printer Files | 0 | 0 (none expected in staged scope) | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Last Modified | Author | Notes |
|---|---|---|---|---|---|
| SEN530CL | CLP | 60 | 30 Oct 2023 (original) | TAYLH | Controller |
| SEN530 | RPG OPM | 290 | 30 Oct 2023 (original, fixed logic -- no mod stamps) | TAYLH | Selection screen with active email gate and working month cap |
| SEN530FM | DSPF | 70 | 20231030 103641 | TAYLH | SCRN1; %%TS stamp REL-V7R4M0 |
| SEN531 | RPG OPM | 434 | 30 Oct 2023 (original, divide guards present) | TAYLH | CSV writer |
| SEN531JQ | CLP | 125 | 301224 (WORKFILE stop) | TAYLH | Batch job; original 30 Oct 2023 |

Full text of all five members is in the staged source folder:
`01_SOURCE_FILE\SEN530_Enrolment_Budget_Download_By_Crse\`.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 1.0 | December 2026 | Initial generation of the BR wiki, User Stories, and ERD from local staged source files in `01_SOURCE_FILE\SEN530_Enrolment_Budget_Download_By_Crse\` |
| 1.1 | December 2026 | Functional Specification completed by takeover subagent; sections 8 (full BR), 9 (full US), and 9A (full ERD) embedded from the companion documents |

---

## Appendix D: Program Call Matrix

### D.1 SEN530CL (3 called programs + 1 SBMJOB)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SEN530 | &REPYM, &XRUNDT, &XRUNTM, &CANCOD | Selection screen with validation |
| 2 | MENU16 | &CTLQS(8228), &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Job queue name lookup |
| 3 | SBMJOB SEN531JQ | CALL PGM(SEN531JQ) PARM(&REPYMC); JOB(SEN531JQ); JOBQ(&RUNQ); optional SCDDATE/SCDTIME | Background download job |
| 4 | MSGJOBQ | 'SEN531JQ ' | Job queue completion notification |

### D.2 SEN530 (10 external calls, distinct programs)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Startup | SGM670 | QDWNYN | Email address check (ACTIVE gate) |
| INIT | DATGET | QDATE | System date (6-digit) |
| INIT | DATCHG | QDATE, 'SYS', 'YMD', XDATE, XCENT | Century/date of system date |
| INIT | DAT508 | SCDATE | Screen date with century |
| INIT | DAT507 | SCDATE, 'DMY', 'YMD', SYSDAT | 8-digit system date for year-month |
| Validation | DAT507 | XYYMM, 'YMD', 'DMY', ZYYMM | Month to first-day date |
| Validation | SGM525 | ZYYMM, ERRFDT | Month validity |
| Validation | DAT506 | ZYYMM (or WWRUND), ERRFDT/XERROR, ERROR/ERRMSG | Year range (month and run-at date) |
| Validation | DAT505 | 0, 0, WWRUND -> WRUNDT | Build 8-digit run-at date |
| Validation | IDATE | WRUNDT, ERRYN, 'SYS' | Run-at date validity |
| Validation | DATCHG | WRUNDT, 'SYS', 'YMD', SCHDAT, SCHCEN | Run-at date for today comparison |

### D.3 SEN531JQ (10 called programs + 2 CPYTOIMPF + 1 OPNQRYF)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | MBRGET | &MBR1 | Unique member name |
| 2 | ADDMBR | 'WRKDBT ', 'SGPOST1', 'WORKFILE', &MBR1 (x3) | Add per-run members |
| 3 | OVRDBF | WRKDBT (SHARE(*YES)), SGPOST1, WORKFILE (x3) | Override to per-run members |
| 4 | SEN532 | &RPYM, &PRVYM, &LRPYM | Derive previous/lower report months (Not found) |
| 5 | OPNQRYF | FILE((WRKDBT)) KEYFLD((WSTELH) (WCLNUM)) OPNID(WRKDB1) | Keyed query file over the per-run member (unused by staged programs) |
| 6 | SEN531 | &RPYM, &PRVYM, &LRPYM, &TITLE | Write per-course CSV rows |
| 7 | CLOF | OPNID(WRKDB1) | Close the query file |
| 8 | DEV567 | &TITLE, 'CSV', &MBR1 | CSV stream-file build (Not found) |
| 9 | DEV584 | &TITLE, 'CSV', &MBR1, &EMAIL, &MSGTX1, &MSGTX2 | E-mail/message text (Not found) |
| 10 | DEV568 | &FNAM(&MBR1), 'MSG', &DOC, 36 | Message stream-file name (Not found) |
| 11 | CPYTOIMPF | SGPOST1 &MBR1 -> &XDOCM1, MBROPT(*ADD), RCDDLM(*CRLF), DTAFMT(*FIXED) | Message stream file |
| 12 | DEV568 | &FNAM(&MBR1), 'CSV', &DOC, 37 | CSV stream-file name (Not found) |
| 13 | CPYTOIMPF | WORKFILE &MBR1 -> &XDOCMT, STMFCODPAG(*PCASCII), RCDDLM(*LF), DTAFMT(*FIXED) | CSV stream file |
| 14 | MENU55 | &CTLQS(0200)/&CTLQS(0214), ... -> &CTLQAL | E-mail message / attachment targets |
| 15 | SMLFTPC1 | &MSGFIL, &MSGTAR, 'CSV', &ATTFIL, &ATTTAR | E-mail delivery (Not found) |
| 16 | ZAPMBR | 'SGPOST1 ', 'WRKDBT  ', &MBR1 (x2; WORKFILE commented out) | Remove per-run members |

### D.4 SEN531 (2 called programs)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Init | DATE10 | SCDATE | System date with century |
| Init | DAT507 | SCDATE, 'DMY', 'YMD', SYSDAT | 8-digit system date |
| GETDTA | SGMCCT (CHAIN) | ZGCNUM (= WSNUMB, key) | Course name/description per qualifying record |

### D.5 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree (staged) | 5 (SEN530CL, SEN530, SEN530FM, SEN531, SEN531JQ) |
| Programs called, available | 16 (utilities + work-file helpers + menu/message + email check) |
| Programs called, not found | 5 (SEN532, DEV567, DEV584, DEV568, SMLFTPC1) |
| Total database files referenced | 8 (SEN530FM, MENUCTL, MENUPRF, SGMCCT, WRKDBT, WORKFILE, SGPOST1) + WRKDB1 (runtime) + *USRID |
| Total display files | 1 |
| Total printer files | 0 staged |

---

*End of SEN530 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SEN530_Enrolment_Budget_Download_By_Crse\*
*Document standard: Business View v2 | December 2026*
