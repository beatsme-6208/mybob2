# STC730 -- Teacher Leave Application Enquiry
## Functional Specification and Logical Design Document

> **Area:** 1 -- Music School Administration | **Module:** Teacher Leave Application Enquiry
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400 (JDA)
> **Generated:** December 2026

---

## Diagram Files

All figures are embedded as inline Mermaid blocks in the sections noted below. Each block
is "Embedded Mermaid block below -- renderable separately". No image files are referenced.

| Figure | Diagram | Section | Description |
|---|---|---|---|
| Figure 1 | Process flow | 5.2 | STC730 main process flow |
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

STC730CL/STC730 is the Teacher Leave Application Enquiry module for the Yamaha Music
(Asia) AS/400 (JDA) School Administration System. It provides read-only enquiry of the
STCAPLL2 teacher leave application file (keyed view 2): a subfile list of a teacher's
leave applications, filterable by application status, by application start date (one
sided, From only), and by leave type. For the selected teacher the screen also shows the
teacher's assembled name, quit date, and the current leave balance in hours for the two
balance types (HL and MC) summed over entitlement records valid at the current
year-month. Marking a list row with I hands off to the leave application detail program
STC731 with the school user number and the application number.

The module has a dual entry mode: from the menu (controller passes sentinel teacher
number 0) the teacher field is blank, editable, and underlined; when called directly by
another program with a real teacher number, the field is locked (protected/red) and the
module is pre-scoped -- name, quit date, first list page, and balances are loaded before
the first display. Unlike some sibling modules, STC730CL performs the standard SGM580
School-user authentication (minimum level 1) before the module is started, and passes
the resolved school user number into the RPG program. The status value validation (and
its error message ERR,2) is disabled in the current build; all other error paths are
live.

Note: the RPG header comment describes the program as "Display Teacher Medical Leave
Records Deatail for enquiry purpose"; the screen title ('Teacher Leave Application
Enqui-ry') and the menu text are treated as authoritative for naming.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC730CL | CLP | 29 | BIBASSRC/SCSRC | CL controller -- SGM580 auth, resolves school user, launches STC730 |
| STC730 | RPG OPM | 439 | BIBASSRC/SCSRC | Main enquiry program (search, subfile list, balances, detail hand-off) |
| STC730FM | DDS DSPF | 143 | BIBASSRC/SCSRC | Display file (SCRN1/SCRN2 subfile, SCRN3 footer) |

### 1.2 Scope

This document covers the STC730 family (controller, RPG, display file) and its call
tree: SGM580 (authentication), DAT507/DAT508 (date utilities), SGM525 (date
validation), SST508 (name assembly), TBLF03/TBLF04 (reference table lookups), and
STC731 (detail, external). External dependencies are catalogued in Appendix A. Database
file definitions (STCAPLL2, STCMST, STCETLL2, STCLVT) were not staged; their structure
is derived from RPG/DSPF usage and marked accordingly.

---

## 2. Program Overview

### 2.1 STC730CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC730CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 29 |
| Purpose | Authenticate the caller (SGM580, School area, level 1), resolve the school user number, launch STC730 in menu mode |

Logic (confirmed from source):

| Step | Statement | Effect |
|---|---|---|
| 1 | DCL &TCHR# (*DEC 5, VALUE 0), &MINLVL (*DEC 1,0, VALUE 1), &NAME (30), &INNBR (*DEC 5, VALUE 0), &STRNUM (3,0), &SPELVL (1,0), &ASUSR (10), &PRGNM ('STC730'), &USRLVL (1,0), &CANCOD (2) | Working variables |
| 2 | RTVUSRPRF RTNUSRPRF(&ASUSR) | Retrieve the current IBM i user profile name |
| 3 | CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL) | School-area authentication; on success SGM580 resolves the school user number in-place into &INNBR and returns user level / school number / special level |
| 4 | IF &CANCOD *NE 'OK' GOTO END | Cancel code not OK -> exit before any screen |
| 5 | CALL STC730 PARM(&INNBR &TCHR#) | Launch the module: INNUMB = resolved school user, MTCHR# = 0 (menu mode) |
| 6 | END: ENDPGM | Exit |

The controller declares &NAME(30) but never uses it (residual). It performs no
menu-level check of its own; the menu path is not staged (Unable to determine from
source code).
### 2.2 STC730 -- Teacher Leave Application Enquiry RPG

| Attribute | Value |
|---|---|
| Program Name | STC730 |
| Program Type | RPG OPM (fixed format) |
| Library | BIBASSRC/SCSRC |
| Lines | 439 |
| Entry PLIST | INNUMB (5,0) -- school user number from SGM580; MTCHR# (5,0) -- teacher number (0 = menu mode) |
| Subroutines | NEWOPT (303-316), LDSFLE (320-393), RTRBAL (397-429) |
| Modification history (header comments) | 25/03/2013 created by Tee Chong Hong ("Display Teacher Medical Leave Records Deatail for enquiry purpose"); 05Jul2013, 17Jul2013 modifications; 09Oct2013 file rename STCMSX to STCMST; 151014 status value 'W' changed to ' '; 251021 direct call allowed with passed teacher#, display only Hrs/Day; 100221 search on header status + leave description allowed; 070122 YAPTHR changed from 3,0 to 4,2 |

File specifications (F-specs):

| File | Usage | Keyed | Purpose |
|---|---|---|---|
| STC730FM | CF | E, WORKSTN | Screen (workstation) file |
| SCRN2 | KINFDS / INFDS | INFDS (subfile rows) | Subfile record format |
| RRN | KSFILE | SCRN2 | Relative record number of the subfile |
| MENUCTL | IF | E, UC | System control (header text), chained on key 1 |
| STCLVT | IF | E, K | Leave type register (chain on type) |
| STCAPLL2 | IF | E, K | Leave application file, keyed view 2 (SETLL + relative READ) |
| STCMST | IF | E, K | Teacher master (chain on teacher number) |
| STCETLL2 | IF | E, K | Leave entitlement, keyed view 2 (SETLL + READ via RTRTCH KLIST) |

E-specs: TXT (TXT,1 = "(Blank for all)"), ERR (5 messages, see section 16).

Indicators (active): *IN02 (CHGON/Cmd 02), *IN03 (ROLLUP, enabled by N55), *IN12
(teacher field UL/TRQ; OFF in delegated mode -> field PR/RED), *IN21 (invalid
selection: PC+RI on SEL), *IN23 (invalid From date: RI+PC on SFRDTE), *IN25 (teacher
error: RI+PC on MTCHR#), *IN50 (SFLCLR), *IN51 (subfile rows present), *IN55
(STCAPLL2 read stopped -> enables ROLLUP), *IN91 (STCLVT chain miss), *IN95 (STCMST
chain miss, mainline), *IN96 (STCMST chain miss, delegated init), *IN97 (STCETLL2 read
end), *IN98 (SCRN2 chain), *IN99 (MENUCTL chain miss -- declared, not branched),
*INLR, KA. *IN22 (status error) is declared but only set in disabled code (see 22.3).

### 2.3 STC730FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC730FM |
| Type | DDS display (DSPF), 24 rows x 80 columns (*DS3) |
| Lines | 143 |
| Control | CHGINPDFT(CS), MSGLOC(24), PRINT keyword present (residual -- the program never writes a print file) |

Record formats:

| Format | Kind | Role |
|---|---|---|
| SCRN1 | SFLCTL(SCRN2), SFLSIZ(14), SFLPAG(13), CF01 | Search fields + subfile control; N55 ROLLUP(03), CHANGE(02); KEEP/BLINK/OVERLAY; SFLDSP N50/N51; SFLDSPCTL N50; 50 SFLCLR |
| SCRN2 | SFL, KEEP | Subfile rows, rows 9-21 (13 visible) |
| SCRN3 | KEEP | Footer: CTLSCR (23,2), 'Cmd 01 = Return' (24,2), ERROR (22,11, RED), 'I = View Detail' (24,34, RED), 'Roll Keys to Page' (24,63, GRN) |

SCRN1 also carries: program name 'STC730' (1,2, WHT), CTLCTR (1,18), 'Date:' + SCDATE
(1,65/1,71, HI YLW), screen title '   Teacher Leave Application Enqui-ry    ' (2,18,
RI WHT), 'Time:' + STIME (2,65/2,71), column headings (row 8, UL): Sel / App# / Type /
StartDate / EndDate / STime / #Hrs/Day / Reason / Status.

---

## 3. Functional Specification

### 3.1 STC730CL -- Controller

See section 2.1 for the step-by-step logic. Summary: retrieve the user profile, call
SGM580 with area 'SCH' and minimum level 1; SGM580 resolves the school user number into
&INNBR on success and returns the cancel code; if the cancel code is not 'OK' the
program exits; otherwise STC730 is called with (INNUMB = &INNBR, MTCHR# = 0) -- menu
mode.

### 3.2 STC730 -- Initialisation (PLIST + mainline start, lines 46-121)

| Step | Line(s) | Code / Effect |
|---|---|---|
| 1 | 57 | SETOF -- clear all indicators |
| 2 | 60-62 | SETON 12 (teacher field changeable). IF MTCHR# IFNE 0 -> SETOF 12 (delegated mode: field locked/protected). Both the IF and the SETOF are active in the current build (confirmed from source: col-7 not disabled) |
| 3 | 66 | Z-ADD 13 SCRNSZ (page size 13 rows; the older value 15 at line 65 is disabled) |
| 4 | 68-70 | OPEN MENUCTL; 1 CHAIN MENUCTL (*IN99 on miss, not branched); CLOSE |
| 5 | 74-75 | CALL DAT508 PARM(SCDATE) -- system date YYYYMMDD |
| 6 | 77-82 | CALL DAT507 PARM(SCDATE, 'DMY', 'YMD', OTDATE); Z-ADD OTDATE CURDTE |
| 7 | 82 | MOVEL CURDTE CURYM 6,0 -- current year-month (YYYYMM) used by RTRBAL |
| 8 | 86 | TIME STIME |
| 9 | 89-90 | MOVEL ' ' WAPSTS (status blank); MOVEL TXT,1 WAPSTT (status caption "(Blank for all)") |
| 10 | 92-94 | RTRTCH KLIST -- KFLD LTYPE (2), KFLD MTCHR#: key list used to position STCETLL2 in RTRBAL |
| 11 | 96-98 | MOVEL *BLANKS MTCHNM; MOVEL *BLANKS TCHNAX (44); Z-ADD 0 WTCQDT |
| 12 | 100-121 | IF MTCHR# IFNE 0 (delegated mode): MTCHR# CHAIN STCMST; N96 DO -- CALL SST508 PARM(STFNAM 12, STLNAM 16, STONAM 16, TCHNAX); MOVEL TCHNAX MTCHNM; CALL DAT507 PARM(STQDAT, 'YMD', 'DMY', WTCQDT); ENDDO; EXSR NEWOPT; Z-ADD 1 SFSTRT; EXSR RTRBAL; ENDIF |

After initialisation, control falls through to the START tag (line 123).

### 3.3 STC730 -- SCRN1 Main Loop and Key Routing (START tag, lines 123-298)

| Step | Line(s) | Code / Effect |
|---|---|---|
| 1 | 123-125 | START tag: WRITE SCRN3 (footer); EXFMT SCRN1 (display + accept) |
| 2 | 126-127 | MOVEA '00000' *IN,21 IN -- clear *IN21..*IN25; MOVEL *BLANKS ERROR |
| 3 | 129 | KA (Cmd 01) -> GOTO END |
| 4 | 131 | Z-ADD SFLLOC SFSTRT -- reposition subfile display to the current page |
| 5 | 134-135 | MOVEL *BLANKS MTCHNM; Z-ADD 0 WTCQDT (clear display fields before re-validation) |
| 6 | 136-140 | MTCHR# IFEQ 0 -> MOVEL ERR,4 ERROR; SETON 25; GOTO START (teacher mandatory) |
| 7 | 142-162 | MOVEL *BLANKS TCHNAX; MTCHR# CHAIN STCMST. N95 DO -- SST508 name assembly to MTCHNM; DAT507 STQDAT YMD->DMY to WTCQDT; ENDDO. 95 DO (miss) -- MOVEL ERR,5 ERROR; SETON 25; GOTO START; ENDDO |
| 8 | 174 | MOVEL *BLANK WAPSTT (status caption cleared each pass) |
| 9 | 175-177 | WAPSTS IFEQ *BLANK -> MOVEL TXT,1 WAPSTT ("(Blank for all)"); ELSE ... |
| 10 | 178-188 | WAPSTS IFEQ '?' -- MOVEL 'SAPSTS' TBLNAM; MOVEL *BLANK TBLVAL; CALL TBLF03 PARM(TBLNAM 6, TBLVAL 6); TBLVAL IFNE *BLANK -> MOVEL TBLVAL WAPSTS ELSE MOVEL *BLANK WAPSTS; ENDIF (the '?' value fills the status field; blank result clears it) |
| 11 | 190-195 | (still in the non-blank branch) MOVEL 'SAPSTS' TBLNAM; MOVEL *BLANK TBLVAL; MOVEL WAPSTS TBLVAL; CALL TBLF04 (PLIST: TBLNAM, TBLVAL, TBLDSC 35, TBLYN); MOVEL TBLDSC WAPSTT -- status description shown beside the field; ENDIF |
| 12 | 199-200 | SFRDTE IFEQ 0 -> Z-ADD 0 SFRDT8 (no date filter); ELSE ... |
| 13 | 202-207 | CALL DAT507 PARM(SFRDTE, 'DMY', 'YMD', OTDATE); Z-ADD OTDATE SFRDT8 -- From date to YYYYMMDD |
| 14 | 210-219 | MOVEL *BLANKS ERRFDT; CALL SGM525 PARM(SFRDTE, ERRFDT 1); ERRFDT IFEQ 'Y' -> MOVEL ERR,03 ERROR; SETON 23; GOTO START; ENDIF |
| 15 | 221-223 | MOVEL *BLANK WLVDSC; WAPLVT IFEQ *BLANK -> MOVEL TXT,1 WLVDSC ("(Blank for all)"); ELSE ... |
| 16 | 225-236 | WAPLVT IFEQ '?' -- MOVEL 'SAPLVT' TBLNAM; MOVEL *BLANK TBLVAL; CALL TBLF03 PARM(TBLNAM 6, TBLVAL 6); TBLVAL IFNE *BLANK -> MOVEL TBLVAL WAPLVT ELSE MOVEL *BLANK WAPLVT; ENDIF (the '?' value fills the leave type field; blank result clears it) |
| 17 | 237-239 | WAPLVT CHAIN STCLVT; N91 -> MOVEL SLVDSC WLVDSC (leave type description shown; miss leaves it blank) |
| 18 | 244-247 | *IN02 (Cmd 02, CHANGE) DO -- EXSR NEWOPT; GOTO START; END (new search: clear list, reposition, reload) |
| 19 | 252-255 | *IN03 (Cmd 03, ROLLUP) DO -- EXSR LDSFLE; GOTO START; END (next page) |
| 20 | 259 | N51 (no rows on the page) -> GOTO START (nothing to select) |
| 21 | 264-276 | Selection pass 1: SETOF 99; READC SCRN2 (99); *IN99 DOWEQ '0' -- SEL IFNE *BLANK ANDNE 'I' -> MOVEL ERR,1 ERROR; SETON 21; UPDAT SCRN2 (the invalid mark is NOT cleared); READC SCRN2; ENDDO |
| 22 | 278-292 | Selection pass 2: 1 DO SAVRRN XRRN -- XRRN CHAIN SCRN2; *IN98 IFEQ '0' AND SEL ANDEQ 'I' -> CALL STC731 PARM(INNUMB, SAPPNO); MOVEL *BLANK SEL; UPDAT SCRN2; ENDIF; ENDDO |
| 23 | 294 | GOTO START |
| 24 | 296-298 | END tag: SETON LR; RETRN |
### 3.4 STC730 Subroutine: NEWOPT (lines 303-316)

| Step | Line(s) | Code / Effect |
|---|---|---|
| 1 | 305 | MTCHR# SETLL STCAPLL2 -- position the application file on the teacher number (key; exact key definition Unable to determine -- PF not staged) |
| 2 | 306-307 | Z-ADD 0 RRN; Z-ADD 0 SAVRRN |
| 3 | 308-309 | SETON 50 (SFLCLR); WRITE SCRN1 -- clears the subfile and redisplays the search area |
| 4 | 310 | SETOF 50 51 55 -- clear subfile indicators |
| 5 | 312 | EXSR RTRBAL -- recompute HL/MC balances |
| 6 | 313 | EXSR LDSFLE -- load the first page |
| 7 | 314 | Z-ADD 1 SFSTRT |

### 3.5 STC730 Subroutine: LDSFLE (lines 320-393)

| Step | Line(s) | Code / Effect |
|---|---|---|
| 1 | 322 | Z-ADD SAVRRN RRN -- resume from the saved record pointer |
| 2 | 324 | 1 DO SCRNSZ (13) -- attempt to fill 13 rows |
| 3 | 326-328 | READER tag: SETOF 55; MTCHR# READ STCAPLL2 (keyed relative read via the MTCHR# key) |
| 4 | 333-336 | WAPSTS IFNE *BLANK ANDNE SAPSTS -> GOTO READER -- status filter (active) |
| 5 | 338-341 | SFRDT8 IFNE 0 AND SAPSDT ANDLT SFRDT8 -> GOTO READER -- one-sided start-date filter (active) |
| 6 | 343-346 | WAPLVT IFNE *BLANK ANDNE SAPLVT -> GOTO READER -- leave-type filter (active) |
| 7 | 348-353 | CALL DAT507 PARM(SAPSDT, 'YMD', 'DMY', OTDATE); Z-ADD OTDATE SDATE |
| 8 | 355-360 | CALL DAT507 PARM(SAPEDT, 'YMD', 'DMY', OTDATE); Z-ADD OTDATE EDATE |
| 9 | 362 | Z-ADD SAPTHR YAPTHR (4,2 hours) |
| 10 | 363-369 | MOVEL *BLANK YAPLDH; SAPLDH IFEQ 'H' -> MOVEL 'Hour' YAPLDH; SAPLDH IFEQ 'D' -> MOVEL 'Day ' YAPLDH -- day/hour label (active; other values leave it blank) |
| 11 | 378 | MOVEL SAPRMK REASON |
| 12 | 380 | N51 SETON 51 -- first row of the page |
| 13 | 381-384 | ADD 1 RRN; MOVE *BLANK SEL; WRITE SCRN2 |
| 14 | 386-388 | GOTO READER (next candidate); N55 END (read stopped after this record) |
| 15 | 390-391 | Z-ADD RRN SFSTRT; Z-ADD RRN SAVRRN |
| 16 | 393 | ENDSR |

### 3.6 STC730 Subroutine: RTRBAL (lines 397-429)

| Step | Line(s) | Code / Effect |
|---|---|---|
| 1 | 398-400 | MOVEL 'HL' LTYPE; Z-ADD 0 BALHL; Z-ADD 0 BALMC |
| 2 | 401 | RTRTCH SETLL STCETLL2 -- position the entitlement file on (LTYPE, MTCHR#) via the RTRTCH KLIST |
| 3 | 402-413 | NXTREC tag: RTRTCH READ STCETLL2; N97 DO -- CURYM IFLT STESYM -> GOTO NXTREC; CURYM IFGT STEEYM -> GOTO NXTREC; BALHL ADD STEBAL BALHL; GOTO NXTREC; ENDDO (sums balances whose validity window includes the current year-month; the keyed read stops at the end of the (type, teacher) group) |
| 4 | 414-415 | MOVEL 'MC' LTYPE; RTRTCH SETLL STCETLL2 |
| 5 | 416-427 | NXTRE1 tag: same read/sum pattern into BALMC |
| 6 | 429 | ENDSR |

---

## 4. Logical Application Structure

| Unit | Location | Responsibility |
|---|---|---|
| STC730CL | CLP 29 lines | Authentication (SGM580), school user resolution, menu-mode launch |
| PLIST + init | RPG 46-121 | Parameter capture, indicator/page setup, MENUCTL load, date setup, delegated-mode pre-load |
| START mainline | RPG 123-298 | Screen display, validation, filter resolution, key routing, selection processing |
| NEWOPT | RPG 303-316 | Fresh search: reposition, clear subfile, balances, first page |
| LDSFLE | RPG 320-393 | Load one 13-row page with the three filters applied during the read |
| RTRBAL | RPG 397-429 | Sum HL and MC entitlement balances valid at the current year-month |

Control flow is GOTO-driven (START, READER, NXTREC, NXTRE1, END tags); there is no
state machine beyond the main loop.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates the caller through SGM580 (School area, minimum level 1)
and resolves the school user number. On success it launches STC730 with teacher number
0 (menu mode). Initialisation sets the page size to 13, loads the MENUCTL header,
obtains the system date (DAT508) and derives the current year-month (CURYM), and clears
the display fields. In delegated mode (teacher number passed in) it additionally loads
the teacher name and quit date (STCMST + SST508 + DAT507), locks the teacher field
(*IN12 OFF), and pre-loads the first page and the balances before the first display.

Each pass of the main loop displays SCRN1/SCRN3 and waits for input. Cmd 01 exits. The
teacher number is re-validated every pass (mandatory; must exist in STCMST). The status
and leave type fields support a '?' entry that fills a value from the 'SAPSTS' /
'SAPLVT' reference tables (TBLF03); when set, their descriptions are displayed
(TBLF04 for status, STCLVT chain for leave type); when blank, the caption "(Blank for
all)" is shown. The From date, when entered, must be a valid DDMMYYYY date (SGM525).
Cmd 02 performs a fresh search (NEWOPT); Cmd 03 (roll-up, enabled only when the read
has stopped) loads the next page (LDSFLE). Rows are read from STCAPLL2 positioned on the
teacher, skipping records that fail the status, start-date, or leave-type filters.
Selection pass 1 rejects any selection character other than blank or I (error message,
mark not cleared); pass 2 opens STC731 for each I-marked row with the school user and
application number, then clears the mark.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[STC730CL start] --> B{SGM580 cancel code OK}
    B -- no --> Z[Program ends]
    B -- yes --> C{Teacher number passed in}
    C -- yes --> D[Delegated mode: lock field, pre-load name, quit date, first page, balances]
    C -- no --> E[Menu mode: blank editable fields]
    D --> F[Display SCRN1 and SCRN3]
    E --> F
    F --> G{User keys}
    G -- Cmd 01 --> Z
    G -- Cmd 02 new search --> H[NEWOPT: SETLL on teacher, clear subfile, balances, first page]
    G -- Enter --> I{Teacher number valid and exists}
    I -- no --> J[Teacher error shown, redisplay]
    I -- yes --> K[Resolve status and leave type: question-mark fill, descriptions or blank-for-all caption]
    K --> L{From date blank or valid}
    L -- invalid --> M[Date error shown, redisplay]
    L -- ok --> N[LDSFLE: build 13-row page, status, date, and type filters applied during read]
    N --> O{Row marked I}
    O -- yes --> P[Call STC731 detail with school user and application number, clear mark]
    P --> F
    O -- no --> Q{Row marked otherwise}
    Q -- yes --> R[Selection error shown, mark stays on the row]
    R --> F
    Q -- no --> F
    G -- Roll-up when read stopped --> S{More matching rows}
    S -- yes --> T[LDSFLE next page]
    T --> F
    S -- no --> F
    H --> F
    J --> F
    M --> F
```

---

## 6. Decision Logic

### 6.1 Entry Mode

| Condition | Result |
|---|---|
| MTCHR# = 0 (menu mode) | *IN12 ON: teacher field underlined/changeable; no pre-load |
| MTCHR# not 0 (delegated) | *IN12 OFF: field protected/red; name, quit date, first page, and balances pre-loaded before first display |

### 6.2 Teacher Validation (every pass)

| Condition | Action |
|---|---|
| MTCHR# = 0 | ERR,4 "Teacher# must not be BLANK."; *IN25; redisplay |
| CHAIN STCMST hit (N95) | SST508 name to MTCHNM; DAT507 quit date to WTCQDT |
| CHAIN STCMST miss (95) | ERR,5 "Teacher# does not exist, please check."; *IN25; redisplay |

### 6.3 Status Resolution

| Condition | Action |
|---|---|
| WAPSTS blank | Caption "(Blank for all)" in WAPSTT; no status filter |
| WAPSTS = '?' | TBLF03 with table 'SAPSTS'; non-blank TBLVAL fills WAPSTS, blank clears it |
| WAPSTS set (any character) | Value accepted as-is (value validation disabled); TBLF04 description to WAPSTT; list filtered to that status |

### 6.4 From Date Validation

| Condition | Action |
|---|---|
| SFRDTE = 0 | SFRDT8 = 0; no date filter |
| SFRDTE entered, valid DDMMYYYY (SGM525 'Y' flag clear) | Converted to SFRDT8 (YYYYMMDD); one-sided filter (SAPSDT not before SFRDT8) |
| SFRDTE entered, invalid (SGM525 'Y') | ERR,3 "Invalid date input, try again !"; *IN23; redisplay |

### 6.5 Leave Type Resolution

| Condition | Action |
|---|---|
| WAPLVT blank | Caption "(Blank for all)" in WLVDSC; no type filter |
| WAPLVT = '?' | TBLF03 with table 'SAPLVT'; non-blank TBLVAL fills WAPLVT, blank clears it |
| WAPLVT set | CHAIN STCLVT: hit -> SLVDSC to WLVDSC (description); miss -> no description, no error; list filtered to that type |

### 6.6 Row Filtering (LDSFLE, per candidate record)

| Filter | Skip when |
|---|---|
| Status | WAPSTS not blank AND SAPSTS not equal WAPSTS |
| Start date | SFRDT8 not 0 AND SAPSDT less than SFRDT8 |
| Leave type | WAPLVT not blank AND SAPLVT not equal WAPLVT |

### 6.7 Key Routing (SCRN1)

| Key / Condition | Action |
|---|---|
| KA (Cmd 01) | SETON LR; RETRN |
| *IN02 (Cmd 02, CHANGE) | EXSR NEWOPT; redisplay |
| *IN03 (Cmd 03, ROLLUP; enabled by N55) | EXSR LDSFLE; redisplay |
| Enter with N51 (rows present) | Selection passes 1 and 2, then redisplay |
| Enter with no rows (N51 off) | Redisplay (selection paths skipped) |

### 6.8 Selection Processing

| Condition | Action |
|---|---|
| SEL blank | No action |
| SEL = 'I' | CALL STC731 (INNUMB, SAPPNO); SEL cleared; UPDAT SCRN2 |
| SEL other character | ERR,1 "Please select by 'I' the record !"; *IN21 (PC+RI on SEL); UPDAT SCRN2; mark NOT cleared |
---

## 7. State Transitions

The module has no persisted state; "state" is the display/list position within a
session.

| State | Entered by | Exited by |
|---|---|---|
| Initialised -- menu mode | CLP call with MTCHR# = 0 | First Enter / Cmd 02 |
| Initialised -- delegated mode | Direct call with MTCHR# not 0 (name, quit date, page 1, balances pre-loaded; field locked) | Enter / Cmd 02 / Cmd 03 / Cmd 01 |
| Search screen (no list) | Start, or a validation error redisplay | Enter (valid) / Cmd 02 |
| List page 1 | NEWOPT (Cmd 02 or delegated init) | Roll-up / I selection / Cmd 02 / Cmd 01 |
| List page N (N greater than 1) | LDSFLE via roll-up (N55) | Roll-up / I selection / Cmd 02 / Cmd 01 |
| Detail (external) | STC731 call for an I-marked row | STC731 return (mark cleared, list redisplayed) |
| Exited | Cmd 01 (*INLR) or CLP cancel | -- |

---

## 8. Business Rules

| ID | Rule | Enforced in |
|---|---|---|
| BR-001 | Authentication required: SGM580 (School area, minimum level 1) in the controller; school user number resolved and passed to the module; cancel not OK ends the program before any screen | STC730CL lines 18-21 |
| BR-002 | Two entry modes: menu (teacher field changeable) and delegated (teacher passed in -- field locked, name/quit date/first page/balances pre-loaded) | RPG lines 60-62, 100-121 |
| BR-003 | Current leave balance: for HL and MC separately, sum of entitlement balances whose validity window (STESYM..STEEYM) includes the current year-month (CURYM) | RTRBAL lines 397-429 |
| BR-004 | Teacher number mandatory and must exist (ERR,4 / ERR,5) | RPG lines 136-162 |
| BR-005 | Teacher full name (SST508) and quit date (DAT507 YMD to DMY) displayed for an existing teacher | RPG lines 142-162, 100-121 |
| BR-006 | Module is strictly read-only (no business record writes; only the local subfile selection field is updated) | Whole program |
| BR-007 | Status filter: blank = all ("(Blank for all)" caption); value not validated (validation disabled); records with other statuses skipped during read | RPG lines 174-177, 333-336 |
| BR-008 | Start date From: optional; valid DDMMYYYY required (SGM525); one-sided (SAPSDT not before SFRDT8); no To date | RPG lines 199-219, 338-341 |
| BR-009 | Leave type: blank = all ("(Blank for all)" caption); when set, records of other types skipped; description from STCLVT; '?' fills from table 'SAPLVT' (blank result clears) | RPG lines 221-239, 343-346 |
| BR-010 | Status '?' fills from table 'SAPSTS' via TBLF03 (blank result clears); status description shown via TBLF04 ('SAPSTS') | RPG lines 178-195 |
| BR-011 | List scoped to the selected teacher: SETLL STCAPLL2 on the teacher number; keyed read stays within the teacher's record group | NEWOPT line 305; LDSFLE line 328 |
| BR-012 | Subfile: 14 slots / 13 visible rows; roll-up (N55) loads the next page; forward paging only; no rows when no match | DSPF SCRN1; LDSFLE |
| BR-013 | 'I' selection calls STC731 with (INNUMB, SAPPNO); mark cleared on return; any other mark -> ERR,1, mark not auto-cleared | RPG lines 264-294 |

---

## 9. Validation Rules

| # | Field | Check | Code location | On failure |
|---|---|---|---|---|
| 1 | MTCHR# | Not zero | 136-140 | ERR,4 "Teacher# must not be BLANK."; *IN25 (RI+PC on MTCHR#); redisplay |
| 2 | MTCHR# | Exists in STCMST | 143-162 | ERR,5 "Teacher# does not exist, please check."; *IN25; redisplay |
| 3 | SFRDTE | Valid DDMMYYYY date when non-zero | 210-219 (SGM525) | ERR,3 "Invalid date input, try again !"; *IN23 (RI+PC on SFRDTE); redisplay |
| 4 | WAPSTS | (None -- value validation disabled, lines 164-172) | -- | No error; unknown values produce an empty list |
| 5 | WAPLVT | (None -- unknown types show no description, no error) | 237-239 | No error; unknown types produce an empty list |
| 6 | SEL | Blank or 'I' only | 264-292 | ERR,1 "Please select by 'I' the record !"; *IN21 (PC+RI on SEL); mark not cleared |

Residual: ERR,2 "Status input is not VALID, try again !" and *IN22 belong to the
disabled status validation and are unreachable in the current build.

---

## 10. Business Objects

| Object | Composition | Origin |
|---|---|---|
| Teacher view | MTCHR# (5,0), MTCHNM (35A, SST508), WTCQDT (8,0 DMY), BALHL (5,2), BALMC (5,2) | STCMST chain + SST508 + DAT507 + RTRBAL |
| Search filter | WAPSTS (1A), SFRDTE (8,0 DMY) / SFRDT8 (8,0 YMD), WAPLVT (2A) | SCRN1 input, resolved each pass |
| Application row (SCRN2) | SEL (1A), SAPPNO (8,0), SAPLVT (2A), SDATE (8,0 DMY), EDATE (8,0 DMY), SAPSTM (4,0), YAPTHR (4,2), YAPLDH (4A), REASON (22A), SAPSTS (1A) | STCAPLL2 read + DAT507 conversions |
| Delegation context | INNUMB (5,0) school user, SAPPNO (8,0) application | Passed to STC731 |

---

## 11. Database Analysis

All physical file definitions were not staged; field lists below are derived from RPG
and DSPF usage (types as used). Key structures are inferred and marked (inferred).

### 11.1 STCAPLL2 -- Leave Application (keyed view 2)

Access: CF/K (F-spec), SETLL on MTCHR# (NEWOPT line 305), keyed relative READ
(LDSFLE line 328). Read-only. Fields used: MTCHR# (5,0, key -- inferred part 1),
SAPPNO (8,0), SCCCS# (6,0, hidden), SCLSDT (8,0, hidden), APPSQ# (3,0, hidden), SAPLVT
(2A), SAPSDT (8,0 YMD), SAPEDT (8,0 YMD), SAPSTM (4,0 HHMM), SAPTHR (4,2), SAPLDH (1A),
SAPRMK (22A), SAPSTS (1A). The read runs to the end of the teacher's record group;
the keyed read (keyed on MTCHR#) stops at the next teacher.

### 11.2 STCMST -- Teacher Master

Access: CHAIN on MTCHR# (mainline line 143; delegated init line 101; miss indicators
*IN95/*IN96). Fields used: STFNAM (12A), STLNAM (16A), STONAM (16A) (SST508 inputs),
STQDAT (8,0 YMD). Read-only.

### 11.3 STCETLL2 -- Leave Entitlement (keyed view 2)

Access: SETLL + READ via the RTRTCH KLIST (LTYPE 2 chars, then MTCHR#) in RTRBAL.
Fields used: LTYPE (2A key part 1 -- inferred), MTCHR# (5,0 key part 2 -- inferred),
STESYM (6,0 YYYYMM), STEEYM (6,0 YYYYMM), STEBAL (5,2). Read-only. The keyed read
stops at the end of the (type, teacher) group (*IN97).

### 11.4 ERD Diagram

```mermaid
erDiagram
    LeaveApplication_STCAPLL2 {
        num TeacherNumber FK
        num ApplicationNumber PK
        char LeaveType
        num StartDate
        num EndDate
        num StartTime
        num Hours
        char DayHourFlag
        char Reason
        char ApplicationStatus
    }
    TeacherMaster_STCMST {
        num TeacherNumber PK
        char FirstName
        char LastName
        char QuitDate
    }
    TeacherMaster_STCMST ||--o{ LeaveApplication_STCAPLL2 : "raises applications"
```

```mermaid
erDiagram
    LeaveEntitlement_STCETLL2 {
        char EntitlementType
        num TeacherNumber FK
        num ValidFromYM
        num ValidToYM
        num BalanceHours
    }
    LeaveType_STCLVT {
        char LeaveTypeCode PK
        char LeaveDescription
    }
    TeacherMaster_STCMST {
        num TeacherNumber PK
    }
    TeacherMaster_STCMST ||--o{ LeaveEntitlement_STCETLL2 : "holds entitlement"
    LeaveApplication_STCAPLL2 }o--|| LeaveType_STCLVT : "leave type"
```

### 11.5 Other Files

| File | Access | Purpose |
|---|---|---|
| STCLVT | CHAIN on WAPLVT (line 237; *IN91 miss) | Leave type description (SLVDSC, 35A); read-only |
| MENUCTL | OPEN / CHAIN key 1 / CLOSE (lines 68-70; *IN99 miss, not branched) | CTLCTR (header, 1,18) and CTLSCR (footer, 23,2); read-only |
| 'SAPSTS' reference table | TBLF03 (value fill, lines 179-183) and TBLF04 (description, lines 190-194) | Status '?' fill and description |
| 'SAPLVT' reference table | TBLF03 (value fill, lines 226-230) | Leave type '?' fill |
---

## 12. Data Flow

Inbound:

| Source | Data | Destination |
|---|---|---|
| STC730CL | INNUMB (school user, from SGM580), MTCHR# (0 or passed teacher) | STC730 PLIST |
| User (SCRN1) | MTCHR#, WAPSTS, SFRDTE, WAPLVT, SEL marks, keys 01/02/03, KA | Mainline each pass |
| STCMST | STFNAM/STLNAM/STONAM/STQDAT | MTCHNM (via SST508), WTCQDT (via DAT507) |
| STCAPLL2 | Row fields | SCRN2 subfile (via DAT507 date conversions, YAPLDH mapping) |
| STCETLL2 | STESYM/STEEYM/STEBAL | BALHL, BALMC (RTRBAL) |
| STCLVT | SLVDSC | WLVDSC |
| 'SAPSTS' / 'SAPLVT' tables | TBLVAL / TBLDSC | WAPSTS / WAPLVT / WAPSTT |
| DAT508 / DAT507 | SCDATE / conversions | SCDATE, CURDTE, CURYM, STIME display, row dates |

Outbound:

| Destination | Data |
|---|---|
| STC731 | INNUMB, SAPPNO (per I-marked row) |
| Screen (STC730FM) | SCRN1 search area + SCRN2 subfile rows + SCRN3 footer + ERROR line (22,11) |

There is no file update, create, or delete anywhere in the module (BR-006).

---

## 13. User Interface Analysis

### 13.1 SCRN1 -- Search and List Control (SFLCTL of SCRN2)

| Field | DDS type | Pos | Colour | Indicators | Note |
|---|---|---|---|---|---|
| 'STC730' | constant | 1,2 | WHT | -- | Program name |
| CTLCTR | MENUCTL | 1,18 | RI WHT | -- | System control line |
| 'Date:' + SCDATE | 8,0 EDTWRD | 1,65 / 1,71 | HI YLW | -- | System date from DAT508 |
| Title '   Teacher Leave Application Enqui-ry    ' | constant | 2,18 | RI WHT | -- | Screen title |
| 'Time:' + STIME | 2A | 2,65 / 2,71 | YLW HI | -- | TIME opcode |
| 'Sel App# Type StartDate EndDate STime #Hrs/Day Reason Status' | constants | row 8 | UL | -- | Column headings |
| 'Teacher#.....:' + MTCHR# | 5,0 EDTCDE(Z) B | 3,2 / 3,17 | -- | 12: UL+TRQ; N12: PR+RED; 25: RI+PC | Changeable in menu mode; locked (protected/red) in delegated mode |
| MTCHNM | 35A O | 3,23 | YLW | -- | Teacher name (SST508) |
| 'Quit Date:' + WTCQDT | 8,0 EDTWRD O | 3,60 / 3,71 | RED | -- | DMY |
| 'Leave Status.:' + WAPSTS + '?' | 1A B | 4,2 / 4,17 / 4,20 | BLU (field and prompt) | 22: RI+PC (disabled code only); UL | Status filter; '?' prompt |
| WAPSTT | 35A O | 4,23 | -- | -- | Status description or "(Blank for all)" |
| 'StartDateFrom:' + SFRDTE + '(DDMMYYYY)' | 8,0 EDTWRD B | 5,2 / 5,17 / 5,28 | -- | 23: RI+PC; UL, TRQ | From date; optional |
| 'Bal HL/MC AsAtNow:' + BALHL + BALMC + 'hrs' | 5,2 EDTCDE(3) O | 5,41 / 5,60 / 5,71 / 5,67+5,78 | YLW | -- | Current-year-month balances |
| 'Leave Type...:' + WAPLVT + '?' | 2A B | 6,2 / 6,17 / 6,20 | YLW (field) / BLU (prompt) | 26: RI+PC (declared, only set in disabled context); UL | Leave type filter; '?' prompt |
| WLVDSC | 35A O | 6,23 | PNK | -- | Leave type description or "(Blank for all)" |
| SFLLOC | 4,0 | B 378,379 | -- | -- | Subfile display position |
| Subfile control | SFLSIZ 14, SFLPAG 13, CF01, N55 ROLLUP(03), CHANGE(02), KEEP/BLINK/OVERLAY, SFLDSP N50/N51, 50 SFLCLR | -- | -- | -- | See 13.2 |

Note: *IN26 (WAPLVT RI+PC) is declared in the DSPF but no active C-spec sets it;
leave type entry is not error-highlighted.

### 13.2 SCRN2 -- Application Subfile Rows (SFL, KEEP)

Rows 9-21 (13 visible of 14 slots). Per row:

| Field | DDS type | Pos | Colour | Note |
|---|---|---|---|---|
| SEL | 1A B CHECK(ER) | 9,2 | BLU (N14 TRQ) | 21: PC+RI; 'I' opens detail |
| SAPPNO | 8,0 EDTCDE(Z) O | 9,4 | BLU | Application number |
| SCCCS# / SCLSDT / APPSQ# | 6,0 / 8,0 / 3,0 H | -- | -- | Hidden subfile fields |
| SAPLVT | 2A O | 9,13 | YLW | Leave type |
| SDATE | 8,0 EDTWRD O | 9,16 | GREEN | Start date (DMY) |
| EDATE | 8,0 EDTWRD O | 9,27 | -- | End date (DMY) |
| SAPSTM | 4,0 EDTWRD O | 9,38 | RED | Start time (HH : MM) |
| YAPTHR | 4,2 EDTCDE(3) O | 9,44 | PNK | Hours |
| YAPLDH | 4A O | 9,50 | BLU | 'Hour' / 'Day ' / blank |
| REASON | 22A O | 9,55 | WHT | Reason (SAPRMK) |
| SAPSTS | 1A O | 9,79 | PNK | Status |

### 13.3 SCRN3 -- Footer (KEEP)

| Item | Pos | Colour | Note |
|---|---|---|---|
| CTLSCR | 23,2 | WHT | MENUCTL screen control text |
| ERROR | 60A | 22,11 | RED | Error message line |
| 'Cmd 01 = Return' | 24,2 | -- | Exit |
| 'I = View Detail' | 24,34 | RED | Detail hand-off hint |
| 'Roll Keys to Page' | 24,63 | GRN | Roll-up hint |

### 13.4 Command Summary

| Key | Effect |
|---|---|
| Cmd 01 (KA) | End the module (SETON LR; RETRN) |
| Cmd 02 (CHANGE / *IN02) | New search: NEWOPT (reposition on teacher, clear subfile, recompute balances, load first page) |
| Cmd 03 (ROLLUP / *IN03, enabled by N55) | Next page (LDSFLE) |
| Enter | Validate, resolve filters, build page, process selections |

---

## 14. Reports

None. The display file carries a PRINT keyword (residual), but the program performs no
O-spec writes and no printer file is opened (confirmed from source).

---

## 15. External Interfaces

### 15.1 Program Calls

| Program | Called from | Parameters | Purpose | Availability |
|---|---|---|---|---|
| SGM580 | STC730CL | 'SCH', user profile, min level 1, &INNBR (in/out), &USRLVL (out), 'STC730', &CANCOD (out), &STRNUM (out), &SPELVL (out) | School-user authentication + school user resolution | Available (staged) |
| DAT508 | STC730 init (line 74) | SCDATE (out, 8,0) | System date YYYYMMDD | Available (staged) |
| DAT507 | STC730 (lines 77, 110, 152, 202, 348, 355) | INDATE, IN form, OUT form, OTDATE | DMY/YMD date conversions | Available (BIBASSRC/CTLSRC, staged) |
| SGM525 | STC730 mainline (line 211) | SFRDTE (in), ERRFDT (out, 1A 'Y' on error) | DDMMYYYY validity check | Available (staged) |
| SST508 | STC730 (lines 103, 145) | STFNAM 12, STLNAM 16, STONAM 16, name out | Full name assembly | Available (staged) |
| TBLF03 | STC730 (lines 181, 228) | TBLNAM (6A in), TBLVAL (6A in/out) | Reference value fill for '?' entries ('SAPSTS', 'SAPLVT') | Available (BIBASSRC/MMSRC, staged) |
| TBLF04 | STC730 (line 193) | TBLNAM, TBLVAL, TBLDSC 35, TBLYN (PLIST) | Reference description lookup ('SAPSTS') | Available (BIBASSRC/MMSRC, staged) |
| STC731 | STC730 selection pass 2 (line 283) | INNUMB, SAPPNO | Leave application detail | Not found (source not staged) |

### 15.2 Display Files

| File | Usage | Availability |
|---|---|---|
| STC730FM | CF E WORKSTN (SCRN1/SCRN2/SCRN3) | Available (staged) |

### 15.3 Printer Files

None identified.

---

## 16. Error Handling

All errors are screen-level: the message is moved to ERROR (SCRN3 line 22) and a
field-level indicator highlights the offending field; the screen is redisplayed via
GOTO START. No message-file or CPF-sending error handling exists in the RPG.

| ID | Message (E-spec literal) | Trigger | Indicator | Field effect |
|---|---|---|---|---|
| ERR,0 | (TXT,1) "(Blank for all)" | -- (caption text, not an error) | -- | WAPSTT / WLVDSC caption |
| ERR,1 | "Please select by 'I' the record !" | SEL not blank and not 'I' (line 270) | *IN21 | PC+RI on SEL; mark not cleared |
| ERR,2 | "Status input is not VALID, try again !" | Disabled status validation (lines 164-172) | *IN22 (declared) | Unreachable in current build |
| ERR,3 | "Invalid date input, try again !" | SGM525 returns 'Y' (line 215) | *IN23 | RI+PC on SFRDTE |
| ERR,4 | "        Teacher# must not be BLANK." | MTCHR# = 0 (line 137) | *IN25 | RI+PC on MTCHR# |
| ERR,5 | " Teacher# does not exist, please check." | STCMST chain miss (line 159) | *IN25 | RI+PC on MTCHR# |

Note the leading spaces in ERR,4/ERR,5 literals (they are part of the E-spec text).
*IN21..*IN25 are cleared at the start of every pass (MOVEA '00000' *IN,21, line 126).

---

## 17. Security

| Aspect | Detail |
|---|---|
| Authentication | SGM580 in STC730CL: School area ('SCH'), minimum level 1; cancel code checked before the module is called |
| Authorization inside the module | None -- no additional level checks in the RPG (confirmed from source) |
| Data scoping | The school user number resolved by SGM580 (INNUMB) is passed to STC731 with every detail call; the list itself is scoped by the teacher number entered |
| Data protection | Read-only module (BR-006); no update/create/delete |
| Audit trail | None in this module |
---

## 18. Program Call Hierarchy

### Call Hierarchy Diagram

```mermaid
flowchart TD
    MENU[Menu system] --> CLP[STC730CL]
    CLP --> SGM580[SGM580 authentication]
    CLP --> RPG[STC730]
    EXT[Other program, direct call] --> RPG
    RPG --> DAT508[DAT508 system date]
    RPG --> DAT507[DAT507 date conversion]
    RPG --> SGM525[SGM525 date validation]
    RPG --> SST508[SST508 name assembly]
    RPG --> TBLF03[TBLF03 reference value]
    RPG --> TBLF04[TBLF04 reference description]
    RPG --> STC731[STC731 application detail]
```

### Call Hierarchy Table

| Level | Program | Called by | Notes |
|---|---|---|---|
| 0 | STC730CL | Menu system (path not staged) | Controller |
| 1 | SGM580 | STC730CL | Auth; school user resolved in &INNBR |
| 1 | STC730 | STC730CL / external programs | Main module |
| 2 | DAT508, DAT507, SGM525, SST508, TBLF03, TBLF04, STC731 | STC730 | Utilities + detail |

---

## 19. Component Dependency Diagram

```mermaid
flowchart LR
    CLP[STC730CL] --> RPG[STC730 RPG]
    CLP --> P1[SGM580]
    RPG --> FM[STC730FM display file]
    RPG --> F1[STCAPLL2 applications]
    RPG --> F2[STCMST teacher master]
    RPG --> F3[STCETLL2 entitlements]
    RPG --> F4[STCLVT leave types]
    RPG --> F5[MENUCTL system control]
    RPG --> P2[DAT508]
    RPG --> P3[DAT507]
    RPG --> P4[SGM525]
    RPG --> P5[SST508]
    RPG --> P6[TBLF03]
    RPG --> P7[TBLF04]
    RPG --> P8[STC731]
    P6 --> T1["SAPSTS and SAPLVT tables"]
    P7 --> T1
```

---

## 20. Logical Architecture

Layering (top to bottom):

1. **Presentation:** STC730FM -- SCRN1 (search + subfile control), SCRN2 (rows), SCRN3
   (footer). All user interaction is screen-based; no print output.
2. **Control:** STC730CL -- authentication gate and school-user resolution only; no
   business logic.
3. **Processing:** STC730 -- initialisation, main validation/filter loop, subfile page
   builder (LDSFLE), balance computer (RTRBAL), search repositioner (NEWOPT), selection
   processor.
4. **Services:** DAT507/DAT508 (dates), SGM525 (date validity), SST508 (names),
   TBLF03/TBLF04 (reference tables).
5. **Data:** STCAPLL2 (primary list), STCMST (teacher), STCETLL2 (balances), STCLVT
   (types), MENUCTL (header/footer).
6. **External:** STC731 -- detail of a selected application (source not staged).

---

## 21. Diagram Index

| Figure | Diagram (Mermaid block) | Section | Description |
|---|---|---|---|
| Figure 1 | flowchart TD | 5.2 | Main process flow |
| Figure 2 | flowchart LR | 19 | Component dependency graph |
| Figure 3 | flowchart TD | 18 | Program call hierarchy |
| Figure 4 | erDiagram (2 blocks) | 11.4 | Entity relationship diagram |

---

## 22. Technical Observations

### 22.1 Code Complexity

| Metric | Value |
|---|---|
| Total RPG source lines | 439 |
| Subroutines | 3 (NEWOPT, LDSFLE, RTRBAL) |
| External program calls | 7 active (DAT508, DAT507, SGM525, SST508, TBLF03, TBLF04, STC731) |
| Files accessed | 6 (STC730FM, MENUCTL, STCLVT, STCAPLL2, STCMST, STCETLL2) |
| Indicators used | *IN02, *IN03, *IN12, *IN21, *IN23, *IN25, *IN50, *IN51, *IN55, *IN91, *IN95, *IN96, *IN97, *IN98, *IN99 (declared), *INLR, KA; *IN22/*IN26 declared, not set by active code |
| Error messages | 5 (ERR,1/3/4/5 live; ERR,2 unreachable) |
| Screen formats | 3 (SCRN1 SFLCTL, SCRN2 SFL, SCRN3) |

### 22.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Sentinel-value mode switch | MTCHR# = 0 means menu mode (field changeable); any other value means delegated mode (*IN12 OFF, pre-loaded first page) |
| Sequence-area pipe markers | A vertical bar in column 3 marks superseded revisions. Only column-7 asterisks (C* / C***) disable code; several pipe-marked lines are ACTIVE in the current build (e.g. the leave-type filter at lines 344-345, the Hour/Day label at lines 364-368, the TBLF04 status description at lines 190-194) |
| '?' fill convention | A question-mark entry resolves a value from a TBLF03 reference table ('SAPSTS', 'SAPLVT'); a blank result clears the field |
| Relative-read paging | Subfile pages built with continuing keyed relative reads; SFSTRT/SAVRRN track the subfile record pointer across roll-ups |
| GOTO-skip read loops | LDSFLE and RTRBAL filter by GOTO READER / GOTO NXTREC skips inside keyed read loops |
| Indicator block clear | MOVEA '00000' *IN,21 clears *IN21-25 at the start of every display pass |
| Disabled residue | Status value validation (164-172), SCRNSZ=15 (65), old STS-based skips (331-332), SAPCDT conversion (371-376) are retained but disabled |

### 22.3 Missing Documentation

| Item | Status |
|---|---|
| PF definitions for STCAPLL2, STCMST, STCETLL2, STCLVT | Not found (source not staged) -- key structures inferred from KLISTs/SETLL/CHAIN usage |
| Menu option number / path for this module | Unable to determine from source code |
| Callers in delegated mode | Unable to determine from source code (no caller staged) |
| STC731 detail program | Not found (source not staged) -- screens and rules undocumented |
| 'SAPSTS' / 'SAPLVT' reference table definitions | External dependency -- implementation not available (only the table names are evidenced by the TBLF03/TBLF04 calls) |
| *IN99 (MENUCTL miss) | Declared but never branched on; a miss would leave the header text blank |
---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| STCAPLL2 | Leave application (keyed view 2) | Not found (source not staged) |
| STCMST | Teacher master | Not found (source not staged) |
| STCETLL2 | Leave entitlement (keyed view 2) | Not found (source not staged) |
| STCLVT | Leave type register | Not found (source not staged) |
| MENUCTL | System control | Available (BIBASSRC/CTLSRC) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authentication | Available (staged) |
| DAT508 | System date | Available (staged) |
| DAT507 | Date conversion | Available (BIBASSRC/CTLSRC, staged) |
| SGM525 | Date validation | Available (staged) |
| SST508 | Name assembly | Available (staged) |
| TBLF03 | Reference table value lookup | Available (BIBASSRC/MMSRC, staged) |
| TBLF04 | Reference table description lookup | Available (BIBASSRC/MMSRC, staged) |
| STC731 | Leave application detail | Not found (source not staged) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC730FM | Available (staged) |

### A.4 Printer Files

None identified.

### A.5 Copybooks/Members

None identified.

### A.6 Summary

| Category | Count |
|---|---|
| Database files | 5 |
| External programs | 8 (all active) |
| Display files | 1 |
| Printer files | 0 |
| Copybooks | 0 |

---

## Appendix B: Source Code Index

| Member | Type | Lines |
|---|---|---|
| STC730CL | CLP | 29 |
| STC730 | RPG OPM | 439 |
| STC730FM | DDS DSPF | 143 |

Full source listing is not embedded -- the staged source in
01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\ is authoritative.

Key line ranges (STC730): PLIST 46-48; TBLF04 PLIST 51-55; initialisation 57-121;
START mainline 123-298 (teacher validation 136-162; status 174-195; from date 199-219;
leave type 221-239; key routing 244-259; selection 264-294; END 296-298); NEWOPT
303-316; LDSFLE 320-393 (filters 333-346); RTRBAL 397-429.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source in 01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\ |

---

## Appendix D: Program Call Matrix

### D.1 STC730CL

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, &MINLVL(1), &INNBR (in/out), &USRLVL (out), 'STC730', &CANCOD (out), &STRNUM (out), &SPELVL (out) | Authentication + school user resolution |
| 2 | STC730 | &INNBR (INNUMB), &TCHR# = 0 (MTCHR#) | Launch module in menu mode |

### D.2 STC730

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | DAT508 | SCDATE (out) | System date |
| 2 | DAT507 | SCDATE DMY to YMD | CURDTE (current YYYYMMDD) |
| 3 | SST508 | STFNAM, STLNAM, STONAM, name (out) | Teacher full name (delegated init and mainline) |
| 4 | DAT507 | STQDAT YMD to DMY | Quit date display (delegated init and mainline) |
| 5 | TBLF03 | TBLNAM='SAPSTS', TBLVAL (in/out) | Status '?' value fill |
| 6 | TBLF04 | TBLNAM='SAPSTS', TBLVAL=WAPSTS, TBLDSC (out), TBLYN | Status description |
| 7 | TBLF03 | TBLNAM='SAPLVT', TBLVAL (in/out) | Leave type '?' value fill |
| 8 | DAT507 | SFRDTE DMY to YMD | SFRDT8 (From date YYYYMMDD) |
| 9 | SGM525 | SFRDTE, ERRFDT (out) | From date validity |
| 10 | DAT507 | SAPSDT and SAPEDT YMD to DMY | Row start/end dates (per row) |
| 11 | STC731 | INNUMB, SAPPNO | Application detail for I-marked rows |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| Total active calls from STC730CL | 2 (1 distinct program: SGM580, plus the STC730 launch) |
| Total active calls from STC730 | 7 distinct programs (multiple call sites) |
| Unique called programs (whole family) | 9 (SGM580, STC730, DAT508, DAT507, SGM525, SST508, TBLF03, TBLF04, STC731) |

### D.4 Unique Called Programs

SGM580, STC730, DAT508, DAT507, SGM525, SST508, TBLF03, TBLF04, STC731

---

## Appendix E: User Stories and Business Rules (Business View)

### E.1 User Stories Inventory

| ID | Title | Role | Priority | Confidence | Status |
|---|---|---|---|---|---|
| US-001 | Access the Teacher Leave Application Enquiry | Music School Administration staff | P0 | High | Delivered |
| US-002 | Select the Teacher | Music School Administration staff | P0 | High | Delivered |
| US-003 | Filter by Application Status, Start Date, and Leave Type | Music School Administration staff | P1 | High | Delivered |
| US-004 | Show the Leave Type Description | Music School Administration staff | P2 | High | Delivered |
| US-005 | Review the Application List | Music School Administration staff | P0 | High | Delivered |
| US-006 | Page Through the Application List | Music School Administration staff | P1 | High | Delivered |
| US-007 | View Application Detail | Music School Administration staff | P0 | High | Delivered (detail program STC731 not staged) |

### E.2 User Stories Detail

**US-001 -- Access the module.** As a Music School Administration staff user I want to
open the enquiry from the menu so that I can look up leave applications raised by
teachers. Acceptance: SGM580 authentication (School area, level 1) runs in the
controller and resolves the school user number; screen opens with a blank editable
teacher field, blank status captioned "(Blank for all)", blank start date, blank leave
type with a '?' prompt; Cmd01 exits. When opened from another program with a teacher
number, the field is locked and pre-scoped. Business Rules Covered: BR-001, BR-002.
Priority P0; Confidence High.

**US-002 -- Select the teacher.** As a staff user I want to enter a teacher number and
see the name, quit date, and current HL/MC balances so that I know which teacher I am
looking at. Acceptance: blank teacher rejected (ERR,4); non-existent teacher rejected
(ERR,5); valid teacher shows SST508 name, quit date (DMY or blank), and balances summed
over entitlements valid at the current year-month; module is read-only. Business Rules
Covered: BR-004, BR-003, BR-005, BR-006. Priority P0; Confidence High.

**US-003 -- Filter by status, start date, and leave type.** As a staff user I want to
restrict the list by status, start date From, and leave type so that I only see the
applications I need. Acceptance: blank status = all ("(Blank for all)"); status value
not validated; '?' fills from 'SAPSTS'; From date optional and must be valid DDMMYYYY
(ERR,3); one-sided (no To date); blank leave type = all, set type filters the list;
'?' fills from 'SAPLVT'. Business Rules Covered: BR-007, BR-008, BR-009, BR-010.
Priority P1; Confidence High.

**US-004 -- Show the leave type description.** As a staff user I want to enter a leave
type (or use '?') and see its description so that I can confirm the type. Acceptance:
existing type shows SLVDSC in pink; unknown type shows no description and an empty
list; '?' fills from 'SAPLVT' (blank result clears the field); the entered type also
restricts the list. Business Rules Covered: BR-009. Priority P2; Confidence High.

**US-005 -- Review the application list.** As a staff user I want to see the
teacher's applications listed so that I can review their leave history. Acceptance:
rows show App# (blue), type (yellow), start (green)/end dates, start time (red), hours
(4,2, pink), day/hour label ('Hour'/'Day '/blank), reason, status (pink); dates DMY;
status/type/date filters skip non-matching records during the read. Business Rules
Covered: BR-011, BR-008, BR-009. Priority P0; Confidence High.

**US-006 -- Page the list.** As a staff user I want to page forward so that I can
review all applications. Acceptance: 13 rows per page; roll-up (enabled when the read
stops) loads the next page; no rows when no match; forward paging only. Business Rules
Covered: BR-012. Priority P1; Confidence High.

**US-007 -- View application detail.** As a staff user I want to mark a row with I and
open the full detail so that I can inspect the application. Acceptance: I + Enter calls
STC731 with the school user number and the application number; on return the mark is
cleared; any other selection character shows ERR,1 and the mark is not auto-cleared.
Business Rules Covered: BR-013. Priority P0; Confidence High.

### E.3 Business Rules Catalog

| ID | Rule (business language) | Category | Priority | Testable |
|---|---|---|---|---|
| BR-001 | Authentication: SGM580 School area level 1 in controller; school user resolved and passed through | Security | P0 | Yes |
| BR-002 | Two entry modes: menu (field changeable) / delegated (field locked, pre-loaded) | Interface | P0 | Yes |
| BR-003 | HL and MC balances = sum of entitlement balances valid at the current year-month | Calculation | P1 | Yes |
| BR-004 | Teacher number mandatory and must exist | Validation | P0 | Yes |
| BR-005 | Teacher name (SST508) and quit date displayed for an existing teacher | Display | P1 | Yes |
| BR-006 | Module is strictly read-only | Data integrity | P0 | Yes |
| BR-007 | Status filter: blank = all; value not validated (validation disabled) | Query | P0 | Yes |
| BR-008 | Start date From: optional, valid DDMMYYYY, one-sided (no To date) | Validation | P1 | Yes |
| BR-009 | Leave type: blank = all; filters list; description shown; '?' fills from 'SAPLVT' | Query | P1 | Yes |
| BR-010 | Status '?' fills from 'SAPSTS'; description shown via 'SAPSTS' table | Display | P1 | Yes |
| BR-011 | List scoped to the selected teacher (SETLL on teacher number) | Query | P0 | Yes |
| BR-012 | Subfile pages of 13 rows; roll-up; forward paging only | UI | P1 | Yes |
| BR-013 | 'I' selection opens STC731 with school user + application number; invalid marks not auto-cleared | Interface | P0 | Yes |

Full business-view documents: STC730-Business-Rules-Wiki.md and
STC730-User-Stories.md in the same folder.

---

*End of STC730 Complete Functional Specification*
