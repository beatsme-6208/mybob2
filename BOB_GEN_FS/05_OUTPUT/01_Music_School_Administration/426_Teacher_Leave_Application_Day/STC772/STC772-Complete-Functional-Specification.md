# STC772 -- Teacher Leave Application (Day)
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
| Figure 4 | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 12.10 |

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

STC772CL/STC772 is the Teacher Leave Application By Day module. Unlike the
hourly flow (a five-program chain), this is a SINGLE self-contained RPG program:
the controller STC772CL only authenticates the user (SGM580, minimum level 1,
program 'STC772'), creates two per-session working files (WRKTML and WRKREG
with their logical views), calls STC772 once, and cleans up on return.

STC772 performs the whole workflow on three display formats:

1. **Entry (SCRN0):** teacher, day-based leave type, leave start/until dates.
   Every refresh runs a 16-point validation chain (type validity/active/'D'
   unit, teacher existence/quit date, date validity, start<=end, latest
   allowed date from the OPTIONS "DayForward" item, HR-approved monthly
   coverage (STCMLH), entitlement coverage + positive available balance
   (STCETL), overlap against existing non-void applications (STCAPL), days
   applied <= balance).
2. **Impact listing (SCRN1/SCRN2 subfile):** on Cmd07 the program builds a
   day-by-day calendar of the leave period (from the school calendar INVCAL),
   intersects it with the teacher's class schedule (SGMCLJ) to find affected
   class days, applies holiday (SGMCLD), pay-flag (STCMLD override, else 'Y'/
   'Y') and student-enrolment (SSTMTML2) exclusions, and shows the list. Rows
   can be marked 'L' (class detail, SGM601) or 'S' (class students, SST605).
3. **Acceptance:** the next application number is allocated (highest + 1,
   verified by CHAIN, retried on write error); the application header is
   written with status 'A'; one detail row is written per affected class day
   (status 'A', or 'P' when both pay flags are 'N'); the entitlement record is
   updated (used-up += days, balance -= days, audit stamps). The program then
   re-initialises for another application.

Only STC772CL, STC772 and STC772FM are in the staged source. External search
programs STC841 and SST605 are "Not found" in staging; STC770/STC730 are
staged in sibling module folders and used as interfaces only.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC772CL | CLP | 51 | BIBASSRC/SCSRC | Controller -- auth, session working files, single call, cleanup |
| STC772 | RPG OPM | 1487 | BIBASSRC/SCSRC | Entry, validation, impact calculation, acceptance, writes |
| STC772FM | DDS DSPF | 196 | BIBASSRC/SCSRC | Display file (SCRN0, SCRN1 SFLCTL, SCRN2 SFL, SCRN3) |

### 1.2 Scope

This document covers the staged members of the STC772 family and catalogues the
call tree, including the not-staged externals (STC841, SST605) and the
sibling-staged interfaces (STC770, STC730). Downstream approval/cancellation
workflow modules are out of scope (not staged).

---

## 2. Program Overview

### 2.1 STC772CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC772CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 51 |
| Purpose | Authenticate (SGM580, 'STC772', MINLVL=1); create session working files WRKTML/WRKTMLL1 and WRKREG/WRKREGL1/WRKREGL5 under one unique member; call STC772 once; remove members and release overrides |
| Entry Parameters | None (user profile via RTVUSRPRF) |
| External Calls | SGM580, MBRGET, ADDMBR, ADDLFMBR, STC772, ZAPMBR |
| Auth Check | SGM580 with MINLVL=1, PRGNM='STC772'; if CANCOD not 'OK', GOTO END |

The CLP calls STC772 with NO parameters (STC772 has no *ENTRY PLIST usage of
business data; the acting-user number is resolved inside the RPG from MENUPRF).

### 2.2 STC772 -- Main RPG Program (single program, whole workflow)

| Attribute | Value |
|---|---|
| Program Name | STC772 |
| Program Type | OPM RPG (fixed format) |
| Library | BIBASSRC/SCSRC |
| Lines | 1487 |
| Purpose | Day-based leave entry, validation, affected-class calculation, application/detail/entitlement writes |
| Entry Parameters | None (called without PARMs by the CLP) |
| Subroutines | RTRNAM, INTDAT, NEWOPT, LDSFLE, INTSF2, CRTREL, RTRSTD, CRTTML, CMPHR (+ dead CRTREX, GETFEE) |
| Files Accessed | STC772FM (WS), MENUCTL, MENUPRF, INVCAL, OPTIONS (UC), SGMCLS, SGMCLJ (L1/L2), SGMCCU, STCMST, STCAPL (+STCAPLL1), SSTMTML2, STCMLH, STCMLD, SGMCLD (L1), SGMCCA, STCLVT, WRKREG (L5), WRKTML (L1), plus update opens on WRKTML, WRKREGL1, STCAPL, STCETL, STCREL |
| External Calls | DAT508, DAT507, DAT506, DAT505, DAT512, DATCHG, DATE02, GETDAT, SGM525, STC841, STC501, STC770, STC730, SST508, SGM601, SST605 |

Header stamps (creation and amendments, verbatim code tags): written 17 Sep 2014
(Janice Tay) as "Teacher Leave Entry By Day"; 231014 (maternity partial-month
rule); 061015 (affected date vs schedule range); 040816 (logic bugs + max days
forward); 140916 (STC770 call parameter); 081116 (STCREX fields); 290517
(logic bugs); 200717 (form-teacher deduct flag); 041017 (leave types NS, CP);
161117 (rename 'Maternity' to 'By Day'); 250718 (valid logic); 070918 (Cmd02
leave type search); 150120 (overlap containment check); 080920 (overlap for
all leave types); 021220 (STCLVT check when detail not found); 081220 (leave
type 'LA' LOA/Annual includes holiday). The program was renamed from a
maternity-only entry ('ML' hard-coded) to a general day-based entry in the
161117 amendment.

### 2.3 STC772FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC772FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 196 |
| Record Formats | SCRN0 (entry), SCRN1 (SFLCTL, SFLSIZ 13 / SFLPAG 12, OVERLAY, CHANGE 02), SCRN2 (SFL detail), SCRN3 (footer) |
| Screen Titles | "Teacher Leave Application By Day" (SCRN0); "List Of Classes for Teacher On Leave" (SCRN1) |
| Last Modified | 2018-09-12 by TAYLH (%%TS stamp) |

---

## 3. Functional Specification

### 3.1 STC772CL -- Authentication and Session Working Files

| Field | Description |
|---|---|
| Function | STC772CL |
| Description | Authenticate the user and manage the session working-file members around one call to STC772 |
| Trigger | Menu option |
| Processing | 1. RTVUSRPRF to &ASUSR. 2. CALL SGM580 ('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'STC772', &CANCOD, &STRNUM, &SPELVL); if &CANCOD not 'OK' -> END. 3. START1: MBRGET -> &MBR; ADDMBR 'WRKTML' &MBR; OVRDBF WRKTML; ADDLFMBR 'WRKTMLL1' 'WRKTML' &MBR; OVRDBF WRKTMLL1; ADDMBR 'WRKREG' &MBR; OVRDBF WRKREG; ADDLFMBR 'WRKREGL1' 'WRKREG' &MBR; OVRDBF WRKREGL1; ADDLFMBR 'WRKREGL5' 'WRKREG' &MBR; OVRDBF WRKREGL5. 4. START2: CALL STC772 (no parameters). 5. ZAPMBR all five members; DLTOVR WRKTML, WRKREG. 6. END. |
| Programs Called | SGM580, MBRGET, ADDMBR, ADDLFMBR, STC772, ZAPMBR |
| Error Conditions | Auth failure: silent exit |

### 3.2 STC772 -- Startup and Latest-Allowed-Date Computation

| Field | Description |
|---|---|
| Function | Mainline startup |
| Description | Screen header, system date, acting-user number, and the "latest allowed leave end date" computation |
| Processing | 1. CHAIN MENUCTL key 1. 2. CALL DAT508 -> SCDATE (century-inclusive system date); TIME -> TTIME. 3. MOVEL *BLANK WAPLVT/WAPLVD. 4. EXSR INTDAT (reset all working and application-record fields). 5. CALL DAT507 (SCDATE, DMY->YMD) -> CURDTE; CURYM = first 6 of CURDTE. 6. CHAIN MENUPRF by USERID: found -> INUSR# = MENUSR; not found -> INUSR# = 0. 7. OPEN OPTIONS; CHAIN OPTIONS item 8306: found -> WFDAY = CTLQNV ("DayForward" number of days); CLOSE OPTIONS. 8. GETDAT -> SYSDT6; DATCHG (SYSDT6, DMY->MDY) -> WSYMDY; DATE02 (WSYMDY .. +WFDAY days) -> LSTMD6; DATCHG (LSTMD6, MDY->YMD) -> LSTYM6; DAT512 (century 1) -> WLSTDT (YYYYMMDD); DAT507 (WLSTDT, YMD->DMY) -> LSTDT8. |

### 3.3 STC772 -- SCRN0 Command Key Routing

| Field | Description |
|---|---|
| Function | SCRN1 format routing (entry screen) |
| Processing | KA: CMDKEY exit path -> GOTO END (module ends; CLP cleans up). KB (Cmd02, leave type search): CALL STC841 PARM '88' XAPLVT; if blank re-display; else WAPLVT = XAPLVT; CHAIN STCLVT -> WAPLVD = SLVDSC. KC (Cmd03, teacher search): CALL STC501 PARM WAPTC#; if zero re-display; else MOVEL *BLANK WAPTCM; CHAIN STCMST -> EXSR RTRNAM (name). KD (Cmd04, entitlement search): QAPTC#=0; CALL STC770 PARM WAPTC# QAPTC# / QTESYM / WAPLVT QAPLVT; if QAPTC# not 0 -> WAPTC# = QAPTC#, WAPLVT = QAPLVT. KE (Cmd05, leave enquiry): CALL STC730 PARM INUSR# / WAPTC#. The legacy TBLF03/TBLF04 'TCLEVE' lookup is commented out (31088 code tag). After key handling, the validation chain runs (3.4). |

### 3.4 STC772 -- Validation Chain (runs on every refresh)

| Field | Description |
|---|---|
| Function | Validation sequence |
| Processing | In order: 1. WAPLVT blank -> ERR,16, *IN20. 2. CHAIN STCLVT: not found -> ERR,17, *IN20. 3. SLVSTS not 'A' -> ERR,17. 4. SLVUOM not 'D' -> ERR,18. 5. WAPTC# = 0 -> ERR,03, *IN21. 6. CHAIN STCMST: not found -> ERR,01. 7. STQDAT <= CURDTE AND STQDAT not 0 -> ERR,02 ("Teacher is no longer ACTIVE."). 8. VAPSDT = 0 -> ERR,05, *IN22. 9. SGM525 (VAPSDT) flag 'Y' -> ERR,06; else DAT506 (VAPSDT) -> its own message, *IN22. 10. WAPSDT = YMD conversion; WAPSYM = WAPSDT/100. 11. VAPEDT = 0 -> ERR,07, *IN23. 12. SGM525 (VAPEDT) -> ERR,06; DAT506 -> own message. 13. WAPEDT = YMD; WAPEYM = WAPEDT/100. 14. WAPSDT > WAPEDT -> ERR,15, SETON 22/23, GOTO START. 15. WAPEDT > WLSTDT -> build ERRMSD from the ERR,14 date slots (see Technical Observation 23.4), MOVEL ERRMSD ERROR, SETON 23, GOTO START. 16. KETL1 (teacher+type) CHAIN STCMLH: not found -> ERR,12, SETON 20/21, GOTO START. 17. SETLL/READE STCMLH: a record with SMLSDT <= WAPSDT AND SMLEDT >= WAPEDT AND SMLSTS = 'A' -> GOTO CHKETL; loop end -> ERR,09, SETON 21/22/23, GOTO START. 18. CHKETL: SETLL/READE STCETL (KETL1): records with STESYM <= WAPSYM AND STEEYM >= WAPEYM -> BALLVL = STEBAL + STEADD - STEPST; WTESYM = STESYM; WTEUOM = STEUOM; GOTO FNDETL; loop end -> ERR,09. 19. FNDETL: BALLVL <= 0 -> ERR,11, *IN21. 20. Overlap scan: SETLL/READE STCAPLL1 on WAPTC#: skip SAPSTS = 'V'; if (WAPSDT within SAPSDT..SAPEDT) OR (WAPEDT within SAPSDT..SAPEDT) OR (existing period contained: WAPSDT <= SAPSDT AND WAPEDT >= SAPEDT) -> ERR,10, SETON 21/22. 21. Compute WDAY = DATE02 days between start and end + 1 (inclusive). 22. BALLVL < WDAY -> ERR,13, SETON 22/23. 23. Cmd07 not pressed -> GOTO START (re-display). 24. Cmd07: EXSR CRTTML (build calendar), EXSR NEWOPT (build affected-class list + subfile), then the SCRN1/SCRN2 subfile loop (3.5). |

### 3.5 STC772 -- Subfile Loop (SCRN1/SCRN2) and Acceptance

| Field | Description |
|---|---|
| Function | Impact listing and acceptance |
| Processing | WRITESCRN3 (footer) + EXFMT SCRN1 (overlay SFLCTL). SCRN2 rows read one by one: SEL = 'L' -> clear, UPDATE, CALL SGM601 (class detail); SEL = 'S' -> clear, UPDATE, CALL SST605 (class students); any other non-blank SEL is simply cleared (the old error rejection is commented out, 07098). KA -> GOTO START (back to entry). NKG (no Cmd07) -> GOTO SCR02 (re-display). Cmd07: *HIVAL SETGT STCAPL + READP: highest existing number -> XAPP# = SAPPNO + 1; file empty -> XAPP# = 1. RETRY: TIME -> STIME; CHAIN STCAPL XAPP#: not taken -> fill the STCAPL record (SAPPNO=XAPP#, SAPTC#=WAPTC#, SAPLVT=WAPLVT, SAPLDH=WTEUOM, SAPSDT/SAPEDT, SAPSTM=0, SAPTHR=WDAY, SAPSTS='A', SAPRMK blanks, creation stamps CURDTE/STIME/INUSR#, approval stamps SAPADT/SAPATM = CURDTE/STIME with SAPASM=0, cancellation stamps 0); WRITER (error 86 -> GOTO RETRY). Then EXSR CRTREL (details). Then UPDAPL CHAIN STCETL: STEUTL += WDAY; STEBAL -= WDAY; STELUD/STELUT/STELUB = CURDTE/STIME/INUSR#; UPDAT. Then GOTO INIT (re-initialise, new application). |

### 3.6 Subroutine CRTTML -- Leave-Period Calendar

Deletes all WRKTML rows; for each date FRDATE from WAPSDT to WAPEDT: CHAIN
INVCAL (century 1 + date); found -> WTRDAY = DATDAY (weekday), WTCHR# =
WAPTC#, WRITER WRKTML. Only days present in the school calendar become
calendar rows.

### 3.7 Subroutine NEWOPT / LDSFLE -- Affected-Class-Day Calculation

NEWOPT resets the subfile control and calls LDSFLE. LDSFLE:

1. Deletes all WRKREGL1 rows.
2. SETLL/READE SGMCLJL2 by teacher (WAPTC#): each schedule row of the teacher.
3. Per class: CHAIN SGMCLS -- skip if SCLAED < WAPSDT (class ended before the
   leave) or SCLASD > WAPSDT and > WAPEDT (class starts after the leave);
   chain SGMCCU for course name/branch/dates; SETLL/READE SGMCLJL1 (same
   class): keep rows where SCJTCH = WAPTC# and SCJSDT <> SCJEDT and SCJEDT >=
   WAPSDT (schedule not ended before the leave); capture teaching day
   (SCJDAY), times (SCJSTI/SCJETI), planned student counts (STDSTR/STDNUM);
   fall back to CHAIN SGMCLJL1 when no rows matched (04086 amendment).
4. For each calendar day (WRKTML rows, weekday = WCJDAY):
   a. Pay flags: CHAIN STCMLD (KMLD1: teacher+type+year-month): found ->
      WREF1=SMDDPY, WREF2=SMDPAY; not found -> CHAIN STCLVT then BOTH flags =
      'Y' (02120 amendment; the leave type master's own flags are not used).
   b. Holiday check: backward READP over SGMCLDL1: if the day falls in a
      'P'/'C' holiday range -- include only when (WREF1='Y' AND WREF2='Y') OR
      WAPLVT='LA'; otherwise skip the day (the old 'ML'-only and
      relief-pay-'N' logic is commented out).
   c. EXSR RTRSTD (students enrolled on the day via SSTMTML2): count <= 0 ->
      skip the day.
   d. Skip if the day is <= the schedule start or >= the schedule end (06105).
   e. WRITER WRKREG (branch WTRNUM, lesson date WPRDTE, flags, etc.).
5. Load the subfile: read WRKREGL1 rows into SCRN2 fields (YGUSNM course
   name, YTRNUM branch, YCLNUM class, YCJDAY weekday, YCJSTI/YCJETI times,
   YCLAED class end date, VPRDTE lesson date, YCDEPY/YCRPAY flags, YNOSTD
   student count recomputed via RTRSTD). SFSTRT=1.

### 3.8 Subroutine CRTREL -- Write Detail Records

SEQ#=0; READ WRKREGL5 (lowest key): per row SEQ# += 1; fill the STCREL
record: SCAPP#=XAPP#, SCASEQ=SEQ#, SCMTC#=WAPTC#, SCCLS#=WCLNUM, SCCCS#=
WGUNUM, SCCRSC=course name (CHAIN SGMCCU), SCCDAY=WCJDAY, SCLADT=WPRDTE,
SCCSTR=WTRNUM (branch), SCSTD#/SCSTDN=student counts, SCCSTI/SCCETI=times,
SCCHR#=WHR (EXSR CMPHR: (end-start) in decimal hours), SCLES#=LESON (default
4, or SGALE# from CHAIN SGMCCA), SCLHRS=SCLPEK (from CHAIN SGMCLS). Re-run
RTRSTD; skip the row when the student count is 0. Status: WREF1='N' AND
WREF2='N' -> SCRSTS='P', SCRPST='P'; else SCRSTS='A', SCRPST='A'. Audit
stamps set (create/update = now/INUSR#); pay/cancel fields zero-filled.
WRITER STCREL. The deduction-transaction call (CRTREX) is commented out
(08116 / 23104).

### 3.9 Subroutine RTRSTD -- Student Count for a Date

SETLL/READE SSTMTML2 by class (WCLNUM): skip rows with SSMCSD = SSMCED;
SSMCED = 0 treated as 99999999; count (YNOSTD += 1) rows whose enrolment
window (SSMCSD..SSMCED) covers LVDATE.

### 3.10 Subroutine CMPHR -- Compute Class Hours

Convert SCCSTI/SCCETI (HHMM) to total minutes; WHR = (end minutes - start
minutes) / 60 (decimal hours, 5,2).

### 3.11 Subroutines RTRNAM / INTDAT / INTSF2

RTRNAM: CALL SST508 (STFNAM, STLNAM, STONAM -> TCHNAX); WAPTCM = TCHNAX.
INTDAT: zero/blank every working field and the full STCAPL record buffer.
INTSF2: clear the SCRN2 subfile fields.

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (STC772CL) | Auth; session working files | Menu call | Authenticated user; isolated work data | SGM580, MBRGET/ADDMBR/ADDLFMBR/ZAPMBR |
| Entry screen (SCRN0 loop) | Field entry, searches, validation dispatch | Keystrokes; STCMST/STCLVT/STCMLH/STCETL/STCAPL reads | Valid entry data (WAPTC#, WAPLVT, WAPSDT, WAPEDT, WDAY, WTEUOM, BALLVL) | MENUCTL, MENUPRF, OPTIONS, DAT utilities, STC841, STC501, STC770, STC730, SST508 |
| Impact calculator (CRTTML + NEWOPT/LDSFLE + RTRSTD) | Calendar, schedule intersection, exclusions | Valid entry data | WRKTML calendar rows; WRKREG class-day rows | INVCAL, SGMCLJ, SGMCLS, SGMCCU, SGMCLD, SSTMTML2, STCMLD, STCLVT |
| Subfile controller (SCRN1/2/3) | Display, L/S inspection, Cmd07 gate | WRKREG rows | Accept decision | SGM601, SST605 |
| Persistence (acceptance) | Application number, header write, detail writes, entitlement update | Accepted entry data | STCAPL row, STCREL rows, STCETL update | STCAPL, STCREL, STCETL, DAT utilities |
| Reset (INTDAT/INTSF2) | Re-initialise for another application | -- | Clean buffers | -- |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. STC772CL authenticates (SGM580, SCH, level 1, 'STC772'); failure ends
   silently. The CLP creates one session member across WRKTML/WRKTMLL1 and
   WRKREG/WRKREGL1/WRKREGL5 and overrides all five files.
2. STC772 opens: MENUCTL header, system date (DAT508/DAT507), acting-user
   number (MENUPRF), and the latest allowed leave end date (OPTIONS item 8306
   "DayForward" + today, via GETDAT/DATCHG/DATE02/DAT512/DAT507).
3. SCRN0: the user enters or searches teacher (Cmd03), leave type (Cmd02),
   start/until dates, optionally pre-fills from entitlement search (Cmd04) or
   reviews leave history (Cmd05). Every refresh runs the 16-point validation
   chain; errors appear in red with the offending field highlighted.
4. Cmd07 with all validations passing: CRTTML builds the leave-period calendar
   from INVCAL; LDSFLE intersects the teacher's SGMCLJ schedule with the
   calendar, applies holiday/pay-flag/student-enrolment exclusions, and writes
   WRKREG rows; the subfile (SCRN1/SCRN2) lists the affected class days.
5. On the listing: rows can be marked 'L'/'S' for inspection; Cmd01 returns to
   the entry screen; Cmd07 accepts: allocate next application number, write
   STCAPL (status 'A'), write one STCREL detail per affected class day (CRTREL
   + CMPHR + RTRSTD re-check), update STCETL (used-up +=, balance -=, audit).
6. The program re-initialises (INTDAT) and returns to the entry screen for
   another application. Cmd01 on the entry screen ends the program; the CLP
   removes the session members and ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Teacher Leave Application By Day] --> B[STC772CL]
    B --> C{SGM580 auth OK}
    C -->|fail| Z[Exit silently]
    C -->|pass| W[Create WRKTML and WRKREG session member]
    W --> D[STC772 SCRN0 entry]
    D -->|Cmd01| X[CLP removes members] --> Z
    D -->|Cmd02/03/04/05| D
    D -->|Enter| E{16-point validation chain}
    E -->|any failure| D
    E -->|pass, no Cmd07| D
    E -->|pass, Cmd07| F[CRTTML build calendar from INVCAL]
    F --> G[LDSFLE intersect schedule, holidays, flags, students]
    G --> H[SCRN1 subfile: affected class days]
    H -->|Cmd01| D
    H -->|mark L or S| H1[SGM601 class detail or SST605 students] --> H
    H -->|Cmd07| I[Allocate next application number]
    I --> J[Write STCAPL status A]
    J --> K[CRTREL write STCREL per class day]
    K --> L[Update STCETL used up and balance]
    L --> M[INTDAT reset] --> D
```

---

## 6. Decision Logic

### 6.1 Validation order (SCRN0 refresh)

| Step | Condition | Action |
|---|---|---|
| 1 | Leave type blank | ERR,16, re-display (*IN20) |
| 2 | STCLVT chain not found | ERR,17, re-display |
| 3 | SLVSTS not 'A' | ERR,17, re-display |
| 4 | SLVUOM not 'D' | ERR,18, re-display |
| 5 | Teacher number zero | ERR,03, re-display (*IN21) |
| 6 | STCMST chain not found | ERR,01, re-display |
| 7 | STQDAT <= today and not 0 | ERR,02, re-display |
| 8 | Start date blank | ERR,05, re-display (*IN22) |
| 9 | SGM525 / DAT506 invalid start date | ERR,06 / utility message, re-display |
| 10 | End date blank | ERR,07, re-display (*IN23) |
| 11 | SGM525 / DAT506 invalid end date | ERR,06 / utility message, re-display |
| 12 | Start > End | ERR,15, SETON 22/23, re-display |
| 13 | End > latest allowed date (today + DayForward) | ERR,14 text with computed date, SETON 23, re-display |
| 14 | STCMLH: no teacher+type record | ERR,12, SETON 20/21, re-display |
| 15 | STCMLH: no active 'A' period covering the leave | ERR,09, SETON 21/22/23, re-display |
| 16 | STCETL: no period covering, or available balance <= 0 | ERR,09 / ERR,11, re-display |
| 17 | Overlapping non-void application exists | ERR,10, SETON 21/22, re-display |
| 18 | Days applied (inclusive) > available balance | ERR,13, SETON 22/23, re-display |
| 19 | All pass, Cmd07 not pressed | Re-display SCRN0 |
| 20 | All pass, Cmd07 | Build calendar + class list; show subfile |

### 6.2 Available balance computation

| Component | Source |
|---|---|
| STEBAL (balance) | STCETL record whose STESYM <= WAPSYM and STEEYM >= WAPEYM |
| + STEADD (adjustment) | same record |
| - STEPST (pending/pre-allocated) | same record |
| = BALLVL | compared with 0 (must be positive) and with WDAY (days applied) |

### 6.3 Holiday / pay-flag decision per affected day

| Condition | Result |
|---|---|
| STCMLD override found for teacher+type+year-month | flags = SMDDPY / SMDPAY |
| No override | both flags = 'Y' (02120; STCLVT chained but its flags unused) |
| Day is 'P'/'C' holiday AND flags both 'Y' | day INCLUDED |
| Day is 'P'/'C' holiday AND type = 'LA' | day INCLUDED |
| Day is 'P'/'C' holiday otherwise | day SKIPPED |
| Student count on day = 0 | day SKIPPED |
| Day outside schedule window (<= SCJSDT or >= SCJEDT) | day SKIPPED |

### 6.4 Detail status decision (CRTREL)

| Condition | SCRSTS / SCRPST |
|---|---|
| WREF1='N' AND WREF2='N' (no deduct, no relief pay) | 'P' / 'P' |
| otherwise | 'A' / 'A' |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Unauthenticated | SGM580 not 'OK' | Program end (silent) |
| Entry (SCRN0) | refresh / key handling | Validation result shown; searches; END on Cmd01 |
| Validation failed | any ERR condition | Entry (error shown) |
| Subfile (SCRN1/2) | Cmd07 pass | Impact listing shown |
| Subfile | Cmd01 | Entry |
| Subfile | mark L / S | SGM601 / SST605 popup, then listing |
| Acceptance | Cmd07 on listing | STCAPL + STCREL written, STCETL updated; reset |
| After acceptance | INTDAT | Entry (new application) |
| Program end | Cmd01 / LR | CLP cleanup (ZAPMBR x5, DLTOVR) |

---

## 8. Business Rules

Embedded from `STC772-Business-Rules-Wiki.md` (full list):

| ID | Rule | Source |
|---|---|---|
| BR-001 | Access restricted to School Users, min level 1, via SGM580 program 'STC772'; silent exit on failure | STC772CL lines 17-20 |
| BR-002 | Only day-based leave types (unit 'D') may be applied here; hourly types go to STC705 | STC772 lines 268-272 |
| BR-003 | Leave type must be entered, exist in STCLVT, and be active ('A') | STC772 lines 250-275 |
| BR-004 | Teacher must exist in STCMST; quit date on/before today (non-zero) is rejected | STC772 lines 279-300 |
| BR-005 | Start/end dates must be present, valid (SGM525 format, DAT506 calendar), and start <= end | STC772 lines 327-401 |
| BR-006 | Leave end date cannot exceed today + OPTIONS item 8306 "DayForward" | STC772 lines 127-182, 404-415 |
| BR-007 | Teacher+type must have an HR-approved monthly record (STCMLH); an active ('A') period must cover the leave | STC772 lines 418-451 |
| BR-008 | A STCETL period must cover the leave; available balance (balance + adjustment - pending) must be positive | STC772 lines 453-479 |
| BR-009 | No overlapping non-void application (containment check added by 150120); overlap = start inside, end inside, or full containment | STC772 lines 483-507 |
| BR-010 | Days applied (calendar-inclusive) cannot exceed the available balance | STC772 lines 551-567 |
| BR-011 | Acceptance writes the application as status 'A' with number = highest + 1 (retry on write conflict) | STC772 lines 627-660 |
| BR-012 | Affected class days = leave-period calendar days falling on the teacher's scheduled teaching weekdays; classes outside the period are ignored | CRTTML lines 1409-1438; LDSFLE lines 746-962 |
| BR-013 | 'P'/'C' holiday days included only when both pay flags are 'Y' or type is 'LA'; the relief-pay-'N' override is commented out | STC772 lines 905-935 |
| BR-014 | Per-day pay flags from STCMLD override when present; else both flags default to 'Y' (02120; STCLVT flags no longer used) | STC772 lines 885-904 |
| BR-015 | Days with zero enrolled students (SSTMTML2, open end = far future) are excluded | RTRSTD lines 1158-1191; exclusions 941-943, 1060-1062 |
| BR-016 | One STCREL detail per affected class day; status 'P' when both flags 'N', else 'A'; lesson count default 4 or SGMCCA count; deduction-transaction creation commented out | CRTREL lines 1026-1154 |
| BR-017 | Acceptance updates STCETL: used-up += days, balance -= days, audit stamped | STC772 lines 662-676 |
| BR-018 | Search aids: Cmd02 leave type (STC841 '88'), Cmd03 teacher (STC501), Cmd04 entitlement (STC770, pre-fills teacher+type), Cmd05 leave enquiry (STC730) | STC772 lines 210-247, 304-310 |
| BR-019 | Subfile marks: 'L' -> SGM601 class detail; 'S' -> SST605 class students; other marks silently cleared | STC772 lines 594-623 |
| BR-020 | Controller creates one session member across WRKTML/WRKTMLL1 + WRKREG/WRKREGL1/L5 and removes it on return | STC772CL lines 26-48 |
| BR-021 | After acceptance the program re-initialises for another application (GOTO INIT) | STC772 line 677; INTDAT 697-726 |
| BR-022 | Screen shows the century-inclusive system date and clock time | STC772 lines 101-104 |

---

## 9. User Stories

Embedded from `STC772-User-Stories.md` (full list):

### US-001 | Access the Module as an Authorised School User

**As a** school administrator, **I want to** be sure that only authorised
school staff can open the module, **so that** teacher leave records are
protected. Acceptance: only School Users with min level 1 for 'STC772' are let
in; unauthorised users return silently.

### US-002 | Enter the Teacher, Leave Type and Leave Period

**As a** school administrator, **I want to** enter or search the teacher, the
day-based leave type and the period on one screen, **so that** I can request
day-based leave in one step. Acceptance: typed/searched teacher shows the name;
active 'D' unit type shows the description; the day count is calculated and
shown; every refresh runs the full validation.

### US-003 | Use the Search Aids

**As a** school administrator, **I want** search shortcuts for leave type
(Cmd02), teacher (Cmd03), entitlement (Cmd04, pre-fills teacher+type) and
leave history (Cmd05), **so that** I can fill the screen accurately.
Acceptance: each popup fills the fields; cancel re-displays.

### US-004 | Be Told Immediately When the Entry Breaks a Leave Rule

**As a** school administrator, **I want** every rule checked on each refresh
with a clear message, **so that** I know what to fix. Acceptance: the 16-point
chain (validation table above) shows the first failing rule in red with the
offending field highlighted.

### US-005 | See the Class Days Affected Before Accepting

**As a** school administrator, **I want** the exact class days the leave
releases, **so that** I can verify the period. Acceptance: calendar x schedule
intersection; holiday/pay-flag/enrolment exclusions; row shows school, class,
course, dates, weekday, times, students, affected date, flags.

### US-006 | Inspect a Selected Class Before Deciding

**As a** school administrator, **I want** to mark a row 'L' (class detail,
SGM601) or 'S' (class students, SST605), **so that** I can check before
accepting. Acceptance: mark cleared after the call; other characters silently
cleared; empty list cannot be accepted.

### US-007 | Accept the Application and Have the Records Written

**As a** school administrator, **I want** Cmd07 to write the application
(status 'A'), one detail per affected class day, and update the entitlement,
**so that** the leave takes effect immediately. Acceptance: next number with
retry; detail status 'P' only when both flags 'N'; entitlement used-up +=
days, balance -= days; deduction-transaction creation removed (handled
elsewhere, Unable to determine from source code).

### US-008 | Apply Another Leave Immediately After Acceptance

**As a** school administrator, **I want** the program to reset after a
successful accept, **so that** I can enter the next teacher's leave without
leaving. Acceptance: working fields reset, entry screen re-displayed; Cmd01
ends the module with CLP cleanup.

---

## 9A. Embedded ERD (Business View)

This section embeds the FULL content of STC772-ERD.md (entity overview,
ERD diagrams, entity definitions with field tables, relationship descriptions,
and key design notes). It is identical in content -- do not summarise.

### 9A.1. Entity Overview

STC772 is a single program that reads eight reference/schedule files, writes
three transactional files, and maintains one entitlement balance. The central
transactional entities are Leave Application (STCAPL) and Leave Application
Detail (STCREL), both written at acceptance.

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Teacher | STCMST | Teacher Number | Existence + quit-date check; name (read) |
| Leave Type | STCLVT | Leave Type (2A) | Existence / active / day-unit checks; description (read) |
| Monthly Leave Approval | STCMLH | Teacher + Leave Type (+ period) | HR-approved monthly periods; must exist and cover the leave with status 'A' (read) |
| Leave Date Pay Override | STCMLD | Teacher + Leave Type + Year-Month | Per-day deduct / relief-pay flags (read) |
| Leave Entitlement | STCETL | Teacher + Leave Type + Start Year-Month | Period coverage + available balance; **updated at acceptance** |
| Leave Application | STCAPL | Application Number | Next-number allocation; overlap scan; **written at acceptance** |
| Leave Application Index | STCAPLL1 | Teacher (+ leave type) | Scan of the teacher's existing applications |
| Leave Application Detail | STCREL | Application Number + Sequence | **One row per affected class day, written at acceptance** |
| Class | SGMCLS | Class Number | Class dates (skip classes outside the leave); lesson peak (read) |
| Class Schedule | SGMCLJ (L1 by class, L2 by teacher) | Class / Teacher | Scheduled teaching day, times, student counts (read) |
| Course Unit | SGMCCU | Course Unit Number | Course name, branch (read) |
| Course Attribute | SGMCCA | Course Unit Number | Lesson count per course, default 4 (read) |
| Class Holiday | SGMCLD (via SGMCLDL1) | Holiday period + type | Public ('P') / school ('C') holidays (read) |
| Student Enrolment Period | SSTMTML2 | Class Number | Students enrolled on a date (read) |
| School Calendar | INVCAL | Century + Date (week) | Weekday of each day in the leave period (read) |
| System Option | OPTIONS | Item 8306 | "DayForward" latest-allowed-date offset (read) |
| User Preference | MENUPRF | User ID | Numeric user number for stamps (read) |
| System Control | MENUCTL | positional (key 1) | Screen header text (read) |
| Session Leave Calendar | WRKTML (+ WRKTMLL1) | member-qualified per session | Day-by-day calendar of the leave period (written by CRTTML) |
| Session Class-Day Register | WRKREG (+ WRKREGL1, WRKREGL5) | member-qualified per session | Affected class days; feeds the subfile and the detail writes |

---

### 9A.2. ERD Diagrams

> **Note:** Entity names below are business terms. Physical file names appear
> only in the metadata block, the Entity Overview table, and the Entity
> Definitions headings.

#### Figure 4 -- Leave Application Core Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER {
        number TeacherNumber PK
        string TeacherName
        number QuitDate
    }
    LEAVE_TYPE {
        string LeaveType PK
        string LeaveDescription
        char Status
        char UnitOfMeasure
    }
    MONTHLY_LEAVE_APPROVAL {
        number TeacherNumber PK
        string LeaveType PK
        number PeriodFrom
        number PeriodTo
        char ApprovalStatus
    }
    LEAVE_ENTITLEMENT {
        number TeacherNumber PK
        string LeaveType PK
        number PeriodFromYM PK
        number Balance
        number Adjustment
        number Pending
        number UsedUp
    }
    LEAVE_APPLICATION {
        number ApplicationNumber PK
        number TeacherNumber FK
        string LeaveType FK
        number StartDate
        number EndDate
        char Status
        number DaysApplied
    }
    LEAVE_APPLICATION_DETAIL {
        number ApplicationNumber PK
        number Sequence PK
        number ClassNumber
        number LessonDate
        char DetailStatus
        char DeductPayFlag
        char ReliefPayFlag
    }
    TEACHER ||--o{ MONTHLY_LEAVE_APPROVAL : "has HR approved periods"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    LEAVE_TYPE ||--o{ MONTHLY_LEAVE_APPROVAL : "classifies"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
```

#### Figure 4b -- Schedule and Impact-Calculation Relationships

> **Figure 4b -- ERD**
> Rendered image (to be created separately): `diagrams/fig4b_erd_schedule.jpg`

```mermaid
erDiagram
    CLASS {
        number ClassNumber PK
        number ClassStartDate
        number ClassEndDate
    }
    CLASS_SCHEDULE {
        number ClassNumber FK
        number TeacherNumber FK
        string TeachingDayOfWeek
        number ScheduleStart
        number ScheduleEnd
        string StartTIme
        string EndTime
    }
    COURSE_UNIT {
        number CourseUnitNumber PK
        string CourseName
        number BranchNumber
    }
    CLASS_HOLIDAY {
        number HolidayStart
        number HolidayEnd
        string HolidayType
    }
    STUDENT_ENROLMENT {
        number ClassNumber FK
        number EnrolmentStart
        number EnrolmentEnd
    }
    SCHOOL_CALENDAR {
        number CalendarDate PK
        string DayOfWeek
    }
    SESSION_CLASS_DAY {
        number BranchNumber
        number LessonDate
        string PayFlags
    }
    CLASS ||--o{ CLASS_SCHEDULE : "scheduled by"
    TEACHER ||--o{ CLASS_SCHEDULE : "teaches"
    CLASS_SCHEDULE ||--o{ SESSION_CLASS_DAY : "generates"
    CLASS ||--o{ STUDENT_ENROLMENT : "enrolled in"
    CLASS_HOLIDAY }o--o{ SESSION_CLASS_DAY : "excludes days"
    SCHOOL_CALENDAR ||--o{ SESSION_CLASS_DAY : "weekday source"
    COURSE_UNIT ||--o{ CLASS : "courses in"
```

---

### 9A.3. Entity Definitions

Field lists below are limited to what the staged program sources prove. For
files whose definitions are NOT staged (STCMLH, STCMLD, STCETL, STCAPL,
STCREL, WRKTML, WRKREG), fields are those referenced by STC772 source; the
full layout is "Unable to determine from source code".

#### 9A.3.1 Teacher (STCMST)

Chained by Teacher Number.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Primary key |
| Family Name / Last Name / Other Name | Character | Name parts (STFNAM, STLNAM, STONAM) -- SST508 assembly |
| Quit Date (STQDAT) | Numeric 8,0 | 'no longer ACTIVE' check: rejected when non-zero and <= current date |

Complete layout: Unable to determine from source code (file definition not
staged; a staged copy exists under the SST930 folder for a different context).

#### 9A.3.2 Leave Type (STCLVT)

Chained by Leave Type (2 characters). Staged DDS exists
(`01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`).

| Field | Type | Business meaning |
|---|---|---|
| Leave Type | Character 2 | Key |
| Leave Description (SLVDSC) | Character 35 | Shown beside the type |
| Status (SLVSTS) | Character 1 | 'A' = active |
| Unit of Measure (SLVUOM) | Character 1 | 'D' = day; only unit accepted by this module |

#### 9A.3.3 Monthly Leave Approval (STCMLH)

Chained and read (SETLL/READE) on teacher + leave type.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Key part 1 |
| Leave Type | Character 2 | Key part 2 |
| Period From (SMLSDT) | Numeric 8,0 | Approved period start |
| Period To (SMLEDT) | Numeric 8,0 | Approved period end |
| Status (SMLSTS) | Character 1 | 'A' = active; coverage requires this value |

Complete layout: Unable to determine from source code (definition not staged).

#### 9A.3.4 Leave Date Pay Override (STCMLD)

Chained on teacher + leave type + leave year-month (KMLD1 key list).

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Key part 1 |
| Leave Type | Character 2 | Key part 2 |
| Period From / Year-Month (SMLSDT / WCLAYM) | Numeric | Key part 3 (year-month) |
| Deduct From Pay (SMDDPY) | Character 1 | Per-day override of the teacher-pay deduction flag |
| Relief Pay (SMDPAY) | Character 1 | Per-day override of the reliever-pay flag |

Complete layout: Unable to determine from source code (definition not staged).

#### 9A.3.5 Leave Entitlement (STCETL)

Read (SETLL/READE) on teacher + leave type; **updated at acceptance** via the
UPDAPL key list (teacher + leave type + entitlement start year-month).

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Key part 1 |
| Leave Type | Character 2 | Key part 2 |
| Period From Year-Month (STESYM) | Numeric 6,0 | Entitlement period start (YYYYMM) |
| Period To Year-Month (STEEYM) | Numeric 6,0 | Entitlement period end (YYYYMM) |
| Balance (STEBAL) | Numeric 7,2 | Remaining entitlement |
| Adjustment (STEADD) | Numeric | Add to balance |
| Pending (STEPST) | Numeric | Pre-allocated / pending (subtracted for availability) |
| Used Up (STEUTL) | Numeric | Consumed; **increased by days applied at acceptance** |
| Unit of Measure (STEUOM) | Character 1 | Copied onto the application header (SAPLDH) |
| Update audit (STELUD / STELUT / STELUB) | -- | Last update date / time / user (stamped at acceptance) |

Complete layout: Unable to determine from source code (definition not staged).

#### 9A.3.6 Leave Application (STCAPL)

Header of a leave application. Read via STCAPLL1 (positioned on teacher, and
scanned for overlaps) and via SETGT/READP for next-number allocation.
**Written at acceptance.**

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Application Number (SAPPNO) | Numeric 8,0 | Key; next = highest + 1 |
| Teacher Number (SAPTC#) | Numeric 5,0 | Teacher on leave |
| Leave Type (SAPLVT) | Character 2 | Type applied |
| Day/Hour Flag (SAPLDH) | Character 1 | Set from the entitlement unit of measure (STEUOM, expected 'D') |
| Start Date (SAPSDT) / End Date (SAPEDT) | Numeric 8,0 | Leave period (YYYYMMDD) |
| Status (SAPSTS) | Character 1 | 'A' written at acceptance; 'V' = voided (skipped by overlap scan) |
| Time (SAPSTM) | Numeric | Zero-filled at write |
| Days Applied (SAPTHR) | Numeric 3,0 | Number of calendar days applied |
| Remarks (SAPRMK) | Character | Blanks at write |
| Creation audit (SAPCDT / SAPCTI / SAPCSM) | -- | Date / time / user number |
| Approval audit (SAPADT / SAPATM / SAPASM) | -- | Date/time set to the creation stamp; approver number zero-filled |
| Cancellation audit (SAPCCM / SAPCCD / SAPCCT) | -- | Zero-filled at write |

Complete layout: Unable to determine from source code (definition not staged).

#### 9A.3.7 Leave Application Detail (STCREL)

One detail per affected class day. **Written at acceptance** (CRTREL), keyed by
application number + sequence.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Application Number (SCAPP#) | Numeric 8,0 | Key part 1 |
| Sequence (SCASEQ) | Numeric 3,0 | Key part 2 (1..n over the working register) |
| Teacher Number (SCMTC#) | Numeric 5,0 | Teacher |
| Class Number (SCCLS#) | Numeric | Relieved class |
| Course Unit Number (SCCCS#) | Numeric | Course |
| Course Name (SCCRSC) | Character | From the course unit |
| Day of Week (SCCDAY) | Character 1 | Teaching day of week |
| Lesson Date (SCLADT) | Numeric 8,0 | Affected date |
| Branch Number (SCCSTR) | Numeric 3,0 | From the course unit (STRNUM) |
| Student Count (SCSTD# / SCSTDN) | Numeric | Planned / enrolled counts |
| Start / End Time (SCCSTI / SCCETI) | Numeric 4,0 | Class lesson times |
| Class Hours (SCCHR#) | Numeric 5,2 | (end - start) in decimal hours |
| Lesson Count (SCLES#) | Numeric | Default 4, or course attribute count (SGALE#) |
| Class Lesson Peak (SCLHRS) | Character | From SGMCLS (SCLPEK) |
| Deduct From Pay (SCDEPY) / Relief Pay (SCRPAY) | Character 1 | Resolved per-day flags |
| Detail Status (SCRSTS) | Character 1 | 'P' when both flags 'N'; else 'A' |
| Pay Relief Status (SCRPST) | Character 1 | Same value as SCRSTS at write |
| Create/Update/Pay/Cancel audits (SCPCD..SCPFID, SCPV*) | -- | Creation and update stamps set; others zero-filled |

Complete layout: Unable to determine from source code (definition not staged).

#### 9A.3.8 Class (SGMCLS)

Chained by Class Number. Fields used: class start (SCLASD), class end
(SCLAED), lesson peak (SCLPEK). Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCLS.pf`.

#### 9A.3.9 Class Schedule (SGMCLJ, logicals SGMCLJL1 / SGMCLJL2)

L1 = by class number; L2 = by teacher number (used for the teacher's class
scan). Fields used: teacher (SCJTCH), teaching day (SCJDAY), schedule start
(SCJSDT), schedule end (SCJEDT), start time (SCJSTI), end time (SCJETI),
planned student start/number (STDSTR, STDNUM). Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\SGMCLJ.pf`, `SGMCLJL1.lf`, `SGMCLJL2.lf`.

#### 9A.3.10 Course Unit (SGMCCU) and Course Attribute (SGMCCA)

SGMCCU chained by course unit number: course name (SGUSNM), branch (STRNUM),
course dates. SGMCCA chained by course unit number: lesson count (SGALE#,
default 4 when not found). Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCLJ.pf`
folder holds SGMCLS/SGMCLJ; SGMCCU/SGMCCA definitions were referenced by this
program (usage confirmed).

#### 9A.3.11 Class Holiday (SGMCLD, via SGMCLDL1)

Read from highest key downward (SETGT/READP) per affected date. Fields used:
holiday start (SCLSDT), holiday end (SCLSDT range end), holiday type (SCLTYP:
'P' public, 'C' school). Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCLD`
family (SGMCLDL1.lf staged).

#### 9A.3.12 Student Enrolment Period (SSTMTML2)

Read by class number; fields: enrolment start (SSMCSD), enrolment end (SSMCED;
zero treated as 99999999 = far future). Counts students whose enrolment covers
the affected date.

#### 9A.3.13 School Calendar (INVCAL)

Chained by century (1) + date (WTMDT6); returns the weekday (DATDAY). Used to
walk the leave period day by day. Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\INVCAL.pf`.

#### 9A.3.14 System Option (OPTIONS), User Preference (MENUPRF), System Control (MENUCTL)

OPTIONS item 8306 -> "DayForward" (CTLQNV -> WFDAY, days forward limit).
MENUPRF chained by user ID -> numeric user number (INUSR#) for stamps.
MENUCTL key 1 -> screen header (CTLCTR / CTLSCR). Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf`, `MENUCTL.pf`.

#### 9A.3.15 Session Leave Calendar (WRKTML, via WRKTMLL1)

Written by CRTTML: one row per day of the leave period that exists in the
school calendar. Fields used: date (WTMDT6 / WTMDT8), teacher (WTCHR#),
weekday (WTRDAY). Definition not staged -- layout inferred from usage.

#### 9A.3.16 Session Class-Day Register (WRKREG, via WRKREGL1 / WRKREGL5)

Written by LDSFLE (one row per affected class day) and consumed by CRTREL
(WRKREGL5 read for the detail writes) and by the subfile load (WRKREGL1
read). Fields used: branch (WTRNUM), lesson date (WPRDTE), course (WGUNUM),
course name (WSTELH), class (WCLNUM), weekday (WCJDAY), times (WCJSTI /
WCJETI), student counts (WSNUMB / WTDNUM), flags (WREF1 / WREF2), use-by logic
flag (WGUTYP='G'). Definition not staged -- layout inferred from usage.

---

### 9A.4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign
keys are evidenced.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher | Leave Application | STCMST -> STCAPL | One-to-many | Confirmed | Overlap scan positions STCAPLL1 on the teacher; STC741 (void) loads the header by application number. |
| R-002 | Leave Application | Leave Application Detail | STCAPL -> STCREL | One-to-many | Confirmed | CRTREL writes one detail per affected class day with sequence 1..n. |
| R-003 | Teacher | Monthly Leave Approval | STCMST -> STCMLH | One-to-many | Confirmed | CHAIN + SETLL/READE on teacher + type; an active 'A' record must cover the leave. |
| R-004 | Teacher | Leave Entitlement | STCMST -> STCETL | One-to-many (per type/period) | Confirmed | SETLL/READE on teacher + type; covering record must exist with positive available balance; updated at acceptance. |
| R-005 | Leave Type | Leave Entitlement / Monthly Approval / Application | STCLVT -> STCETL, STCMLH, STCAPL | One-to-many | Confirmed | Leave type is a key part of STCMLH/STCETL and a field on STCAPL. |
| R-006 | Teacher | Class Schedule | STCMST -> SGMCLJL2 | One-to-many | Confirmed | L2 positions on the teacher; rows where SCJTCH = teacher are the teaching schedule. |
| R-007 | Class | Class Schedule | SGMCLS -> SGMCLJL1 | One-to-many | Confirmed | L1 positions on the class number; SCJSDT<>SCJEDT required. |
| R-008 | Class Schedule | Session Class-Day Register | SGMCLJL1 -> WRKREG | One-to-many (filtered) | Confirmed | Each teaching day-of-week generates one register row per leave-period calendar day falling on that weekday, subject to holiday/enrolment exclusions. |
| R-009 | Session Class-Day Register | Leave Application Detail | WRKREG -> STCREL | One-to-one (at acceptance) | Confirmed | CRTREL reads WRKREGL5 and writes one detail per row. |
| R-010 | Class | Student Enrolment Period | SGMCLS -> SSTMTML2 | One-to-many | Confirmed | Enrolment rows counted for the affected date (zero count = day excluded). |
| R-011 | School Calendar | Session Leave Calendar | INVCAL -> WRKTML | One-to-many (per day) | Confirmed | One calendar row per leave-period day present in INVCAL. |
| R-012 | Class Holiday | Session Class-Day Register | SGMCLD -> WRKREG | Exclusion guard | Confirmed | 'P'/'C' holiday days are excluded unless both pay flags are 'Y' or type is 'LA'. |
| R-013 | Course Unit | Class / Course Attribute | SGMCCU -> SGMCLS, SGMCCA | Reference | Confirmed | Course name/branch for detail rows; lesson count default 4. |
| R-014 | System Control / Option / Preference | (screens, stamps) | MENUCTL, OPTIONS, MENUPRF | Support | Confirmed | Header text; DayForward limit; acting-user number. |

---

### 9A.5. Key Design Notes

| Note | Detail |
|---|---|
| Working files are session-scoped by member name | The CLP creates ONE member (MBRGET) added to WRKTML (+ WRKTMLL1) and WRKREG (+ WRKREGL1, WRKREGL5), overrides all five, and removes them at program return. |
| Working registers are rebuilt on every acceptance | LDSFLE deletes existing WRKREGL1 rows before rebuilding; CRTTML deletes WRKTML rows before rebuilding the calendar. |
| Read-mostly with three write points | Acceptance writes STCAPL (1 row), STCREL (n rows), and updates STCETL (1 row). All other file opens are read. |
| Application status written as 'A' | There is no approval queue in this module; SAPSTS='A' at write with approval stamps set to the creation stamp and approver/cancel fields zero-filled. |
| Next-number allocation with retry | SETGT *HIVAL + READP finds the highest number; CHAIN verifies; WRITER error 86 loops back to RETRY. |
| Holiday scan reads from the highest key down | Each affected date does a full backward READP over SGMCLDL1 until the date range matches (08120 amendment) -- O(holidays) per day. |
| STCMSX is the older teacher file | Not used by this module (STCMST is used; the program header records the 09 Oct 2013 rename in the family). |

---


---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN0 | Leave Type | Not blank | ERR,16 (*IN20) |
| V-002 | SCRN0 | Leave Type | Exists in STCLVT | ERR,17 (*IN20) |
| V-003 | SCRN0 | Leave Type | Status 'A' | ERR,17 (*IN20) |
| V-004 | SCRN0 | Leave Type | Unit 'D' | ERR,18 (*IN20) |
| V-005 | SCRN0 | Teacher # | Not zero | ERR,03 (*IN21) |
| V-006 | SCRN0 | Teacher # | Exists in STCMST | ERR,01 (*IN21) |
| V-007 | SCRN0 | Teacher # | Quit date not on/before today | ERR,02 (*IN21) |
| V-008 | SCRN0 | Start Date | Not blank; SGM525 + DAT506 valid | ERR,05 / ERR,06 / utility msg (*IN22) |
| V-009 | SCRN0 | End Date | Not blank; SGM525 + DAT506 valid | ERR,07 / ERR,06 / utility msg (*IN23) |
| V-010 | SCRN0 | Start vs End | Start <= End | ERR,15 |
| V-011 | SCRN0 | End Date | <= today + DayForward | ERR,14 text + computed date |
| V-012 | SCRN0 | Teacher + Type | STCMLH record exists | ERR,12 |
| V-013 | SCRN0 | Teacher + Type + dates | Active 'A' STCMLH period covers the leave | ERR,09 |
| V-014 | SCRN0 | Teacher + Type + dates | STCETL period covers; balance + adj - pending > 0 | ERR,09 / ERR,11 |
| V-015 | SCRN0 | Teacher + dates | No overlapping non-void application | ERR,10 |
| V-016 | SCRN0 | Days vs balance | WDAY <= BALLVL | ERR,13 |

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Teacher | Staff member on leave | Number, name parts, quit date | STCMST | Existence/active check; name |
| Leave Type | Day-based leave classification | Type, description, status, unit | STCLVT | Type validation; description |
| Monthly Leave Approval | HR-approved monthly periods | Teacher, type, period, status | STCMLH | Coverage gate |
| Leave Date Pay Override | Per-day pay flags | Teacher, type, year-month, deduct, relief-pay | STCMLD | Per-day flag resolution |
| Leave Entitlement | Entitlement amounts per period | Periods, balance, adjustment, pending, used-up, unit | STCETL | Coverage + balance gate; acceptance update |
| Leave Application | One application header | Number, teacher, type, unit, dates, status, days, stamps | STCAPL | Next number; overlap scan; write |
| Leave Application Detail | Affected class day rows | App + seq, class, course, branch, date, times, hours, students, flags, status | STCREL | Write per class day |
| Class / Schedule | Teaching commitments | Class dates, teacher, weekday, times, student counts | SGMCLS, SGMCLJ | Impact calculation |
| Course Unit / Attribute | Course data | Name, branch, lesson count | SGMCCU, SGMCCA | Detail enrichment |
| Class Holiday | Holiday calendar | Range, type 'P'/'C' | SGMCLD | Day exclusion |
| Student Enrolment | Enrolment windows | Class, start/end | SSTMTML2 | Day exclusion (zero students) |
| School Calendar | Weekday source | Date, weekday | INVCAL | Calendar build |
| System Option / Preference / Control | Config + stamps | DayForward; user number; header | OPTIONS, MENUPRF, MENUCTL | Limits; audit; header |
| Session Calendar / Register | Per-session working data | Dates, class rows | WRKTML, WRKREG | Calendar + class-day staging |

---

## 12. Database Analysis

Files 12.1-12.9: see `STC772-ERD.md` Section 3 for the full field tables
(layouts for STCMLH/STCMLD/STCETL/STCAPL/STCREL/WRKTML/WRKREG are inferred
from program usage because their definitions are not staged).

### 12.1 STCMST -- Teacher Master
Chained by teacher number; existence, quit date (STQDAT), name parts. (A
definition is staged under the SST930 folder.)

### 12.2 STCLVT -- Leave Type
Chained by type; SLVDSC (description), SLVSTS (status), SLVUOM (unit, must be
'D'). Staged DDS: `_SUBPROGRAMS\STCLVT.pf`.

### 12.3 STCMLH -- Monthly Leave Approval
CHAIN + SETLL/READE on teacher + type; SMLSDT/SMLEDT/SMLSTS.

### 12.4 STCMLD -- Leave Date Pay Override
CHAIN on teacher + type + year-month; SMDDPY/SMDPAY.

### 12.5 STCETL -- Leave Entitlement
SETLL/READE on teacher + type; coverage STESYM/STEEYM; amounts STEBAL/STEADD/
STEPST/STEUTL; unit STEUOM; audit STELUD/STELUT/STELUB. UPDATE at acceptance.

### 12.6 STCAPL -- Leave Application Header
STCAPLL1 read (overlap scan by teacher); SETGT *HIVAL/READP (next number);
CHAIN (verify); WRITER (write). UPDATE-open file.

### 12.7 STCREL -- Leave Application Detail
Output-open; WRITER per affected class day (CRTREL).

### 12.8 SGMCLS / SGMCLJ / SGMCCU / SGMCCA / SGMCLD / SSTMTML2 / INVCAL
Schedule and reference reads (see ERD doc 3.8-3.13). Staged DDS available for
SGMCLS, SGMCLJ (+L1/L2), SGMCCU (+L1/L2), SGMCCA, SGMCLD, SSTMTML2, INVCAL,
OPTIONS, MENUPRF, MENUCTL.

### 12.9 WRKTML / WRKREG (+ logicals)
Session working files; one member per session; layout: Unable to determine
from source code. (A WRKREG.pf exists in the staged SST930 folder but in a
different business context.)

### 12.10 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER ||--o{ MONTHLY_LEAVE_APPROVAL : "has HR approved periods"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    LEAVE_ENTITLEMENT ||--o| LEAVE_APPLICATION : "balance updated at accept"
    CLASS ||--o{ CLASS_SCHEDULE : "scheduled by"
    TEACHER ||--o{ CLASS_SCHEDULE : "teaches"
    CLASS_SCHEDULE ||--o{ SESSION_CLASS_DAY : "generates"
    SESSION_CLASS_DAY ||--o| LEAVE_APPLICATION_DETAIL : "written as"
```

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup (CLP) | IBM i user profile | SGM580 auth | &INNBR (school user number; unused by STC772 parameters) |
| Startup (RPG) | USERID | MENUPRF chain | INUSR# (acting user for stamps) |
| Limit computation | OPTIONS 8306 | GETDAT/DATCHG/DATE02/DAT512/DAT507 | WLSTDT / LSTDT8 (latest allowed end date) |
| Teacher search | -- | STC501 | WAPTC# |
| Leave type search | -- | STC841 '88' | WAPLVT (+ description from STCLVT) |
| Entitlement search | WAPTC#/WAPLVT | STC770 | QAPTC# -> WAPTC#, QAPLVT -> WAPLVT |
| Validation | WAPTC#, WAPLVT, VAPSDT, VAPEDT | STCLVT/STCMST/STCMLH/STCETL/STCAPLL1 reads | BALLVL, WTEUOM, WDAY; errors |
| Calendar build | WAPSDT..WAPEDT | CRTTML + INVCAL | WRKTML rows (date + weekday) |
| Class-day build | WRKTML + SGMCLJ + SGMCLS + SGMCCU + STCMLD + SGMCLD + SSTMTML2 | LDSFLE + RTRSTD | WRKREG rows (class day + flags) |
| Subfile display | WRKREG | LDSFLE load + RTRSTD | SCRN2 rows |
| Acceptance | WAPTC#, WAPLVT, WAPSDT, WAPEDT, WDAY, WTEUOM | Number allocation; STCAPL write; CRTREL; STCETL update | STCAPL + STCREL rows + STCETL update |

---

## 14. User Interface Analysis

### 14.1 SCRN0 -- Entry (STC772FM, record format: SCRN0)

**Screen identifier:** `STC772` (row 1, column 3, WHITE)
**Title:** `Teacher Leave Application By Day` (row 2, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3; CHGINPDFT, KEEP

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 18 | CTLCTR (40A) | Output | System name centred |
| 1 | 71 | SCDATE (8Y,0) | Output | Century-inclusive date, YELLOW |
| 2 | 71 | TIME | Output | Current time |
| 6 | 6 | 'Leave Type......:' | Literal | WHITE |
| 6 | 24 | WAPLVT (2A) | Input/Output | *IN20: Reverse Image + Position Cursor; underline |
| 6 | 30 | WAPLVD (35A) | Output | Leave description, BLUE |
| 8 | 6 | 'Teacher#........:' | Literal | WHITE |
| 8 | 24 | WAPTC# (5Y,0) | Input | *IN21: Reverse Image + Position Cursor; YELLOW |
| 8 | 30 | WAPTCM (40A) | Output | Teacher name |
| 10 | 6 | 'Leave Start From:' | Literal | WHITE |
| 10 | 24 | VAPSDT (8Y,0) | Input | *IN22 highlight; date edit word |
| 10 | 37 | 'Until..:' | Literal | WHITE |
| 10 | 46 | VAPEDT (8Y,0) | Input | *IN23 highlight; date edit word |
| 12 | 6 | 'No. Days Applied:' | Literal | WHITE |
| 12 | 24 | WDAY (3Y,0) | Output | Calculated days, EDTCDE(3) |
| 20 | 12 | ERROR (60A) | Output | Error message, RED |
| 21 | 2 | CTLSCR (78A) | Output | Screen footer |

#### SCRN0 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | End module |
| CF02 | KB | Search leave type (STC841 '88') |
| CF03 | KC | Search teacher (STC501) |
| CF04 | KD | Search teacher entitlement (STC770) |
| CF05 | KE | Search teacher leave enquiry (STC730) |
| CF07 | KG | Accept -> validation -> impact listing |
| CF09 | KI | Declared in DDS; no handler -- falls through to validation |

### 14.2 SCRN1 -- Subfile Control (record format: SCRN1, SFLCTL(SCRN2))

SFLSIZ 13, SFLPAG 12, CHANGE 02, OVERLAY, KEEP, BLINK; N50 controls display.
Header repeats teacher (WAPTC#/WAPTCM), leave type (WAPLVT/WAPLVD), period
(VAPSDT/VAPEDT) and days applied (WDAY). Subfile column headers (rows 7-8):
Sel / Sch / Number / Unit / Day / Time Start / Time End / No Of Students /
EndDate / AffectDate / Tchr Pay Relief.

### 14.3 SCRN2 -- Subfile Detail (record format: SCRN2, SFL)

| Field | Position | Type | Notes |
|---|---|---|---|
| SEL | 9,3 | Input 1A | Check(ER); 'L'/'S' marks |
| YTRNUM | 9,5 | Output 3Y0 | School/branch number |
| YCLNUM | 9,9 | Output 8Y0 | Class number, BLUE |
| YGUSNM | 9,18 | Output 8A | Course name |
| YCJDAY | 9,27 | Output 1A | Weekday, YELLOW |
| YCJSTI / YCJETI | 9,29 / 9,35 | Output 4Y0 | Class times, PINK |
| YNOSTD | 9,41 | Output 3Y0 | Student count |
| YCLAED | 9,45 | Output 8Y0 | Class end date |
| VPRDTE | 9,56 | Output 8Y0 | Affected (lesson) date, PINK, HI |
| YCDEPY / YCRPAY | 9,72 / 9,76 | Output 1A | Teacher-deduct / relief-pay flags |

### 14.4 SCRN3 -- Footer (record format: SCRN3)

ERROR line (row 21, red); footer: "Cmd 01 = Return", "'L' - Class Detail",
"'S' - Class Students", "Cmd 07 = Accept All Records" (green, highlighted).

---

## 15. Reports

No report is produced by the staged members. Downstream print modules (batch
CLPs in the leave family) are out of scope for this program.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC772CL | School User authentication (MINLVL=1, PRGNM='STC772') | Available |
| STC772 | STC772CL | Main program (this module) | Available |
| MBRGET | STC772CL | Next working-file member name | Available (CTLSRC) |
| ADDMBR | STC772CL | Add working-file member | Available (CTLSRC) |
| ADDLFMBR | STC772CL | Add logical working-file member | Available (CTLSRC) |
| ZAPMBR | STC772CL | Remove working-file members | Available (CTLSRC) |
| DAT508 | STC772 | Century-inclusive system date | Available |
| DAT507 | STC772 | Date format conversion | Available (CTLSRC) |
| DAT506 | STC772 | Calendar-date validity check | Available |
| DAT505 | STC772 | Date conversion with century | Available |
| DAT512 | STC772 | Century-inclusive date build | Available |
| DATCHG | STC772 | Date format change | Available |
| DATE02 | STC772 | Day-difference computation | Available |
| GETDAT | STC772 | Current date without century | Available |
| SGM525 | STC772 | Date format check (DDMMYYYY) | Available |
| STC841 | STC772 (Cmd02) | Common leave type search, option '88' | Not found |
| STC501 | STC772 (Cmd03) | Common teacher search | Available |
| STC770 | STC772 (Cmd04) | Teacher entitlement search | Available (sibling folder staging) |
| STC730 | STC772 (Cmd05) | Teacher leave enquiry | Available (sibling folder staging) |
| SST508 | STC772 (RTRNAM) | Name assembly | Available (staged copy is a placeholder stub) |
| SGM601 | STC772 (subfile 'L') | Class detail | Available |
| SST605 | STC772 (subfile 'S') | Class student listing | Not found |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC772FM | STC772 | All screens (SCRN0/1/2/3) |
| STC841FM, SST605FM | externals | Not staged |

---

## 17. Error Handling

ERR array: 15 elements x 60 characters (declared `E ERR 1 15 60`); 18 message
slots are populated in the O-spec table (the array name covers positions 1-15;
messages 16-18 continue in the same table area). *IN20 highlights the leave
type, *IN21 the teacher number, *IN22 the start date, *IN23 the end date.

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| 01 | "Teacher Record not exist, please check." | CHAIN STCMST not found | Row 20, *IN21 |
| 02 | "Teacher is no longer ACTIVE." | STQDAT <= today and not 0 | Row 20, *IN21 |
| 03 | "Teacher# cannot be BLANK." | Teacher number zero | Row 20, *IN21 |
| 04 | "Teacher Leave Entitlement Record not exist, please check." | Defined; not used by active code | -- |
| 05 | "Start date must not be BLANK." | Start date blank | Row 20, *IN22 |
| 06 | "Date format is INVALD, please check." | SGM525 format failure | Row 20, *IN22/*IN23 |
| 07 | "End date must not be BLANK." | End date blank | Row 20, *IN23 |
| 08 | "Leave entitlement set up file not found/not in valid period." | Defined; not used by active code | -- |
| 09 | "Start/End Date not in leave Entitlement valid period." | No covering STCMLH 'A' period, or no covering STCETL period | Row 20, *IN21/22/23 |
| 10 | "Leave Application record EXISTS, please check." | Overlapping non-void application | Row 20, *IN21/22 |
| 11 | "Teacher has no more BALANCE leave to apply." | Available balance <= 0 | Row 20, *IN21 |
| 12 | "Leave type for this teacher does not exist." | No STCMLH record for teacher+type | Row 20, *IN20/21 |
| 13 | "Total no. of days apply > leave balance." | WDAY > BALLVL | Row 20, *IN22/23 |
| 14 | "Latest until date must be <= dd/mm/yy." | End date beyond latest allowed (date slots filled with the computed date; see 23.4) | Row 20, *IN23 |
| 15 | "Leave Start Date must be <= End Date." | Start > End | Row 20, *IN22/23 |
| 16 | "Leave type must be entered." | Leave type blank | Row 20, *IN20 |
| 17 | "Leave type is not valid." | Type missing or not active | Row 20, *IN20 |
| 18 | "Leave type must be by DAY." | Unit not 'D' | Row 20, *IN20 |

DAT506 writes its own explanation into the ERROR field for calendar-invalid
dates. File I/O errors use indicators 86/95/96/97/98 (retry or fall-through
patterns as described in 3.5/3.7/3.8).

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 in STC772CL, MINLVL=1, PRGNM='STC772' | Silent failure |
| Access level | Hardcoded 1 | Source change required to alter |
| Acting user | MENUPRF user number (INUSR#), 0 when no preference record | Stamped on application and entitlement updates |
| Record locking | No explicit locks in the staged code; WRITER conflict on STCAPL triggers the RETRY loop | Concurrency handled by number-retry pattern |
| Duplicate application control | Overlap scan against non-void applications (BR-009) | Scoped to the teacher (all types since 080920) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    A[STC772CL] --> B[SGM580 auth]
    A --> C[MBRGET / ADDMBR / ADDLFMBR]
    A --> D[STC772]
    A --> E[ZAPMBR]
    D --> F[DAT508 DAT507 DAT506 DAT505 DAT512]
    D --> G[DATCHG DATE02 GETDAT SGM525]
    D --> H[STC841 leave type search]
    D --> I[STC501 teacher search]
    D --> J[STC770 entitlement search]
    D --> K[STC730 leave enquiry]
    D --> L[SST508 name assembly]
    D --> M[SGM601 class detail]
    D --> N[SST605 class students]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC772CL | SGM580 | Authentication | Program entry |
| STC772CL | MBRGET / ADDMBR / ADDLFMBR | Session member creation | After auth |
| STC772CL | STC772 | Main program (no parameters) | After member creation |
| STC772CL | ZAPMBR | Member removal | After STC772 returns |
| STC772 | DAT508 / DAT507 / DAT506 / DAT505 / DAT512 / DATCHG / DATE02 / GETDAT / SGM525 | Date utilities | Startup, validation, day-count, listing |
| STC772 | STC841 | Leave type search | CF02 |
| STC772 | STC501 | Teacher search | CF03 |
| STC772 | STC770 | Entitlement search | CF04 |
| STC772 | STC730 | Leave enquiry | CF05 |
| STC772 | SST508 | Name assembly | RTRNAM (teacher resolved) |
| STC772 | SGM601 | Class detail | Subfile mark 'L' |
| STC772 | SST605 | Class student listing | Subfile mark 'S' |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Controller
    CLP[STC772CL]
    end
    subgraph Program
    RPG[STC772]
    DSPF[STC772FM SCRN0-3]
    end
    subgraph Search
    S841[STC841 not staged]
    S501[STC501]
    S770[STC770]
    S730[STC730]
    S601[SGM601]
    T605[SST605 not staged]
    end
    subgraph Utilities
    AUTH[SGM580]
    DATEU[DAT505-508-512 DATCHG DATE02 GETDAT SGM525]
    N508[SST508]
    WF[MBRGET / ADDMBR / ADDLFMBR / ZAPMBR]
    end
    subgraph Data
    MASTERS[STCMST STCLVT STCMLH STCMLD]
    ENT[STCETL]
    TRANS[STCAPL STCREL]
    SCHED[SGMCLS SGMCLJ SGMCCU SGMCCA SGMCLD SSTMTML2 INVCAL]
    CONF[OPTIONS MENUPRF MENUCTL]
    WORK[WRKTML WRKREG + logicals]
    end
    CLP --> AUTH
    CLP --> WF
    CLP --> RPG
    RPG --> DSPF
    RPG --> S841
    RPG --> S501
    RPG --> S770
    RPG --> S730
    RPG --> S601
    RPG --> T605
    RPG --> DATEU
    RPG --> N508
    RPG --> MASTERS
    RPG --> ENT
    RPG --> TRANS
    RPG --> SCHED
    RPG --> CONF
    CLP --> WORK
    RPG --> WORK
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC772CL | CLP | Controller | Available |
| STC772 | RPG OPM | Main program | Available |
| STC772FM | DSPF | Screens | Available |
| STC841 | RPG OPM | Leave type search | Not found |
| SST605 | RPG OPM | Class student listing | Not found |
| STC501 / STC770 / STC730 / SGM601 / SST508 | RPG OPM | Search / inspection / naming | Available |
| Date utilities (11 programs) | RPG OPM | Date handling | Available |
| SGM580 | RPG OPM | Auth gate | Available |
| MBRGET/ADDMBR/ADDLFMBR/ZAPMBR | CL/RPG | Working-file session management | Available (CTLSRC) |
| STCMST, STCLVT, OPTIONS, MENUPRF, MENUCTL, INVCAL, SGMCLS, SGMCLJ, SGMCCU, SGMCCA, SGMCLD, SSTMTML2 | PF/LF | Masters, config, schedule | Available (definitions staged) |
| STCMLH, STCMLD, STCETL, STCAPL, STCREL | PF | Leave masters + transactional | Available (definitions not staged; usage confirmed) |
| WRKTML, WRKREG (+ L1/L5) | PF/LF | Session working files | Not found (definitions) |

---

## 21. Logical Architecture

Standard JDA two-tier architecture:

**Tier 1 -- Controller (CLP):** STC772CL owns authentication and the session
working-file lifecycle only. No business logic in the CLP.

**Tier 2 -- Program (OPM RPG):** STC772 is a monolithic OPM RPG program
(1,487 lines) containing entry, validation, impact calculation, and persistence
logic, dispatched by GOTO/TAG labels. Subroutines implement reusable steps
(RTRNAM, INTDAT, NEWOPT, LDSFLE, INTSF2, CRTREL, RTRSTD, CRTTML, CMPHR).

**Shared services:** SGM580 (auth), the DAT/date utilities, STC501/STC841/
STC770/STC730 (searches), SGM601/SST605 (inspection), SST508 (naming),
MBRGET/ADDMBR/ADDLFMBR/ZAPMBR (working files).

**Data tier:** Reference masters (STCMST, STCLVT, STCMLH, STCMLD, schedule
family), transactional files (STCAPL, STCREL, STCETL update), and CLP-managed
session working files.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | End-to-end workflow |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.10 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| STC772CL lines | 51 |
| STC772 lines | 1487 |
| STC772 subroutines | 9 active + 2 dead (CRTREX, GETFEE) |
| STC772 external calls | 17 distinct programs |
| STC772 files | 26 F-specs (5 update opens; 3 commented-out) |
| Error messages | 18 defined (04 and 08 unused) |
| Screen formats | 4 (SCRN0, SCRN1 SFLCTL, SCRN2 SFL, SCRN3) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| GOTO/TAG dispatch | Control flow via GOTO labels (START, SCR02, RETRY, CHKETL, FNDETL, NXTTER, NCLOSE, NXTREC, NXTSUB, END). |
| Next-number allocation | SETGT *HIVAL + READP + CHAIN verify + WRITER-error RETRY loop. |
| Working files as scratch | LDSFLE deletes WRKREGL1 before rebuild; CRTTML deletes WRKTML before rebuild -- the registers are per-session scratch space. |
| Backward holiday scan | Per affected date: SETGT *HIVAL + READP over SGMCLDL1 (08120) -- O(holidays) per day. |
| Search-then-validate | Popups fill fields but the full validation always re-runs on refresh. |
| Enter re-displays | Passing validation without Cmd07 returns to SCRN0; only Cmd07 advances to the listing. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC841, SST605 | Not found in staged source |
| STCMLH, STCMLD, STCETL, STCAPL, STCREL, WRKTML, WRKREG definitions | Not found in staged source (program usage only) |
| Approval/cancellation workflow modules | Not staged (SAPASM/SAPCCM stamps left zero) |
| Deduction transaction flow | CRTREX/GETFEE commented out (04107 / 23104); current owner of deductions Unable to determine from source code |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| Lines 52-54, 64-67 | Commented file specs: *GMCUF, *TCTFE, *TCCOM, *TCREL (output), *TCREX -- deduction transaction family. |
| Lines 313-323 | Legacy TBLF03/TBLF04 'TCLEVE' description lookup, replaced by STCLVT chain (31088 / 110918-family pattern). |
| Lines 405-408 | ERR,14 base text no longer copied into ERRMSD; only date slots moved (04086). The displayed "Latest until date" message may lack its fixed prefix -- latent display bug. |
| Lines 433-444 | Old STCMLH partial-overlap ERR,9 checks commented out (29057); replaced by the full-loop ERR,9 at 448-451. |
| Lines 596-620 (subfile marks) | Old rejection of invalid SEL characters commented out (07098); marks are now silently cleared. |
| Lines 640, 647 | SAPLDH from WTETYP and SAPRMK=' ' replaced (31088 / 02120): unit now from WTEUOM; remarks blank. |
| Lines 922-931 | 'ML'-maternity-only holiday rule and relief-pay-'N' forcing commented out (161117 / 08120); replaced by flags-both-'Y' OR 'LA'. |
| Lines 1196-1405 | Subroutines CRTREX and GETFEE fully commented out (04107 / 23104). |
| STC772CL | Declared variables &FLAG, &CMDKEY, &INCNTR, &NAME, &CMD, &STRNUM/&SPELVL partially unused (family template). |

### 23.5 Indicator Map (CHGINPDFT screens)

CF01=KA (return), CF02=KB (type search), CF03=KC (teacher search), CF04=KD
(entitlement search), CF05=KE (leave enquiry), CF07=KG (accept), CF09=KI
(declared, no handler). Field highlight: *IN20 leave type, *IN21 teacher,
*IN22 start date, *IN23 end date. Subfile: 50 (clear), 51 (page has detail),
62 (schedule row found), 65 (teacher schedule loop), 86-98 I/O indicators.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| STCMST | BIBASSRC/SCSRC | PF | Teacher master | Available (definition staged, SST930 folder) |
| STCLVT | BIBASSRC/SCSRC | PF | Leave type | Available (definition staged) |
| STCMLH | BIBASSRC/SCSRC | PF | Monthly leave approval | Available (definition not staged) |
| STCMLD | BIBASSRC/SCSRC | PF | Leave date pay override | Available (definition not staged) |
| STCETL | BIBASSRC/SCSRC | PF | Leave entitlement | Available (definition not staged) |
| STCAPL | BIBASSRC/SCSRC | PF | Leave application header | Available (definition not staged) |
| STCAPLL1 | BIBASSRC/SCSRC | LF | Application by teacher | Available (definition not staged) |
| STCREL | BIBASSRC/SCSRC | PF | Leave application detail | Available (definition not staged) |
| SGMCLS | BIBASSRC/SCSRC | PF | Class master | Available (definition staged) |
| SGMCLJ / L1 / L2 | BIBASSRC/SCSRC | PF/LF | Class schedule | Available (definitions staged) |
| SGMCCU / L1 / L2 | BIBASSRC/SCSRC | PF/LF | Course unit | Available (definitions staged) |
| SGMCCA | BIBASSRC/SCSRC | PF | Course attribute | Available (definition staged) |
| SGMCLD / SGMCLDL1 | BIBASSRC/SCSRC | PF/LF | Class holiday | Available (definition staged) |
| SSTMTML2 | BIBASSRC/SCSRC | LF | Student enrolment | Available (definition staged) |
| INVCAL | BIBASSRC/SCSRC | PF | School calendar | Available (definition staged) |
| OPTIONS | BIBASSRC/SCSRC | PF | System options | Available (definition staged) |
| MENUPRF | BIBASSRC/CTLSRC | PF | User preference | Available (CTLSRC; definition staged) |
| MENUCTL | BIBASSRC/CTLSRC | PF | Screen header | Available (CTLSRC; definition staged) |
| WRKTML / WRKTMLL1 | Unknown | PF/LF | Session calendar | Not found |
| WRKREG / WRKREGL1 / WRKREGL5 | Unknown | PF/LF | Session class-day register | Not found |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| STC772CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| STC772 | BIBASSRC/SCSRC | RPG OPM | Main program | Available |
| STC841 | Unknown | RPG OPM | Leave type search | Not found |
| SST605 | Unknown | RPG OPM | Class student listing | Not found |
| STC501 | BIBASSRC/SCSRC | RPG OPM | Teacher search | Available |
| STC770 | BIBASSRC/SCSRC | RPG OPM | Entitlement search | Available (sibling folder) |
| STC730 | BIBASSRC/SCSRC | RPG OPM | Leave enquiry | Available (sibling folder) |
| SGM601 | BIBASSRC/SCSRC | RPG OPM | Class detail | Available |
| SST508 | CTLSRC | RPG OPM | Name assembly | Available (placeholder stub staged) |
| SGM580 | BIBASSRC/SCSRC | RPG OPM | Auth gate | Available |
| DAT505/506/507/508/512 | CTLSRC | RPG OPM | Date utilities | Available |
| DATCHG / DATE02 / GETDAT / SGM525 | CTLSRC | RPG OPM | Date utilities | Available |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | CTLSRC | CL/RPG | Working-file management | Available (CTLSRC) |

> Availability note: batch instruction section 6 lists MBRGET/ADDMBR/ZAPMBR as
> "Not found"; their sources are staged under `01_SOURCE_FILE\_SUBPROGRAMS\`
> (marked CTLSRC in the inventory README). The staged evidence is used here;
> the discrepancy is flagged for review.

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| STC772FM | BIBASSRC/SCSRC | STC772 | Available |
| STC841FM / SST605FM | Unknown | externals | Not found |

### A.4 Printer Files

None referenced by the staged members.

### A.5 Summary

| Category | Available | Not found | Total |
|---|---|---|---|
| Database Files | 17 | 5 (WRKTML, WRKTMLL1, WRKREG, WRKREGL1, WRKREGL5) | 22 |
| Programs | 20 | 2 (STC841, SST605) | 22 |
| Display Files | 1 | 2+ (externals) | 3 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC772CL.CLP | 51 | `01_SOURCE_FILE\STC772_Teacher_Leave_Application_Day\STC772CL.CLP` |
| STC772.RPG | 1487 | `01_SOURCE_FILE\STC772_Teacher_Leave_Application_Day\STC772.RPG` |
| STC772FM.DSPF | 196 | `01_SOURCE_FILE\STC772_Teacher_Leave_Application_Day\STC772FM.DSPF` |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 generation from local staged source (S401-S450 batch instructions; copy+adapt from S317 original -- S No 426) |

---

## Appendix D: Program Call Matrix

### D.1 STC772CL (6 called programs)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| 18 | SGM580 | 'SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'STC772', &CANCOD, &STRNUM, &SPELVL | Authentication |
| 26 | MBRGET | &MBR | Member name |
| 28/33 | ADDMBR | 'WRKTML' &MBR / 'WRKREG' &MBR | Create members |
| 30/35/37 | ADDLFMBR | 'WRKTMLL1' 'WRKTML' &MBR / 'WRKREGL1' 'WRKREG' &MBR / 'WRKREGL5' 'WRKREG' &MBR | Logical members |
| 40 | STC772 | (none) | Main program |
| 42-46 | ZAPMBR | 5 members | Cleanup |

### D.2 STC772 (17 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| 101 | DAT508 | SCDATE | System date with century |
| 114/178/354/389/509/530/979 | DAT507 | date conversions | Format conversions |
| 135 | GETDAT | 0, SYSDT6 | Current date |
| 139/523/544 | DATCHG | dates + formats | Format change |
| 150/554 | DATE02 | dates + WDAY/DIFDAY | Day difference |
| 170 | DAT512 | 1, LSTYM6, WLSTDT | Century build |
| 333/368 | SGM525 | date, flag | Format check |
| 342/377 | DAT506 | date, ERRFDT, ERROR | Calendar validity |
| 212 | STC841 | '88', XAPLVT | Leave type search |
| 223 | STC501 | WAPTC# | Teacher search |
| 239 | STC770 | WAPTC#, QAPTC#, QTESYM, WAPLVT, QAPLVT | Entitlement search |
| 307 | STC730 | INUSR#, QNUSR#, WAPTC#, QAPTC# | Leave enquiry |
| 600 | SGM601 | YCLNUM, OUTNMB | Class detail |
| 607 | SST605 | YCLNUM, OUTNMB | Class students |
| 686 | SST508 | STFNAM, STLNAM, STONAM, TCHNAX | Name assembly |

---

*End of STC772 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC772_Teacher_Leave_Application_Day\*
*Document standard: Business View v2 | December 2026*
