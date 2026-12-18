# STC893 -- YMS Tchr Token Pay Generate Dt Enq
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

The YMS Teacher Token Pay Generate Date Enquiry module (STC893) is a read-only
subfile enquiry over the Teacher Token Incentive Generate Date table (STCTPT). On open,
the "Start at Process Month" field defaults to the current system year-month; the
program positions in the table at that month, reads forward, and loads up to 15 rows
(one page) onto the subfile. Each row shows the process month, process item day,
incentive item start month, end month, number of months, update date (DD/MM/YYYY),
update time, and the updater's name resolved from the School User Master. Changing the
start month (the screen's CHANGE field) reloads the listing. Cmd01 exits. There is no
validation, no selection, no paging, and no data change of any kind.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC893.RPG | RPG OPM | 124 | 01_SOURCE_FILE\STC893_YMS_Teacher_Token_Pay_Generate_Dt_Enq\STC893.RPG |
| STC893FM.DSPF | DDS display file | 83 | 01_SOURCE_FILE\STC893_YMS_Teacher_Token_Pay_Generate_Dt_Enq\STC893FM.DSPF |

No CLP, PRTF, JQ, or LF members are staged for this module.

### 1.2 Scope

In scope: STC893 subfile enquiry of generate-date records, default-month logic, SCHUSR
name resolution. Out of scope: STCTPT internals (definition not staged); the token
rate maintenance module STC904 (S411) and the generate process itself (not present in
staging -- Unable to determine from source code).

---

## 2. Program Overview

### 2.1 STC893.RPG (primary program)

OPM RPG, indicator-driven; single program. Files: STC893FM (WORKSTN with KINFDS
INFDS, RRN read via KSFILE SCRN2), MENUCTL (read), STCTPT (keyed read), SCHUSR
(keyed read). Subroutines: NEWOPT (reposition + clear subfile + load), LDSFLE (load
one page). START tag wraps the EXFMT loop; END sets LR and returns.

### 2.2 STC893FM.DSPF (display file)

- **SCRN1** -- subfile control record: header 'STC893', centred system name (CTLCTR),
  date/time, title "YMS Tchr Token Incentive Generate - Dt Enq", input "Start at
  Process Month:" (WTTPYM, 6Y 0, CHANGE field -> indicator 02), subfile column headers
  (Process Mth / Proc Item Day / Item Str Mth / End Mth / No-Of Mths / Proc Date /
  Updated Time / Updated By), SFLSIZ 0016 / SFLPAG 0015 / KEEP / CF01 / OVERLAY,
  subfile display flags on indicators 50/51.
- **SCRN2** -- subfile detail record (SFL): eight output-only columns with colour and
  edit-code formatting (month fields with '    /  ' edit word, date with '  /  /    ').
- **SCRN3** -- footer record: system title (CTLSCR) and "Cmd 01 = Return".

### 2.3 Controller

None. The menu job calls STC893 directly.

---

## 3. Functional Specification

### 3.1 Startup

1. Open MENUCTL, chain on key 1, close (header/footer text).
2. CALL DAT508 -> SCDATE (screen date with century); CALL DAT507 (DMY -> YMD) ->
   WSYSDT (YYYYMMDD system date).
3. WTTPYM = WSYSDT DIV 100 (current YYYYMM) -- default start month.
4. EXSR NEWOPT, then enter the START display loop.

### 3.2 NEWOPT (load the listing)

SETLL STCTPT at WTTPYM; reset row counters (RRN/SAVRRN = 0, indicator 50 on);
WRITESCRN1; SETOF 50/51/55; EXSR LDSFLE.

### 3.3 LDSFLE (load one page)

READ loop on indicator 55 (EOF): for each record copy STTPYM/STTPDY/STTSYM/STTEYM/
STTNMN to the subfile fields; convert STTUDT via DAT507 (YMD -> DMY) to YTTUDT; copy
STTUTI; blank YTTUIT then CHAIN SCHUSR on STTUID -- on success (N99) move SCHNAM.
Indicator 51 set on the first row (subfile non-empty); WRITESCRN2 per row; RRN
incremented. Loop ends at EOF (indicator 55) -- at most 15 rows written per page
(SFLPAG 0015 bounds the display). SFSTRT = 1; SAVRRN = RRN.

### 3.4 Display loop (START tag)

WRITESCRN3 (footer); EXFMT SCR1. Command dispatch:
- **KA (Cmd01):** GOTO END -> SETON LR, RETRN.
- **Indicator 02 (start month changed):** EXSR NEWOPT; GOTO START (reload).
- **N51 test (subfile non-empty):** both branches GOTO START (dead code -- see
  Technical Observations; no selection or detail action exists).

---

## 4. Logical Application Structure

```
STC893 (single OPM RPG program)
  +-- Startup block      : MENUCTL title, DAT508/DAT507 system date, default month
  +-- START loop         : EXFMT SCR1 + command dispatch (KA exit / 02 reload)
  +-- Subroutine NEWOPT  : SETLL at start month, clear subfile, LDSFLE
  +-- Subroutine LDSFLE  : READ loop, row formatting, SCHUSR name lookup
  +-- END                : SETON LR / RETRN
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user opens the enquiry and immediately sees the generate-date records from the
current year-month (up to 15 rows). Changing the "Start at Process Month" field
reloads the listing from the new month. Each row shows the item's month span and the
last-updated audit information, with the updater's name resolved from the School User
Master. Cmd01 exits. The module never changes data.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open STC893] --> B[Read screen title from MENUCTL]
    B --> C[Get system date via DAT508 and DAT507]
    C --> D[Default start month to current YYYYMM]
    D --> E[NEWOPT: position at start month in STCTPT]
    E --> F[LDSFLE: read forward up to 15 records]
    F --> G[Resolve updated-by name from SCHUSR per row]
    G --> H[Display subfile screen]
    H --> I{User action}
    I -->|Change start month| E
    I -->|Enter without change| H
    I -->|Cmd01| J[Exit program]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Default month | system date not zero | WTTPYM = WSYSDT DIV 100 |
| EOF during load | indicator 55 | Stop reading; page ends |
| Subfile non-empty | indicator 51 (first row) | Both branches GOTO START (no action) |
| SCHUSR lookup | indicator 99 | Found -> move name; not found -> blank column |
| Start month changed | indicator 02 | Reload via NEWOPT |
| Exit key | KA (Cmd01) | END -> LR on, return |

---

## 7. State Transitions

The module is stateless and read-only. No records change state; there is no stored
status field and no state logic in the program.

---

## 8. Business Rules

(Embedded from STC893-Business-Rules-Wiki.md)

### BR-001: No CLP Wrapper -- Direct Call

No controller CLP; the menu job calls STC893 directly. Authorisation is enforced by
the calling menu and IBM i object authority. No SGM580 or other authorisation call
exists.

### BR-002: Start Month Defaults to the Current System Year-Month

System date via DAT508/DAT507, divided by 100 to give the default YYYYMM start month.

### BR-003: Listing Is Positioned at the Start Month and Read Forward to End-of-File

SETLL at the entered month, then sequential READ to EOF, capped at one page (15 rows).

### BR-004: One Page of 15 Rows, Kept on Screen

SFLSIZ 16 / SFLPAG 15 / KEEP; first row highlighted as current record; no paging
commands exist.

### BR-005: Changing the Start Month Reloads the Listing

WTTPYM is the CHANGE field (indicator 02); any change clears and reloads the subfile.

### BR-006: Updated-By Name Is Resolved from the School User Master

SCHUSR chain by the record's update-user number; blank column when not found.

### BR-007: Update Date Is Displayed in DD/MM/YYYY

DAT507 converts the stored YYYYMMDD date; update time displayed as stored.

### BR-008: Read-Only Enquiry -- No Selection or Maintenance

All subfile fields output-only; no CHECK field; the selection test branches both lead
back to the screen loop; no writes anywhere in the program.

### BR-009: No Validation of the Entered Start Month

No format or range validation; the value is used directly as the positioning key.

---

## 9. User Stories

(Embedded from STC893-User-Stories.md)

### Epic 1: Review Generate-Date Records

**US-001 | View generate-date records from the current month**
As a school administration user I want to see the token incentive generate-date records
starting from the current month on open. Acceptance criteria: default start month =
current YYYYMM; up to 15 rows loaded forward; columns as per DDS; first row highlighted.

**US-002 | Start the listing at a chosen process month**
As a school administration user I want to change the start month. Acceptance criteria:
CHANGE field reloads the subfile from the new month; no validation; 15-row cap.

**US-003 | See who last updated each record and when**
As a school administration user I want the updater name and date/time per row.
Acceptance criteria: DD/MM/YYYY date; name from SCHUSR; blank when unresolved.

### Epic 2: Session Control

**US-004 | Exit the enquiry**
As a school administration user I want Cmd01 to exit. Acceptance criteria: program
ends; nothing is written.

---

## 9A. Embedded ERD (Business View)

(Embedded in full from STC893-ERD.md)

> **Module:** YMS Tchr Token Pay Generate Dt Enq (no CLP / STC893)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCTPT, MENUCTL, SCHUSR

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Token Incentive Generate Date record | STCTPT | SCSRC | Process Month positioned via SETLL (physical key: Unable to determine from source code) | Central -- positioned and read sequentially, displayed on the subfile |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen title and footer text |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves update-user numbers to names |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_INCENTIVE_GENERATE_DATE {
        numeric ProcessMonth
        numeric ProcessItemDay
        numeric ItemStartMonth
        numeric EndMonth
        numeric NumberOfMonths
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
    TOKEN_INCENTIVE_GENERATE_DATE }o--|| SCHOOL_USER : "updated-by name resolved from"
    SYSTEM_CONTROL ||--o{ TOKEN_INCENTIVE_GENERATE_DATE : "screen title for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Token Incentive Generate Date record (STCTPT)

Central read-only data store; one record per generate-date entry. Definition NOT
staged; fields inferred from RPG usage and DDS column headers. Full layout and
physical key: Unable to determine from source code.

| Business Field Name (screen column) | Physical Field | Type | Notes |
|---|---|---|---|
| Process Mth | STTPYM | Numeric 6,0 | YYYYMM; SETLL positioning key |
| Proc Item Day | STTPDY | Numeric 2,0 | Day number |
| Item Str Mth | STTSYM | Numeric 6,0 | Item start month YYYYMM |
| End Mth | STTEYM | Numeric 6,0 | Item end month YYYYMM |
| No-Of Mths | STTNMN | Numeric 3,0 | Month count |
| Proc Date | STTUDT | Numeric 8,0 | Update date; DD/MM/YYYY display |
| Updated Time | STTUTI | Numeric 6,0 | HHMMSS |
| Updated By (number) | STTUID | Numeric 5,0 | Chained to SCHUSR |

#### 9A.3.2 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Not displayed |
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer (SCRN3) |

#### 9A.3.3 School User Master (SCHUSR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained with update-user number |
| User Name | SCHNAM | Character 30 | -- | "Updated By" display |
| Remaining fields | SCHPAS, SCHCDT, SCHCTI, SCHCID, SCHUDT, SCHUTI, SCHUID | -- | -- | Not used |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only (no database constraints).

| ID | From | To | Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Generate Date record | School User Master | STCTPT -> SCHUSR | Many-to-one, read | Confirmed | Name resolution; blank on failure |
| R-002 | Generate Date record | System Control | STCTPT -> MENUCTL | n/a | Confirmed | Title/footer text |
| R-003 | Generate Date record | Generate Date record | STCTPT self | Sequential range read | Confirmed | Read forward from start month to EOF, 15-row cap |

### 9A.5 Key Design Notes

- Positioned range read (SETLL + READ to EOF); STCTPT key layout unconfirmed.
- One page only (SFLSIZ 16 / SFLPAG 15 / KEEP); no paging commands.
- Month fields are 6-digit YYYYMM; day and month-count fields are small numerics.
- Silent blank when the SCHUSR lookup fails.
- Strictly read-only.

### 9A.6 Known Gaps and Migration Notes

- STCTPT not staged -- recover from live system.
- Dead selection code -- intended detail behaviour undeterminable.
- No referential integrity on the update-user reference.
- DAT508 / DAT507 deployment dependency.

---

## 10. Validation Rules

| # | Field / Action | Rule | Error |
|---|---|---|---|
| -- | (none) | The module performs no field validation | n/a |

---

## 11. Business Objects

| Object | Type | Role |
|---|---|---|
| Token Incentive Generate Date record | Database record (STCTPT) | The displayed entity |
| Process Month | Business concept | YYYYMM positioning and display key |
| Incentive item span | Business concept | Start month to end month + month count |
| Updated-by audit | Data pattern | User number / time / date per record |

---

## 12. Database Analysis

### 12.1 Token Incentive Generate Date (STCTPT)

- Opened keyed for input; SETLL at the start month, then sequential READ to EOF
  (indicator 55). No writes.
- Field layout: see 9A.3.1 (inferred; definition not staged).

### 12.2 System Control (MENUCTL)

Open, chain key 1, close at startup. Read-only.

### 12.3 School User Master (SCHUSR)

Chained per subfile row on the update-user number; SCHNAM read for display. Read-only.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_INCENTIVE_GENERATE_DATE {
        numeric ProcessMonth
        numeric ProcessItemDay
        numeric ItemStartMonth
        numeric EndMonth
        numeric NumberOfMonths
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
    TOKEN_INCENTIVE_GENERATE_DATE }o--|| SCHOOL_USER : "updated-by name resolved from"
    SYSTEM_CONTROL ||--o{ TOKEN_INCENTIVE_GENERATE_DATE : "screen title for"
```

---

## 13. Data Flow

1. System clock -> DAT508 (century date) -> DAT507 (DMY -> YMD) -> WSYSDT -> DIV 100
   -> default start month.
2. Start month -> SETLL STCTPT -> sequential READ -> subfile row fields.
3. Row update date (YMD) -> DAT507 -> DD/MM/YYYY display field.
4. Row update-user number -> SCHUSR chain -> name -> Updated By column.
5. MENUCTL -> CTLCTR (header) / CTLSCR (footer).

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Subfile Control (YMS Tchr Token Incentive Generate - Dt Enq)

| Field | Business Meaning | Input/Output |
|---|---|---|
| System header (CTLCTR) | Centred system name | Output |
| Date / Time | Screen date (with century) and clock | Output |
| Start at Process Month (WTTPYM) | Listing start month, YYYYMM | Input (CHANGE field) |
| Subfile headers | Process Mth / Proc Item Day / Item Str Mth / End Mth / No-Of Mths / Proc Date / Updated Time / Updated By | Output |
| Cmd01 | Return | Command |
| CF01 | Function key 1 = Return | Command |

### 14.2 SCRN2 -- Subfile Detail (output-only)

| Column | Business Meaning | Format |
|---|---|---|
| Process Mth | Processing month | YYYY / MM edit word, yellow |
| Proc Item Day | Item day | Zero-suppressed |
| Item Str Mth | Incentive item start month | YYYY / MM, green |
| End Mth | Incentive item end month | YYYY / MM, green |
| No-Of Mths | Month count | Zero-suppressed, red |
| Proc Date | Update date | DD / MM / YYYY |
| Updated Time | Update time | HH : MM : SS |
| Updated By | Updater name | 20 chars, blue |

### 14.3 SCRN3 -- Footer

System title (CTLSCR) and "Cmd 01 = Return".

---

## 15. Reports

No report. The subfile listing is screen-only; the display file has a PRINT keyword
(the screen can be printed by the operator), but no program-generated report exists.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose | Availability |
|---|---|---|---|---|
| STC893 | DAT508 | SCDATE | Screen date with century | Available (staged _SUBPROGRAMS) |
| STC893 | DAT507 | date, 'DMY' -> 'YMD' | Date conversion | Available (CTLSRC) |

### 16.2 Display Files

| File | Formats | Purpose |
|---|---|---|
| STC893FM | SCRN1, SCRN2, SCRN3 | Subfile enquiry screen |

---

## 17. Error Handling

None. No error table, no error line on the display file, no message handling. A
missing SCHUSR record leaves the Updated By column blank silently.

---

## 18. Security

- No CLP wrapper; no SGM580 or other authorisation call.
- Access = menu configuration + IBM i object authority to STC893, STC893FM, STCTPT,
  MENUCTL, SCHUSR.
- The module is read-only; no data-change risk.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu job] --> STC893[STC893 Generate Date Enquiry]
    STC893 --> DAT508[DAT508 date with century]
    STC893 --> DAT507[DAT507 date conversion]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu job | Calls STC893 directly (no CLP) |
| 1 | STC893 | This module |
| 2 | DAT508, DAT507 | Date utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC893R[STC893.RPG] --> DSPF[STC893FM.DSPF]
    STC893R --> PF1[STCTPT]
    STC893R --> PF2[MENUCTL]
    STC893R --> PF3[SCHUSR]
    STC893R --> U1[DAT508 / DAT507]
```

---

## 21. Logical Architecture

Single-program OPM RPG architecture: one read-only enquiry program with a subfile, two
date utility calls, and one name-lookup file. Minimal dependency footprint; no ILE, no
SQL, no batch interaction.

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

- 124-line OPM RPG; two subroutines (NEWOPT, LDSFLE); a single display loop. Very
  simple program.

### 23.2 Notable Patterns

- Default month = system date DIV 100.
- SETLL-then-READ positioning for "from month onward" listings.
- KINFDS RRN used for the subfile current-record number.
- Silent blank on SCHUSR lookup failure (indicator 99 convention: ON = not found).

### 23.3 Missing Documentation

- STCTPT definition not staged -- key layout inferred only.
- Menu option number not confirmed from source.

### 23.4 Commented-out / removed code

- No commented-out code blocks (column 7 '-') were found in STC893.RPG.
- Dead selection code at lines 63-67: the N51 "subfile not empty" test is followed by
  "GOTO START NO DETAIL" and then an unconditional second "GOTO START" -- the intent
  (probably a detail screen) was never implemented. The comment "NO DETAIL" confirms
  no detail view exists.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability |
|---|---|---|
| STCTPT | PF (Token Incentive Generate Date table) | Not found (not staged) |
| MENUCTL | PF | Available (CTLSRC) |
| SCHUSR | PF | Available (SCSRC, staged _SUBPROGRAMS) |

### A.2 Programs

| Program | Availability |
|---|---|
| DAT508 | Available (staged _SUBPROGRAMS) |
| DAT507 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC893FM | Available (staged locally) |

### A.4 Printer Files

None.

### A.5 Summary

- 3 database files (1 not staged), 2 called programs (both available), 1 display file.
- No CLP wrapper; no authorisation program called.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC893.RPG | 124 | 01_SOURCE_FILE\STC893_YMS_Teacher_Token_Pay_Generate_Dt_Enq\STC893.RPG |
| STC893FM.DSPF | 83 | 01_SOURCE_FILE\STC893_YMS_Teacher_Token_Pay_Generate_Dt_Enq\STC893FM.DSPF |

Full text in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 1.0 | December 2026 | Initial analysis |
| 2.0 | December 2026 | Business View v2 document standard; md-only batch S401-S450 |

---

## Appendix D: Program Call Matrix

### D.1 STC893.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Screen date with century | _SUBPROGRAMS\DAT508.rpg |
| DAT507 | DMY <-> YMD conversion | _SUBPROGRAMS\DAT507.rpg |

---

*End of STC893 Complete Functional Specification -- Business View v2.0*