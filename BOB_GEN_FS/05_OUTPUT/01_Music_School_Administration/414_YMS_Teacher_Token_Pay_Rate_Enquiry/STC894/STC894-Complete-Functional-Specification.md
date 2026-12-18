# STC894 -- YMS Teacher Token Pay Rate Enq
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location |
|---|---|---|---|
| Fig 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Fig 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Fig 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Fig 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Sections 9A and 12.1 |

---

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

---

## 1. Executive Summary

The YMS Teacher Token Pay Rate Enquiry module (STC894, controller STC894CL) is a
read-only subfile enquiry over the Teacher Token Pay Rate table (STCTPX), serving two
purposes: (1) a standalone enquiry from the menu in mode 'I', and (2) a picker for the
STC904 maintenance module (S411) in mode 'M', where an 'X' mark returns the picked
band's effective date and working hours from to the caller.

On open with no start date passed, the program scans the rate table for the first open
(zero end date) or not-yet-ended band and defaults the "Start at Effective Date" to
that band's start date (fallback: the last record). The subfile lists up to 15 rows
forward from the start date with a Sel checkbox column. Sel 'I' opens the display-only
detail screen (SCRN4) with full band data and the last-updated audit block (updater
name resolved from SCHUSR); Sel 'X' (mode 'M' only) returns the pick and ends the
program. Exactly one error message exists ("Invalid date entered.").

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC894.RPG | RPG OPM | 283 | 01_SOURCE_FILE\STC894_YMS_Teacher_Token_Pay_Rate_Enq\STC894.RPG |
| STC894CL.CLP | CL controller | 12 | 01_SOURCE_FILE\STC894_YMS_Teacher_Token_Pay_Rate_Enq\STC894CL.CLP |
| STC894FM.DSPF | DDS display file | 156 | 01_SOURCE_FILE\STC894_YMS_Teacher_Token_Pay_Rate_Enq\STC894FM.DSPF |

No PRTF, JQ, or LF members are staged for this module.

### 1.2 Scope

In scope: STC894/STC894CL enquiry, default-start-date scan, Sel handling ('I' detail,
'X' pick), SCRN4 detail overlay, date validation. Out of scope: STCTPX internals
(definition not staged); STC904 internals (module S411).

---

## 2. Program Overview

### 2.1 STC894CL.CLP (controller)

Pass-through controller: DCL &TPSDT (8,0), &TPFRH (5,2) -- both WITHOUT VALUE (no
explicit initial value) -- and &MTDEQ (1 char, VALUE 'I'); CALL PGM(STC894) PARM(&TPSDT
&TPFRH &MTDEQ). No authorisation logic, no monitoring.

### 2.2 STC894.RPG (primary program)

OPM RPG with *ENTRY parameter list: JTPSDT (8,0 start date, in/out), JTPFRH (5,2 from
hours, out), JMTDEQ (1, mode). Files: STC894FM (WORKSTN with KINFDS, RRN via KSFILE
SCRN2), MENUCTL (read), SCHUSR (keyed read), STCTPX (keyed read). Error table: single
entry ERR,1 "Invalid date entered." Subroutines: NEWOPT (reposition + load), LDSFLE
(one page), DSPDTL (detail overlay). Indicator 61 = mode 'M' (drives the Sel legend
and the 'X' handling).

### 2.3 STC894FM.DSPF (display file)

- **SCRN1** -- subfile control: header 'STC894', system name (CTLCTR), date/time,
  title "YMS Teacher Token Incentive Pay Rate Enq", "Start at Effective Date" input
  (VTPSDT, CHANGE field -> indicator 02), subfile headers, SFLSIZ 0016 / SFLPAG 0015 /
  KEEP / CF01 / OVERLAY.
- **SCRN2** -- subfile detail (SFL): SEL (1A, CHECK(ER), underline/colour), Effective
  Date, End Date, Description (33A), Working Hrs From/To, Token %, plus hidden ZTPSDT
  / ZTPEDT (raw stored dates).
- **SCRN3** -- overlay footer: ERROR line (60A, row 22, indicator 21), system title
  (CTLSCR), "Cmd 01 = Return", mode-dependent legend: N61 -> "Sel: I-Enq"; 61 ->
  "Sel: X-Sel Rec   I-Enq".
- **SCRN4** -- detail overlay ("Teacher Token Incentive Pay Rate- Enq", CF01): all
  band fields output-only (QTPDSC 40A, QTPSDT, QTPEDT, QTPFRH, QTPTOH, QTPRAT) plus
  Last Updated By (number QTPDUI + name QTPDUN), Last Updated Date (QTPDUD), Last
  Updated Time (QTPDUT).

---

## 3. Functional Specification

### 3.1 Startup

1. *ENTRY receives JTPSDT / JTPFRH / JMTDEQ.
2. Open MENUCTL, chain key 1, close (header/footer text).
3. CALL DAT508 -> SCDATE; CALL DAT507 (DMY -> YMD) -> WSYSDT (YYYYMMDD).
4. SETOF 61; if JMTDEQ = 'M' then SETON 61 (maintenance-assist mode).
5. Default start date: if JTPSDT not zero, WTPSDT = JTPSDT; else SETLL *LOVAL + READ
   scan: first record with STPEDT = 0 or STPEDT >= WSYSDT -> WTPSDT = STPSDT (stop);
   otherwise remember XTPSDT/XTPEDT; after EOF, WTPSDT = XTPSDT (last record).
6. VTPSDT = WTPSDT converted YMD -> DMY for display; EXSR NEWOPT.

### 3.2 NEWOPT / LDSFLE (load the listing)

SETLL STCTPX at WTPSDT; reset row counters; WRITESCRN1; SETOF 50/51/55; LDSFLE reads
forward (indicator 55 = EOF) and for each record: SEL blanked; ZTPSDT = STPSDT;
YTPSDT = DAT507(YMD -> DMY); ZTPEDT = STPEDT; YTPEDT = converted; YTPFRH/YTPTOH/
YTPRAT copied; YTPDSC = STPDSC; indicator 51 set on first row; WRITESCRN2 per row.
Loop ends at EOF or page bound (SFLPAG 15). SFSTRT = 1; SAVRRN = RRN.

### 3.3 Display loop (START tag)

WRITESCRN3; EXFMT SCR1; clear error indicators. Dispatch:

- **KA (Cmd01):** GOTO END -> SETON LR, RETRN.
- **Start date validation (VTPSDT non-zero):** DAT507 DMY -> YMD into WTPSDT; SGM525
  format check -> fail: ERROR = ERR,1, SETON 21, GOTO START; DAT506 year-range check
  -> fail: ERROR = utility message, SETON 21, GOTO START.
- **Indicator 02 (date changed):** EXSR NEWOPT; GOTO START.
- **N51 (subfile empty):** GOTO START (no rows -> no detail processing).
- **READCSCRN2 loop over subfile rows:**
  - SEL = 'X' AND mode 'M': ZTPSDT -> JTPSDT, YTPFRH -> JTPFRH, GOTO END (return the
    pick to the caller).
  - SEL = 'I': EXSR DSPDTL; SEL blanked; UPDATSCRN2; GOTO START.
  - Any other non-blank SEL: blanked; UPDATSCRN2 (silent clear).
- After the loop: GOTO START.

### 3.4 DSPDTL (detail overlay)

KLIST KTPX = ZTPSDT + ZTPEDT + YTPFRH (hidden raw row key). CHAIN STCTPX (indicator
91). If found (N91): convert STPSDT/STPEDT to DMY into QTPSDT/QTPEDT; QTPDSC =
STPDSC; QTPFRH/QTPTOH/QTPRAT copied; QTPDUT = STPDUT; QTPDUD = DAT507(STPDUD);
QTPDUI = STPDUI; CHAIN SCHUSR on STPDUI (92) -- found -> QTPDUN = SCHNAM. Then
EXFMT SCR4 in a DO loop (CF01 redisplays/returns; the overlay loops until Cmd01).
If the chain misses (91 on), nothing displays (silent).

---

## 4. Logical Application Structure

```
STC894CL (pass-through CLP, mode default 'I')
  +-- CALL PGM(STC894) PARM(&TPSDT &TPFRH &MTDEQ)

STC894 (single OPM RPG program)
  +-- Startup block      : params, MENUCTL, DAT508/DAT507, mode flag, default date scan
  +-- START loop         : EXFMT SCR1 + validation + Sel dispatch
  +-- Subroutine NEWOPT  : SETLL at start date, clear subfile, LDSFLE
  +-- Subroutine LDSFLE  : READ loop, DMY conversion, hidden raw dates
  +-- Subroutine DSPDTL  : three-part chain, SCRN4 overlay loop, SCHUSR name
  +-- END                : SETON LR / RETRN (also the X-pick return path)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The program opens with a mode flag and (when no date is passed) a smart default start
date -- the first open or future band. It lists up to 15 bands forward from that date.
The user can reposition via the validated start-date field, open a read-only detail
overlay per row (Sel 'I'), or (in maintenance mode only) pick a row (Sel 'X') whose
key parts are returned to the maintenance module. Cmd01 exits. Nothing is ever written.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC894CL or STC904] --> B[STC894 open with params]
    B --> C[Read MENUCTL header and system date]
    C --> D{Start date passed}
    D -->|zero| E[Scan from first record for first open or future band]
    D -->|given| F[Use passed date]
    E --> G[Default start date chosen]
    F --> G
    G --> H[Load subfile from start date forward up to 15 rows]
    H --> I[Display list screen]
    I --> J{User action}
    J -->|Change start date| K[Validate date via SGM525 and DAT506]
    K -->|invalid| L[Show Invalid date entered] --> I
    K -->|valid| H
    J -->|Sel I on a row| M[Chain detail key and show SCRN4 read-only]
    M --> N[CF01 back to list] --> I
    J -->|Sel X in mode M| O[Return start date and hours to caller] --> P[End program]
    J -->|Cmd01| P
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Mode flag | JMTDEQ = 'M' | Indicator 61 on; legend "Sel: X-Sel Rec I-Enq"; X honoured |
| Default date | JTPSDT = 0 | Scan for first STPEDT=0 or >= WSYSDT record; else last record |
| Date validation | SGM525 fail | ERR,1 on error line |
| Date validation | DAT506 fail | Utility message on error line |
| Date changed | Indicator 02 | Reload via NEWOPT |
| Subfile empty | N51 | Skip detail processing |
| Sel value | 'X' + mode 'M' | Return ZTPSDT/YTPFRH, end program |
| Sel value | 'I' | DSPDTL detail overlay |
| Sel value | other non-blank | Silent clear |
| Detail chain | STCTPX not found (91) | Silent -- no overlay |
| Name lookup | SCHUSR found (N92) | Move name to QTPDUN |

---

## 7. State Transitions

The module is stateless and read-only. No records change state; there is no stored
status field and no state logic in the program.

---

## 8. Business Rules

(Embedded from STC894-Business-Rules-Wiki.md)

### BR-001: CLP Is a Pass-Through -- No Authorisation

STC894CL declares &TPSDT (8,0), &TPFRH (5,2) -- both without VALUE -- and &MTDEQ
(1 char, default 'I'), then calls STC894. No authorisation logic.

### BR-002: Mode Is Passed In and Controls the Sel Legend and 'X' Handling

Mode 'M' (from STC904) shows the "Sel: X-Sel Rec I-Enq" legend and honours 'X' picks;
mode 'I' shows "Sel: I-Enq" and silently clears 'X'.

### BR-003: Default Start Date -- First Open or Future Band, Else Last Record

With no passed date, the first band with zero End Date or End Date >= system date is
used; otherwise the last record's start date.

### BR-004: Listing Is Positioned at the Start Date and Read Forward to End-of-File

SETLL + sequential READ, one page of 15 rows, DMY display conversion, hidden raw-date
fields retained.

### BR-005: Start Date Input Is Validated on Change

SGM525 format ("Invalid date entered.", ERR,1) and DAT506 year range (utility message);
valid dates reload the subfile.

### BR-006: Sel 'I' Opens the Display-Only Detail Screen

Three-part chain (start + end + hours from); SCRN4 overlay with full band data and
audit block; CF01 returns; chain miss is silent.

### BR-007: Sel 'X' Returns the Pick Only in Maintenance Mode

Mode 'M' only: raw start date and hours from returned to the caller; program ends.

### BR-008: Sel Field Rejects Non-I/X Input Silently

CHECK(ER) field; unmatched values cleared without message.

### BR-009: Detail Screen Audit Block -- Updater Name from School User Master

QTPDUI number + SCHUSR name; update date converted to DD/MM/YYYY.

### BR-010: Read-Only -- No Data Is Changed by This Module

No WRITE/UPDATE/DELETE anywhere.

---

## 9. User Stories

(Embedded from STC894-User-Stories.md)

### Epic 1: Browse and Locate Rate Bands

**US-001 | Browse rate bands from a default start date**
As a school administration user I want the enquiry to open with the relevant bands.
Acceptance criteria: default = first open/future band else last record; 15 rows
forward; columns Sel/Effective/End/Description/Hours From/To/Token %.

**US-002 | Change the start date to reposition the listing**
As a school administration user I want to reposition via a validated date.
Acceptance criteria: SGM525 + DAT506 checks; reload on valid date; 15-row cap.

### Epic 2: Inspect a Band

**US-003 | Display the full detail of a band (Sel 'I')**
As a school administration user I want a read-only detail screen. Acceptance criteria:
SCRN4 overlay with all fields + audit block; updater name from SCHUSR; CF01 returns;
silent on chain miss.

### Epic 3: Pick a Band for Maintenance

**US-004 | Pick a band from the maintenance module (Sel 'X')**
As a user working in STC904 Cmd03 I want to pick a band. Acceptance criteria: mode 'M'
legend; X returns raw date + hours and ends; 'X' cleared silently in mode 'I'.

### Epic 4: Session Control

**US-005 | Exit the enquiry**
As a school administration user I want Cmd01 to exit. Acceptance criteria: program
ends; nothing written; embedded mode returns nothing when no pick.

---

## 9A. Embedded ERD (Business View)

(Embedded in full from STC894-ERD.md)

> **Module:** YMS Teacher Token Pay Rate Enq (CLP / STC894)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCTPX, MENUCTL, SCHUSR

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Teacher Token Pay Rate band | STCTPX | SCSRC | Physical key inferred as Effective Date + End Date + Working Hours From (three-part chain in DSPDTL; definition not staged) | Central -- positioned, read sequentially, chained for detail; X-pick returns hidden key fields |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves the detail screen's last-updated user number to a name |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_TOKEN_PAY_RATE {
        numeric EffectiveDateKey
        numeric EndDateKey
        numeric WorkingHoursFromKey
        numeric WorkingHoursTo
        numeric TokenRatePercent
        string Description
        numeric UpdatedByUserNumber
        numeric UpdatedTime
        numeric UpdatedDate
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    TEACHER_TOKEN_PAY_RATE }o--|| SCHOOL_USER : "updater name resolved from"
    SYSTEM_CONTROL ||--o{ TEACHER_TOKEN_PAY_RATE : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Teacher Token Pay Rate band (STCTPX)

Central read-only data store for this module. Definition NOT staged; fields inferred
from RPG usage. Full layout and physical key: Unable to determine from source code
(three-part chain suggests the End Date is in the physical key).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Effective Date | STPSDT | Numeric 8,0 | SETLL key; hidden ZTPSDT |
| End Date | STPEDT | Numeric 8,0 | Zero = open; hidden ZTPEDT; detail chain part |
| Working Hours From | STPFRH | Numeric 5,2 | Detail chain part |
| Working Hours To | STPTOH | Numeric 5,2 | -- |
| Token Rate % | STPRAT | Numeric 5,2 | -- |
| Description | STPDSC | Character 40 | -- |
| Updated By | STPDUI | Numeric 5,0 | Via SCHUSR |
| Updated Time | STPDUT | Numeric 6,0 | Detail display |
| Updated Date | STPDUD | Numeric 8,0 | Detail display (DD/MM/YYYY) |

#### 9A.3.2 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Not displayed |
| System Name Centred | CTLCTR | Character 40 | Header rows |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer |

#### 9A.3.3 School User Master (SCHUSR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained with update-user number |
| User Name | SCHNAM | Character 30 | -- | "Last Updated By" name |
| Remaining fields | SCHPAS, SCHCDT, SCHCTI, SCHCID, SCHUDT, SCHUTI, SCHUID | -- | -- | Not used |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only (no database constraints).

| ID | From | To | Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Rate band | School User Master | STCTPX -> SCHUSR | Many-to-one, read | Confirmed | Detail name resolution |
| R-002 | Rate band | System Control | STCTPX -> MENUCTL | n/a | Confirmed | Header/footer text |
| R-003 | Rate band | Rate band | STCTPX self | Range read + detail chain | Confirmed | 15-row forward list; three-part detail chain |
| R-004 | Rate band | Caller parameters | application contract | Value return | Confirmed | 'X' pick returns raw date + hours in mode 'M' |

### 9A.5 Key Design Notes

- Hidden raw-date fields (ZTPSDT/ZTPEDT) feed the detail chain and X-pick return.
- Three-part detail chain implies End Date in the physical key (unconfirmed).
- Default start date = first open/future band, else last record.
- Dual mode contract ('I' enquiry / 'M' picker).
- Strictly read-only.

### 9A.6 Known Gaps and Migration Notes

- STCTPX not staged -- recover from live system.
- Silent failures (invalid Sel, failed detail chain).
- No referential integrity on the update-user reference.
- Date utility dependencies (DAT508, DAT507, SGM525, DAT506).

---

## 10. Validation Rules

| # | Field / Action | Rule | Error |
|---|---|---|---|
| V1 | Start at Effective Date (on change) | Valid DDMMYYYY (SGM525) | ERR,1 "Invalid date entered." |
| V2 | Start at Effective Date (on change) | Year range (DAT506) | Utility message |
| V3 | Sel field | Only 'X' (mode M) / 'I' honoured | None (silent clear) |

---

## 11. Business Objects

| Object | Type | Role |
|---|---|---|
| Teacher Token Pay Rate band | Database record (STCTPX) | The displayed entity |
| Sel | Screen interaction | 'I' detail / 'X' pick / blank |
| Mode | Call contract | 'I' enquiry / 'M' maintenance assist |
| Default start date | Derived value | First open/future band, else last record |
| Updated-by audit | Data pattern | Number / name / time / date on detail screen |

---

## 12. Database Analysis

### 12.1 Teacher Token Pay Rate (STCTPX)

- Opened keyed for input; SETLL at the start date + sequential READ (indicator 55 =
  EOF); CHAIN via KTPX (three-part key) for the detail overlay. No writes.
- Field layout: see 9A.3.1 (inferred; definition not staged).

### 12.2 System Control (MENUCTL)

Open, chain key 1, close at startup. Read-only.

### 12.3 School User Master (SCHUSR)

Chained on STPDUI (updated-by number) in DSPDTL; SCHNAM read for display. Read-only.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_TOKEN_PAY_RATE {
        numeric EffectiveDateKey
        numeric EndDateKey
        numeric WorkingHoursFromKey
        numeric WorkingHoursTo
        numeric TokenRatePercent
        string Description
        numeric UpdatedByUserNumber
        numeric UpdatedTime
        numeric UpdatedDate
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    TEACHER_TOKEN_PAY_RATE }o--|| SCHOOL_USER : "updater name resolved from"
    SYSTEM_CONTROL ||--o{ TEACHER_TOKEN_PAY_RATE : "screen header for"
```

---

## 13. Data Flow

1. Caller params -> JTPSDT/JTPFRH/JMTDEQ (mode -> indicator 61).
2. System clock -> DAT508 -> DAT507 -> WSYSDT -> default-date scan -> WTPSDT.
3. WTPSDT -> SETLL STCTPX -> READ loop -> subfile fields (DMY display + hidden raw).
4. Row hidden key (ZTPSDT/ZTPEDT/YTPFRH) -> CHAIN STCTPX -> QTP* fields -> SCRN4.
5. STPDUI -> SCHUSR chain -> SCHNAM -> QTPDUN.
6. Mode 'M' + Sel 'X': ZTPSDT/YTPFRH -> JTPSDT/JTPFRH -> caller (STC904).
7. MENUCTL -> CTLCTR (header) / CTLSCR (footer).

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Subfile Control (YMS Teacher Token Incentive Pay Rate Enq)

| Field | Business Meaning | Input/Output |
|---|---|---|
| System header (CTLCTR) | Centred system name | Output |
| Date / Time | Screen date (with century) and clock | Output |
| Start at Effective Date (VTPSDT) | Listing start date, DD/MM/YYYY | Input (CHANGE field) |
| Subfile headers | Sel / Date / Date / Description / From / To / Token% | Output |
| Cmd01 | Return | Command |
| CF01 | Function key 1 = Return | Command |

### 14.2 SCRN2 -- Subfile Detail

| Column | Business Meaning | Format |
|---|---|---|
| Sel | 'X' select / 'I' enquire | CHECK(ER) input, underlined, turquoise |
| Effective Date | Band start date | DD / MM / YYYY, green |
| End Date | Band end date | DD / MM / YYYY, green |
| Description | Band description | 33 chars, yellow |
| Working Hrs From | Hours lower bound | nn.nnn |
| Working Hrs To | Hours upper bound | nn.nnn |
| Token % | Incentive rate | nn.nn % suffix |
| (hidden) ZTPSDT / ZTPEDT | Raw stored dates | Hidden |

### 14.3 SCRN3 -- Error / Footer Overlay

ERROR line (60A, indicator 21), system title, "Cmd 01 = Return", mode-dependent Sel
legend.

### 14.4 SCRN4 -- Detail Overlay (Teacher Token Incentive Pay Rate- Enq)

Output-only: Description, Effective Date, End Date, Working Hrs From/To, Token %,
Last Updated By (number + name), Last Updated Date, Last Updated Time. CF01 returns.

---

## 15. Reports

No report. The subfile and detail screens are screen-only (the display file has the
PRINT keyword for operator screen-printing).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose | Availability |
|---|---|---|---|---|
| Menu / STC894CL | STC894 | &TPSDT, &TPFRH, &MTDEQ='I' | Direct enquiry | This module |
| STC904 (S411) | STC894 | XTPSDT, XTPFRH, 'M' | Search and pick | Available (this module) |
| STC894 | DAT508 | SCDATE | Screen date with century | Available (staged _SUBPROGRAMS) |
| STC894 | DAT507 | dates, forms | DMY <-> YMD conversion | Available (CTLSRC) |
| STC894 | SGM525 | date, flag | DDMMYYYY validity | Available (staged _SUBPROGRAMS) |
| STC894 | DAT506 | date, flag, message | Year-range validity | Available (staged _SUBPROGRAMS) |

### 16.2 Display Files

| File | Formats | Purpose |
|---|---|---|
| STC894FM | SCRN1, SCRN2, SCRN3, SCRN4 | Enquiry list + error/footer + detail overlay |

---

## 17. Error Handling

- Single error message (ERR,1 "Invalid date entered.") on the SCRN3 ERROR line
  (indicator 21), shown when the start date fails the SGM525 format check.
- DAT506 failures show the utility's own text in the same line.
- Invalid Sel values and failed detail chains are silent (no message).
- No job-log or message-queue handling.

---

## 18. Security

- STC894CL is a pass-through with no authorisation logic.
- No SGM580 or other authorisation call anywhere.
- Access = menu configuration + IBM i object authority to STC894, STC894CL, STC894FM,
  STCTPX, MENUCTL, SCHUSR.
- The module is read-only; exposure is informational only.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu job] --> CLP[STC894CL pass-through CLP]
    CLP --> STC894[STC894 Rate Enquiry mode I]
    STC904S[STC904 maintenance Cmd03] --> STC894B[STC894 mode M picker]
    STC894 --> DAT508[DAT508 date with century]
    STC894 --> DAT507[DAT507 date conversion]
    STC894 --> SGM525[SGM525 date validity]
    STC894 --> DAT506[DAT506 year range]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu job / STC904 | Callers |
| 1 | STC894CL (menu path) / STC894 (embedded path) | Controller / this module |
| 2 | DAT508, DAT507, SGM525, DAT506 | Date utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[STC894CL.CLP] --> RPG[STC894.RPG]
    RPG --> DSPF[STC894FM.DSPF]
    RPG --> PF1[STCTPX]
    RPG --> PF2[MENUCTL]
    RPG --> PF3[SCHUSR]
    RPG --> U1[DAT508 / DAT507 / SGM525 / DAT506]
```

---

## 21. Logical Architecture

Single-program OPM RPG architecture with a thin pass-through CLP: one interactive
program owns the subfile, detail overlay, and the caller contract (return parameters).
Read-only access to the shared rate table. No ILE, no SQL.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1_process_flow.jpg | Process flow | Section 5.2, BR wiki section 5 |
| fig2_component_graph.jpg | Component dependency | Section 20 |
| fig3_call_hierarchy.jpg | Call hierarchy | Section 19 |
| fig4_erd.jpg | ERD | Sections 9A.2, 12.1 |

---

## 23. Technical Observations

### 23.1 Code Complexity

- 283-line OPM RPG; three subroutines; a single display loop with a READC subfile
  scan; one overlay (SCRN4) inside a DO loop.

### 23.2 Notable Patterns

- Caller contract via *ENTRY parameters (in/out date, out hours, mode flag).
- Hidden raw-date fields on subfile rows for exact chain keys.
- Default-date scan: first open-or-future band, else last record.
- Indicator 61 doubles as mode flag and DDS legend switch.

### 23.3 Missing Documentation

- STCTPX definition not staged -- key layout inferred only.
- Menu option number not confirmed from source.
- CLP parameter initial-value semantics (&TPSDT/&TPFRH declared without VALUE):
  Unable to determine the exact runtime value when invoked from the menu.

### 23.4 Commented-out / removed code

- Modification history in the source header: 180826 TAYLH "Add Sel in browse list";
  020926 TAYLH "Add display details" -- both features are present in the code (Sel
  column + X pick; DSPDTL/SCRN4).
- No commented-out code blocks (column 7 '-') were found; sequence-number area markers
  (e.g. 18086, 02096) mark the two modification waves.
- Line 156 shows "02096 GOTO END" inside the SEL='I' branch context, but the executed
  statement is GOTO START (the END text is a sequence-area artefact of the 02/09/2026
  edit); behaviour: return to the list after the detail overlay.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability |
|---|---|---|
| STCTPX | PF (Teacher Token Pay Table) | Not found (not staged) |
| MENUCTL | PF | Available (CTLSRC) |
| SCHUSR | PF | Available (SCSRC, staged _SUBPROGRAMS) |

### A.2 Programs

| Program | Availability |
|---|---|
| DAT508 | Available (staged _SUBPROGRAMS) |
| DAT507 | Available (CTLSRC) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| DAT506 | Available (staged _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC894FM | Available (staged locally) |

### A.4 Printer Files

None.

### A.5 Summary

- 3 database files (1 not staged), 4 called programs (all available), 1 display file,
  1 CL controller (pass-through, staged).
- No authorisation program called.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC894.RPG | 283 | 01_SOURCE_FILE\STC894_YMS_Teacher_Token_Pay_Rate_Enq\STC894.RPG |
| STC894CL.CLP | 12 | 01_SOURCE_FILE\STC894_YMS_Teacher_Token_Pay_Rate_Enq\STC894CL.CLP |
| STC894FM.DSPF | 156 | 01_SOURCE_FILE\STC894_YMS_Teacher_Token_Pay_Rate_Enq\STC894FM.DSPF |

Full text in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 1.0 | December 2026 | Initial analysis |
| 2.0 | December 2026 | Business View v2 document standard; md-only batch S401-S450 |

---

## Appendix D: Program Call Matrix

### D.1 STC894.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Screen date with century | _SUBPROGRAMS\DAT508.rpg |
| DAT507 | DMY <-> YMD conversion | _SUBPROGRAMS\DAT507.rpg |
| SGM525 | DDMMYYYY validity | _SUBPROGRAMS\SGM525.rpg |
| DAT506 | Year-range validity | _SUBPROGRAMS\DAT506.rpg |

### D.2 STC894CL.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| STC894 | Pass-through with mode default 'I' | This module |

---

*End of STC894 Complete Functional Specification -- Business View v2.0*