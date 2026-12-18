# STC867 -- Leave Application Enquiry By LeaveType
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** Leave Application Enquiry By LeaveType
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400 (JDA)
> **Generated:** December 2026

---

## Diagram Files

All figures are embedded as inline Mermaid blocks in the sections noted below. Each
block is "Embedded Mermaid block below -- renderable separately". No image files are
referenced.

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Process flow | 5.2 | STC867 main process flow |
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
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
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

STC867 is the Leave Application Enquiry By Leave Type module for the Yamaha Music (Asia)
AS/400 (JDA) School Administration System. It provides read-only enquiry of the teacher
leave application file via the keyed view STCAPLL3: a subfile list of application
records for one mandatory leave type, optionally filtered by application status and by
an application start date range (Date From to Date To, both mandatory and validated).
Marking a row with I delegates to the leave application detail program STC731, passing
the school user number (resolved from MENUPRF on the system user ID) and the
application number.

No CL controller was staged for this module; the RPG program itself performs no
authentication. The RPG header comment ("Teacher Adjustment Batch Enquiry") does not
match the screen title ("Leave Application Enquiry By Leave Type"); the screen title and
the instruction set menu text are treated as authoritative. Several blocks in the source
are disabled (commented out): the status value validation and parts of the '?' reference
table wiring.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| (no CLP staged) | CLP | -- | BIBASSRC/SCSRC | Controller not supplied |
| STC867 | RPG OPM | 430 | BIBASSRC/SCSRC | Main enquiry program (list subfile + delegated detail) |
| STC867FM | DDS DSPF | 126 | BIBASSRC/SCSRC | Display file (SCRN1 subfile control, SCRN2 rows, SCRN3 footer) |

### 1.2 Scope

This document covers the STC867 family (RPG, display file) and its call tree: STC731
(application detail, not staged), SST508 (name assembly), DAT507/DAT508/DAT512/DATE06
(date utilities), SGM525 (date validation), TBLF03/TBLF04 (reference tables). Database
file definitions (STCAPLL3, STCMST, STCLVT; MENUPRF staged in _SUBPROGRAMS) are derived
from RPG/DSPF usage and marked accordingly.

---

## 2. Program Overview

No controller (CL) program was staged for STC867. Per the instruction set, the RPG
program is documented directly and the controller is recorded as not supplied.

### 2.1 STC867 -- Leave Application Enquiry RPG

| Attribute | Value |
|---|---|
| Program Name | STC867 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 430 |
| Purpose | Read-only enquiry: subfile list of STCAPLL3 leave applications (SCRN1) filtered by mandatory leave type, optional status, and mandatory start-date range; 'I' selection delegates to STC731 |
| Entry Parameters | None (no PLIST; the C-spec PLIST named TBLF04 is a call-parameter definition, not program parameters) |
| Subroutines | NEWOPT (reposition + clear subfile + load page), LDSFLE (load one subfile page) |
| Files Accessed | STC867FM (display), MENUCTL (chain), MENUPRF (chain), STCAPLL3 (SETLL/READ), STCLVT (chain), STCMST (chain) |
| External Calls | DAT508, DAT507, DAT512, DATE06, TBLF03, SGM525, STC731, SST508; (disabled: TBLF04 via PLIST) |
| Header Comment | "Teacher Adjustment Batch Enquiry" (26/01/2021, Janice Tay) -- does not match the screen title; modification stamp 100221 TAYLH "Allow search for header sts" |

### 2.2 STC867FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC867FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 126 |
| Record Formats | SCRN1 (SFLCTL: search + list control, SFLSIZ 14 / SFLPAG 13, OVERLAY, BLINK), SCRN2 (SFL: application rows, KEEP), SCRN3 (footer commands, KEEP) |
| Screen Title | 'Leave Application Enquiry By Leave- Type' (row 2) |
| Screen Options | DSPSIZ 24x80 *DS3, CHGINPDFT(CS), MSGLOC(24), PRINT |
| Last Modified | 2021-02-10 by TAYLH (from TS comment in STC867FM) |

---

## 3. Functional Specification

### 3.1 STC867 -- Initialisation (mainline start)

| Field | Description |
|---|---|
| Function Name | Mainline (initialisation) |
| Description | Sets search defaults, resolves school user number, retrieves system date, derives From/To defaults, loads leave description, loads first page |
| Trigger | Program entry |
| Inputs | None (SDS USERID used for preference lookup) |
| Processing | 1. MOVEL ' ' WAPSTS; MOVEL TXT,1 WAPSTT (caption "(Blank for all)"); MOVEL 'MC' WAPLVT (default leave type). 2. CHAIN MENUPRF on SDS USERID (97): N97 Z-ADD MENUSR INUSR# (school user number); 97 Z-ADD 0 INUSR#. 3. OPEN/CHAIN MENUCTL key=1 (CTLCTR, CTLSCR), CLOSE. 4. CALL DAT508 -> SCDATE (system date with century); CALL DAT507 SCDATE DMY->YMD -> OTDATE; Z-ADD OTDATE CURDTE (YMD numeric). 5. From/To default derivation (see 3.2 below). 6. MOVEL *BLANKS WLVDSC; CHAIN STCLVT WAPLVT 91; N91 MOVEL SLVDSC WLVDSC. 7. EXSR NEWOPT. |
| Files Used | MENUPRF (chain), MENUCTL (chain), STCLVT (chain) |
| Programs Called | DAT508, DAT507, DAT512, DATE06 |
| Error Codes | None |

### 3.2 STC867 -- From/To Default Date Derivation (initialisation, lines 74-128)

| Field | Description |
|---|---|
| Function Name | Default date block |
| Description | Derives the default From and To search dates from the system date |
| Processing | 1. WFRDTE := 1st day of current month (CURDTE with day zeroed). 2. WYM6 := YYYMM of WFRDTE + 1 month; if month = 13 the value is normalised downstream (WMM GE 13 adds 88 to convert YYY13 to (YYY+8)01). 3. CALL DAT512 (WYMD6, WDATE8, century flag) -> WDATE6 (6-digit YM with century; DAT512 staged source is a placeholder -- exact conversion Unable to determine from source code). 4. CALL DATE06 (WYMD6, DIFMM=0, DIFDD=1, 'YMD') -> OTDAT6 (date subtraction utility; staged and available). 5. CALL DAT512 (century=1, OTDAT6) -> WTODTE (8-digit); CALL DAT507 WTODTE YMD->DMY -> ZTODTE (display To default). 6. WFRDTE := (current year, current month + 1, day 01) e.g. 20261301; CALL DAT507 WFRDTE YMD->DMY -> ZFRDTE (display From default = first day of next month, month-13 form normalised by DAT507 display conversion). |
| Files Used | -- |
| Programs Called | DAT512, DATE06, DAT507 |
| Error Codes | None |

Business reading: the From default is the first day of the next month. The To default is
computed through DAT512/DATE06 from the same month value; the exact resulting To value
is Unable to determine from source code (DAT512 is a staged placeholder).

### 3.3 STC867 -- SCRN1 Main Loop and Key Routing

| Field | Description |
|---|---|
| Function Name | START tag loop |
| Description | Displays SCRN1 (with SCRN3 footer), validates search fields, routes user actions |
| Trigger | Each cycle after tag START |
| Inputs | Indicators: KA=CF01, *IN02 (CHGON), *IN03 (ROLLUP), *IN51 (rows present), *IN21-24 (error highlights), SEL codes on SCRN2 |
| Processing | 1. WRITE SCRN3; EXFMT SCRN1; MOVEA '00000' *IN,21; MOVEL *BLANKS ERROR. 2. KA (CF01): GOTO END (exit). 3. Z-ADD SFLLOC SFSTRT. 4. Validate leave type: WAPLVT = *BLANK -> ERR,3 + SETON 21 + GOTO START. WAPLVT = '?' -> CALL TBLF03 PARM(TBLNAM, TBLVAL); TBLVAL <> *BLANK -> MOVEL TBLVAL WAPLVT (table-name assignment lines are disabled -- see 22.2). 5. CHAIN STCLVT WAPLVT: miss (91) -> ERR,4 + SETON 21 + GOTO START; hit -> MOVEL SLVDSC WLVDSC. 6. (Disabled block: status value validation -- ERR,2, SETON 22 -- commented out.) 7. Status '?' handling: MOVEL *BLANK WAPSTT; WAPSTS = '?' -> CALL TBLF03 PARM(TBLNAM, TBLVAL); TBLVAL <> *BLANK -> MOVEL TBLVAL WAPSTS. 8. From date: Z-ADD 0 WFRDTE; ZFRDTE = 0 -> ERR,5 + SETON 23 + GOTO START; else DAT507 DMY->YMD -> WFRDTE; SGM525 on ZFRDTE -> ERRFDT = 'Y' (invalid) -> ERR,6 + SETON 23 + GOTO START. 9. To date: Z-ADD 0 WTODTE; ZTODTE = 0 -> ERR,7 + SETON 24 + GOTO START; else DAT507 DMY->YMD -> WTODTE; SGM525 -> ERRFDT = 'Y' -> ERR,8 + SETON 24 + GOTO START; WTODTE < WFRDTE -> ERR,9 + SETON 23 and 24 + GOTO START. 10. *IN02 (CHGON): EXSR NEWOPT; GOTO START. 11. *IN03 (ROLLUP): EXSR LDSFLE; GOTO START. 12. N51 (no rows in subfile): GOTO START. 13. Row processing: DO 1 TO SAVRRN XRRN: CHAIN SCRN2 XRRN (98); *IN98 = '0' (found): SEL = 'I' -> CALL STC731 PARM(INUSR#, YAPPNO); MOVEL *BLANK SEL; UPDAT SCRN2. SEL <> *BLANK and SEL <> 'I' -> MOVEL *BLANK SEL; UPDAT SCRN2. 14. GOTO START. END tag: SETON LR; RETRN. |
| Files Used | STC867FM (SCRN1/SCRN2/SCRN3), STCLVT (chain), SCRN2 (chain) |
| Programs Called | TBLF03, SGM525, STC731 |

### 3.4 STC867 Subroutine: NEWOPT

| Field | Description |
|---|---|
| Function Name | NEWOPT |
| Description | Repositions the application file on the search criteria, clears the subfile, loads the first page |
| Trigger | Entry, CHGON (*IN02) after successful validation |
| Processing | 1. KAPL3 KLIST = (WAPLVT, WTODTE). 2. KAPL3 SETLL STCAPLL3. 3. Z-ADD 0 RRN; Z-ADD 0 SAVRRN; SETON *IN50; WRITE SCRN1 (SFLCLR); SETOF *IN50/51/55. 4. EXSR LDSFLE. 5. Z-ADD 1 SFSTRT. |
| Files Used | STCAPLL3 (SETLL) |

### 3.5 STC867 Subroutine: LDSFLE

| Field | Description |
|---|---|
| Function Name | LDSFLE |
| Description | Loads one page (13 rows) of application records into the SCRN2 subfile |
| Trigger | NEWOPT, ROLLUP (*IN03) |
| Processing | 1. Z-ADD 13 SCRNSZ; Z-ADD SAVRRN RRN. 2. DO 1 TO SCRNSZ: READER tag: SETOF *IN55; WAPLVT READ STCAPLL3 55 (relative read). N55 DO: 3. Filters: WAPSTS <> *BLANK AND WAPSTS <> SAPSTS -> GOTO READER (skip). WTODTE <> 0 AND SAPSDT ANDGT WTODTE -> GOTO READER (skip records starting after To). WFRDTE <> 0 AND SAPSDT ANDLT WFRDTE -> GOTO ENDAPL (stop: records earlier than From). 4. Row load: YAPPNO = SAPPNO; YAPLVT = SAPLVT; YAPTC# = SAPTC#; teacher name: MOVEL *BLANKS YAPTCN and TCHNAX(44); CHAIN STCMST SAPTC# N96: N96 -> CALL SST508 PARM(STFNAM 12, STLNAM 16, STONAM 16, TCHNAX); MOVEL TCHNAX YAPTCN. 5. Dates: Z-ADD 0 VAPSDT; DAT507 SAPSDT YMD->DMY -> VAPSDT. Z-ADD 0 VAPEDT; DAT507 SAPEDT YMD->DMY -> VAPEDT. 6. YAPSTM = SAPSTM; YAPTHR = SAPTHR; YAPLDH = SAPLDH; YAPSTS = SAPSTS. 7. N51: SETON *IN51 (at least one row exists). ADD 1 RRN; MOVE *BLANK SEL; WRITE SCRN2; GOTO READER. 8. N55 ENDDO (EOF ends page loop). 9. ENDAPL tag: Z-ADD RRN SFSTRT; Z-ADD RRN SAVRRN; ENDSR. |
| Files Used | STCAPLL3 (relative READ), STCMST (chain) |
| Programs Called | SST508, DAT507 |
| Error Codes | None (teacher chain miss leaves name blank) |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Initialisation (mainline) | Defaults, school user resolution, system date, From/To defaults, leave description | SDS USERID | Search defaults, first page | MENUPRF, MENUCTL, DAT508, DAT507, DAT512, DATE06, STCLVT |
| Validation Gate (mainline) | Leave type, status '?', From/To date checks | WAPLVT, WAPSTS, ZFRDTE, ZTODTE | Errors (row 22) or pass | STCLVT, TBLF03, SGM525 |
| Screen Controller (START loop) | Drive SCRN1/SCRN3 display and key routing | Keystrokes, indicators | Routing to subroutines / STC731 | STC867FM |
| Subfile Loader (NEWOPT/LDSFLE) | Position and page application records | WAPLVT, WAPSTS, WFRDTE, WTODTE | SCRN2 rows | STCAPLL3, STCMST, SST508, DAT507 |
| Detail Delegation | Open application detail for 'I' rows | INUSR#, YAPPNO | STC731 call | STC731 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **STC867 initialisation:** defaults WAPLVT='MC', WAPSTS blank with caption "(Blank
   for all)"; CHAIN MENUPRF on the system user ID -> INUSR# (or 0); CHAIN MENUCTL;
   CALL DAT508 + DAT507 for the system date; derive From (first day of next month) and
   To (via DAT512/DATE06/DAT507); CHAIN STCLVT for the default leave description;
   EXSR NEWOPT.
2. **NEWOPT:** SETLL STCAPLL3 on (WAPLVT, WTODTE); clear the subfile (*IN50); EXSR
   LDSFLE; SFSTRT = 1.
3. **LDSFLE:** up to 13 relative reads of STCAPLL3; skip rows with a different status
   (when a status is set), skip rows starting after To, stop at rows starting before
   From; each row loads application number, teacher number/name (STCMST + SST508),
   leave type, hours, day/hour flag, formatted start/end dates, start time, status.
4. **START loop:** WRITE SCRN3; EXFMT SCRN1; clear *IN21+ and ERROR.
   - CF01 (KA): exit (SETON LR, RETRN).
   - Validation: leave type required (ERR,3); '?' in leave type -> TBLF03 fill;
     leave type must exist in STCLVT (ERR,4); '?' in status -> TBLF03 fill; From
     required (ERR,5) and valid DDMMYYYY (ERR,6 via SGM525); To required (ERR,7) and
     valid (ERR,8); To >= From (ERR,9). Any failure re-displays the screen with the
     error on row 22.
   - CHGON (*IN02): EXSR NEWOPT, GOTO START.
   - ROLLUP (*IN03): EXSR LDSFLE, GOTO START.
   - N51 (empty subfile): GOTO START.
   - Otherwise: for each subfile position 1..SAVRRN, CHAIN SCRN2; SEL='I' ->
     CALL STC731 (INUSR#, YAPPNO), clear SEL, UPDAT SCRN2; other non-blank SEL ->
     clear and UPDAT.
5. Repeat until CF01 -> END tag -> SETON LR, RETRN.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[STC867 entry] --> B[Initialisation: defaults, user, dates]
    B --> C[NEWOPT: SETLL STCAPLL3, load page]
    C --> D[EXFMT SCRN1 list]
    D --> E{User action}
    E -->|CF01| F[Exit]
    E -->|field change| G{Validation pass}
    G -->|no| H[Show error row 22]
    H --> D
    G -->|yes| C
    E -->|Roll-Up| I[LDSFLE next page]
    I --> D
    E -->|SEL = I| J[CALL STC731 detail]
    J --> D
    E -->|SEL other| K[Clear selection]
    K --> D
```

---

## 6. Decision Logic

### 6.1 School User Resolution

| Condition | Action |
|---|---|
| CHAIN MENUPRF hit | INUSR# = MENUSR (school user number) |
| CHAIN MENUPRF miss (*IN97) | INUSR# = 0 |

### 6.2 Leave Type Validation

| Condition | Action |
|---|---|
| WAPLVT = *BLANK | ERR,3 "Leave type must be entered."; SETON *IN21; redisplay |
| WAPLVT = '?' | CALL TBLF03 (TBLNAM, TBLVAL); if TBLVAL <> *BLANK fill WAPLVT with TBLVAL |
| CHAIN STCLVT miss (*IN91) | ERR,4 "Leave type is not valid."; SETON *IN21; redisplay |
| CHAIN STCLVT hit | WLVDSC = SLVDSC (description displayed) |

### 6.3 Status Handling

| Condition | Action |
|---|---|
| WAPSTS = '?' | CALL TBLF03 (TBLNAM, TBLVAL); if TBLVAL <> *BLANK fill WAPSTS with TBLVAL |
| WAPSTS <> *BLANK (list read) | Rows with SAPSTS <> WAPSTS are skipped |
| WAPSTS = *BLANK | All statuses shown |
| (Disabled) status value check | ERR,2 block commented out -- not enforced |

### 6.4 Date Validation

| Condition | Action |
|---|---|
| ZFRDTE = 0 | ERR,5 "Date From must be entered."; SETON *IN23; redisplay |
| SGM525 invalid (ERRFDT='Y') on ZFRDTE | ERR,6 "Date From must be in DDMMYYYY format."; SETON *IN23; redisplay |
| ZTODTE = 0 | ERR,7 "Date To must be entered."; SETON *IN24; redisplay |
| SGM525 invalid (ERRFDT='Y') on ZTODTE | ERR,8 "Date To must be in DDMMYYYY format."; SETON *IN24; redisplay |
| WTODTE < WFRDTE (after DMY->YMD conversion) | ERR,9 "Date To must be >= Date From."; SETON *IN23 and *IN24; redisplay |

### 6.5 Row Filtering (LDSFLE)

| Condition | Action |
|---|---|
| WAPSTS <> *BLANK AND WAPSTS <> SAPSTS | Skip record (GOTO READER) |
| WTODTE <> 0 AND SAPSDT ANDGT WTODTE | Skip record (GOTO READER) -- starts after To |
| WFRDTE <> 0 AND SAPSDT ANDLT WFRDTE | GOTO ENDAPL -- stop reading (starts before From) |
| *IN55 (EOF) | End of data |
| 13 rows written | Page complete (DO 1 TO SCRNSZ ends) |

### 6.6 SCRN1 Key Routing

| Condition | Action |
|---|---|
| KA (CF01) | GOTO END -- exit |
| *IN02 (CHGON) | NEWOPT + START |
| *IN03 (ROLLUP) | LDSFLE + START |
| N51 (empty subfile) | START (no selection possible) |
| SEL = 'I' | CALL STC731 (INUSR#, YAPPNO); clear SEL; UPDAT SCRN2 |
| SEL other non-blank | Clear SEL; UPDAT SCRN2 |

---

## 7. State Transitions

| State | Value/Indicator | Trigger | Next State |
|---|---|---|---|
| Initialisation | -- | Program start | First page loaded (NEWOPT) |
| SCRN1 list display | (main loop) | After any action returning to START | Waiting for user input on SCRN1 |
| Subfile has records | *IN51 = 1 | First row written in LDSFLE | Row selection enabled |
| Subfile empty | *IN51 = 0 | No rows written before EOF | Selection disabled; only search/keys active |
| Error display | *IN21-24 | Validation failure | Error on row 22; corresponding field highlighted (RI + PC) |
| Detail view | STC731 | SEL = 'I', Enter | STC731 runs; on return SEL cleared |
| Program exit | *INLR = 1 | CF01 on SCRN1 | RETRN |

---

## 8. Business Rules

| ID | Rule | Source Location | Date |
|---|---|---|---|
| BR-001 | No controller staged; no authentication in the RPG | STC867.RPG (no auth call); no CLP in staged folder | Confirmed from source (menu path Unable to determine from source code) |
| BR-002 | Defaults: WAPLVT='MC', WAPSTS blank (caption TXT,1 "(Blank for all)"), From = first day of next month; To via DAT512/DATE06 | STC867 lines 47-49, 74-128 | Confirmed from source (exact To value Unable to determine from source code -- DAT512 placeholder) |
| BR-003 | School user number from MENUPRF on SDS USERID; 0 on chain miss | STC867 lines 51-53 | Confirmed from source |
| BR-004 | Leave type mandatory (ERR,3) and must exist in STCLVT (ERR,4); description displayed | STC867 lines 130-132, 148-173 | Confirmed from source |
| BR-005 | '?' in leave type or status invokes TBLF03 fill; table name set only in disabled code | STC867 lines 154-165, 185-206 | Confirmed from source (table identity Unable to determine from source code) |
| BR-006 | From/To mandatory, SGM525-valid DDMMYYYY, To >= From (ERR,5-9) | STC867 lines 211-266 | Confirmed from source |
| BR-007 | List positioned by SETLL STCAPLL3 on (WAPLVT, WTODTE) | STC867 lines 324-328 | Confirmed from source (key structure Unable to determine from source code -- PF not staged) |
| BR-008 | Teacher name via CHAIN STCMST + CALL SST508 (STFNAM/STLNAM/STONAM -> 44A); blank on miss | STC867 lines 372-383 | Confirmed from source |
| BR-009 | Dates numeric YYYYMMDD; display DD/MM/YYYY via DAT507 (both directions) | STC867 lines 65-70, 217-221, 244-248, 386-397 | Confirmed from source |
| BR-010 | Subfile page = 13 rows (SCRNSZ=13; DSPF SFLSIZ 14 / SFLPAG 13); ROLLUP loads next page | STC867 line 344; STC867FM lines 38-39 | Confirmed from source |
| BR-011 | SEL='I' calls STC731 with (INUSR#, YAPPNO); SEL cleared after | STC867 lines 296-302 | Confirmed from source |
| BR-012 | Other non-blank SEL codes cleared silently | STC867 lines 304-308 | Confirmed from source |
| BR-013 | Module is read-only: no WRITE/UPDAT/DELET against any data file | STC867 (no such ops on data files) | Confirmed from source |
| BR-014 | Status filter: rows with SAPSTS <> WAPSTS skipped when WAPSTS set; blank = all | STC867 lines 355-358 | Confirmed from source |
| BR-015 | Date range during read: SAPSDT ANDGT WTODTE skipped; SAPSDT ANDLT WFRDTE stops the read | STC867 lines 360-368 | Confirmed from source (stop-early relies on key order -- Unable to determine from source code) |

---

## 9A. Embedded ERD (Business View)

> **Placement note:** this document's legacy skeleton (built before the S401-S450
> batch standard) places User Stories in Appendix E; per the batch standard this
> embedded ERD content is section 9A and is placed here, after Business Rules.
>
> **Module:** Leave Application Enquiry By LeaveType (STC867; no controller staged)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** STC867FM, MENUCTL, MENUPRF, STCAPLL3, STCLVT, STCMST
> **Document Standard:** Business View v2 -- entity names show business terms
> Full standalone copy: STC867-ERD.md (this section embeds its full content).

> **Note on physical file definitions:** No PF source definitions were staged for
> STCAPLL3, STCMST, or STCLVT (MENUPRF is staged in _SUBPROGRAMS). Field lists and types
> below are derived from the staged RPG usage (field lengths/decimals from PARM specs)
> and the staged display file labels.

### 9A.1 Entity Overview

Five database files (plus the display file) are accessed by the STC867 module. The
central entity is the **Leave Application** record, accessed through the keyed view
STCAPLL3. All access is read-only.

| Entity (Business Name) | Physical File | Library | Role |
|---|---|---|---|
| Leave Application (STCAPLL3) | STCAPLL3 | SCSRC | Central -- SETLL + relative READ for the list |
| Teacher Master (STCMST) | STCMST | SCSRC | Teacher name parts for list rows |
| Leave Type (STCLVT) | STCLVT | SCSRC | Leave type validation and description |
| Menu User Preference (MENUPRF) | MENUPRF | SCSRC | School user number per system user |
| System Control (MENUCTL) | MENUCTL | CTLSRC | Screen header/footer text |

### 9A.2 Figure 4 -- Core Structure: Leave Application Enquiry

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        numeric ApplicationNumber PK
        string LeaveType FK
        numeric TeacherNumber FK
        string ApplicationStatus
        numeric StartDate
        numeric EndDate
        numeric StartTime
        numeric Hours
        string DayHourFlag
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string LastName
        string OtherNames
    }
    LEAVE_TYPE {
        string LeaveTypeCode PK
        string LeaveDescription
    }
    MENU_USER_PREFERENCE {
        string SystemUserID PK
        numeric SchoolUserNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TEACHER_MASTER ||--o{ LEAVE_APPLICATION : "raises applications"
    LEAVE_APPLICATION }o--|| LEAVE_TYPE : "classified by leave type"
    MENU_USER_PREFERENCE ||--o{ LEAVE_APPLICATION : "viewed by user"
    SYSTEM_CONTROL ||--o{ LEAVE_APPLICATION : "screen control text for"
```

> **Rendering note:** The "viewed by user" relationship is logical only: the preference
> record supplies the school user number passed to the detail program; no physical link
> exists. System Control is a start-up/header lookup and is not meaningfully related to
> the transactional entities.

### 9A.3 Entity Definitions

Each table shows the business field name, the physical file field name, data type, key
designation, and a note. Types are derived from the staged RPG usage; PF definitions
were not staged where noted.

#### 9A.3.1 Leave Application (STCAPLL3)

**Purpose:** One record per teacher leave application. The central data store for this
module; accessed via keyed view 3; read-only here.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SAPPNO | Numeric 8,0 | PK (inferred) | Passed to detail program STC731 |
| Leave Type | SAPLVT | Character 2 | Key part 1 (inferred) | SETLL first key field |
| Application Start Date | SAPSDT | Numeric 8,0 | Key (inferred) | SETLL second key element is the To date; date range filter |
| Application Status | SAPSTS | Character 1 | -- | Status filter |
| Teacher Number | SAPTC# | Numeric 5,0 | FK | Chain key to STCMST |
| Application End Date | SAPEDT | Numeric 8,0 | -- | YYYYMMDD; displayed DMY |
| Start Time | SAPSTM | Numeric 4,0 | -- | HHMM |
| Hours | SAPTHR | Numeric 3,0 | -- | Display on list |
| Day/Hour Flag | SAPLDH | Character 1 | -- | Display on list |

**Key design facts:**
- SETLL is performed with key list KAPL3 = (WAPLVT leave type, WTODTE To date)
- The exact key definition of STCAPLL3 is Unable to determine from source code (PF
  source not staged); the fields above are those referenced in the staged RPG
- The read stops early when a record's start date is before the From date, which relies
  on start-date order within the leave type in the key

#### 9A.3.2 Teacher Master (STCMST)

**Purpose:** Teacher reference data. Provides the name parts assembled into the display
name by SST508. Read-only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | SAPTC# chain on STCMST | Numeric 5,0 | PK | Chain key per row |
| First Name | STFNAM | Character 12 | -- | SST508 input |
| Last Name | STLNAM | Character 16 | -- | SST508 input |
| Other Names | STONAM | Character 16 | -- | SST508 input |

#### 9A.3.3 Leave Type (STCLVT)

**Purpose:** Leave type register with descriptions. Chained at start-up and after each
search to validate the leave type and display its description.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Leave Type Code | (key) | Character 2 | PK | Chain key (inferred) |
| Leave Description | SLVDSC | Character 35 | -- | Displayed on SCRN1 row 3 |

#### 9A.3.4 Menu User Preference (MENUPRF)

**Purpose:** Stores the school user number per system user. Chained at start-up on the
system user ID (SDS USERID); the resulting school user number is passed to the detail
program.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System User ID | (key) | Character (SDS USERID) | PK | Chain key |
| School User Number | MENUSR | Numeric 5,0 | -- | Zero when no record (chain miss 97) |

#### 9A.3.5 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Chained on 1 at start-up. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header of SCRN1 |
| Screen Title | CTLSCR | Character 78 | Footer of SCRN3 |

### 9A.4 Relationship Descriptions

All relationships are **application-enforced only**. There are no database-level foreign
key constraints visible from staged source.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Leave Application | Teacher Master | STCAPLL3 -> STCMST | Many-to-one | Confirmed | SAPTC# references the teacher master; STC867 chains the teacher master per row and assembles the name via SST508. |
| R-002 | Leave Application | Leave Type | STCAPLL3 -> STCLVT | Many-to-one | Confirmed | SAPLVT references the leave type code; STC867 chains STCLVT to validate the entered leave type and display SLVDSC. |
| R-003 | Menu User Preference | (viewing user context) | MENUPRF -> (STC731 call parameter) | One-to-one (logical) | Confirmed | MENUSR resolved from the system user ID and passed to STC731 for each 'I' selection; no physical link to STCAPLL3. |
| R-004 | Leave Application | System Control | STCAPLL3 -> MENUCTL | Many-to-one, read-only | Confirmed | SCRN1/SCRN3 display CTLCTR and CTLSCR from MENUCTL. Read at program start; no writes. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Keyed-view access pattern | STC867 uses STCAPLL3 (keyed view 3 of the leave application file) with SETLL on (leave type, To date) followed by relative reads; the base file is not opened directly in this program. |
| Key structure inferred | PF source for STCAPLL3 not staged; KAPL3 = (WAPLVT, WTODTE) and the stop-early read on From date are the only evidence of key composition. |
| Read-only module | No write, update, or delete operations exist in STC867; all relationships are consumed for display only. |
| Dates as plain numeric | Application dates are YYYYMMDD (8-digit) numerics; search dates are entered DMY and converted to YMD before use. Display conversion via DAT507. |
| Utility-heavy date defaults | The From/To defaults chain five utility calls (DAT508, DAT507, DAT512, DATE06, DAT507); DAT512's staged source is a placeholder. |
| Detail delegation | The module holds no detail screen; 'I' selections delegate to STC731 with the school user number and application number. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| No staged PF definitions | STCAPLL3, STCMST, STCLVT have no staged source; field names/types are derived from RPG and DSPF usage only. Exact key definitions and additional fields are Unknown. | Migration planning needs the real file definitions |
| Detail program not staged | STC731 was not staged; the detail screens and their rules are undocumented in this set. | Functional gap in the documentation set |
| DAT512 placeholder | The staged DAT512 member is a placeholder; the To-date default cannot be precisely traced. | Default behaviour needs live-system verification |
| No FK constraints at database level | All referential integrity is application-enforced and, in this module, only consumed read-only. | Integration risk in full system context |
| Controller not staged | The CL controller (if any) is absent; menu path and access control are undocumented. | Security/migration planning gap |

---

## 9. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Leave type not blank | WAPLVT = *BLANK | ERR,3 "Leave type must be entered."; *IN21 (RI + PC on field) |
| V-002 | Leave type exists in STCLVT | CHAIN STCLVT miss | ERR,4 "Leave type is not valid."; *IN21 |
| V-003 (disabled) | Status value allowed | (commented-out block) | ERR,2 "Status input is not VALID, try again !" -- not enforced in current source |
| V-004 | From date entered | ZFRDTE = 0 | ERR,5 "Date From must be entered."; *IN23 |
| V-005 | From date valid DDMMYYYY | SGM525 returns ERRFDT='Y' | ERR,6 "Date From must be in DDMMYYYY format."; *IN23 |
| V-006 | To date entered | ZTODTE = 0 | ERR,7 "Date To must be entered."; *IN24 |
| V-007 | To date valid DDMMYYYY | SGM525 returns ERRFDT='Y' | ERR,8 "Date To must be in DDMMYYYY format."; *IN24 |
| V-008 | To >= From | WTODTE < WFRDTE (YMD numeric) | ERR,9 "Date To must be >= Date From."; *IN23 + *IN24 |

---

## 10. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Leave Application | One teacher leave application | SAPPNO, SAPLVT, SAPTC#, SAPSTS, SAPSDT, SAPEDT, SAPSTM, SAPTHR, SAPLDH | STCAPLL3 | SETLL positioning, filtered relative reads |
| Teacher Master | Teacher reference data | STENUM (chain key), STFNAM, STLNAM, STONAM | STCMST | Name assembly via SST508 |
| Leave Type | Leave type register | (key), SLVDSC | STCLVT | Validation + description |
| Menu User Preference | School user per system user | (key), MENUSR | MENUPRF | INUSR# resolution at start-up |
| System Control | Screen header/footer | CTLCTR, CTLSCR | MENUCTL | Screen display |

---

## 11. Database Analysis

Field details for the data files are derived from RPG usage (PF sources not staged);
types reflect the RPG PARM/result-length evidence and are marked (inferred) where the
definition itself was unavailable.

### 11.1 STCAPLL3 -- Leave Application (keyed view 3)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SAPPNO | Numeric 8,0 | PK (inferred) | Display EDTCDE(4); passed to STC731 |
| Leave Type | SAPLVT | Character 2 | Key part (inferred) | KAPL3 first key field (WAPLVT) |
| Application Start Date | SAPSDT | Numeric 8,0 | Key (inferred) | KAPL3 second key element is WTODTE (To date) |
| Application Status | SAPSTS | Character 1 | -- | Filter |
| Teacher Number | SAPTC# | Numeric 5,0 | FK | Chain key to STCMST |
| Application End Date | SAPEDT | Numeric 8,0 | -- | YYYYMMDD |
| Start Time | SAPSTM | Numeric 4,0 | -- | HHMM |
| Hours | SAPTHR | Numeric 3,0 | -- | Display EDTCDE(3) |
| Day/Hour Flag | SAPLDH | Character 1 | -- | Display |

### 11.2 STCMST -- Teacher Master

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (chain key) | Numeric 5,0 | PK | Chained per row on SAPTC# |
| First Name | STFNAM | Character 12 | -- | SST508 input |
| Last Name | STLNAM | Character 16 | -- | SST508 input |
| Other Names | STONAM | Character 16 | -- | SST508 input |

### 11.3 STCLVT -- Leave Type

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Leave Type Code | (key) | Character 2 | PK | Chain key (inferred) |
| Leave Description | SLVDSC | Character 35 | -- | Displayed on SCRN1 row 3 |

### 11.4 ERD Diagram

```mermaid
erDiagram
    LeaveApplication_STCAPLL3 {
        num ApplicationNumber PK
        char LeaveType FK
        num TeacherNumber FK
        char ApplicationStatus
        num StartDate
        num EndDate
    }
    TeacherMaster_STCMST {
        num TeacherNumber PK
        char NameParts
    }
    LeaveType_STCLVT {
        char LeaveTypeCode PK
        char LeaveDescription
    }
    MenuUserPreference_MENUPRF {
        char SystemUserID PK
        num SchoolUserNumber
    }
    TeacherMaster_STCMST ||--o{ LeaveApplication_STCAPLL3 : "raises applications"
    LeaveApplication_STCAPLL3 }o--|| LeaveType_STCLVT : "leave type"
```

(See STC867-ERD.md for the full entity definitions and the MENUCTL relationship.)

### 11.5 Other Files

| File | Access | Notes |
|---|---|---|
| MENUPRF | CHAIN (key = SDS USERID) | MENUSR (5,0); 0 on miss |
| MENUCTL | CHAIN key 1, CLOSE | CTLCTR, CTLSCR |

---

## 12. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Entry | SDS USERID | CHAIN MENUPRF | INUSR# (school user number or 0) |
| System date | -- | DAT508, DAT507 | SCDATE, CURDTE |
| Default dates | CURDTE, WYM6 | DAT512, DATE06, DAT507 | ZFRDTE (From display), ZTODTE (To display) |
| Leave description | WAPLVT | CHAIN STCLVT | WLVDSC |
| List load | WAPLVT, WAPSTS, WFRDTE, WTODTE | SETLL STCAPLL3, filtered READ loop, STCMST chain, SST508, DAT507 | SCRN2 subfile rows (13/page) |
| Row selection | SEL on SCRN2 | CHAIN SCRN2 positions 1..SAVRRN; I -> STC731; other -> clear | Detail call or cleared row |

---

## 13. User Interface Analysis

### 13.1 SCRN1 -- Search and List Control (SFLCTL, SCRN2)

**Screen identifier:** 'STC867' (row 1, column 2, WHITE)
**Title:** 'Leave Application Enquiry By Leave- Type' (row 2, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3; CHGINPDFT(CS), MSGLOC(24). Subfile:
SFLSIZ(0014), SFLPAG(0013), SFLRCDNBR = SFSTRT, SFLCLR on *IN50, SFLDSP on N50/51,
SFLDSPCTL on N50, OVERLAY, BLINK.

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 2 | 'STC867' | Literal | WHITE |
| 1 | 18 | CTLCTR | Output | System name, RI, WHITE |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8,0) | Output | EDTWRD('  /  /    '), YELLOW, HI |
| 2 | 18 | 'Leave Application Enquiry By Leave- Type' | Literal | RI, WHITE |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | YELLOW, HI |
| 3 | 2 | 'Leave Type...:' | Literal | WHITE |
| 3 | 17 | WAPLVT (2A) | B | UL, TRQ; *IN21: RI + PC |
| 3 | 20 | '?' | Literal | BLUE (prompt) |
| 3 | 23 | WLVDSC (35A) | Output | Leave description, YELLOW |
| 4 | 2 | 'Leave Status.:' | Literal | WHITE |
| 4 | 17 | WAPSTS (1A) | B | UL, BLUE; *IN22: RI + PC |
| 4 | 20 | '?' | Literal | BLUE (prompt) |
| 4 | 23 | WAPSTT (35A) | Output | Status caption, WHITE |
| 6 | 2 | 'Application Start Date :' | Literal | WHITE |
| 6 | 27 | ZFRDTE (8,0) | B | EDTWRD('  /  /    '), UL, TRQ; *IN23: RI + PC |
| 6 | 38 | 'To' | Literal | WHITE |
| 6 | 41 | ZTODTE (8,0) | B | EDTWRD('  /  /    '), UL, TRQ; *IN24: RI + PC |
| 7-8 | 2 | Subfile column headings ('Sel App# <-- Teacher#/Name ------>Type Hr/Day Str Date End Date- Time Sts') | Literal | UL, WHITE |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Exit program |
| ROLLUP | *IN03 (enabled N55) | Load next page (LDSFLE) |
| CHGON | *IN02 | Re-validate + re-query list (NEWOPT) |

### 13.2 SCRN2 -- Application Subfile (SFL)

KEEP. One record per application; rows start at row 9 (13 page rows, rows 9-21).

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 9+ | 2 | SEL (1A) | B | CHECK(ER); *IN21: PC + RI; N14: TRQ / 14: BLU; 'I' = view detail |
| 9+ | 4 | YAPPNO (8,0) | O | EDTCDE(4), BLUE |
| 9+ | 13 | YAPTC# (5,0) | O | EDTCDE(4) |
| 9+ | 19 | YAPTCN (23A) | O | Teacher name, WHITE |
| 9+ | 43 | YAPLVT (2A) | O | YELLOW |
| 9+ | 46 | YAPTHR (3,0) | O | EDTCDE(3), PINK (hours) |
| 9+ | 50 | YAPLDH (1A) | O | BLUE (day/hour flag) |
| 9+ | 52 | VAPSDT (8,0) | O | EDTWRD('  /  /    '), GREEN (start date) |
| 9+ | 63 | VAPEDT (8,0) | O | EDTWRD('  /  /    ') (end date) |
| 9+ | 74 | YAPSTM (4,0) | O | EDTWRD('  :  '), RED (start time) |
| 9+ | 80 | YAPSTS (1A) | O | PINK (status) |

### 13.3 SCRN3 -- Footer (KEEP)

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 22 | 11 | ERROR (60A) | Output | RED (shared error area) |
| 23 | 2 | CTLSCR | Output | Footer from MENUCTL, WHITE |
| 24 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 24 | 34 | 'I = View Detail' | Literal | RED |
| 24 | 63 | 'Roll Keys to Page' | Literal | GREEN |

#### Key Indicators (STC867)

| Indicator | Meaning |
|---|---|
| *IN02 | CHGON on SCRN1 |
| *IN03 | ROLLUP on SCRN1 |
| *IN14 | (DSPF) alternate row colour for SEL |
| *IN21 | Leave type error highlight (RI + PC on WAPLVT; PC + RI on SEL) |
| *IN22 | (disabled) Status error highlight |
| *IN23 | From date error highlight |
| *IN24 | To date error highlight |
| *IN50 | SFLCLR / new subfile |
| *IN51 | Subfile has at least one row |
| *IN55 | EOF on STCAPLL3 read; enables ROLLUP |
| *IN91 | CHAIN STCLVT not found |
| *IN96 | CHAIN STCMST not found (name left blank) |
| *IN97 | CHAIN MENUPRF not found (INUSR# = 0) |
| *IN98 | CHAIN SCRN2 position not found |
| *IN99 | CHAIN MENUCTL not found |
| *INLR | Program exit |
| KA | CF01 |

---

## 14. Reports

No printer file reports identified. (The DSPF declares PRINT for SCRN1 but no printer
file is defined in the staged source.)

---

## 15. External Interfaces

### 15.1 Program Calls

| Program | Called By | Purpose | Available |
|---|---|---|---|
| STC731 | STC867 (SEL='I') | Leave application detail | Not found (source not staged) |
| SST508 | STC867 (list row load) | Assemble teacher display name from name parts | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT507 | STC867 | Date format conversion YMD<->DMY | Available (BIBASSRC/CTLSRC) |
| DAT508 | STC867 (startup) | System date with century | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT512 | STC867 (startup, To default) | 6/8-digit date century conversion | External dependency -- staged member is a placeholder; implementation not available |
| DATE06 | STC867 (startup, To default) | Date difference calculation | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| SGM525 | STC867 (validation) | Date format validity check | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| TBLF03 | STC867 ('?' prompts) | Reference table value lookup | Available (BIBASSRC/MMSRC) |
| TBLF04 | (disabled code only) | Reference table lookup via C-spec PLIST | Available (BIBASSRC/MMSRC) |

### 15.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC867FM | STC867 | Main display file (SCRN1 subfile control, SCRN2 rows, SCRN3 footer) |

### 15.3 Printer Files

None identified.

---

## 16. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Please select by 'I' the record !" | Defined in the ERR array; no active code path references it | SCRN3 row 22 (shared area) -- not reachable |
| ERR,2 | "Status input is not VALID, try again !" | Disabled (commented-out) status validation | SCRN3 row 22 -- not reachable in current source |
| ERR,3 | "Leave type must be entered." | WAPLVT blank | SCRN3 row 22 (red); *IN21 |
| ERR,4 | "Leave type is not valid." | CHAIN STCLVT miss | SCRN3 row 22; *IN21 |
| ERR,5 | "Date From must be entered." | ZFRDTE = 0 | SCRN3 row 22; *IN23 |
| ERR,6 | "Date From must be in DDMMYYYY format." | SGM525 invalid | SCRN3 row 22; *IN23 |
| ERR,7 | "Date To must be entered." | ZTODTE = 0 | SCRN3 row 22; *IN24 |
| ERR,8 | "Date To must be in DDMMYYYY format." | SGM525 invalid | SCRN3 row 22; *IN24 |
| ERR,9 | "Date To must be >= Date From." | WTODTE < WFRDTE | SCRN3 row 22; *IN23 + *IN24 |

Messages are stored in the compile-time ERR array (20 elements x 70 chars); element 1
holds two texts (the second, "Please select by 'I' the record !", is unreferenced).

---

## 17. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | No controller staged; no authentication in the RPG | Access control (if any) is outside the staged source -- Unable to determine from source code |
| Access level | Not checked in staged source | -- |
| Record locking | None for update | Read-only module; SETLL/READ/CHAIN only |
| Data protection | Read-only access to all data files | No write/update/delete statements on data files |

---

## 18. Program Call Hierarchy

### Call Hierarchy Diagram

```mermaid
flowchart TD
    MENU[Menu] --> RPG[STC867]
    RPG --> S731[STC731 application detail]
    RPG --> S508[SST508 name assembly]
    RPG --> D507[DAT507 date format]
    RPG --> D508[DAT508 system date]
    RPG --> D512[DAT512 date conversion]
    RPG --> D006[DATE06 date difference]
    RPG --> S525[SGM525 date validation]
    RPG --> T003[TBLF03 table lookup]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC867 | STC731 | Leave application detail | SEL='I' on SCRN2 row |
| STC867 | SST508 | Teacher display name assembly | List row load (on STCMST chain miss path) |
| STC867 | DAT507 | Date format conversion | Startup; validation; list date formatting |
| STC867 | DAT508 | System date with century | Startup |
| STC867 | DAT512 | Date conversion for To default | Startup |
| STC867 | DATE06 | Date difference for To default | Startup |
| STC867 | SGM525 | Date validity check | From/To validation |
| STC867 | TBLF03 | Reference table lookup | '?' in leave type or status |

Note: no CL controller call level exists in the staged source (controller not supplied).

---

## 19. Component Dependency Diagram

```mermaid
graph LR
    RPG[STC867] --> DSPF[STC867FM]
    RPG --> APL[STCAPLL3]
    RPG --> LU[STCLVT]
    RPG --> TM[STCMST]
    RPG --> UPR[MENUPRF]
    RPG --> MC[MENUCTL]
    RPG --> P1[STC731]
    RPG --> P2[SST508]
    RPG --> P3[DAT507 / DAT508]
    RPG --> P4[DAT512 / DATE06]
    RPG --> P5[SGM525]
    RPG --> P6[TBLF03 / TBLF04]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC867 | RPG OPM | Main program | Available (staged) |
| STC867FM | DSPF | Display file | Available (staged) |
| STCAPLL3 | LFile | Leave application keyed view 3 | Not found (source not staged) |
| STCMST | PF | Teacher master | Not found (source not staged) |
| STCLVT | PF | Leave type register | Not found (source not staged) |
| MENUPRF | PF | Menu/user preference | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| MENUCTL | PF | System control | Available (BIBASSRC/CTLSRC) |
| STC731 | RPG OPM | Application detail | Not found (source not staged) |
| SST508 | RPG OPM | Name assembly | Available (staged) |
| DAT507 | RPG OPM | Date conversion | Available (BIBASSRC/CTLSRC) |
| DAT508 | RPG OPM | System date | Available (staged) |
| DAT512 | RPG OPM | Date century conversion | External dependency -- staged member is a placeholder |
| DATE06 | RPG OPM | Date difference | Available (staged) |
| SGM525 | RPG OPM | Date validation | Available (staged) |
| TBLF03 | RPG OPM | Reference table lookup | Available (BIBASSRC/MMSRC) |
| TBLF04 | RPG OPM | Reference table lookup (disabled ref) | Available (BIBASSRC/MMSRC) |

---

## 20. Logical Architecture

**Tier 1 -- Controller (CLP):** Not staged. The menu path and any authentication are
Unable to determine from source code.

**Tier 2 -- Enquiry Program (OPM RPG):** STC867 contains all logic: initialisation and
default derivation, validation, subfile loading (NEWOPT/LDSFLE), key routing, and detail
delegation to STC731. Two subroutines (NEWOPT, LDSFLE) structure the program; there are
no procedures or modules.

**Supporting Programs:** STC731 (application detail, not staged), SST508 (name
assembly).

**Shared Utilities:** DAT507/DAT508 (CTLSRC/staged), DAT512 (placeholder), DATE06 and
SGM525 (staged), TBLF03 (MMSRC; TBLF04 PLIST defined for disabled code).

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
| Total RPG source lines | 430 |
| Subroutines | 2 (NEWOPT, LDSFLE) |
| External program calls | 8 active (STC731, SST508, DAT507, DAT508, DAT512, DATE06, SGM525, TBLF03); 1 in disabled code (TBLF04) |
| Files accessed | 6 (STC867FM, MENUCTL, MENUPRF, STCAPLL3, STCLVT, STCMST) |
| Indicators used | *IN02, *IN03, *IN14 (DSPF), *IN21, *IN22 (disabled), *IN23, *IN24, *IN50, *IN51, *IN55, *IN91, *IN96, *IN97, *IN98, *IN99, *INLR, KA |
| Error messages | 9 (ERR,1 second text and ERR,2 unreachable) |
| Screen formats | 3 (SCRN1 SFLCTL, SCRN2 SFL, SCRN3) |

### 22.2 Notable Patterns

| Pattern | Detail |
|---|---|
| '?' prompt lookup | Entering '?' in leave type or status calls TBLF03 with TBLNAM/TBLVAL; the table-name MOVELs ('SAPLVT'/'SAPSTS') are commented out, so the effective table name is Unable to determine from source code |
| Header/title mismatch | RPG header says "Teacher Adjustment Batch Enquiry"; screen title is "Leave Application Enquiry By Leave Type". The screen title and menu text are treated as authoritative |
| Disabled status validation | The status value check (ERR,2, *IN22) is fully commented out; any status character passes the program (BR-014 then filters by file contents) |
| Multi-utility date defaults | From/To defaults chain DAT508/DAT507/DAT512/DATE06/DAT507; an intermediate month-13 representation is normalised by the utilities; DAT512 is a staged placeholder |
| Stop-early range read | The read stops (GOTO ENDAPL) when a record starts before From; relies on start-date order within the leave type in the STCAPLL3 key |
| Detail delegation | No local detail screen; STC731 receives the school user number and application number |

### 22.3 Missing Documentation

| Item | Status |
|---|---|
| Controller CL for STC867 | Not staged -- entry path and access gate Unable to determine from source code |
| PF definition for STCAPLL3 | Not found (source not staged) -- key structure inferred from KAPL3 and usage |
| PF definitions for STCMST/STCLVT | Not found (source not staged) |
| STC731 (detail program) | Not found (source not staged) |
| DAT512 implementation | Staged member is a placeholder -- Unable to determine from source code |
| TBLF03 table used by '?' prompts | Table name set only in disabled code -- Unable to determine from source code |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| STCAPLL3 | Leave application keyed view 3 | Not found (source not staged) |
| STCMST | Teacher master | Not found (source not staged) |
| STCLVT | Leave type register | Not found (source not staged) |
| MENUPRF | Menu/user preference | Available (staged in _SUBPROGRAMS) |
| MENUCTL | System control | Available (BIBASSRC/CTLSRC) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| STC731 | Application detail | Not found (source not staged) |
| SST508 | Name assembly | Available (staged) |
| DAT507 | Date conversion | Available (BIBASSRC/CTLSRC) |
| DAT508 | System date | Available (staged) |
| DAT512 | Date century conversion | External dependency -- staged member is a placeholder |
| DATE06 | Date difference | Available (staged) |
| SGM525 | Date validation | Available (staged) |
| TBLF03 | Reference table lookup | Available (BIBASSRC/MMSRC) |
| TBLF04 | Reference table lookup (disabled ref) | Available (BIBASSRC/MMSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC867FM | Available (staged) |

### A.4 Printer Files

None identified.

### A.5 Copybooks/Members

None identified.

### A.6 Summary

| Category | Count |
|---|---|
| Database files | 5 |
| External programs | 9 (8 active + 1 disabled ref) |
| Display files | 1 |
| Printer files | 0 |
| Copybooks | 0 |

---

## Appendix B: Source Code Index

| Member | Type | Lines |
|---|---|---|
| (no CLP staged) | CLP | -- |
| STC867 | RPG OPM | 430 |
| STC867FM | DDS DSPF | 126 |

Full source listing is not embedded -- the staged source in
01_SOURCE_FILE\STC867_Leave_Application_Enquiry_By_LeaveType\ is authoritative.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source in 01_SOURCE_FILE\STC867_Leave_Application_Enquiry_By_LeaveType\ |

---

## Appendix D: Program Call Matrix

### D.1 STC867

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | DAT508 | -- | System date with century (SCDATE) |
| 2 | DAT507 | SCDATE DMY->YMD | CURDTE system date |
| 3 | DAT512 | WYMD6, WDATE8, century | 6-digit YM for To default |
| 4 | DATE06 | WYMD6, DIFMM=0, DIFDD=1, YMD | To default date subtraction |
| 5 | DAT512 | century=1, OTDAT6 | WTODTE 8-digit To default |
| 6 | DAT507 | WTODTE / WFRDTE YMD->DMY | ZTODTE / ZFRDTE display defaults |
| 7 | TBLF03 | TBLNAM, TBLVAL | '?' leave type / status fill |
| 8 | SGM525 | ZFRDTE / ZTODTE | Date validity (ERRFDT) |
| 9 | SST508 | STFNAM 12, STLNAM 16, STONAM 16, TCHNAX 44A | Teacher display name |
| 10 | STC731 | INUSR#, YAPPNO | Application detail ('I' selection) |

### D.2 Summary Statistics

| Metric | Value |
|---|---|
| Total active calls from STC867 | 8 distinct programs (multiple call sites) |
| Unique called programs (whole family) | 8 |

### D.3 Unique Called Programs

STC731, SST508, DAT507, DAT508, DAT512, DATE06, SGM525, TBLF03 (+ disabled: TBLF04)

---

## Appendix E: User Stories and Business Rules (Business View)

### E.1 User Stories Inventory

| ID | Title | Role | Priority | Confidence | Status |
|---|---|---|---|---|---|
| US-001 | Access the Leave Application Enquiry | Music School Administration staff | P0 | High | Delivered (current behaviour) |
| US-002 | Search Leave Applications by Leave Type | Music School Administration staff | P0 | High | Delivered |
| US-003 | Filter by Application Status and Start Date Range | Music School Administration staff | P1 | High | Delivered |
| US-004 | Use the '?' Prompts to Fill Leave Type or Status | Music School Administration staff | P2 | Medium | Delivered (table identity unclear) |
| US-005 | Page Through the Application List | Music School Administration staff | P1 | High | Delivered |
| US-006 | View Application Detail | Music School Administration staff | P0 | High | Delivered (STC731 not staged) |

### E.2 User Stories Detail

**US-001 -- Access the module.** As a Music School Administration staff user I want to
open the enquiry from the menu so that I can look up leave applications. Acceptance:
screen opens with default leave type 'MC', blank status captioned "(Blank for all)",
system-date-derived From/To; Cmd01 exits. Business Rules Covered: BR-001, BR-002.
Priority P0; Confidence High.

**US-002 -- Search by leave type.** As a staff user I want to enter a leave type and see
all applications of that type listed so that I can review them. Acceptance: blank leave
type rejected (ERR,3); unknown leave type rejected (ERR,4); valid type lists rows with
application number, teacher number/name, type, hours, flag, dates, time, status;
description shown. Business Rules Covered: BR-004, BR-007, BR-008. Priority P0;
Confidence High.

**US-003 -- Filter by status and date range.** As a staff user I want to restrict the
list to a status and a start date range so that I only see what I need. Acceptance:
blank status = all; status value not validated (disabled); From/To mandatory, valid
DDMMYYYY, To >= From; only in-range applications shown. Business Rules Covered: BR-006,
BR-014, BR-015. Priority P1; Confidence High.

**US-004 -- '?' prompts.** As a staff user I want to use the '?' prompts so that values
are filled from reference tables. Acceptance: '?' in leave type or status triggers the
TBLF03 fill; exact table Unable to determine from source code. Business Rules Covered:
BR-005. Priority P2; Confidence Medium.

**US-005 -- Page the list.** As a staff user I want to page forward so that I can review
all matching applications. Acceptance: 13 rows per page; Roll-Up loads the next page;
no rows and no selection when no match. Business Rules Covered: BR-010. Priority P1;
Confidence High.

**US-006 -- View detail.** As a staff user I want to mark a row with I and open the full
application detail. Acceptance: STC731 opens with school user number and application
number; I cleared on return; other codes silently cleared; unmapped user passes zero.
Business Rules Covered: BR-011, BR-012, BR-003. Priority P0; Confidence High (detail
program behaviour outside staged source).

### E.3 Business Rules Catalog

| ID | Rule (business language) | Category | Priority | Testable |
|---|---|---|---|---|
| BR-001 | No controller supplied; no authentication in the staged program | Security | P0 | Partial (controller not staged) |
| BR-002 | Defaults: leave type 'MC', blank status, From = first day of next month | Defaults | P1 | Partial (To value data/utility dependent) |
| BR-003 | School user number resolved from the user preference register; zero if absent | Lookup | P1 | Yes |
| BR-004 | Leave type is mandatory and must exist in the leave type master | Validation | P0 | Yes |
| BR-005 | '?' prompts fill leave type/status from reference tables | UI | P2 | Partial (table identity unclear) |
| BR-006 | From/To dates mandatory, well-formed, and ordered | Validation | P0 | Yes |
| BR-007 | List positioned on the leave type (with To date as second key element) | Query | P0 | Yes |
| BR-008 | Teacher name assembled from teacher master name parts | Display | P1 | Yes |
| BR-009 | Dates stored YYYYMMDD numeric, displayed DD/MM/YYYY | Data format | P1 | Yes |
| BR-010 | Subfile pages of 13 rows; Roll-Up loads next page | UI | P1 | Yes |
| BR-011 | 'I' selection opens the application detail program with user + application number | Interface | P0 | Yes |
| BR-012 | Other selection codes are silently cleared | UI | P2 | Yes |
| BR-013 | Module is strictly read-only | Data integrity | P0 | Yes |
| BR-014 | Status filter applied during read; blank means all statuses | Query | P1 | Yes |
| BR-015 | Date range applied during read; read stops before the From date | Query | P0 | Yes |

Full business-view documents: STC867-Business-Rules-Wiki.md and
STC867-User-Stories.md in the same folder.

---

*End of STC867 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC867_Leave_Application_Enquiry_By_LeaveType\ (controller CL not supplied)*
