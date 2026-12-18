# STC743 -- Adding Exceptional Classes
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Status | Mermaid source |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 12.12 |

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

STC743CL/STC743 is the Add Exceptional Class To Leave Batch module: it lets a
school administrator extend an existing teacher leave application by adding one
extra class to it. The module is a two-stage chain -- STC743 (identify the
application, display the entitlement position, validate the class to add) and
STC744 (perform the add; source NOT staged). The controller STC743CL only
authenticates the user (SGM580, group "SCH", minimum level 1, program
'STC743') and sequences the two calls; it uses no session working files.

STC743 is a READ-ONLY validation stage:

1. the user enters or searches (Cmd 02 -> STC720) the Leave Application
   number; the screen loads the application's teacher (name via SST508 from
   STCMST), leave type + description (STCLVT since 07098), period, remarks,
   and creator name (SCHUSR);
2. status gates: voided ('V') applications are rejected (ERR,04); completed
   ('C') applications are rejected on the first validation pass (ERR,03);
3. the application end date may not pre-date the earliest backdate (today
   minus OPTIONS item 8303 "DayBckWrd"; ERR,12 with the computed date);
4. for day-unit applications whose type is not 'LV', the entitlement record
   (STCETL) covering the derived July-June entitlement year-month must exist
   (ERR,10) and Bal Alw To Apply (balance + adjustment - pending) must be at
   least 0.5 (ERR,11); 'LV' (no-pay) applications skip this gate;
5. the screen displays the entitlement panel (Forward/Adj, Leave Entitled,
   Utilised, Pending, Leave Balance "As at" period end, Bal Alw To Apply,
   For Yr/Mth period range);
6. the class to add (CLS#) is validated: not blank (ERR,08), not already a
   detail row of the application (STCRELL5 chain on app# + class#, ERR,07),
   taught by the teacher on leave (SGMCLS/SGMCLJ, ERR,06), and affected by at
   least one class day of the leave (subroutine CHKCLS: schedule window
   overlaps the leave and a leave-period day falls on the schedule's teaching
   weekday per INVCAL; ERR,09). No holiday or student-enrolment exclusions are
   applied at this stage;
7. Cmd 07 returns key 'KG'; the controller calls STC744 with the user number,
   class number, teacher number, application number, sequence number,
   year-month and a return key. The controller's follow-up *TC745 call ("To
   update total hours in STCAPL") and the STC744 'KA' return are commented
   out.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC743CL | CLP | 53 | BIBASSRC/SCSRC | Controller -- auth, two-stage call sequence, cleanup (commented) |
| STC743 | RPG OPM | 573 | BIBASSRC/SCSRC | Application load/display, entitlement gate, class validation |
| STC743FM | DDS DSPF | 126 | BIBASSRC/SCSRC | Display file (single format SCRN1 with entitlement panel) |

### 1.2 Scope

This document covers the staged members of the STC743 family and catalogues
the call tree, including the not-staged externals (STC744, STC720, STC742).
The write side of the add (detail rows, pending/total-hours updates) is out of
scope by necessity.

---

## 2. Program Overview

### 2.1 STC743CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC743CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 53 |
| Purpose | Authenticate; call STC743; on 'KG' call STC744; end |
| Entry Parameters | None (user profile via RTVUSRPRF) |
| External Calls | SGM580, STC743, STC744 (*TC745 commented out) |
| Auth Check | SGM580 with MINLVL=1, PRGNM='STC743'; if CANCOD not 'OK', GOTO END |
| Working Files | None -- no MBRGET/ADDMBR/OVRDBF statements |

Header stamp: 140714 (TAYLH) "Add Seq#, for update only rec pending hrs".
The commented lines show an intended 'KA' return from STC744 to SCR1 and a
follow-up call to *TC745 PARM(&INNBR &MAPP# &SEQ#) "To update total hours in
STCAPL" -- both disabled.

### 2.2 STC743 -- Main RPG Program

| Attribute | Value |
|---|---|
| Program Name | STC743 |
| Program Type | OPM RPG (fixed format) |
| Library | BIBASSRC/SCSRC |
| Lines | 573 |
| Purpose | Load/validate the leave application; entitlement gate + panel; validate the class to add |
| Entry Parameters | INNUMB (5,0), CLS# (8,0), TCHR# (5,0), MAPP# (8,0), LVYYMM (6,0, 14074), KEY (2) |
| Subroutines | CHKCLS (affected-day count) |
| Files Accessed | STC743FM (WS), MENUCTL, OPTIONS (UC), STCAPL, STCRELL5, STCETL, STCMST, SCHUSR, SGMCLS, SGMCLJ, INVCAL, STCLVT -- all read-only; BLFLD commented out (07098) |
| External Calls | DAT505, DAT507, DAT508, DATE05, GETDAT, SST508, STC720, STC742 (TBLF03/TBLF04 commented out) |

Header stamps (verbatim code tags): created 05 Jul 2013 (TEECH), "Add
Exceptional Class To Leave Applicatn Batch"; modified 09 Oct 2013 (TeeCH)
"Change display name from STCMSX to STCMST"; 140714 (TAYLH) display leave
entitlement / hours available / do not allow below 0.5 hrs / skip balance if
'LV'; 040914 recompile (STCREL added fields); 101014 error message change;
161014 recompile (STCRELL5 added fields); 070918 (TAYLH) leave type
description, heading title, balance only when type <> 'LV' and day type.

### 2.3 STC743FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC743FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 126 |
| Record Formats | SCRN1 only (with entitlement panel fields) |
| Screen Titles | "Add Exceptional Class To Leave Batch" (row 2) |
| Function Keys | CF01, CF02, CF03, CF04 (declared, unhandled), CF07 |
| Last Modified | 2018-10-04 by TAYLH (%%TS stamp) |

---

## 3. Functional Specification

### 3.1 STC743CL -- Authentication and Chain Sequence

| Field | Description |
|---|---|
| Function | STC743CL |
| Description | Authenticate the user and sequence the two-stage chain |
| Trigger | Menu option |
| Processing | 1. RTVUSRPRF to &ASUSR. 2. CALL SGM580 ('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'STC743', &CANCOD, &STRNUM, &SPELVL); if &CANCOD not 'OK' -> END. 3. SCR1: CALL STC743 PARM(&INNBR &CLS# &TCHR# &MAPP# &YM &KEY). 4. If &KEY = 'KA' -> END. 5. CALL STC744 PARM(&INNBR &CLS# &TCHR# &MAPP# &SEQ# &YM &KEY1). 6. (Commented out: 'KA' return to SCR1; CALL *TC745 PARM(&INNBR &MAPP# &SEQ#) "To update total hours in STCAPL".) 7. END: ENDPGM. |
| Programs Called | SGM580, STC743, STC744 |
| Error Conditions | Auth failure: silent exit |

### 3.2 STC743 -- Startup and Backdate Computation

| Field | Description |
|---|---|
| Function | Mainline startup |
| Description | Header, dates, earliest-backdate computation |
| Processing | 1. MOVEL *BLANKS KEY. 2. CHAIN MENUCTL (family boilerplate). 3. CALL DAT508 -> SCDATE; CALL DAT507 (DMY->YMD) -> CURDTE; CURYM = CURDTE/100; CURYY = CURDTE/10000. 4. (14074) Compute earliest application date: OPEN OPTIONS; CHAIN item 8303: found -> WBDAY = CTLQNV ("DayBckWrd"); CLOSE. GETDAT -> SYSDT6. CALL DATE05 (SYSDT6, -, 0, WBDAY, 'DMY') -> BCKDT6 (today - WBDAY). CALL DAT505 (century 1, BCKDT6 DDMMYY -> BCKDMY DDMMYYYY); BCKDMY -> ZDMY8. CALL DAT507 (BCKDMY DMY->YMD) -> BCKYMD. 5. TIME -> STIME. 6. If CLS#, TCHR#, MAPP# and LVYYMM are all non-zero, GOTO VALDTA (skip the fresh-entry path); otherwise START tag. |

### 3.3 STC743 -- SCRN1 Loop and Key Routing

| Field | Description |
|---|---|
| Function | Screen processing |
| Processing | START: EXFMT SCRN1; MOVEA '0000000' *IN,21; ERROR blanked. KA: KEY='KA'; END (LR). KB (Cmd02): CALL STC720 PARM MAPP# (search Teacher Leave Application Batch; 14074 extended the block). KC (Cmd03): CALL STC742 PARM INNUMB, MAPP# (comment: "View Teacher Medical Batch Detail"). NKG: re-display. KG: KEY='KG'; END. CF04 is declared in the display file but has no handler (re-displays). |

### 3.4 STC743 -- First Validation / Display Pass (VALDTA and post-search)

| Field | Description |
|---|---|
| Function | Application load + status gates + entitlement gate |
| Processing | Runs when the call arrives with all data (GOTO VALDTA) and after KB search. 1. MAPP# = 0 -> GOTO START (no error on this pass). 2. CHAIN STCAPL: not found -> ERR,02, SETON 21, re-display. 3. Found: TCHR# = SAPTC#; TNAME blanked; CHAIN STCMST: found -> CALL SST508 (STFNAM, STLNAM, STONAM -> TCHNAX) -> TNAME. 4. REMARK = SAPRMK; LVTYP = SAPLVT; LVDESC: (07098) CHAIN STCLVT: found -> SLVDSC (legacy BLFLD/TBLF03/TBLF04 'TCLEVE' block commented out). 5. FRDTE/TODTE/CRTDTE = SAPSDT/SAPEDT/SAPCDT via DAT507 (YMD->DMY); CRTID = SAPCSM; CRTTIM = SAPCTI; CHAIN SCHUSR by CRTID: found -> CRTNAM = SCHNAM. 6. SAPSTS = 'V' -> ERR,04, SETON 21. 7. (12034) SAPSTS = 'C' -> ERR,03, SETON 21. 8. Entitlement gate (14074 + 07098: only when SAPLVT <> 'LV' AND SAPLDH = 'D'): derive LVYYMM from SAPEDT -- end year = current year -> LVYYMM = CURYM; else end month >= 07 -> LVYYMM = SAPEDT/100; else end year + '07' (ZM2 overlay on ZYM6). SETLL/READE STCETL on CHKLVL (SAPTC# + SAPLVT): record with STESYM <= LVYYMM <= STEEYM -> SETON 10; WTEFAJ = STECFD + STEADJ (07098); WTEENT = STEENT; WTEADD = STEADD; WTEUTL = STEUTL; WBALAS = WTEFAJ + STEENT - STEUTL; BALLVL = STEBAL + STEADD - STEPST; WTESYM/EFRYM = STESYM; WTEEYM/WTEEY2 = STEEYM; LEAVE. No record found (*IN10 off) -> ERR,10, SETON 21. BALLVL < 0.5 -> ERR,11, SETON 21. |

### 3.5 STC743 -- Second Validation Pass (always runs after KC)

| Field | Description |
|---|---|
| Function | Blank/void/backdate checks |
| Processing | 1. MAPP# = 0 -> ERR,01, SETON 21. 2. CHAIN STCAPL: not found -> ERR,02. 3. Reload TNAME/LVTYP/LVDESC/FRDTE/TODTE/CRTDTE/CRTID/CRTTIM/CRTNAM (same as 3.4). 4. SAPSTS = 'V' -> ERR,04. (The 'C' check and the 12034 GOTTRX/STCRELL5 detail-status scan are NOT active here -- commented out.) 5. (14074) SAPEDT < BCKYMD (earliest backdate) -> build ERRMSD: blank, MOVEL ERR,12 into the base text, fill date slots ERRDD/ERRMM/ERRYY from ZDD/ZMM/ZYYYY (= BCKDMY, the earliest backdate date) with '/' separators; MOVE ERRMSD ERROR; SETON 21. |

### 3.6 STC743 -- Class-to-Add Validation

| Field | Description |
|---|---|
| Function | Validate the exceptional class |
| Processing | 1. CLS# = 0 -> ERR,08, SETON 22. 2. KEYCLS (MAPP# + CLS#) CHAIN STCRELL5: found -> ERR,07 "Class already in the application batch, ADD not allowed.", SETON 22. 3. CLS# CHAIN SGMCLS: if the class master row is absent, SETLL/READE SGMCLJ by CLS# looking for SCJTCH = TCHR# (teacher on leave); found -> GOTCLS = 'Y'. GOTCLS blank -> ERR,06, SETON 22. 4. NOCLS = 0; EXSR CHKCLS; NOCLS = 0 -> ERR,09, SETON 22. 5. NKG -> re-display; KG -> KEY='KG'; END. |

### 3.7 Subroutine CHKCLS -- Affected-Day Count

| Field | Description |
|---|---|
| Function | Count class days of the class-to-add affected by the leave |
| Processing | SETLL/READE SGMCLJ by CLS#: skip rows with SCJSDT = SCJEDT; skip rows with SCJEDT < SAPSDT (ended before the leave); skip rows with SCJSDT > SAPEDT (starts after the leave). For each remaining schedule row: walk FRDATX from SAPSDT to SAPEDT; CHAIN INVCAL (CEN + date) -> WTRDAY = DATDAY (weekday); if SCJDAY <> WTRDAY skip the day; else NOCLS += 1. No holiday exclusion and no student-enrolment check at this stage (unlike STC772). |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (STC743CL) | Auth; two-stage sequence | Menu call | Authenticated user | SGM580 |
| Application loader (3.4/3.5) | Load + validate STCAPL header; display data | MAPP# | Screen fields; errors | STCAPL, STCMST, SST508, STCLVT, SCHUSR, DAT507 |
| Entitlement gate (3.4) | Period coverage + 0.5-hr balance (non-'LV' day types) | SAPTC#, SAPLVT, SAPEDT | Entitlement panel fields; errors | STCETL, OPTIONS (via CURYM/CURYY) |
| Backdate guard (3.5) | End date >= today - DayBckWrd | SAPEDT | ERR,12 with computed date | OPTIONS 8303, GETDAT, DATE05, DAT505 |
| Class validator (3.6/3.7) | Duplicate / teacher-match / affected-day checks | CLS#, MAPP#, TCHR# | OK or errors | STCRELL5, SGMCLS, SGMCLJ, INVCAL |
| Add stage (STC744) | Not staged -- Unable to determine from source code | &INNBR &CLS# &TCHR# &MAPP# &SEQ# &YM | (unknown) | (unknown) |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. STC743CL authenticates (SGM580, SCH, level 1, 'STC743'); failure ends
   silently. No working files are created.
2. STC743 displays SCRN1. The user enters or searches (Cmd 02 -> STC720) the
   Leave Application number.
3. Every refresh: the application header is loaded and validated (existence,
   voided/completed status, backdate limit); for day-unit non-'LV' types the
   entitlement period is located and the balance gate applied; the entitlement
   panel is filled.
4. The user enters the Class To Add. Every refresh: the class is checked for
   duplicates (STCRELL5), teacher match (SGMCLS/SGMCLJ) and affected days
   (CHKCLS + INVCAL).
5. Cmd 07 (with all checks passing) returns 'KG'; the controller calls STC744
   with the forward buffers. STC744's behaviour is Unable to determine from
   source code.
6. Cmd 01 ends the module. Cmd 03 opens the detail viewer (STC742).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Add Exceptional Class To Leave Batch] --> B[STC743CL]
    B --> C{SGM580 auth OK}
    C -->|fail| Z[Exit silently]
    C -->|pass| D[STC743 SCRN1]
    D -->|Cmd01| Z
    D -->|Cmd02| D1[STC720 application search] --> D
    D -->|Cmd03| D2[STC742 detail view] --> D
    D -->|refresh| E{Application checks}
    E -->|fail| D
    E -->|pass| F{Entitlement gate, non-LV day types}
    F -->|fail| D
    F -->|pass or LV| G{Class-to-add checks}
    G -->|fail| D
    G -->|pass, no Cmd07| D
    G -->|pass, Cmd07| H[KEY KG]
    H --> I[STC744 add stage - not staged] --> Z
```

---

## 6. Decision Logic

### 6.1 Validation order (SCRN1 refresh)

| Step | Condition | Action |
|---|---|---|
| 1 | MAPP# blank | First pass: silent re-display; second pass: ERR,01 |
| 2 | STCAPL chain not found | ERR,02, *IN21 |
| 3 | SAPSTS = 'V' | ERR,04, *IN21 |
| 4 | SAPSTS = 'C' (first pass only) | ERR,03, *IN21 |
| 5 | SAPLVT <> 'LV' AND SAPLDH = 'D' | entitlement gate steps 6-8; else skip |
| 6 | No STCETL period covering derived LVYYMM | ERR,10, *IN21 |
| 7 | BALLVL < 0.5 | ERR,11, *IN21 |
| 8 | SAPEDT < BCKYMD (today - DayBckWrd) | ERR,12 with computed date, *IN21 |
| 9 | CLS# = 0 | ERR,08, *IN22 |
| 10 | STCRELL5 row exists for MAPP# + CLS# | ERR,07, *IN22 |
| 11 | No SGMCLJ schedule row with SCJTCH = teacher | ERR,06, *IN22 |
| 12 | CHKCLS count = 0 | ERR,09, *IN22 |
| 13 | All pass, no Cmd07 | Re-display |
| 14 | All pass, Cmd07 | KEY='KG'; controller calls STC744 |

### 6.2 Entitlement year-month (LVYYMM) derivation

| Condition | LVYYMM |
|---|---|
| Application end year = current year | CURYM (current year-month) |
| Else end month >= 07 | SAPEDT / 100 (end year-month) |
| Else (end month < 07, other year) | end year + '07' |

### 6.3 Entitlement panel figures

| Display Field | Computation |
|---|---|
| Forward/Adj (WTEFAJ) | STECFD + STEADJ |
| Leave Entitled (WTEENT) | STEENT |
| Utilised (WTEUTL) | STEUTL |
| Pending (WTEPST) | STEPST |
| Leave Balance (WBALAS) | Forward/Adj + STEENT - STEUTL |
| Bal Alw To Apply (BALLVL) | STEBAL + STEADD - STEPST |
| For Yr/Mth (WTESYM - WTEEYM) | STESYM - STEEYM of the covering period |

### 6.4 CHKCLS affected-day decision per schedule row

| Condition | Result |
|---|---|
| SCJSDT = SCJEDT | row skipped |
| SCJEDT < leave start | row skipped |
| SCJSDT > leave end | row skipped |
| Leave-period day on the row's teaching weekday (INVCAL) | NOCLS += 1 |
| Otherwise | day skipped |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Unauthenticated | SGM580 not 'OK' | Program end (silent) |
| Entry (SCRN1) | refresh / keys | Validation results; searches; END on Cmd01 |
| Accepted | Cmd07 with checks passing | KEY='KG'; controller calls STC744 |
| After STC744 | controller returns | Program end (no cleanup needed; no working files) |

---

## 8. Business Rules

Embedded from `STC743-Business-Rules-Wiki.md` (full list):

| ID | Rule | Source |
|---|---|---|
| BR-001 | Access restricted to School Users, min level 1, via SGM580 program 'STC743'; silent exit on failure | STC743CL lines 31-34 |
| BR-002 | Leave application must be entered/searched and exist; header data (teacher, type, description, period, remarks, creator) loaded for display | STC743 lines 165-255, 348-421 |
| BR-003 | Voided ('V') applications rejected (ERR,04); completed ('C') rejected on the first pass only (ERR,03) | STC743 lines 240-249 |
| BR-004 | Entitlement gate only when type <> 'LV' and flag 'D': covering STCETL period required (ERR,10); Bal Alw To Apply >= 0.5 (ERR,11); 'LV' skips the gate | STC743 lines 276-337 |
| BR-005 | Entitlement year-month derived from the application end date (July-June entitlement year) | STC743 lines 278-293 |
| BR-006 | Entitlement panel: Forward/Adj (STECFD+STEADJ), Entitled (STEENT), Utilised (STEUTL), Pending (STEPST), Balance (Forward/Adj+Entitled-Utilised) as at period end, Bal Alw To Apply (STEBAL+STEADD-STEPST) | STC743 lines 263-322; DSPF 85-126 |
| BR-007 | Application end date >= today - OPTIONS 8303 DayBckWrd; else ERR,12 with the computed earliest date | STC743 lines 99-130, 423-436 |
| BR-008 | Class already in the application (STCRELL5 on app# + class#) is rejected (ERR,07) | STC743 lines 469-474 |
| BR-009 | Class must be taught by the teacher on leave (SGMCLS/SGMCLJ; ERR,06) | STC743 lines 476-497 |
| BR-010 | Class must have >= 1 affected day: schedule window overlaps leave and a leave-period day falls on the teaching weekday (INVCAL); no holiday/enrolment exclusions (CHKCLS) | STC743 lines 499-506, 519-558 |
| BR-011 | Cmd 07 hands the add to STC744 via 'KG'; the *TC745 total-hours update and the STC744 'KA' return are commented out | STC743 lines 508-513; CLP 40-51 |
| BR-012 | Leave description from STCLVT since 07098 (BLFLD/TBLF03/TBLF04 'TCLEVE' lookups commented out) | STC743 lines 200-209, 379-387 |
| BR-013 | No session working files; all state travels in *PARMS buffers | STC743CL (whole file) |
| BR-014 | CF04 declared in the display file but unhandled; no CF09 on this screen | DSPF 15-19; RPG (no KD handler) |

---

## 9. User Stories

Embedded from `STC743-User-Stories.md` (full list):

### US-001 | Access the Module as an Authorised School User

**As a** school administrator, **I want to** be sure that only authorised
school staff can open the module, **so that** existing leave applications
cannot be extended by unauthorised users. Acceptance: only School Users with
min level 1 for 'STC743' are let in; unauthorised users return silently.

### US-002 | Identify the Leave Application to Extend

**As a** school administrator, **I want to** enter or search the leave
application number and see its key facts, **so that** I am sure I am modifying
the right application. Acceptance: Cmd 02 opens STC720; the screen shows
teacher, type + description, period, remarks, creator; blank/nonexistent/
voided/completed applications and backdate-limit violations are rejected with
clear messages.

### US-003 | Review the Teacher's Leave Entitlement Balances on Screen

**As a** school administrator, **I want** to see the entitlement position
while adding a class, **so that** I do not push the application beyond what
the teacher is entitled to. Acceptance: for day-unit non-'LV' types the panel
shows Forward/Adj, Entitled, Utilised, Pending, Balance as at period end, Bal
Alw To Apply and the period range; missing period (ERR,10) or balance below
0.5 (ERR,11) blocks the add; 'LV' skips the gate.

### US-004 | Add an Exceptional Class Taught by the Teacher on Leave

**As a** school administrator, **I want** the system to accept only a class
that genuinely belongs to the teacher's leave, **so that** leave records stay
consistent with the teaching schedule. Acceptance: duplicates (ERR,07),
wrong-teacher classes (ERR,06) and unaffected classes (ERR,09) are rejected;
the affected-day count ignores holidays and empty classes (as written).

### US-005 | View the Application Detail Before Adding

**As a** school administrator, **I want** to open the application's detail
view, **so that** I can see which classes are already in the batch.
Acceptance: Cmd 03 opens STC742; the viewer's own screens are Unable to
determine from source code.

### US-006 | Accept and Hand the Add Over to the Next Stage

**As a** school administrator, **I want** Cmd 07 to pass the validated add to
STC744, **so that** the class is actually added. Acceptance: 'KG' releases the
chain; the records STC744 writes are Unable to determine from source code;
Cmd 01 ends the module; no working files are created or removed.

---

## 9A. Embedded ERD (Business View)

This section embeds the FULL content of STC743-ERD.md (entity overview,
ERD diagrams, entity definitions with field tables, relationship descriptions,
and key design notes). It is identical in content -- do not summarise.

### 9A.1. Entity Overview

STC743 is a read-only validation stage: it reads the leave application and
its surrounding reference data, displays the entitlement position, and
prevents duplicate/invalid class adds. The actual add is performed by STC744
(not staged), so the write side of the application detail entity is not
evidenced here.

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Leave Application | STCAPL | Application Number | Header load (teacher, type, dates, status, remarks, stamps); status gates (read) |
| Leave Application Detail | STCREL via STCRELL5 | Application Number + Class Number | Duplicate-add prevention (read) |
| Leave Entitlement | STCETL | Teacher + Leave Type (+ period) | Entitlement panel figures; balance gate (read) |
| Teacher | STCMST | Teacher Number | Name parts for SST508 assembly (read) |
| School User | SCHUSR | User Number | Creator name resolution (read) |
| Leave Type | STCLVT | Leave Type (2A) | Leave description (read) |
| Class | SGMCLS | Class Number | Class existence (read) |
| Class Schedule | SGMCLJ | Class Number | Teaching teacher, weekday, schedule window (read) |
| School Calendar | INVCAL | Century + Date | Weekday of each leave-period day (read) |
| System Option | OPTIONS | Item 8303 | "DayBckWrd" backdate limit (read) |
| System Control | MENUCTL | positional | Screen header text (read) |
| BLFLD | (commented out) | -- | Legacy table file, removed by 07098 |

---

### 9A.2. ERD Diagrams

> **Note:** Entity names below are business terms. Physical file names appear
> only in the metadata block, the Entity Overview table, and the Entity
> Definitions headings.

#### Figure 4 -- Application Review Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        number ApplicationNumber PK
        number TeacherNumber FK
        string LeaveType FK
        number StartDate
        number EndDate
        char Status
        string Remarks
    }
    LEAVE_APPLICATION_DETAIL {
        number ApplicationNumber PK
        number ClassNumber PK
    }
    LEAVE_ENTITLEMENT {
        number TeacherNumber PK
        string LeaveType PK
        number PeriodFromYM
        number PeriodToYM
        number Balance
        number Adjustment
        number Pending
        number UsedUp
    }
    TEACHER {
        number TeacherNumber PK
        string NameParts
    }
    LEAVE_TYPE {
        string LeaveType PK
        string LeaveDescription
    }
    SCHOOL_USER {
        number UserNumber PK
        string UserName
    }
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    SCHOOL_USER ||--o{ LEAVE_APPLICATION : "created by"
```

#### Figure 4b -- Class Validation Relationships

> **Figure 4b -- ERD**
> Rendered image (to be created separately): `diagrams/fig4b_erd_schedule.jpg`

```mermaid
erDiagram
    CLASS {
        number ClassNumber PK
    }
    CLASS_SCHEDULE {
        number ClassNumber FK
        number TeacherNumber FK
        string TeachingDayOfWeek
        number ScheduleStart
        number ScheduleEnd
    }
    SCHOOL_CALENDAR {
        number CalendarDate PK
        string DayOfWeek
    }
    CLASS ||--o{ CLASS_SCHEDULE : "scheduled by"
    SCHOOL_CALENDAR ||--o{ CLASS_SCHEDULE : "weekday source"
```

CHKCLS intersects the class schedule with the leave period: a schedule row
counts when its window overlaps the leave and a leave-period day falls on its
teaching weekday (weekday from the school calendar).

---

### 9A.3. Entity Definitions

Field lists below are limited to what the staged program sources prove.

#### 9A.3.1 Leave Application (STCAPL)

Chained by Application Number. Fields used: SAPTC# (teacher), SAPLVT (leave
type), SAPLDH (day/hour flag), SAPSDT/SAPEDT (period), SAPSTS (status: 'V'
voided rejected, 'C' completed rejected on the first pass), SAPRMK (remarks),
SAPCDT/SAPCTI/SAPCSM (creation date/time/user). Definition not staged -- full
layout "Unable to determine from source code".

#### 9A.3.2 Leave Application Detail (STCREL, via STCRELL5)

Chained by KEYCLS = Application Number + Class Number. Existence test only
(duplicate prevention); no fields read. Definition not staged.

#### 9A.3.3 Leave Entitlement (STCETL)

SETLL/READE on CHKLVL = Teacher Number + Leave Type; period coverage tested on
STESYM <= derived year-month <= STEEYM. Fields used: STECFD (course-fee
deduction), STEADJ (adjustment), STEENT (entitled), STEUTL (utilised), STEPST
(pending), STEBAL (balance), STESYM/STEEYM (period). Definition not staged.

#### 9A.3.4 Teacher (STCMST)

Chained by Teacher Number; fields STFNAM/STLNAM/STONAM feed the SST508 name
assembly. A definition is staged under the SST930 folder.

#### 9A.3.5 School User (SCHUSR)

Chained by the application's creation user number (SAPCSM); field SCHNAM
displayed as creator name. Definition staged: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

#### 9A.3.6 Leave Type (STCLVT)

Chained by leave type; field SLVDSC (description), shown since the 07098
amendment replaced the BLFLD/TBLF03-TBLF04 'TCLEVE' lookup. Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`.

#### 9A.3.7 Class (SGMCLS) and Class Schedule (SGMCLJ)

SGMCLS chained by class number (existence). SGMCLJ read by SETLL/READE on
class number; fields used: SCJTCH (scheduled teacher), SCJDAY (teaching day of
week), SCJSDT/SCJEDT (schedule window). Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\SGMCLS.pf`, `SGMCLJ.pf` (+ logicals).

#### 9A.3.8 School Calendar (INVCAL)

Chained by century (1) + date via RTRDAY; field DATDAY (weekday). Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\INVCAL.pf`.

#### 9A.3.9 System Option (OPTIONS) and System Control (MENUCTL)

OPTIONS item 8303 -> CTLQNV = WBDAY ("DayBckWrd", days-back limit for the
backdate check). MENUCTL key read for the screen header. Definitions staged:
`_SUBPROGRAMS\OPTIONS.pf`, `_SUBPROGRAMS\MENUCTL.pf`.

---

### 9A.4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign
keys are evidenced.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Leave Application | Leave Application Detail | STCAPL -> STCREL | One-to-many | Confirmed | Duplicate-add prevention chains the detail logical on app# + class#; writes happen in STC744 (not staged). |
| R-002 | Teacher | Leave Application | STCMST -> STCAPL | One-to-many | Confirmed | The application's teacher drives the name display and the class-teaching check. |
| R-003 | Teacher | Leave Entitlement | STCMST -> STCETL | One-to-many (per type/period) | Confirmed | CHKLVL chain on teacher + type; period must cover the derived year-month. |
| R-004 | Leave Type | Leave Application / Entitlement | STCLVT -> STCAPL, STCETL | Reference | Confirmed | Description display; type key part. |
| R-005 | School User | Leave Application | SCHUSR -> STCAPL | Reference | Confirmed | Creator name from SAPCSM. |
| R-006 | Class | Class Schedule | SGMCLS -> SGMCLJ | One-to-many | Confirmed | Teacher-match and affected-day checks read the schedule rows. |
| R-007 | School Calendar | Class Schedule check | INVCAL -> SGMCLJ | Reference | Confirmed | Weekday of each leave-period day vs the schedule's teaching day. |
| R-008 | System Option | (backdate check) | OPTIONS -> validation | Support | Confirmed | DayBckWrd defines the earliest allowed application end date. |

---

### 9A.5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only stage | All files are input-open; the only write activity in the family happens in STC744 (not staged). |
| No working files | The controller creates no session members; state travels in *PARMS buffers. |
| Duplicate validation | The application header is loaded and validated twice per refresh (display pass + backdate pass); the 'C' status check exists only in the first. |
| Entitlement year-month derivation | July-June entitlement year derived from the application end date (current year-month if end year = current; else end year-month if month >= 07; else end year + '07'). |
| Balance gate exemption | 'LV' (no-pay) applications skip the entitlement existence and 0.5-hour balance checks. |

---


---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Leave Application # | Not blank | ERR,01 (*IN21) |
| V-002 | SCRN1 | Leave Application # | Exists in STCAPL | ERR,02 (*IN21) |
| V-003 | SCRN1 | Application status | Not 'V' | ERR,04 (*IN21) |
| V-004 | SCRN1 | Application status | Not 'C' (first pass only) | ERR,03 (*IN21) |
| V-005 | SCRN1 | Application end date | >= today - DayBckWrd | ERR,12 + computed date (*IN21) |
| V-006 | SCRN1 | Entitlement (non-'LV', flag 'D') | STCETL period covers derived year-month | ERR,10 (*IN21) |
| V-007 | SCRN1 | Bal Alw To Apply (same condition) | >= 0.5 | ERR,11 (*IN21) |
| V-008 | SCRN1 | Class To Add | Not blank | ERR,08 (*IN22) |
| V-009 | SCRN1 | Class To Add | Not already in the application (STCRELL5) | ERR,07 (*IN22) |
| V-010 | SCRN1 | Class To Add | Taught by the teacher on leave | ERR,06 (*IN22) |
| V-011 | SCRN1 | Class To Add | >= 1 affected class day (CHKCLS) | ERR,09 (*IN22) |

Message 05 is defined but never raised. *IN21 highlights the application
number; *IN22 highlights the class-to-add field.

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Leave Application | The application to extend | Number, teacher, type, flag, dates, status, remarks, creation stamps | STCAPL | Load; status gates; backdate gate |
| Leave Application Detail | Existing batch rows | App#, class# (key only) | STCREL via STCRELL5 | Duplicate prevention |
| Leave Entitlement | Teacher's entitlement position | Periods, balance, adjustment, pending, utilised, entitled, course-fee deduction | STCETL | Gate + panel |
| Teacher | Teacher on leave | Name parts | STCMST | Name assembly (SST508) |
| School User | Application creator | User number, name | SCHUSR | Creator display |
| Leave Type | Application's leave type | Type, description | STCLVT | Description display |
| Class / Schedule | Class to add | Class#, teacher, weekday, window | SGMCLS, SGMCLJ | Teacher match; affected days |
| School Calendar | Weekday source | Date, weekday | INVCAL | CHKCLS |
| System Option | Backdate limit | Item 8303 DayBckWrd | OPTIONS | Backdate guard |
| System Control | Screen header | CTLCTR/CTLSCR | MENUCTL | Header |
| Add Stage | Downstream writer | Forward buffers | (unknown) | Unable to determine from source code |

---

## 12. Database Analysis

Files 12.1-12.11: see `STC743-ERD.md` Section 3 for the full field tables
(STCAPL, STCREL/STCRELL5 and STCETL definitions are not staged; layouts
inferred from program usage).

### 12.1 STCAPL -- Leave Application (read)
Chained by application number; status gates on SAPSTS; display fields as in
3.4.

### 12.2 STCREL via STCRELL5 -- Leave Application Detail (read)
KEYCLS chain on (MAPP#, CLS#); existence test only.

### 12.3 STCETL -- Leave Entitlement (read)
SETLL/READE on CHKLVL (teacher + type); period coverage; panel amounts.

### 12.4 STCMST -- Teacher Master (read)
Name parts STFNAM/STLNAM/STONAM -> SST508 -> TNAME.

### 12.5 SCHUSR -- School User (read)
Chained by SAPCSM; SCHNAM displayed.

### 12.6 STCLVT -- Leave Type (read)
SLVDSC description (07098).

### 12.7 SGMCLS / SGMCLJ -- Class and Schedule (read)
Existence; teacher match; schedule windows and teaching weekdays.

### 12.8 INVCAL -- School Calendar (read)
RTRDAY chain (century + date); DATDAY weekday.

### 12.9 OPTIONS -- System Options (read)
Item 8303 -> CTLQNV = DayBckWrd.

### 12.10 MENUCTL -- System Control (read)
Screen header.

### 12.11 BLFLD (commented out)
Legacy table file; lookups removed by 07098.

### 12.12 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    CLASS ||--o{ CLASS_SCHEDULE : "scheduled by"
    SCHOOL_CALENDAR ||--o{ CLASS_SCHEDULE : "weekday source"
```

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup (CLP) | IBM i user profile | SGM580 auth | &INNBR |
| Startup (RPG) | -- | DATE10-free: DAT508/DAT507/DATE05/DAT505/GETDAT + OPTIONS 8303 | CURDTE/CURYM/CURYY; BCKYMD (earliest backdate) |
| Application load | MAPP# | STCAPL chain; STCMST + SST508; STCLVT; SCHUSR; DAT507 | TNAME, LVTYP, LVDESC, FRDTE, TODTE, REMARK, CRTDTE/CRTTIM/CRTNAM |
| Entitlement gate | SAPTC#, SAPLVT, SAPEDT | LVYYMM derivation; STCETL SETLL/READE | WTEFAJ, WTEENT, WTEUTL, WTEPST, WBALAS, BALLVL, WTESYM, WTEEYM |
| Class validation | CLS#, MAPP#, TCHR# | STCRELL5 chain; SGMCLS/SGMCLJ scan; CHKCLS + INVCAL | OK or ERR,06/07/08/09 |
| Accept | All buffers | KEY='KG' | Controller calls STC744 PARM(&INNBR &CLS# &TCHR# &MAPP# &SEQ# &YM &KEY1) |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry (STC743FM, record format: SCRN1)

**Screen identifier:** `STC743` (row 1, column 2, WHITE)
**Title:** `Add Exceptional Class To Leave Batch` (row 2, column 18, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3; CHGINPDFT, MSGLOC(24), KEEP, PRINT, ROLLUP(88), ROLLDOWN(89)

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 71 | SCDATE (8Y,0) | Output | Century-inclusive date, YELLOW, HI, edit word '  /  /    ' |
| 2 | 71 | TIME | Output | Current time, YELLOW |
| 4 | 9 | 'Leave Application#:' | Literal | WHITE |
| 4 | 29 | MAPP# (8Y,0) | Input | EDTCDE(Z); *IN21: Reverse Image + Position Cursor; TURQOISE |
| 5 | 9 | 'Teacher#..........:' | Literal | WHITE |
| 5 | 29 | TCHR# (5Y,0) | Output | EDTCDE(Z); YELLOW |
| 5 | 39 | TNAME (40A) | Output | Teacher name, PINK |
| 6 | 9 | 'Leave Type........:' | Literal | WHITE |
| 6 | 32 | LVTYP (2A) | Output | Leave type |
| 6 | 39 | LVDESC (40A) | Output | Leave description, BLUE |
| 7 | 9 | 'Leave Taken From..:' | Literal | WHITE |
| 7 | 29 | FRDTE (8Y,0) | Output | Edit word '  /  /    ' |
| 7 | 40 | 'To:' | Literal | WHITE |
| 7 | 44 | TODTE (8Y,0) | Output | Edit word '  /  /    ' |
| 8 | 9 | 'Leave Remarks.....:' | Literal | WHITE |
| 8 | 29 | REMARK (50A) | Output | Application remarks |
| 9 | 9 | 'Class To Add......:' | Literal | YELLOW, HI/RI |
| 9 | 29 | CLS# (8Y,0) | Input | EDTCDE(Z); *IN22: Reverse Image + Position Cursor; TURQOISE |
| 12 | 9 | 'Forward/Adj.....:' | Literal | WTEFAJ (7,2) at 12,27, GRN, EDTCDE(J) |
| 13 | 9 | 'Leave Entitled..:' | Literal | WTEENT (7,2) at 13,27; 'For Yr/Mth:' WTESYM at 13,52 '-' WTEEYM at 13,62 |
| 14 | 9 | 'Utilised........:' | Literal | WTEUTL (7,2) at 14,27, UL |
| 15 | 9 | 'Leave Balance...:' | Literal | YELLOW; WBALAS (7,2) at 15,27 RED; 'As at' WTEEY2 at 15,46 |
| 16 | 9 | 'Pre-allocated ..:' | Literal | (WTEADD field declared at 16,27) |
| 17 | 9 | 'Pending.........:' | Literal | WTEPST (7,2) at 17,27, UL |
| 18 | 9 | 'Bal Alw To Apply:' | Literal | YELLOW; BALLVL (7,2) at 18,27 RED |
| 20 | 11 | ERROR (60A) | Output | Error message, RED |
| 21 | 2 | CTLSCR (78A) | Output | Screen footer |

Note: the entitlement panel fields are filled only when the entitlement gate
runs (non-'LV', flag 'D'); otherwise they retain their initialised zeros.

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | End module |
| CF02 | KB | Search Leave Application (STC720) |
| CF03 | KC | View Detail (STC742) |
| CF04 | KD | Declared in DDS; no handler -- re-displays |
| CF07 | KG | Accept -> hand off to STC744 ('KG') |

Footer labels: 'Cmd 01 = Return' (22,2), 'Cmd 02 = Search Leave Application'
(22,22), 'Cmd 03 = View Detail' (60,22, PINK HI), 'Cmd 07 = Accept' (23,65,
RED).

---

## 15. Reports

No report is produced by the staged members.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC743CL | School User authentication (MINLVL=1, PRGNM='STC743') | Available |
| STC743 | STC743CL | Main program (this module) | Available |
| STC744 | STC743CL | Add stage (performs the class add) | Not found |
| *TC745 | (commented out) | "To update total hours in STCAPL" | Not called |
| STC720 | STC743 (CF02) | Search Teacher Leave Application Batch (fills MAPP#) | Not found |
| STC742 | STC743 (CF03) | View application detail (comment: "Teacher Medical Batch Detail") | Not found |
| SST508 | STC743 | Name assembly | Available (staged copy is a placeholder stub) |
| DAT508 | STC743 | Century-inclusive system date | Available |
| DAT507 | STC743 | Date format conversion | Available (CTLSRC) |
| DAT505 | STC743 | Century-inclusive date build | Available |
| DATE05 | STC743 | Day-difference / backdate computation | Available (staged: `_SUBPROGRAMS\DATE05.rpg`) |
| GETDAT | STC743 | Current date without century | Available |
| TBLF03 / TBLF04 | (commented out) | Legacy 'TCLEVE' table lookup | Not used |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC743FM | STC743 | Entry screen with entitlement panel |
| STC720FM / STC742FM / STC744FM | externals | Not staged |

---

## 17. Error Handling

ERR array: 15 elements x 60 characters (declared `E ERR 1 15 60`); 12 message
slots are populated in the O-spec table. *IN21 highlights the application
number; *IN22 highlights the class-to-add field. Indicators 21-27 are cleared
and ERROR blanked after every display. The ERRMSD data structure (with ERRDD /
ERRDS1 / ERRMM / ERRDS2 / ERRYY slots) builds the ERR,12 message with the
computed earliest-backdate date.

| ID | Error Message | Condition | Raised? |
|---|---|---|---|
| 01 | "Leave Application# must not be BLANK." | MAPP# zero (second pass) | Yes |
| 02 | "Leave Application# is not exist, please check." | STCAPL chain not found | Yes |
| 03 | "ADD class is Not allowed for the LeaveApplication completed." | SAPSTS = 'C' (first pass only) | Yes |
| 04 | "Leave Application is Voided, please check." | SAPSTS = 'V' | Yes |
| 05 | "Pls check who is accessing student before pressing Cmd 05." | Defined only (no Cmd 05 on this screen) | No |
| 06 | "Class specified is not taught by the TEACHER on leave." | No schedule row with the teacher | Yes |
| 07 | "Class already in the application batch, ADD not allowed." | STCRELL5 row exists | Yes |
| 08 | "Class# cannot be BLANK." | CLS# zero | Yes |
| 09 | "ClassToAdd is not affected by TeacherLeaveApplication." | CHKCLS count zero | Yes |
| 10 | "Leave entitlement master for current period not found." | No covering STCETL period | Yes |
| 11 | "Teacher has less than 0.5 hrs.Not allow to apply." | BALLVL < 0.5 | Yes |
| 12 | "Leave application date can not < dd/mm/yyyy." | SAPEDT < earliest backdate (date slots filled) | Yes |

No file I/O error handling exists (read-only stage).

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 in STC743CL, MINLVL=1, PRGNM='STC743' | Silent failure |
| Acting user | &INNBR from SGM580 passed to STC743 and STC744 | Downstream stamping Unable to determine from source code |
| Screen data | Only two editable fields (application #, class #); everything else output | Application data cannot be tampered with at this stage |
| Financial sensitivity | The 0.5-hour balance gate prevents pushing day-unit applications beyond entitlement | 'LV' applications bypass the gate by design (BR-004) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    A[STC743CL] --> B[SGM580 auth]
    A --> C[STC743]
    A --> D[STC744 not staged]
    C --> E[DAT508 DAT507 DAT505 DATE05 GETDAT]
    C --> F[STC720 application search]
    C --> G[STC742 detail view]
    C --> H[SST508 name assembly]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC743CL | SGM580 | Authentication | Program entry |
| STC743CL | STC743 | Main program | After auth |
| STC743CL | STC744 | Add stage | After KEY='KG' |
| STC743 | DAT508 / DAT507 / DAT505 / DATE05 / GETDAT | Date utilities | Startup, display conversions |
| STC743 | STC720 | Application search | CF02 |
| STC743 | STC742 | Detail view | CF03 |
| STC743 | SST508 | Name assembly | Application load |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Controller
    CLP[STC743CL]
    end
    subgraph Program
    RPG[STC743]
    DSPF[STC743FM SCRN1]
    end
    subgraph Chain
    S744[STC744 not staged]
    S720[STC720 not staged]
    S742[STC742 not staged]
    end
    subgraph Shared
    AUTH[SGM580]
    DATEU[DAT505 DAT507 DAT508 DATE05 GETDAT]
    N508[SST508]
    end
    subgraph Data
    APP[STCAPL STCRELL5]
    ENT[STCETL]
    REF[STCMST SCHUSR STCLVT]
    SCHED[SGMCLS SGMCLJ INVCAL]
    CONF[OPTIONS MENUCTL]
    end
    CLP --> AUTH
    CLP --> RPG
    CLP --> S744
    RPG --> DSPF
    RPG --> S720
    RPG --> S742
    RPG --> DATEU
    RPG --> N508
    RPG --> APP
    RPG --> ENT
    RPG --> REF
    RPG --> SCHED
    RPG --> CONF
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC743CL | CLP | Controller | Available |
| STC743 | RPG OPM | Main program | Available |
| STC743FM | DSPF | Screen | Available |
| STC744 / STC720 / STC742 | Unknown | Add / search / detail | Not found |
| SGM580 / SST508 / date utilities | RPG OPM | Auth / naming / dates | Available |
| STCMST, SCHUSR, STCLVT, OPTIONS, MENUCTL, INVCAL, SGMCLS, SGMCLJ | PF/LF | Masters, config, schedule | Available (definitions staged) |
| STCAPL, STCREL/STCRELL5, STCETL | PF/LF | Transactional | Available (definitions not staged; usage confirmed) |
| BLFLD | PF | Legacy table | Commented out (07098) |

---

## 21. Logical Architecture

Standard JDA two-tier architecture:

**Tier 1 -- Controller (CLP):** STC743CL owns authentication and the two-stage
sequence. No business logic; no working files.

**Tier 2 -- Program (OPM RPG):** STC743 is a 573-line OPM RPG program
implementing application loading, validation, the entitlement gate/panel and
the class-to-add checks, with one subroutine (CHKCLS). Control flow uses GOTO
/ TAG labels plus the *IN key indicators.

**Shared services:** SGM580 (auth), the date utilities, SST508 (naming),
STC720/STC742 (popups, not staged), STC744 (add, not staged).

**Data tier:** read-only reference and transactional files; all writes belong
to the un-staged add stage.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | End-to-end workflow |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.12 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| STC743CL lines | 53 |
| STC743 lines | 573 |
| STC743 external calls | 11 active (5 date utilities, SST508, STC720, STC742, + MENUCTL/OPTIONS chains) |
| Error messages | 12 defined; 11 raised (05 unused) |
| Screen formats | 1 (SCRN1, 2 input fields, entitlement panel) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Duplicated validation | The application header is loaded/validated twice per refresh (display pass + second pass); the 'C' check exists only in the first. |
| Indicator-as-found convention | CHAIN result indicator ON = not found (family-wide); N-indicator branches take the found path. |
| Key-list reuse | CHKLVL (teacher + type) for the entitlement scan; UPDETL-style key lists in sibling modules; KEYCLS (app# + class#) for the duplicate check. |
| Date-slot message building | ERR,12 text is assembled in ERRMSD with DD/MM/YYYY slots from the ZDMY8 overlay. |
| July-June entitlement year | Derived from the end date with the month >= 07 / else '07' rule. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC744, STC720, STC742 | Not found in staged source |
| STCAPL, STCREL/STCRELL5, STCETL definitions | Not found in staged source (program usage only) |
| Total-hours / pending-hours update | *TC745 call commented out; 140714 note ("Add Seq#, for update only rec pending hrs") suggests the mechanism moved; current owner Unable to determine from source code |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| Lines 204-209, 382-387 | Legacy BLFLD + TBLF03/TBLF04 'TCLEVE' description lookup replaced by STCLVT chain (07098). |
| Lines 440-461 | 12034 GOTTRX/STCRELL5 detail-status scan (SCRSTS 'W'/'C'/'A') and the tied ERR,03 re-check -- dead code. |
| Lines 250, 255 | Stray GOTO NEXTS comment and a commented ENDDO. |
| STC743CL lines 48-51 | 'KA' return from STC744 and the *TC745 total-hours call -- disabled. |
| Line 31 | BLFLD file spec commented out (07098). |

### 23.5 Indicator Map (CHGINPDFT screens)

CF01=KA (return/end), CF02=KB (application search), CF03=KC (detail view),
CF04=KD (declared, no handler), CF07=KG (accept). Field highlight: *IN21
application number, *IN22 class-to-add. Internal: *IN10 entitlement record
found, *IN21 set for application errors, *IN22 set for class errors;
indicators 21-27 cleared after every EXFMT.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| STCAPL | BIBASSRC/SCSRC | PF | Leave application | Available (definition not staged) |
| STCREL / STCRELL5 | BIBASSRC/SCSRC | PF/LF | Application detail | Available (definition not staged) |
| STCETL | BIBASSRC/SCSRC | PF | Leave entitlement | Available (definition not staged) |
| STCMST | BIBASSRC/SCSRC | PF | Teacher master | Available (definition staged, SST930 folder) |
| SCHUSR | BIBASSRC/SCSRC | PF | School user | Available (definition staged) |
| STCLVT | BIBASSRC/SCSRC | PF | Leave type | Available (definition staged) |
| SGMCLS | BIBASSRC/SCSRC | PF | Class master | Available (definition staged) |
| SGMCLJ | BIBASSRC/SCSRC | PF | Class schedule | Available (definition staged) |
| INVCAL | BIBASSRC/SCSRC | PF | School calendar | Available (definition staged) |
| OPTIONS | BIBASSRC/SCSRC | PF | System options | Available (definition staged) |
| MENUCTL | BIBASSRC/CTLSRC | PF | Screen header | Available (CTLSRC; definition staged) |
| BLFLD | -- | PF | Legacy table | Commented out (07098) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| STC743CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| STC743 | BIBASSRC/SCSRC | RPG OPM | Main program | Available |
| STC744 | Unknown | Unknown | Add stage | Not found |
| STC720 | Unknown | RPG OPM | Application search | Not found |
| STC742 | Unknown | RPG OPM | Detail view | Not found |
| *TC745 | Unknown | -- | Total-hours update | Commented out |
| SGM580 | BIBASSRC/SCSRC | RPG OPM | Auth gate | Available |
| SST508 | CTLSRC | RPG OPM | Name assembly | Available (placeholder stub staged) |
| DAT505 / DAT507 / DAT508 / DATE05 / GETDAT | CTLSRC | RPG OPM | Date utilities | Available |
| TBLF03 / TBLF04 | CTLSRC | RPG OPM | Legacy table lookup | Commented out (not called) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| STC743FM | BIBASSRC/SCSRC | STC743 | Available |
| STC720FM / STC742FM / STC744FM | Unknown | externals | Not found |

### A.4 Printer Files

None referenced by the staged members.

### A.5 Summary

| Category | Available | Not found | Total |
|---|---|---|---|
| Database Files | 11 | 0 (BLFLD commented out) | 12 |
| Programs | 10 | 3 (STC744, STC720, STC742) + 1 commented (*TC745) | 14 |
| Display Files | 1 | 3+ (externals) | 4 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC743CL.CLP | 53 | `01_SOURCE_FILE\STC743_Adding_Exceptional_Classes\STC743CL.CLP` |
| STC743.RPG | 573 | `01_SOURCE_FILE\STC743_Adding_Exceptional_Classes\STC743.RPG` |
| STC743FM.DSPF | 126 | `01_SOURCE_FILE\STC743_Adding_Exceptional_Classes\STC743FM.DSPF` |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 generation from local staged source (S401-S450 batch instructions; copy+adapt from S319 original -- S No 428) |

---

## Appendix D: Program Call Matrix

### D.1 STC743CL (3 called programs)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| 32 | SGM580 | 'SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'STC743', &CANCOD, &STRNUM, &SPELVL | Authentication |
| 40 | STC743 | &INNBR, &CLS#, &TCHR#, &MAPP#, &YM, &KEY | Main program |
| 45 | STC744 | &INNBR, &CLS#, &TCHR#, &MAPP#, &SEQ#, &YM, &KEY1 | Add stage |
| (51) | *TC745 | &INNBR, &MAPP#, &SEQ# | Commented out ("update total hours in STCAPL") |

### D.2 STC743 (11 active external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| 85 | DAT508 | SCDATE | Century-inclusive system date |
| 88, 212, 219, 226, 389, 396, 403 | DAT507 | dates + formats | Format conversions |
| 106 | GETDAT | 0, SYSDT6 | Current date |
| 110 | DATE05 | SYSDT6, INDAT6, 0, WBDAY, 'DMY' | Backdate computation (today - DayBckWrd) |
| 119 | DAT505 | 1, OUTCEN, BCKDT6, BCKDMY | Century-inclusive date build |
| 166 | STC720 | MAPP# | Application search (CF02) |
| 186, 366 | SST508 | STFNAM, STLNAM, STONAM, TCHNAX | Name assembly |
| 342 | STC742 | INNUMB, MAPP# | Detail view (CF03) |
| (204-209, 382-387) | TBLF03 / TBLF04 | 'TCLEVE' ... | Commented out (07098) |

---

*End of STC743 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC743_Adding_Exceptional_Classes\*
*Document standard: Business View v2 | December 2026*
