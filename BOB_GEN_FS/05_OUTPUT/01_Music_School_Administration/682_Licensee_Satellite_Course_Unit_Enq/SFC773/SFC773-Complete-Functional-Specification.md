# SFC773 -- Licensee/Satellite Course Unit Enquiry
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

**Licensee/Satellite Course Unit Enquiry** (menu S682) is a read-only 5250
enquiry screen that browses the course units assigned to licensee/satellite
schools. The list is driven by the SFRCSU mapping file in key order
(licensee ID, course unit), 14 rows per page, forward paging only; each row
joins the unit description from the course unit master via logical file
SGMCCUL1. F2 opens the Licensee/Satellite School Enquiry screen (SFC667) and
F3 opens the Course Unit Search screen (SGM551). The design intent is that
SEL = I opens a per-row detail screen (SCRN4) and, in a parameter-driven
"select mode", SEL = X returns the chosen row to the caller.

**Auth pattern: none.** The controller SFC773CL makes no SGM580 call and no
GETUSR call; it declares &FID *DEC(3) VALUE(999) and &CRSE *CHAR(8)
VALUE(' ') and calls SFC773 with exactly those values. There is no PRGNM
quirk because no auth call exists at all (contrast S678/SFC753CL, which gate
via SGM580, and the SGM672/IU family, which use GETUSR). **Batch job: none**
-- no SBMJOB, no MSGJOBQ, no queue lookup; the work runs in-job as an
interactive display session.

Because the CLP hard-codes 999/blank, the program always starts in full-list
mode (search fields cleared, select mode OFF); the parameter-driven
select-mode entry is dormant in the staged source.

Two static-analysis findings on the staged source are material (details in
section 23): (1) the subfile-changed indicator (02) is tested before the SEL
codes, so any typed selection code reloads the list before it is processed --
the detail screen (SCRN4) and the X-select exit are effectively unreachable
by normal user input; (2) the values returned from F2/F3 are never written
back into the search fields, so helper-screen selections do not filter the
list.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SFC773CL.CLP | 14 | Controller: two default-valued variables, single CALL to SFC773 |
| SFC773.RPG | 234 | List panel: start-up, subfile load, F1/F2/F3, selection pass, detail subroutine |
| SFC773FM.DSPF | 163 | Display file: SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (legend overlay), SCRN4 (detail) |

Column-7 audit ground truth (project rule: a line is a comment only if
column 7 is '*' or '-'): SFC773.RPG 234 lines, column-7 '*' = 70 comment
lines, column-7 '-' = 0. Twenty non-ASCII bytes (17 x 0x9A, 3 x 0x98) sit in
the sequence-number area (column 5) of lines 1-8, 49, 55, 58-59, 61-62,
72-73, 113, 129, 142, 168. Seventeen of those are column-7 comment lines;
the three 0x98 bytes (lines 55, 142, 168) sit on active TAG lines (START,
END, READER). No active statement is hidden in a comment and no comment is
mistaken for code; the high bytes are EBCDIC-derived artifacts of the
sequence-number area. SFC773CL.CLP: 14 lines, 0 column-7 comments (CL uses
/* */ comments), 0 non-ASCII bytes. SFC773FM.DSPF: 163 lines, 16 column-7
'*' comment lines (compiler carry stamps), 0 non-ASCII bytes.

### 1.2 Scope

In scope: controller behaviour, start-up sequence, search and paging, F1/F2/
F3 handling, selection pass, detail screen, indicator map. Out of scope /
not traceable: SFC667 and SGM551 internals beyond their staged entry
contracts, the record layouts of SFCMST and SFRCSU (not staged), the exact
production SCHUSR layout, and the runtime effect of the extra PARM operands
on the SFC667/SGM551 calls. Where those internals matter this document
states: "Unable to determine from source code."

## 2. Program Overview

### 2.1 SFC773CL (CLP, controller, 14 lines)

1. Header comment block (lines 1-6): program SFC773CL, created by Janice Tay
   12/02/15; the modification table (line 5) is blank.
2. `DCL VAR(&FID) TYPE(*DEC) LEN(3) VALUE(999)` (line 8).
3. `DCL VAR(&CRSE) TYPE(*CHAR) LEN(8) VALUE(' ')` (line 9).
4. `CALL PGM(SFC773) PARM(&FID &CRSE)` (line 12).
5. END label: plain ENDPGM (line 14). No MONMSG, no OVRPRTF, no RTVUSRPRF,
   no SGM580, no GETUSR, no SBMJOB, no MSGJOBQ.

**Auth pattern: none** -- the controller performs no authorization of any
kind; access is controlled by menu availability. **Batch job: none** -- no
SBMJOB/MSGJOBQ; work runs in-job.

### 2.2 SFC773 (OPM RPG, 234 lines)

| Aspect | Value |
|---|---|
| Files | SFC773FM (CF E WORKSTN, KINFDS INFDS, RRN KSFILE SCRN2); MENUCTL (IF E, UC); SFCMST, SFRCSU, SGMCCUL1, SCHUSR (IF E K) -- all externally described |
| D-spec | None staged. Display-file fields come from SFC773FM; helper fields (QFULID, STR#, XGUNUM, XGUSNM, SCRNSZ, SAVRRN, RRN) exist only via inline definitions on C-spec lines. INFDS DS subfield SFLLOC (offset 378) is defined in the I-spec |
| E-list | None -- the display file has no ERR messages and no message codes are issued anywhere |
| *ENTRY PLIST | PARM YFULID 30 (licensee ID slot, from CLP &FID); PARM YFUMCU 8 (course unit slot, from CLP &CRSE) |
| Start-up | YFULID IFEQ 999 -> SETOF 72, zero WFULID and YFULID, blank WFUMCU and YFUMCU; ELSE SETON 72 (lines 28-36). YFULID IFNE 0 -> prefill WFULID/WFUMCU from the parameters (lines 38-41). Z-ADD 14 SCRNSZ (line 43). OPEN/CHAIN(99)/CLOSE MENUCTL (lines 45-47). CALL 'DAT508' PARM SCDATE (lines 50-51). EXSR NEWOPT (line 53) |
| Panel loop | START TAG; WRITE SCRN3; EXFMT SCRN1 (lines 55-57); KA -> END (line 60); KB -> SFC667 branch (lines 63-71); KC -> SGM551 branch (lines 74-82); Z-ADDSFLLOC SFSTRT (line 84); 02 -> NEWOPT (lines 89-92); 03 -> LDSFLE (lines 97-100); N51 -> re-display (line 105); SETOF 99; READC SCRN2 99; DOWEQ SEL-processing loop (lines 110-136); GOTO START (line 140) |
| Detail | DSPDTL BEGSR (lines 196-233): clear detail fields, CHAIN SFCMST (91) for franchise description, CHAIN SGMCCUL1 (92) for unit description, DAT507 x2 (YMD to DMY), CHAIN SCHUSR (96) x2 for user names, EXFMT SCRN4 |
| Exit | END TAG: SETON LR, RETRN (lines 142-144) |

### 2.3 SFC773FM.DSPF (163 lines)

File control: DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24), PRINT (screen
print key); no E-format, no CHKDFLT.

- SCRN2 (subfile, KEEP): SEL 1A B (8,2, CHECK(ER), UL); XFULID 3Y 0 O (8,4,
  EDTCDE(3), YLW); XFUMCU 8A O (8,8); XGUDSC 30A O (8,17, BLU); XFUSCU 12A O
  (8,48); XFUSCS 10A O (8,61, YLW); XFUSLV 2Y 0 O (8,73, EDTCDE(4), PNK);
  XFUSTY 1A O (8,77, GRN).
- SCRN1 (SFLCTL(SCRN2)): SFLSIZ(0015), SFLPAG(0014), CF01/CF02/CF03,
  ROLLUP(03) active only while N55, CHANGE(02), KEEP, BLINK, OVERLAY,
  SFLDSP(N50 51), SFLDSPCTL(N50), SFLCLR(50), SFSTRT 4S 0 SFLRCDNBR. Header:
  'SFC773-1' (1,3 WHT); CTLCTR from MENUCTL (1,18, RI); "Search
  Licensee/Satelite Course - Unit  " (2,18, RI); Date: SCDATE 8Y 0 (1,71,
  EDTWRD '  /  /    ', YLW HI); Time: TIME (2,71, YLW HI). "Start at
  Licensee Id/Course Unit:" (4,3); WFULID 3Y 0 B (4,37, EDTCDE(4), UL) +
  '/' (4,41, BLU) + WFUMCU 8A B (4,43, UL). Column legend lines 6-7 (UL):
  "Sel # <--- YMA Course Unit ... Course Unit  Course Cde- Lvl Type".
- SCRN3 (KEEP overlay): CTLSCR from MENUCTL (22,2); "Cmd 01 = End" (23,2);
  "Cmd 03 = YMA Course Unit" (23,26); "Roll Keys to Page" (23,63); "Cmd 02 =
  Franchise ID" (24,2); "Sel: I-View Details" (24,26, BLU); "X-Select Code"
  (24,46, BLU) shown only when indicator 72 is ON.
- SCRN4 (CF01, KEEP, BLINK): 'SFC773-2' (1,3); CTLCTR 40A (1,18, RI); Date
  SCDATE (1,71); title "Licensee/Satelite Course Unit Details  " (2,18, RI);
  Time (2,71). Body: Licensee Id XFULID (4,30, EDTCDE(4), YLW) + YFFRDS 40A
  (4,39); YMA Course Unit XFUMCU (6,30) + YGUDSC 40A (6,39, PNK);
  "Licensee/Satelite Details:" (8,11, RED UL); Course Unit XFUSCU (9,30);
  Course Code XFUSCS (10,30); Course Level XFUSLV 2S 0 (11,30); Course Type
  XFUSTY (12,30); Created By XFUCID 5Y 0 EDTCDE(Z) (15,30) + XFUCIT 30A
  (15,41, BLU); Create Date/Time VFUCDT 8Y 0 (16,30) + XFUCTI 6Y 0 (16,41);
  Last Updated By XFUUID 5Y 0 EDTCDE(Z) (18,30) + XFUUIT 30A (18,41, BLU);
  Last Update Date VFUUDT (19,30) + XFUUTI (19,41); CTLSCR (22,2); "Cmd 01=
  Return" (23,2).

## 3. Functional Specification

### 3.1 What the module does (business language)

- Browses all course-unit assignments for licensee/satellite schools
  (14 rows per page, forward paging only).
- Shows the unit description, course unit name, course code, level and type
  inline on each list row.
- Launches two helper search screens: Franchise ID (F2 -> SFC667) and YMA
  Course Unit (F3 -> SGM551).
- Intended (as designed in the staged source): SEL = I opens the row's
  detail screen; SEL = X in select mode returns the row to the caller. As
  staged, both are blocked by the subfile-changed re-search (section 23.1).
- Ends on F1 (Cmd 01 = End).

### 3.2 Inputs

| Field | Name | Format | Required | Notes |
|---|---|---|---|---|
| Selection flag | SEL | 1A CHECK(ER), per row | per row | I = view detail, X = select (select mode only), anything else cleared silently |
| Start at Licensee Id | WFULID | 3Y 0 EDTCDE(4) | no (display + input) | typed values are not used for re-search (BR-006) |
| Start at Course Unit | WFUMCU | 8A | no (display + input) | same |
| Function keys | F1 / F2 / F3, rollup | - | - | End / Franchise ID / YMA Course Unit / next page |

### 3.3 Processing

Start-up per section 2.2. NEWOPT: SETLL SFRCSU on KEYS1 (WFULID, WFUMCU);
RRN = 0, SAVRRN = 0; indicator 50 ON; WRITE SCRN1 (subfile cleared);
indicators 50/51/55 OFF; EXSR LDSFLE. LDSFLE: reads up to SCRNSZ = 14
records (55 = read EOF); per record: 51 ON, RRN + 1, SEL blank, SFULID ->
XFULID, SFUMCU -> XFUMCU, XGUDSC blanked then CHAIN SGMCCUL1 by XFUMCU (92 =
not found, else SGUDSC -> XGUDSC), SFUSCU/SFUSCS/SFUSLV/SFUSTY copied,
WRITE SCRN2; at page end SFSTRT = RRN (anchors the subfile's last line via
SFLRCDNBR for the next page) and SAVRRN = RRN.
Main loop per section 2.2. Detail (DSPDTL): clears the detail fields,
chains SFCMST by XFULID (91 -> YFFRDS blank), chains SGMCCUL1 by XFUMCU
(92 -> YGUDSC blank), calls DAT507 for SFUCDT -> VFUCDT and SFUUDT ->
VFUUDT (YMD to DMY), copies the audit time/ID fields, chains SCHUSR by
XFUCID (96 -> XFUCIT blank) and by XFUUID (96 -> XFUUIT blank), EXFMT
SCRN4; F1 returns to the list.

### 3.4 Outputs

- On-screen list and detail displays only. No database writes, no spooled
  output, no submitted jobs. The only UPDATE operations clear the on-screen
  SEL flag of subfile rows.
- In select mode (not reachable from the menu), the program's output is the
  pair YFULID/YFUMCU written back to the caller's parameters by reference.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S682 "Licensee/Satellite Course Unit Enq" | entry |
| Controller | SFC773CL | two defaulted parameters, single CALL; no auth, no batch |
| Presentation | SFC773FM SCRN1/SCRN2/SCRN3/SCRN4 | subfile list + overlay legend + detail |
| Application logic | SFC773.RPG | search, paging, helper dispatch, selection pass, detail builder |
| Data access | SFRCSU/SFCMST/SGMCCUL1/SCHUSR/MENUCTL (read-only) | no writes |
| Services | SFC667 (F2), SGM551 (F3), DAT507, DAT508 | helper screens and date utilities |

## 5. Process Flow

```mermaid
flowchart TD
    A[Menu S682 calls SFC773CL] --> B[SFC773CL calls SFC773 with 999 and blank]
    B --> C{Licensee Id parameter is 999?}
    C -->|yes| D[Clear search fields, select mode off]
    C -->|no| E[Select mode on, prefill search fields from parameters]
    D --> F[Get system date via DAT508]
    E --> F
    F --> G[New Search: SETLL mapping file by Licensee Id and Course Unit]
    G --> H[Load up to 14 rows, join unit description from course unit master]
    H --> I[Display list screen with legend]
    I --> J{User action}
    J -->|F1 End| K[Return to caller]
    J -->|F2 Franchise ID| L[Open SFC667 licensee search]
    L --> M{SFC667 returned a licensee Id?}
    M -->|yes| I
    M -->|no, cancel| N[Zero Licensee field, re-search from start]
    N --> G
    J -->|F3 Course Unit| O[Open SGM551 course unit search]
    O --> P{SGM551 returned a unit?}
    P -->|yes| I
    P -->|no, cancel| Q[Blank Course Unit field, re-search from start]
    Q --> G
    J -->|Rollup key| R[Load next 14 rows]
    R --> I
    J -->|Enter| S{Subfile changed since display?}
    S -->|yes| G
    S -->|no| T[Scan rows for SEL codes]
    T --> U{Any row SEL = X?}
    U -->|yes, select mode on| V[Copy row Id and unit into parameters, end program]
    U -->|no| W{Any row SEL = I?}
    W -->|yes| X[Show detail screen SCRN4, F1 returns to list]
    X --> I
    W -->|no| Y[Silently clear any invalid SEL codes]
    Y --> I
```

Figure 1 -- process flow (render separately). Per BR-011, a typed SEL code
sets the subfile-changed indicator, so the S-to-G branch fires before the
SEL scan whenever the user has typed anything into the list.

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | Start-up: YFULID = 999 | SETOF 72; zero WFULID/YFULID; blank WFUMCU/YFUMCU (full-list mode) | RPG 28-33 |
| D2 | Start-up: YFULID <> 999 | SETON 72 (select mode) | RPG 34-36 |
| D3 | YFULID <> 0 after D1/D2 | prefill WFULID = YFULID, WFUMCU = YFUMCU | RPG 38-41 |
| D4 | *INKA (F1) on | GOTO END (SETON LR, RETRN) | RPG 60, 142-144 |
| D5 | *INKB (F2) on | zero QFULID; CALL SFC667 PARM 100 QFULID, PARM STR# 30 | RPG 63-67 |
| D6 | after D5: QFULID <> *ZEROS | GOTO START (re-display; selection discarded) | RPG 68 |
| D7 | after D5: QFULID = *ZEROS | WFULID = 0, SETON 02 (full re-search) | RPG 69-70 |
| D8 | *INKC (F3) on | blank XGUSNM; CALL SGM551 PARM 0 XGUNUM 60, PARM WFUMCU XGUSNM 8 | RPG 74-78 |
| D9 | after D8: XGUSNM <> *BLANK | GOTO START (re-display; selection discarded) | RPG 79 |
| D10 | after D8: XGUSNM = *BLANK | WFUMCU = blank, SETON 02 (re-search) | RPG 80-81 |
| D11 | 02 on (subfile changed, or D7/D10) | EXSR NEWOPT, GOTO START | RPG 89-92 |
| D12 | 03 on (rollup) | EXSR LDSFLE, GOTO START | RPG 97-100 |
| D13 | N51 (no rows on the page) | GOTO START (re-display empty list) | RPG 105 |
| D14 | SEL = 'X' on a subfile row | blank SEL, UPDATE row; if 72 on: YFULID = XFULID, YFUMCU = XFUMCU, GOTO END | RPG 114-121 |
| D15 | SEL = 'I' on a subfile row | blank SEL, UPDATE row, EXSR DSPDTL, GOTO START | RPG 123-128 |
| D16 | SEL other non-blank | blank SEL, UPDATE row, no message | RPG 130-133 |

Indicator map: 02 = subfile changed (DSPF CHANGE) / re-search trigger;
03 = rollup next page (ROLLUP, active while N55); 50 = subfile clear
(program-set); 51 = rows on page (program-set); 55 = SFRCSU read EOF
(program-set; also gates ROLLUP); 72 = select mode (program-set in the F7
slot; also gates the "X-Select Code" legend text); 91 = SFCMST chain not
found; 92 = SGMCCUL1 chain not found; 96 = SCHUSR chain not found; 99 =
MENUCTL chain status at start-up (never tested) and READC SCRN2 EOF; 1 =
MENUCTL file status (set by the chain, never tested). Function keys: *INKA
= F1, *INKB = F2, *INKC = F3. Note: 72 sits in the F7 slot but is a
program-set mode flag; the screen defines no CF07 and no F7 handler.

## 7. State Transitions

The module keeps no persistent state: nothing is written, nothing is
queued. Lifecycle of one invocation: STARTUP (999 test, prefill, MENUCTL
chain, DAT508 date) -> NEWOPT (search + first page) -> LOOP (re-display;
F2/F3 helper screens; forward paging; selection pass) -> END (F1, or
X-select in select mode). Intra-session state: RRN/SAVRRN (read position
in SFRCSU), SFSTRT (subfile anchor), SFLLOC (current subfile record
number), WFULID/WFUMCU (search fields), indicator 72 (mode). All indicators
except 72 are re-evaluated or reset on every loop pass.

## 8. Business Rules

# Licensee/Satellite Course Unit Enquiry

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Course Unit Enquiry (S682) |
| Primary Program | SFC773 (OPM RPG) |
| Control Program | SFC773CL (CL) |
| Display File | SFC773FM (5250, subfile SCRN2) |
| Staged Source | 01_SOURCE_FILE/SFC773CL_LicenseeSatellite_Course_Unit_Enq (3 members) |
| Live Source Library | BIBASSRC (SCSRC) |
| Document Standard | Business View v2 |
| Basis | Reverse-engineered from staged source only |

---

## 1. System Overview

The Licensee/Satellite Course Unit Enquiry module (menu option S682) allows users
to browse the list of YMA course units assigned to licensee/satellite schools in
the Music School Administration System. The list is driven by the
Licensee/Satellite Course Unit mapping file (SFRCSU), which is ordered by
licensee ID and then course unit. For each row the screen also shows descriptive
data (unit description, course unit name, course code, course level, course
type) looked up from the course unit master, and a detail screen (SCRN4) can
show the full record including the franchise description and audit fields
(created by / date / time, last updated by / date / time).

Two helper search screens are launched from the list:

- Cmd 02 (F2) -- Franchise ID search: the Licensee/Satellite School Enquiry
  screen (SFC667).
- Cmd 03 (F3) -- YMA Course Unit search: the Course Unit Search screen
  (SGM551).

The screen is a 24-line 5250 display with a 14-row subfile page. Paging is
forward-only via the rollup key.

The program was created 12/02/2015 by Janice Tay (source header, Yamaha Req:
"Licensee/Satelite Course Unit Enquiry"). The source comments and screen text
spell "Satellite" as "Satelite"; that spelling is preserved where screen text
is quoted in this document set.

---

## 2. How to Access

| Aspect | Detail |
|---|---|
| Menu | Option S682 "Licensee/Satellite Course Unit Enquiry" |
| Entry program | SFC773CL (CL) |
| Parameters | &FID *DEC(3) default 999; &CRSE *CHAR(8) default blank. Both are passed unchanged to SFC773 |
| Authorization | NONE. The CLP makes no SGM580 call and no GETUSR call. The RPG performs no user authority test. Access is controlled by menu availability only |
| Job type | In-job interactive session. No SBMJOB, no MSGJOBQ |
| Startup mode | Because the menu always passes 999, the program always starts in full-list mode: search fields cleared, select mode off, complete mapping list displayed from the top |

Because the CLP hard-codes 999/blank, the parameter-driven "select mode"
described in BR-002 is never activated from this menu in the staged source.

---

## 3. User Stories (Summary)

The full story set with acceptance criteria is in SFC773-User-Stories.md.
Summary:

- US-01: Browse all licensee/satellite course unit assignments (14-row paged
  list, forward paging).
- US-02: See descriptive detail for a course unit directly in the list (unit
  description, course unit name, course code, level, type).
- US-03: Launch the Franchise ID search screen from the list (F2).
- US-04: Launch the YMA Course Unit search screen from the list (F3).
- US-05: View full detail of a mapping record (I selection) including
  franchise description and audit fields.
- US-06: (reserved) Mark a row X and return the selection to a calling program
  -- only available in parameter-driven select mode, which the menu never
  activates.
- US-07: Leave the enquiry screen at any time (F1).

---

## 4. Business Rules

### BR-001 Menu entry is always full-list mode
The menu option calls SFC773CL, which always passes 999 as the licensee ID and
a blank course unit. When the program detects 999 it clears the licensee and
course unit search fields, zeroes its internal copies of the parameters, and
turns select mode OFF (indicator 72). The list is then loaded from the first
record of the mapping file.

### BR-002 Parameter-driven select mode (reserved, not reachable from menu)
If the licensee ID parameter is anything other than 999, the program turns
select mode ON: the legend shows "X-Select Code", and a row marked X ends the
program with that row's licensee ID and course unit copied into the program
parameters (returned to the caller by reference, per OPM pass-by-reference
program call semantics). If the licensee ID parameter is non-zero, the search
fields are pre-filled with the parameter values and the list starts at that
position. No staged caller ever passes a non-999 value, so this mode is
dormant in the staged source.

### BR-003 List content
Each row of the list is one record of the Licensee/Satellite Course Unit
mapping (SFRCSU) and displays: a SEL flag (input, underlined), the licensee ID
(3 digits, zero-padded display, yellow), the course unit (8 characters), the
course unit description (30 characters, blue; looked up from the course unit
master, blank when not found), the course unit name (12 characters), the
course code (10 characters, yellow), the course level (2 digits, pink) and the
course type (1 character, green).

### BR-004 Page size is fixed at 14 rows
The rows-per-page count is hard-coded to 14 in the program, matching the
display file's 14-row subfile page definition (SFLPAG 0014 / SFLSIZ 0015).
Only 14 rows are loaded per page regardless of terminal size.

### BR-005 List start position
The list starts at the first record at or after the (licensee ID, course unit)
search position (SETLL semantics). An exact match starts at that record; a
non-matching position starts at the next-higher record. In full-list mode
(0/blank) the list starts at the first record of the file.

### BR-006 Enter does not re-search from the on-screen fields
The "Start at Licensee Id/Course Unit" fields accept input, but there is no
code path that re-runs the search using values typed directly into them.
Only the F2/F3 cancel branches (BR-007, BR-008) and the subfile-changed
branch (BR-011) re-run the search. Pressing Enter with the list unchanged
merely re-displays the list.

### BR-007 F2 launches the Franchise ID search
F2 opens the Licensee/Satellite School Enquiry screen (SFC667). The staged
call passes the constant 100 as the first parameter and the program's QFULID
field (30 digits, cleared to zero before the call) as the second parameter;
OPM program calls pass parameters by reference, so SFC667 can write back
through QFULID. After return:

- If QFULID comes back non-zero (a licensee was selected), SFC773 re-displays
  the list WITHOUT copying the value into the search field -- the staged code
  discards the selection.
- If QFULID comes back all zeros (cancel / no selection), SFC773 zeroes the
  Licensee search field and reloads the full list.

Additional PARM operand values on the staged call (literal STR# and 30) exceed
the two parameters declared in the staged SFC667 entry list; their runtime
role is Unable to determine from source code.

### BR-008 F3 launches the YMA Course Unit search
F3 opens the Course Unit Search screen (SGM551). The staged call passes the
literal 0 as the first parameter and the program's XGUNUM field (60
characters, never initialized anywhere in the staged source) as the second
parameter (pass by reference). Before the call the program blanks its own
XGUSNM field; after the call it tests XGUSNM:

- If XGUSNM is non-blank after the call, SFC773 re-displays the list without
  copying the value into the search field (selection discarded by the staged
  code).
- If XGUSNM is blank, SFC773 blanks the Course Unit search field and reloads
  the list.

Note: in the staged source the field bound positionally to SGM551's second
declared parameter is the caller's 60-character XGUNUM field, not XGUSNM, and
XGUSNM is never assigned after the call; whether a selected short name
actually returns into XGUSNM is Unable to determine from source code. The
user-visible outcome is the same under either reading: the list is
re-displayed and the (already empty in menu mode) search field is at most
cleared. The additional operand values (60, WFUMCU, 8) are not consumed by
the staged SGM551's two-parameter entry list; their runtime role is Unable to
determine from source code.

### BR-009 Forward paging only
The rollup key loads the next 14 records of the mapping file. There is no
provision for backward paging and no explicit "back to top" action; the only
way to restart the list is through the F2/F3 cancel branches, which in menu
mode (empty search fields) re-run the search from the first record.

### BR-010 X selection returns the row to the caller (select mode only)
In select mode (indicator 72 ON), when the user types X in the SEL field of a
row and presses Enter, the program copies that row's licensee ID and course
unit into the program parameters and ends, returning the selection to the
calling program. From menu S682 select mode is never ON, so this path is
unreachable from the menu (see also BR-011).

### BR-011 I selection shows the detail screen (unreachable as staged)
When the user types I in the SEL field of a row and presses Enter, the
intended behaviour is to display the detail screen (SCRN4), which shows:
licensee ID (yellow) and franchise description (from the Licensee/Satellite
Master, blank when not found); course unit and its description (pink); under
the red underlined "Licensee/Satelite Details:" heading the course unit name,
course code, course level and course type; and the audit block -- Created By
(ID, zero-decimal display plus resolved user name in blue) and Create
Date/Time (converted from 8-digit YMD storage to DMY), Last Updated By (ID
plus name) and Last Update Date/Time. F1 (Cmd 01 = Return) goes back to the
list.

Static-analysis caveat: the display file sets the subfile-changed indicator
(02) whenever any subfile field, including SEL, is edited, and the program
tests indicator 02 (re-search and subfile reload, which erases the typed SEL)
before it ever tests the SEL codes. As staged, a typed I is therefore wiped
by the reload before the detail screen can be shown. Live-system verification
is recommended (see Known Gaps).

### BR-012 Invalid selection codes are cleared silently
A SEL value that is neither I nor X is blanked and the row is updated with no
message or confirmation of any kind.

### BR-013 Empty results show an empty list
If the search position matches no mapping records, the list area is empty
(zero rows) and no message is displayed. The header and legend remain and
F2/F3/F1 continue to work.

### BR-014 Not-found lookups degrade to blank fields
In the list, a failed course unit master lookup (by unit short name) leaves
the unit description blank. On the detail screen, failed licensee master,
unit master or user master lookups leave the franchise description, unit
description or user name blank respectively. No message is issued in any of
these cases.

### BR-015 Date and time display
The header date is the system date obtained from DAT508 with century,
displayed as 8 digits in DD/MM/YYYY form (EDTWRD '  /  /    '). The header
time is the current time of day. Audit dates on the detail screen are
converted by DAT507 from YMD (8-digit numeric storage) to DMY before display;
audit times are displayed as stored.

### BR-016 No in-module authorization; in-job run
The CLP performs no authorization call (no SGM580, no GETUSR) and the RPG
performs no user test. The session runs in-job (no SBMJOB/MSGJOBQ) and is
interactive and read-only (no data file is updated or deleted; the only
UPDATE operations clear the on-screen SEL flag of subfile rows). MENUCTL is
opened, chained (unique) and closed at startup; its record supplies the
controller text shown on the screens. No MENUCTL field is read by code, so
no authority decision based on it is observable in the staged source.

---

## 5. Process Flow

### 5.1 Stages

1. Startup: SFC773CL calls SFC773 with 999/blank. The program detects the 999
   sentinel, clears the search fields, turns select mode OFF, fixes the page
   size to 14, opens/chains/closes MENUCTL, fetches the system date via
   DAT508, and runs the New Search subroutine.
2. New Search (NEWOPT): SETLL on SFRCSU by (WFULID, WFUMCU), counters reset,
   subfile cleared, first page loaded.
3. Load page (LDSFLE): up to 14 records read from SFRCSU; for each record the
   course unit description is joined from SGMCCUL1 by unit short name; the
   row is written to the subfile.
4. Main display loop: legend (SCRN3) written, list screen (SCRN1) displayed.
   F1 ends the program. F2/F3 open the helper search screens (see BR-007/
   BR-008). Indicator 02 re-runs New Search; indicator 03 loads the next
   page; with no records the loop simply re-displays.
5. Selection pass: with no subfile change, the subfile is scanned; SEL = X
   (select mode only) returns the row and ends; SEL = I opens the detail
   screen; any other non-blank SEL is cleared silently.
6. Detail screen (DSPDTL): clears the detail fields, chains SFCMST for the
   franchise description, chains SGMCCUL1 for the unit description, converts
   both audit dates via DAT507, chains SCHUSR twice to resolve the created-by
   and updated-by names, and displays SCRN4. F1 returns to the list.

### 5.2 Flow diagram

```mermaid
flowchart TD
    A[Menu S682 calls SFC773CL] --> B[SFC773CL calls SFC773 with 999 and blank]
    B --> C{Licensee Id parameter is 999?}
    C -->|yes| D[Clear search fields, select mode off]
    C -->|no| E[Select mode on, prefill search fields from parameters]
    D --> F[Get system date via DAT508]
    E --> F
    F --> G[New Search: SETLL mapping file by Licensee Id and Course Unit]
    G --> H[Load up to 14 rows, join unit description from course unit master]
    H --> I[Display list screen with legend]
    I --> J{User action}
    J -->|F1 End| K[Return to caller]
    J -->|F2 Franchise ID| L[Open SFC667 licensee search]
    L --> M{SFC667 returned a licensee Id?}
    M -->|yes| I
    M -->|no, cancel| N[Zero Licensee field, re-search from start]
    N --> G
    J -->|F3 Course Unit| O[Open SGM551 course unit search]
    O --> P{SGM551 returned a unit?}
    P -->|yes| I
    P -->|no, cancel| Q[Blank Course Unit field, re-search from start]
    Q --> G
    J -->|Rollup key| R[Load next 14 rows]
    R --> I
    J -->|Enter| S{Subfile changed since display?}
    S -->|yes| G
    S -->|no| T[Scan rows for SEL codes]
    T --> U{Any row SEL = X?}
    U -->|yes, select mode on| V[Copy row Id and unit into parameters, end program]
    U -->|no| W{Any row SEL = I?}
    W -->|yes| X[Show detail screen SCRN4, F1 returns to list]
    X --> I
    W -->|no| Y[Silently clear any invalid SEL codes]
    Y --> I
```

Note on the diagram: per BR-011, typing a SEL code sets the subfile-changed
indicator, so in the staged source the "Subfile changed? = yes" branch
(S to G) fires before the SEL scan whenever the user has typed anything into
the list. The SEL scan (T onward) therefore only executes with an unchanged
subfile, in which case every SEL field is blank.

---

## 6. Validation Rules

- SEL: 1-character input field with CHECK(ER). ER is a numeric check
  category and imposes no practical restriction on a one-character field;
  any character is accepted at the display level and validated by code
  (I or X; anything else cleared silently per BR-012).
- WFULID: 3-digit numeric field (displayed zero-padded to 4 digits). Numeric
  input only, enforced by the display subsystem.
- WFUMCU: 8-character field, any characters.
- The display file defines no E-format (error format) and no CHKDFLT, and no
  program code issues a message (no CHGVAR *MSG in the RPG, no MONMSG in the
  CLP). All not-found lookups degrade to blank fields (BR-014). MSGLOC(24) is
  declared on the file but never used by the code.
- The 5250 display subsystem enforces field types on all input.

---

## 7. Data Entities

| Business Entity | Physical / Logical File | Access in this module | Role |
|---|---|---|---|
| Licensee/Satellite Course Unit mapping | SFRCSU | SETLL + READ (keyed) | The list data: one row per licensee/satellite and course unit assignment, including course attributes and audit fields |
| Course Unit (description) | SGMCCUL1 (logical file on SGMCCU) | CHAIN by unit short name | Unit description for list rows and the detail screen |
| Licensee/Satellite Master | SFCMST | CHAIN by licensee ID | Franchise description on the detail screen |
| School User Master | SCHUSR | CHAIN by audit user ID | Resolves created-by / updated-by IDs to user names on the detail screen |
| Menu Control | MENUCTL | OPEN, CHAIN (unique), CLOSE | Supplies the controller text shown in the header and legend; no MENUCTL field is read by code |
| Screen | SFC773FM | CF E WORKSTN, subfile SCRN2 | The display file (not a data entity) |

Key notes:

- SFRCSU is positioned by the program's key list (WFULID, WFUMCU), i.e.
  licensee ID plus course unit. The record fields referenced by the program
  are SFULID, SFUMCU, SFUSCU, SFUSCS, SFUSLV, SFUSTY and the audit pair
  SFUCDT/SFUCTI/SFUCID and SFUUDT/SFUUTI/SFUUID.
- The staged SGMCCUL1 logical file definition keys SGMCCU by unit short name
  (SGUSNM); the program reads SGUDSC (unit description) from it.
- Staged copies of SCHUSR (04_School_Fee_Term_Table,
  05_Opening_Hours_Administration, SGM534) key SCHUSR on SCHNUM (5 digits)
  and do not show an SFCUSR field; the program chains with the audit user ID
  field. The exact production SCHUSR layout used by this chain is Unable to
  determine from source code.
- No staged DDS exists for SFCMST or SFRCSU: record layouts beyond the fields
  referenced in the staged RPG are Unable to determine from source code.

---

## 8. External Interfaces

| Interface | Type | Direction | Notes |
|---|---|---|---|
| Menu option S682 | CL menu | In | Calls SFC773CL |
| SFC667 Licensee/Satellite School Enquiry | OPM RPG (staged) | Out (F2) | See BR-007 for parameter notes |
| SGM551 Course Unit Search | OPM RPG (staged) | Out (F3) | See BR-008 for parameter notes |
| DAT508 | Shared utility (CTLSRC) | Out | Returns the system date with century into SCDATE |
| DAT507 | Shared utility (CTLSRC) | Out | Converts created / updated dates from YMD to DMY for display |

Availability: SFC667 staged (01_SOURCE_FILE/SFC667CL_LicensesSatellite_
School_Enquiry); SGM551 staged (01_SOURCE_FILE/SGM551_Course_Unit_Search);
DAT507, DAT508 and MENUCTL available in BIBASSRC/CTLSRC per project rule
10.5.

---

## 9. Security

- No authorization check in the CLP (no SGM580, no GETUSR) and no user
  authority test in the RPG. Most other modules in this system call SGM580;
  S682 does not.
- The module is read-only: no data file is updated or deleted (the only
  UPDATE operations clear the on-screen SEL flag of subfile rows).
- Access is controlled solely by the visibility of the menu option.
- The MENUCTL chain at startup (BR-016) fetches a control record for the
  session; no authority decision based on it is observable in the staged
  source.

---

## 10. Error Messages

None. The display file defines no E-format and no message text, and no
program code issues a message. The observable failure behaviours are:

- Not-found lookups (licensee master, unit master, user master) leave the
  corresponding display field blank.
- An empty search result shows an empty list area with no message (BR-013).
- Invalid SEL codes are cleared silently (BR-012).

---

## 11. Known Gaps

1. The staged SFC773.RPG has no D-spec section. Fields such as QFULID, STR#,
   XGUNUM, XGUSNM, SCRNSZ, SAVRRN and RRN exist only via inline definitions
   on C-spec lines or via the display file; the full D attributes of the
   helper fields are Unable to determine from source code.
2. F2/F3 parameter binding: see BR-007/BR-008. Extra PARM operand values on
   both calls exceed the two-parameter entry lists of the staged called
   programs; their runtime role is Unable to determine from source code, and
   for F3 it is additionally unresolvable from the staged source whether a
   selected unit short name actually returns into XGUSNM.
3. Detail screen reachability (BR-011): static analysis indicates the I/X
   selection pass is bypassed by the subfile-changed indicator; live-system
   verification is recommended before treating SCRN4 as dead code.
4. No staged DDS for SFCMST or SFRCSU: record layouts beyond the fields
   referenced in the staged RPG are Unable to determine from source code.
5. Staged SCHUSR copies do not show the exact production layout used by the
   audit-name chains.
6. The staged SGMCCUL1 confirms a logical file keyed on SGUSNM; the physical
   SGMCCU record fields are not staged.

---

## 12. Modernisation Notes

- The hard-coded page size (14) duplicates the DSPF SFLPAG value; consolidate
  to a single source.
- The selection-indicator conflict (BR-011) points to a design defect: the
  subfile-changed indicator (02) is also the "re-search" trigger, so typing
  any SEL code reloads the list. A fix would process the SEL codes before the
  02 branch or use separate indicators for search changes and selections.
- If F2/F3 selections are ever meant to filter the list, the returned values
  must be written into WFULID/WFUMCU and NEWOPT triggered; as staged, the
  returned values are discarded.
- Add an E-format or at least a message for empty search results and for
  invalid SEL input.
- Correct the "Satelite" spelling in screen text and comments.
- Provide backward paging (ROLLDOWN) or an explicit "back to top" action;
  currently the list can only be restarted via the F2/F3 cancel branches.
- Consider an authorization check consistent with the other SGM/SFC modules
  (most use SGM580); S682 currently performs none.

---

## 13. Modification History

| Date | Author | Description |
|---|---|---|
| 12/02/2015 | Janice Tay | Created. Source header: Yamaha Req "Licensee/Satelite Course Unit Enquiry" |
| - | - | No modification entries recorded in the staged source (change table is blank). No commented-out code (column 7 = '-') lines exist in any of the three staged members |

The DSPF carry-stamp lines show intermediate saves by TAYLH on 2015/02/12
(09:12:51 and 09:51:29, REL V7R1M0); these are compiler artifacts, not change
entries.

## 9. User Stories

# Licensee/Satellite Course Unit Enquiry

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Course Unit Enquiry module (SFC773CL/SFC773, menu option
S682) from the perspective of the people who use it. Stories are written in
plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete. Behaviour is documented exactly
as the staged source implements it; where the staged source makes a capability
effectively unreachable, that is stated in the acceptance criteria.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Course Unit Enquiry (S682) |
| Primary Program | SFC773 |
| Control Program | SFC773CL |
| Screen | SFC773FM (list screen + detail screen) |
| Document Standard | Business View v2 |
| Related documents | SFC773-Business-Rules-Wiki.md, SFC773-ERD.md, SFC773-Complete-Functional-Specification.md |

---

## Theme 1: Browsing the Assignment List

### US-01 Browse all licensee/satellite course unit assignments

As a Yamaha administrator I want to see the full list of course units
assigned to licensee/satellite schools so that I can check which units a
licensee is set up to run.

Acceptance criteria:

- Entering the module from menu S682 shows the list from the first record,
  sorted by licensee ID and then course unit.
- Each row shows: a selection flag column, the licensee ID, the course unit,
  the course unit description, the course unit name, the course code, the
  course level and the course type.
- The list shows 14 rows per page.
- Pressing the rollup key loads the next 14 rows.
- If the unit description cannot be found in the course unit master, that
  cell is shown blank and the row is still listed.
- If the search matches no records, the list area is empty and no error
  message is shown.
- The screen shows the current date, time and controller identifier in the
  header, and a legend of available commands at the bottom.

### US-02 See course detail inline in the list

As a Yamaha administrator I want the course name, code, level and type to
appear on the same row as the licensee and course unit so that I can assess
the assignment without opening another screen.

Acceptance criteria:

- The row displays the course unit name (12 characters), the course code
  (10 characters), the course level (2 digits) and the course type
  (1 character) taken from the mapping record.
- The course unit description (30 characters) is looked up from the course
  unit master by the course unit code and shown on the same row.

### US-07 Leave the enquiry screen at any time

As a user I want to end the enquiry with one key so that I can get back to my
menu quickly.

Acceptance criteria:

- Pressing F1 (Cmd 01 = End) on the list screen ends the module and returns
  to the caller.
- Pressing F1 on the detail screen (Cmd 01 = Return) returns to the list
  without losing the list contents.

---

## Theme 2: Helper Search Screens

### US-03 Launch the Franchise ID search screen

As a Yamaha administrator I want to open the Franchise ID (licensee/
satellite school) search screen from the list so that I can look up licensee
identifiers.

Acceptance criteria:

- Pressing F2 (Cmd 02 = Franchise ID) opens the Licensee/Satellite School
  Enquiry screen (SFC667) for the user to search licensee/satellite schools.
- When the user returns without a selection (cancel), the Licensee search
  field is reset to zero and the full list is reloaded.
- When the user returns with a selection, the list is re-displayed. Note:
  the staged source does not copy the selected identifier into the search
  field, so the list content is unchanged after a selection (see BR-007).

### US-04 Launch the YMA Course Unit search screen

As a Yamaha administrator I want to open the YMA Course Unit search screen
from the list so that I can look up course unit codes and names.

Acceptance criteria:

- Pressing F3 (Cmd 03 = YMA Course Unit) opens the Course Unit Search screen
  (SGM551) for the user to search course units.
- When the user returns without a selection (cancel), the Course Unit search
  field is reset to blank and the list is reloaded.
- When the user returns with a selection, the list is re-displayed. Note:
  the staged source does not copy the selected unit into the search field,
  so the list content is unchanged after a selection (see BR-008).

---

## Theme 3: Record Detail and Selection

### US-05 View the full detail of a mapping record

As a Yamaha administrator I want to open the detail of a specific
licensee/satellite and course unit assignment so that I can see the
franchise description, the full course details and who created and last
updated the record.

Intended behaviour (as designed in the staged source):

- Typing I in the selection column of a row and pressing Enter opens the
  detail screen (SCRN4, titled SFC773-2).

Acceptance criteria:

- The detail screen shows the licensee ID and the franchise description
  from the licensee/satellite master (blank when the master has no record).
- The detail screen shows the course unit, its description (from the course
  unit master, blank when not found), the course unit name, the course code,
  the course level and the course type.
- The audit block shows: Created By (user ID plus resolved user name) and
  Create Date/Time; Last Updated By (user ID plus resolved user name) and
  Last Update Date/Time. Dates are displayed in DD/MM/YYYY form.
- User names are resolved from the school user master; when no user record
  exists, the name is shown blank.
- F1 (Cmd 01 = Return) returns to the list.

Reachability caveat (static analysis of the staged source): the subfile
"changed" indicator is raised by typing any selection code, and the program
reloads the list (wiping the typed code) before it processes selection
codes. As staged, the detail screen is therefore not reachable by normal
user input; live-system verification is recommended (see BR-011).

### US-06 Select a row and pass it to a calling program (reserved)

As a calling program (for example a screen that needs the user to pick one
licensee/satellite course unit) I want the user to mark a row X and have the
module return that row's licensee ID and course unit so that I can continue
with the user's choice.

Acceptance criteria:

- This capability is only active when the module is started with a licensee
  ID other than 999 (select mode): the legend then shows "X-Select Code".
- With select mode active, typing X in the selection column of a row and
  pressing Enter ends the module and returns the row's licensee ID and
  course unit to the caller.
- Menu S682 always starts the module with 999, so from the menu this
  capability is not available; no staged caller uses a non-999 start value.
- The same reachability caveat as US-05 applies: as staged, a typed X is
  wiped by the list reload before the selection is processed (see BR-011).

---

## Out of Scope (behaviours this module does not have)

- No update or delete of any data (read-only module).
- No authorization check inside the module (no SGM580 / GETUSR call); access
  is controlled by menu availability.
- No message or alert of any kind (no error format on the display file).
- No backward paging and no "back to top" on the list.
- No re-search from the on-screen "Start at Licensee Id/Course Unit" fields
  by pressing Enter (see BR-006).

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial business-view release, reverse-engineered from staged source (SFC773CL.CLP, SFC773.RPG, SFC773FM.DSPF) |

## 9A. Embedded ERD (Business View)

# Licensee/Satellite Course Unit Enquiry

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Course Unit Enquiry (SFC773CL / SFC773)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC773CL_LicenseeSatellite_Course_Unit_Enq)
> **Physical Files:** SFRCSU (list data), SFCMST, SGMCCU (via logical file SGMCCUL1), SCHUSR, MENUCTL (read); SFC773FM is a display file (not an entity)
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

---

## 1. Entity Overview

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Licensee/Satellite Course Unit assignment | SFRCSU | Licensee ID + Course Unit (program key list) | The list data browsed by the module; one row per assignment of a course unit to a licensee/satellite |
| Course Unit master | SGMCCU (via SGMCCUL1) | Unit short name (SGUSNM) | Source of the course unit description shown on list rows and the detail screen |
| Licensee/Satellite master | SFCMST | Licensee ID (chain key) | Source of the franchise description on the detail screen |
| School User master | SCHUSR | User ID (chain key; staged copies show SCHNUM) | Resolves created-by / last-updated-by IDs to user names on the detail screen |
| Menu Control | MENUCTL | Unique key (chain) | Session controller text displayed in the screen header and legend; no field is read by code |

Called programs (not data entities in this diagram): SFC667 (F2 licensee
search), SGM551 (F3 course unit search), DAT507 and DAT508 (shared date
utilities, CTLSRC).

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

```mermaid
erDiagram
    LICENSEE_SATELLITE_MASTER ||--o{ LICENSEE_SATELLITE_COURSE_UNIT : "licensee id"
    COURSE_UNIT_MASTER ||--o{ LICENSEE_SATELLITE_COURSE_UNIT : "course unit"
    SCHOOL_USER_MASTER ||--o{ LICENSEE_SATELLITE_COURSE_UNIT : "created by and last updated by"
    MENU_CONTROL ||..o{ LICENSEE_SATELLITE_COURSE_UNIT : "session controller text, display only"

    LICENSEE_SATELLITE_COURSE_UNIT {
        numeric LICENSEE_ID "licensee/satellite id (SFULID)"
        string COURSE_UNIT "course unit code (SFUMCU)"
        string COURSE_UNIT_NAME "course unit name (SFUSCU)"
        string COURSE_CODE "course code (SFUSCS)"
        numeric COURSE_LEVEL "course level (SFUSLV)"
        string COURSE_TYPE "course type (SFUSTY)"
        date CREATED_DATE "created date, YMD stored (SFUCDT)"
        time CREATED_TIME "created time (SFUCTI)"
        numeric CREATED_BY "created by user id (SFUCID)"
        date UPDATED_DATE "last updated date, YMD stored (SFUUDT)"
        time UPDATED_TIME "last updated time (SFUUTI)"
        numeric UPDATED_BY "last updated by user id (SFUUID)"
    }
    COURSE_UNIT_MASTER {
        string UNIT_SHORT_NAME "unit short name (SGUSNM, key)"
        string UNIT_DESCRIPTION "unit description (SGUDSC)"
    }
    LICENSEE_SATELLITE_MASTER {
        numeric LICENSEE_ID "licensee id (chain key)"
        string FRANCHISE_DESCRIPTION "franchise description (SFFRDS)"
    }
    SCHOOL_USER_MASTER {
        numeric USER_ID "user id (staged key SCHNUM)"
        string USER_NAME "user name (SCHNAM)"
    }
    MENU_CONTROL {
        string CONTROLLER_CODE "controller text shown on screen (CTLCTR/CTLSCR references)"
    }
```

---

## 3. Entity Definitions

### 3.1 LICENSEE_SATELLITE_COURSE_UNIT (SFRCSU)

The assignment table for the module: one record per course unit assigned to a
licensee/satellite school. The program positions the file with a key list of
licensee ID plus course unit (SETLL) and reads forward in key order (the
14-row list pages). The record carries a snapshot of the course attributes
(unit name, code, level, type) in addition to the key pair, plus a full audit
pair (created by/date/time, last updated by/date/time).

Fields referenced by the staged source: SFULID (licensee ID), SFUMCU (course
unit), SFUSCU (course unit name), SFUSCS (course code), SFUSLV (course
level), SFUSTY (course type), SFUCDT/SFUCTI/SFUCID (created date/time/by),
SFUUDT/SFUUTI/SFUUID (updated date/time/by).

No staged DDS exists for SFRCSU; field attributes beyond their usage are
Unable to determine from source code.

### 3.2 COURSE_UNIT_MASTER (SGMCCU via SGMCCUL1)

The course unit master, accessed through the staged logical file SGMCCUL1,
which keys SGMCCU on the unit short name (SGUSNM). The module chains it with
the course unit of each list row (and of the selected row on the detail
screen) to obtain the unit description (SGUDSC). Not-found chains leave the
description blank.

Only SGUSNM and SGUDSC are observable in this module; the full SGMCCU layout
is documented by the Course Unit modules (e.g. SGM551) and is not restated
here.

### 3.3 LICENSEE_SATELLITE_MASTER (SFCMST)

The licensee/satellite master. The detail screen chains it with the selected
row's licensee ID to display the franchise description (SFFRDS); not-found
chains leave the field blank.

No staged DDS exists for SFCMST; the record layout and the exact key field
name are Unable to determine from source code.

### 3.4 SCHOOL_USER_MASTER (SCHUSR)

The user master. The detail screen chains it twice, with the created-by and
last-updated-by user IDs, to resolve the display names (SCHNAM). Staged
copies of SCHUSR (04_School_Fee_Term_Table, 05_Opening_Hours_Administration,
SGM534) key the file on SCHNUM (5 digits) and do not show an SFCUSR field;
the exact production layout used by this chain is Unable to determine from
source code. Not-found chains leave the name blank.

### 3.5 MENU_CONTROL (MENUCTL)

The menu control record for the session. The program opens, chains (unique)
and closes the file at startup; the display file references its controller
fields (CTLCTR on the list header, CTLSCR on the legend) for display. No
MENUCTL field is read or tested by the staged RPG code, so the content
semantics of the record for this module are display-only. The staged
MENUCTL.pf confirms the record exists; field-level detail beyond the two
displayed references is not needed by this module.

### 3.6 SCREEN (SFC773FM)

The display file: control record SCRN1 with subfile SCRN2 (14-row page),
overlay legend SCRN3, and the detail format SCRN4. Not a data entity;
described in the Functional Specification.

---

## 4. Relationship Descriptions

1. LICENSEE_SATELLITE_MASTER 1 --- n LICENSEE_SATELLITE_COURSE_UNIT
   Each licensee/satellite can have many course unit assignments; the
   assignment record's licensee ID references the master. The module verifies
   the reference by CHAIN at detail-display time only (a missing master
   record shows a blank description; the row is still listed).

2. COURSE_UNIT_MASTER 1 --- n LICENSEE_SATELLITE_COURSE_UNIT
   Each course unit can be assigned to many licensees/satellites. The
   reference is checked on every list page load (CHAIN by unit short name);
   a missing unit master record shows a blank description in the row.

3. SCHOOL_USER_MASTER 1 --- n LICENSEE_SATELLITE_COURSE_UNIT
   The audit fields (created by, last updated by) reference user records.
   The reference is verified only at detail-display time; a missing user
   record shows a blank name.

4. MENU_CONTROL (display-only context)
   The controller record is chained at startup and its text is shown on the
   screens; it is not a data relationship to the assignment table and no
   code reads its fields.

Referential integrity note: no relationship above is enforced by the module
or observable as enforced by the staged file definitions; all references are
tolerated (blank on not-found).

---

## 5. Key Design Notes

- SFRCSU denormalizes the course attributes (unit name, code, level, type)
  onto the assignment record; only the unit description is joined from the
  course unit master at display time. The snapshot can therefore diverge
  from the unit master if the master is updated later.
- The audit pair is embedded in the assignment record (created/updated
  by/date/time) rather than in a separate audit table.
- The module is read-only against all entities; the only "update" is the
  on-screen clearing of the subfile selection flag.
- MENUCTL acts as a session context record (controller text), consistent
  with its use across the SGM/SFC module family.

---

## 6. Known Gaps and Migration Notes

- No staged DDS for SFCMST or SFRCSU: full record layouts, field types and
  key field names are Unable to determine from source code.
- Staged SCHUSR copies do not show the production layout used by the audit
  name chains (no SFCUSR field in the staged copies).
- The staged SGMCCUL1 confirms the logical file and key (SGUSNM); the
  physical SGMCCU record fields beyond SGUDSC are documented in the Course
  Unit module set, not here.
- Migration: the assignment table maps cleanly to a normalized design
  (ASSIGNMENT table with FK to LICENSEE and COURSE_UNIT; audit columns
  retained); the denormalized course snapshot should be dropped in favour of
  the join to the unit master.

---

## 7. Diagram File Index

| Figure | Content | File |
|---|---|---|
| Figure 4 | Entity Relationship Diagram (business view) | Inline mermaid erDiagram in section 2 (no rendered image; md-only build) |

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial business-view release, reverse-engineered from staged source |

## 10. Validation Rules

- SEL: 1-character field with CHECK(ER). ER is a numeric check category and
  imposes no practical restriction on a one-character field; any character
  is accepted at display level and validated in code (I or X; anything else
  cleared silently, BR-012).
- WFULID: 3-digit numeric, displayed zero-padded to 4 digits (EDTCDE(4));
  numeric input only, enforced by the display subsystem. Typed values are
  not used for re-search (BR-006).
- WFUMCU: 8 characters, any content; same non-use for re-search.
- No E-format, no CHKDFLT, no message codes anywhere; MSGLOC(24) is
  declared but never used (section 17).
- CHGINPDFT(CS): the Change key clears the input fields.
- Subfile mechanics: SFLSIZ(0015)/SFLPAG(0014) -- a 15-row subfile with a
  14-row page (one-row buffer, standard); ROLLUP(03) is active only while
  indicator 55 (read EOF) is OFF, so the rollup key is disabled on the last
  page; CHANGE(02) sets 02 whenever any subfile field changes since the
  last display (the mechanism behind BR-011 / 23.1).

## 11. Business Objects

| Object | Representation | Notes |
|---|---|---|
| Assignment row | SFRCSU record + joined SGUDSC | one subfile row |
| Search position | WFULID + WFUMCU | SETLL key list KEYS1 |
| Page cursor | RRN, SAVRRN, SFSTRT, SFLLOC | 14-row window over SFRCSU |
| Selection flag | SEL per row | I / X / cleared |
| Detail view | SCRN4 fields from SFCMST + SGMCCUL1 + SFRCSU + SCHUSR | read-only |
| Mode flag | indicator 72 | select mode ON/OFF |
| Header context | SCDATE (DAT508), TIME, CTLCTR/CTLSCR (MENUCTL) | display only |

## 12. Database Analysis

### 12.1 File usage

| File | F-spec | Operations | Key / position | Indicators |
|---|---|---|---|---|
| SFC773FM | CF E WORKSTN, KINFDS INFDS, RRN KSFILE SCRN2 | WRITE, EXFMT, UPDATE, READC (SCRN2), subfile control | subfile record number via SFLRCDNBR(SFSTRT) | 50/51/55 program-set; 02 CHANGE; 03 ROLLUP (N55) |
| MENUCTL | IF E, UC | OPEN, CHAIN, CLOSE at start-up | unique key (no K-section; file primary key) | 99 set by CHAIN, never tested; 1 = file status |
| SFRCSU | IF E K | SETLL (KEYS1), READ | (WFULID, WFUMCU) key list | 55 = read EOF |
| SGMCCUL1 | IF E K | CHAIN per list row and in DSPDTL | unit short name (XFUMCU) | 92 = not found |
| SFCMST | IF E K | CHAIN in DSPDTL only | licensee ID (XFULID) | 91 = not found |
| SCHUSR | IF E K | CHAIN twice in DSPDTL | audit user ID (XFUCID, XFUUID) | 96 = not found |

### 12.2 Entity model

See section 9A (Embedded ERD). SFRCSU is the list data; SGMCCU (via
SGMCCUL1), SFCMST and SCHUSR are lookups joined at display time; MENUCTL is
session context. All references are tolerated -- not-found lookups blank the
display field (BR-014).

### 12.3 Positioning notes

- SETLL (not SETGT): an exact (licensee ID, course unit) match starts the
  list at that record; a non-matching position starts at the next-higher
  record (BR-005).
- Forward READ only; the read position is preserved across pages via
  RRN/SAVRRN and the subfile anchor SFSTRT = SFLLOC (BR-009).
- No file is opened for output, updated, or deleted.

## 13. Data Flow

| # | From | To | Data | When |
|---|---|---|---|---|
| 1 | Menu S682 | SFC773CL | &FID = 999, &CRSE = blank | entry |
| 2 | SFC773CL | SFC773 | YFULID, YFUMCU | always |
| 3 | DAT508 | SFC773 | SCDATE (system date with century) | start-up |
| 4 | MENUCTL | SFC773FM | CTLCTR / CTLSCR controller text | start-up chain, shown on screens |
| 5 | SFRCSU | SCRN2 rows | SFULID/SFUMCU/SFUSCU/SFUSCS/SFUSLV/SFUSLV/SFUSTY per row | NEWOPT + each page |
| 6 | SGMCCUL1 | SCRN2 XGUDSC / SCRN4 YGUDSC | SGUDSC unit description | per row / detail |
| 7 | SFC773 | SFC667 | 100 (constant), QFULID (pass by reference) | F2 |
| 8 | SFC667 | SFC773 | QFULID written back (selected Id or all zeros) | F2 return |
| 9 | SFC773 | SGM551 | 0 (constant), XGUNUM (pass by reference), extra operands 60/WFUMCU/XGUSNM/8 | F3 |
| 10 | SGM551 | SFC773 | selection return path -- see BR-008 (XGUSNM test) | F3 return |
| 11 | SFCMST | SCRN4 YFFRDS | SFFRDS franchise description | detail |
| 12 | DAT507 | SCRN4 VFUCDT/VFUUDT | SFUCDT, SFUUDT converted YMD to DMY | detail |
| 13 | SCHUSR | SCRN4 XFUCIT/XFUUIT | SCHNAM user names for XFUCID and XFUUID | detail |
| 14 | SCRN2 row | SFC773 parameters | XFULID/XFUMCU -> YFULID/YFUMCU (select mode only) | SEL = X, 72 on |

## 14. User Interface Analysis

### 14.1 Screen layout (24 x 80)

- Row 1: 'SFC773-1' (white, 1,3); controller text from MENUCTL (reverse
  image, 1,18); "Date:" and SCDATE in DD/MM/YYYY form (yellow highlighted,
  1,65-80).
- Row 2: title "Search Licensee/Satelite Course - Unit  " (reverse image,
  2,18); "Time:" and the current time (yellow, 2,65-80).
- Row 4: "Start at Licensee Id/Course Unit:" (4,3); WFULID (zero-padded 4
  digits, underlined, 4,37) + "/" (blue) + WFUMCU (underlined, 4,43).
- Rows 6-7: column legend (underlined) mapping the subfile columns: Sel #,
  YMA Course Unit, Course Unit, Course Cde, Lvl, Type.
- Rows 8-21: subfile page (14 rows): SEL (input, underlined), XFULID (3
  digits, yellow), XFUMCU, XGUDSC (blue), XFUSCU, XFUSCS (yellow), XFUSLV
  (pink, zero-padded 2 digits), XFUSTY (green).
- Row 22: controller text from MENUCTL.
- Rows 23-24 (legend, SCRN3 overlay): "Cmd 01 = End", "Cmd 03 = YMA Course
  Unit", "Roll Keys to Page", "Cmd 02 = Franchise ID", "Sel: I-View Details"
  (blue); "X-Select Code" (blue, 24,46) appears only in select mode (72 on).
- Detail screen SCRN4 ('SFC773-2'): same header pattern; Licensee Id +
  franchise description (row 4); YMA Course Unit + description in pink (row
  6); red underlined "Licensee/Satelite Details:" (row 8); Course Unit,
  Course Code, Course Level, Course Type (rows 9-12); Created By + name
  (blue) and Create Date/Time (rows 15-16); Last Updated By + name (blue)
  and Last Update Date/Time (rows 18-19); "Cmd 01= Return" (row 23).

### 14.2 Function keys and indicators

| Key / indicator | Meaning | Behaviour |
|---|---|---|
| F1 (*INKA) | Cmd 01 = End / Return | ends the program on the list; returns to the list from the detail |
| F2 (*INKB) | Cmd 02 = Franchise ID | opens SFC667 (BR-007) |
| F3 (*INKC) | Cmd 03 = YMA Course Unit | opens SGM551 (BR-008) |
| Rollup (F16) | next page | loads the next 14 rows (03); disabled after the last page (55 on) |
| Enter | re-display | with unchanged subfile: no-op re-display; with changed subfile: full re-search (23.1) |
| 72 | select mode | gates the X-Select legend and the X-select return |
| 02 / 03 / 50 / 51 / 55 / 91 / 92 / 96 / 99 | see section 6 | per the indicator map |

### 14.3 Message behaviour

None. No E-format, no message codes, no MONMSG; every failure mode degrades
silently (blank fields, empty list, cleared SEL) -- sections 10 and 17.

## 15. Reports

None. The module produces no spooled output: no print file, no OVRPRTF, no
SBMJOB. The PRINT attribute on the DSPF enables the 5250 screen-print key
(user-initiated screen capture only); nothing in the module programs
printing.

## 16. External Interfaces

| Interface | Direction | Contract (staged) | Notes |
|---|---|---|---|
| Menu S682 | In | calls SFC773CL | entry |
| SFC667 (Licensee/Satellite School Enquiry) | Out, F2 | CALL with operand values 100, QFULID, then STR#, 30; staged SFC667 *ENTRY declares two parameters (30-char slots); QFULID is the pass-by-reference return channel | staged (01_SOURCE_FILE/SFC667CL_LicensesSatellite_School_Enquiry). Extra operands not consumed by the staged entry list: Unable to determine from source code |
| SGM551 (Course Unit Search) | Out, F3 | CALL with operand values 0, XGUNUM, 60, then WFUMCU, XGUSNM, 8; staged SGM551 *ENTRY declares two parameters (XGUNUM 60A, XGUSNM 8A) | staged (01_SOURCE_FILE/SGM551_Course_Unit_Search). See BR-008 for the return-path caveat |
| DAT508 | Out, start-up | CALL PARM SCDATE -- returns the system date with century | shared utility, CTLSRC |
| DAT507 | Out, detail x2 | CALL PARM SFUCDT INDATE 8 0, 'YMD' INFORM 3, 'DMY' OTFORM 3, VFUCDT PARM OTDATE 8 0 (same for SFUUDT/VFUUDT) | shared utility, CTLSRC |

## 17. Error Handling

- No message facility: the display file has no E-format and the program
  issues no message codes (no CHGVAR *MSG, no MONMSG in the CLP). MSGLOC(24)
  is declared but unused.
- Not-found chains degrade to blank display fields: 91 (SFCMST) -> YFFRDS
  stays blank; 92 (SGMCCUL1) -> XGUDSC/YGUDSC stay blank; 96 (SCHUSR) ->
  XFUCIT/XFUUIT stay blank (BR-014).
- 99 at start-up: the MENUCTL CHAIN sets 99 on failure but it is never
  tested; OPEN/CHAIN/CLOSE proceeds regardless (23.11).
- 99 on READC SCRN2: terminates the selection scan (end of subfile).
- Sentinel checks after helper calls: QFULID = *ZEROS (cancel) and XGUSNM =
  *BLANK (cancel) select the re-search branches (BR-007/BR-008).
- Invalid SEL codes: silently cleared and the row updated (BR-012).
- Empty search result: empty list, no message (BR-013).

## 18. Security

- No authorization check anywhere: the CLP calls neither SGM580 nor GETUSR,
  and the RPG performs no user test (contrast the SGM580-gated S678 and the
  GETUSR-based SGM672/IU family).
- Read-only data access; the module cannot modify any master or mapping
  record.
- Access is controlled solely by the visibility of menu option S682.
- MENUCTL is chained at start-up as session context (controller display
  text); no authority decision based on it is observable in the staged
  source (23.11).

## 19. Program Call Hierarchy

```mermaid
flowchart TD
    M[Menu S682] --> C[SFC773CL]
    C --> P[SFC773]
    P --> D8[DAT508 start-up]
    P --> F2[SFC667 on F2]
    P --> F3[SGM551 on F3]
    P --> D7[DAT507 detail x2]
    P --> FS[files: MENUCTL, SFRCSU, SGMCCUL1, SFCMST, SCHUSR]
```

Figure 3 -- call hierarchy (render separately).

## 20. Component Dependency Diagram

```mermaid
flowchart LR
    MENU[Menu S682] --> CLP[SFC773CL]
    CLP --> RPG[SFC773]
    RPG --> DSP[SFC773FM screens]
    RPG --> SU[SFRCSU list data]
    RPG --> CC[SGMCCUL1 unit description]
    RPG --> LM[SFCMST franchise description]
    RPG --> UM[SCHUSR user names]
    RPG --> MC[MENUCTL controller text]
    RPG --> P667[SFC667 helper]
    RPG --> P551[SGM551 helper]
    RPG --> U7[DAT507]
    RPG --> U8[DAT508]
```

Figure 2 -- component dependency (render separately).

## 21. Logical Architecture

- Presentation: one 5250 display file, four record formats (subfile list,
  overlay legend, detail); all state shown on screen.
- Application: a single list engine (search + 14-row window + selection
  pass) plus a detail builder; helper screens are dispatched as separate
  programs (F2/F3) rather than in-screen subpanels.
- Data: five files, all read-only; no staging, no work files, no journaling
  involvement.
- Services: two family date utilities (DAT507/DAT508) and two shared search
  programs (SFC667/SGM551) reused across the SGM/SFC module family.
- No batch tier and no report tier: the module is a pure interactive
  enquiry that runs entirely in the user's job.

## 22. Diagram Index

| Figure | Where | Content |
|---|---|---|
| Figure 1 | section 5 | process flow (mermaid flowchart TD, inline) |
| Figure 2 | section 20 | component dependency (mermaid, inline) |
| Figure 3 | section 19 | call hierarchy (mermaid, inline) |
| Figure 4 | section 9A | ERD (mermaid erDiagram, embedded from SFC773-ERD.md) |
| (reference) | section 5 of SFC773-Business-Rules-Wiki.md | identical process flow in the business view |

No rendered images are produced in this build (md-only deliverables); the
diagram files named in the Diagram Files table are to be rendered
separately.

## 23. Technical Observations

### 23.1 Selection pass is bypassed by the subfile-changed indicator
The display file sets indicator 02 (CHANGE(02)) whenever any subfile field,
including SEL, has been changed since the last display. The panel loop tests
02 (EXSR NEWOPT + GOTO START) before it ever reaches the READC/SEL
processing. NEWOPT reloads the subfile from the search position, wiping the
typed SEL. Net effect as staged: typing I or X and pressing Enter reloads
the (unchanged) list, and the detail screen SCRN4 and the X-select exit are
not reachable by normal user input. The SEL-processing block (RPG 110-136)
executes only when the subfile is unchanged, i.e. every SEL is blank, so it
is a no-op in that case. Live-system verification is recommended before
treating SCRN4 as dead code; the fix would be to process the SEL codes
before the 02 branch or to use separate indicators for search changes and
selections.

### 23.2 F2/F3 return values are discarded
Both helper branches GOTO START immediately when a value is returned
(QFULID non-zero, XGUSNM non-blank) without copying it into WFULID/WFUMCU or
triggering a re-search; only the cancel branches zero/blank the field and
reload. In menu mode the fields are already 0/blank at start, so even the
cancel branch is a visual no-op. As staged, F2/F3 behave as "open the helper
screen and come back to the same list".

### 23.3 Extra PARM operands and uninitialized XGUNUM
The staged calls carry operand values beyond the called programs' two
parameters: SFC667 receives operand values 100, QFULID, STR#, 30; SGM551
receives 0, XGUNUM, 60, WFUMCU, XGUSNM, 8. OPM program calls pass parameters
by reference and match operands to the called *ENTRY PLIST by position, so
the extra operand values are not consumed by the staged two-parameter entry
lists; their runtime role is Unable to determine from source code. XGUNUM
(60) is inline-defined on the PARM line and never initialized anywhere in
the staged source; its content at call time is therefore whatever the
program start-up defaults provide. For F3, the field bound positionally to
SGM551's second declared parameter is XGUNUM (the caller's 60-char field),
while the code tests its own XGUSNM field after the call; whether a
selected unit short name actually reaches XGUSNM is Unable to determine from
source code.

### 23.4 X-select return is doubly unreachable from the menu
The X-select exit requires indicator 72 ON, which requires the CLP to pass a
non-999 licensee ID; SFC773CL always passes 999. Independently, 23.1 wipes
the typed X before the X branch can run. The select-mode design (BR-002,
BR-010) is therefore dormant from every staged entry point.

### 23.5 No staged D-spec; fields come from the DSPF and inline definitions
SFC773.RPG has no D-spec section. The display-file fields (WFULID, WFUMCU,
XFULID, XFUMCU, XGUDSC, XFUSCU, XFUSCS, XFUSLV, XFUSTY, SEL, SCDATE,
SFSTRT, YFFRDS, YGUDSC, VFUCDT, XFUCTI, XFUCID, XFUCIT, VFUUDT, XFUUTI,
XFUUID, XFUUIT) are supplied by SFC773FM. The helper fields QFULID, STR#,
XGUNUM, XGUSNM, SCRNSZ, SAVRRN, RRN exist only via inline definitions on
C-spec lines (e.g. "Z-ADD 0 QFULID 30", "PARM 0 XGUNUM 60", "Z-ADD 14
SCRNSZ 30"); their full D attributes are Unable to determine from source
code. The *ENTRY parameters YFULID (30) and YFUMCU (8) are inline-defined on
the PLIST.

### 23.6 Column-7 and byte-mark audit
SFC773.RPG: 234 lines; column-7 '*' = 70 comment lines; column-7 '-' = 0
(no commented-out code). 20 non-ASCII bytes in column 5 (sequence-number
area): 17 x 0x9A on lines 1-8, 49, 58-59, 61-62, 72-73, 113, 129 (all
column-7 comment lines) and 3 x 0x98 on lines 55, 142, 168 (the START, END
and READER TAG lines). Appendix B normalizes those bytes to '?'.
SFC773CL.CLP: 14 lines, 0 non-ASCII bytes. SFC773FM.DSPF: 163 lines, 16
column-7 '*' compiler carry-stamp lines, 0 non-ASCII bytes.

### 23.7 "Satelite" spelling
The source comments (RPG lines 4, 62) and the screen text (DSPF lines 50,
72, 113, 147) spell "Satellite" as "Satelite". Cosmetic, but it propagates
to the user-facing title and legend; quoted in this document exactly as in
source.

### 23.8 Hard-coded page size duplicates the DSPF
SCRNSZ is hard-coded to 14 (RPG 43) while the DSPF declares SFLPAG(0014);
the two must be kept in sync by hand.

### 23.9 Forward paging only; no ROLLDOWN
The DSPF defines only ROLLUP(03) (gated by N55); there is no ROLLDOWN and no
"back to top" action. The "Roll Keys to Page" legend (23,63) refers to the
rollup key only.

### 23.10 Attribute mismatches between SCRN2 and SCRN4
XFULID is EDTCDE(3) on SCRN2 (3,4) but EDTCDE(4) on SCRN4 (4,30); XFUSLV is
2Y 0 (unsigned) on SCRN2 but 2S 0 (signed) on SCRN4. Display-only effects
(leading-zero width / sign), but they confirm the two formats were not
maintained together.

### 23.11 MENUCTL chain is fire-and-forget
OPEN/CHAIN(99)/CLOSE MENUCTL runs at start-up with the 99 result never
tested; no MENUCTL field is read by code. The record is used only by the
DSPF REFFLD display references (CTLCTR/CTLSCR). Its role is session context
display text; whether the chain is load-bearing (e.g. to establish file
context) is Unable to determine from source code.

### 23.12 CHECK(ER) on a character field is a no-op
SEL is 1A with CHECK(ER); ER belongs to the numeric check family and does
not restrict a one-character field, so SEL validation is entirely in code
(BR-012).

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SFC773CL | CLP | Available (staged folder) | controller |
| SFC773 | RPG | Available (staged folder) | list panel |
| SFC773FM | DSPF | Available (staged folder) | screens |
| SFC667 | RPG | Available (staged: 01_SOURCE_FILE/SFC667CL_LicensesSatellite_School_Enquiry) | F2 helper search |
| SGM551 | RPG | Available (staged: 01_SOURCE_FILE/SGM551_Course_Unit_Search) | F3 helper search |
| DAT507 | RPG | Available (_SUBPROGRAMS; CTLSRC per project rule) | date conversion YMD to DMY |
| DAT508 | RPG | Available (_SUBPROGRAMS; CTLSRC per project rule) | system date with century |
| MENUCTL | PF | Available (staged copies; CTLSRC per project rule) | controller display text |
| SGMCCUL1 | LF | Available (staged: _SUBPROGRAMS) | unit description join |
| SGMCCU | PF | Available (staged: _SUBPROGRAMS) | physical file of SGMCCUL1 |
| SCHUSR | PF | Available (staged copies: 04_School_Fee_Term_Table, 05_Opening_Hours_Administration, SGM534) | audit user name resolution |
| SFCMST | PF | **Not found** (no staged DDS; used across the SFC family) | franchise description on detail |
| SFRCSU | PF | **Not found** (no staged DDS) | list data |

No live IBM i search was performed in this offline pass; availability
reflects the staged folders 01_SOURCE_FILE and 01_SOURCE_FILE\_SUBPROGRAMS.
Shared utilities in BIBASSRC/CTLSRC or BIBASSRC/MMSRC are marked Available
per the project classification rule.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed verbatim below (non-
printable EBCDIC-derived bytes normalized to '?'; trailing blanks trimmed).

### B.1 SFC773CL.CLP (controller, 14 lines)

```
/*  Program     : SFC773CL                                          */
/*  Created By  : Janice Tay                                         */
/*  Created Date: 12/02/15                                           */
/*  Modified   :                                                     */
/*  Date    By    Description                                        */
/*===================================================================*/
             PGM
             DCL        VAR(&FID)  TYPE(*DEC)  LEN(3) VALUE(999)
             DCL        VAR(&CRSE) TYPE(*CHAR) LEN(8) VALUE(' ')
/*
===================================================================*/

             CALL       PGM(SFC773) PARM(&FID &CRSE)

END:        ENDPGM
```

### B.2 SFC773.RPG (list panel, 234 lines)

```
     ?F*  Created By   : Tay Lai Hoon Janice                          **
     ?F*  Created On   : 12/02/2015                                   **
     ?F*  Created By   : Janice Tay                                   **
     ?F*  Yamaha Req   : Licensee/Satelite Course Unit Enquiry        **
     ?F*                                                              **
     ?F**++++++++++++++++++++++++++++++++++++++++++**++++++++++++++****
     ?F*  Date     Name      Description                              **
     ?F**++++++++++++++++++++++++++++++++++++++++++**++++++++++++++****
     FSFC773FMCF  E                    WORKSTN      KINFDS INFDS
     F                                        RRN   KSFILE SCRN2
     FMENUCTL IF  E                    DISK                           UC
     FSFCMST  IF  E           K        DISK
     FSFRCSU  IF  E           K        DISK
     FSGMCCUL1IF  E           K        DISK
     FSCHUSR  IF  E           K        DISK
     C*****************************************************************
     IINFDS       DS
     I                                    B 378 3790SFLLOC
     C*****************************************************************
     C           *ENTRY    PLIST
     C                     PARM           YFULID  30
     C                     PARM           YFUMCU  8
     C*
     C           KEYS1     KLIST
     C                     KFLD           WFULID
     C                     KFLD           WFUMCU
     C*
     C           YFULID    IFEQ 999
     C                     SETOF                     72
     C                     Z-ADD0         WFULID
     C                     MOVEL*BLANK    WFUMCU
     C                     Z-ADD0         YFULID
     C                     MOVEL*BLANK    YFUMCU
     C                     ELSE
     C                     SETON                     72
     C                     ENDIF
     C*
     C           YFULID    IFNE 0
     C                     Z-ADDYFULID    WFULID
     C                     MOVELYFUMCU    WFUMCU
     C                     ENDIF
     C*
     C                     Z-ADD14        SCRNSZ  30
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C***
    ?C* Get the screen system date with the century inclusive
     C                     CALL 'DAT508'
     C                     PARM           SCDATE           With Century
     C*
     C                     EXSR NEWOPT
     C*
    ?C           START     TAG
     C                     WRITESCRN3
     C                     EXFMTSCRN1                      SCRN1
    ?C*
    ?C*  Cmd 01 = Return
     C   KA                GOTO END
    ?C*
    ?C* Cmd 02 = Search Licensee/Satelite School
     C   KB                DO
     C                     Z-ADD0         QFULID  30
     C                     CALL 'SFC667'
     C                     PARM 100       QFULID
     C                     PARM           STR#    30
     C           QFULID    CABEQ*ZEROS    START
     C                     Z-ADDQFULID    WFULID
     C                     SETON                     02
     C                     ENDDO
    ?C*
    ?C*  Cmd 03 = Search YMA Course Unit
     C   KC                DO                              CMD 03
     C                     MOVEL*BLANK    XGUSNM
     C                     CALL 'SGM551'
     C                     PARM 0         XGUNUM  60
     C                     PARM WFUMCU    XGUSNM  8
     C           XGUSNM    CABEQ*BLANK    START
     C                     MOVELXGUSNM    WFUMCU
     C                     SETON                     02
     C                     ENDDO
     C*
     C                     Z-ADDSFLLOC    SFSTRT
     C*
     C*-------------------------------------------------------
     C* NEW SEARCH FIELD ENTERED?
     C*
     C   02                DO                              02 = CHG ON SCR
     C                     EXSR NEWOPT
     C                     GOTO START
     C                     END
     C*
     C*-------------------------------------------------------
     C* ROLLUP KEY ACTIVATED, LOAD NEXT PAGE
     C*
     C   03                DO
     C                     EXSR LDSFLE
     C                     GOTO START
     C                     END
     C*
     C*-------------------------------------------------------
     C* SEE IF THERE WAS A SELECTION (IF SUBFILE NOT EMPTY)
     C*
     C  N51                GOTO START                       NO DETAIL
     C*                                                     RECORDS
     C*----------------------------------------------------------------
     C* PROCESS DETAIL RECORDS - FIND OUT IF ANY WERE SELECTED
     C*
     C                     SETOF                     99
     C                     READCSCRN2                    99
     C           *IN,99    DOWEQ'0'
    ?C*
     C           SEL       IFEQ 'X'
     C                     MOVE *BLANK    SEL
     C                     UPDATSCRN2
     C           *IN72     IFEQ '1'
     C                     Z-ADDXFULID    YFULID
     C                     MOVELXFUMCU    YFUMCU
     C                     GOTO END
     C                     ENDIF
     C                     ENDIF
     C           SEL       IFEQ 'I'
     C                     MOVE *BLANK    SEL
     C                     UPDATSCRN2
     C                     EXSR DSPDTL
     C                     GOTO START
     C                     END
    ?C*
     C           SEL       IFNE *BLANK
     C                     MOVE *BLANK    SEL
     C                     UPDATSCRN2
     C                     ENDIF
     C*
     C                     READCSCRN2                    99
     C                     END                             END DO 99
     C*
     C*-------------------------------------------------------
     C*
     C                     GOTO START
     C*
    ?C           END       TAG
     C                     SETON                     LR
     C                     RETRN
     C*****************************************************************
     C* A NEW SELECTION OPTION WAS SPECIFIED SO GO AND REDISPLAY THE
     C* SUBFILE
     C*
     C           NEWOPT    BEGSR
     C*
     C           KEYS1     SETLLSFRCSU
     C                     Z-ADD0         RRN     50
     C                     Z-ADD0         SAVRRN  50
     C                     SETON                     50
     C                     WRITESCRN1
     C                     SETOF                     505155
     C                     EXSR LDSFLE
     C*
     C                     ENDSR
     C********************************************************************
     C* LDSFLE - LOAD ONE PAGE OF SUBFILE.                               *
     C********************************************************************
     C           LDSFLE    BEGSR
     C*
     C                     Z-ADDSAVRRN    RRN
     C           1         DO   SCRNSZ
     C*
    ?C           READER    TAG
     C                     SETOF                     55
     C                     READ SFRCSU                   55
     C  N55                DO
     C*
     C  N51                SETON                     51
     C                     ADD  1         RRN
     C*
     C                     MOVE *BLANK    SEL
     C                     Z-ADDSFULID    XFULID
     C                     MOVELSFUMCU    XFUMCU
     C                     MOVEL*BLANK    XGUDSC
     C           XFUMCU    CHAINSGMCCUL1             92
     C  N92                MOVELSGUDSC    XGUDSC
     C                     MOVELSFUSCU    XFUSCU
     C                     MOVELSFUSCS    XFUSCS
     C                     Z-ADDSFUSLV    XFUSLV
     C                     MOVELSFUSTY    XFUSTY
     C                     WRITESCRN2
     C                     END
     C  N55                END
     C*
     C                     Z-ADDRRN       SFSTRT
     C                     Z-ADDRRN       SAVRRN
     C                     ENDSR
     C********************************************************************
     C* DSPDTL - Display Details                                         *
     C********************************************************************
     C           DSPDTL    BEGSR
     C                     MOVEL*BLANK    YFFRDS
     C                     MOVEL*BLANK    YGUDSC
     C                     Z-ADD*ZEROS    VFUCDT
     C                     Z-ADD0         XFUCTI
     C                     Z-ADD0         XFUCID
     C                     MOVEL*BLANK    XFUCIT
     C                     Z-ADD*ZEROS    VFUUDT
     C                     Z-ADD0         XFUUTI
     C                     Z-ADD0         XFUUID
     C                     MOVEL*BLANK    XFUUIT
     C           XFULID    CHAINSFCMST               91
     C  N91                MOVELSFFRDS    YFFRDS
     C           XFUMCU    CHAINSGMCCUL1             92
     C  N92                MOVELSGUDSC    YGUDSC
     C**
     C                     CALL 'DAT507'
     C                     PARM SFUCDT    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           VFUCDT    PARM           OTDATE  80
     C                     Z-ADDSFUCTI    XFUCTI
     C                     Z-ADDSFUCID    XFUCID
     C           XFUCID    CHAINSCHUSR               96
     C  N96                MOVELSCHNAM    XFUCIT
     C*
     C                     CALL 'DAT507'
     C                     PARM SFUUDT    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           VFUUDT    PARM           OTDATE  80
     C                     Z-ADDSFUUTI    XFUUTI
     C                     Z-ADDSFUUID    XFUUID
     C           XFUUID    CHAINSCHUSR               96
     C  N96                MOVELSCHNAM    XFUUIT
     C*
     C                     EXFMTSCRN4
     C                     ENDSR
     C*****************************************************************
```

### B.3 SFC773FM.DSPF (screen, 163 lines)

```
     A*%%TS  SD  20150212  095129  TAYLH       REL-V7R1M0  5770-WDS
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
     A*%%TS  SD  20150212  095129  TAYLH       REL-V7R1M0  5770-WDS
     A                                      KEEP
     A            SEL            1A  B  8  2CHECK(ER)
     A                                      DSPATR(UL)
     A            XFULID         3Y 0O  8  4EDTCDE(3)
     A                                      COLOR(YLW)
     A            XGUDSC        30A  O  8 17COLOR(BLU)
     A            XFUSLV         2Y 0O  8 73COLOR(PNK)
     A                                      EDTCDE(4)
     A            XFUSTY         1A  O  8 77COLOR(GRN)
     A            XFUMCU         8A  O  8  8
     A            XFUSCU        12A  O  8 48
     A            XFUSCS        10A  O  8 61COLOR(YLW)
     A*  91/05/17  12:51:06    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1                     SFLCTL(SCRN2)
     A*%%TS  SD  20150212  091251  TAYLH       REL-V7R1M0  5770-WDS
     A                                      SFLSIZ(0015)
     A                                      SFLPAG(0014)
     A                                      CF01
     A N55                                  ROLLUP(03)
     A                                      CHANGE(02)
     A                                      CF02
     A                                      CF03
     A                                      KEEP
     A                                      BLINK
     A                                      OVERLAY
     A N50 51                               SFLDSP
     A N50                                  SFLDSPCTL
     A  50                                  SFLCLR
     A            SFSTRT         4S 0H      SFLRCDNBR
     A                                  1  3'SFC773-1'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 18'  Search Licensee/Satelite Course -
     A                                      Unit  '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A                                      DSPATR(HI)
     A                                  4  3'Start at Licensee Id/Course Unit:'
     A                                      COLOR(WHT)
     A                                  7  2'Sel # <--- YMA Course Unit --------
     A                                      ----------> Course Unit  Course Cde-
     A                                       Lvl Type'
     A                                      DSPATR(UL)
     A                                      COLOR(WHT)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A            WFULID         3Y 0B  4 37EDTCDE(4)
     A                                      DSPATR(UL)
     A                                  6  2'  Licensee                        -
     A                                                  <----Licensee/Satelite -
     A                                      -------->'
     A                                      COLOR(WHT)
     A            WFUMCU         8A  B  4 43DSPATR(UL)
     A                                  4 41'/'
     A                                      COLOR(BLU)
     A*  91/05/17  12:36:34    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN3
     A*%%TS  SD  20031104  144749  TAYLH       REL-V5R2M0  5722-WDS
     A                                      KEEP
     A            CTLSCR    R        O 22  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                 23  2'Cmd 01 = End'
     A                                      COLOR(WHT)
     A                                 23 63'Roll Keys to Page'
     A                                      COLOR(WHT)
     A  72                             24 46'     X-Select Code'
     A                                      COLOR(BLU)
     A                                 24 26'Sel: I-View Details'
     A                                      COLOR(BLU)
     A                                 24  2'Cmd 02 = Franchise ID'
     A                                      COLOR(WHT)
     A                                 23 26'Cmd 03 = YMA Course Unit'
     A                                      COLOR(WHT)
     A*  91/05/17  13:19:55    VINCENT     REL-R03M00  5728-PW1
     A*            13:24:04    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN4
     A*%%TS  SD  20150212  091251  TAYLH       REL-V7R1M0  5770-WDS
     A                                      CF01
     A                                      KEEP
     A                                      BLINK
     A                                  1  3'SFC773-2'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 18DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  2 18' Licensee/Satelite Course Unit Det-
     A                                      ails  '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A                                  4 11'Licensee Id......:'
     A                                      COLOR(WHT)
     A            XFULID         3Y 0O  4 30COLOR(YLW)
     A                                      EDTCDE(4)
     A            YFFRDS        40A  O  4 39
     A                                 18 11'Last Updated By..:'
     A                                      COLOR(WHT)
     A            XFUUID         5Y 0O 18 30EDTCDE(Z)
     A            XFUUIT        30A  O 18 41COLOR(BLU)
     A                                 19 11'Last Update Date.:'
     A                                      COLOR(WHT)
     A            VFUUDT         8Y 0O 19 30EDTWRD('  /  /    ')
     A            XFUUTI         6Y 0O 19 41EDTWRD('  :  :  ')
     A            CTLSCR        78A  O 22  2COLOR(WHT)
     A                                 23  2'Cmd 01= Return'
     A                                      COLOR(WHT)
     A                                  6 11'YMA Course Unit..:'
     A                                      COLOR(WHT)
     A                                 15 11'Created By.......:'
     A                                      COLOR(WHT)
     A            XFUCID         5Y 0O 15 30EDTCDE(Z)
     A            XFUCIT        30A  O 15 41COLOR(BLU)
     A                                 16 11'Create Date/Time.:'
     A                                      COLOR(WHT)
     A            VFUCDT         8Y 0O 16 30EDTWRD('  /  /    ')
     A            XFUCTI         6Y 0O 16 41EDTWRD('  :  :  ')
     A                                  8 11'Licensee/Satelite Details:'
     A                                      DSPATR(UL)
     A                                      COLOR(RED)
     A                                 10 16'Course Code.:'
     A                                      COLOR(WHT)
     A                                 11 16'Course Level:'
     A                                      COLOR(WHT)
     A            XFUMCU         8A  O  6 30
     A            YGUDSC        40A  O  6 39COLOR(PNK)
     A            XFUSCS        10A  O 10 30
     A            XFUSLV         2S 0O 11 30
     A                                 12 16'Course Type.:'
     A                                      COLOR(WHT)
     A            XFUSTY         1A  O 12 30
     A                                  9 16'Course Unit.:'
     A                                      COLOR(WHT)
     A            XFUSCU        12A  O  9 30
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch-9 prompt (col-7 comment rule included) | 2026-12-21 | Generated for S682 from staged sources; ASCII only, no rendered images; mermaid fenced blocks for all figures; markdown-only deliverables. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S682 | SFC773CL | CALL | entry |
| SFC773CL | SFC773 | CALL PGM PARM(&FID &CRSE) | always, values 999 / blank |
| SFC773 | MENUCTL | OPEN / CHAIN / CLOSE | start-up (99 set, never tested) |
| SFC773 | DAT508 | CALL PARM SCDATE | start-up |
| SFC773 | SFRCSU | SETLL then READ | NEWOPT and each paged LDSFLE |
| SFC773 | SGMCCUL1 | CHAIN by XFUMCU | per list row (92) and in DSPDTL (92) |
| SFC773 | SFC667 | CALL PARM 100 QFULID / PARM STR# 30 | F2 (Cmd 02) |
| SFC773 | SGM551 | CALL PARM 0 XGUNUM 60 / PARM WFUMCU XGUSNM 8 | F3 (Cmd 03) |
| SFC773 | SFCMST | CHAIN by XFULID | detail only (91) |
| SFC773 | DAT507 | CALL PARM SFUCDT / 'YMD' / 'DMY' / VFUCDT; PARM SFUUDT / 'YMD' / 'DMY' / VFUUDT | detail, twice |
| SFC773 | SCHUSR | CHAIN by XFUCID, then by XFUUID | detail, twice (96) |
| SFC773 | SFC773FM SCRN3/SCRN1 | WRITE / EXFMT | every loop pass |
| SFC773 | SFC773FM SCRN2 | WRITE / UPDATE / READC | per loaded row / per SEL clear / selection scan |
| SFC773 | SFC773FM SCRN4 | EXFMT | detail (SEL = I, as staged unreachable per 23.1) |
