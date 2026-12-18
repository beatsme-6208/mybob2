# STC587 -- Teachers Six Months Teaching Hours
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** 1 -- Music School Administration | **Module:** Teacher (Teaching Hours Summary)
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400
> **Generated:** December 2026

---

## Diagram Files

The following diagrams are provided in this document as Mermaid source blocks plus
placeholders showing exactly where the rendered image should be inserted. Images are to be
created separately.

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 12.7 |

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

STC587 is the Teachers Six Months Teaching Hours summary module for the Yamaha Music
(Asia) AS/400 School Administration System. It is an **interactive job-submission screen**
with a CL controller: the user defines the scope of a six-month teaching-hours summary run
(school base, course base, report month as at), selects which of three report variants to
include, and optionally schedules the run for a future date and time. On Accept, the
controller submits batch job **TCH_SUM** (program STC588JQ) with the validated inputs and
the name of a private work-file member holding the selections.

Key design elements:

- **Private selection members:** STC587CL obtains a unique member name (MBRGET), adds it to
  both selection work files (ADDMBR: WRKDLC = school scope, WRKDPT = course scope) and
  overrides both files to it (OVRDBF). Every selection written during the session -- by
  the interactive program or by the multi-select programs -- lands in that member, which is
  passed to the batch job. On Cancel (F1) both members are deleted (ZAPMBR) and nothing is
  submitted.
- **School authority:** a specific school base must exist in the School Base table and pass
  the SGM527 authority check for the logged-in user ("You are not authorised to access this
  school." otherwise). A blank school base expands to **all schools the user is authorised
  for** (SGM527 checked per store; unauthorised stores silently skipped, marker 'A').
- **Course base:** a specific course base must exist in the Course Base table; blank means
  **all course bases** (every SGMBSE row written; no authority check applies).
- **Month as at:** defaults to the current system month; required; valid YYYYMM; not in the
  future.
- **Reports:** at least one of "1. By Teacher #", "2. By School Base, Course Base",
  "3. By Course Base, School Base" must be marked "X".
- **Scheduling:** Run at Date and Run at Time must both be blank (immediate) or both
  entered; the date must not be before today; if scheduled for today the time must not be
  earlier than the current system time.
- **No SGM580 auth gate:** neither STC587CL nor STC587 calls SGM580; entry is controlled by
  the calling menu and IBM i object authority.

The batch job program STC588JQ and the multi-select course base program SST681 were NOT
staged; the report content produced by the batch run is **Unable to determine from source
code.**

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC587 | RPG OPM | 491 | BIBASSRC/SCSRC | Interactive selection screen + validation + selection writes |
| STC587CL | CLP | 77 | BIBASSRC/SCSRC | Controller: member setup, batch submission, cancel cleanup |
| STC587FM | DDS DSPF | 117 | BIBASSRC/SCSRC | Display file (SCRN1 selection panel) |
| STC588JQ | RPG | (n/a) | -- | Batch job TCH_SUM -- NOT STAGED |
| SST681 | RPG | (n/a) | -- | Multi-select course base -- NOT STAGED |

### 1.2 Scope

This document covers all staged source members for the STC587 family (STC587, STC587CL,
STC587FM) and the documented call tree. STC588JQ (the batch job) and SST681 (multi-select
course base) were not staged; their behaviour is documented only from the call signatures
and comments in the staged source.

---

## 2. Program Overview

### 2.1 STC587CL -- Controller CLP

| Attribute | Value |
|---|---|
| Program Name | STC587CL |
| Program Type | CLP |
| Written | 14 Oct 2002, Janice Tay; amended 27 Apr 2005 |
| Purpose | Prepare private work-file members; call STC587; on ACCEPT submit batch job TCH_SUM (STC588JQ) to the queue from system option 9322; on CANCEL delete the members |
| Parameters | None |
| Calls | MBRGET, ADDMBR (x2), OVRDBF (x2), STC587, MENU16, MSGJOBQ, SBMJOB (STC588JQ), ZAPMBR (x2, cancel path) |
| Variables | &MBR1 (member name), &ASYM/&ASYMC (month as at), &REP1-3 (report flags), &XRUNDT/&XRUNTM (run at date/time), &CANCOD ('ACCEPT  '/'CANCEL  '), &RUNQ (job queue) |

### 2.2 STC587 -- Interactive RPG

| Attribute | Value |
|---|---|
| Program Name | STC587 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 491 |
| Purpose | Selection panel: capture/validate scope and schedule; write selections to work-file members |
| Entry Parameters | WASYM (6 0) month as at, WREP1/WREP2/WREP3 report flags, WRUNDT (6 0) run at date, WRUNTM run at time, CANCOD (8) accept/cancel -- all passed back to STC587CL |
| Subroutines | INIT (defaults + system date), CHKSTR (school validation + SGM527), CHKBSE (course base validation), WRTDTA (write selections) |
| Files Accessed | STC587FM (WORKSTN), MENUCTL (read), MENUPRF (chain), TBLSTR (read/scan), SGMBSE (read/scan), WRKDPT (UF/A, member), WRKDLC (UF/A, member), SCHUAL (defined; commented-out code only) |
| External Calls | DAT508, DAT507, SST632, SST681, SGM527, SGM525, DAT506, DAT505, IDATE, DATCHG, DATE10, DATGET |
| Indicators | KA (F1 cancel), KC (F3 multi school), KD (F4 multi course base), KG (F7 accept), 21 (school error), 22 (school write-protect/multi), 23 (course error), 24 (course write-protect/multi), 25, 27 (month error), 28/29/30 (report fields), 31 (date error), 32 (time error), 91 (commented SCHUAL chain), 97 (user not found), 98 (end of read), 99 (record found), LR |

### 2.3 STC587FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC587FM |
| File Type | DDS Display File (DSPF) |
| Lines | 117 |
| Record Formats | SCRN1 (single panel, 24x80 DS3, KEEP, BLINK) |
| Screen TEXT | 'Event performance reporting selection screen' (stale text from another module -- see Section 23) |
| Title | TITLE field shows TTL,1 = 'Teachers Six Months Teaching Hours' |
| Last Modified | 20050513 (TS stamp in STC587FM) |

---

## 3. Functional Specification

### 3.1 STC587CL -- Controller Flow

| Field | Description |
|---|---|
| Function Name | STC587CL mainline |
| Description | Sets up private work-file members, runs the interactive screen, submits or cancels the batch job |
| Trigger | Called from the menu |
| Processing | 1. CALL MBRGET -> &MBR1 (unique member name). 2. CALL ADDMBR PARM('WRKDPT' &MBR1); CALL ADDMBR PARM('WRKDLC' &MBR1). 3. OVRDBF FILE(WRKDPT) MBR(&MBR1); OVRDBF FILE(WRKDLC) MBR(&MBR1). 4. CALL PGM(STC587) PARM(&ASYM &REP1 &REP2 &REP3 &XRUNDT &XRUNTM &CANCOD). 5. IF &CANCOD = 'CANCEL  ' -> END1: CALL ZAPMBR PARM('WRKDPT  ' &MBR1); CALL ZAPMBR PARM('WRKDLC  ' &MBR1); ENDPGM. 6. DLTOVR FILE(*ALL); &CTLQS = 9322; CALL MENU16 -> &CTLQAL = &RUNQ (job queue). 7. &ASYMC = &ASYM (character form). 8. IF &XRUNDT = 0 -> SCREEN1: SBMJOB CMD(CALL PGM(STC588JQ) PARM(&ASYMC &REP1 &REP2 &REP3 &MBR1)) JOB(TCH_SUM) JOBQ(&RUNQ); CALL PGM(MSGJOBQ) PARM('TCH_SUM   '). 9. ELSE: &XSCHDT = &XRUNDT; &XSCHTM = &XRUNTM; SBMJOB ... JOB(TCH_SUM) JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM); CALL MSGJOBQ 'TCH_SUM'. 10. END: ENDPGM. |
| Notes | No SGM580 or other auth call anywhere in the CLP. The scheduled branch (line 63-66) writes `CALL MSGJOBQ 'TCH_SUM'` without PGM()/PARM() qualifiers -- see Section 23. |

### 3.2 STC587 -- Mainline (Start-Up and Defaults)

| Field | Description |
|---|---|
| Function Name | Mainline |
| Description | Reads the header, resolves the user number, gets the system date/month, initialises defaults, then loops the SCRN1 panel |
| Trigger | Program entry (called by STC587CL) |
| Inputs | None |
| Processing | 1. OPEN MENUCTL; CHAIN key 1 (99); CLOSE. 2. CALL DAT508 -> SCDATE; DAT507 DMY->YMD -> WSYSD; WSYSYM = WSYSD DIV 100 (system month). 3. CHAIN MENUPRF on USERID (SDS 254-263): if found (N97) INUSR# = MENUSR, else INUSR# = 0. 4. EXSR INIT: MTRNUM='N'; MCRBSE='N'; TITLE = TTL,1 ('Teachers Six Months Teaching Hours'); WGBBSD = DSC,1 ('(Blank = all)'); WTRNAM = DSC,2 ('(Blank = all authorised schools)'); CALL DATGET -> QDATE; DATCHG SYS->YMD -> XDATE/XCENT (current date/century); CALL DATE10 -> SCDATE; DAT507 DMY->YMD -> SYSDAT; WASYM = SYSDAT DIV 100 (default month as at = current month). 5. Loop (START tag): EXFMT SCRN1; MOVE *BLANKS ERROR; SETOF 21/22/23/25; MOVE *IN,27 = '00000000' (clear 27-34). Route keys (3.3). |
| Files Used | MENUCTL (chain), MENUPRF (chain) |
| Programs Called | DAT508, DAT507, DATGET, DATCHG, DATE10 |

### 3.3 STC587 -- SCRN1 Key Routing

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Routing |
| Description | Routes processing based on which key was pressed |
| Trigger | Each EXFMT SCRN1 return |
| Processing | **F1 (*INKA):** CANCOD = 'CANCEL  '; GOTO ENDPGM (controller deletes members, exits). **F3 (*INKC -- Multi School):** CALL SST632 PARM(*BLANK -> MTRNUM); if MTRNUM = 'Y': WTRNUM = 0; WTRNAM blank; SETON 22 (write-protect); WTRNAM = DSC,3 ('Multi-selected'); ELSE SETOF 22; WTRNAM = DSC,2; MTRNUM = 'N'. Falls through to the validation gauntlet below. **F4 (*INKD -- Multi Course Base):** CALL SST681 PARM(*BLANKS -> MCRBSE); if MCRBSE = 'Y': SETON 24; WGBBSD = DSC,3; ELSE SETOF 24; WGBBSD = DSC,1; MCRBSE = 'N'; UNLCK WRKDPT; GOTO START. **Validation (on every pass):** if N22 EXSR CHKSTR; if N24 EXSR CHKBSE; month as at checks (WASYM = 0 -> ERR,6; SGM525 -> ERR,7; DAT506 year range -> utility message; WASYM > WSYSYM -> ERR,8); report check (WREP1/2/3 all NE 'X' -> SETON 28/29/30, MOVE ERR,11); schedule checks (both zero -> SKIP; WWRUND = 0 -> ERR,2; else DAT505/IDATE -> ERR,2; DAT506 -> utility message; DATCHG; date < today -> ERR,3; WRUNTM = 0 -> ERR,4; WRUNTM < 0 or > 235959 -> ERR,5; minutes/seconds > 59 -> ERR,5; scheduled today and WRUNTM < system time -> ERR,5). **F7 (KG):** EXSR WRTDTA; CANCOD = 'ACCEPT  '; GOTO ENDPGM. Otherwise NKG -> GOTO START (redisplay). |
| Programs Called | SST632, SST681, SGM525, DAT506, DAT505, IDATE, DATCHG, DAT507 |

### 3.4 STC587 Subroutine: CHKSTR (School Base Validation)

| Field | Description |
|---|---|
| Function Name | CHKSTR |
| Description | Validates the entered school base: existence and user authority |
| Trigger | Each pass when indicator 22 is off (school field not multi-selected) |
| Processing | 1. If WTRNUM = 0: WTRNAM = DSC,2 ('(Blank = all authorised schools)'). 2. Else CHAIN TBLSTR on WTRNUM (99): if not found -> MOVE ERR,1 ('School selected does not exist.'), SETON 21, GOTO START. 3. If found: WTRNAM blanked then = STRNAM. 4. CALL SGM527 PARM(INUSR#) PARM(STRNUM) PARM(OUTCDA): if OUTCDA = 'Y' -> SETOF 21 (valid); ELSE MOVE ERR,10 ('You are not authorised to access this school.'), SETON 21, GOTO START. The old direct `KEYSTR CHAINSCHUAL` check (modification 01032) is commented out at lines 398-399 and replaced by the SGM527 call (01032C). |
| Files Used | TBLSTR (chain) |
| Programs Called | SGM527 |

### 3.5 STC587 Subroutine: CHKBSE (Course Base Validation)

| Field | Description |
|---|---|
| Function Name | CHKBSE |
| Description | Validates the entered course base: existence only (no authority check) |
| Trigger | Each pass when indicator 24 is off |
| Processing | 1. If WGBNUM = 0: WGBBSD = DSC,1 ('(Blank = all)'). 2. Else CHAIN SGMBSE on WGBNUM (99): if not found -> MOVE ERR,9 ('Course Base selected does not exist.'), SETON 23, GOTO START. 3. If found: WGBBSD = SGBBSD; SETOF 23. |
| Files Used | SGMBSE (chain) |

### 3.6 STC587 Subroutine: WRTDTA (Write Selections)

| Field | Description |
|---|---|
| Function Name | WRTDTA |
| Description | Writes the accepted selections into the private work-file members |
| Trigger | F7 (Accept) after all validations pass |
| Processing | **School block (skipped while *IN22 on -- multi-selected):** if WTRNUM <> 0: MTRNUM = 'Y'; WSTORE = WTRNUM; CHAIN WRKDLC (99); if not found -> WRITER RWRKDLC (one row for the chosen school). If WTRNUM = 0 (blank): MTRNUM = 'A'; SETLL TBLSTR *LOVAL; READ TBLSTR loop (98): for each store -- MOVEL *BLANK OUTCDA; CALL SGM527(INUSR#, STRNUM -> OUTCDA); if OUTCDA = 'Y': CHAIN WRKDLC on STRNUM (99); if not found -> WSTORE = STRNUM; WRITER RWRKDLC. (The old SCHUAL-based loop guard is commented out at lines 319-320.) **Course block (skipped while *IN24 on):** if WGBNUM <> 0: CHAIN SGMBSE on WGBNUM (98/99); MCRBSE = 'Y'; ASNUM = SGBNUM; IDEPT/ISDEPT/ICLAS/ISCLAS = 0; CHAIN WRKDPT on ASNUM (99); if not found -> WRITER RWRKDPT. If WGBNUM = 0: SETLL SGMBSE *LOVAL; READ loop (98): for every course base -- MCRBSE = 'Y'; ASNUM = SGBNUM; dept/class fields = 0; CHAIN WRKDPT; WRITER if not found. |
| Files Used | TBLSTR (scan), SGMBSE (scan), WRKDLC (chain/write), WRKDPT (chain/write) |
| Programs Called | SGM527 (per store, blank-all expansion) |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (STC587CL) | Member setup/teardown; batch submission; job queue resolution | STC587 return values | SBMJOB TCH_SUM; ZAPMBR on cancel | MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ, STC588JQ |
| Screen Controller (STC587 mainline) | Drive SCRN1; route keys; clear errors | User keystrokes | Panel display; validation results | MENUCTL, MENUPRF, date utilities |
| Initialiser (INIT) | Defaults: month as at, hint texts, system date | System date | WASYM, TITLE, WTRNAM, WGBBSD, XDATE/XCENT | DATGET, DATCHG, DATE10, DAT507 |
| School Validator (CHKSTR) | Existence + SGM527 authority for the entered school | WTRNUM, INUSR# | WTRNAM, indicators 21/22 | TBLSTR, SGM527 |
| Course Validator (CHKBSE) | Existence for the entered course base | WGBNUM | WGBBSD, indicator 23 | SGMBSE |
| Selection Writer (WRTDTA) | Write accepted scope into private members | WTRNUM, WGBNUM, INUSR# | WRKDLC/WRKDPT rows | TBLSTR, SGMBSE, WRKDLC, WRKDPT, SGM527 |
| Multi-Select Delegates | Populate selections for multi-scope | F3/F4 keys | Work-file member rows; screen flags | SST632, SST681 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **STC587CL** creates the private member (MBRGET), adds it to WRKDPT/WRKDLC (ADDMBR),
   and overrides both files to it (OVRDBF), then calls **STC587**.
2. **STC587** reads the header, resolves INUSR# from MENUPRF, gets the system date, and
   defaults the month as at to the current month (INIT). SCRN1 is displayed.
3. **F3/F4:** SST632/SST681 open; the chosen schools/course bases are written directly into
   the private members; the screen fields show "Multi-selected" (write-protected).
4. **F7 (Accept):** CHKSTR (school exists + SGM527), CHKBSE (course exists), month checks
   (required, valid, not future), report check (at least one X), schedule checks (both
   blank or both valid) run in order; the first failure redisplays the panel with its
   message.
5. On success, **WRTDTA** writes the selections: single school ('Y') or blank-all
   authorised schools ('A', SGM527 per store); single course base or all bases ('Y').
   CANCOD = 'ACCEPT  '.
6. **STC587CL** deletes the overrides, resolves the job queue (MENU16 option 9322), and
   submits **STC588JQ** as job TCH_SUM -- immediately (&XRUNDT = 0) or scheduled
   (SCDDATE/SCDTIME) -- then calls MSGJOBQ for 'TCH_SUM'.
7. **F1 (Return)** at any point: CANCOD = 'CANCEL  '; the controller skips submission and
   deletes both members (ZAPMBR).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC587CL start] --> B[MBRGET member name]
    B --> C[ADDMBR WRKDPT and WRKDLC; OVRDBF both]
    C --> D[CALL STC587]
    D --> E[INIT: month as at = current month; hints set]
    E --> F[Display SCRN1]
    F --> G{F1 Return?}
    G -- Yes --> H[CANCOD = CANCEL; ZAPMBR both members; exit]
    G -- No --> I{F3 Multi School?}
    I -- Yes --> J[CALL SST632 writes WRKDLC member; field shows Multi-selected]
    J --> N
    I -- No --> K{F4 Multi Course Base?}
    K -- Yes --> L[CALL SST681 writes WRKDPT member; field shows Multi-selected]
    L --> F
    K -- No --> M{F7 Accept?}
    M -- No --> F
    M -- Yes --> O[CHKSTR: school exists and SGM527 authorised]
    O --> P[CHKBSE: course base exists]
    P --> Q[Month as at: required valid not future]
    Q --> R[At least one report X]
    R --> S[Run at date and time validation]
    S --> T[WRTDTA: write selections to private members]
    T --> U[CANCOD = ACCEPT]
    U --> V[MENU16 option 9322: job queue]
    V --> W{Run at date entered?}
    W -- No --> X[SBMJOB STC588JQ job TCH_SUM immediate]
    W -- Yes --> Y[SBMJOB STC588JQ job TCH_SUM scheduled SCDDATE SCDTIME]
    X --> Z[CALL MSGJOBQ TCH_SUM; exit]
    Y --> Z
```

---

## 6. Decision Logic

### 6.1 Start-Up Defaults

| Condition | Action |
|---|---|
| MENUPRF chain on USERID finds the user | INUSR# = MENUSR |
| MENUPRF chain fails (97) | INUSR# = 0 |
| Always (INIT) | WASYM = current system month; WTRNAM = '(Blank = all authorised schools)'; WGBBSD = '(Blank = all)'; TITLE = 'Teachers Six Months Teaching Hours' |

### 6.2 Key Routing

| Condition | Action |
|---|---|
| F1 (KA) | CANCOD = 'CANCEL  '; exit (controller deletes members) |
| F3 (KC) | CALL SST632; 'Y' -> WTRNUM = 0, SETON 22, WTRNAM = 'Multi-selected'; else SETOF 22, WTRNAM = '(Blank = all authorised schools)' |
| F4 (KD) | CALL SST681; 'Y' -> SETON 24, WGBBSD = 'Multi-selected'; else SETOF 24, WGBBSD = '(Blank = all)'; UNLCK WRKDPT; GOTO START |
| F7 (KG) | Full validation; on success EXSR WRTDTA; CANCOD = 'ACCEPT  '; exit (controller submits batch) |
| Any other key | Clear errors/indicators; redisplay |

### 6.3 Validation Gauntlet (F7 and every pass)

| Condition | Action |
|---|---|
| Indicator 22 off | EXSR CHKSTR (school exists + SGM527) |
| Indicator 24 off | EXSR CHKBSE (course exists) |
| WASYM = 0 | ERR,6, SETON 27 |
| WASYM fails SGM525 | ERR,7, SETON 27 |
| WASYM fails DAT506 | Utility message, SETON 27 |
| WASYM > WSYSYM | ERR,8, SETON 27 |
| No report marked 'X' | ERR,11, SETON 28/29/30 |
| WWRUND = 0 and WRUNTM = 0 | SKIP (immediate run) |
| WWRUND = 0 (time entered) | ERR,2, SETON 31 |
| IDATE fails on WWRUND | ERR,2, SETON 31 |
| DAT506 fails on WWRUND | Utility message, SETON 31 |
| Scheduled date < current date | ERR,3, SETON 31 |
| WRUNTM = 0 (date entered) | ERR,4, SETON 32 |
| WRUNTM < 0 or > 235959, minutes > 59, seconds > 59 | ERR,5, SETON 32 |
| Scheduled today and WRUNTM < system time | ERR,5, SETON 32 |
| All pass, F7 | WRTDTA; CANCOD = 'ACCEPT  ' |

### 6.4 Selection Writing (WRTDTA)

| Condition | Action |
|---|---|
| Indicator 22 on (school multi-selected) | Skip school block -- SST632 already wrote the member |
| Indicator 22 off, WTRNUM <> 0 | Write one WRKDLC row (WSTORE = WTRNUM, marker 'Y') if not already present |
| Indicator 22 off, WTRNUM = 0 | Scan TBLSTR; for each store with SGM527 = 'Y': write WRKDLC row (marker 'A') if not present |
| Indicator 24 on (course multi-selected) | Skip course block -- SST681 already wrote the member |
| Indicator 24 off, WGBNUM <> 0 | Write one WRKDPT row (ASNUM = WGBNUM, marker 'Y', dept/class zeroed) if not present |
| Indicator 24 off, WGBNUM = 0 | Scan SGMBSE; write a WRKDPT row for every base (marker 'Y') if not present |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Start | STC587 entry (from CLP) | Defaults set; panel displayed |
| Panel displayed (SCRN1) | Key press | Routed per Section 6.2 |
| Multi-select active | F3/F4 return | Panel redisplays with 'Multi-selected' and write-protect |
| Validation error | Any failed check | Panel redisplays with ERR message + highlighted field |
| Accepted (F7, all valid) | WRTDTA + CANCOD='ACCEPT  ' | Program returns to CLP; batch submitted |
| Cancelled (F1) | CANCOD='CANCEL  ' | Program returns to CLP; members deleted; exit |

---

## 8. Business Rules

| ID | Rule | Source |
|---|---|---|
| BR-001 | Private work-file members (MBRGET/ADDMBR/OVRDBF) isolate each session's selections; member name passed to the batch job | STC587CL lines 33-40, 63-71 |
| BR-002 | No SGM580 auth gate in controller or RPG; entry via menu + object authority | STC587CL/STC587 (no such call) |
| BR-003 | Specific school must exist (ERR,1) and pass SGM527 (ERR,10) | CHKSTR |
| BR-004 | Blank school = all authorised schools (SGM527 per store, marker 'A'); unauthorised stores skipped silently | WRTDTA |
| BR-005 | Specific course base must exist (ERR,9); blank = all course bases; no authority check | CHKBSE, WRTDTA |
| BR-006 | Month as at: default current month; required (ERR,6); valid YYYYMM (ERR,7); year range (DAT506); not future (ERR,8) | INIT, mainline |
| BR-007 | At least one of the three report variants must be marked 'X' (ERR,11) | Mainline |
| BR-008 | Run at date/time: both blank (immediate) or both entered; date-only or time-only rejected (ERR,2/ERR,4) | Mainline |
| BR-009 | Scheduled date >= today; time 00:00:01-23:59:59 with valid minutes/seconds; not in the past when scheduled today (ERR,3/ERR,5) | Mainline |
| BR-010 | F3/F4 multi-select: SST632/SST681 write the members directly; STC587 shows 'Multi-selected', write-protects, and skips its own writes for that field | *INKC/*INKD, WRTDTA |
| BR-011 | F7 accept -> WRTDTA -> CANCOD='ACCEPT  ' -> CLP submits STC588JQ (job TCH_SUM, queue from MENU16 option 9322, immediate or scheduled) + MSGJOBQ; F1 -> CANCOD='CANCEL  ' -> CLP ZAPMBR both members | Mainline KG/*INKA; STC587CL |
| BR-012 | Selection markers: school 'Y' single / 'A' blank-all; course 'Y' always | WRTDTA |
| BR-013 | STC588JQ not staged -- batch report content Unable to determine from source code | staging inventory |

---

## 9. User Stories

The full user stories are in `STC587-User-Stories.md`. Summary:

| ID | Story | Rules |
|---|---|---|
| US-001 | Submit the Six-Month Teaching Hours Summary | BR-001, BR-011, BR-013 |
| US-002 | Restrict the Run to Schools I Am Authorised For | BR-003, BR-004 |
| US-003 | Restrict the Run to a Course Base | BR-005 |
| US-004 | Pick the Report Variants | BR-007 |
| US-005 | Set the Month As At | BR-006 |
| US-006 | Schedule the Run and Multi-Select Scope | BR-008, BR-009, BR-010 |
| US-007 | Accept Submits the Batch Job | BR-001, BR-011 |
| US-008 | Cancel Without Submitting | BR-001, BR-011 |

---

## 10. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | School exists | WTRNUM <> 0 and CHAIN TBLSTR not found (99) | ERR,1 "School selected does not exist." (ind 21) |
| V-002 | School authority | SGM527(INUSR#, STRNUM) <> 'Y' | ERR,10 "You are not authorised to access this school." (ind 21) |
| V-003 | Course base exists | WGBNUM <> 0 and CHAIN SGMBSE not found (99) | ERR,9 "Course Base selected does not exist." (ind 23) |
| V-004 | Month required | WASYM = 0 | ERR,6 "Month as at must not be blank !" (ind 27) |
| V-005 | Month format | SGM525 fails on the built date | ERR,7 "Month as at must be in YYYYMM format." (ind 27) |
| V-006 | Month year range | DAT506 fails | Utility message (ind 27) |
| V-007 | Month not future | WASYM > WSYSYM | ERR,8 "Month as at must be <= system month." (ind 27) |
| V-008 | Report selection | WREP1/2/3 all <> 'X' | ERR,11 "At least one report must be selected." (ind 28/29/30) |
| V-009 | Run date required with time | WWRUND = 0 and WRUNTM <> 0, or IDATE fails | ERR,2 "Invalid Run at Date entered." (ind 31) |
| V-010 | Run date year range | DAT506 fails on WWRUND | Utility message (ind 31) |
| V-011 | Run date not past | SCHCEN/SCHDAT < current | ERR,3 "Run at Date cannot be before Current Date." (ind 31) |
| V-012 | Run time required with date | WRUNTM = 0 and WWRUND <> 0 | ERR,4 "Run at Time can only be 0 if the Run at Date is blank." (ind 32) |
| V-013 | Run time range | WRUNTM < 0, > 235959, minutes > 59, seconds > 59 | ERR,5 "Invalid Run at Time entered." (ind 32) |
| V-014 | Run time not past (today) | Scheduled today and WRUNTM < system time | ERR,5 (ind 32) |

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Run Scope | The school/course/month/report choices | WTRNUM, WGBNUM, WASYM, WREP1-3 | (screen) | CHKSTR, CHKBSE, mainline |
| Schedule | Optional run timing | WWRUND, WRUNTM | (screen) | Mainline schedule validation |
| School Base Selection | Per-school row in the private member | WSTORE, marker 'Y'/'A' | WRKDLC member | WRTDTA, SST632 |
| Course Base Selection | Per-base row in the private member | ASNUM, marker 'Y', zeroed dept/class | WRKDPT member | WRTDTA, SST681 |
| Batch Submission | The submitted job | &ASYMC, &REP1-3, &MBR1, &RUNQ, SCDDATE/SCDTIME | (job queue) | STC587CL |
| User Authority Context | Internal user number for SGM527 | INUSR# | MENUPRF | CHKSTR, WRTDTA |

---

## 12. Database Analysis

### 12.1 WRKDLC -- School Base Selection (private member)

Shared work file, DDS text 'Delivery Charge Work File'. STC587CL adds a private member
(ADDMBR) and overrides the file to it; the member name is passed to STC588JQ.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | WSTORE | Numeric 3,0 | 1st key | The selected school base |
| Billing Dept | WDEPT | Numeric 3,0 | 2nd key | Not set by this module |
| Total Charges | WCHARG | Numeric 9,2 | -- | Unused |
| Type D/T/O Charges | WCAMTD, WCAMTT, WCAMTO | Numeric 9,2 | -- | Unused |
| Selection Mode Marker | MTRNUM (per program code; not in the staged .pf -- see Section 23.4) | Character 1 | -- | 'Y' single / 'A' blank-all / 'N' none |

### 12.2 WRKDPT -- Course Base Selection (private member)

Shared work file, DDS text 'Vendor/Dept/Sub Dept as Key'; fields reference INVMST
(REF(INVMST)). Same private-member mechanism.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Base Number | ASNUM | Numeric (INVMST vendor number layout) | 1st key | Written from SGMBSE.SGBNUM |
| Dept / Sub Dept | IDEPT, ISDEPT | Numeric | keys | Zeroed |
| Class / Sub Class | ICLAS, ISCLAS | Numeric | keys | Zeroed |
| Item Number | INUMBR | Numeric | key | Not set |
| Selection Mode Marker | MCRBSE (per program code; not in the staged .pf -- see Section 23.4) | Character 1 | -- | 'Y' when written by this module |

### 12.3 TBLSTR -- School Base Table

Read-only. Chained (single entry) and scanned in full (blank-all expansion, each store
checked with SGM527). Fields used: STRNUM (3 0, key), STRNAM (30). Source:
01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf.

### 12.4 SGMBSE -- Course Base Master

Read-only. Chained (single entry) and scanned in full (blank-all expansion). Fields used:
SGBNUM (key), SGBBSD (40). Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\SGMBSE.pf.

### 12.5 MENUPRF -- User Profile

Read-only. CHAIN on the IBM i user id: INUSR# = MENUSR (5 0) or 0. Source:
01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

### 12.6 MENUCTL -- System Control

Read-only. CHAIN key 1: CTLCTR (40) centred name, CTLSCR (78) footer. Source:
01_SOURCE_FILE\SGM537_Course_Base_Administration\MENUCTL.pf.

### 12.7 SCHUAL -- School User Access (dormant)

Declared in the F-spec (01032) but referenced only by commented-out code (lines 319-320,
398-399: the old KEYSTR CHAINSCHUAL guard, replaced by the SGM527 call in 01032C). No
active read/write. Source: 01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf.

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_BASE_SELECTION {
        number StoreNumber PK
        string SelectionModeMarker
        number BillingDept
    }
    COURSE_BASE_SELECTION {
        number CourseBaseNumber PK
        number Dept
        number SubDept
        number Class
        number SubClass
        string SelectionModeMarker
    }
    SCHOOL_BASE {
        number BaseNumber PK
        string BaseName
    }
    COURSE_BASE {
        number BaseNumber PK
        string BaseDescription
    }
    TEACHING_HOURS_SUMMARY_JOB {
        number MonthAsAt
        string ReportFlags
        string SelectionMemberName
    }
    SCHOOL_BASE_SELECTION }o--|| SCHOOL_BASE : "selects"
    COURSE_BASE_SELECTION }o--|| COURSE_BASE : "selects"
    TEACHING_HOURS_SUMMARY_JOB ||--o{ SCHOOL_BASE_SELECTION : "reads via member"
    TEACHING_HOURS_SUMMARY_JOB ||--o{ COURSE_BASE_SELECTION : "reads via member"
```

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Controller setup | (none) | MBRGET -> &MBR1; ADDMBR; OVRDBF | Private members in WRKDPT/WRKDLC |
| Defaults | System date | DATGET/DATCHG/DATE10/DAT507; MENUPRF chain | WASYM, INUSR#, hint texts |
| Scope capture | User entries | CHKSTR (TBLSTR + SGM527); CHKBSE (SGMBSE) | Validated WTRNUM/WGBNUM + names |
| Multi-select | F3/F4 | SST632/SST681 write members directly | Member rows; 'Multi-selected' flags |
| Accept | All fields | WRTDTA | WRKDLC/WRKDPT member rows; CANCOD='ACCEPT  ' |
| Submission | &ASYMC, &REP1-3, &MBR1, &XRUNDT/&XRUNTM | MENU16(9322) -> &RUNQ; SBMJOB STC588JQ [+SCDDATE/SCDTIME]; MSGJOBQ | Batch job TCH_SUM |
| Cancel | CANCOD='CANCEL  ' | ZAPMBR both members | Members deleted; no job |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection Panel (STC587FM, record format: SCRN1)

**Screen id:** 'STC587' (row 1, col 3, WHT) | **TEXT:** 'Event performance reporting
selection screen' (stale -- see Section 23) | **Size:** 24x80 DS3, KEEP, BLINK
**Function keys:** CF01, CF03, CF04, CF07

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'STC587' | Literal | Program identifier |
| 1 | 20 | CTLCTR (40A) | Output | System name centred, DSPATR(RI) |
| 1 | 65/71 | 'Date:' / SCDATE (8Y,0) | Output | System date, EDTWRD '  /  /    ', YELLOW |
| 2 | 20 | TITLE (40A) | Output | 'Teachers Six Months Teaching Hours', DSPATR(RI) |
| 2 | 65/71 | 'Time:' / TIME | Output | Current time, YELLOW |
| 6 | 9 | 'School Base:' | Literal | WHITE |
| 6 | 23 | WTRNUM (3Y,0) | Input/Output | School number, EDTCDE(4), TEAL; ind 21: RI+PC; ind 22: ND+PR (write-protect when multi-selected); N22: UL |
| 6 | 29 | WTRNAM (40A) | Output | School name / hint / 'Multi-selected' |
| 8 | 9 | 'Course Base:' | Literal | WHITE |
| 8 | 23 | WGBNUM (3Y,0) | Input/Output | Course base number, EDTCDE(4); ind 23: RI+PC; ind 24: ND+PR; N24: UL |
| 8 | 29 | WGBBSD (40A) | Output | Description / '(Blank = all)' / 'Multi-selected', YELLOW |
| 10 | 9 | 'Report Month As At:' | Literal | WHITE |
| 10 | 29 | WASYM (6Y,0) | Input/Output | YYYYMM, EDTCDE(4), TEAL, UL; ind 27: RI+PC; hint '(YYYYMM)' at 10,37 |
| 12 | 9 | 'Report(s) Include :' | Literal | WHITE |
| 13 | 30 | WREP1 (1A) | Input/Output | '1. By Teacher #' at 13,33 GREEN; ind 28: RI+PC, TEAL |
| 14 | 30 | WREP2 (1A) | Input/Output | '2. By School Base, Course Base' at 14,33 GREEN; ind 29: RI+PC |
| 15 | 30 | WREP3 (1A) | Input/Output | '3. By Course Base, School Base' at 15,33 GREEN; ind 30: RI+PC |
| 17 | 9 | 'Run at Date.......:' | Literal | WHITE |
| 17 | 29 | WWRUND (8Y,0) | Input/Output | DD/MM/YYYY, EDTWRD '  /  /    '; ind 31: RI+UL+PC; hint at 17,41 |
| 19 | 9 | 'Run at Time.......:' | Literal | WHITE |
| 19 | 29 | WRUNTM (6Y,0) | Input/Output | HH:MM:SS, EDTWRD '  :  :  '; ind 32: RI+UL+PC; hint at 19,41 |
| 21 | 10 | ERROR (60A) | Output | Error message, DSPATR(BL) (blue) |
| 22 | 2 | CTLSCR (78A) | Output | Footer title, underlined |
| 23 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 23 | 26 | 'Cmd 03 = Multi School' | Literal | WHITE |
| 23 | 54 | 'Cmd 07 = Accept Selections' | Literal | WHITE |
| 24 | 26 | 'Cmd 04 = Multi Course Base' | Literal | WHITE |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Return -- cancel (CANCOD='CANCEL  ') |
| CF03 | KC | Multi School (SST632) |
| CF04 | KD | Multi Course Base (SST681) |
| CF07 | KG | Accept Selections (validate; WRTDTA; CANCOD='ACCEPT  ') |

---

## 15. Reports

This module produces **no reports directly** -- it submits batch job TCH_SUM (program
STC588JQ, not staged), which generates the Teachers Six Months Teaching Hours summary from
the private selection members. The report content is **Unable to determine from source
code.**

---

## 16. External Interfaces

### 16.1 Program Calls -- Interactive (STC587)

| Program | Purpose | Trigger | Available |
|---|---|---|---|
| SST632 | Multi-select schools; clears and writes the WRKDLC member | F3 | Available (staged) |
| SST681 | Multi-select course bases | F4 | Not found (not staged) |
| SGM527 | School-base authority check (user + school -> Y/N) | CHKSTR; WRTDTA per store | Available (staged) |
| SGM525 | Validate DD/MM/YYYY date (month as at) | Validation | Available (staged) |
| DAT506 | Year-range validation | Month and run-date checks | Available (staged) |
| DAT505 | Century join for the run-at date | Schedule validation | Available (staged) |
| IDATE | Validate the run-at date | Schedule validation | Available (staged) |
| DATCHG | Date format conversion (SYS->YMD) | Schedule validation; INIT | Available (staged) |
| DATE10 | System date with century | INIT | Available (staged) |
| DATGET | System date | INIT | Available (staged) |
| DAT507 | Date format conversion (DMY->YMD) | Mainline; month build | Available (CTLSRC) |
| DAT508 | Screen system date with century | Mainline | Available (staged) |

### 16.2 Program Calls -- Controller (STC587CL)

| Program | Purpose | Available |
|---|---|---|
| MBRGET | Generate unique member name | Available (staged; library unconfirmed) |
| ADDMBR | Add member to WRKDPT/WRKDLC | Available (staged; library unconfirmed) |
| ZAPMBR | Delete members (cancel path) | Available (staged; library unconfirmed) |
| MENU16 | Resolve job queue (option 9322) | Available (CTLSRC) |
| MSGJOBQ | Message for submitted job TCH_SUM | Available (CTLSRC) |
| STC588JQ | Batch job TCH_SUM (SBMJOB) | Not found (not staged) |

### 16.3 Callers

| Caller | Status |
|---|---|
| Menu (option not confirmed) | Calls STC587CL; no menu source staged for this module. |

---

## 17. Error Handling

Error messages are stored in a compile-time array (ERR, 11 elements, 47 characters each,
E-spec DSC/ERR) and shown in the ERROR field at row 21 col 10 of SCRN1.

| ID | Message Text | Condition |
|---|---|---|
| ERR,1 | "School selected does not exist." | Entered school not in TBLSTR |
| ERR,2 | "Invalid Run at Date entered." | Date blank with time entered, or IDATE fails |
| ERR,3 | "Run at Date cannot be before Current Date." | Scheduled date in the past |
| ERR,4 | "Run at Time can only be 0 if the Run at Date is blank." | Date entered, time 0 |
| ERR,5 | "Invalid Run at Time entered." | Bad time range/minutes/seconds, or past time today |
| ERR,6 | "Month as at must not be blank !" | WASYM = 0 |
| ERR,7 | "Month as at must be in YYYYMM format." | SGM525 fails |
| ERR,8 | "Month as at must be <= system month." | Future month |
| ERR,9 | "Course Base selected does not exist." | Entered base not in SGMBSE |
| ERR,10 | "You are not authorised to access this school." | SGM527 rejects |
| ERR,11 | "At least one report must be selected." | No report marked 'X' |

All 11 declared messages are used. DAT505/IDATE/DAT506/DATCHG failures that supply their
own messages (month year range; run-date year range) display the utility's message in the
same ERROR field. Non-error conditions (unauthorised stores in the blank-all expansion,
empty multi-select results) produce no messages.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | No SGM580 (or other auth) call in STC587CL or STC587 | Menu + IBM i object authority only |
| School authority | SGM527(INUSR#, STRNUM) per school: single entry rejected (ERR,10); blank-all expansion filtered silently | INUSR# from MENUPRF (0 if absent) |
| Course authority | None | Any existing course base can be selected |
| Data isolation | Private work-file members per session (MBRGET/ADDMBR/OVRDBF); deleted on cancel (ZAPMBR) | Prevents cross-user selection bleed |
| Batch authority | SBMJOB runs under the submitted job's authority on the resolved queue | Job TCH_SUM |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CLP[STC587CL] --> RPG[STC587]
    CLP --> MBR[MBRGET]
    CLP --> ADD[ADDMBR]
    CLP --> ZAP[ZAPMBR]
    CLP --> M16[MENU16]
    CLP --> MSG[MSGJOBQ]
    CLP --> BAT[STC588JQ batch job TCH_SUM - not staged]
    RPG --> S632[SST632]
    RPG --> S681[SST681 - not staged]
    RPG --> S527[SGM527]
    RPG --> DUTIL[DAT507 DAT508 DATGET DATCHG DATE10 DAT505 IDATE SGM525 DAT506]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC587CL | MBRGET | Unique member name | Start |
| STC587CL | ADDMBR (x2) | Create private members | Start |
| STC587CL | STC587 | Interactive session | After OVRDBF |
| STC587CL | MENU16 | Job queue (option 9322) | After accept |
| STC587CL | SBMJOB STC588JQ | Batch job TCH_SUM | After accept |
| STC587CL | MSGJOBQ | Submitted-job message | After submit |
| STC587CL | ZAPMBR (x2) | Delete members | Cancel only |
| STC587 | SST632 | Multi-select schools | F3 |
| STC587 | SST681 | Multi-select course bases | F4 |
| STC587 | SGM527 | School authority | CHKSTR; WRTDTA |
| STC587 | Date utilities (12) | Date/validation | Init + validation |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[STC587CL CLP] --> RPG[STC587 RPG]
    CLP --> BATCH[STC588JQ - NOT STAGED]
    RPG --> FM[STC587FM DSPF]
    RPG --> WK1[WRKDLC PF private member]
    RPG --> WK2[WRKDPT PF private member]
    RPG --> REF[TBLSTR SGMBSE MENUCTL MENUPRF]
    RPG --> UTIL[SST632 SST681 SGM527 date utilities]
    CLP --> CLUTIL[MBRGET ADDMBR ZAPMBR MENU16 MSGJOBQ]
    BATCH -.reads.-> WK1
    BATCH -.reads.-> WK2
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC587CL | CLP | Controller | Available |
| STC587 | RPG OPM | Interactive session | Available |
| STC587FM | DSPF | Display file | Available |
| STC588JQ | RPG | Batch job TCH_SUM | Not found (not staged) |
| WRKDLC / WRKDPT | PF | Selection work files (shared) | Available (staged) |
| TBLSTR / SGMBSE / MENUCTL / MENUPRF | PF | Reference files | Available |
| SCHUAL | PF | Dormant (commented-out code only) | Available (staged) |
| SST632 | RPG | Multi-select schools | Available (staged) |
| SST681 | RPG | Multi-select course bases | Not found (not staged) |
| MBRGET / ADDMBR / ZAPMBR | RPG/CLP | Member utilities | Available (staged; library unconfirmed) |
| MENU16 / MSGJOBQ | CLP | Queue resolution / job message | Available (CTLSRC) |
| Date utilities | RPG | DAT505/506/507/508, DATGET, DATCHG, DATE10, IDATE, SGM525 | Available (staged / CTLSRC) |

---

## 21. Logical Architecture

**Two-tier interactive + batch:** STC587CL (controller) owns member lifecycle and job
submission; STC587 (monolithic OPM RPG) owns the panel, validation, and selection writes.
The batch tier (STC588JQ) is a black box in this source inventory.

**Screen tier:** one panel (SCRN1) with four function keys; validation is a single
gauntlet executed on every pass (not only on F7), so error indicators refresh on each
redisplay.

**Data tier:** two shared work files accessed through per-session private members
(OVRDBF), plus four read-only reference files. The member name is the hand-off contract
with the batch job.

**Security tier:** SGM527 embedded at the school-scope level (validate + expand); no entry
gate.

**Shared utilities:** 12 date/validation calls from the interactive program; 5 controller
utilities (MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ).

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | Main process flow (controller -> screen -> validation -> submission) |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.8 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total RPG source lines | 491 |
| CLP source lines | 77 |
| Subroutines (RPG) | 4 (INIT, CHKSTR, CHKBSE, WRTDTA) |
| External program calls (RPG) | 12 distinct (SST632, SST681, SGM527, SGM525, DAT505, DAT506, DAT507, DAT508, DATGET, DATCHG, DATE10, IDATE) |
| Files accessed (RPG) | 8 (STC587FM, MENUCTL, MENUPRF, TBLSTR, SGMBSE, WRKDPT, WRKDLC, SCHUAL-dormant) |
| Indicators used | KA, KC, KD, KG, 21, 22, 23, 24, 25, 27, 28, 29, 30, 31, 32, 91 (commented), 97, 98, 99, LR |
| Error messages (defined) | 11 of 11 used |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Private member hand-off | The OVRDBF member name (&MBR1) is the only data contract with the batch job; parameters carry scope metadata (month, flags). |
| Dual-purpose blank semantics | Blank school = all AUTHORISED schools (SGM527-filtered, marker 'A'); blank course = ALL bases (unfiltered, marker 'Y'). |
| Validation on every pass | The month/report/schedule gauntlet runs on every EXFMT return, not only on F7 -- errors appear proactively while typing. |
| Multi-select delegation | SST632 clears and rewrites the WRKDLC member itself; STC587 only reflects the result in the screen fields and skips its own writes. |
| F4-only early return | The UNLCK WRKDPT + GOTO START sits inside the F4 (*INKD) block; the F3 path falls through to the validation gauntlet before redisplaying. |
| Write-protect asymmetry | The START loop clears indicators 21/22/23 each redisplay but NOT 24: the school 'Multi-selected' write-protect (22) is lifted on the next redisplay while the course one (24) persists. A multi-selected school field can be re-typed before Accept. |
| Cancel = full cleanup | ZAPMBR deletes both members; no orphan data. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC588JQ (batch job TCH_SUM) | Not staged. Report content Unable to determine from source code. |
| SST681 (multi-select course base) | Not staged. Behaviour inferred from call signature and the F4/F3 pattern. |
| Menu entry | Not staged; the option number for this module is Unknown. |
| Marker-field definitions | MTRNUM, MCRBSE, OUTCDA, INUSR#, QNUSR#, QTRNUM have no D-spec section in the staged listing and are not fields of the staged .pf definitions -- Unable to determine from source code where they are defined. |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| STC587.RPG lines 319-320, 398-399 | The 01032-era direct school-authority guard (`KEYSTR CHAINSCHUAL` + `*IN9x IFEQ`) is commented out (col 7 = `*`); replaced by the SGM527 call (modification tag 01032C). The surrounding `OUTCDA IFEQ 'Y'` / ELSE / ENDIF skeleton remains active and balanced. |
| STC587.RPG line 14 | `01032F*SCHUAL IF E K DISK` -- the SCHUAL file declaration carries the 01032F change tag; with the chains commented out, SCHUAL is dormant. |
| STC587FM line 17 | SCRN1 TEXT is 'Event performance reporting selection screen' -- stale text from a different module; the visible title comes from the TITLE field (TTL,1 = 'Teachers Six Months Teaching Hours'). |
| STC587CL line 66 | The scheduled branch calls `CALL MSGJOBQ 'TCH_SUM'` without PGM()/PARM() qualifiers, unlike the immediate branch (line 72: `CALL PGM(MSGJOBQ) PARM('TCH_SUM   ')`); whether the line-66 form behaves identically is Unable to determine from source code. |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| WRKDLC | BIBASSRC/SCSRC | PF | School Base Selection (private member) | Available (staged _SUBPROGRAMS) |
| WRKDPT | BIBASSRC/SCSRC | PF | Course Base Selection (private member) | Available (staged _SUBPROGRAMS) |
| TBLSTR | BIBASSRC/MMSRC | PF | School Base table | Available (staged _SUBPROGRAMS) |
| SGMBSE | BIBASSRC/SCSRC | PF | Course Base Master | Available (staged SGM537) |
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control | Available (staged SGM537) |
| MENUPRF | BIBASSRC | PF | User Profile | Available (staged _SUBPROGRAMS) |
| SCHUAL | BIBASSRC | PF | School User Access | Available (staged; dormant in this module) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| STC587CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| STC587 | BIBASSRC/SCSRC | RPG OPM | Interactive session | Available |
| STC588JQ | Unknown | RPG | Batch job TCH_SUM | Not found (not staged) |
| SST632 | BIBASSRC | RPG | Multi-select schools | Available (staged) |
| SST681 | Unknown | RPG | Multi-select course bases | Not found (not staged) |
| SGM527 | BIBASSRC | RPG | School authority check | Available (staged) |
| SGM525 | BIBASSRC | RPG | Date validation | Available (staged) |
| DAT505 / DAT506 / DAT508 | BIBASSRC | RPG | Century / year range / screen date | Available (staged) |
| DAT507 | BIBASSRC/CTLSRC | RPG | Date conversion | Available (CTLSRC) |
| DATGET / DATCHG / DATE10 / IDATE | BIBASSRC | CLP/RPG | System date / conversion | Available (staged) |
| MBRGET / ADDMBR / ZAPMBR | Unknown | RPG/CLP | Member utilities | Available (staged; library unconfirmed) |
| MENU16 / MSGJOBQ | BIBASSRC/CTLSRC | CLP | Queue resolution / job message | Available (CTLSRC) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| STC587FM | BIBASSRC/SCSRC | STC587 | Available |
| SST632FM | BIBASSRC | SST632 | Available (staged) |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| (None staged) | -- | STC588JQ may create spooled output | Unable to determine from source code |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 7 | 0 | 7 |
| Programs | 21 | 2 (STC588JQ, SST681) | 23 |
| Display Files | 2 | 0 | 2 |
| Printer Files | 0 | 0 (unknown) | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Last Modified | Author | Notes |
|---|---|---|---|---|---|
| STC587 | RPG OPM | 491 | 14 Oct 2002 (mods 01032F/01032C, 19/04/05) | Janice Tay / TAYLH | Selection panel; 19/04/05 added sch base, course base, sorting order selection |
| STC587CL | CLP | 77 | 14 Oct 2002 (amended 27 Apr 2005) | Janice Tay | Controller |
| STC587FM | DDS DSPF | 117 | 20050513 | TAYLH | SCRN1 |
| STC588JQ | RPG | n/a | -- | -- | NOT STAGED |
| SST681 | RPG | n/a | -- | -- | NOT STAGED |

Full text is in the staged source folder: 01_SOURCE_FILE\STC587_Teaching_Hours_Summary_6Mths\

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source files in STC587_Teaching_Hours_Summary_6Mths\ |

---

## Appendix D: Program Call Matrix

### D.1 STC587CL (controller)

| Call Site | Called | Parameters | Purpose |
|---|---|---|---|
| Start | MBRGET | &MBR1 | Unique member name |
| Start | ADDMBR | 'WRKDPT' &MBR1 / 'WRKDLC' &MBR1 | Create private members |
| Start | STC587 | &ASYM &REP1 &REP2 &REP3 &XRUNDT &XRUNTM &CANCOD | Interactive session |
| Accept | MENU16 | 9322 -> &CTLQDS/&CTLQST/&CTLQNV/&CTLQED/&CTLQAL | Resolve job queue |
| Accept | SBMJOB STC588JQ | &ASYMC &REP1 &REP2 &REP3 &MBR1; JOB(TCH_SUM); JOBQ(&RUNQ); [+SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)] | Submit batch job |
| Accept | MSGJOBQ | 'TCH_SUM   ' (line 72 form; line 66 form unqualified) | Submitted-job message |
| Cancel | ZAPMBR | 'WRKDPT  ' &MBR1 / 'WRKDLC  ' &MBR1 | Delete private members |

### D.2 STC587 (interactive -- 12 distinct calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | DAT508 | SCDATE | Screen system date with century |
| Mainline | DAT507 | SCDATE, 'DMY'->'YMD', WSYSD | Convert screen date |
| INIT | DATGET | QDATE | System date |
| INIT | DATCHG | QDATE, 'SYS'->'YMD', XDATE/XCENT | Convert + split century |
| INIT | DATE10 | SCDATE | System date with century |
| INIT | DAT507 | SCDATE, 'DMY'->'YMD', SYSDAT | Convert for WASYM default |
| F3 | SST632 | *BLANK -> MTRNUM | Multi-select schools |
| F4 | SST681 | *BLANKS -> MCRBSE | Multi-select course bases |
| Month check | DAT507 | XYYMM, 'YMD'->'DMY', ZYYMM | Build check date |
| Month check | SGM525 | ZYYMM, ERRFDT | Validate month |
| Month check | DAT506 | ZYYMM, ERRFDT, ERROR | Year range |
| Schedule | DAT505 | WWRUND -> WRUNDT/WRUNCN | Century join |
| Schedule | IDATE | WRUNDT, ERRYN, 'SYS' | Validate date |
| Schedule | DAT506 | WWRUND, XERROR, ERRMSG | Year range |
| Schedule | DATCHG | WRUNDT, 'SYS'->'YMD', SCHDAT/SCHCEN | Convert for comparison |
| CHKSTR | SGM527 | INUSR#, STRNUM -> OUTCDA | School authority |
| WRTDTA | SGM527 | INUSR#, STRNUM -> OUTCDA | Per-store authority (blank-all) |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 23 (2 available modules + 19 utilities/callees + 2 not found: STC588JQ, SST681) |
| Total database files | 7 (+ 2 work-file members per session) |
| Total display files | 1 own (STC587FM) + SST632FM (shared) |
| Batch jobs submitted | 1 (TCH_SUM -> STC588JQ) |

---

*End of STC587 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC587_Teaching_Hours_Summary_6Mths\*
*STC588JQ (batch job TCH_SUM) and SST681 (multi-select course base) were NOT staged -- noted as Not found / Unable to determine from source code.*
*Document standard: Business View v2 | December 2026*