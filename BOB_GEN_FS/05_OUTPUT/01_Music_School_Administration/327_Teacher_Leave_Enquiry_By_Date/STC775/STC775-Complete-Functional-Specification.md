# STC775 -- Teacher Leave Enquiry By Date
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** Teacher Leave Enquiry By Date
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400 (JDA)
> **Generated:** December 2026

---

## Diagram Files

All figures are embedded as inline Mermaid blocks in the sections noted below. Each
block is "Embedded Mermaid block below -- renderable separately". No image files are
referenced.

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Process flow | 5.2 | STC775 main process flow |
| Figure 2 | Component dependency graph | 19 | Component dependency graph |
| Figure 3 | Program call hierarchy | 18 | Program call hierarchy |
| Figure 4 | ERD | 11.4 | Entity relationship diagram |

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
9. [Validation Rules](#9-validation-rules)
10. [Business Objects](#10-business-objects)
11. [Database Analysis](#11-database-analysis)
12. [Data Flow](#12-data-flow)
13. [User Interface Analysis](#13-user-interface-analysis)
14. [Reports](#14-reports)
15. [External Interfaces](#15-external-interfaces)
16. [Error Handling](#16-error-handling)
17. [Security](#17-security)
18. [Program Call Hierarchy](#18-program-call-hierarchy)
19. [Component Dependency Diagram](#19-component-dependency-diagram)
20. [Logical Architecture](#20-logical-architecture)
21. [Diagram Index](#21-diagram-index)
22. [Technical Observations](#22-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Index](#appendix-b-source-code-index)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)
- [Appendix E: User Stories and Business Rules](#appendix-e-user-stories-and-business-rules-business-view)

---

## 1. Executive Summary

STC775 is the Teacher Leave Enquiry By Date module for the Yamaha Music (Asia) AS/400
(JDA) School Administration System. It provides read-only enquiry of the relieved class
file (STCRELLA): a subfile list of class-relief records for one mandatory teacher,
optionally filtered by class number, applied day code (validated against the 'SZDAYC'
table), applied date range (From/To, both mandatory and SGM525-validated), and leave
type (joined per row from the related leave application STCAPL). Each row is subjected
to a per-row school access check (SGM527); unauthorised rows are displayed locked with
a protected selection column. Marking a row with I (both entry modes) delegates to the
relieved class detail program STC732, passing the school user number, the leave
application number, and the class sequence number.

The CL controller STC775CL performs the standard SGM580 authentication (area 'SCH',
minimum level 1) and calls the RPG with a zero teacher number and a blank flag. The
RPG accepts a (teacher number, flag) parameter list: flag 'I' indicates a call by
another program (pre-scoped teacher, Cmd 02 hidden); blank indicates a call by the CLP.
The default applied-date window is the current month: From = first day of the current
month (set directly), To = last day of the current month (derived through
DATE10/DAT507/DAT512/DATE06; DAT512 staged source is a placeholder).

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC775CL | CLP | 28 | BIBASSRC/SCSRC | Controller: SGM580 auth + call |
| STC775 | RPG OPM | 482 | BIBASSRC/SCSRC | Main enquiry program (list subfile + delegated detail) |
| STC775FM | DDS DSPF | 147 | BIBASSRC/SCSRC | Display file (SCRN1 subfile control, SCRN2 rows, SCRN3 footer) |

### 1.2 Scope

This document covers the STC775 family (CLP, RPG, display file) and its call tree:
STC501 (shared teacher search), STC732 (relief detail, not staged), SST508 (name
assembly), DATE10/DAT507/DAT512/DATE06 (date utilities), SGM525 (date validation),
SGM527 (row access check), TBLF03/TBLF04 (reference tables), SGM580 (auth). Database
file definitions (STCRELLA, STCMST, STCAPL; MENUPRF staged in _SUBPROGRAMS) are derived
from RPG/DSPF usage and marked accordingly.

---

## 2. Program Overview

### 2.1 STC775CL -- Controller

| Attribute | Value |
|---|---|
| Program Name | STC775CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 28 |
| Purpose | Authenticate the user and call the RPG program |
| Authentication | RTVUSRPRF RTNUSRPRF(&ASUSR); CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL=1 &INNBR=0 &USRLVL=0 &PRGNM='STC775' &CANCOD &STRNUM=0 &SPELVL=1); if &CANCOD *NE 'OK' GOTO END |
| Call | CALL PGM(STC775) PARM(&TCHR#=0 &FLAG=' ') |

### 2.2 STC775 -- Teacher Leave Enquiry RPG

| Attribute | Value |
|---|---|
| Program Name | STC775 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 482 |
| Purpose | Read-only enquiry: subfile list of STCRELLA relieved class records (SCRN1) scoped to a mandatory teacher and optional class/day/leave-type/date-range filters; per-row SGM527 access lock; 'I' selection delegates to STC732 |
| Entry Parameters | XTCNUM (5,0 teacher number; 0 from CLP), XFLG (1A mode flag; 'I' = call by other program, blank = call by CLP) |
| Subroutines | NEWOPT (refresh teacher name + setll + clear subfile), LDSFLE (load one subfile page) |
| Files Accessed | STC775FM (display), MENUCTL (chain), MENUPRF (chain), STCMST (chain), STCRELLA (SETLL/READ), STCAPL (chain) |
| External Calls | DATE10, DAT507, DAT512, DATE06, STC501, SST508, TBLF03, TBLF04, SGM525, SGM527, STC732 |
| Header Comment | "Teacher Leave Enquiry By Date" (31 Oct 2014, Janice Tay); mods 140415 "Amend logic", 130515 "Change date range to 1/1/yyyy" |

### 2.3 STC775FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC775FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 147 |
| Record Formats | SCRN1 (SFLCTL: search + list control, SFLSIZ 11 / SFLPAG 10, OVERLAY, BLINK), SCRN2 (SFL: relieved class rows, KEEP), SCRN3 (footer, KEEP) |
| Screen Title | 'Teacher Leave Enquiry By Date-' (row 2) |
| Screen Options | DSPSIZ 24x80 *DS3, CHGINPDFT(CS), MSGLOC(24), PRINT |
| Last Modified | 2014-10-31 by TAYLH (from TS comment in STC775FM) |

---

## 3. Functional Specification

### 3.1 STC775 -- Initialisation (*ENTRY PLIST + mainline start)

| Field | Description |
|---|---|
| Function Name | Mainline (initialisation) |
| Description | Resolves entry mode, screen control text, school user number, system date, and the current-month From/To defaults; loads the first page |
| Trigger | Program entry |
| Inputs | XTCNUM (5,0), XFLG (1A) |
| Processing | 1. XFLG IFEQ 'I' (call by other program): SETON *IN60; ELSE SETOF *IN60. 2. Z-ADD XTCNUM ZTCNUM; Z-ADD *ZERO XTCNUM (output side). 3. OPEN MENUCTL; CHAIN MENUCTL 1 (99: *IN99); CLOSE. 4. CHAIN MENUPRF on SDS USERID (97): N97 Z-ADD MENUSR INUSR#; 97 Z-ADD 0 INUSR#. 5. CALL DATE10 PARM SCDATE (system date DDMMYYYY with century). 6. Z-ADD 0 SYSDAT; CALL DAT507 PARM(SCDATE, 'DMY', 'YMD', SYSDAT) -> SYSDAT (YYYYMMDD numeric). 7. Z-ADD SYSDAT QYMD8; Z-ADD 1 QDD (day := 01); Z-ADD QYMD8 WFRDTE -> From default = first day of current month. 8. To derivation (3.2 below). 9. EXSR NEWOPT. |
| Files Used | MENUCTL (chain), MENUPRF (chain) |
| Programs Called | DATE10, DAT507, DAT512, DATE06 |
| Error Codes | None |

### 3.2 STC775 -- From/To Default Date Derivation (lines 72-144)

| Field | Description |
|---|---|
| Function Name | Default date block |
| Description | Derives the default From and To search dates (current month window) |
| Processing | 1. From: WFRDTE = YYYYMM01 of the system date (see 3.1 step 7) -- confirmed directly from the date structure; no utility needed for the From value. 2. To: WYM6 = YYYYMM of WFRDTE + 1 (next month); WMM (month overlay of WYM6) IFGE 13 -> ADD 88 WYM6 (normalise YYY13 to (YYY+1)01). 3. CALL DAT512 PARM(0 WCENT, WYMD6, WDATE8=QYMD8) -> WDATE6 (6-digit with century; DAT512 staged source is a placeholder -- exact conversion Unable to determine from source code). 4. CALL DATE06 PARM(OTDAT6 out, WYMD6 in, DIFMM=0, DIFDD=1, 'YMD') -> OTDAT6 = next month minus 1 day (i.e. last day of the current month). 5. CALL DAT512 PARM(1 WCENT, OTDAT6, WTODTE) -> WTODTE (8-digit). 6. CALL DAT507 PARM(WTODTE, 'YMD', 'DMY', ZTODTE) -> ZTODTE display value. 7. (Disabled block, 130515: the earlier 01/01/yyyy range code is commented out -- see 22.2.) |
| Files Used | -- |
| Programs Called | DAT512, DATE06, DAT507 |
| Error Codes | None |

Business reading: From default = first day of the current month (confirmed). To
default = last day of the current month, derived as (next month) minus 1 day through
DAT512/DATE06; the exact To value is Unable to determine from source code because
DAT512 is a staged placeholder.

### 3.3 STC775 -- SCRN1 Main Loop and Key Routing

| Field | Description |
|---|---|
| Function Name | START tag loop |
| Description | Displays SCRN1 (with SCRN3 footer), validates search fields, routes user actions |
| Trigger | Each cycle after tag START |
| Inputs | Indicators: KA=CF01, KB=CF02 (N60 only), *IN02 (CHGON), *IN51 (rows present), *IN55 (EOF), *IN21-26 (error highlights), SEL codes on SCRN2 |
| Processing | 1. WRITE SCRN3; EXFMT SCRN1; MOVEA '000' *IN,21; MOVEA '000' *IN,24; MOVEL *BLANKS ERROR. 2. KA (CF01): GOTO END (exit). 3. KBN60 (CF02, menu mode): CALL STC501 PARM(ZTCNUM, VTCNUM 5,0); Z-ADD VTCNUM ZTCNUM; SETON *IN02 (CHGON) -> list re-queries on next pass. 4. Teacher validation: MOVEL *BLANKS ZTCNAM; CHAIN STCMST ZTCNUM (99): 99 -> MOVEL ERR,1 ERROR; SETON *IN21; GOTO START; N99 -> CALL SST508 PARM(STFNAM 12, STLNAM 16, STONAM 16, TNAME1 40); MOVEL TNAME1 ZTCNAM. 5. Day code: ZDAY IFEQ '?': MOVEL 'SZDAYC' TBLNAM; MOVEL *BLANK TBLVAL; CALL TBLF03 PARM(TBLNAM 6, TBLVAL 6); TBLVAL IFNE *BLANK -> MOVEL TBLVAL ZDAY ELSE MOVEL XDAY ZDAY (keep previous). ZDAY IFNE *BLANK: MOVEL 'SZDAYC' TBLNAM; MOVEL ZDAY TBLVAL; CALL TBLF04 PARM(TBLNAM 6, TBLVAL 6, TBLDSC 35, TBLYN 1); TBLYN IFNE 'Y' -> MOVEL ERR,3 ERROR; SETON *IN23; MOVEL *BLANKS ZDAYD; GOTO START; ELSE MOVEL TBLDSC ZDAYD. MOVEL ZDAY XDAY 1 (store previous). 6. From date: Z-ADD 0 WFRDTE; ZFRDTE IFEQ 0 -> MOVEL ERR,5 ERROR; SETON *IN25; GOTO START; ELSE CALL DAT507 PARM(ZFRDTE,'DMY','YMD',WFRDTE); MOVEL *BLANKS ERRFDT; CALL SGM525 PARM(ZFRDTE 8, ERRFDT 1); ERRFDT IFEQ 'Y' -> MOVEL ERR,6 ERROR; SETON *IN25; GOTO START. 7. To date: Z-ADD 0 WTODTE; ZTODTE IFEQ 0 -> MOVEL ERR,7 ERROR; SETON *IN26; GOTO START; ELSE CALL DAT507 PARM(ZTODTE,'DMY','YMD',WTODTE); SGM525 -> ERRFDT IFEQ 'Y' -> MOVEL ERR,8 ERROR; SETON *IN26; GOTO START; WTODTE IFLT WFRDTE -> MOVEL ERR,9 ERROR; SETON *IN25 *IN26; GOTO START. 8. Leave type: ZAPLVT IFEQ '?': MOVEL 'SAPLVT' TBLNAM; CALL TBLF03; TBLVAL IFNE *BLANK -> MOVEL TBLVAL ZAPLVT ELSE MOVEL XAPLVT ZAPLVT. MOVEL ZAPLVT XAPLVT 2 (store previous). 9. Z-ADD SFLLOC SFSTRT. 10. *IN02 (CHGON): EXSR NEWOPT; GOTO START. 11. N51 (no rows in subfile): GOTO START. 12. Row processing: SETOF *IN91; READC SCRN2 (91); *IN,91 DOWEQ '0': SEL IFEQ 'I' -> MOVE *BLANK SEL; SETOF *IN62; IN62 COMP '1' (62); UPDAT SCRN2; CALL STC732 PARM(INUSR#, YCAPP#, YCASEQ); ENDIF. SEL IFNE *BLANK -> MOVEL *BLANK SEL; UPDAT SCRN2; ENDIF. READC SCRN2 (91); ENDDO. 13. GOTO START. END tag: SETON LR; RETRN. |
| Files Used | STC775FM (SCRN1/SCRN2/SCRN3), STCMST (chain), SCRN2 (READC) |
| Programs Called | STC501, SST508, TBLF03, TBLF04, DAT507, SGM525, STC732 |

### 3.4 STC775 Subroutine: NEWOPT

| Field | Description |
|---|---|
| Function Name | NEWOPT |
| Description | Refreshes the teacher name, repositions the relieved class file, clears the subfile, loads the first page |
| Trigger | Entry, and CHGON (*IN02) after successful validation |
| Processing | 1. KREL1 KLIST = (ZTCNUM, WFRDTE). 2. CHAIN STCMST ZTCNUM (90): MOVEL *BLANKS ZTCNAM; N90 -> CALL SST508 PARM(STFNAM 12, STLNAM 16, STONAM 16, TNAME1 40); MOVEL TNAME1 ZTCNAM (chain miss leaves the name blank). 3. KREL1 SETLL STCRELLA. 4. Z-ADD 0 RRN; Z-ADD 0 SAVRRN; SETON *IN50; WRITE SCRN1 (SFLCLR); SETOF *IN50 *IN51 *IN55. 5. EXSR LDSFLE. |
| Files Used | STCMST (chain), STCRELLA (SETLL) |
| Programs Called | SST508 |

### 3.5 STC775 Subroutine: LDSFLE

| Field | Description |
|---|---|
| Function Name | LDSFLE |
| Description | Loads one page (10 rows) of relieved class records into the SCRN2 subfile |
| Trigger | NEWOPT, and ROLLUP (*IN03, enabled N55) |
| Processing | 1. SETOF *IN55; ZTCNUM READ STCRELLA (55); *IN55 DOWEQ '0' loop. 2. Stop boundary: SCLADT IFGT WTODTE -> LEAVE (stop reading; note 140415 replaced the earlier SCRDTE comparison with SCLADT). 3. SCRSTS IFEQ 'V' -> GOTO NXTREC (skip). 4. ZCCLS# IFNE SCCLS# AND ZCCLS# ANDNE 0 -> GOTO NXTREC (class filter). 5. ZDAY IFNE SCCDAY AND ZDAY ANDNE *BLANK -> GOTO NXTREC (day filter). 6. Per-row application join: MOVEL *BLANKS YAPLVT; Z-ADD 0 YCAPP#; Z-ADD 0 YAPSDT; CHAIN STCAPL SCAPP# (91): N91 -> MOVEL SAPLVT YAPLVT; Z-ADD SCAPP# YCAPP#; Z-ADD SAPSDT YAPSDT (chain miss leaves the fields blank). 7. ZAPLVT IFNE YAPLVT AND ZAPLVT ANDNE *BLANK -> GOTO NXTREC (leave type filter). 8. Row access check: MOVEL *BLANKS OUTCD1; CALL SGM527 PARM(INUSR# 5,0, SCCSTR 3,0, OUTCD1 1); OUTCD1 IFNE 'Y' (not authorised) -> MOVE '1' IN62; SETON *IN62 (row locked); ELSE MOVEL *BLANKS IN62; SETOF *IN62. 9. Row load: Z-ADD 0 VCRDTE/VCLADT/YCASEQ; MOVEL *BLANKS IN62 (re-clear for the row being written -- the locked attribute is re-evaluated from the just-set IN62); Z-ADD SCCSTR YCCSTR; Z-ADD SCCLS# YCCLS#; MOVEL SCRSRC YCCRSC; MOVEL SCCDAY YCCDAY; Z-ADD SCCSTI YCCSTI; Z-ADD SCCETI YCCETI. 10. Dates: Z-ADD 0 VCLADT; CALL DAT507 PARM(SCLADT,'YMD','DMY',OTDATE); Z-ADD OTDATE VCLADT. CALL DAT507 PARM(SCRDTE,'YMD','DMY',OTDATE); Z-ADD OTDATE VCRDTE. 11. Z-ADD SCASEQ YCASEQ. 12. Reliever name: MOVEL *BLANKS YCRTCM; CHAIN STCMST SCRTC# (90): N90 -> CALL SST508 PARM(STFNAM 12, STLNAM 16, STONAM 16, TNAME1 40); MOVEL TNAME1 YCRTCM (truncated to 16A). 13. N51: SETON *IN51 (at least one row). ADD 1 RRN; MOVE *BLANKS SEL; WRITE SCRN2. NXTREC tag: ZTCNUM READ STCRELLA (55); ENDDO. 14. Z-ADD 1 SFSTRT; Z-ADD RRN SAVRRN; ENDSR. |
| Files Used | STCRELLA (relative READ), STCAPL (chain), STCMST (chain) |
| Programs Called | SGM527, DAT507, SST508 |
| Error Codes | None (chain misses leave fields blank) |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (STC775CL) | Authentication + entry | Sign-on user | Auth decision; call to STC775 | SGM580 |
| Initialisation (mainline) | Entry mode, defaults, school user, dates | XTCNUM, XFLG, SDS USERID | Search defaults, first page | MENUPRF, MENUCTL, DATE10, DAT507, DAT512, DATE06 |
| Validation Gate (mainline) | Teacher, day code, From/To date checks | ZTCNUM, ZDAY, ZFRDTE, ZTODTE, ZAPLVT | Errors (row 21) or pass | STCMST, SST508, TBLF03, TBLF04, SGM525 |
| Screen Controller (START loop) | Drive SCRN1/SCRN3 display and key routing | Keystrokes, indicators | Routing to subroutines / STC732 | STC775FM, STC501 |
| Subfile Loader (NEWOPT/LDSFLE) | Position, filter, access-lock and page records | ZTCNUM, ZCCLS#, ZDAY, ZAPLVT, WFRDTE, WTODTE | SCRN2 rows | STCRELLA, STCAPL, STCMST, SGM527, SST508, DAT507 |
| Detail Delegation | Open relief detail for 'I' rows | INUSR#, YCAPP#, YCASEQ | STC732 call | STC732 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **STC775CL:** RTVUSRPRF; CALL SGM580 ('SCH', min level 1); on cancel, END; else
   CALL STC775 (0, ' ').
2. **STC775 initialisation:** entry mode from XFLG (*IN60); ZTCNUM := XTCNUM (0 in
   CLP mode); CHAIN MENUCTL; CHAIN MENUPRF on the system user ID -> INUSR# (or 0);
   CALL DATE10 + DAT507 for the system date; From = first day of current month; To =
   last day of current month via DAT512/DATE06/DAT507; EXSR NEWOPT.
3. **NEWOPT:** KREL1 = (ZTCNUM, WFRDTE); CHAIN STCMST to refresh the teacher name;
   SETLL STCRELLA; clear the subfile (*IN50); EXSR LDSFLE.
4. **LDSFLE:** relative reads of STCRELLA; LEAVE when SCLADT > To; skip rows with
   status 'V', non-matching class, non-matching day; per row chain STCAPL on SCAPP#
   (leave type/application/applied date), skip non-matching leave type; SGM527 access
   check locks the row when not authorised; row shows school, class, course unit,
   leave type, applied start date (DMY), day, start/end times, relieved date (DMY),
   reliever name (STCMST + SST508).
5. **START loop:** WRITE SCRN3; EXFMT SCRN1; clear *IN21+ and ERROR.
   - CF01 (KA): exit (SETON LR, RETRN).
   - CF02 (KBN60, menu mode): CALL STC501, load the chosen teacher, SETON *IN02.
   - Validation: teacher exists (ERR,1); day '?' fill (TBLF03) / day validity
     (TBLF04, ERR,3); From required (ERR,5) and valid (ERR,6); To required (ERR,7),
     valid (ERR,8), To >= From (ERR,9); leave type '?' fill (TBLF03). Any failure
     re-displays the screen with the error on row 21.
   - CHGON (*IN02): EXSR NEWOPT, GOTO START.
   - N51 (empty subfile): GOTO START.
   - Otherwise: READC SCRN2 from the top; SEL='I' -> clear SEL, UPDAT, CALL STC732
     (INUSR#, YCAPP#, YCASEQ); other non-blank SEL -> clear and UPDAT.
6. Repeat until CF01 -> END tag -> SETON LR, RETRN.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[STC775CL: SGM580 auth] --> B[STC775 entry init: mode, user, dates]
    B --> C[NEWOPT: refresh name, SETLL STCRELLA, clear subfile]
    C --> D[EXFMT SCRN1 list]
    D --> E{User action}
    E -->|CF01| F[Exit]
    E -->|CF02 menu mode| G[CALL STC501 teacher search]
    G --> C
    E -->|field change| H{Validation pass}
    H -->|no| I[Show error row 21]
    I --> D
    H -->|yes| C
    E -->|Roll-Up| J[LDSFLE next page]
    J --> D
    E -->|SEL = I| K[CALL STC732 detail]
    K --> D
    E -->|SEL other| L[Clear selection]
    L --> D
```

---

## 6. Decision Logic

### 6.1 Entry Mode

| Condition | Action |
|---|---|
| XFLG = 'I' (call by other program) | SETON *IN60 (Cmd 02 and its prompt hidden; teacher pre-scoped from XTCNUM) |
| XFLG = blank (call by CLP) | SETOF *IN60 (Cmd 02 available; ZTCNUM = 0, user must search/enter) |

### 6.2 School User Resolution

| Condition | Action |
|---|---|
| CHAIN MENUPRF hit | INUSR# = MENUSR (school user number) |
| CHAIN MENUPRF miss (*IN97) | INUSR# = 0 |

### 6.3 Teacher Validation

| Condition | Action |
|---|---|
| CHAIN STCMST ZTCNUM miss (*IN99) | ERR,1 "Please enter valid teacher number."; SETON *IN21; redisplay |
| CHAIN STCMST hit | SST508 assembles ZTCNAM (40A) from STFNAM/STLNAM/STONAM |
| CF02 pressed (menu mode) | CALL STC501 (ZTCNUM in/out); result loaded; SETON *IN02 -> re-query |

### 6.4 Day Code Handling

| Condition | Action |
|---|---|
| ZDAY = '?' | TBLF03 on 'SZDAYC'; fill ZDAY with TBLVAL (or keep XDAY if blank) |
| ZDAY <> *BLANK and TBLYN (TBLF04) <> 'Y' | ERR,3 "Please eneter a valid day code"; SETON *IN23; ZDAYD blank; redisplay |
| ZDAY <> *BLANK and TBLYN = 'Y' | ZDAYD = TBLDSC (description shown); XDAY stores the value |
| ZDAY = *BLANK | No validation; all days shown |

### 6.5 Date Validation

| Condition | Action |
|---|---|
| ZFRDTE = 0 | ERR,5 "Date From must be entered."; SETON *IN25; redisplay |
| SGM525 invalid (ERRFDT='Y') on ZFRDTE | ERR,6 "Date From must be in DDMMYYYY format."; SETON *IN25; redisplay |
| ZTODTE = 0 | ERR,7 "Date To must be entered."; SETON *IN26; redisplay |
| SGM525 invalid (ERRFDT='Y') on ZTODTE | ERR,8 "Date To must be in DDMMYYYY format."; SETON *IN26; redisplay |
| WTODTE < WFRDTE (after DMY->YMD conversion) | ERR,9 "Date To must be >= Date From."; SETON *IN25 + *IN26; redisplay |

### 6.6 Leave Type Handling

| Condition | Action |
|---|---|
| ZAPLVT = '?' | TBLF03 on 'SAPLVT'; fill ZAPLVT with TBLVAL (or keep XAPLVT if blank) |
| ZAPLVT <> *BLANK (list read) | Rows whose joined SAPLVT differs are skipped |
| ZAPLVT = *BLANK | All leave types shown |

### 6.7 Row Filtering (LDSFLE)

| Condition | Action |
|---|---|
| SCLADT ANDGT WTODTE | LEAVE -- stop reading (boundary field is the class last applied date) |
| SCRSTS = 'V' | GOTO NXTREC -- skip record |
| ZCCLS# <> SCCLS# AND ZCCLS# <> 0 | GOTO NXTREC -- class filter |
| ZDAY <> SCCDAY AND ZDAY <> *BLANK | GOTO NXTREC -- day filter |
| CHAIN STCAPL SCAPP# miss (*IN91) | Row fields YAPLVT/YCAPP#/YAPSDT left blank; row still considered |
| ZAPLVT <> YAPLVT AND ZAPLVT <> *BLANK | GOTO NXTREC -- leave type filter |
| *IN55 (EOF) | End of data; enables ROLLUP |
| 10 rows written | Page complete (SFLPAG 10) |

### 6.8 Per-Row Access Check (LDSFLE)

| Condition | Action |
|---|---|
| SGM527 OUTCD1 <> 'Y' (not authorised for SCCSTR) | IN62 = '1', *IN62 ON -- row displayed reversed/underlined; SEL protected |
| SGM527 OUTCD1 = 'Y' | IN62 blank, *IN62 OFF -- row displayed normally |

### 6.9 SCRN1 Key Routing

| Condition | Action |
|---|---|
| KA (CF01) | GOTO END -- exit |
| KBN60 (CF02, menu mode) | CALL STC501; load teacher; SETON *IN02 |
| *IN02 (CHGON) | NEWOPT + START |
| N55 ROLLUP (*IN03) | LDSFLE + START |
| N51 (empty subfile) | START (no selection possible) |
| SEL = 'I' | Clear SEL; UPDAT SCRN2; CALL STC732 (INUSR#, YCAPP#, YCASEQ) |
| SEL other non-blank | Clear SEL; UPDAT SCRN2 |

---

## 7. State Transitions

| State | Value/Indicator | Trigger | Next State |
|---|---|---|---|
| Initialisation | -- | Program start | First page loaded (NEWOPT) |
| SCRN1 list display | (main loop) | After any action returning to START | Waiting for user input on SCRN1 |
| Subfile has records | *IN51 = 1 | First row written in LDSFLE | Row selection enabled |
| Subfile empty | *IN51 = 0 | No rows written before EOF/LEAVE | Selection disabled; only search/keys active |
| Read complete (data exhausted) | *IN55 = 1 | LEAVE on SCLADT boundary or EOF | ROLLUP enabled (N55); next page continues reading |
| Row locked | IN62 = '1' (*IN62) | SGM527 access check failed for the row | Row reversed/underlined; SEL protected |
| Error display | *IN21-26 | Validation failure | Error on row 21; corresponding field highlighted (RI + PC) |
| Teacher search | CF02 (menu mode) | KBN60 on SCRN1 | STC501 runs; on return CHGON triggers re-query |
| Detail view | STC732 | SEL = 'I', Enter | STC732 runs; on return SEL cleared |
| Program exit | *INLR = 1 | CF01 on SCRN1 | RETRN |

---

## 8. Business Rules

| ID | Rule | Source Location | Date |
|---|---|---|---|
| BR-001 | Standard authentication at entry: SGM580 (area 'SCH', min level 1) in the CLP; cancel ends the program | STC775CL lines 21-24 | Confirmed from source (menu option number Unable to determine from source code) |
| BR-002 | Two entry modes: XFLG 'I' = call by other program (pre-scoped teacher, Cmd 02 hidden); blank = call by CLP; 'I - Views Detail' prompt and I-selection in both modes | STC775 lines 54-58; STC775FM lines 45, 144-146 | Confirmed from source |
| BR-003 | Defaults: teacher/class/day/leave type blank; From = first day of current month; To = last day of current month via (next month minus 1 day) utility chain | STC775 lines 72-144 | Confirmed from source (exact To value Unable to determine from source code -- DAT512 placeholder) |
| BR-004 | School user number from MENUPRF on SDS USERID; 0 on chain miss | STC775 lines 67-69 | Confirmed from source |
| BR-005 | Module is read-only: no WRITE/UPDAT/DELET against any data file | STC775 (no such ops on data files) | Confirmed from source |
| BR-006 | Teacher number must exist in STCMST (ERR,1); name assembled via SST508 and displayed; refreshed in NEWOPT | STC775 lines 169-184, 352-361 | Confirmed from source |
| BR-007 | CF02 (menu mode only) calls STC501; chosen teacher loaded; SETON *IN02 re-queries | STC775 lines 159-164; STC775FM line 45 | Confirmed from source (STC501 internals outside staged source) |
| BR-008 | Class filter: ZCCLS# (non-zero) must match SCCLS# | STC775 lines 389-392 | Confirmed from source |
| BR-009 | Day code validated via TBLF04 on 'SZDAYC' (TBLYN must be 'Y', else ERR,3); description shown | STC775 lines 201-216 | Confirmed from source |
| BR-010 | From/To mandatory, SGM525-valid DDMMYYYY, To >= From (ERR,5-9) | STC775 lines 221-276 | Confirmed from source |
| BR-011 | List positioned by SETLL STCRELLA on KREL1 = (ZTCNUM, WFRDTE) | STC775 lines 348-363 | Confirmed from source (key structure Unable to determine from source code -- PF not staged) |
| BR-012 | Read stops (LEAVE) when SCLADT > WTODTE; rows with SCRSTS='V' skipped | STC775 lines 380-387 | Confirmed from source (stop-early relies on key order -- Unable to determine from source code) |
| BR-013 | Per-row CHAIN STCAPL on SCAPP# (STCRELLA field) to obtain SAPLVT, SAPPNO (application number), SAPSDT; leave type filter on SAPLVT; chain miss leaves row fields blank | STC775 lines 399-410 | Confirmed from source |
| BR-014 | '?' in day/leave type invokes TBLF03 ('SZDAYC'/'SAPLVT'); blank result keeps previous value (XDAY/XAPLVT) | STC775 lines 188-199, 280-292 | Confirmed from source |
| BR-015 | Per-row SGM527 access check (INUSR#, SCCSTR); not authorised -> IN62='1', row locked, SEL protected | STC775 lines 412-424; STC775FM lines 19-23 | Confirmed from source |
| BR-016 | Reliever name via CHAIN STCMST SCRTC# + CALL SST508 -> YCRTCM (16A); blank on miss | STC775 lines 451-460 | Confirmed from source |
| BR-017 | Dates numeric YYYYMMDD; display DD/MM/YYYY via DAT507 (both directions) | STC775 lines 76-80, 227-231, 254-258, 438-449 | Confirmed from source |
| BR-018 | Subfile page = 10 rows (DSPF SFLSIZ 11 / SFLPAG 10); ROLLUP enabled N55 | STC775FM lines 41-46 | Confirmed from source |
| BR-019 | SEL='I' calls STC732 with (INUSR#, YCAPP#, YCASEQ); SEL cleared after; other codes silently cleared | STC775 lines 315-331 | Confirmed from source |



---

## 9. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Teacher exists in STCMST | CHAIN STCMST ZTCNUM miss | ERR,1 "Please enter valid teacher number."; *IN21 (RI + PC on ZTCNUM) |
| V-002 | Day code valid (when entered) | TBLF04 'SZDAYC' returns TBLYN <> 'Y' | ERR,3 "Please eneter a valid day code"; *IN23 (RI + PC on ZDAY) |
| V-003 | From date entered | ZFRDTE = 0 | ERR,5 "Date From must be entered."; *IN25 |
| V-004 | From date valid DDMMYYYY | SGM525 returns ERRFDT='Y' | ERR,6 "Date From must be in DDMMYYYY format."; *IN25 |
| V-005 | To date entered | ZTODTE = 0 | ERR,7 "Date To must be entered."; *IN26 |
| V-006 | To date valid DDMMYYYY | SGM525 returns ERRFDT='Y' | ERR,8 "Date To must be in DDMMYYYY format."; *IN26 |
| V-007 | To >= From | WTODTE < WFRDTE (YMD numeric) | ERR,9 "Date To must be >= Date From."; *IN25 + *IN26 |
| V-008 | Class# | Not validated (optional filter; 0 = all) | -- |

---

## 10. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Relieved Class | One class relief applied for a teacher on leave | SCCLS#, SCCDAY, SCAPP#, SCCSTR, SCRDTE, SCLADT, SCRSTS, SCRSRC, SCCSTI, SCCETI, SCASEQ, SCRTC# | STCRELLA | SETLL positioning, filtered relative reads, SGM527 lock |
| Teacher Master | Teacher reference data | (chain key), STFNAM, STLNAM, STONAM | STCMST | Searched-teacher and reliever names via SST508 |
| Leave Application | Leave application register | SCAPP# (chain key), SAPLVT, SAPPNO, SAPSDT | STCAPL | Per-row join for leave type filter and row fields |
| Menu User Preference | School user per system user | (key), MENUSR | MENUPRF | INUSR# resolution at start-up |
| System Control | Screen header/footer | CTLCTR, CTLSCR | MENUCTL | Screen display |

---

## 11. Database Analysis

Field details for the data files are derived from RPG usage (PF sources not staged);
types reflect the RPG field-length evidence and are marked (inferred) where the
definition itself was unavailable.

### 11.1 STCRELLA -- Relieved Class (keyed)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key field, not referenced) | Numeric 5,0 (inferred) | Key part 1 (inferred) | KREL1 first key element (ZTCNUM) |
| Applied Date | (key field, not referenced) | Numeric 8,0 (inferred) | Key part 2 (inferred) | KREL1 second key element is WFRDTE (From) |
| Class Last Applied Date | SCLADT | Numeric 8,0 | -- | Read stop boundary; displayed as applied start date (VCLADT) |
| Class Status | SCRSTS | Character 1 | -- | 'V' records skipped |
| School Number | SCCSTR | Numeric 3,0 | -- | SGM527 access check; displayed (YCCSTR, RED) |
| Class Number | SCCLS# | Numeric 8,0 | -- | Filter; displayed (YCCLS#) |
| Course Unit | SCRSRC | Character 8 | -- | Displayed (YCCRSC, PINK) |
| Application Number | SCAPP# | Numeric 8,0 | FK | Chain key to STCAPL |
| Applied Day | SCCDAY | Character 1 | -- | Filter; displayed (YCCDAY, YELLOW) |
| Start Time | SCCSTI | Numeric 4,0 | -- | HHMM; displayed (YCCSTI, BLUE) |
| End Time | SCCETI | Numeric 4,0 | -- | HHMM; displayed (YCCETI, GREEN) |
| Relieved Date | SCRDTE | Numeric 8,0 | -- | YYYYMMDD; displayed DMY (VCRDTE, RED) |
| Class Sequence | SCASEQ | Numeric 3,0 | -- | Displayed (YCASEQ); passed to STC732 |
| Reliever Teacher Number | SCRTC# | Numeric 5,0 | FK | Chain key to STCMST |

### 11.2 STCMST -- Teacher Master

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (chain key) | Numeric 5,0 | PK | Chained on ZTCNUM and SCRTC# |
| First Name | STFNAM | Character 12 | -- | SST508 input |
| Last Name | STLNAM | Character 16 | -- | SST508 input |
| Other Names | STONAM | Character 16 | -- | SST508 input |

### 11.3 STCAPL -- Leave Application

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | (chain key = SCAPP#) | Numeric 8,0 | PK | Chained per row |
| Leave Type | SAPLVT | Character 2 | -- | Filter + display (YAPLVT, BLUE) |
| Application Number (source field) | SAPPNO | Numeric 8,0 | -- | Loaded to YCAPP# (hidden H-field on SCRN2) |
| Applied Start Date | SAPSDT | Numeric 8,0 | -- | Loaded to YAPSDT (hidden H-field, not displayed) |

### 11.4 ERD Diagram

```mermaid
erDiagram
    RelievedClass_STCRELLA {
        char TeacherNumber FK
        num ClassLastAppliedDate
        num SchoolNumber
        num ClassNumber
        num ApplicationNumber FK
        char AppliedDay
        num RelievedDate
        num RelieverTeacherNumber FK
    }
    TeacherMaster_STCMST {
        num TeacherNumber PK
        char NameParts
    }
    LeaveApplication_STCAPL {
        num ApplicationNumber PK
        char LeaveType
    }
    TeacherMaster_STCMST ||--o{ RelievedClass_STCRELLA : "relieved by"
    LeaveApplication_STCAPL ||--o{ RelievedClass_STCRELLA : "relief applied under"
```

(See STC775-ERD.md for the full entity definitions and the MENUPRF/MENUCTL
relationships.)

### 11.5 Other Files

| File | Access | Notes |
|---|---|---|
| MENUPRF | CHAIN (key = SDS USERID) | MENUSR (5,0); 0 on miss |
| MENUCTL | CHAIN key 1, CLOSE | CTLCTR, CTLSCR |

---

## 12. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Entry | XTCNUM, XFLG | Mode set (*IN60); ZTCNUM := XTCNUM | Entry mode, teacher scope |
| User resolution | SDS USERID | CHAIN MENUPRF | INUSR# (school user number or 0) |
| System date | -- | DATE10, DAT507 | SCDATE, SYSDAT |
| Default dates | SYSDAT | Day := 01; next month; DAT512, DATE06, DAT507 | ZFRDTE (From = 01 of month), ZTODTE (To = last day of month) |
| Teacher lookup | ZTCNUM | CHAIN STCMST, SST508 | ZTCNAM (display name) |
| Day validation | ZDAY | TBLF03 ('?' fill), TBLF04 ('SZDAYC') | ZDAYD (description) or ERR,3 |
| Date validation | ZFRDTE, ZTODTE | DAT507 DMY->YMD, SGM525, To>=From | WFRDTE, WTODTE or ERR,5-9 |
| Leave type fill | ZAPLVT | TBLF03 ('SAPLVT') on '?' | ZAPLVT filter |
| List load | ZTCNUM, WFRDTE, filters | KREL1 SETLL STCRELLA; filtered READ loop; STCAPL chain; SGM527 lock; STCMST chain; SST508; DAT507 | SCRN2 subfile rows (10/page) |
| Row selection | SEL on SCRN2 | READC SCRN2; I -> STC732; other -> clear | Detail call or cleared row |

---

## 13. User Interface Analysis

### 13.1 SCRN1 -- Search and List Control (SFLCTL, SCRN2)

**Screen identifier:** 'STC775' (row 1, column 3, WHITE)
**Title:** 'Teacher Leave Enquiry By Date-' (row 2, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3; CHGINPDFT(CS), MSGLOC(24). Subfile:
SFLSIZ(0011), SFLPAG(0010), SFLRCDNBR = SFSTRT, SFLCLR on *IN50, SFLDSP on N50/51,
SFLDSPCTL on N50, OVERLAY, BLINK.

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'STC775' | Literal | WHITE |
| 1 | 20 | CTLCTR | Output | System name, RI, WHITE |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8,0) | Output | EDTWRD('  /  /    '), YELLOW, HI |
| 2 | 20 | 'Teacher Leave Enquiry By Date-' | Literal | RI, WHITE |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | YELLOW, HI |
| 4 | 3 | 'Teacher On Leave.:' | Literal | WHITE |
| 4 | 23 | ZTCNUM (5,0) | B | EDTCDE(Z); *IN21/N60: RI + PC; *IN60: PR (locked) + GRN; N60: UL / TRQ |
| 4 | 32 | ZTCNAM (40A) | Output | Teacher name, PINK |
| 5 | 3 | 'Class#...........:' | Literal | WHITE |
| 5 | 23 | ZCCLS# (8,0) | B | EDTCDE(Z), UL, TRQ; *IN22: RI + PC (indicator unused in current code) |
| 6 | 3 | 'Applied Day......:' | Literal | WHITE |
| 6 | 23 | ZDAY (1A) | B | UL, TRQ; *IN23: RI + PC |
| 6 | 25 | '?' | Literal | BLUE (prompt) |
| 6 | 32 | ZDAYD (30A) | Output | Day description, WHITE |
| 7 | 3 | 'Applied Date From:' | Literal | WHITE |
| 7 | 23 | ZFRDTE (8,0) | B | EDTWRD('  /  /    '), UL, TRQ; *IN25: RI + PC |
| 7 | 34 | 'To' | Literal | WHITE |
| 7 | 38 | ZTODTE (8,0) | B | EDTWRD('  /  /    '), UL, TRQ; *IN26: RI + PC |
| 7 | 51 | 'Leave Type:' | Literal | WHITE |
| 7 | 63 | ZAPLVT (2A) | B | UL, TRQ; *IN23: RI + PC (shared with day-code error) |
| 7 | 66 | '?' | Literal | BLUE (prompt) |
| 9-10 | 2 | Subfile column headings ('Str Class Course Leave ... Relieved ...', 'Sel # # Unit Type Date- Day Str/EndTime Date Teacher Name') | Literal | UL, WHITE |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Exit program |
| CF02 | KBN60 (menu mode only) | Shared teacher search (STC501) |
| ROLLUP | *IN03 (enabled N55) | Load next page (LDSFLE) |
| CHGON | *IN02 | Re-validate + re-query list (NEWOPT) |

### 13.2 SCRN2 -- Relieved Class Subfile (SFL)

KEEP. One record per relieved class; rows start at row 11 (10 page rows, rows 11-20).

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 11+ | 2 | SEL (1A) | B | CHECK(ER); N62: UL / TRQ; 62: PR / BLU; 'I' = view detail |
| 11+ | 4 | YCCSTR (3,0) | O | EDTCDE(Z), RED (school) |
| 11+ | 8 | YCCLS# (8,0) | O | EDTCDE(Z) (class#) |
| 11+ | 17 | YCCRSC (8A) | O | PINK (course unit) |
| 11+ | 26 | YAPLVT (2A) | O | BLUE (leave type) |
| 11+ | 29 | VCLADT (8,0) | O | EDTWRD('  /  /    '), GREEN (applied start date) |
| 11+ | 40 | YCCDAY (1A) | O | YELLOW (applied day) |
| 11+ | 42 | YCCSTI (4,0) | O | EDTWRD('  :  '), BLUE (start time) |
| 11+ | 48 | YCCETI (4,0) | O | EDTWRD('  :  '), GREEN (end time) |
| 11+ | 54 | VCRDTE (8,0) | O | EDTWRD('  /  /    '), RED (relieved date) |
| 11+ | 65 | YCRTCM (16A) | O | Reliever teacher name |
| -- | -- | YCCCS# (6,0 H), YAPSDT (8,0 H), YCAPP# (8,0 H), YCASEQ (3,0 H), IN62 (1A H) | H | Hidden subfile fields (key/sequence/lock flag) |

### 13.3 SCRN3 -- Footer (KEEP)

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 21 | 12 | ERROR (60A) | Output | RED (shared error area) |
| 22 | 2 | CTLSCR | Output | Footer from MENUCTL, WHITE |
| 23 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 23 | 28 | 'I - Views Detail' | Literal | BLUE (both entry modes) |
| 24 | 2 | 'Cmd 02 = Search Teacher#' | Literal | WHITE, N60 only (menu mode) |

#### Key Indicators (STC775)

| Indicator | Meaning |
|---|---|
| *IN02 | CHGON on SCRN1; also SET after STC501 return |
| *IN21 | Teacher number error highlight (RI + PC on ZTCNUM) |
| *IN22 | Class# error highlight (declared in DSPF; not set by active code) |
| *IN23 | Day code / leave type error highlight (RI + PC on ZDAY and ZAPLVT) |
| *IN25 | From date error highlight |
| *IN26 | To date error highlight |
| *IN50 | SFLCLR / new subfile |
| *IN51 | Subfile has at least one row |
| *IN55 | Read stopped (EOF or SCLADT boundary); enables ROLLUP |
| *IN60 | Entry mode: call by other program (Cmd 02 hidden, ZTCNUM locked) |
| *IN62 | Row locked by SGM527 (SEL protected, row reversed/underlined) |
| *IN90 | CHAIN STCMST not found (name left blank) |
| *IN91 | CHAIN STCAPL not found (row leave fields blank) |
| *IN97 | CHAIN MENUPRF not found (INUSR# = 0) |
| *IN99 | CHAIN STCMST/STCAPL not found (teacher validation error) |
| *INLR | Program exit |
| KA | CF01 |
| KB | CF02 |


---

## 14. Reports

No printer file reports identified. (The DSPF declares PRINT for SCRN1 but no printer
file is defined in the staged source.)

---

## 15. External Interfaces

### 15.1 Program Calls

| Program | Called By | Purpose | Available |
|---|---|---|---|
| SGM580 | STC775CL | Standard authentication | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| STC501 | STC775 (CF02) | Shared teacher search | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| STC732 | STC775 (SEL='I') | Relieved class detail | Not found (source not staged) |
| SST508 | STC775 (teacher name, reliever names) | Assemble display name from name parts | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| DATE10 | STC775 (startup) | System date with century | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS; CTLSRC) |
| DAT507 | STC775 | Date format conversion YMD<->DMY | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS; CTLSRC) |
| DAT512 | STC775 (startup, To default) | 6/8-digit date century conversion | External dependency -- staged member is a placeholder; implementation not available |
| DATE06 | STC775 (startup, To default) | Date difference calculation | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| SGM525 | STC775 (validation) | Date format validity check | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| SGM527 | STC775 (list row load) | Authorised school access check | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| TBLF03 | STC775 ('?' prompts) | Reference table value lookup | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS; MMSRC) |
| TBLF04 | STC775 (day code validation) | Reference table lookup with description | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS; MMSRC) |

### 15.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC775FM | STC775 | Main display file (SCRN1 subfile control, SCRN2 rows, SCRN3 footer) |
| STC501FM | STC501 | Teacher search display file (staged) |

### 15.3 Printer Files

None identified.

---

## 16. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Please enter valid teacher number." | CHAIN STCMST miss on ZTCNUM | SCRN3 row 21 (red); *IN21 |
| ERR,2 | "Please eneter a valid course unit" | Defined in the ERR array; no active code path references it (residual) | SCRN3 row 21 (shared area) -- not reachable |
| ERR,3 | "Please eneter a valid day code" | TBLF04 TBLYN <> 'Y' | SCRN3 row 21; *IN23 |
| ERR,4 | "Please eneter a valid class status or blank." | Defined in the ERR array; no active code path references it (residual) | SCRN3 row 21 -- not reachable |
| ERR,5 | "Date From must be entered." | ZFRDTE = 0 | SCRN3 row 21; *IN25 |
| ERR,6 | "Date From must be in DDMMYYYY format." | SGM525 invalid | SCRN3 row 21; *IN25 |
| ERR,7 | "Date To must be entered." | ZTODTE = 0 | SCRN3 row 21; *IN26 |
| ERR,8 | "Date To must be in DDMMYYYY format." | SGM525 invalid | SCRN3 row 21; *IN26 |
| ERR,9 | "Date To must be >= Date From." | WTODTE < WFRDTE | SCRN3 row 21; *IN25 + *IN26 |

Messages are stored in the compile-time ERR array (10 elements x 60 chars). Note the
source spelling "eneter" in messages 2-4 (carried verbatim).

---

## 17. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 authentication in STC775CL (area 'SCH', min level 1) | Confirmed from source; cancel ends the program |
| Row-level access | SGM527 per-row check (school user number, row school number) | Unauthorised rows locked (IN62); SEL protected |
| Record locking | None for update | Read-only module; SETLL/READ/CHAIN only |
| Data protection | Read-only access to all data files | No write/update/delete statements on data files |

---

## 18. Program Call Hierarchy

### Call Hierarchy Diagram

```mermaid
flowchart TD
    MENU[Menu] --> CLP[STC775CL]
    CLP --> S580[SGM580 authentication]
    CLP --> RPG[STC775]
    RPG --> S501[STC501 teacher search]
    RPG --> S732[STC732 relief detail]
    RPG --> S508[SST508 name assembly]
    RPG --> D010[DATE10 system date]
    RPG --> D507[DAT507 date format]
    RPG --> D512[DAT512 date conversion]
    RPG --> D006[DATE06 date difference]
    RPG --> S525[SGM525 date validation]
    RPG --> S527[SGM527 access check]
    RPG --> T003[TBLF03 table lookup]
    RPG --> T004[TBLF04 table lookup]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC775CL | SGM580 | Authentication | Before the RPG call |
| STC775CL | STC775 | Main program | After successful auth |
| STC775 | STC501 | Teacher search | CF02 (menu mode) |
| STC775 | STC732 | Relief detail | SEL='I' on SCRN2 row |
| STC775 | SST508 | Display name assembly | Teacher validation; NEWOPT; per-row reliever |
| STC775 | DATE10 | System date with century | Startup |
| STC775 | DAT507 | Date format conversion | Startup; validation; list date formatting |
| STC775 | DAT512 | Date conversion for To default | Startup (twice) |
| STC775 | DATE06 | Date difference for To default | Startup |
| STC775 | SGM525 | Date validity check | From/To validation |
| STC775 | SGM527 | Authorised school access | Per list row |
| STC775 | TBLF03 | Reference table lookup | '?' in day or leave type |
| STC775 | TBLF04 | Reference table lookup (description) | Day code validation |

---

## 19. Component Dependency Diagram

```mermaid
graph LR
    CLP[STC775CL] --> S580[SGM580]
    CLP --> RPG[STC775]
    RPG --> DSPF[STC775FM]
    RPG --> RCL[STCRELLA]
    RPG --> TM[STCMST]
    RPG --> APL[STCAPL]
    RPG --> UPR[MENUPRF]
    RPG --> MC[MENUCTL]
    RPG --> P1[STC501]
    RPG --> P2[STC732]
    RPG --> P3[SST508]
    RPG --> P4[DATE10 / DAT507]
    RPG --> P5[DAT512 / DATE06]
    RPG --> P6[SGM525 / SGM527]
    RPG --> P7[TBLF03 / TBLF04]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC775CL | CLP | Controller (auth + call) | Available (staged) |
| STC775 | RPG OPM | Main program | Available (staged) |
| STC775FM | DSPF | Display file | Available (staged) |
| STCRELLA | LFile/PF | Relieved class keyed file | Not found (source not staged) |
| STCMST | PF | Teacher master | Not found (source not staged) |
| STCAPL | PF | Leave application | Not found (source not staged) |
| MENUPRF | PF | Menu/user preference | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| MENUCTL | PF | System control | Available (BIBASSRC/CTLSRC) |
| STC501 | RPG OPM | Teacher search | Available (staged) |
| STC732 | RPG OPM | Relief detail | Not found (source not staged) |
| SST508 | RPG OPM | Name assembly | Available (staged) |
| DATE10 | RPG OPM | System date | Available (staged / CTLSRC) |
| DAT507 | RPG OPM | Date conversion | Available (staged / CTLSRC) |
| DAT512 | RPG OPM | Date century conversion | External dependency -- staged member is a placeholder |
| DATE06 | RPG OPM | Date difference | Available (staged) |
| SGM525 | RPG OPM | Date validation | Available (staged) |
| SGM527 | RPG OPM | Access check | Available (staged) |
| TBLF03 | RPG OPM | Reference table lookup | Available (staged / MMSRC) |
| TBLF04 | RPG OPM | Reference table lookup | Available (staged / MMSRC) |
| SGM580 | RPG OPM | Authentication | Available (staged) |


---

## 20. Logical Architecture

**Tier 1 -- Controller (CLP):** STC775CL performs RTVUSRPRF, SGM580 authentication
(area 'SCH', min level 1), and calls the RPG with (0, ' ').

**Tier 2 -- Enquiry Program (OPM RPG):** STC775 contains all logic: initialisation and
default derivation (current-month window), entry-mode handling, validation, subfile
loading (NEWOPT/LDSFLE), per-row access locking (SGM527), key routing, and detail
delegation to STC732. Two subroutines (NEWOPT, LDSFLE) structure the program; there
are no procedures or modules.

**Supporting Programs:** STC501 (teacher search), STC732 (relief detail, not staged),
SST508 (name assembly).

**Shared Utilities:** DATE10/DAT507 (CTLSRC/staged), DAT512 (placeholder), DATE06,
SGM525, SGM527 (staged), TBLF03/TBLF04 (MMSRC/staged), SGM580 (auth, staged).

---

## 21. Diagram Index

| Figure | Diagram (Mermaid block) | Section | Description |
|---|---|---|---|
| Figure 1 | flowchart TD | 5.2 | Main process flow |
| Figure 2 | graph LR | 19 | Component dependency graph |
| Figure 3 | flowchart TD | 18 | Program call hierarchy |
| Figure 4 | erDiagram | 11.4 | Entity relationship diagram |

---

## 22. Technical Observations

### 22.1 Code Complexity

| Metric | Value |
|---|---|
| Total RPG source lines | 482 |
| CLP source lines | 28 |
| Subroutines | 2 (NEWOPT, LDSFLE) |
| External program calls | 11 distinct from the RPG (DATE10, DAT507, DAT512, DATE06, STC501, SST508, TBLF03, TBLF04, SGM525, SGM527, STC732) plus SGM580 in the CLP |
| Files accessed | 6 (STC775FM, MENUCTL, MENUPRF, STCMST, STCRELLA, STCAPL) |
| Indicators used | *IN02, *IN21-23, *IN25, *IN26, *IN50, *IN51, *IN55, *IN60, *IN62, *IN90, *IN91, *IN97, *IN99, *INLR, KA, KB |
| Error messages | 9 (ERR,2 and ERR,4 unreachable residuals) |
| Screen formats | 3 (SCRN1 SFLCTL, SCRN2 SFL, SCRN3) |

### 22.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Entry-mode flag | XFLG 'I' vs blank toggles *IN60, which hides Cmd 02 (N60 CF02), locks the teacher field (PR on *IN60), and hides the 'Cmd 02' prompt; the 'I - Views Detail' prompt and I-selection are mode-independent |
| Boundary field change (140415) | The read-stop comparison was amended from SCRDTE to SCLADT (class last applied date); the SCRDTE line is disabled (14045C prefix) -- confirmed from source |
| Default range change (130515) | The earlier 01/01/yyyy default range code is fully disabled (13055C prefix); the active code defaults to the current month |
| Shared error indicator | *IN23 highlights both the day code (ZDAY) and the leave type (ZAPLVT) fields, although ERR,3 is a day-code message |
| Per-row access lock | SGM527 is called for every candidate row; unauthorised rows are written with IN62='1', which reverses/underlines the row and protects SEL (PR), so they cannot be selected |
| Residual error messages | ERR,2 (course unit) and ERR,4 (class status) are defined but unreferenced -- residuals of earlier filter options |
| Multi-utility date defaults | From/To defaults chain DATE10/DAT507/DAT512/DATE06/DAT507; a month-13 intermediate is normalised by adding 88; DAT512 is a staged placeholder |

### 22.3 Missing Documentation

| Item | Status |
|---|---|
| PF definition for STCRELLA | Not found (source not staged) -- key structure inferred from KREL1 and usage |
| PF definitions for STCMST/STCAPL | Not found (source not staged) |
| STC732 (detail program) | Not found (source not staged) |
| DAT512 implementation | Staged member is a placeholder -- Unable to determine from source code |
| Menu option number | Unable to determine from source code |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| STCRELLA | Relieved class keyed file | Not found (source not staged) |
| STCMST | Teacher master | Not found (source not staged) |
| STCAPL | Leave application | Not found (source not staged) |
| MENUPRF | Menu/user preference | Available (staged in _SUBPROGRAMS) |
| MENUCTL | System control | Available (BIBASSRC/CTLSRC) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available (staged) |
| STC501 | Teacher search | Available (staged) |
| STC732 | Relief detail | Not found (source not staged) |
| SST508 | Name assembly | Available (staged) |
| DATE10 | System date | Available (staged / CTLSRC) |
| DAT507 | Date conversion | Available (staged / CTLSRC) |
| DAT512 | Date century conversion | External dependency -- staged member is a placeholder |
| DATE06 | Date difference | Available (staged) |
| SGM525 | Date validation | Available (staged) |
| SGM527 | Access check | Available (staged) |
| TBLF03 | Reference table lookup | Available (staged / MMSRC) |
| TBLF04 | Reference table lookup | Available (staged / MMSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC775FM | Available (staged) |
| STC501FM | Available (staged in _SUBPROGRAMS) |

### A.4 Printer Files

None identified.

### A.5 Copybooks/Members

None identified.

### A.6 Summary

| Category | Count |
|---|---|
| Database files | 5 |
| External programs | 12 (11 from the RPG + SGM580 from the CLP) |
| Display files | 2 (1 own + 1 for STC501) |
| Printer files | 0 |
| Copybooks | 0 |

---

## Appendix B: Source Code Index

| Member | Type | Lines |
|---|---|---|
| STC775CL | CLP | 28 |
| STC775 | RPG OPM | 482 |
| STC775FM | DDS DSPF | 147 |

Full source listing is not embedded -- the staged source in
01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\ is authoritative.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source in 01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\ |

---

## Appendix D: Program Call Matrix

### D.1 STC775CL

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL=1, &INNBR=0, &USRLVL=0, 'STC775', &CANCOD, &STRNUM=0, &SPELVL=1 | Authentication |
| 2 | STC775 | &TCHR#=0, &FLAG=' ' | Main program |

### D.2 STC775

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | DATE10 | SCDATE (8,0 out) | System date with century |
| 2 | DAT507 | SCDATE, 'DMY', 'YMD', SYSDAT (8,0 out) | System date numeric |
| 3 | DAT512 | 0, WYMD6 (6,0), WDATE8 (8,0) | 6-digit YM for To default |
| 4 | DATE06 | OTDAT6 (out), WYMD6, DIFMM=0, DIFDD=1, 'YMD' | To default date subtraction |
| 5 | DAT512 | 1, OTDAT6, WTODTE (8,0 out) | 8-digit To default |
| 6 | DAT507 | WTODTE / WFRDTE / ZFRDTE / ZTODTE, YMD->DMY / DMY->YMD | Display and validation conversions |
| 7 | STC501 | ZTCNUM (5,0 in/out), VTCNUM (5,0) | Teacher search (CF02) |
| 8 | SST508 | STFNAM 12, STLNAM 16, STONAM 16, TNAME1 40A | Teacher / reliever display name |
| 9 | TBLF03 | TBLNAM 6A ('SZDAYC'/'SAPLVT'), TBLVAL 6A | '?' day / leave type fill |
| 10 | TBLF04 | TBLNAM 6A ('SZDAYC'), TBLVAL 6A, TBLDSC 35A, TBLYN 1A | Day code validation |
| 11 | SGM525 | ZFRDTE / ZTODTE (8,0), ERRFDT (1A) | Date validity |
| 12 | SGM527 | INUSR# (5,0), SCCSTR (3,0), OUTCD1 (1A) | Row access check |
| 13 | STC732 | INUSR#, YCAPP#, YCASEQ | Relief detail ('I' selection) |

### D.3 Unique Called Programs

SGM580, STC501, STC732, SST508, DATE10, DAT507, DAT512, DATE06, SGM525, SGM527,
TBLF03, TBLF04

---

## Appendix E: User Stories and Business Rules (Business View)

### E.1 User Stories Inventory

| ID | Title | Role | Priority | Confidence | Status |
|---|---|---|---|---|---|
| US-001 | Access the Teacher Leave Enquiry By Date | Music School Administration staff | P0 | High | Delivered (current behaviour) |
| US-002 | Search by Teacher | Music School Administration staff | P0 | High | Delivered |
| US-003 | Filter by Class Number, Applied Day, and Leave Type | Music School Administration staff | P1 | High | Delivered |
| US-004 | Use the '?' Prompts to Fill Day or Leave Type | Music School Administration staff | P2 | High | Delivered |
| US-005 | Restrict by Applied Date Range | Music School Administration staff | P0 | High | Delivered |
| US-006 | Review the List with Row-Level Access Control | Music School Administration staff | P1 | High | Delivered |
| US-007 | Page and View Relief Detail | Music School Administration staff | P0 | High | Delivered (STC732 not staged) |

### E.2 User Stories Detail

**US-001 -- Access the module.** As a Music School Administration staff user I want to
open the enquiry from the menu so that I can look up which classes a teacher was
relieved from. Acceptance: SGM580 auth (SCH, min level 1) in the controller; screen
opens with blank teacher, From = first day of current month, To = last day of current
month, blank class/day/leave type; Cmd01 exits. Business Rules Covered: BR-001,
BR-003, BR-004, BR-005. Priority P0; Confidence High.

**US-002 -- Search by teacher.** As a staff user I want to enter a teacher number (or
use Search Teacher#) and see that teacher's relieved class records listed. Acceptance:
unknown teacher rejected (ERR,1); valid teacher shows name and list; Cmd 02 (menu mode)
opens STC501 and loads the chosen teacher. Business Rules Covered: BR-006, BR-007,
BR-012. Priority P0; Confidence High.

**US-003 -- Filter by class, day, leave type.** As a staff user I want to restrict the
list to a class, day, and leave type. Acceptance: blank class = all; invalid day code
rejected (ERR,3) with description shown when valid; blank leave type = all; leave type
joined from STCAPL per row. Business Rules Covered: BR-008, BR-009, BR-013, BR-014.
Priority P1; Confidence High.

**US-004 -- '?' prompts.** As a staff user I want to use the '?' prompts so values are
filled from reference tables. Acceptance: '?' in day or leave type triggers the TBLF03
fill ('SZDAYC'/'SAPLVT'); blank result keeps the previous value. Business Rules
Covered: BR-014, BR-009, BR-013. Priority P2; Confidence High.

**US-005 -- Restrict by date range.** As a staff user I want to restrict the list to an
applied start date range. Acceptance: From/To mandatory, valid DDMMYYYY, To >= From;
list positioned on (teacher, From) and stopped at the To boundary (SCLADT); defaults =
current month. Business Rules Covered: BR-010, BR-011, BR-003. Priority P0; Confidence
High.

**US-006 -- Row-level access review.** As a staff user I want to see rows I am
authorised for, with unauthorised rows locked. Acceptance: per-row SGM527 check;
unauthorised rows reversed/underlined with protected SEL; reliever name via SST508;
dates displayed DD/MM/YYYY. Business Rules Covered: BR-015, BR-016, BR-017. Priority
P1; Confidence High.

**US-007 -- Page and view detail.** As a staff user I want to page the list and open
the relief detail for a marked row. Acceptance: 10 rows per page; Roll-Up after the
first full pass; 'I' opens STC732 with (INUSR#, YCAPP#, YCASEQ); I cleared on return;
other codes silently cleared; no rows = no selection. Business Rules Covered: BR-018,
BR-019. Priority P0; Confidence High (detail program behaviour outside staged source).

### E.3 Business Rules Catalog

| ID | Rule (business language) | Category | Priority | Testable |
|---|---|---|---|---|
| BR-001 | Standard authentication at entry (SGM580, School area, level 1) | Security | P0 | Yes |
| BR-002 | Two entry modes; Cmd 02 menu-mode only; detail selection in both modes | Access control | P1 | Yes |
| BR-003 | Defaults: current month window (From = 01, To = last day) | Defaults | P1 | Partial (To value utility-dependent) |
| BR-004 | School user number resolved from the user preference register; zero if absent | Lookup | P1 | Yes |
| BR-005 | Module is strictly read-only | Data integrity | P0 | Yes |
| BR-006 | Teacher number is mandatory and must exist in the teacher master | Validation | P0 | Yes |
| BR-007 | Search Teacher# function loads the chosen teacher and re-queries | UI | P1 | Yes |
| BR-008 | Class number filter (blank = all) | Query | P1 | Yes |
| BR-009 | Applied day code validated against the day code table | Validation | P1 | Yes |
| BR-010 | From/To dates mandatory, well-formed, and ordered | Validation | P0 | Yes |
| BR-011 | List positioned on (teacher, From date) | Query | P0 | Yes |
| BR-012 | Read stops at the To boundary (class last applied date); 'V' status skipped | Query | P0 | Yes |
| BR-013 | Leave type joined per row from the related leave application; filter on it | Query | P1 | Yes |
| BR-014 | '?' prompts fill day/leave type from reference tables | UI | P2 | Yes |
| BR-015 | Per-row school access check; unauthorised rows locked | Security | P0 | Yes |
| BR-016 | Reliever name assembled from the teacher master | Display | P1 | Yes |
| BR-017 | Dates stored YYYYMMDD numeric, displayed DD/MM/YYYY | Data format | P1 | Yes |
| BR-018 | Subfile pages of 10 rows; Roll-Up after data exhaustion | UI | P1 | Yes |
| BR-019 | 'I' selection opens the relief detail program with user, application, sequence | Interface | P0 | Yes |

Full business-view documents: STC775-Business-Rules-Wiki.md and
STC775-User-Stories.md in the same folder.

---

*End of STC775 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\*
