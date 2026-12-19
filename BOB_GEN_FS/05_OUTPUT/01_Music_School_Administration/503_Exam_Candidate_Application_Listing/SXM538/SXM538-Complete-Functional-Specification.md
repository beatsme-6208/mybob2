# SXM538 -- Exam Candidate Application Listing
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** Music School Administration -- Examination | **Menu S No:** 503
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

The Exam Candidate Application Listing module (SXM538CL/SXM538 + batch report SXM539,
menu S No 503) produces a printed listing of exam candidate applications for one exam
centre (school/store), one exam period (YYYYMM), one examination code, in one of three
user-selected sorting orders (By Teaching Teacher#, By Examination Grade, By Exam
Application#). The selection screen (SXM538) validates centre, authority, period,
candidate existence, exam code, and sorting-order choice, then returns to the CL
controller, which resolves the print job queue from system option 8228 (MENU16),
submits SXM539 as a background job, and shows job status via MSGJOBQ. Neither SXM538 nor
SXM539 writes to any database file.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SXM538CL | CLP | 69 | BIBASSRC/SCSRC | CL controller -- auth, screen call, batch submission |
| SXM538 | RPG OPM | 310 | BIBASSRC/SCSRC | Selection screen, validation, sorting-order check |
| SXM538FM | DDS DSPF | 93 | BIBASSRC/SCSRC | Display file (SCRN1 single selection screen) |
| SXM539 | RPG OPM | 274 | BIBASSRC/SCSRC | Batch report program (candidate listing) |
| SXM539RP | DDS PRTF | 176 | BIBASSRC/SCSRC | Report printer file (132-column page, HEADER/DETAIL/FOOTER) |
| TBLSTR | DDS PF | 99 | BIBASSRC/MMSRC | School/Store Master (reference) |
| SCHUAL | DDS PF | 9 | BIBASSRC (staged) | User Access Level Control (reference; chain commented out) |
| SGMBSE | DDS PF | -- | BIBASSRC (staged) | Instrument Base (report reference) |
| SGMCCU | DDS PF | -- | BIBASSRC (staged) | Course Unit (report reference) |
| SXMCAN | DDS PF | -- | BIBASSRC (staged) | Exam Candidate names (report reference) |
| STCMST | DDS PF | -- | BIBASSRC (staged elsewhere) | Teacher Master (report reference) |

### 1.2 Scope

This document covers all staged members of the module: SXM538CL, SXM538, SXM538FM,
SXM539, SXM539RP. Not staged (marked "Not found" in Appendix A): SXM505 (exam code
search), SXMEAPL2/4/5/6, SGMEXML1, SGMGRD, SXMTCH, SSTCMST file definitions. Callee
programs SGM580, MENU16, MSGJOBQ, SGM526, SGM527, SGM525, DATE10, DAT507, SST508 are
catalogued in Appendix A.

---

## 2. Program Overview

### 2.1 SXM538CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SXM538CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 69 |
| Purpose | Authenticate, call the selection program, then submit the report to batch and show job status |
| Entry Parameters | None (user profile via RTVUSRPRF) |
| External Calls | SGM580 (auth), SXM538 (screen), MENU16 (option lookup), SBMJOB (SXM539), MSGJOBQ (job status) |
| Auth Check | SGM580 called with MINLVL=1 and PRGNM='SXM538'; if CANCOD not 'OK', program exits |
| Batch Submission | SBMJOB CMD(CALL PGM(SXM539) PARM(&STRC &PERC &EXMC &SEL)) JOB(SXM539) JOBQ(&JOBQ), where &JOBQ comes from MENU16 option 8228 |

### 2.2 SXM538 -- Selection Screen (OPM RPG)

| Attribute | Value |
|---|---|
| Program Name | SXM538 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 310 |
| Purpose | Collect and validate exam centre, exam period, exam code, sorting order; return a continue/exit code to the controller |
| Entry Parameters | INNUMB (5,0), STRNO (3,0), PERIOD (6,0), EXMNUM (6,0), SEL (1A), KEY1 (2A) -- all passed by reference |
| Subroutines | None (in-line validation) |
| Files Accessed | MENUCTL (read), SCHUAL (read; chain commented out), SXMEAPL2 (read), SGMEXML1 (read), TBLSTR (read) |
| External Calls | DATE10, SGM526, SXM505, DAT507, SGM525, SGM527 (commented out) |

### 2.3 SXM538FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SXM538FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 93 |
| Record Formats | SCRN1 (selection, 24x80) |
| Screen Title | "Print Exam Application Candidates List" (row 2) |
| Last Modified | 2019-08-05 by TAYLH (from TS comment in SXM538FM) |

### 2.4 SXM539 -- Batch Report (OPM RPG)

| Attribute | Value |
|---|---|
| Program Name | SXM539 (header comment mislabels it "SXM534" -- copy artefact) |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 274 |
| Purpose | Print the candidate listing for centre + period + exam code in the selected sort order |
| Entry Parameters | STRC (3A), PERC (6A), EXMC (6A), SEL (1A: '1'/'2'/'3') |
| Subroutines | INIT (initialise), OVRFLW (page overflow), PRTDTA (print data) |
| Files Accessed | MENUCTL, SGMGRD, SGMBSE, SSTCMST, STCMST, SXMTCH, SXMCAN, TBLSTR, SXMEAPL5 (APPT5), SXMEAPL4 (APPT4), SXMEAPL6 (APPT6), SGMCCU (all read), SXM539RP (printer) |
| External Calls | DATE10, SST508 |

### 2.5 SXM539RP -- Report Printer File

| Attribute | Value |
|---|---|
| File Name | SXM539RP |
| File Type | DDS Printer File (PRTF) |
| Library | BIBASSRC/SCSRC |
| Lines | 176 |
| Record Formats | HEADER (page header + column headings), DETAIL (candidate line), FOOTER ("**** END OF REPORT ****") |
| Page | 132 columns (PAGESIZE(*N 132)), 48 detail lines per page before header repeats |
| Created | 2011-02-14 by TEECH (from TS comment in SXM539RP) |

---

## 3. Functional Specification

### 3.1 SXM538CL -- User Authentication, Screen Call, and Batch Submission

| Field | Description |
|---|---|
| Function Name | SXM538CL -- Controller |
| Description | Authenticates the user, runs the selection screen, and on acceptance submits the SXM539 report to batch |
| Trigger | Called from menu option |
| Inputs | None -- user profile retrieved via RTVUSRPRF |
| Processing | 1. RTVUSRPRF to get &ASUSR. 2. CALL SGM580 PARM('SCH', &ASUSR, MINLVL=1, &INNBR, &USRLVL, 'SXM538', &CANCOD, &STRNUM, &SPELVL). 3. IF &CANCOD *NE 'OK' GOTO END. 4. CALL SXM538 PARM(&INNBR &STRNUM &PERIOD &EXMNUM &SEL &KEY1) -- by reference; SXM538 fills &PERIOD, &EXMNUM, &SEL, and &KEY1 ('KA' on Cmd01, 'KG' on Cmd07). 5. IF &KEY1 *EQ 'KA' GOTO END. 6. CHGVAR &CTLQS = 8228; CALL MENU16 PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL) -- print job queue name from system option. 7. Convert &PERIOD/&STRNUM/&EXMNUM to character (&PERC/&STRC/&EXMC). 8. SBMJOB CMD(CALL PGM(SXM539) PARM(&STRC &PERC &EXMC &SEL)) JOB(SXM539) JOBQ(&JOBQ). 9. CALL MSGJOBQ PARM('SXM539'). |
| Outputs | Background job SXM539 submitted; job status displayed |
| Programs Called | SGM580, SXM538, MENU16, MSGJOBQ (plus SBMJOB command) |
| Error Conditions | If CANCOD not 'OK', program exits silently; if user pressed Cmd01, program ends without submitting |

### 3.2 SXM538 -- Mainline Processing (Initial Setup)

| Field | Description |
|---|---|
| Function Name | Mainline |
| Description | Chains MENUCTL, retrieves date/time, pre-fills the exam centre name, enters the SCRN1 loop |
| Trigger | Called by SXM538CL with six by-reference parameters |
| Inputs | INNUMB, STRNO, PERIOD (0), EXMNUM (0), SEL (blank), KEY1 (blank) |
| Processing | 1. CHAIN MENUCTL key 1 (99 on error). 2. CALL DATE10 -> SCDATE; TIME -> TTIME. 3. If STRNO present: CHAIN TBLSTR; found -> MOVEL STRNAM STRDSC (full 30-char name since 050819); not found -> blank. 4. EXFMT SCRN1; enter key routing loop. |
| Files Used | MENUCTL (chain), TBLSTR (chain) |
| Programs Called | DATE10 |

### 3.3 SXM538 -- SCRN1 Command Key Routing

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Routing |
| Description | Routes Cmd01 (exit), Cmd02 (store search), Cmd03 (exam code search), Cmd07 (validate + continue) |
| Trigger | Each EXFMT SCRN1 return |
| Inputs | Indicators *IN(KA)=CF01, *IN(KB)=CF02, *IN(KC)=CF03, *IN(KG)=CF07 |
| Processing | CF01: MOVEL 'KA' KEY1, GOTO END (controller exits without submitting). CF02: CALL SGM526 PARM INNUMB, STRNO; zero -> clear description; else CHAIN TBLSTR -> STRNAM or ERR,1 (ind 23). CF03: CALL SXM505 PARM EXAM; blank -> clear EXMDSC; else CHAIN SGMEXML1 -> EXMNUM=SXMNUM, EXMDSC=SXMNAM. CF07: full validation chain (section 3.4). |
| Programs Called | SGM526 (CF02), SXM505 (CF03) |

### 3.4 SXM538 -- Cmd07 Validation Chain

| Field | Description |
|---|---|
| Function Name | Cmd07 Validation |
| Description | Validates every selection element before allowing the listing to be submitted |
| Trigger | SCRN1 return where Cmd07 is active |
| Processing | 1. STRNO zero -> ERR,1 (ind 21). 2. CHAIN TBLSTR: not found -> ERR,2 (ind 21); found -> STRNAM to STRDSC. 3. Authority block: SETOF 96; (commented: KEYSTR CHAIN SCHUAL; commented: CALL SGM527 PARM INNUMB, QNUSR#, STRNO, QTRNUM, OUTCDA); active: OUTCDA *NE 'Y' -> ERR,3 (ind 21). 4. PERIOD zero -> ERR,4 (ind 22); else build day-01 date (TEMMM=PERIOD, TEMDD=01), DAT507 YMD->DMY, SGM525 calendar check -> ERR,6 (ind 22) if invalid. 5. SETLL/READE SXMEAPL2 with key (STRNO, PERIOD); first record -> FOUND='Y' to OUT; none -> ERR,5 (ind 22). 6. OUT tag: EXAM blank -> ERR,7 (ind 23); CHAIN SGMEXML1: found -> EXMNUM, EXMDSC; not found -> ERR,8 (ind 23). 7. Sorting order: all SEL1/SEL2/SEL3 blank, all three ticked, or any pair ticked -> ERR,9 (indicators 24/25/26 highlight the ticked options). 8. If Cmd07 not active -> re-display SCRN1. 9. SEL = '1'/'2'/'3' per the ticked option; KEY1='KG'; GOTO END (controller submits the batch job). |
| Files Used | TBLSTR (chain), SCHUAL (chain commented out), SXMEAPL2 (SETLL/READE), SGMEXML1 (chain) |
| Programs Called | DAT507, SGM525, SGM527 (commented out) |
| Error Codes | ERR,1 - ERR,9 |

### 3.5 SXM539 -- Report Program (batch)

| Field | Description |
|---|---|
| Function Name | SXM539 |
| Description | Prints the candidate listing in the requested sort order |
| Trigger | Submitted by SXM538CL as background job SXM539 |
| Inputs | STRC (centre, 3A), PERC (period, 6A), EXMC (exam number, 6A), SEL (sort, 1A) |
| Processing | 1. Convert parameters to STRNO/PERIOD/EXMNUM. 2. CHAIN TBLSTR for the short name (STSHRT). 3. EXSR INIT: CHAIN MENUCTL, CALL DATE10, LINENO=0. 4. TEXT = sort label from ERR,1/2/3 ("By Teaching Teacher#" / "By Examination Grade" / "By Exam Application#"). 5. EXSR PRTDTA: WRITEHEADER; SETLL the ordering matching SEL (APPT5 for '1', APPT4 for '2', APPT6 for '3'); READE loop: a) MODEL=SXEMDL; CHAIN SGMGRD on SXGRDN -- keep record only if SXMNUM = EXMNUM (GRADE=SXMGNM), else skip. b) Candidate name: SXTYPE '1' -> CHAIN SSTCMST, else CHAIN SXMCAN; SST508 assembles name into CNAME (blank if not found). c) CHAIN SGMBSE on instrument key -> ITYPE (base name). d) Teacher: SXETTY '0' -> CHAIN SXMTCH, else CHAIN STCMST; SST508 -> TTCHR. e) CHAIN SGMCCU -> CRSUNT (course unit name). f) EXSR OVRFLW (page break after 48 lines); WRITEDETAIL; LINENO+1. 6. EXSR OVRFLW; WRITEFOOTER ("**** END OF REPORT ****"). |
| Files Used | TBLSTR, MENUCTL, SXMEAPL5/4/6 (SETLL/READE), SGMGRD, SXMCAN, SSTCMST, SGMBSE, SXMTCH, STCMST, SGMCCU (CHAIN), SXM539RP (WRITE) |
| Programs Called | DATE10, SST508 |

### 3.6 SXM539 -- Subroutines

| Field | Description |
|---|---|
| Function Name | INIT / OVRFLW / PRTDTA |
| Description | INIT: open/chain/close MENUCTL, get date, reset line counter. OVRFLW: if LINENO > 48, WRITEHEADER and reset LINENO. PRTDTA: the data loop described in section 3.5. |
| Trigger | INIT at startup; OVRFLW before each detail and before the footer; PRTDTA once at startup |
| Processing | As described in section 3.5 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication (SXM538CL) | Verify user identity; gate entry | IBM i user profile | Authenticated user number + school number; go/no-go | SGM580 |
| Screen Controller (SXM538) | Drive SCRN1; route command keys | User keystrokes | Screen display, searches, validation | MENUCTL, DATE10, TBLSTR |
| Centre/Code Search | Open shared searches and fill fields | CF02/CF03 | STRNO/EXAM filled | SGM526, SXM505, TBLSTR, SGMEXML1 |
| Selection Validator | Validate centre, authority, period, existence, code, sort order | SCRN1 fields | Pass or ERR,1-9 | TBLSTR, SCHUAL (by design), SXMEAPL2, SGMEXML1, SGM525, DAT507 |
| Batch Submitter (SXM538CL) | Resolve print queue; submit SXM539; show status | SEL/STRNO/PERIOD/EXMNUM from SXM538 | Background job SXM539 | MENU16, SBMJOB, MSGJOBQ |
| Report Engine (SXM539) | Read application orderings; assemble names; print lines | STRC/PERC/EXMC/SEL | Printed report via SXM539RP | SXM539RP, SGMGRD, SGMBSE, SGMCCU, STCMST, SXMTCH, SXMCAN, SSTCMST, SST508 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **SXM538CL** retrieves the user profile, calls SGM580 (minimum level 1). On failure
   it exits silently.
2. It calls **SXM538** with six by-reference parameters.
3. **SXM538** chains MENUCTL, gets date/time, pre-fills the exam centre name from
   TBLSTR, and displays SCRN1.
4. **Key routing:** Cmd01 sets KEY1='KA' and returns (nothing submitted). Cmd02 opens
   the store search (SGM526). Cmd03 opens the exam code search (SXM505). Cmd07 runs the
   validation chain.
5. **Validation:** centre not zero -> centre exists -> authority flag test -> period not
   zero -> period valid month -> candidates exist for centre+period -> exam code not
   blank -> exam code exists -> exactly one sorting order.
6. On full success with Cmd07: SEL='1'/'2'/'3', KEY1='KG', return to the controller.
7. **SXM538CL** resolves the print job queue (MENU16 option 8228), submits SXM539 as
   background job SXM539, and calls MSGJOBQ for the job status.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Candidate Application Listing] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently]
    B -- authorised --> D[Call SXM538 selection screen]
    D --> E[SCRN1: centre, period, exam code, sorting order]
    E --> F{User action}
    F -- Cmd01 --> G[Return KA, end without submitting]
    F -- Cmd02 --> H[SGM526 store search] --> E
    F -- Cmd03 --> I[SXM505 exam code search] --> E
    F -- Cmd07 --> J{Centre not zero and exists in TBLSTR?}
    J -- no --> K[ERR,1 or ERR,2] --> E
    J -- yes --> L{Authority flag is Y?}
    L -- no --> M[ERR,3 not authorised] --> E
    L -- yes --> N{Period not zero and valid month?}
    N -- no --> O[ERR,4 or ERR,6] --> E
    N -- yes --> P{Candidates exist for centre and period?}
    P -- no --> Q[ERR,5 no candidate found] --> E
    P -- yes --> R{Exam code not blank and exists?}
    R -- no --> S[ERR,7 or ERR,8] --> E
    R -- yes --> T{Exactly one sorting order ticked?}
    T -- no --> U[ERR,9 select one only] --> E
    T -- yes --> V[Return KG with SEL, PERIOD, EXMNUM]
    V --> W[MENU16 option 8228 for print job queue]
    W --> X[SBMJOB SXM539 as background job] --> Y[MSGJOBQ job status] --> G
```

---

## 6. Decision Logic

### 6.1 Cmd07 Validation Chain (SXM538)

| Step | Condition | Action |
|---|---|---|
| 1 | STRNO zero | ERR,1, ind 21, re-display |
| 2 | CHAIN TBLSTR not found | ERR,2, ind 21, re-display |
| 3 | CHAIN TBLSTR found | STRNAM to STRDSC |
| 4 | OUTCDA *NE 'Y' (flag never assigned in staged source) | ERR,3, ind 21, re-display |
| 5 | PERIOD zero | ERR,4, ind 22, re-display |
| 6 | SGM525 calendar check fails | ERR,6, ind 22, re-display |
| 7 | No SXMEAPL2 record for STRNO + PERIOD | ERR,5, ind 22, re-display |
| 8 | EXAM blank | ERR,7, ind 23, re-display |
| 9 | CHAIN SGMEXML1 not found | ERR,8, ind 23, re-display |
| 10 | All SEL1/SEL2/SEL3 blank, or all three ticked, or any pair ticked | ERR,9, inds 24/25/26, re-display |
| 11 | Exactly one ticked, Cmd07 active | SEL = '1'/'2'/'3', KEY1='KG', return to controller |

### 6.2 Report Sort Selection (SXM539)

| SEL | Ordering Used | Sort Label (report header) |
|---|---|---|
| '1' | APPT5 (SXMEAPL5) | By Teaching Teacher# |
| '2' | APPT4 (SXMEAPL4) | By Examination Grade |
| '3' | APPT6 (SXMEAPL6) | By Exam Application# |

> The sort option to ordering mapping is taken directly from SXM539's SETLL/READE
> sequence; the exact key layouts of the orderings are not staged (see Known Gaps).

### 6.3 Report Record Filter (SXM539)

| Condition | Action |
|---|---|
| CHAIN SGMGRD on SXGRDN found and SXMNUM = EXMNUM | Keep record; GRADE = SXMGNM |
| CHAIN SGMGRD found but SXMNUM *NE EXMNUM | Skip record |
| CHAIN SGMGRD not found | Skip record |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| SCRN1 selection (initial) | SXM538 start | Waiting for user input |
| SCRN1 selection | Cmd01 | Return to controller (KA) -- program ends, nothing submitted |
| SCRN1 selection | Cmd02/Cmd03 | Search, then SCRN1 |
| SCRN1 selection | Cmd07 with validation error | SCRN1 with error |
| SCRN1 selection | Cmd07 all checks passed | Return to controller (KG) with SEL/PERIOD/EXMNUM |
| Controller | KG returned | MENU16 lookup, SBMJOB SXM539, MSGJOBQ, end |
| Batch job SXM539 | Running | PRTDTA data loop, footer, end |

---

## 8. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SXM538CL) retrieves the IBM i user profile and calls SGM580
(school type 'SCH', minimum access level 1, program name 'SXM538') before launching SXM538.
If the check fails, the program ends silently with no message.

Source: SXM538CL.CLP lines 20-39.

---

### BR-002: The User's Own School Is Pre-filled at Startup

**Rule:** When the access check (SGM580) returns a school number, that number is loaded
into the Exam Centre field before the screen first opens. The school's full name
(30-character name field) is looked up in the School/Store Master and shown next to the
number. Since the August 2019 modification (stamp 050819), the school label uses the full
name instead of the short name and the label was changed from "School" to "Exam Centre".

Source: SXM538.RPG lines 42, 64-68; SXM538FM.DSPF row 6; 050819 stamps.

---

### BR-003: Exam Centre (School/Store) Number Is Required and Must Exist

**Rule:** The Exam Centre number must not be zero and must exist in the School/Store
Master.

**Business Impact:**
- Fail (zero): "Store / School must not be blank !"
- Fail (not found): "Store / School not exist, please check !"

Source: SXM538.RPG lines 135-153.

---

### BR-004: Access Authority Check Per Selected School

**Rule:** Before the listing can be submitted, the program checks whether the user is
authorised for the selected school. The original implementation (still visible,
commented out with a 07032 stamp) chained the User-School Access view (SCHUAL) on user
number plus school number and called the shared school access check (SGM527). In the
staged source the SCHUAL chain and the SGM527 call are commented out, but the test on
the resulting flag (OUTCDA) remains active; a failed test shows "You are not authorised
to access this school."

**Business Impact:**
- Fail: "You are not authorised to access this school." is shown on SCRN1.
- As staged, the flag (OUTCDA) is never assigned anywhere in the program and is not
  declared in the staged source, so the effective runtime outcome of this check: Unable
  to determine from source code.

Source: SXM538.RPG lines 155-168.

---

### BR-005: Exam Period Is Required and Must Be a Valid Month

**Rule:** The Exam Period (YYYYMM) must not be zero and must represent a real calendar
month. The month is expanded to its first day and validated as a calendar date.

**Business Impact:**
- Fail (zero): "Exam Period must not be blank !"
- Fail (invalid month): "Invalid date keyed in !"

Source: SXM538.RPG lines 170-199.

---

### BR-006: Candidates Must Exist for the Selected Centre and Period

**Rule:** At least one exam application record must exist for the combination of Exam
Centre number and Exam Period before the listing can proceed. The check scans the exam
application records keyed by centre and period (SXMEAPL2).

**Business Impact:**
- Fail: "No candidate found for this PERIOD !"

Source: SXM538.RPG lines 201-216.

---

### BR-007: Examination Code Is Required and Must Exist

**Rule:** The Examination Code (8-character alpha code) must not be blank and must exist
in the Examination Master. When found, the internal exam number and the exam name are
loaded for display and the exam number is passed to the report.

**Business Impact:**
- Fail (blank): "Examination Code must not be blank !"
- Fail (not found): "Examination Code not found, please check !"

Source: SXM538.RPG lines 220-239.

---

### BR-008: Exactly One Report Sorting Order Must Be Selected

**Rule:** The three sorting order options (By Teaching Teacher#, By Examination Grade,
By Exam Application#) are mutually exclusive. Exactly one must be ticked; zero or more
than one is rejected.

**Business Impact:**
- Fail: "Please select one Report Sorting Order only !" with the offending option
  fields highlighted (indicators 24/25/26).

Source: SXM538.RPG lines 243-278.

---

### BR-009: The Report Runs as a Background Batch Job

**Rule:** Only when Cmd07 (Accept) is pressed and every validation has passed does the
program end with a "continue" return code (KEY1='KG'). The CL controller then submits
the report program SXM539 as a background job (job name SXM539) to a print job queue
whose name is obtained from system option 8228 (via MENU16), passing the centre, period,
exam number, and sort order. After submission the shared job status program (MSGJOBQ)
is called for job SXM539. If the user pressed Cmd01 instead, the controller ends
without submitting anything.

**Business Impact:**
- The user is not blocked by the print run; job status can be seen via MSGJOBQ.
- The print job queue name is a system-wide option; if option 8228 is not maintained,
  the job queue used: Unable to determine from source code (MENU16 option table not
  staged).

Source: SXM538.RPG lines 280-297; SXM538CL.CLP lines 45-66.

---

### BR-010: Report Content and Sorting

**Rule:** The report (SXM539) reads the exam application records in the order matching
the selected sorting option (three physical orderings: APPT5/APPT4/APPT6) and prints,
for each candidate application whose exam number matches the selected examination code:
application number, candidate name, candidate receipt number, grade name, course
category, exam centre, instrument type, model, teaching teacher number/type/name, course
unit name, and taken status. Candidates for a different examination code are skipped. A
page header is reprinted after every 48 detail lines.

**Business Impact:**
- One printed line per candidate application record for the selected centre, period,
  and exam code.
- The report footer prints "**** END OF REPORT ****".

Source: SXM539.RPG lines 148-268; SXM539RP.PRTF HEADER/DETAIL/FOOTER, 132-column page.

---

### BR-011: Candidate and Teacher Names Are Assembled by a Shared Utility

**Rule:** Candidate names are looked up in the exam candidate register (or the student
master for student-type candidates) and teacher names in the teacher master (or the
external teacher file); in every case the three name components (surname, given, other)
are concatenated into a single display name by the shared name-assembly utility
(SST508). If the lookup fails, the name is left blank.

Source: SXM539.RPG lines 192-255.

---

### BR-012: The Selection Screen Is Read-Only

**Rule:** SXM538 performs no writes to any file. All file access is read (chain/read).
The printing happens in the submitted SXM539 batch job, which writes only to the
printer file.

Source: SXM538.RPG file declaration lines 19-24; SXM539.RPG file declaration lines 36-52.

---

### BR-013: Exam Centre Search (Cmd02) and Exam Code Search (Cmd03)

**Rule:** Cmd02 opens the shared store search (SGM526) which fills the Exam Centre
number; a non-zero result is re-validated against the School/Store Master. Cmd03 opens
the shared exam code search (SXM505) which fills the Examination Code; the code is then
resolved to its internal exam number and name from the Examination Master.

Source: SXM538.RPG lines 84-108, 113-130.

---

## 9. User Stories

### US-001 | Secure Access to Exam Candidate Application Listing

**As a** school administration user,
**I want to** be sure that only authorised staff can open the Exam Candidate Application
Listing module,
**so that** candidate examination data is protected from unauthorised users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (minimum access level 1), then only
  authorised users are allowed in. Everyone else is turned away before the screen is
  shown, with no error message.
- Given an authorised user passes the access check and the check returned a school
  number, then the selection screen opens with that exam centre pre-filled and the
  school's name shown.

**Business Rules Covered:** BR-001, BR-002

#### User Interface

No screen is presented during the access check. If the user passes, the selection screen
opens immediately (green-screen title: "Print Exam Application Candidates List",
DDS record format: SCRN1). If the user does not pass, the system returns quietly to the
calling menu.

---

### US-002 | Select the Exam Centre, Period, Exam Code, and Sorting Order

**As a** school administration user,
**I want to** specify exactly which exam centre, exam period, examination code, and
report order I need,
**so that** the printed listing contains precisely the candidates I am after.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an exam centre number that exists, then the school's full name appears
  next to the number.
- Given I press Cmd02, then a store search opens and the returned centre is filled in
  and validated.
- Given I press Cmd03, then an exam code search opens; when I select a code, its
  description appears below the code field.
- Given I tick exactly one of the three sorting orders (By Teaching Teacher#, By
  Examination Grade, By Exam Application#), then the selection is accepted on that
  order.
- Given I tick no sorting order, or more than one, then "Please select one Report
  Sorting Order only !" is shown and the offending options are highlighted.
- Given the exam period is not a valid month, then "Invalid date keyed in !" is shown.
- Given no candidate application exists for the chosen centre and period, then "No
  candidate found for this PERIOD !" is shown.

**Business Rules Covered:** BR-002, BR-003, BR-005, BR-006, BR-007, BR-008, BR-013

#### User Interface

**Screen:** Exam Candidate Application Listing (green-screen title: "Print Exam
Application Candidates List", DDS record format: SCRN1). Fields: Exam Centre number
(row 6), Exam Period YYYYMM (row 8), Examination Code (row 10) with resolved exam
number and name (rows 10-11), and three sorting-order options (rows 14-16: By Teaching
Teacher#, By Examination Grade, By Exam Application#). Action keys: Cmd01 (Return),
Cmd02 (Srch Store), Cmd03 (Srch Exam Code), Cmd07 (Accept).

---

### US-003 | Submit the Candidate Listing as a Background Job

**As a** school administration user,
**I want to** submit the candidate listing and be able to continue working while it
prints,
**so that** I am not tied to the screen while the report runs.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 with a fully valid selection, then the system submits the report
  as a background job named SXM539 to the configured print job queue.
- Given the job is submitted, then the system shows the job status via the shared job
  message program.
- Given I press Cmd01 instead of Cmd07, then nothing is submitted and I return to the
  menu.
- Given the report runs, then it lists one line per candidate application for the
  selected centre, period, and exam code, sorted by the chosen order, with a page
  header every 48 lines and an "**** END OF REPORT ****" footer.

**Business Rules Covered:** BR-009, BR-010, BR-011

#### User Interface

No screen is shown while the job runs; the job status message comes from the shared
program MSGJOBQ after submission.

**Note for Business Owners:** the exact destination print queue is set by system option
8228 (looked up via MENU16), which is not staged. Unable to determine from source code
which queue is configured in production.

---

### US-004 | Clear Error Guidance When the Selection Cannot Be Processed

**As a** school administration user,
**I want to** see a clear error when my selection is incomplete, invalid, or not
authorised,
**so that** I can correct my entry instead of wondering why nothing happens.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the exam centre is blank and I press Cmd07, then "Store / School must not be
  blank !" is shown.
- Given the exam centre does not exist, then "Store / School not exist, please check !"
  is shown.
- Given the user is not authorised for the selected school, then "You are not authorised
  to access this school." is shown.
- Given the exam period is blank, then "Exam Period must not be blank !" is shown.
- Given the examination code is blank or unknown, then "Examination Code must not be
  blank !" or "Examination Code not found, please check !" is shown.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-007

**Note for Business Owners:** in the staged source the authority check is partly
commented out and the flag it tests is never assigned, so the effective runtime
behaviour of the "not authorised" message cannot be determined from the staged source.

#### User Interface

Errors appear in the red ERROR field at SCRN1 row 19 with the offending field(s)
highlighted (reverse image + position cursor).

---

## 9A. Embedded ERD (Business View)

> **Note:** Full ERD also available as SXM538-ERD.md. Embedded below in full.

### 9A.1 Entity Overview

| Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Application | SXMEAPL2 / SXMEAPL5 / SXMEAPL4 / SXMEAPL6 (orderings) | Centre + Period (SXMEAPL2); orderings 4/5/6 inferred | Central -- candidates exist gate (SXM538) and report lines (SXM539) |
| Examination Master | SGMEXML1 | Exam Code | Read-only -- code to internal number + name; report grade filter |
| Grade Master | SGMGRD | (grade number) | Read-only -- grade name in report |
| Instrument Base | SGMBSE | (instrument key) | Read-only -- instrument type name in report |
| Course Unit | SGMCCU | Course Unit key | Read-only -- course unit name in report |
| Teacher | STCMST | Teacher Number | Read-only -- staff teacher name in report |
| External Teacher | SXMTCH | Teacher Number | Read-only -- external teacher name in report |
| Exam Candidate | SXMCAN | Candidate Number | Read-only -- candidate name in report |
| Student | SSTCMST | Student Number | Read-only -- student candidate name in report |
| School/Store | TBLSTR | STRNUM | Read-only -- exam centre validation and name |
| User School Access | SCHUAL | SCHNUM + STRNUM | Read-only (by design) -- authority reference; chain commented out in staged source |
| System Control | MENUCTL | (none; positional) | Screen and report header text |

### 9A.2 Entity Definitions

Field-level detail is limited to fields provable from the staged program sources because
the physical file definitions for most files are not staged.

#### 9A.2.1 Exam Application (SXMEAPL2 / SXMEAPL5 / SXMEAPL4 / SXMEAPL6)

> **Gap:** the physical file source and the key layouts of SXMEAPL2/4/5/6 are not
> staged. The mapping of sort option to ordering is inferred from SXM539.

| Field | Business meaning | Notes |
|---|---|---|
| ExamCentreNumber (SXESTR) | Exam centre number | 3-digit; part of SXMEAPL2 key |
| ExamPeriod (period) | Exam period YYYYMM | part of SXMEAPL2 key |
| ApplicationNumber (SXEAP#) | Candidate receipt/application number | report column 1 |
| ExamNumber (SXMNUM) | Internal exam number | matched to the selected exam |
| CandidateNumber (SXNUMB) | Candidate/student reference number | drives name lookup |
| CandidateType (SXTYPE) | '1' = student master, else exam candidate register | selects name source |
| ReceiptNumber (SXPREC) | Candidate receipt number | report column |
| GradeNumber (SXGRDN) | Grade number | resolved via Grade Master |
| CourseCategory (SXSCAT) | Course category | report column |
| Instrument (SXEINS/SBASE/CAT/SCAT) | Instrument key parts | resolved via Instrument Base |
| ModelCode (SXEMDL) | Model code | report column |
| TeacherNumber (SXETCH) | Teaching teacher number | report column |
| TeacherType (SXETTY) | '0' = external teacher file, else staff teacher master | selects teacher source |
| CourseUnit (SXGCRS) | Course unit key | resolved via Course Unit |
| TakenStatus (SXESTS) | Taken status flag | last report column |

#### 9A.2.2 Examination Master (SGMEXML1)

> **Gap:** the physical file source is not staged; fields below are provable from program usage.

| Field | Business meaning | Notes |
|---|---|---|
| ExamCode (EXAM) | 8-character exam code | key; typed on SCRN1 row 10 |
| ExamNumber (SXMNUM) | Internal numeric exam number | loaded into EXMNUM; passed to the report |
| ExamName (SXMNAM) | Exam description | shown on SCRN1 row 11 |

#### 9A.2.3 School/Store (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Field | Type | Business meaning |
|---|---|---|
| SchoolNumber (STRNUM) | Numeric 3,0 | Primary key; entered on SCRN1 row 6 |
| SchoolName (STRNAM) | Character 30 | Full name displayed on SCRN1 row 6 (since 050819 change) |
| ShortName (STSHRT) | Character 8 | Short name in the report header |

#### 9A.2.4 Grade Master (SGMGRD)

> **Gap:** file definition not staged. Provable fields: grade number (SXGRDN lookup),
> exam number (SXMNUM), grade name (SXMGNM).

#### 9A.2.5 Instrument Base (SGMBSE)

Read-only; SXM539 chains it on the application's instrument key and displays the base
name as the instrument type. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMBSE.pf` (base name
field SGBSNM).

#### 9A.2.6 Course Unit (SGMCCU)

Read-only; SXM539 chains it on the course unit key and displays the unit name (SGUSNM).
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCU.pf`.

#### 9A.2.7 Teacher (STCMST) and External Teacher (SXMTCH)

Read-only; the teacher type flag selects which register supplies the name; names are
assembled from three name components via SST508. SXMTCH definition not staged; STCMST is
staged in another module folder (01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf).

#### 9A.2.8 Exam Candidate (SXMCAN) and Student (SSTCMST)

Read-only; the candidate type flag selects which register supplies the name; names are
assembled from three name components via SST508. SXMCAN is staged:
`01_SOURCE_FILE\_SUBPROGRAMS\SXMCAN.pf`. SSTCMST definition not staged.

#### 9A.2.9 User School Access (SCHUAL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf`.

| Field | Type | Business meaning |
|---|---|---|
| UserNumber (SCHNUM) | Numeric 5,0 | PK part 1 |
| SchoolNumber (STRNUM) | Numeric 3,0 | PK part 2 |
| UserAccessLevel (SCHALN) | Numeric 1,0 | Access level per school |
| DefaultFlag (SCHDFS) | Character 1 | Default flag |

#### 9A.2.10 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| SystemNameCentred (CTLCTR) | Character 40 | Centred system name in screen and report headers |
| ScreenTitle (CTLSCR) | Character 78 | Screen footer title |

### 9A.3 Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign keys.

| ID | From | To | Type | Status | Description |
|---|---|---|---|---|---|
| R-001 | Exam Application | Examination Master | Many-to-one | Confirmed | SXM539 keeps a record only when the grade's exam number equals the selected exam number; SXM538 resolves the code to the internal exam number. |
| R-002 | Exam Application | School/Store | Many-to-one | Confirmed | Exam centre number part of the SXMEAPL2 key; SXM538 validates the centre against TBLSTR. |
| R-003 | Exam Application | Teacher / External Teacher | Many-to-one, conditional | Confirmed | Teacher type flag selects STCMST or SXMTCH; name assembled by SST508. |
| R-004 | Exam Application | Exam Candidate / Student | Many-to-one, conditional | Confirmed | Candidate type flag selects SXMCAN or SSTCMST; name assembled by SST508. |
| R-005 | Exam Application | Grade Master / Instrument Base / Course Unit | Many-to-one | Confirmed | Report lookups for grade name, instrument type, course unit name. |
| R-006 | User School Access | School/Store | Many-to-one | Confirmed | Authority reference; chain commented out in staged source (07032). |
| R-007 | SXM538 (module) | Exam Application (SXMEAPL2) | Read-only scan | Confirmed | SETLL/READE on centre + period to confirm at least one candidate exists. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | Neither SXM538 nor SXM539 writes to any database file; SXM539 writes only to the printer file SXM539RP. |
| Three physical sort orderings | The report selects among SXMEAPL5, SXMEAPL4, SXMEAPL6 by SETLL/READE; mapping: SEL '1' -> APPT5, '2' -> APPT4, '3' -> APPT6. |
| Conditional name sources | Both candidate and teacher names come from one of two registers, selected by a 1-character type flag on the application record. |
| Grade-driven exam filter | SXM539 filters on the Grade Master record's exam number matching the selected exam number. |
| Page break at 48 lines | OVRFLW reprints the header after every 48 detail lines on the 132-column page. |
| MENUCTL positional access | No key field; chained on key 1. |

### 9A.5 ERD Diagram (fig4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION {
        numeric ExamCentreNumber
        numeric ExamPeriod
        numeric ApplicationNumber
        numeric ExamNumber FK
        numeric CandidateNumber
        char CandidateType
        numeric ReceiptNumber
        numeric GradeNumber FK
        char CourseCategory
        char InstrumentKey FK
        char ModelCode
        numeric TeacherNumber
        char TeacherType
        char CourseUnitKey FK
        char TakenStatus
    }
    EXAMINATION_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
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
    EXAM_CANDIDATE {
        numeric CandidateNumber PK
        string CandidateName
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        numeric SchoolNumber PK
        numeric UserAccessLevel
    }
    EXAM_APPLICATION }o--|| EXAMINATION_MASTER : "applies for exam"
    EXAM_APPLICATION }o--|| SCHOOL_STORE : "taken at centre"
    EXAM_APPLICATION }o--o| TEACHER : "taught by"
    EXAM_APPLICATION }o--o| EXAM_CANDIDATE : "held by candidate"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_STORE : "grants access to"
```

---

## 10. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Exam Centre not zero (Cmd07) | STRNO = 0 | ERR,1 "Store / School must not be blank !" |
| V-002 | Exam Centre exists (Cmd07) | CHAIN TBLSTR not found | ERR,2 "Store / School not exist, please check !" |
| V-003 | Store search result exists (Cmd02) | CHAIN TBLSTR not found | ERR,1 (ind 23 path) |
| V-004 | Authority flag is 'Y' | OUTCDA *NE 'Y' | ERR,3 "You are not authorised to access this school." |
| V-005 | Exam Period not zero | PERIOD = 0 | ERR,4 "Exam Period must not be blank !" |
| V-006 | Exam Period valid month (SGM525) | Calendar check fails | ERR,6 "Invalid date keyed in !" |
| V-007 | Candidates exist for centre + period | No SXMEAPL2 record | ERR,5 "No candidate found for this PERIOD !" |
| V-008 | Examination Code not blank | EXAM blank | ERR,7 "Examination Code must not be blank !" |
| V-009 | Examination Code exists (SGMEXML1) | CHAIN not found | ERR,8 "Examination Code not found, please check !" |
| V-010 | Exactly one sorting order | 0 or >1 ticked | ERR,9 "Please select one Report Sorting Order only !" |

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Exam Application | Candidate exam application record | centre, period, application number, exam number, candidate number/type, grade, teacher, taken status | SXMEAPL2/4/5/6 | Existence gate; report lines |
| Examination Master | Exam code register | exam code, exam number, exam name | SGMEXML1 | Code resolution; report filter |
| School/Store | School register | STRNUM, STRNAM, STSHRT | TBLSTR | Centre validation and name |
| User School Access | Per-school user access | SCHNUM, STRNUM, SCHALN | SCHUAL | Authority design (chain commented out) |
| Name Registers | Candidate/student/teacher names | name components | SXMCAN, SSTCMST, STCMST, SXMTCH | Name assembly via SST508 |
| Report References | Grade/instrument/course unit names | lookup keys | SGMGRD, SGMBSE, SGMCCU | Report column values |
| System Control | Screen and report header | CTLCTR, CTLSCR | MENUCTL | Header display |

---

## 12. Database Analysis

### 12.1 ERD Diagram

See section 9A.5 (Figure 4 -- ERD), embedded in full in section 9A. Physical layouts
staged: TBLSTR (MMSRC), SCHUAL, SGMBSE, SGMCCU, SXMCAN. Not staged: SXMEAPL2/4/5/6,
SGMEXML1, SGMGRD, SXMTCH, SSTCMST.

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup (CL) | IBM i user profile | SGM580 auth check | Authenticated user number, school number |
| Screen setup | INNUMB, STRNO | MENUCTL chain, DATE10, TBLSTR chain | Screen header, date, centre name |
| SCRN1 display | (none) | EXFMT SCRN1 | STRNO, PERIOD, EXAM, SEL1-3 from user |
| Store search (CF02) | INNUMB, STRNO | SGM526; TBLSTR chain | STRNO/STRDSC updated |
| Exam search (CF03) | EXAM | SXM505; SGMEXML1 chain | EXAM/EXMNUM/EXMDSC updated |
| Cmd07 validation | all SCRN1 fields | TBLSTR, authority flag, SGM525/DAT507, SXMEAPL2 scan, SGMEXML1, sort check | Pass (KEY1='KG', SEL, PERIOD, EXMNUM) or error |
| Batch submission (CL) | SEL, PERIOD, EXMNUM, STRNO | MENU16 option 8228; SBMJOB SXM539; MSGJOBQ | Background job SXM539 |
| Report run (SXM539) | STRC, PERC, EXMC, SEL | SETLL/READE ordering; master lookups; SST508 names; OVRFLW paging | Printed report (SXM539RP) |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection (SXM538FM, record format: SCRN1)

**Screen identifier:** `SXM538` (row 2, column 2, WHITE)
**Title:** "Print Exam Application Candidates List" (row 2, columns 18-62, Reverse Image)
**Screen size:** 24 rows x 80 columns, DS3

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 18 | CTLCTR (40A) | Output | System name centred (Reverse Image) |
| 1 | 65 | 'Date:' | Literal | |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date |
| 2 | 18 | 'Print Exam Application Candidates List' | Literal | Reverse Image |
| 2 | 65 | 'Time:' | Literal | |
| 2 | 71 | TIME | Output | YELLOW |
| 5 | 15 | 'To Print Listing For:' | Literal | |
| 6 | 15 | 'Exam Centre.......:' | Literal | |
| 6 | 35 | STRNO (3Y,0) | Input/Output | *IN21: Reverse Image + PC |
| 6 | 39 | STRDSC (30A) | Output | School full name, BLUE |
| 8 | 15 | 'Examination Period:' | Literal | |
| 8 | 35 | PERIOD (6Y,0) | Input/Output | YYYYMM; *IN22: Reverse Image + PC |
| 8 | 43 | '( YYYYMM )' | Literal | GREEN |
| 10 | 15 | 'Examination Code..:' | Literal | |
| 10 | 35 | EXAM (8A) | Input/Output | *IN23: Reverse Image + PC |
| 10 | 44 | EXMNUM (6Y,0) | Output | Internal exam number |
| 11 | 35 | EXMDSC (40A) | Output | Exam name, PINK |
| 13 | 15 | 'Report Sorting Order' | Literal | |
| 14 | 15 | SEL1 (1A) | Input/Output | *IN24: Reverse Image + PC; label 'By Teaching Teacher#' (row 14, col 18) |
| 15 | 15 | SEL2 (1A) | Input/Output | *IN25; label 'By Examination Grade' |
| 16 | 15 | SEL3 (1A) | Input/Output | *IN26; label 'By Exam Application#' |
| 19 | 11 | ERROR (60A) | Output | RED, HIGHLIGHT |
| 21 | 2 | CTLSCR (78A) | Output | Screen footer |
| 22 | 2 | 'Cmd 01 = Return' | Literal | |
| 22 | 31 | 'Cmd 02 = Srch Store' | Literal | |
| 22 | 57 | 'Cmd 03 = Srch Exam Code' | Literal | |
| 23 | 31 | 'Cmd 07 = Accept' | Literal | GREEN, HIGHLIGHT |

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
| Examination Application Candidates Listing | SXM539 (SXM539RP) | Cmd07 on SCRN1 -- submitted as background job via SXM538CL | Batch print, 132-column page | One line per candidate application for the selected centre, period, and exam code. Columns: Application Number, Candidate Name, Candidate Ref# Number, Receipt Number, Instrument, Grade, Cat, Ctr, Type, Model, Teaching Teacher (number, type, name), Course (unit), Taken Sts. Header shows centre, period, sorting label, page number. Page breaks after 48 lines; footer "**** END OF REPORT ****". |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| SGM580 | SXM538CL | School User authentication (MINLVL=1, PRGNM='SXM538') | Available (SCSRC) |
| MENU16 | SXM538CL | System option lookup (print job queue, option 8228) | Available (CTLSRC) |
| MSGJOBQ | SXM538CL | Job status message for SXM539 | Available (CTLSRC) |
| DATE10 | SXM538, SXM539 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM538 | Date format conversion (month validation) | Available (CTLSRC) |
| SGM525 | SXM538 | Calendar date validation | Available (_SUBPROGRAMS) |
| SGM526 | SXM538 (CF02) | Store search | Available (_SUBPROGRAMS) |
| SXM505 | SXM538 (CF03) | Exam code search | Not found (not staged) |
| SGM527 | SXM538 (authority) | School access check | Available (_SUBPROGRAMS); call commented out in staged source |
| SST508 | SXM539 | Name assembly (candidate, teacher) | Available (_SUBPROGRAMS) |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| SXM538FM | SXM538 | Selection screen (SCRN1) |
| SGM526FM | SGM526 | Store search display |

### 16.3 Printer Files

| File | Program | Purpose |
|---|---|---|
| SXM539RP | SXM539 | Candidate listing report (HEADER/DETAIL/FOOTER, 132 columns) |

---

## 17. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Store / School must not be blank !" | STRNO zero on Cmd07, or Cmd02 result not in TBLSTR | SCRN1 row 19, inds 21/23 |
| ERR,2 | "Store / School not exist, please check !" | CHAIN TBLSTR not found on Cmd07 | SCRN1 row 19, ind 21 |
| ERR,3 | "You are not authorised to access this school." | OUTCDA *NE 'Y' | SCRN1 row 19, ind 21 |
| ERR,4 | "Exam Period must not be blank !" | PERIOD zero | SCRN1 row 19, ind 22 |
| ERR,5 | "No candidate found for this PERIOD !" | No SXMEAPL2 record for STRNO + PERIOD | SCRN1 row 19, ind 22 |
| ERR,6 | "Invalid date keyed in !" | SGM525 calendar check fails | SCRN1 row 19, ind 22 |
| ERR,7 | "Examination Code must not be blank !" | EXAM blank | SCRN1 row 19, ind 23 |
| ERR,8 | "Examination Code not found, please check !" | CHAIN SGMEXML1 not found | SCRN1 row 19, ind 23 |
| ERR,9 | "Please select one Report Sorting Order only !" | 0 or >1 sorting option ticked | SCRN1 row 19, inds 24/25/26 |

ERR,10-ERR,15 declared but never assigned in SXM538. SXM539 reuses ERR,1-3 as the
report "Sorting By:" labels.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 auth in SXM538CL (MINLVL=1, PRGNM='SXM538') | Silent exit on failure |
| Per-school authority | Flag test OUTCDA = 'Y'; original SCHUAL chain + SGM527 call commented out (07032) | Effective behaviour as staged: Unable to determine from source code |
| Write authority | None -- read-only module; SXM539 writes only to the printer file | -- |
| Batch submission | SBMJOB to a system-option-driven job queue (option 8228) | Queue name not confirmable from staging |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CLP[SXM538CL] --> AUTH[SGM580 auth]
    CLP --> MAIN[SXM538 selection]
    CLP --> MENU[MENU16 option 8228]
    CLP --> JOBQ[MSGJOBQ job status]
    CLP --> BATCH[SXM539 report, via SBMJOB]
    MAIN --> D10[DATE10]
    MAIN --> S26[SGM526 store search, CF02]
    MAIN --> S505[SXM505 exam search, CF03]
    MAIN --> D507[DAT507]
    MAIN --> S525[SGM525 date validation]
    MAIN --> S527[SGM527, commented out]
    BATCH --> D10b[DATE10]
    BATCH --> S508[SST508 name assembly]
```

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| SXM538CL | SGM580 | Authentication | Entry |
| SXM538CL | SXM538 | Selection screen | After auth |
| SXM538CL | MENU16 | Print job queue lookup | After KG return |
| SXM538CL | SXM539 (SBMJOB) | Report run | After KG return |
| SXM538CL | MSGJOBQ | Job status | After submission |
| SXM538 | DATE10 / SGM526 / SXM505 / DAT507 / SGM525 | Setup, searches, validation | As per keys/loop |
| SXM539 | DATE10 / SST508 | Report date and names | Report run |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM538CL] --> MAIN[SXM538 RPG]
    MAIN --> FM[SXM538FM DSPF]
    MAIN --> APL2[SXMEAPL2]
    MAIN --> EXM[SGMEXML1]
    MAIN --> TBL[TBLSTR]
    MAIN --> SCH[SCHUAL, commented chain]
    CLP --> BATCH[SXM539 RPG]
    BATCH --> PRTF[SXM539RP PRTF]
    BATCH --> APL456[SXMEAPL5 / 4 / 6]
    BATCH --> MASTERS[SGMGRD, SGMBSE, SGMCCU, STCMST, SXMTCH, SXMCAN, SSTCMST]
    CLP --> AUTH[SGM580]
    CLP --> MENU16[MENU16]
    CLP --> MSG[MSGJOBQ]
    MAIN --> UTILS[DATE10, DAT507, SGM525, SGM526, SXM505, SGM527]
    BATCH --> SST508[SST508]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| SXM538CL | CLP | Controller | Available |
| SXM538 | RPG OPM | Selection screen | Available |
| SXM538FM | DSPF | Display file | Available |
| SXM539 | RPG OPM | Batch report | Available (companion) |
| SXM539RP | PRTF | Printer file | Available (companion) |
| TBLSTR | PF | School/Store Master | Available (MMSRC) |
| SCHUAL | PF | User Access Level Control | Available (staged) |
| SXMEAPL2/4/5/6 | LF (inferred) | Exam application orderings | Not found (not staged) |
| SGMEXML1 | LF | Examination Master | Not found (not staged) |
| SGMGRD | PF | Grade Master | Not found (not staged) |
| SGMBSE | PF | Instrument Base | Available (staged) |
| SGMCCU | PF | Course Unit | Available (staged) |
| SXMCAN | PF | Exam Candidate | Available (staged) |
| STCMST | PF | Teacher Master | Available (staged in SST930 folder) |
| SXMTCH | PF | External Teacher | Not found (not staged) |
| SSTCMST | PF | Student Master | Not found (not staged) |
| MENUCTL | PF | System Control | Available (CTLSRC) |
| SGM580 / MENU16 / MSGJOBQ / DATE10 / DAT507 | RPG/CLP | Auth, options, job status, dates | Available (CTLSRC/SCSRC) |
| SGM525 / SGM526 / SGM527 / SST508 | RPG | Validation, search, access, names | Available (_SUBPROGRAMS) |
| SXM505 | RPG | Exam code search | Not found |

---

## 21. Logical Architecture

SXM538CL/SXM538/SXM539 follows the standard JDA three-part pattern:

**Tier 1 -- Controller (CLP):** SXM538CL handles authentication (SGM580), calls the
screen program, then performs the batch submission (MENU16 queue lookup + SBMJOB) and
job status (MSGJOBQ). It is the only component that submits a job.

**Tier 2 -- Selection Program (OPM RPG):** SXM538 contains all screen logic, searches,
and validation. It communicates the outcome back through by-reference parameters
(KEY1='KA'/'KG', SEL, PERIOD, EXMNUM) rather than returning a cancel code.

**Tier 3 -- Report Program (OPM RPG, batch):** SXM539 is a standalone batch program
that reads the application orderings, resolves all master data, and writes the printer
file. It is independent of the screen program (separate parameters, no shared files
beyond the database).

**Shared Utilities:** DATE10, DAT507, SGM525, SGM526, SGM527, SST508, MENU16, MSGJOBQ.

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
| SXM538 RPG source lines | 310 |
| SXM539 RPG source lines | 274 |
| SXM538 subroutines | 0 (in-line validation) |
| SXM539 subroutines | 3 (INIT, OVRFLW, PRTDTA) |
| SXM538 external calls | 6 active (DATE10, SGM526, SXM505, DAT507, SGM525; SGM527 commented out) |
| SXM539 external calls | 2 (DATE10, SST508) |
| SXM538 files accessed | 4 + workstation (MENUCTL, SCHUAL, SXMEAPL2, SGMEXML1, TBLSTR) |
| SXM539 files accessed | 12 + printer (MENUCTL, SGMGRD, SGMBSE, SSTCMST, STCMST, SXMTCH, SXMCAN, TBLSTR, SXMEAPL5/4/6, SGMCCU, SXM539RP) |
| Indicators (SXM538) | *IN21, *IN22, *IN23, *IN24, *IN25, *IN26, *IN28 (cleared, unused), *IN88/*IN89 (DSPF only), *IN55, *IN89, *IN94, *IN95, *IN96, *IN98, *IN99, KA, KB, KC, KG, LR |
| Error messages | 9 assigned in SXM538 (of 15); 3 labels reused in SXM539 |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Partly commented authority block | As in SXM535: 07032-stamped CHAIN SCHUAL and CALL SGM527 are commented out while the active test `OUTCDA IFNE 'Y'` remains; OUTCDA is not declared in the staged source. The staged member as-is would not pass compile-time name resolution; the live member may differ. |
| By-reference screen-to-CL contract | SXM538 returns its outcome via by-reference parameters (KEY1, SEL, PERIOD, EXMNUM) instead of a CL cancel code; SXM538CL tests &KEY1 for 'KA'. |
| ERR array reused as labels | SXM539 reuses ERR,1-3 as the "Sorting By:" header labels instead of a separate literal array. |
| Report header mislabel | SXM539's header comment block reads "Program Name : SXM534" -- a copy artefact; the program is SXM539 (called as SXM539 by SXM538CL). |
| Three physical sort orderings | Three logical orderings (SXMEAPL5/4/6) of the same application data are maintained for the three sort options. |
| Grade-driven exam filtering | SXM539 filters records through the Grade Master (exam number equality) rather than comparing the exam number on the application record directly. |
| 050819 school-to-exam-centre change | The 050819 stamp changed STSHRT (short name) to STRNAM (full name) for the screen label and re-labelled the screen field as "Exam Centre". |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SXMEAPL2/4/5/6 | Not staged; key layouts of the sort orderings inferred from SXM539 |
| SGMEXML1, SGMGRD, SXMTCH, SSTCMST | Not staged; fields inferred from program usage |
| SXM505 | Not staged; search behaviour unknown |
| MENU16 option 8228 | Option table not staged; destination queue unknown |

### 23.4 Commented-out / removed code

- SXM538 lines 156-168: `KEYSTR CHAIN SCHUAL`, `MOVEL *BLANK OUTCDA`, `CALL SGM527
  PARM INNUMB, QNUSR#, STRNO, QTRNUM, OUTCDA`, `ENDDO` commented out (07032 stamp);
  active `OUTCDA IFNE 'Y'` test remains.
- SXM538 lines 66, 96, 145: original `MOVEL STSHRT STRDSC` lines commented out and
  replaced with `MOVEL STRNAM STRDSC` (050819 stamp).
- SXM539 line 44: `F*XMEAPL4IF ...` -- a duplicate file specification for SXMEAPL4
  commented out (the active one is at line 47).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| SXMEAPL2 | Unknown | LF (inferred) | Candidates exist gate | Not found |
| SXMEAPL5 | Unknown | LF (inferred) | Sort option 1 ordering | Not found |
| SXMEAPL4 | Unknown | LF (inferred) | Sort option 2 ordering | Not found |
| SXMEAPL6 | Unknown | LF (inferred) | Sort option 3 ordering | Not found |
| SGMEXML1 | Unknown | LF | Examination Master | Not found |
| TBLSTR | BIBASSRC/MMSRC | PF | School/Store Master | Available (MMSRC) |
| SGMGRD | Unknown | PF | Grade Master | Not found |
| SGMBSE | BIBASSRC (staged) | PF | Instrument Base | Available |
| SGMCCU | BIBASSRC (staged) | PF | Course Unit | Available |
| STCMST | BIBASSRC (staged) | PF | Teacher Master | Available (staged in SST930 folder) |
| SXMTCH | Unknown | PF | External Teacher | Not found |
| SXMCAN | BIBASSRC (staged) | PF | Exam Candidate | Available |
| SSTCMST | Unknown | PF | Student Master | Not found |
| SCHUAL | BIBASSRC (staged) | PF | User Access Level Control | Available |
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control | Available (CTLSRC) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| SXM538CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| SXM538 | BIBASSRC/SCSRC | RPG OPM | Selection screen | Available |
| SXM539 | BIBASSRC/SCSRC | RPG OPM | Batch report | Available |
| SGM580 | BIBASSRC/SCSRC | RPG OPM | Auth gate | Available |
| MENU16 | BIBASSRC/CTLSRC | CLP/RPG | Option lookup | Available (CTLSRC) |
| MSGJOBQ | BIBASSRC/CTLSRC | CLP/RPG | Job status | Available (CTLSRC) |
| DATE10 | BIBASSRC/CTLSRC | RPG OPM | Date utility | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | RPG OPM | Date format | Available (CTLSRC) |
| SGM525 | BIBASSRC (staged) | RPG OPM | Calendar validation | Available |
| SGM526 | BIBASSRC (staged) | RPG OPM | Store search | Available |
| SXM505 | Unknown | RPG OPM | Exam code search | Not found |
| SGM527 | BIBASSRC (staged) | RPG OPM | School access check | Available |
| SST508 | BIBASSRC (staged) | RPG OPM | Name assembly | Available |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| SXM538FM | BIBASSRC/SCSRC | SXM538 | Available |
| SGM526FM | BIBASSRC (staged) | SGM526 | Available |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| SXM539RP | BIBASSRC/SCSRC | SXM539 | Available |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 7 | 8 | 15 |
| Programs | 12 | 1 (SXM505) | 13 |
| Display Files | 2 | 0 | 2 |
| Printer Files | 1 | 0 | 1 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Staged Path | Notes |
|---|---|---|---|---|
| SXM538CL | CLP | 69 | 01_SOURCE_FILE\SXM538_Exam_Candidate_Application_Listing\SXM538CL.CLP | Controller with batch submission |
| SXM538 | RPG OPM | 310 | 01_SOURCE_FILE\SXM538_Exam_Candidate_Application_Listing\SXM538.RPG | Selection screen; 07032/050819 stamps |
| SXM538FM | DDS DSPF | 93 | 01_SOURCE_FILE\SXM538_Exam_Candidate_Application_Listing\SXM538FM.DSPF | SCRN1; last TS 20190805 TAYLH |
| SXM539 | RPG OPM | 274 | 01_SOURCE_FILE\SXM538_Exam_Candidate_Application_Listing\SXM539.RPG | Batch report; header mislabels it SXM534 |
| SXM539RP | DDS PRTF | 176 | 01_SOURCE_FILE\SXM538_Exam_Candidate_Application_Listing\SXM539RP.PRTF | 132-column report; TS 20110214 TEECH |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2: menu-name title, full BR/US embedding, embedded ERD (section 9A), mermaid-only diagrams |

---

## Appendix D: Program Call Matrix

### D.1 SXM538CL (5 called programs/commands)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, MINLVL=1, &INNBR, &USRLVL, 'SXM538', &CANCOD, &STRNUM, &SPELVL | Authentication |
| 2 | SXM538 | &INNBR, &STRNUM, &PERIOD, &EXMNUM, &SEL, &KEY1 (by reference) | Selection screen |
| 3 | MENU16 | 8228, &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Print job queue name |
| 4 | SXM539 (via SBMJOB) | &STRC, &PERC, &EXMC, &SEL | Report batch job |
| 5 | MSGJOBQ | 'SXM539' | Job status message |

### D.2 SXM538 (6 external calls; 1 commented)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | DATE10 | SCDATE | Current date |
| CF02 | SGM526 | INNUMB, STRNO | Store search |
| CF03 | SXM505 | EXAM | Exam code search |
| Cmd07 validation | DAT507 | XYYMM, 'YMD', 'DMY', ZYYMM | Month date conversion |
| Cmd07 validation | SGM525 | ZYYMM, ERRFDT | Calendar month check |
| Cmd07 authority | SGM527 | INNUMB, QNUSR#, STRNO, QTRNUM, OUTCDA | School access check (commented out) |

### D.3 SXM539 (2 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| INIT | DATE10 | SCDATE | Report date |
| PRTDTA (candidate) | SST508 | SSFNAM/SSLNAM/SSONAM or SXCFNA/SXCLNA/SXCONA, SNAME | Candidate name assembly |
| PRTDTA (teacher) | SST508 | SXFNAM/SXLNAM/SXONAM or STFNAM/STLNAM/STONAM, SNAME | Teacher name assembly |

### D.4 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 13 (SXM538CL, SXM538, SXM539, SGM580, MENU16, MSGJOBQ, DATE10, DAT507, SGM525, SGM526, SXM505, SGM527, SST508) |
| Programs available | 12 of 13 (SXM505 not found) |
| Total database files | 15 (7 available, 8 not found) |
| Total display files | 2 |
| Total printer files | 1 |

---

*End of SXM538 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SXM538_Exam_Candidate_Application_Listing\**
*Document standard: Business View v2 | December 2026*
