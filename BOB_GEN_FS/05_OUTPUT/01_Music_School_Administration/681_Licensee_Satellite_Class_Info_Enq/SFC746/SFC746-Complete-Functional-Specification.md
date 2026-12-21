# SFC746 -- Licensee/Satellite Class Info Enq
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.2) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

**Licensee/Satellite Class Info Enq** (menu S681) is a read-only subfile
enquiry for the franchise (licensee/satellite) class network. The user may
restrict the list by Franchise ID, CrseUnitCode, Teacher# and Class Sts
(`?` or blank = all), may start the listing from a Class number, browses 13
rows at a time (F11 pages forward, F3 re-searches), and on Enter can open
the class detail view for any row marked `I` (program **SFC747**, called
in-job) -- or, when the panel was launched with real search parameters by
another program, return one `X`-marked row (franchise id, location, class
number) to that caller. F1 (Cmd 01 = Return) exits at any time.

The controller `SFC746CL` gates entry through the family authorization
program `SGM580` (user group 'SCH', minimum level 1, **PRGNM = 'SFC746'** --
identical to the program actually called; no cross-naming quirk) and then
calls the panel in-job. **No batch job is submitted and nothing is
printed**: the staged CLP contains no SBMJOB, no MSGJOBQ and no OVRPRTF; the
module's only output is the on-screen subfile.

`SFC747` (the `I` detail view) and the DDS of SFCMST/SFRCLS/STCMST/ECMMBR
are **not staged** -- their content is "Unable to determine from source
code."

**Headline finding (also BR-12 in section 8):** the staged controller and
the staged panel disagree on the parameter interface. `SFC746` declares
FIVE entry parameters (INNUMB, ITMYM, FID, SCHSTR, CLASS# -- the first two
added 05/02/2015) while `SFC746CL` passes only THREE (&FID=999, &STR=999,
&CLS=99999999). Positionally, the CLP values land in INNUMB/ITMYM/FID, so
the sentinel "no filter" test (FID=999 AND SCHSTR=999 AND
CLASS#=99999999) can never pass from the menu: the panel lands in select
mode, the franchise filter holds the sentinel value 99999999, and no rows
are listed. The CLP's default values are exactly the RPG sentinels for
FID/SCHSTR/CLASS#, proving the CLP predates the 05/02/2015 PLIST change.
Reported as coded; reconciliation is required.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SFC746CL.CLP | 33 | Controller: SGM580 auth gate, call of SFC746 with 3 sentinel parameters (interface mismatch, see above) |
| SFC746.RPG | 342 | Subfile search panel: sentinel mode test, MENUCTL captions, franchise/status validation, page loader over SFRCLS, teacher/member name resolution, I/X selection |
| SFC746FM.DSPF | 140 | Display file: SCRN1 (control), SCRN2 (13-row subfile), SCRN3 (legend/error line) |

Column-7 audit ground truth (project rule: a line is a comment only if
column 7 is '*' or '-'): SFC746.RPG 342 lines, column-7 '*' = 132 comment
lines, column-7 '-' = 0. Twenty-three non-ASCII bytes exist in the staged
file: 4 x 0x9B at column 5 on lines 6-9, 18 x 0x9A at column 5 on lines
10-15, 27, 29, 64, 122-124, 148, 323-325, 334-335, and 1 x 0x88 at column 2
on line 150 -- all sit in the sequence-number area (columns 1-5) of column-
7 '*' comment lines or of the E-list data area (line 335); no active
statement contains a non-ASCII byte, so no active line was misread as a
comment and no comment as code. SFC746CL.CLP: 33 lines, 0 non-ASCII bytes.
SFC746FM.DSPF: 140 lines, 0 non-ASCII bytes. Appendix B normalizes those
bytes to '?'.

### 1.2 Scope

In scope: the authorization gate, the sentinel browse/select mode logic,
the panel's search options and validations, the page loader and its row
filters, the name resolution (teacher vs common member), the `I`/`X`
selection passes, and the CLP/RPG interface mismatch. Out of scope / not
traceable: SFC747 itself, the record structures of SFCMST/SFRCLS/STCMST/
ECMMBR (DDS not staged), and any caller of the `X` return path -- where
those internals matter this document states: "Unable to determine from
source code."

## 2. Program Overview

### 2.1 SFC746CL (CLP, controller, 33 lines)

1. Declares 14 variables (lines 4-17); `&PRGNM` carries the constant
   'SFC746' (line 15), `&MINLVL` is packed 1-digit value 1 (line 8), and the
   three call parameters are `&FID` 3-digit 999, `&STR` 3-digit 999,
   `&CLS` 8-digit 99999999 (lines 4-6). `&INCNTR` (line 7), `&NAME` (line
   9) and `&CMD` (line 11) are declared but never used (dead declarations).
2. `RTVUSRPRF RTNUSRPRF(&ASUSR)` puts the signed-on profile into &ASUSR
   (line 22).
3. Authorization: `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR
   &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)` (lines 23-24). Per the staged
   SGM580 entry PLIST these are: user group, AS/400 id, min access level,
   OUT JDA user id (into &INNBR), OUT access level, program name, cancel
   code, school number slot, special level slot.
4. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- any other reply
   skips everything (line 25).
5. Accept path: `CALL PGM(SFC746) PARM(&FID &STR &CLS)` (line 31). END
   label: plain ENDPGM (line 33). Note: &INNBR (the JDA user number
   returned by SGM580) is captured but never passed on -- the three
   sentinel values are passed instead.

**Auth pattern: SGM580, PRGNM = 'SFC746'** -- identical to the program
actually called; no cross-naming quirk in this module (contrast the
SGM664CL/SFC764-family notes). **Batch job: none** -- no SBMJOB, no
job-queue lookup, no MSGJOBQ, no OVRPRTF; work runs in-job.

### 2.2 SFC746 (OPM RPG, 342 lines)

| Aspect | Value |
|---|---|
| Files | SFC746FMCF (E WORKSTN KINFDS INFDS); subfile record `RRN KSFILE SCRN2`; MENUCTL (IF E, UC); SFCMST (IF E K); SFRCLS (IF E K); STCMST (IF E K); ECMMBR (IF E K) -- all externally described; FRCLSL1/RSFRCLS/FCSTR commented out (2017 school removal, RPG 21-23) |
| E-lists | ERR: 1 set, procedure 1, display position 20, hold 70 (line 28); 7 messages initialized (lines 336-342) |
| DS | INFDS: SFLLOC at display-file positions 378-379 (lines 30-31) |
| *ENTRY PLIST | INNUMB 5 0; ITMYM 6 0; FID 3 0; SCHSTR 3 0; CLASS# 8 0 (lines 33-38; INNUMB/ITMYM/CLASS# added 05/02/2015) |
| Keys | KEYS1 KLIST (FID, SCHSTR) -- orphaned: its only consumer, CHAIN FCSTR, is commented out (lines 40-42, 56-58) |
| Start-up | Sentinel test: FID=999 AND SCHSTR=999 AND CLASS#=99999999 -> zero the three, 61='0' (browse); else 61='1' (select) (44-53); school-name block commented out (55-58); OPEN/CHAIN 1/CLOSE MENUCTL, indicator 99 unchecked (60-62); CALL DAT508 -> SCDATE (66-67); TIME -> TTIME (69); CALL DAT507 SCDATE DMY->YMD -> OTDATE -> CURDTE (71-76); MOVEL CURDTE(1:6) -> CURYM (78); SCRNSZ=14 (80); RRN=SAVRRN=0 (81); CLS#=0 (83); EXSR NEWOPT (85); SFSTRT=1 (86) |
| Panel loop | START TAG (88): SFSTRT=1, WRITE SCRN3, EXFMT SCRN1, clear indicators 21-26 (92) and 31-32 (93), blank ERROR (94); KA exit (96); FID validation (98-109); WCLSTS validation (125-147); SFSTRT=SFLLOC (149); F3->NEWOPT (154-157); F11->LDSFLE (160-163); N51->START (168); changed-row scan (170-185); Enter selection pass (195-217); GOTO START (219) |
| NEWOPT (228-240) | RRN=0, SAVRRN=0, SETON 50 (SFLCLR), WRITE SCRN1, SETOF 50/51/55, SETLL SFRCLS at CLS# (236), EXSR LDSFLE |
| LDSFLE (244-322) | RRN seeded from SAVRRN (246); `1 DO SCRNSZ` (248) with NXTREC TAG (250); READ SFRCLS (55=EOF) (252); row filters FID/WTCH#/WCLSTS/CRSCDE (255-278); DAT507 start date YMD->DMY -> SDATE (280-285); DAT507 end date SFCCED -> ENDDTE (288-295); name resolution SFCTTY '1' -> STCMST else ECMMBR (297-307); N51 -> SETON 51 (309); RRN+1 (310); WRITE SCRN2 (312); GOTO NXTREC (314); SFSTRT=SAVRRN=RRN (319-320) |
| GETFRC (326-331) | BEGSR defined but never called; body: SETOF 99, CHAIN FCSTR commented out (10037), MOVEL SFLOCD SCHNAM commented out -- dead subroutine |
| Exit | END TAG: SETON LR, RETRN (221-223) |

### 2.3 SFC746FM.DSPF (140 lines)

Three record formats on a 24x80 *DS3 display file (CHGINPDFT(CS),
MSGLOC(24), PRINT, lines 5-7):

- **SCRN2** (subfile, lines 11-38; KEEP): one row per class -- Sel
  (SEL 1A, input, col 2, DSPATR(RI)+DSPATR(PC) under indicator 31), Class#
  (SFCCL# 8Y 0, col 4, blue), Frch ID (SFCLID 3Y 0, col 13, red), Str
  (SFCLOC 3Y 0, col 17, red), Course (SFCRSE 8A, col 21), Day (SFCDAY 1A,
  col 30, blue), Start (SDATE 8Y 0, col 32, pink, EDTWRD '  /  /    '),
  End (ENDDTE 8Y 0, col 43, yellow), Start Time (SFCSTI 4Y 0, col 54),
  Teacher No (SFCTCH 5Y 0, col 60, white), Name (TNAME 13A, col 66), Sts
  (SFCSTS 1A, col 80, red); hidden: SFCCS#, SFCCSD, SFCGME, SFCCDT, SFCETI.
- **SCRN1** (control, SFLCTL(SCRN2), lines 41-127): SFLSIZ(0014),
  SFLPAG(0013), CF01, ROLLUP(03), CHANGE(02), KEEP, BLINK, OVERLAY;
  SFLDSP when 50 off AND 51 on, SFLDSPCTL when 50 off, SFLCLR when 50 on,
  SFLRCDNBR SFSTRT (lines 43-54). Header: literal 'SFC746' (1,2, white),
  CTLCTR from MENUCTL (1,18, reverse image), fixed title "Licensee Class
  Information Enquiry" (2,18, two-line literal, reverse image), "Date:" +
  SCDATE 8Y 0 (1,71, yellow, highlighted, EDTWRD '  /  /    '), "Time:" +
  TIME built-in (2,71, yellow). Column legend rows 6-8 (Sel / I, Cls /
  Class#, Frch / ID, Str / Num, Course / Code, Day, Start / Date, End /
  Date, Start / Time, Teacher / No, Name, Sts). Search panel: "Start
  From:" (2,2, highlighted); "Franchise ID:" (3,25) + FID 3Y 0 input
  (3,39, EDTCDE(Z), RI+PC on 22) + FNAME 35A output (3,43); "CrseUnitCode:"
  (4,25) + CRSCDE 8A input (4,39, RI+PC on 24) + CRSU# 6Y 0 output (4,48,
  never set by the program); "Or" (3,20); "Teacher#....:" (5,25) + WTCH#
  5Y 0 input (5,39, RI+PC on 23); "Class Sts :" (5,48) + WCLSTS 1A input
  (5,60, RI+PC on 25) + literal '?' (5,62, blue) + "(Blank for all)"
  (5,64).
- **SCRN3** (legend/error, lines 129-140; KEEP): CTLSCR from MENUCTL
  (22,2, white), "Cmd 01 = Return" (23,2, white), "I = View Licensee
  Class" (23,27, white), "X = Sel Licensee Class" (24,27, green, shown only
  when indicator 61 is on), ERROR 60A (21,10, red).

## 3. Functional Specification

### 3.1 What the module does (business language)

- Lists the licensee/satellite classes of the franchise network in a
  13-row paginated subfile.
- Lets the user narrow the list by franchise, course unit code, teacher
  number and class status, and start the listing at a chosen class number.
- Before listing, certifies that a typed franchise id exists (echoing its
  name) and that a typed class status is a valid code (or `?`/blank = all).
- Opens the class detail view (SFC747) for rows marked `I`; in select mode
  returns one `X`-marked row to the calling program.
- Runs entirely in the user's interactive job; writes no data; spools
  nothing.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Franchise ID | FID | 3Y 0 EDTCDE(Z) | no (0 = all; else must exist) | BR-04 (V1), BR-06 F1 |
| Class# (Start From) | CLS# | 8Y 0 EDTCDE(Z) | no (0 = beginning) | BR-07 |
| CrseUnitCode | CRSCDE | 8A | no (blank = all) | BR-06 F5 |
| Teacher# | WTCH# | 5Y 0 EDTCDE(Z) | no (0 = all) | BR-06 F3 |
| Class Sts | WCLSTS | 1A (`?`/blank = all) | domain-checked | BR-05 (V2), BR-06 F4 |
| Row mark | SEL | 1A (`I` / `X`) | per mode | BR-09/BR-10/BR-11 (V3) |

### 3.3 Processing (key paths)

- **F3 (change)**: subfile cleared, SFRCLS re-SETLL at the current Class#,
  first page reloaded (NEWOPT).
- **F11 (rollup)**: next page loaded below the current rows (LDSFLE).
- **Enter**: changed rows are scanned for illegal marks (ERR,1 in browse
  mode); then each loaded row is re-read by record number -- `I` calls
  SFC747 (INNUMB, SFCCL#) and clears the mark; `X` (select mode only)
  returns SFCLID/SFCLOC/SFCCL# as FID/SCHSTR/CLASS# and ends the program.
- **F1**: immediate return.

### 3.4 Outputs

- The on-screen subfile (13 rows x 12 columns per row layout in section
  2.3).
- One or more in-job calls of SFC747 for `I`-marked rows (detail content:
  "Unable to determine from source code.").
- In select mode, three return parameters to the caller.
- No database writes; no submitted batch jobs; no print spool.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S681 (menu number not confirmed from source) | entry |
| Controller | SFC746CL | SGM580 auth + call with 3 sentinel parameters |
| Presentation | SFC746FM.SCRN1/SCRN2/SCRN3 | control form, 13-row KEEP/OVERLAY subfile, legend/error form |
| Application logic | SFC746.RPG | mode test, validation, page loader, name resolution, selection passes |
| Data access | SFCMST/SFRCLS/STCMST/ECMMBR/MENUCTL (read-only) | no writes |
| Services | SGM580 (auth), DAT508 (date), DAT507 (date format, 3x), TBLF03/TBLF04 (table lookups) | family utilities |
| Detail engine | SFC747 | NOT STAGED |

## 5. Process Flow

```mermaid
flowchart TD
  A[Menu S681] --> B[SFC746CL RTVUSRPRF]
  B --> C{SGM580 returns OK}
  C -->|no| Z1[ENDPGM silent exit]
  C -->|yes| D[CALL SFC746 with 999 999 99999999]
  D --> E{Sentinel test FID 999 AND SCHSTR 999 AND CLASS# 99999999}
  E -->|all match| E1[Browse mode, 61=0, fields zeroed]
  E -->|else| E2[Select mode, 61=1]
  E1 --> F[Startup: MENUCTL rec1, DAT508 date, dead date fields]
  E2 --> F
  F --> G[SETLL SFRCLS at Class#, load first page of 13 rows]
  G --> H[EXFMT SCRN1]
  H -->|F1| Z2[SETON LR return, nothing written]
  H --> I{Franchise id in SFCMST and class status in SZSTSF}
  I -->|no| M[ERROR message, indicator, redraw]
  M --> H
  I -->|yes| J{Key pressed}
  J -->|F3 change| K[NEWOPT clear subfile, reload from Class#]
  K --> H
  J -->|F11 rollup| L[LDSFLE load next page]
  L --> H
  J -->|Enter, list empty| H
  J -->|Enter, rows marked| N{Mark code}
  N -->|not I in browse mode| O[ERR,1 select by I only, redraw]
  O --> H
  N -->|I| P[CALL SFC747 with class number, clear mark]
  P --> H
  N -->|X in select mode| Q[Return id location class number to caller]
  Q --> Z2
  N -->|none marked| H
```

Figure 1 -- process flow (render separately).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | CLP: &CANCOD *NE 'OK' after SGM580 | GOTO END -- no screen, no processing | CLP 25, 33 |
| D2 | RPG: FID=999 AND SCHSTR=999 AND CLASS#=99999999 | zero the three fields; 61='0' (browse) | RPG 44-53 |
| D3 | RPG: otherwise | 61='1' (select) | RPG 51-52 |
| D4 | *INKA (F1) on | GOTO END (SETON LR) | RPG 96, 221-223 |
| D5 | FID NE 0 AND CHAIN SFCMST miss (ind 95) | ERR,5 + indicator 22, redraw | RPG 102-107 |
| D6 | WCLSTS = '?' | TBLF03 lookup (SZSTSF, blank value); WCLSTS becomes blank | RPG 125-132 |
| D7 | WCLSTS NE blank AND TBLF04 TBLYN NE 'Y' | ERR,7 + indicator 25, redraw | RPG 134-147 |
| D8 | *IN02 (F3/CHG) on | EXSR NEWOPT, redraw | RPG 154-157 |
| D9 | *IN03 (F11/ROLLUP) on | EXSR LDSFLE, redraw | RPG 160-163 |
| D10 | indicator 51 on (no rows) | GOTO START (skip selection) | RPG 168 |
| D11 | changed row: SEL NE blank AND SEL NE 'I' AND 61='0' | ERR,1 + indicator 31, UPDAT, redraw | RPG 173-181 |
| D12 | Enter; loaded row SEL='I' | CALL SFC747 (INNUMB, SFCCL#); blank SEL; UPDAT | RPG 199-207 |
| D13 | Enter; loaded row SEL='X' AND 61='1' | FID=SFCLID, SCHSTR=SFCLOC, CLASS#=SFCCL#; GOTO END | RPG 208-214 |
| D14 | LDSFLE row: FID NE 0 AND FID NE SFCLID (or WTCH# NE 0 AND NE SFCTCH; or WCLSTS NE blank AND NE SFCSTS; or CRSCDE NE blanks AND NE SFCRSE) | skip row | RPG 255-278 |
| D15 | row: SFCTTY='1' -> CHAIN STCMST by SFCTCH; miss (ind 91) -> fallback name; else -> CHAIN ECMMBR by SFCGME, name EMBNAM | row name resolved | RPG 297-307 |

Indicator map: 1 = Enter; 21 = Class# field (RI+PC, never SETON in active
code); 22 = Franchise ID field (ERR,5); 23 = Teacher# field (never SETON in
active code); 24 = CrseUnitCode field (never SETON in active code); 25 =
Class Sts field (ERR,7); 31 = subfile Sel column (ERR,1); 50 = SFLCLR; 51 =
"rows loaded" (drives SFLDSP); 55 = EOF of SFRCLS read; 61 = 0 browse / 1
select mode; 91 = STCMST chain miss; 95 = SFCMST chain miss; 97 = ECMMBR
chain result (unchecked); 98 = CHAIN SCRN2 miss; 99 = MENUCTL chain
(unchecked) and READC end-of-subfile. `MOVEA '000000' *IN,21` clears 21-26
and `MOVEA '00' *IN,31` clears 31-32 after every EXFMT (RPG 92-93).
Function keys: *INKA = F1 (the screen's "Cmd 01"), CHANGE(02) = F3,
ROLLUP(03) = F11; *INKB (F2), *INKE (F5) and *INGK (F7) are enabled by the
display file but untested -- they fall through exactly like Enter (the
"<F7 = ACCEPT>" comment at RPG line 193 has no F7 logic behind it).

## 7. State Transitions

The module keeps no persistent state: nothing is written, nothing is
queued. Lifecycle of one invocation: AUTH (SGM580 'OK' or abort) -> MODE
(sentinel test sets browse '0' or select '1', one-shot) -> PANEL loop
(screen repeatedly revalidated; the subfile accumulates pages until F3
clears it) -> either F1-exit, or (Enter with an `X` mark in select mode) ->
return parameters to the caller, or (Enter with `I` marks) -> one SFC747
call per marked row, staying in the loop. Indicators (61, 51, 55, 21-26,
31) are the only intra-session state and are reset at the start of every
pass.

## 8. Business Rules

# Licensee/Satellite Class Info Enq
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S681 | Primary Program: SFC746 | Controller: SFC746CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the
**Licensee/Satellite Class Info Enq** module (menu S681). The module is a
subfile enquiry screen: the user optionally restricts the list by Franchise
ID, Course Unit Code, Teacher number and Class Status, may start the listing
from a given Class number, browses 13 rows at a time, and can either open the
detail view of a class (mark a row `I` and press Enter) or, when the program
was launched by another program, return one selected class to that caller
(mark a row `X`).

The module is completely read-only: it reads the franchise master, the
franchise class file, the teacher master and the common member master, and
writes nothing. The class detail itself is produced by the program **SFC747**,
which is **not staged** -- what SFC747 shows is "Unable to determine from
source code."

**Source-level defect to be aware of (BR-12):** the staged controller
`SFC746CL` passes three parameters to `SFC746`, whose parameter list now has
five. As staged, the menu path cannot satisfy the program's "no filter"
sentinel test and the franchise filter arrives holding the sentinel value
99999999, so no class rows are displayed. The CLP default values (999, 999,
99999999) match the RPG sentinel logic exactly, which shows the CLP was
written for the earlier three-parameter interface and was not updated when
the parameter list grew on 05/02/2015.

The content is derived strictly from the staged source:

- `SFC746CL.CLP` (controller, 33 lines)
- `SFC746.RPG` (subfile search panel, 342 lines)
- `SFC746FM.DSPF` (display file, 140 lines, 3 record formats: SCRN1, SCRN2,
  SCRN3)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation
13. Modification History

## 1. System Overview

Licensee and Satellite outlets are franchise music schools operated under
Yamaha. Every such outlet runs classes recorded in the franchise class file
`SFRCLS`. This module lets an authorised user **enquire on the class
information** of the franchise network: who runs which class, for which
course unit, on which day, between which start and end dates, taught by which
teacher (or which common-membership group), and in which status.

The screen is a classic green-screen subfile (13 visible rows) with search
options at the bottom:

- **Franchise ID** (3 digits) -- the outlet; when entered it must exist in
  the franchise master `SFCMST` and its name is echoed on the screen.
- **Class#** (8 digits, "Start From") -- the listing starts at this class
  number; it is a starting position, not an equality match.
- **CrseUnitCode** (8 characters) -- exact course-unit code filter.
- **Teacher#** (5 digits, offered with "Or") -- exact teacher number filter.
- **Class Sts** (1 character, with the legend `?` and "(Blank for all)") --
  class status filter; `?` and blank both mean "all".

Row columns shown for each class: Sel, Class number, Franchise ID, outlet
location (Str), Course code, Day, Start date, End date, Start time, Teacher
number, teacher/member Name, and Sts (class status).

Function keys actually programmed: F1 (Cmd 01 = Return) exits; F3 (the CHG
key, indicator 02) runs a new search with the current option values; F11
(the ROLLUP key, indicator 03) loads the next page; plain Enter processes the
row marks (`I` / `X`). The on-screen legend "Cmd 01" maps to F1. F2, F5 and
F7 are enabled by the display file but are not tested in the program (a
commented-out "F7 = ACCEPT" note survives in the source); they behave like
plain Enter: validation runs, then the screen redraws.

Everything runs synchronously in the user's own job -- the controller submits
no batch job (no SBMJOB, no MSGJOBQ, no print override at all).

## 2. How to Access This Module

The module is reached from the Licensee/Satellite menu as option **S681**
(exact menu number and menu file: Unable to determine from source code.). The
menu calls the controller `SFC746CL`, which authorises the user and then runs
the panel `SFC746`.

**Authorization call.** `SFC746CL` retrieves the signed-on profile
(`RTVUSRPRF RTNUSRPRF(&ASUSR)`, line 22) and calls the family gate:
`CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD
&STRNUM &SPELVL)` (lines 23-24) with user group `SCH`, minimum access level
1 and `&PRGNM = 'SFC746'` -- the program name matches the called program
exactly (no cross-naming quirk). If the returned cancel code is not 'OK' the
controller ends without showing anything (line 25, END at line 33). GETUSR is
not used. **Batch job: none** -- the controller contains no SBMJOB/MSGJOBQ;
work runs in-job.

The controller then calls `CALL PGM(SFC746) PARM(&FID &STR &CLS)` (line 31)
with the three variables initialised to 999, 999 and 99999999 (lines 4-6).
See BR-12 for the interface mismatch with the staged RPG.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchise administration user, I want to browse the classes
  of the franchise network in a paginated list.
- **US-02** As a user, I want to narrow the list by franchise, course unit,
  teacher, class status, and start from a class number.
- **US-03** As a user, I want to page forward through a long list.
- **US-04** As a user, I want to open the detail view of a class by marking
  it `I`.
- **US-05** As a calling program, I want to return one selected class
  (franchise id, location, class number) by marking it `X`.
- **US-06** As a user, I want a franchise ID I type to be checked against the
  franchise master and its name echoed.
- **US-07** As a user, I want the Class Sts field to accept only valid
  status codes (or `?`/blank for all).
- **US-08** As a user in browse mode, I want the system to refuse any row
  mark other than `I`.
- **US-09** As a security administrator, only authorised SCH users with the
  required access level must be able to reach this screen.
- **US-10** As a user, F1 must let me leave without changing anything.

## 4. Business Rules

### BR-01 -- Entry is gated by the school-user authorization check
The controller calls `SGM580` (class 'SCH', minimum level 1, `PRGNM
'SFC746'`) before anything else; any reply other than cancel code 'OK' ends
the controller immediately (SFC746CL.CLP lines 22-25, 33). SGM580 (staged)
validates the signed-on profile against the user master MENUPRF, the school
user master SCHUSR, the user access rows SCHUAL and the program access level
of PRGNM in SCHPAL. &INNBR (declared 5-digit, initial 0) receives the
internal JDA user number SGM580 returns, but the controller never passes it
on (it passes &FID, &STR, &CLS instead -- see BR-12).

### BR-02 -- The work runs in-job; no batch submission anywhere
The staged CLP contains no `SBMJOB`, no job-queue lookup, no `MSGJOBQ` and no
`OVRPRTF`. After the authorization check it simply calls
`CALL PGM(SFC746) PARM(&FID &STR &CLS)` (line 31). Nothing is printed by this
module at all: the only output is the on-screen subfile (the display file
carries the PRINT keyword, so a screen print can be taken, but the program
itself spools nothing).

### BR-03 -- Browse mode vs select mode is decided by the entry parameters
At start-up the panel tests the three search parameters against the sentinel
"no filter" values: FID = 999 AND SCHSTR = 999 AND CLASS# = 99999999. If all
three match, the fields are zeroed and indicator 61 is set to '0' (browse
mode); otherwise indicator 61 is set to '1' (select mode) (SFC746.RPG lines
44-53, change mark 05025). In browse mode the screen legend "X = Sel
Licensee Class" is hidden (DSPF SCRN3 shows it only when indicator 61 is on,
line 139) and only the `I` mark is accepted (BR-11). In select mode the
calling program supplied real values and one row can be selected back via
`X` (BR-10).

### BR-04 -- A non-zero Franchise ID must exist in the franchise master
On every pass through the main loop, if FID is not zero it is chained in
`SFCMST` (input-only, keyed); a miss displays ERR,5 "Franchise ID not exits,
please check." (typo verbatim) with reverse-image + cursor-position on the
Franchise ID field (indicator 22) and re-displays (SFC746.RPG lines 98-109).
On a hit the franchise name SFFRDS is moved to FNAME and shown next to the
field. FID = 0 is silently accepted and means "all franchises" -- the dead
message ERR,2 "Franchise ID must not be blank." is never triggered, and there
is no separate blank check.

### BR-05 -- Class Sts domain: valid table code, `?` or blank
If Class Sts (WCLSTS) is `?` it is converted to blank by a table lookup in
the class status table `SZSTSF` (TBLF03 with a blank value, SFC746.RPG lines
125-132) -- both `?` and blank mean "all statuses". Any other non-blank value
must be a valid code in `SZSTSF`: TBLF04 is called and must answer TBLYN =
'Y', else ERR,7 "Please eneter a valid class status or blank." (typo
verbatim) with indicator 25 (lines 134-147).

### BR-06 -- The active row filters in the page loader
When a page is loaded from `SFRCLS` (subroutine LDSFLE), a row is kept only
if it passes ALL of the following (SFC746.RPG lines 255-278):

| # | Option field | Row field | Applied when |
|---|---|---|---|
| F1 | Franchise ID (FID) | SFCLID | FID is not 0 |
| F2 | (school id -- removed 2017, commented out) | SFCLOC | never (dead) |
| F3 | Teacher# (WTCH#) | SFCTCH | WTCH# is not 0 |
| F4 | Class Sts (WCLSTS) | SFCSTS | WCLSTS is not blank |
| F5 | CrseUnitCode (CRSCDE) | SFCRSE | CRSCDE is not blank |

The school filter (SCHSTR vs SFCLOC) was removed on 10/03/2017 and is
commented out (lines 260-263); SCHSTR survives only as a return parameter on
the `X`-exit path (BR-10) and as an unused input parameter.

### BR-07 -- Class# is a starting position, not a match
The Class# field ("Start From", SFC746FM line 96) is used as the SETLL start
key of `SFRCLS` in subroutine NEWOPT (SFC746.RPG line 236): the listing
begins at that class number (0 = beginning of file) and then pages forward.
It is not used in the row filters of BR-06, so "Class# 500" lists all
matching classes from 500 upward, not class 500 alone.

### BR-08 -- What each row displays, and how the names are resolved
Each kept row is written to the subfile with: class number SFCCL#, franchise
id SFCLID (red), location SFCLOC (red), course code SFCRSE, day SFCDAY, start
date and end date converted from YMD to DMY display via DAT507 (SFC746.RPG
lines 280-295; the end date uses SFCCED, fixed on 18/03/2015 when the
previously-used SFCCDT was commented out), start time SFCSTI, teacher number
SFCTCH, status SFCSTS (red), and a resolved Name:

- If teacher type SFCTTY = '1' the row names an individual teacher: the
  teacher number is chained in `STCMST`. On a miss (indicator 91) the name
  is built from STFNAM + the first character of STLNAM + the first character
  of STONAM -- fields of a record that was not loaded, so in practice blank
  or stale (SFC746.RPG lines 297-303, quirk noted in section 11).
- Otherwise the row names a common-membership group: SFCGME is chained in
  `ECMMBR` and the member name EMBNAM is displayed (lines 305-306).

### BR-09 -- `I` opens the class detail view (SFC747)
On Enter, every loaded row with SEL = 'I' is re-read by record number and the
program calls `CALL 'SFC747'` with the parameter INNUMB and the row's class
number SFCCL# (SFC746.RPG lines 195-207). Before the call NEWYM is zeroed
(vestigial -- never used elsewhere). After the call returns, the mark is
blanked and the subfile row updated, so the user stays on the list. SFC747
is **not staged**: what the detail view shows is "Unable to determine from
source code." The screen legend reads "I = View Licensee Class".

### BR-10 -- `X` returns the selected class to the caller (select mode only)
If SEL = 'X' AND indicator 61 = '1' (select mode, BR-03), the program moves
the row's values into the entry parameters -- franchise id SFCLID into FID,
location SFCLOC into SCHSTR, class number SFCCL# into CLASS# -- and returns
to the caller immediately (LR on) (SFC746.RPG lines 208-214, 221-223, change
mark 05025). This makes SFC746 usable as a "pick a class" panel for other
programs. The legend "X = Sel Licensee Class" is visible only in this mode.
What the caller does with the three returned values: "Unable to determine
from source code." (no caller is staged).

### BR-11 -- In browse mode only `I` may be marked
Before the Enter selection pass, the changed rows are scanned (READC): any
non-blank mark that is not 'I' while indicator 61 = '0' displays ERR,1
"Please select by 'I' only." with the selection column reverse-imaged
(indicator 31) and re-displays (SFC746.RPG lines 170-185, change mark 05025).
In select mode (61 = '1') an 'X' mark passes this gate and is handled by
BR-10.

### BR-12 -- Defect as staged: the controller and the panel disagree on the
parameter list
`SFC746` declares FIVE entry parameters: INNUMB (5S0), ITMYM (6S0), FID
(3S0), SCHSTR (3S0), CLASS# (8S0) (SFC746.RPG lines 33-38; INNUMB/ITMYM/
CLASS# added on 05/02/2015 per change mark 05025). `SFC746CL` passes only
THREE: PARM(&FID &STR &CLS) with defaults 999, 999, 99999999 (lines 4-6, 31).
Positionally, &FID lands in INNUMB, &STR in ITMYM and &CLS in FID; SCHSTR and
CLASS# arrive blank (zero). Consequences as staged:

1. The sentinel test (FID=999 AND SCHSTR=999 AND CLASS#=99999999, line 44)
   can never pass, because SCHSTR/CLASS# are zero -- indicator 61 is '1'
   (select mode) even from the menu.
2. The franchise filter (BR-06 F1) is active with FID = 99999999 (the exact
   value stored after passing 99999999 into a 3-digit numeric parameter:
   Unable to determine from source code), which matches no real franchise id,
   so the subfile loads no rows via the menu path.
3. The CLP's own defaults (999 / 999 / 99999999) are precisely the RPG
   sentinels for FID / SCHSTR / CLASS# -- evidence the CLP was written for
   the pre-05/02/2015 three-parameter interface and was never updated.

Reported as coded: with the staged pair, menu S681 effectively displays an
empty list with the "X = Sel Licensee Class" legend visible but nothing to
select. Reconciliation (either pass 5 parameters from the CLP or trim the
PLIST) is required for the module to work as designed.

### BR-13 -- Key handling: F1 exits, F3 re-searches, F11 pages, Enter selects
- F1 (Cmd 01 = Return): the first branch after every EXFMT is `KA GOTO END`
  -- immediate return, nothing written (SFC746.RPG line 96).
- F3 (CHANGE, indicator 02): NEWOPT clears the subfile (indicator 50 =
  SFLCLR), re-SETLLs `SFRCLS` at the current Class# and reloads the first
  page (lines 154-157; NEWOPT lines 228-240).
- F11 (ROLLUP, indicator 03): LDSFLE loads the next page below the rows
  already displayed (lines 160-163; the loader seeds its record counter from
  SAVRRN, line 246).
- Enter (factor '1'): the selection passes (BR-09/BR-10/BR-11), then GOTO
  START re-displays.
- F2, F5, F7 (and other enabled-but-untested keys): no indicator is tested
  for them; they fall through exactly like Enter. The source carries a
  commented-out "<F7 = ACCEPT>" note (line 193) with no corresponding F7
  logic -- it is a vestige.

### BR-14 -- Page size mismatch and the unguarded page loader (latent defect)
SCRNSZ is initialised to 14 (SFC746.RPG line 80) while the subfile holds 13
data rows (SFLSIZ(0014) includes the control record; SFLPAG(0013), DSPF
lines 43-44). The loader's `1 DO SCRNSZ` loop returns to its top TAG via
GOTO for every row it keeps (line 314); in OPM RPG the DO counter is
adjusted only when control passes the ENDDO (the EOF path), so the counter
does not cap the number of rows written -- the loop reads `SFRCLS` until
end-of-file. A 14th WRITE to the 13-row subfile would raise a subfile-full
condition that no indicator in the source handles. Exact runtime behaviour
when 14+ rows match one load: Unable to determine from source code. Flagged
as a latent defect; the sibling module SFC742 guards the same pattern
explicitly with a SCRCTR >= SCRNSZ stop, which SFC746 lacks.

### BR-15 -- Screen identity comes from MENUCTL plus fixed literals
MENUCTL is opened, record 1 chained (error indicator 99 not tested) and
closed at start-up (SFC746.RPG lines 60-62; the file is opened with the UC
constrained keyword). Its caption fields print as CTLCTR (top, reverse
image, DSPF line 57) and CTLSCR (bottom, line 132). The program id literal
'SFC746' (DSPF line 55), the fixed title "Licensee Class Information
Enquiry" (lines 62-63), the system date from DAT508 shown DD/MM/YYYY (SCDATE,
line 71; converted for the display via DAT507 DMY-to-YMD, RPG lines 66-76)
and the live TIME (line 68) complete the header.

### BR-16 -- Error line and error-field housekeeping
A 60-character red ERROR line at row 21 carries the message (DSPF SCRN3
line 138). After each EXFMT the panel blanks ERROR and clears indicators
21-26 with `MOVEA '000000' *IN,21` and indicators 31-32 with
`MOVEA '00' *IN,31` (SFC746.RPG lines 92-94; the 31/32 clear added 05/02/
2015). Field error indicators: 21 = Class# (never SETON in active code),
22 = Franchise ID (ERR,5), 23 = Teacher# (never SETON in active code -- the
school block that used it is commented out), 24 = CrseUnitCode (never SETON
in active code), 25 = Class Sts (ERR,7), 31 = the subfile Sel column (ERR,1).
The ERR E-spec (procedure 1, display position 20, hold 70, RPG line 28)
defines the seven message texts listed in section 10.

### BR-17 -- Data entities are read-only here
Every database file used (SFCMST, SFRCLS, STCMST, ECMMBR, MENUCTL -- all
input-only, externally described, SFC746.RPG lines 18-25) is read-only; the
module writes nothing to any file. All state lives in the subfile and
indicators for the duration of one session.

## 5. Process Flow

1. Menu option S681 calls `SFC746CL`: RTVUSRPRF -> SGM580 auth gate (SCH,
   level 1, PRGNM SFC746); not 'OK' -> exit silently.
2. CLP calls SFC746 with (&FID, &STR, &CLS) = (999, 999, 99999999).
3. SFC746 start-up: sentinel test sets browse/select mode (indicator 61);
   MENUCTL record 1 for the captions; DAT508 header date; SCRNSZ = 14;
   CLS# = 0; NEWOPT (SETLL SFRCLS at Class#, load first page).
4. Panel loop: F1 -> exit. Else validate: franchise id exists in SFCMST
   (ERR,5) and class status is valid in SZSTSF (ERR,7); any failure ->
   ERROR line + field highlight + re-display.
5. F3 -> re-search from Class#; F11 -> next page; Enter with an empty
   subfile -> re-display.
6. Enter with marked rows: any non-I mark in browse mode -> ERR,1; each 'I'
   row -> CALL SFC747 (INNUMB, SFCCL#), mark cleared; one 'X' row in select
   mode -> return (SFCLID, SFCLOC, SFCCL#) to the caller and exit.
7. Program returns (LR on); controller ENDPGM.

```mermaid
flowchart TD
  A[Menu S681] --> B[Controller SFC746CL]
  B --> C{SGM580 auth OK}
  C -->|no| Z[End silently]
  C -->|yes| D[CALL SFC746 with 999 999 99999999]
  D --> E[Sentinel test sets browse or select mode]
  E --> F[MENUCTL rec1, DAT508 date, SETLL SFRCLS at Class#]
  F --> G[Load first page into 13-row subfile]
  G --> H[EXFMT SCRN1]
  H -->|F1| Y[Return, nothing written]
  H --> I{Franchise id and class status valid}
  I -->|no| M[ERROR line, field highlight, redraw]
  M --> H
  I -->|yes| J{Key pressed}
  J -->|F3 change| K[New search, reload from Class#]
  K --> H
  J -->|F11 rollup| L[Load next page]
  L --> H
  J -->|Enter, list empty| H
  J -->|Enter, rows marked| N{Mark code}
  N -->|not I in browse mode| O[ERR,1 select by I only, redraw]
  O --> H
  N -->|I| P[CALL SFC747 with class number, clear mark]
  P --> H
  N -->|X in select mode| Q[Return id location class number to caller]
  Q --> Y
  N -->|none marked| H
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | Franchise ID | if not 0, must exist in SFCMST | ERR,5 "Franchise ID not exits, please check." / 22 |
| V2 | Class Sts | `?` means all (converted to blank); otherwise must be a valid code in the SZSTSF table (TBLF04 answers Y) | ERR,7 "Please eneter a valid class status or blank." / 25 |
| V3 | Row mark (browse mode only) | a non-blank mark must be `I` | ERR,1 "Please select by 'I' only." / 31 |

Order of execution is V1, then V2, on every key press that reaches them
(SFC746.RPG lines 99-147); V3 runs during the changed-row scan that follows
the F3/F11/no-detail checks (lines 170-185). V1 short-circuits via
GOTO START on failure. Note: Franchise ID = 0 is NOT an error (it means all
franchises), and there is no separate check that Class Sts / Teacher# /
Course unit are plausible values -- they only filter.

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Franchise master | SFCMST (keyed, input-only; DDS not staged) | Existence check of the 3-digit Franchise ID; name SFFRDS shown on screen |
| Franchise class file | SFRCLS (keyed, input-only; DDS not staged) | The listed rows: SETLL at Class#, sequential read, row filters |
| Teacher master | STCMST (keyed, input-only; DDS not staged) | Teacher name for rows with teacher type '1' (key: teacher number) |
| Common member master | ECMMBR (keyed, input-only; DDS not staged) | Group member name for rows with teacher type other than '1' (key: SFCGME) |
| Class status table | SZSTSF (value table, accessed via TBLF03/TBLF04) | Domain check of the Class Sts option |
| Menu control | MENUCTL (keyed, record 1, constrained) | Screen caption lines CTLCTR/CTLSCR |
| Class detail view | SFC747 (program, NOT STAGED) | Target of the `I` selection |
| User authorization | MENUPRF, SCHUSR, SCHUAL, SCHPAL (read inside SGM580) | Entry gate decision |
| Screen file | SFC746FM | SCRN1 (control), SCRN2 (subfile), SCRN3 (legend/error) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SGM580 | In-program CALL (from CLP) | School-user authorization gate (class SCH, min level 1, PRGNM SFC746) |
| SFC747 | Out (CALL from RPG, on `I` selection, in-job) | Class detail view; receives INNUMB and the class number; **source not staged** |
| DAT508 | Out (CALL from RPG) | System date with century (DDMMYYYY) for the screen header |
| DAT507 | Out (CALL from RPG, 3x) | Date format conversion: header date DMY to YMD; row start/end dates YMD to DMY |
| TBLF03 | Out (CALL from RPG) | Table lookup without validity flag (Class Sts `?` -> blank) |
| TBLF04 | Out (CALL from RPG) | Table lookup with Y/N validity answer (Class Sts domain check) |
| MENUCTL | File read (constrained) | Screen caption lines |

## 9. Security and Authorization

- **Controller-level gate**: SGM580 with user group 'SCH', minimum access
  level 1, program name 'SFC746' (exact match with the program actually
  called -- no PRGNM cross-naming quirk in this module). Cancel code not
  'OK' -> the controller exits with no screen (SFC746CL.CLP lines 22-25).
- SGM580 (staged at 01_SOURCE_FILE\_SUBPROGRAMS) resolves the signed-on
  profile in MENUPRF, checks SCHUSR/SCHUAL for the user's access level and
  SCHPAL for the program access level of 'SFC746'.
- **No per-outlet check in the panel**: any franchise id that exists in
  SFCMST is listed; the only entitlement decision is the SGM580 access level.
  There is no school/region filter anywhere in the staged code.
- Directly CALLing SFC746 skips the auth gate entirely -- the module is only
  correct through SFC746CL.

## 10. Error Messages

| Ref | Text (verbatim from the ERR E-list) |
|---|---|
| ERR,1 | Please select by 'I' only. |
| ERR,2 | Franchise ID must not be blank. (defined but never triggered) |
| ERR,3 | School/School must not be blank. (defined but never triggered -- school removed 2017) |
| ERR,4 | School/School not exist, please check. (defined but never triggered -- school removed 2017) |
| ERR,5 | Franchise ID not exits, please check. (typo "exits" verbatim) |
| ERR,6 | Course Unit Code is not exist, please check. (defined but never triggered in this program) |
| ERR,7 | Please eneter a valid class status or blank. (typo "eneter" verbatim) |

Each E-list record is a 60-character text field; the single-digit number at
the end of each line in the source (RPG lines 336-342) is the element-order
marker outside the text. Only ERR,1, ERR,5 and ERR,7 are ever moved into the
screen ERROR line.

## 11. Known Gaps and Business Risks

1. **CLP/RPG parameter mismatch (BR-12)** -- the most serious finding. As
   staged, menu S681 passes 3 parameters into a 5-parameter PLIST; the
   sentinel test can never pass and the franchise filter holds the sentinel
   99999999, so the list comes up empty and the "X" legend is shown although
   no row can ever be selected. The module as staged is effectively
   non-functional from the menu; the CLP must be reconciled with the 05/02/
   2015 parameter change.
2. **Unguarded page loader (BR-14)** -- SCRNSZ = 14 against a 13-row
   subfile, with the DO counter bypassed by the GOTO-per-row pattern; 14+
   matching rows on one load reach a subfile-full condition with no handler.
   Sibling SFC742 fixed the same pattern with an explicit SCRCTR >= SCRNSZ
   stop; SFC746 never received that guard.
3. **Four dead messages** (ERR,2, ERR,3, ERR,4, ERR,6): leftovers from the
   school (SFCSTR) validation removed on 10/03/2017 and from the course-unit
   master check this program never performed. ERR,2 additionally contradicts
   the design (0 = all franchises is legal).
4. **Teacher name fallback quirk** (BR-08): on a missing teacher the name is
   built from STFNAM + 1 char of STLNAM + 1 char of STONAM of a record that
   was not loaded -- in practice blank or a stale value from a previous row.
5. **SFC747 not staged**: the `I` detail view content, files and layout are
   "Unable to determine from source code."
6. **SFCMST / SFRCLS / STCMST / ECMMBR DDS not staged**: full record layouts
   and key structures cannot be documented; only the CHAIN/SETLL keys and
   the fields referenced by the code are provable.
7. **Vestigial code**: the ITMYM parameter (never referenced), NEWYM (zeroed
   before each SFC747 call only), CURDTE/CURYM/TTIME (computed, never
   shown), the CRSU# output field (never set, always zero), the KEYS1 key
   list (orphaned by the school removal), the GETFRC subroutine (defined,
   never called, body commented out), the "F7 = ACCEPT" comment (no F7
   logic), and CLP variables &INCNTR/&NAME/&CMD (declared, never used).
8. **The 61-mode is invisible to the user in browse mode**: because of
   BR-12 the menu always lands in select mode (X legend visible) -- a user
   who marks X gets nothing (empty list) and no message.

## 12. Considerations for Modernisation

- Reconcile the controller and the panel first (BR-12): either pass the five
  parameters explicitly (INNUMB, ITMYM or a real value, FID, SCHSTR, CLASS#)
  or drop the two leading parameters; keep the sentinel convention
  (999 / 999 / 99999999 = no filter) as the browse-mode contract.
- Cap the page loader at the subfile page size (13) with an explicit row
  counter, matching the SFC742 SCRCTR >= SCRNSZ guard, or move to a
  server-driven page query.
- Remove the four dead messages and the dead parameters/fields, and delete
  or wire up the GETFRC subroutine; single-source the "0 = all" semantics
  that ERR,2 contradicts.
- Make the teacher fallback deterministic (blank name plus a "not found"
  marker instead of stale concatenation).
- The class status domain already lives in the SZSTSF value table; expose the
  valid codes to the screen (table-driven input) instead of free text plus
  an error.
- Keep the read-only contract; if per-outlet authorization is ever required,
  add it at the controller (the panel today has none).

## 13. Modification History

| Date | Change |
|---|---|
| 04/09/2011 | SFC746 written by Tee Chong Hong: "View from All Licencee Class Information, incl monthly detail" (program header, RPG lines 6-9; DSPF SCRN2 %%TS 20111006 TEECH). |
| 05/02/2015 | Change mark 05025: added INNUMB/ITMYM/CLASS# to the PLIST, the 999/999/99999999 sentinel test with indicator 61 (browse vs select mode), the `X` selection path returning id/location/class number, the ERR,1 "select by I only" gate conditioned on mode 61, and the `MOVEA '00' *IN,31` clear. DSPF SCRN3 %%TS 20150205 TAYLH matches (X legend added). The controller SFC746CL was NOT updated (see BR-12). |
| 18/03/2015 | Change mark 18035: row end date switched from SFCCDT to SFCCED and from CREDTE to ENDDTE (old lines commented out, RPG 289/294). |
| 04/02/2015 | Header note: "Recompile due to SFRCLS" (RPG line 12). |
| 19/05/2016 | Header note: "Add fields in SFRCLS" (RPG line 13; H-spec change mark). |
| 10/03/2017 | Change mark 10037 (TAYLH, header: "Remove sch id, add teacher#, Class Sts in opt"; DSPF SCRN1/SD 20170310 TAYLH): commented out the SFCSTR/FCSTR school file, the KEYS1 school CHAIN, the SCHNAM echo, the SCHSTR row filter and the GETFRC body; activated Teacher# and Class Sts as search options with the SZSTSF validation. Commented-out code noted here per project rule: RPG lines 21-23 (F specs FRCLSL1/RSFRCLS/FCSTR), 55-58, 111-121 (school validation), 177 (SETON 21), 191 (NKG GOTO START), 260-263 (school filter), 289/294 (old end-date fields), 327/329-330 (GETFRC body). |

## 9. User Stories

# Licensee/Satellite Class Info Enq

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Class Info Enq module (SFC746CL/SFC746) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must
be true for the story to be considered complete.

A source-level defect affecting the menu entry path is documented in
US-05 (and in the Business Rules Wiki, BR-12): the staged controller passes
three parameters to a program whose parameter list now has five, so as
staged the menu path displays an empty list. The stories below describe the
module's designed behaviour, with that caveat called out where it applies.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Class Info Enq (S681) |
| Primary Program | SFC746 (subfile search panel) |
| Controller | SFC746CL |
| Detail program | SFC747 (called on `I` selection; source not staged) |
| Menu | Licensee/Satellite menu option S681 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Franchise (Licensee/Satellite) class enquiry |
| Primary Users | Franchise administration / licensee liaison users (SCH user group) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC746CL.CLP, SFC746.RPG, SFC746FM.DSPF (all staged) |

---

## Story Map Overview

The 10 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Browsing franchise class information | US-01, US-02, US-03, US-04 | Search, list, page, detail |
| E2 -- Returning a selection to the caller | US-05 | `X` selection (select mode) |
| E3 -- Trustworthy input | US-06, US-07, US-08 | Validation and existence guards |
| E4 -- Trust and safety | US-09 | Authorization gate |
| E5 -- Way out | US-10 | Clean exit |

---

## Epic E1 -- Browsing franchise class information

### US-01 -- Browse the franchise classes in a paginated list

**As a** franchise administration user,
**I want to** see the licensee/satellite classes in a screen list of 13 rows
showing class number, franchise id, outlet location, course code, day, start
and end dates, start time, teacher number, teacher or group name and class
status,
**so that** I can get an overview of what classes the franchise network runs.

**Acceptance criteria**

1. With no search options entered (all zeros/blank), the list starts at the
   beginning of the franchise class file and fills 13 rows.
2. Each row's start and end dates display as DD/MM/YYYY (the file stores
   them as YYYYMMDD and the program converts them).
3. For a class taught by an individual teacher (teacher type '1') the row
   shows the teacher's name from the teacher master; for a class run by a
   common-membership group it shows the member name.
4. (Known gap, acknowledged) The list only comes up empty-by-design when no
   filter matches; as staged, the menu entry path itself passes a
   misaligned parameter set, so the list appears empty even with no filters
   -- see US-05 criterion 4.
5. The module writes nothing: browsing cannot alter any data.

### US-02 -- Narrow the list by franchise, course unit, teacher, status or
starting class

**As a** franchise administration user,
**I want to** combine search options -- Franchise ID, CrseUnitCode,
Teacher# and Class Sts -- and start the listing from a Class number,
**so that** the list shows exactly the slice I am looking for.

**Acceptance criteria**

1. All four option filters apply together: a row is shown only if it matches
   every option that is not zero/blank.
2. Class Sts `?` and Class Sts blank both mean "all statuses".
3. Class# is a START position, not a match: Class# 500 lists all matching
   classes from number 500 upward.
4. Entering or changing any option and pressing F3 rebuilds the list from
   the new start position.
5. (Known gap, acknowledged) The former school/school-location option was
   removed on 10/03/2017; there is no school-level scoping anymore.

### US-03 -- Page forward through a long list

**As a** user,
**I want to** press the roll-up key to load the next page of 13 rows below
the rows I am looking at,
**so that** I can work through more rows than fit on one screen.

**Acceptance criteria**

1. F11 (the ROLLUP key) loads the next page; already-loaded rows remain
   visible above (the subfile is a KEEP/OVERLAY subfile).
2. Paging stops at the end of the matching rows; an empty result shows no
   rows (the "no detail" indicator is set).
3. (Known gap, acknowledged) The loader is not capped at the 13-row page
   size by a row counter (the DO counter is bypassed by the GOTO-per-row
   pattern, and SCRNSZ is set to 14); a search that matches 14 or more rows
   on one load reaches a subfile-full condition with no handling in the
   source -- exact runtime behaviour: "Unable to determine from source
   code."

### US-04 -- Open the detail view of a class

**As a** franchise administration user,
**I want to** type `I` in the Sel column of a row and press Enter,
**so that** I open the Licensee Class detail view for that class.

**Acceptance criteria**

1. For every row marked `I`, the detail program SFC747 is called in my own
   job with the class number (screen legend: "I = View Licensee Class").
2. After the detail returns, my mark is cleared, the list is redisplayed and
   I can continue browsing.
3. The detail view itself (files read, fields shown) is out of scope here:
   SFC747 is not staged -- "Unable to determine from source code."
4. The call passes the panel's INNUMB parameter value unchanged (999 when
   entered from the menu as staged); what the detail program does with it is
   "Unable to determine from source code."

---

## Epic E2 -- Returning a selection to the caller

### US-05 -- Return one selected class to the calling program

**As a** program that launches this enquiry on the user's behalf,
**I want** the user to be able to mark one row `X` and have the program
return that row's franchise id, outlet location and class number to me,
**so that** I can continue my processing with the chosen class.

**Acceptance criteria**

1. When I call the program with real (non-sentinel) search parameters, the
   screen shows the "X = Sel Licensee Class" legend and an `X` mark on a row
   returns the row's values as the program's return parameters
   (franchise id, location, class number) and ends the run.
2. When the program is started with the sentinel "no filter" values (999 /
   999 / 99999999), it runs in browse mode: the X legend is hidden and only
   `I` is accepted.
3. (Defect, as staged) The staged controller was written for the earlier
   three-parameter interface; it passes 999, 999, 99999999 into a
   five-parameter list, so from the menu the program actually lands in
   select mode (X legend visible) while the franchise filter holds the
   sentinel 99999999 and no rows are listed at all. The menu path and the
   panel's parameter list must be reconciled before this story works.
4. The three return values map to the entry parameters FID, SCHSTR and
   CLASS# respectively; the panel performs no further processing after the
   selection (it returns immediately).

---

## Epic E3 -- Trustworthy input

### US-06 -- Know that the franchise id I typed is real (and which one it is)

**As a** user,
**I want** a non-blank Franchise ID to be checked against the franchise
master and its name echoed on the screen,
**so that** I know which outlet I am listing before I read the rows.

**Acceptance criteria**

1. An id that does not exist in the franchise master is rejected with
   "Franchise ID not exits, please check." (typo verbatim) and the Franchise
   ID field is highlighted; the screen redraws keeping my input.
2. A valid id shows the franchise name in the name area next to the field on
   the next screen write.
3. A blank/zero Franchise ID is NOT rejected -- it means "all franchises"
   (the dead message "Franchise ID must not be blank." is never shown).

### US-07 -- Be limited to valid class status codes

**As a** user,
**I want** the Class Sts field to accept only a valid status code, `?` or
blank,
**so that** I cannot request a listing by a nonsense status.

**Acceptance criteria**

1. `?` is accepted and treated as "all" (converted to blank before the list
   is built).
2. Blank is accepted and means "all" (screen legend "(Blank for all)").
3. Any other value that is not a code in the class status table SZSTSF is
   rejected with "Please eneter a valid class status or blank." (typo
   verbatim) and the Class Sts field is highlighted.

### US-08 -- Be told I may only mark `I` in browse mode

**As a** user browsing from the menu,
**I want** a clear message when I mark a row with anything other than `I`,
**so that** I do not wonder why nothing happens.

**Acceptance criteria**

1. In browse mode (sentinel entry), a non-blank mark other than `I` on any
   changed row produces "Please select by 'I' only." and the Sel column is
   reverse-imaged; the screen redraws.
2. In select mode (real entry parameters), an `X` mark is legal and
   processed as the selection (US-05).
3. (Known gap, acknowledged) As staged, the menu path runs in select mode by
   accident of the parameter mismatch (US-05), so this gate is bypassed --
   another symptom of the same defect.

---

## Epic E4 -- Trust and safety

### US-09 -- Only authorized users may reach this enquiry

**As a** security administrator,
**I want** the module to admit only users who pass the school-user
authorization check,
**so that** franchise class information is not reachable by unauthorised
profiles.

**Acceptance criteria**

1. The controller retrieves the signed-on profile and calls the family gate
   SGM580 with user group 'SCH', minimum access level 1 and program name
   'SFC746' (exact match -- no cross-naming quirk).
2. Any answer other than cancel code 'OK' ends the controller immediately:
   no screen, no processing, no print.
3. There is no per-outlet restriction inside the panel -- once inside, any
   franchise in the master can be listed; the SGM580 level is the only
   entitlement decision.
4. The panel is read-only: no story in this module can change data.

---

## Epic E5 -- Way out

### US-10 -- Leave without changing anything (F1)

**As a** user,
**I want** F1 (Cmd 01 = Return) to end the enquiry at any time,
**so that** I can back out without side effects.

**Acceptance criteria**

1. F1 is the first key tested after every screen display; it returns to the
   caller immediately.
2. No data is written, no report is produced and no program is called on
   the F1 path.
3. The screen legend "Cmd 01 = Return" maps to F1 (the legacy "Cmd nn"
   numbering means function keys F1/F2/F7; here only Cmd 01 is programmed,
   plus F3 = re-search and F11 = next page).

## 9A. Embedded ERD (Business View)

# Licensee/Satellite Class Info Enq

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Class Info Enq (SFC746CL / SFC746)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC746CL_LicenseeSatellite_Class_Info_Enq)
> **Physical Files:** SFCMST, SFRCLS, STCMST, ECMMBR, MENUCTL (all read-only); SGM580 reads MENUPRF/SCHUSR/SCHUAL/SCHPAL on the controller's behalf; SFC746FM is a display file (not an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| FRANCHISE_OUTLET | SFCMST (PF; DDS not staged) | 3-digit franchise id (CHAIN factor FID 3S0) | Existence check + franchise name SFFRDS shown on the panel |
| FRANCHISE_CLASS | SFRCLS (PF; DDS not staged) | SETLL key starts at class number (CLS# 8S0) | The listed rows: sequential read from the Class# start, filtered, paged to the subfile |
| TEACHER | STCMST (PF; DDS not staged) | Teacher number (CHAIN factor SFCTCH 5S0) | Name for rows with teacher type '1' (STFNAM/STLNAM/STONAM) |
| COMMON_MEMBER | ECMMBR (PF; DDS not staged) | Member id (CHAIN factor SFCGME 9S0) | Name for rows with teacher type other than '1' (EMBNAM) |
| CLASS_STATUS_TABLE | SZSTSF (value table via TBLF03/TBLF04) | Status code 1A | Domain check of the Class Sts option; question mark and blank mean all |
| MENU_CONTROL | MENUCTL (PF) | Record 1 | Screen header/footer caption text (CTLCTR/CTLSCR) |
| USER_AUTHORIZATION | MENUPRF + SCHUSR + SCHUAL + SCHPAL (read inside SGM580) | User profile / user no / program name | Entry gate: SCH user, min level 1, program SFC746 |
| CLASS_DETAIL_VIEW | (no physical file -- SFC747 called with INNUMB + SFCCL#) | n/a | The `I` selection target; SFC747 not staged |
| CLASS_SELECTION | (no physical file -- return parameters FID + SCHSTR + CLASS#) | n/a | The `X` selection returned to the caller |

Note: this module is completely read-only -- it writes no database records.
The class detail view is produced by SFC747, whose data access is not
staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    FRANCHISE_OUTLET ||--o{ FRANCHISE_CLASS : "outlet owns class rows by franchise id SFCLID"
    FRANCHISE_CLASS }o--o| TEACHER : "teacher number SFCTCH when teacher type is 1"
    FRANCHISE_CLASS }o--o| COMMON_MEMBER : "group member id SFCGME when teacher type is not 1"
    FRANCHISE_CLASS }o--o| CLASS_STATUS_TABLE : "status code SFCSTS; option validated in SZSTSF"
    CLASS_DETAIL_VIEW }o--|| FRANCHISE_CLASS : "I selection passes class number SFCCL#"
    CLASS_SELECTION }o--|| FRANCHISE_CLASS : "X selection returns id location class number"
    USER_AUTHORIZATION ||--o| CLASS_DETAIL_VIEW : "SGM580 gate must return OK"
    MENU_CONTROL ||--o| CLASS_DETAIL_VIEW : "caption lines shown on the panel"

    FRANCHISE_OUTLET {
        numeric FRANCHISE_ID "3-digit franchise id, SFCLID"
        string FRANCHISE_NAME "35-char name SFFRDS echoed on panel"
    }

    FRANCHISE_CLASS {
        numeric CLASS_NUMBER "8-digit class number SFCCL#, SETLL key"
        numeric FRANCHISE_ID "3-digit SFCLID, filter F1"
        numeric LOCATION "3-digit SFCLOC shown in red"
        string COURSE_CODE "8-char SFCRSE, filter F5"
        numeric TEACHER_NUMBER "5-digit SFCTCH, filter F3"
        string TEACHER_TYPE "1A SFCTTY, 1 means individual teacher"
        numeric GROUP_MEMBER_ID "9-digit SFCGME hidden"
        string CLASS_STATUS "1A SFCSTS, filter F4"
        numeric START_DATE "8-digit YMD SFCCSD, shown as DMY"
        numeric END_DATE "8-digit YMD SFCCED, shown as DMY"
        numeric START_TIME "4-digit SFCSTI"
        string DAY "1A SFCDAY"
    }

    TEACHER {
        numeric TEACHER_NUMBER "key, SFCTCH"
        string NAME_FIRST "STFNAM"
        string NAME_LAST "STLNAM"
        string NAME_OTHER "STONAM"
    }

    COMMON_MEMBER {
        numeric MEMBER_ID "key, SFCGME"
        string MEMBER_NAME "EMBNAM"
    }

    CLASS_STATUS_TABLE {
        string CODE "1A status code"
        string VALID_YN "TBLF04 answer, must be Y"
        string DESCRIPTION "TBLDSC 35, fetched but unused"
    }

    USER_AUTHORIZATION {
        string USER_PROFILE "signed-on profile from RTVUSRPRF"
        numeric USRSCH "internal JDA user number"
        numeric USRLVL "access level from SCHUAL and SCHPAL"
        string CANCOD "OK or other"
    }

    CLASS_DETAIL_VIEW {
        numeric INNUMB "panel parameter, 999 from the staged menu path"
        numeric CLASS_NUMBER "selected SFCCL#"
    }

    CLASS_SELECTION {
        numeric FID "returned, from SFCLID"
        numeric SCHSTR "returned, from SFCLOC"
        numeric CLASS_NO "returned, from SFCCL#"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "header caption CTLCTR"
        string CONTROL_LINE_2 "footer caption CTLSCR"
    }
```

## 3. Entity Definitions

### 3.1 FRANCHISE_OUTLET (SFCMST)

The franchise master: one row per licensee or satellite outlet, keyed by the
3-digit id the user types. This module chains it read-only on every panel
pass when FID is not zero (SFC746.RPG line 102); a hit fills the name field
SFFRDS (35A) echoed as FNAME on the panel. The full record layout and file
key/DDS are "Unable to determine from source code." (file not staged; the
same file is used across the SFC franchise family, e.g. SFC742/SFC753).

### 3.2 FRANCHISE_CLASS (SFRCLS)

The franchise class file: one row per licensee/satellite class. This module
is its main consumer here: SETLL at the Class# start (line 236), then
sequential READ until end-of-file (line 252), keeping rows that pass the
FID / WTCH# / WCLSTS / CRSCDE filters (lines 255-278; the former SFCLOC
school filter is commented out). The fields referenced by the code are:
SFCCL#, SFCLID, SFCLOC, SFCRSE, SFCTCH, SFCTTY, SFCGME, SFCSTS, SFCCSD,
SFCCED, SFCSTI, SFCDAY plus the hidden subfile fields SFCCS#, SFCCDT,
SFCETI. The program header notes SFRCLS gained new fields on 04/02/2015
("Recompile due to SFRCLS") and 19/05/2016 ("Add fields in SFRCLS"). The
physical file key beyond the class-number start and the remaining layout:
"Unable to determine from source code." (DDS not staged).

### 3.3 TEACHER (STCMST)

The teacher master. Rows with teacher type SFCTTY = '1' name an individual
teacher: SFCTCH (5-digit teacher number) is chained as the key (line 299).
The name fields referenced are STFNAM, STLNAM and STONAM; on a miss the
program builds a fallback name from these fields of an unloaded record
(quirk, SFC746.RPG lines 300-303). Full layout: "Unable to determine from
source code."

### 3.4 COMMON_MEMBER (ECMMBR)

The common membership master. Rows with teacher type other than '1' name a
group: SFCGME (9-digit) is chained as the key (line 305) and the member name
EMBNAM is displayed (line 306). Full layout: "Unable to determine from
source code."

### 3.5 CLASS_STATUS_TABLE (SZSTSF)

A value table accessed through the family table utilities: TBLF03 (line 128)
converts the `?` marker to blank, and TBLF04 (line 137) validates a typed
code, answering in TBLYN (must be 'Y', else ERR,7) with a 35-character
description TBLDSC that the program fetches but never uses. The table's own
storage: "Unable to determine from source code." (utility internals).

### 3.6 MENU_CONTROL (MENUCTL)

Record 1 supplies the CTLCTR/CTLSCR caption lines for the panel (SFC746.RPG
lines 60-62; DSPF REFFLD references at lines 57 and 132). The file is opened
with the UC constrained keyword and closed right after the chain. Layout
maintenance happens outside this module.

### 3.7 USER_AUTHORIZATION (MENUPRF/SCHUSR/SCHUAL/SCHPAL via SGM580)

The controller's gate: SGM580 resolves the signed-on profile in MENUPRF to
the internal JDA user number, reads SCHUSR/SCHUAL for the user's access
level and SCHPAL for the program access level of 'SFC746', and answers with
cancel code 'OK'/other. The four files are read inside SGM580 (staged),
never by this module directly.

### 3.8 CLASS_DETAIL_VIEW (logical)

The `I` selection: on Enter, each row marked I triggers CALL SFC747 with
the panel's INNUMB parameter and the row's class number SFCCL# (lines
201-203). There is no persistent request record -- the call is synchronous
in the user's job. SFC747 is not staged: its entities and behaviour are
"Unable to determine from source code."

### 3.9 CLASS_SELECTION (logical)

The `X` selection (select mode only): the selected row's SFCLID, SFCLOC and
SFCCL# are moved into the entry parameters FID, SCHSTR and CLASS# (lines
210-212) and the program returns immediately, handing the three values to
the caller. Nothing is stored.

## 4. Relationship Descriptions

- FRANCHISE_OUTLET to FRANCHISE_CLASS is 1-to-many: each class row carries
  the franchise id SFCLID, and the Franchise ID filter compares SFCLID to
  the option (SFC746.RPG lines 255-256). Provable from code, not from
  staged DDS.
- FRANCHISE_CLASS to TEACHER and to COMMON_MEMBER is a conditional 1-to-at-
  most-1 per row, switched by teacher type SFCTTY: '1' chains STCMST by
  SFCTCH, otherwise ECMMBR by SFCGME (lines 297-307). Both are optional
  lookups: a chain miss degrades the name, not the row.
- CLASS_STATUS_TABLE constrains the Class Sts OPTION (validated before
  listing, lines 125-147); the row's own status SFCSTS is only filtered
  (line 271) -- rows with a status absent from the table would still be
  listed (the table is not re-checked per row).
- CLASS_DETAIL_VIEW references exactly one FRANCHISE_CLASS (the class number
  of the marked row); CLASS_SELECTION likewise references one FRANCHISE_
  CLASS and returns it.
- USER_AUTHORIZATION precedes anything: without cancel code 'OK' from
  SGM580 the panel is never shown. MENU_CONTROL only decorates the panel.

## 5. Key Design Notes

1. The module is a pure reader: 5 input files, zero writes; the subfile is
   the only durable-looking artifact and it dies with the session.
2. The two name lookups (teacher vs group) are a discriminated-union
   pattern on SFCTTY with no integrity guarantee -- both chain misses are
   silently degraded.
3. The status domain is enforced on the OPTION only, not on the data: SZSTSF
   validates what the user may request, not what SFRCLS actually contains.
4. The `X` return path reuses the entry parameters as outputs (classic OPM
   pick-list pattern); it only exists in select mode, which as staged is
   never reached correctly from the menu (BR-12 of the wiki).

## 6. Known Gaps and Migration Notes

- SFCMST, SFRCLS, STCMST, ECMMBR, MENUCTL DDS and SFC747 are not staged:
  entity attributes beyond the referenced fields, full keys and the detail
  view are "Unable to determine from source code." Rebuild requirements must
  recover these from the live system.
- The parameter mismatch between the staged CLP (3 params) and RPG (5
  params) means the menu path currently runs in select mode with an
  unmatchable franchise filter -- the FRANCHISE_CLASS listing is effectively
  empty from the menu until reconciled.
- The loader has no page-cap row counter (SCRNSZ = 14 vs 13-row subfile;
  GOTO bypasses the DO counter): FRANCHISE_CLASS loads are bounded only by
  end-of-file (latent subfile-full condition, see BR-14 of the wiki).

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources (SFC746CL.CLP 33 lines, SFC746.RPG 342 lines, SFC746FM.DSPF 140 lines). |

## 10. Validation Rules

| # | Field | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V1 | Franchise ID | FID NE 0 AND CHAIN SFCMST, result indicator 95 must be off | ERR,5 Franchise ID not exits, please check. | 22 |
| V2 | Class Sts | WCLSTS '?' converted to blank via TBLF03; then WCLSTS NE blank requires TBLF04 (SZSTSF) TBLYN = 'Y' | ERR,7 Please eneter a valid class status or blank. | 25 |
| V3 | Row mark (browse mode) | changed row: SEL NE blank AND SEL NE 'I' AND indicator 61 = '0' | ERR,1 Please select by 'I' only. | 31 |

Notes. (1) V1 has a deliberate escape: FID = 0 is NOT an error -- it means
"all franchises"; the dead message ERR,2 "Franchise ID must not be blank."
contradicts this and is never triggered. (2) V1 and V2 run on every key
press that reaches them (they sit before the F3/F11/Enter branches); V3
runs during the changed-row scan that follows them. (3) V1 has a side
effect on success: the SFCMST name SFFRDS is loaded into FNAME for display.
(4) The ERR E-list holds 7 initialized messages; ERR,2/3/4/6 are never
moved into the ERROR line (dead -- section 23.4). (5) There is no
plausibility check on Teacher# or CrseUnitCode (existence/validity): they
only filter rows, so a bad value yields an empty list without a message.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Class list search | FID + CLS# + CRSCDE + WTCH# + WCLSTS panel fields | the panel is a form for this object; CLS# is a start position, not a filter |
| Franchise outlet | SFCMST row (id + name SFFRDS) | existence-checked, never stored |
| Franchise class row | SFRCLS row (12 displayed + 5 hidden fields) | listed, paged, never stored |
| Teacher / group name | STCMST row (STFNAM/STLNAM/STONAM) or ECMMBR row (EMBNAM) | resolved per row by SFCTTY, degraded silently on miss |
| Class detail view | SFC747 call (INNUMB, SFCCL#) | out of staged scope |
| Class selection | return parameters FID + SCHSTR + CLASS# on `X` | select mode only |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| SFCMST | PF (DDS not staged) | IF, keyed CHAIN by 3-digit id | franchise master; supplies name SFFRDS |
| SFRCLS | PF (DDS not staged) | IF, keyed; SETLL at CLS# then sequential READ | the listed franchise class rows |
| STCMST | PF (DDS not staged) | IF, keyed CHAIN by 5-digit teacher no | teacher names (type '1' rows) |
| ECMMBR | PF (DDS not staged) | IF, keyed CHAIN by 9-digit member id | group member names (other rows) |
| MENUCTL | PF | IF, CHAIN record 1 (constrained, UC) | caption lines CTLCTR/CTLSCR |
| SFC746FM | DSPF | EXFMT/READC/CHAIN/UPDAT | screen (SCRN1/SCRN2/SCRN3) |
| MENUPRF, SCHUSR, SCHUAL, SCHPAL | PF | indirectly, inside SGM580 | authorization data |

No file is opened for update anywhere in this module; SCRN2 is the only
format with WRITE/UPDAT activity (display subfile, not a database file).

### 12.2 Key relationships

See section 9A (embedded ERD): SFCMST is probed by franchise id on every
pass, SFRCLS is set-positioned at the Class# and read sequentially with four
optional filters, STCMST/ECMMBR are probed per row by a discriminated union
on SFCTTY, and the SGM580 gate precedes the panel.

### 12.3 Field usage provable from this module

| Field | Declared (DSPF) | Source | Use |
|---|---|---|---|
| FID | 3Y 0 input | SFC746FM line 85 | franchise filter + CHAIN key into SFCMST; entry parameter (3rd CLP slot as staged) |
| FNAME | 35A output | SFC746FM line 89 | SFFRDS name from the SFCMST chain |
| CLS# | 8Y 0 input | SFC746FM line 104 | SETLL start position in SFRCLS |
| CRSCDE | 8A input | SFC746FM line 92 | row filter vs SFCRSE |
| WTCH# | 5Y 0 input | SFC746FM line 113 | row filter vs SFCTCH |
| WCLSTS | 1A input | SFC746FM line 120 | SZSTSF validation + row filter vs SFCSTS |
| CRSU# | 6Y 0 output | SFC746FM line 100 | never set by the program (always zero) |
| SEL | 1A input | SFC746FM line 17 | I/X row mark |
| SFCCL#, SFCLID, SFCLOC, SFCRSE, SFCDAY, SFCSTI, SFCTCH, SFCSTS | subfile outputs | SFC746FM lines 36, 31, 29, 14, 27, 21, 33, 38 | displayed row fields |
| SDATE, ENDDTE | 8Y 0 outputs | SFC746FM lines 15, 25 | DAT507-converted SFCCSD / SFCCED |
| TNAME | 13A output | SFC746FM line 24 | resolved teacher/member name |
| SCDATE | 8Y 0 output | SFC746FM line 71 | DAT508 header date |
| ERROR | 60A output | SFC746FM line 138 | in-program message line (red, row 21) |
| CTLCTR / CTLSCR | REFFLD MENUCTL | SFC746FM lines 57, 132 | header/footer captions |
| ERR,1..ERR,7 | E-list 60-char elements | SFC746.RPG 28, 336-342 | message texts |
| SFLLOC | DS 2S (positions 378-379) | SFC746.RPG 31 | subfile location -> SFSTRT each pass |
| ITMYM, INNUMB, NEWYM, CURDTE, CURYM, TTIME | (not in DSPF) | SFC746.RPG | computed/passed but never displayed (section 23.2) |

Record layouts of SFCMST, SFRCLS, STCMST and ECMMBR: "Unable to determine
from source code." (not staged).

## 13. Data Flow

1. RTVUSRPRF -> signed-on profile -> SGM580 (MENUPRF/SCHUSR/SCHUAL/SCHPAL
   inside) -> cancel code + JDA user number (&INNBR, then dropped by the
   controller).
2. CLP sentinels (&FID, &STR, &CLS) -> RPG parameters (positionally
   INNUMB, ITMYM, FID as staged -- see BR-12) -> mode test -> zeroed
   filters or select mode.
3. MENUCTL record 1 -> CTLCTR/CTLSCR caption fields.
4. DAT508 -> SCDATE header field; DAT507 -> CURDTE/CURYM (unused);
   TIME -> TTIME (unused); DSPF TIME built-in -> clock field.
5. Panel fields -> validation V1/V2; FID hit -> FNAME; WCLSTS '?' -> blank.
6. SFRCLS (from CLS# start) -> row filters -> DAT507 date conversions ->
   STCMST/ECMMBR name resolution -> subfile rows.
7. Enter -> per marked row: `I` -> (INNUMB, SFCCL#) -> CALL SFC747;
   `X` (select mode) -> (SFCLID, SFCLOC, SFCCL#) -> return parameters.

## 14. User Interface Analysis

SCRN1 (24x80 *DS3, KEEP, PRINT, MSGLOC(24), CHGINPDFT) with KEEP/BLINK/
OVERLAY subfile SCRN2 (SFLSIZ 14 / SFLPAG 13) and legend form SCRN3 is a
classic green-screen enquiry:

- Row 1: 'SFC746' literal (white), CTLCTR (reverse image), "Date:" + SCDATE
  (yellow, highlighted, DD/MM/YYYY edit word).
- Row 2: fixed title "Licensee Class Information Enquiry" (reverse image),
  "Time:" + TIME built-in (yellow).
- Row 3: "Start From:" (2,2 highlighted); "Franchise ID:" + FID (RI+PC on
  22) + FNAME; "Or" (3,20).
- Row 4: "CrseUnitCode:" + CRSCDE (RI+PC on 24) + CRSU# (always zero).
- Row 5: "Teacher#....:" + WTCH# (RI+PC on 23); "Class Sts :" + WCLSTS
  (RI+PC on 25) + '?' (blue) + "(Blank for all)".
- Rows 6-18: subfile rows (Sel / Class# / Frch ID / Str / Course / Day /
  Start / End / Start Time / Teacher No / Name / Sts); the Sel column is
  reverse-imaged under indicator 31 after an ERR,1.
- Row 21: ERROR (60A, red). Row 22: CTLSCR control line (underline).
- Row 23: "Cmd 01 = Return" (white), "I = View Licensee Class" (white).
- Row 24: "X = Sel Licensee Class" (green, only in select mode, indicator
  61).
- Legacy note: the screen legend "Cmd 01" maps to F1 (*INKA); the CHG key
  (indicator 02, F3) re-searches and ROLLUP (indicator 03, F11) pages. F2,
  F5 and F7 are accepted by the format but have no programmed action -- they
  behave like Enter.

## 15. Reports

This module produces **no report**: there is no printer file, no OVRPRTF
and no print call anywhere in the staged sources. The only output is the
on-screen subfile (the display file carries the PRINT keyword, so the user
can take a screen print, but the program spools nothing). The class detail
behind the `I` mark is produced by SFC747 -- what it shows or prints:
"Unable to determine from source code." (not staged).

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 | CALL (CLP) | in: 'SCH', profile, min level 1, PRGNM 'SFC746'; out: JDA user no (into &INNBR, dropped), access level, CANCOD, special level |
| SFC747 | CALL (RPG, in-job, on `I` marks at Enter) | in: INNUMB 5 0, SFCCL# 8 0; return behaviour "Unable to determine from source code." |
| DAT508 | CALL (RPG) | out: system date DDMMYYYY (8 digits) |
| DAT507 | CALL (RPG, 3x) | header: SCDATE DMY -> YMD -> CURDTE (unused); rows: SFCCSD -> SDATE, SFCCED -> ENDDTE (YMD -> DMY) |
| TBLF03 | CALL (RPG) | in: TBLNAM 'SZSTSF', TBLVAL (blank); out: TBLVAL (blank) -- converts '?' marker |
| TBLF04 | CALL (RPG) | in: TBLNAM 'SZSTSF', TBLVAL (code); out: TBLDSC 35 (unused), TBLYN (must be 'Y') |
| MENUCTL | file OPEN/CHAIN 1/CLOSE (constrained) | CTLCTR/CTLSCR captions |
| Return parameters | OPM program return | select mode: FID (SFCLID), SCHSTR (SFCLOC), CLASS# (SFCCL#) |

## 17. Error Handling

- All validation failures place one of ERR,1/ERR,5/ERR,7 in the
  60-character ERROR line (row 21, red, SCRN3) and reverse-image +
  cursor-position the offending field (indicators 22/25) or the Sel column
  (indicator 31); the panel re-displays (GOTO START).
- After every EXFMT the program blanks ERROR and clears indicators 21-26
  (`MOVEA '000000' *IN,21`) and 31-32 (`MOVEA '00' *IN,31`).
- The ERR E-spec (procedure 1, display position 20, hold 70, RPG line 28)
  defines the seven message texts; the program copies the relevant text
  into ERROR itself -- no message file is used.
- File-open/chain failures: the MENUCTL chain (99), the ECMMBR chain (97)
  and the SFRCLS/SCRN2 chains are either unchecked or degrade gracefully
  (N55 ends the page load; *IN98 skips the row). A 14th subfile write is
  the one unhandled condition (section 23.3).
- The CLP has no monitor: an authorization denial exits quietly (SGM580
  itself may prompt or message); an escape inside SFC746/SFC747 surfaces to
  the interactive job. Nothing needs cleanup because nothing is written.

## 18. Security

- **Entry gate**: SGM580 (class SCH, min access level 1, PRGNM 'SFC746' --
  exactly the program invoked; no cross-naming quirk). Any CANCOD other than
  'OK' terminates the controller before the panel (CLP 22-25).
- SGM580 internals (staged): MENUPRF maps the profile to the internal user
  number; SCHUSR + SCHUAL give the user's access rows; SCHPAL gives the
  program access level.
- **No per-outlet control**: once inside, any franchise in SFCMST can be
  listed and any class row viewed; there is no school/region/user filter in
  the panel (the former school scoping was removed 10/03/2017).
- The JDA user number returned by SGM580 is captured in &INNBR but never
  passed to the panel or used anywhere in the CLP.
- Directly CALLing SFC746 skips the auth gate entirely -- the module is only
  correct through SFC746CL.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S681] --> CLP[SFC746CL]
  CLP --> AUTH[SGM580 auth gate]
  AUTH --> AUTHF[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  CLP --> PGM[SFC746]
  PGM --> MCT[(MENUCTL)]
  PGM --> D508[DAT508]
  PGM --> D507[DAT507]
  PGM --> M1[(SFCMST)]
  PGM --> M2[(SFRCLS)]
  PGM --> M3[(STCMST)]
  PGM --> M4[(ECMMBR)]
  PGM --> TBL[TBLF03 and TBLF04 on SZSTSF]
  PGM -->|I mark at Enter| DTL[SFC747 class detail NOT STAGED]
```

Figure 3 -- call hierarchy (render separately).

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S681c [S681 components]
    CLP[SFC746CL]
    PGM[SFC746]
    DSP[SFC746FM]
  end
  PGM --> DSP
  PGM --> MST[(SFCMST)]
  PGM --> CLS[(SFRCLS)]
  PGM --> TCH[(STCMST)]
  PGM --> MBR[(ECMMBR)]
  PGM --> MCT[(MENUCTL)]
  CLP --> AUTH[SGM580 over MENUPRF SCHUSR SCHUAL SCHPAL]
  PGM --> DTE[DAT508]
  PGM --> D7[DAT507]
  PGM --> TBL[TBLF03 TBLF04]
  PGM -->|CALL I mark| DTL[SFC747 NOT STAGED]
```

Figure 2 -- component dependency (render separately).

## 21. Logical Architecture

A two-tier interactive enquiry pattern: (1) CLP = security + parameter
convention -- it owns nothing else; (2) RPG = a self-contained search panel
that reads master data only to validate the options and feed the subfile,
and delegates 100 percent of the detail view to SFC747 in-process. The
panel doubles as a "pick list": the same subfile serves browsing (sentinel
entry, `I` only) and selection (real entry, `I` + `X` with parameter
return). This is the lightest member of the S681-S690 block: no work files,
no job queues, no print, no writes -- but it carries the batch's most
significant interface defect (BR-12) and an unguarded page loader (BR-14).

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded ERD repeats it) | mermaid only |

## 23. Technical Observations

### 23.1 The CLP and the panel disagree on the parameter list (defect)
`SFC746CL` passes 3 parameters (&FID, &STR, &CLS = 999, 999, 99999999) to a
5-parameter PLIST (INNUMB, ITMYM, FID, SCHSTR, CLASS#). OPM call-by-
position maps &FID->INNUMB, &STR->ITMYM, &CLS->FID; SCHSTR and CLASS#
arrive zero. The sentinel test (RPG 44-46) therefore can never pass from
the menu: indicator 61 is '1' (select mode -- the "X = Sel Licensee Class"
legend is visible), and the franchise filter (RPG 255-256) holds the value
passed into FID (99999999, or the value that survives truncation of an 8-
digit value into a 3-digit numeric parameter: Unable to determine from
source code), which matches no real franchise id. Net effect as staged: the
menu path lists no rows and no selection is possible. The CLP's defaults
are exactly the RPG sentinels for FID/SCHSTR/CLASS#, and INNUMB/ITMYM/
CLASS# carry the 05025 (05/02/2015) change mark while the CLP has no change
history at all -- the CLP is the pre-05/02/2015 version. Reconcile by
passing five parameters from the CLP (e.g. PARM(&INNBR &ITMYM &FID &STR
&CLS) with appropriate defaults) or by trimming the PLIST.

### 23.2 Dead-code inventory
- ITMYM (PLIST, line 35): never referenced by any calculation.
- INNUMB (PLIST, line 34): only passed onward to SFC747 (line 202); the
  controller never supplies a real value (it supplies &FID=999 in this
  slot as staged).
- NEWYM (line 200): zeroed before each SFC747 call, never used elsewhere.
- CURDTE, CURYM (lines 76, 78): derived from the DAT508 date, never
  displayed (not in the DSPF) and never used.
- TTIME (line 69): TIME built-in captured, not in the DSPF (the screen
  clock is the DSPF's own TIME built-in at SCRN1 row 2).
- CRSU# (DSPF line 100): output field, never set -- always displays zero.
- KEYS1 KLIST (lines 40-42): orphaned by the commented-out CHAIN FCSTR.
- GETFRC BEGSR (lines 326-331): defined, never called; its active lines
  (SETOF 99) are meaningless without the commented-out CHAIN/MOVEL body.
- SCHSTR (PLIST, line 37): no screen field, no active file logic; survives
  only in the sentinel test and the `X`-return mapping (SFCLOC -> SCHSTR).
- CLP &INCNTR, &NAME, &CMD (lines 7, 9, 11): declared, never used;
  &INNBR is captured by SGM580 but never passed on.
- Commented-out vestiges: the school (SFCSTR/FCSTR) file specs and all
  school validation (lines 21-23, 55-58, 111-121), SETON 21 (line 177),
  "NKG GOTO START" (line 191), "<F7 = ACCEPT>" (line 193), the old end-date
  fields SFCCDT/CREDTE (lines 289, 294).

### 23.3 Unguarded page loader (latent subfile-full)
SCRNSZ = 14 (line 80) while the subfile holds 13 data rows (SFLSIZ(0014)
includes the control record; SFLPAG(0013)). The loader returns to its top
TAG via GOTO for every kept row (line 314); per OPM DO semantics the
counter is adjusted only when control passes the ENDDO (the EOF path at
lines 316-317), so the counter does not cap the rows written -- the loop
reads SFRCLS until end-of-file. A 14th WRITE SCRNS2 would raise a
subfile-full condition that no indicator in the source handles; the exact
runtime behaviour is Unable to determine from source code. The sibling
module SFC742 replaced the same pattern with an explicit
`SCRCTR CABG SCRNSZ ENDSCR` stop (18035 change) -- SFC746 never received
that guard.

### 23.4 Four dead messages
ERR,2 "Franchise ID must not be blank." (contradicts the 0 = all design),
ERR,3 and ERR,4 (school messages, school removed 10/03/2017) and ERR,6
"Course Unit Code is not exist, please check." (no course-unit master chain
exists in this program; the analogous check lives in sibling SFC742 via
SGMCCUL1). Only ERR,1, ERR,5 and ERR,7 are ever moved into ERROR.

### 23.5 Teacher-name fallback quirk
On an STCMST chain miss the name is built as STFNAM + first character of
STLNAM + first character of STONAM (lines 301-302) -- from a record that
was not loaded, so the result is blank on the first row or a stale
concatenation afterwards. The intent (initials or a placeholder) is not
achievable as coded.

### 23.6 Column-7 / byte-mark audit
SFC746.RPG (342 lines): 132 column-7 '*' comment lines, 0 column-7 '-'
lines. Twenty-three bytes above 127 exist -- 0x9B at column 5 on lines 6-
9, 0x9A at column 5 on lines 10-15, 27, 29, 64, 122-124, 148, 323-325,
334-335, and 0x88 at column 2 on line 150 -- EBCDIC-derived change/debug
marks in the sequence-number area of comment lines (and the E-list data
line 335). Every affected line is a column-7 '*' comment or E-list data, so
all active code was treated as active and no comment was misread as code.
Appendix B normalizes those bytes to '?'.

### 23.7 Unprogrammed function keys and a vestigial F7 comment
CF01/ROLLUP(03)/CHANGE(02) are the only programmed keys on the control
form; F2 (*INKB), F5 (*INKE) and F7 (*INGK) pass through validation and
redraw like Enter. The comment "<F7 = ACCEPT>" (line 193) and the
commented-out "NKG GOTO START" (line 191) show an earlier design where F7
gated the selection; that gate no longer exists.

### 23.8 Validation runs on every key press
V1/V2 sit before the F3/F11/Enter branches, so a plain F11 on a screen
with a bad franchise id reports ERR,5 instead of paging. Defensible UX
(fast feedback), but it means the validations cannot be deferred to the
action key.

### 23.9 MENUCTL is chained constrained (UC) and closed immediately
The file is opened with the UC keyword, record 1 chained (error indicator
99 unchecked) and closed within three lines (60-62): a brief constraint on
MENUCTL record 1 for the duration of one chain, purely to fetch captions.
If MENUCTL has no record 1 the chain fails silently and the captions are
blank.

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SFC746CL | CLP | Available (staged folder) | controller |
| SFC746 | RPG | Available (staged folder) | subfile search panel |
| SFC746FM | DSPF | Available (staged folder) | screen (SCRN1/SCRN2/SCRN3) |
| SGM580 | RPG | Available (_SUBPROGRAMS, SAVED; CTLSRC per project rule) | authorization gate |
| SGM580FM | DSPF | Available (_SUBPROGRAMS) | prompts used inside SGM580 |
| DAT508 | RPG | Available (CTLSRC per project rule) | system date with century |
| DAT507 | RPG | Available (CTLSRC per project rule) | date format conversion (3 calls) |
| TBLF03 | RPG | Available (MMSRC per project rule) | table lookup without validity flag |
| TBLF04 | RPG | Available (MMSRC per project rule) | table lookup with Y/N validity answer |
| MENUCTL | PF | Available (CTLSRC per project rule) | screen captions |
| MENUPRF | PF | Available (CTLSRC per project rule) | via SGM580 |
| SCHUSR | PF | Available (read inside SGM580; CTLSRC per project rule) | via SGM580 |
| SCHUAL | PF | Available (read inside SGM580; CTLSRC per project rule) | via SGM580 |
| SCHPAL | PF | Available (read inside SGM580; CTLSRC per project rule) | program access level for SFC746 |
| SFC747 | RPG | **Not found** (no staged copy) | `I` class detail view |
| SFCMST | PF | **Not found** (no staged DDS; used across the SFC family) | franchise master |
| SFRCLS | PF | **Not found** (no staged DDS; the listed file) | franchise class rows |
| STCMST | PF | **Not found** (no staged DDS) | teacher master |
| ECMMBR | PF | **Not found** (no staged DDS) | common member master |
| FCSTR | PF | **Not found** (referenced only in commented-out code, 2017 removal) | former school file |
| SZSTSF | value table | **Not found** (accessed only via TBLF03/TBLF04) | class status domain |

No live IBM i search was performed in this offline pass; availability
reflects the staged folders 01_SOURCE_FILE and 01_SOURCE_FILE\_SUBPROGRAMS.
Shared utilities in BIBASSRC/CTLSRC or BIBASSRC/MMSRC are marked Available
per the project classification rule.

## Appendix B: Source Code Listing


The three staged artifacts of this module are listed verbatim below (non-
printable EBCDIC-derived bytes normalized to '?'; trailing blanks trimmed).

### B.1 SFC746CL.CLP (controller, 33 lines)

```
/*===================================================================*/
             PGM

             DCL        VAR(&FID) TYPE(*DEC) LEN(3) VALUE(999)
             DCL        VAR(&STR) TYPE(*DEC) LEN(3) VALUE(999)
             DCL        VAR(&CLS) TYPE(*DEC) LEN(8) VALUE(99999999)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC746')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Business Table                                                  */
/*===================================================================*/

             CALL       PGM(SFC746) PARM(&FID &STR &CLS)

 END:        ENDPGM

```

### B.2 SFC746.RPG (subfile search panel, 342 lines)

```
     F*****************************************************************
     F*****************************************************************
     F*                                                               *
     F*  PROGRAM DOES THE FOLLOWING:                                  *
     F*                                                               *
    ?F* Created By   : Tee Chong Hong                                 *
    ?F* Date Created : 04/09/2011                                     *
    ?F* Notes        : View from All Licencee Class Information, incl *
    ?F*                monthly detail.                                *
    ?F*--------------------------------------------------------------*
    ?F* Date     Name    Description                                 *
    ?F* 040215   TAYLH   Recompile due to SFRCLS                     *
    ?H* 190516   TAYLH   Add fields in SFRCLS                        *
    ?H* 100317   TAYLH   Remove sch id,add teacher#,Class Sts in opt *
    ?F*--------------------------------------------------------------*
     FSFC746FMCF  E                    WORKSTN      KINFDS INFDS
     F                                        RRN   KSFILE SCRN2
     FMENUCTL IF  E                    DISK                           UC
     FSFCMST  IF  E           K        DISK
     FSFRCLS  IF  E           K        DISK
     F*FRCLSL1IF  E           K        DISK
     F*           RSFRCLS                           KRENAMECLSL1
10037F*FCSTR  IF  E           K        DISK
     FSTCMST  IF  E           K        DISK
     FECMMBR  IF  E           K        DISK
     F*
    ?E**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     E                    ERR     1  20 70               error messages
    ?I**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     IINFDS       DS
     I                                    B 378 3790SFLLOC
     C*****************************************************************
     C           *ENTRY    PLIST
05025C***                  PARM           INNUMB  50
05025C**                   PARM           ITMYM   60
     C                     PARM           FID     30
     C                     PARM           SCHSTR  30
05025C                     PARM           CLASS#  80
     C*
     C           KEYS1     KLIST
     C                     KFLD           FID
     C                     KFLD           SCHSTR
     C*
05025C           FID       IFEQ 999
  |  C           SCHSTR    ANDEQ999
  |  C           CLASS#    ANDEQ99999999
  |  C                     SETOF                     61
  |  C                     Z-ADD0         FID
  |  C                     Z-ADD0         SCHSTR
  |  C                     Z-ADD0         CLASS#
  |  C                     ELSE
  |  C                     SETON                     61
05025C                     ENDIF
     C*
10037C***                  MOVEL*BLANKS   SCHNAM
  |  C*                    SETOF                     99
  |  C*          KEYS1     CHAINSFCSTR              N99
10037C**N99                MOVELSFLOCD    SCHNAM
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C***
    ?C* Get the screen system date with the century inclusive
     C***
     C                     CALL 'DAT508'
     C                     PARM           SCDATE           With Century
     C*
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
     C                     MOVELCURDTE    CURYM   60
     C*
     C                     Z-ADD14        SCRNSZ  30
     C                     Z-ADDSAVRRN    RRN
     C*
     C                     Z-ADD0         CLS#
     C*
     C                     EXSR NEWOPT
     C                     Z-ADD1         SFSTRT
     C*
     C           START     TAG
     C                     Z-ADD1         SFSTRT
     C                     WRITESCRN3
     C                     EXFMTSCRN1                      SCRN1
     C                     MOVEA'000000'  *IN,21
05025C                     MOVEA'00'      *IN,31
     C                     MOVEL*BLANKS   ERROR  60
     C*
     C   KA                GOTO END
     C*
     C                     MOVEL*BLANKS   FNAME
     C           FID       IFEQ 0
     C                     ELSE
     C*
     C           FID       CHAINSFCMST               95
     C   95                DO
     C                     MOVELERR,5     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDDO
     C  N95                MOVELSFFRDS    FNAME
     C                     ENDIF
     C*
10037C***                  MOVEL*BLANKS   SCHNAM
     C*
10037C***        SCHSTR    IFNE 0
  |  C*          KEYS1     CHAINSFCSTR              N96
  |  C* N96                MOVELSFLOCD    SCHNAM
  |  C*  96                DO
  |  C*                    MOVELERR,4     ERROR
  |  C*                    SETON                     23
  |  C*                    GOTO START
  |  C*                    ENDDO
10037C***                  ENDIF
    ?C*
    ?C*   Validate Class Status
    ?C*
     C           WCLSTS    IFEQ '?'
     C                     MOVEL'SZSTSF'  TBLNAM
     C                     MOVEL*BLANK    TBLVAL
     C                     CALL 'TBLF03'
     C                     PARM           TBLNAM  6
     C                     PARM           TBLVAL  6
     C                     MOVELTBLVAL    WCLSTS
     C                     ENDIF
     C*
     C           WCLSTS    IFNE *BLANK
     C                     MOVEL'SZSTSF'  TBLNAM
     C                     MOVELWCLSTS    TBLVAL
     C                     CALL 'TBLF04'
     C                     PARM           TBLNAM  6
     C                     PARM           TBLVAL  6
     C                     PARM           TBLDSC 35
     C                     PARM           TBLYN   1
     C           TBLYN     IFNE 'Y'
     C                     MOVELERR,7     ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF                           tblyn <>'y'
     C                     ENDIF                           ZOPDAY<>' '
    ?C*
     C                     Z-ADDSFLLOC    SFSTRT
 ?   C*
     C*-------------------------------------------------------
     C* NEW SEARCH FIELD ENTERED?
     C*
     C   02                DO                              02 = CHG ON SCR
     C                     EXSR NEWOPT
     C                     GOTO START
     C                     END
     C*-------------------------------------------------------
     C* ROLLUP KEY ACTIVATED, LOAD NEXT PAGE
     C   03                DO
     C                     EXSR LDSFLE
     C                     GOTO START
     C                     END
     C*
     C*-------------------------------------------------------
     C* SEE IF THERE WAS A SELECTION (IF SUBFILE NOT EMPTY)
     C*
     C  N51                GOTO START                       NO DETAIL
     C*
     C                     SETOF                     99
     C                     READCSCRN2                    99
     C           *IN,99    DOWEQ'0'
     C           SEL       IFNE *BLANK
     C           SEL       ANDNE'I'
05025C           *IN61     ANDEQ'0'
     C                     MOVELERR,1     ERROR
05025C***                  SETON                     21
05025C                     SETON                     31
     C                     Z-ADDRRN       SFSTRT           sfl start
     C                     UPDATSCRN2
     C                     GOTO START
     C                     ENDIF
     C*
     C                     READCSCRN2                    99
     C                     ENDDO                           END DO 99
     C*                                                     RECORDS
     C*----------------------------------------------------------------
     C* PROCESS DETAIL RECORDS - FIND OUT IF ANY WERE SELECTED
     C*
     C*
     C* NKG                GOTO START
     C*
     C*<F7 = ACCEPT> confirm
     C*
     C           1         DO   SAVRRN    XRRN    50
     C*
     C           XRRN      CHAINSCRN2                98
     C           *IN98     IFEQ '0'
     C           SEL       IFEQ 'I'
     C                     Z-ADD0         NEWYM   60
     C                     CALL 'SFC747'
     C                     PARM           INNUMB  50
     C                     PARM           SFCCL#
     C                     MOVEL*BLANK    SEL
     C                     Z-ADDRRN       SFSTRT           sfl start
     C                     UPDATSCRN2
     C                     ENDIF
05025C           SEL       IFEQ 'X'
  |  C           *IN61     ANDEQ'1'
  |  C                     Z-ADDSFCLID    FID
  |  C                     Z-ADDSFCLOC    SCHSTR
  |  C                     Z-ADDSFCCL#    CLASS#
  |  C                     GOTO END
05025C                     ENDIF
     C                     ENDIF
     C*
     C                     ENDDO                           END SAVRRN
     C*
     C                     GOTO START
     C*
     C           END       TAG
     C                     SETON                     LR
     C                     RETRN
     C*****************************************************************
     C* A NEW SELECTION OPTION WAS SPECIFIED SO GO AND REDISPLAY THE
     C* SUBFILE
     C*
     C           NEWOPT    BEGSR
     C*
     C                     Z-ADD0         RRN     50
     C                     Z-ADD0         SAVRRN  50
     C                     SETON                     50
     C                     WRITESCRN1
     C                     SETOF                     505155
     C*
     C           CLS#      SETLLSFRCLS
     C*
     C                     EXSR LDSFLE
     C*
     C                     ENDSR
     C********************************************************************
     C* LDSFLE - LOAD ONE PAGE OF SUBFILE.                               *
     C********************************************************************
     C           LDSFLE    BEGSR
     C*
     C                     Z-ADDSAVRRN    RRN
     C*
     C           1         DO   SCRNSZ
     C*
     C           NXTREC    TAG
     C                     SETOF                     55
     C                     READ SFRCLS                   55
     C           *IN55     DOWEQ'0'
     C*
     C           FID       IFNE 0
     C           FID       ANDNESFCLID
     C                     GOTO NXTREC
     C                     ENDIF
     C*
10037C***        SCHSTR    IFNE 0
  |  C*          SCHSTR    ANDNESFCLOC
  |  C*                    GOTO NXTREC
10037C***                  ENDIF
     C*
10037C           WTCH#     IFNE 0
  |  C           WTCH#     ANDNESFCTCH
  |  C                     GOTO NXTREC
  |  C                     ENDIF
  |  C*
  |  C           WCLSTS    IFNE *BLANK
  |  C           WCLSTS    ANDNESFCSTS
  |  C                     GOTO NXTREC
10037C                     ENDIF
     C*
     C           CRSCDE    IFNE *BLANKS
     C           CRSCDE    ANDNESFCRSE
     C                     GOTO NXTREC
     C                     ENDIF
     C*
     C                     CALL 'DAT507'
     C                     PARM SFCCSD    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    SDATE
     C*
     C*
     C                     CALL 'DAT507'
18035C***                  PARM SFCCDT    INDATE  80
18035C                     PARM SFCCED    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
18035C***                  Z-ADDOTDATE    CREDTE  80       System Date
18035C                     Z-ADDOTDATE    ENDDTE  80
     C*
     C           SFCTTY    IFEQ '1'
     C                     MOVEL*BLANKS   TNAME
     C           SFCTCH    CHAINSTCMST               91
     C  N91                DO
     C           STFNAM    CAT  STLNAM:1  TNAME
     C           TNAME     CAT  STONAM:1  TNAME
     C                     ENDDO
     C                     ELSE
     C           SFCGME    CHAINECMMBR               97
     C                     MOVELEMBNAM    TNAME
     C                     ENDIF
     C*
     C  N51                SETON                     51
     C                     ADD  1         RRN
     C*
     C                     WRITESCRN2
     C*
     C                     GOTO NXTREC
     C*
     C  N55                END
     C                     ENDDO
     C*
     C                     Z-ADDRRN       SFSTRT
     C                     Z-ADDRRN       SAVRRN
     C*
     C                     ENDSR
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
    ?C** Retrieve Franchise School                                   **
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C           GETFRC    BEGSR
10037C***                  MOVEL*BLANKS   SCHNAM
     C                     SETOF                     99
10037C***        KEYS1     CHAINSFCSTR              N99
10037C**N99                MOVELSFLOCD    SCHNAM
     C                     ENDSR                           PRTDTA
     C*
     C*****************************************************************
    ?C*O*+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++*
**  ?
Please select by 'I' only.                                            1
Franchise ID must not be blank.                                       2
School/School must not be blank.                                      3
School/School not exist, please check.                                4
Franchise ID not exits, please check.                                 5
Course Unit Code is not exist, please check.                          6
    Please eneter a valid class status or blank.                      7

```

### B.3 SFC746FM.DSPF (display file, 140 lines)

```
     A*%%TS  SD  20170310  114232  TAYLH       REL-V7R1M0  5770-WDS
     A*  91/05/17  12:51:06    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      MSGLOC(24)
     A                                      PRINT
     A*  91/05/17  12:36:34    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN2                     SFL
     A*%%TS  SD  20111006  102854  TEECH       REL-V6R1M0  5761-WDS
     A                                      KEEP
     A            SFCRSE         8A  O  8 21
     A            SDATE          8Y 0O  8 32EDTWRD('  /  /    ')
     A                                      COLOR(PNK)
     A            SEL            1A  B  8  2
     A  31                                  DSPATR(RI)
     A  31                                  DSPATR(PC)
     A                                      CHECK(ER)
     A            SFCSTI         4Y 0O  8 54EDTWRD('0 :  ')
     A            SFCCS#         6S 0H
     A            SFCCSD         8S 0H
     A            TNAME         13A  O  8 66
     A            ENDDTE         8Y 0O  8 43EDTWRD('  /  /    ')
     A                                      COLOR(YLW)
     A            SFCDAY         1A  O  8 30COLOR(BLU)
     A            SFCGME         9S 0H
     A            SFCLOC         3Y 0O  8 17COLOR(RED)
     A                                      EDTCDE(Z)
     A            SFCLID         3Y 0O  8 13EDTCDE(Z)
     A            SFCCDT         8S 0H
     A            SFCTCH         5Y 0O  8 60EDTCDE(Z)
     A                                      COLOR(WHT)
     A            SFCETI         4S 0H
     A            SFCCL#         8Y 0O  8  4COLOR(BLU)
     A                                      EDTCDE(Z)
     A            SFCSTS         1A  O  8 80COLOR(RED)
     A*  91/05/17  12:51:06    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1                     SFLCTL(SCRN2)
     A*%%TS  SD  20170310  114232  TAYLH       REL-V7R1M0  5770-WDS
     A                                      SFLSIZ(0014)
     A                                      SFLPAG(0013)
     A                                      CF01
     A N55                                  ROLLUP(03)
     A                                      CHANGE(02)
     A                                      KEEP
     A                                      BLINK
     A                                      OVERLAY
     A N50 51                               SFLDSP
     A N50                                  SFLDSPCTL
     A  50                                  SFLCLR
     A            SFSTRT         4S 0H      SFLRCDNBR
     A                                  1  2'SFC746'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 18'   Licensee Class Information Enqu-
     A                                      iry   '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A                                      DSPATR(HI)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  6  2'Sel       Frch Str Course  Day Sta-
     A                                      rt      End       Start Teacher    -
     A                                             Cls'
     A                                      COLOR(WHT)
     A                                  7  2'I  Class#  ID  Num Code   Code Dat-
     A                                      e       Date      Time  No    Name -
     A                                             Sts'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                  3 25'Franchise ID:'
     A                                      COLOR(WHT)
     A            FID            3Y 0B  3 39EDTCDE(Z)
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                      COLOR(YLW)
     A            FNAME         35A  O  3 43
     A                                  4 25'CrseUnitCode:'
     A                                      COLOR(WHT)
     A            CRSCDE         8A  B  4 39
     A  24                                  DSPATR(RI)
     A  24                                  DSPATR(PC)
     A                                      DSPATR(UL)
     A                                  2  2'Start From:'
     A                                      DSPATR(HI)
     A                                      DSPATR(RI)
     A                                      COLOR(GRN)
     A            CRSU#          6Y 0O  4 48EDTCDE(Z)
     A                                      COLOR(RED)
     A                                  3  2'Class#:'
     A                                      COLOR(WHT)
     A            CLS#           8Y 0B  3 10EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                  3 20'Or'
     A                                      DSPATR(HI)
     A                                      DSPATR(RI)
     A                                      COLOR(PNK)
     A                                  5 25'Teacher#....:'
     A                                      COLOR(WHT)
     A            WTCH#          5Y 0B  5 39EDTCDE(Z)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A                                  5 48'Class Sts :'
     A                                      COLOR(WHT)
     A            WCLSTS         1A  B  5 60
     A  25                                  DSPATR(RI)
     A                                      DSPATR(UL)
     A  25                                  DSPATR(PC)
     A                                  5 62'?'
     A                                      COLOR(BLU)
     A                                  5 64'(Blank for all)'
     A*  91/05/17  12:36:34    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN3
     A*%%TS  SD  20150205  095547  TAYLH       REL-V7R1M0  5770-WDS
     A                                      KEEP
     A            CTLSCR    R        O 22  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                 23  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 23 27'I = View Licensee Class'
     A                                      COLOR(GRN)
     A            ERROR         60A  O 21 10COLOR(RED)
     A  61                             24 27'X = Sel Licensee Class'
     A                                      COLOR(GRN)

```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch-9 prompt (col-7 comment rule included) | 2026-12-20 | Generated for S681 from staged sources; ASCII only, no rendered images; mermaid fenced blocks for all figures; markdown-only deliverables. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S681 | SFC746CL | CALL | entry |
| SFC746CL | RTVUSRPRF | CL command | always (profile retrieval) |
| SFC746CL | SGM580 | CALL | always, before anything else (PRGNM 'SFC746', level 1, class 'SCH') |
| SGM580 | MENUPRF / SCHUSR / SCHUAL / SCHPAL | file reads | inside the auth gate |
| SFC746CL | SFC746 | CALL | only after SGM580 returns 'OK'; 3 sentinel parameters into a 5-parameter PLIST (interface mismatch, section 23.1) |
| SFC746 | MENUCTL | file OPEN / CHAIN record 1 / CLOSE | start-up (constrained, indicator 99 unchecked) |
| SFC746 | DAT508 | CALL | start-up (header date) |
| SFC746 | DAT507 | CALL | start-up (header date conversion; result unused) |
| SFC746 | DAT507 | CALL | per kept row, twice (start date and end date, YMD to DMY) |
| SFC746 | SFCMST | file CHAIN by franchise id | every pass where FID is not 0 |
| SFC746 | TBLF03 | CALL | only when Class Sts is '?' (converts to blank) |
| SFC746 | TBLF04 | CALL | only when Class Sts is non-blank after the '?' conversion |
| SFC746 | SFRCLS | file SETLL / READ | NEWOPT (start-up and F3) and LDSFLE (F11) |
| SFC746 | STCMST | file CHAIN by teacher no | per kept row with SFCTTY = '1' |
| SFC746 | ECMMBR | file CHAIN by member id | per kept row with SFCTTY other than '1' (indicator 97 unchecked) |
| SFC746 | SFC747 | CALL | Enter, per row marked 'I' (INNUMB, SFCCL#); SFC747 not staged |
| SFC746 | (calling program) | program return parameters | Enter with one row marked 'X' in select mode (FID, SCHSTR, CLASS#) |

