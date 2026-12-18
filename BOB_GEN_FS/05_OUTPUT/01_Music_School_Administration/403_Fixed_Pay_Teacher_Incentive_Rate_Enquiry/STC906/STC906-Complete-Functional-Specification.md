# STC906 -- Fixed Pay Tchr Incentive Rate Enq
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | To be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | To be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | To be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 12.10 / 9A.5 |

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

The Fixed Pay Teacher Incentive Rate Enquiry module (STC906) is the read-only enquiry view
of the teacher incentive rate table (STCFIA -- the same file the maintenance module STC907
writes). It lists rate records in a subfile starting at a chosen (or automatically
detected first-active) Effective Month, shows each record's Effective/End months,
Description, LA hours band and Allowance %, and opens a detail overlay with the record's
full definition and last-updated audit trail.

The program serves two callers through one parameter set:
- **Enquiry mode ('I')** -- launched from the menu via STC906CL; only the 'I' detail
  selection is honoured.
- **Selection mode ('M')** -- launched from STC907 Cmd03; an 'X' selection returns the
  row's Effective Month and LA Hours From to the caller (by reference) and ends the
  program, letting the maintenance module load the picked record.

Notable findings: the subfile load is one-shot (every record from the start position to
end of file into a 15-row subfile -- no paging, overflow risk beyond 15 records); the CL
controller performs NO authentication; the staged RPG source ends after the first
error-table entry (apparent truncation); and the detail overlay mislabels the Allowance %
field as 'Token %' (copy-paste residue from the token-rate sibling module).

The program targets the OPM compilation environment on IBM i (AS/400) and uses classic
fixed-format RPG III with subfile processing. Created 10 Sep 2026 (Janice Tay) per the
program header.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC906CL.CLP | CL controller (parameter defaults + launch; no auth) | 01_SOURCE_FILE\STC906_Fixed_Pay_Tchr_Incentive_Rate_Enq\STC906CL.CLP |
| STC906.RPG | Main RPG program (253 lines staged) | 01_SOURCE_FILE\STC906_Fixed_Pay_Tchr_Incentive_Rate_Enq\STC906.RPG |
| STC906FM.dspf | Display file (SCRN1-SCRN4) | 01_SOURCE_FILE\STC906_Fixed_Pay_Tchr_Incentive_Rate_Enq\STC906FM.DSPF |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| SCHUSR.pf | School User layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |

### 1.2 Scope

**In scope:** everything done by STC906CL and STC906 with the staged sources: parameter
handling, the first-active-record start search, the subfile load, the start-month
validation, the 'I'/'X' selection handling, the detail overlay, and the mode-dependent
behaviour.

**Out of scope:** the maintenance module STC907 (documented as module S402) and the
shared utilities (DAT506/507/508, SGM525), which are called, not re-documented.

---

## 2. Program Overview

### 2.1 STC906CL -- CL Controller

Declares three parameters and calls the RPG:
- &TFFYM (*DEC 6,0, no VALUE -> zero) -- start Effective Month
- &TFFRH (*DEC 5,2, no VALUE -> zero) -- start Hours From
- &MTDEQ (*CHAR 1, VALUE 'I') -- mode

No RTVUSRPRF, no SGM580, no authority check of any kind.

### 2.2 STC906 -- Rate Enquiry RPG

A fixed-format OPM RPG program (253 lines staged; the staged copy ends inside the error
message table). Main characteristics:

- Opens the work-station display file STC906FM (with record-format RRN mapping for the
  subfile) and the database files MENUCTL (input, UC), SCHUSR (input, keyed), STCFIA
  (input, keyed). All database access is read-only.
- Accepts three parameters: JTFFYM (start Effective Month), JTFFRH (start Hours From),
  JMTDEQ ('M' = selection mode / 'I' = enquiry mode). The first two are also OUTPUT
  carriers for the selection-mode return.
- At startup: chains MENUCTL key 1 (open/close around the chain), gets the system date
  (DAT508 + DAT507 -> WSYSDT/WSYSYM), sets indicator 61 when mode = 'M', computes the
  start month (supplied, or the first active record, or the last record), and loads the
  subfile (EXSR NEWOPT).
- Main loop: EXFMT SCRN1 (with the SCRN3 overlay written first); routes Cmd01, validates
  the typed start month on every Enter, reloads on the CHANGE indicator, and scans the
  subfile for selections.
- Contains 2 subroutines: NEWOPT (reposition + reload), LDSFLE (load records to end of
  file), DSPDTL (detail overlay). (3 subroutines total; DSPDTL added by the 2026-09 change
  area marked '02096C'.)
- Error table: 5 elements declared; only ERR,1 ("Invalid date entered.") is visible in the
  staged source.

### 2.3 STC906FM -- Display File

Four record formats (24 rows x 80 columns), MSGLOC(24):

- **SCRN1** ('STC906', title "Fixed Pay Teacher Incentive Pay Rate Enq"): subfile control
  for SCRN2 (SFLSIZ 16, SFLPAG 15), CF01, CHANGE(02), OVERLAY. Input: 'Start at Effective
  Month' (row 3, col 28, 6-digit, 'YYYY/MM' edit). Column headers rows 5-6 ('Eff Month /
  End Month / Description / LA Hrs From / To / Allowance %').
- **SCRN2** (subfile record, row 7): SEL (1A, CHECK(ER), turquoise), Effective Month
  (green), End Month (green), Description (39A, yellow), LA Hrs From (white), LA Hrs To
  (white), Allowance % (green, ' .  %' edit), hidden ZTFFYM/ZTFTYM (the row's key
  carriers for pick/detail).
- **SCRN3** (overlay): ERROR message (row 22, blink+highlight), System Control footer
  (row 23), command line (row 24): 'Cmd 01 = Return' plus the mode-dependent selection
  hint -- 'Sel: I-Enq' (enquiry) or 'Sel: X-Sel Rec   I-Enq' (selection).
- **SCRN4** (detail overlay, 'STC906-2', CF01): Description (row 8), Effective Month
  (row 4, pink), End Month (row 6, blue), Working Hrs From (row 10), Working Hrs To
  (row 12, green), the allowance % field (row 14) -- LABELED 'Token %' (source quirk),
  Last Updated By number+name (row 17, blue), Last Updated Date/Time (row 18, blue).

---

## 3. Functional Specification

### 3.1 STC906CL -- Parameter Setup and Launch

The controller declares the three parameters (defaults: zero month, zero hours, mode 'I')
and calls STC906. No security check.

### 3.2 STC906 -- Startup and Start-Position Search

1. Open MENUCTL, chain key 1, close (screen text).
2. DAT508 -> system date with century; DAT507 (DMY->YMD) -> WSYSDT; WSYSYM = WSYSDT/100.
3. Indicator 61 ON when JMTDEQ = 'M' (selection mode).
4. Start month determination:
   - If JTFFYM <> 0 (caller supplied a month, or the user typed one): WTFFYM = JTFFYM.
   - Else: SETLL *LOVAL on STCFIA and READ forward. For each record, if End Month = 0 OR
     End Month >= WSYSYM, that record's Effective Month becomes WTFFYM and the search
     stops (ENDGET). Otherwise the record's months are remembered (XTFFYM/XTFTYM) and the
     scan continues. If the scan exhausts the file with no active record, WTFFYM takes
     the LAST record's Effective Month.
5. EXSR NEWOPT: SETLL STCFIA on WTFFYM, reset RRN/SAVRRN, write the subfile control
   record, clear the subfile indicators, EXSR LDSFLE.

### 3.3 STC906 -- LDSFLE (Subfile Load)

READ STCFIA sequentially from the current position; for each record until end-of-file:
copy the record into the subfile fields (hidden key carriers ZTFFYM/ZTFTYM from the
Effective/End months; display fields for hours band, rate, description), set the
records-present indicator 51 on the first row, increment RRN, and WRITESCRN2. After the
loop, SFSTRT = 1 and SAVRRN = RRN.

**No page-size cap exists** -- every record to end of file is written (see Section 23).

### 3.4 STC906 -- Main Loop (SCRN1)

| Key / Condition | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Return | SETON LR, RETRN (parameters keep whatever values they hold). |
| Enter with a typed Start month | Validate | Non-zero month: build date (month*100+01), convert YMD->DMY (DAT507), SGM525 validity check -> "Invalid date entered." (ERR,1) on failure; DAT506 year-range check -> range message on failure. Zero month: validation skipped. |
| CHANGE(02) | Reload | The start-month field changed -> EXSR NEWOPT, redisplay. |
| No subfile records (N51) | -- | Redisplay (nothing to select). |
| Sel = 'X' (mode 'M' only) | Pick record | JTFFYM = row's Effective Month, JTFFRH = row's LA Hours From; GOTO END (RETRN) -- the caller sees the picked key by reference. |
| Sel = 'I' | Detail | EXSR DSPDTL (detail overlay); clear the SEL character; UPDAT the row; redisplay. |
| Sel = any other non-blank | Clear | Silently blank the SEL character and UPDAT the row. |

### 3.5 STC906 -- DSPDTL (Detail Overlay)

Build the chain key from the row's hidden fields (Effective Month + End Month + LA Hours
From) and CHAIN STCFIA. If found: copy the record to the detail fields (months,
description, hours band, rate, updated date converted YMD->DMY via DAT507, updated-by
number), chain SCHUSR on the updated-by number for the name (missing user -> blank name),
and EXFMT SCRN4. Cmd01 on SCRN4 returns to the main loop. If the chain fails (record
gone), the subroutine ends silently -- no message.

---

## 4. Logical Application Structure

```
STC906CL (CL controller -- no auth)
 |-- STC906            Main program (mode 'I' from CL, mode 'M' from STC907 Cmd03)
      |-- SCRN1/2      Subfile listing of rate records (one-shot load, 15 rows)
      |    |-- Cmd01   Return
      |    |-- Enter   Validate start month; CHANGE(02) -> reload
      |    |-- Sel 'I' Detail overlay (DSPDTL)
      |    |-- Sel 'X' Pick (mode 'M' only) -> return key to caller, end
      |-- SCRN3        Overlay: error line, footer, command line with mode hint
      |-- SCRN4        Detail overlay: full record + audit trail
      |-- Rate data (read-only)
      |    |-- STCFIA  sequential READ (load) + keyed CHAIN (detail)
      |-- Reference data
      |    |-- MENUCTL screen text
      |    |-- SCHUSR  updater name
      |-- Utilities
           |-- DAT506, DAT507, DAT508, SGM525
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The controller (menu, mode 'I') or STC907 Cmd03 (mode 'M') starts the program.
2. With no supplied month, the program finds the first ACTIVE rate record (open-ended or
   End Month >= current month), else the last record.
3. The subfile loads every record from the start position to end of file.
4. The user views details ('I'), picks a record ('X', selection mode), re-points the start
   month, or returns.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A1[Menu calls STC906CL, no auth, mode I] --> B[STC906 startup]
    A2[STC907 Cmd03 calls STC906 mode M with key pointers] --> B
    B --> C{Start month supplied non-zero?}
    C -- yes --> D[Use supplied month]
    C -- no --> E[Scan file for first active record, End Month zero or at or after system month]
    E --> F{Active record found?}
    F -- yes --> G[Start at that record, Effective Month]
    F -- no --> H[Start at last record, Effective Month]
    D --> I[NEWOPT: SETLL at start month, load subfile to end of file]
    G --> I
    H --> I
    I --> J[SCRN1 subfile display, Sel column, mode-dependent hint]
    J --> K{User action}
    K -- Cmd01 Return --> L[RETRN to caller or menu]
    K -- Enter, month changed --> M{Month valid date and year range?}
    M -- no --> N[Error: Invalid date entered or range message] --> J
    M -- yes --> I
    K -- Sel I --> O[CHAIN rate file on row key, Effective, End, Hours From]
    O --> P{Record found?}
    P -- yes --> Q[SCRN4 detail overlay with audit trail, Cmd01 closes] --> J
    P -- no --> R[Silent no-op, selection cleared] --> J
    K -- Sel X --> S{Mode is M?}
    S -- no --> R
    S -- yes --> T[Return row key by reference, end program]
    K -- other Sel char --> R
```

---

## 6. Decision Logic

### 6.1 Start-Position Search

The first record whose End Month = 0 or End Month >= current system month wins. The scan
remembers the last-seen record's months so that an exhausted scan can fall back to the
file's last record.

### 6.2 Mode Gate on Selection

The 'X' handler requires BOTH Sel = 'X' AND JMTDEQ = 'M'. In enquiry mode the character
falls through to the generic non-blank clear. The command-line hint (SCRN3) is chosen by
the same indicator 61.

### 6.3 Selection Return Contract

OPM parameters are passed by reference: writing JTFFYM/JTFFRH before RETRN returns the
picked key to the caller. STC907 tests the returned month for zero to distinguish pick
from cancel.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Listing displayed | Subfile loaded from a start month | Startup; NEWOPT after a changed month | Cmd01 / Sel action |
| Detail overlay | SCRN4 shown for a row | Sel 'I' with a chainable record | Cmd01 on SCRN4 |
| Picked and returned | Key returned to caller | Sel 'X' in mode 'M' | Program end (RETRN) |
| Program ended | Return to menu or caller | Cmd01; Sel 'X' | -- |

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: No Authentication in the Controller

STC906CL performs no security check; protection relies on the calling menu and IBM i
object authority.

Source: STC906CL.CLP lines 4-10.

### BR-002: Default Start Position Is the First Active Rate Record

With a zero start month, the program scans for the first record with End Month = 0 or
End Month >= current system month; if none is active it starts at the last record.

Source: STC906.RPG lines 49-65.

### BR-003: The Subfile Lists Every Rate Record from the Start Position to End of File

The load reads to end-of-file with no page cap; the subfile holds 15 data rows (SFLSIZ
16/SFLPAG 15). Overflow beyond 15 records is a runtime risk; there is no roll paging.

Source: STC906.RPG LDSFLE lines 182-211; STC906FM.DSPF lines 34-35.

### BR-004: Start Month Input Is Validated on Every Entry

Non-zero months must pass the SGM525 date-validity check (ERR,1 "Invalid date entered.")
and the DAT506 year-range check; zero skips validation.

Source: STC906.RPG lines 81-113.

### BR-005: Selection Column Behaviour Depends on Mode

'I' opens the detail in both modes; 'X' picks only in mode 'M' (returns the key and ends);
other characters are silently cleared. The hint line reflects the mode.

Source: STC906.RPG lines 135-153, 44-47; STC906FM.DSPF lines 90-91.

### BR-006: Detail View Shows the Record with Its Audit Trail

The row key (Effective Month + End Month + LA Hours From) chains STCFIA; the detail shows
the full record, the updated date converted via DAT507, and the updater name via SCHUSR
(missing user -> blank). Not found: silent no-op.

Source: STC906.RPG DSPDTL lines 215-250.

### BR-007: The Rate File Is Read-Only Here

STCFIA is opened INPUT-ONLY; no writes occur in this program.

Source: STC906.RPG line 13.

### BR-008: Selection Mode Returns the Picked Key to the Caller

The 'X' pick writes the row's Effective Month and LA Hours From into the parameter fields
and returns; the caller reads them by reference. Cancel leaves the caller's zero pointers
intact.

Source: STC906.RPG lines 135-140, 160-162.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Open the Rate Enquiry

**As a** payroll administrator or auditor, **I want to** open the enquiry from the menu,
**so that** I can review the rate table. P0.

**Acceptance Criteria:** the controller calls the program with mode 'I' and no security
check; with a zero start month the listing opens at the first active rate record (else the
last record); rows show Sel, months, description, hours band and allowance %.

**Business Rules Covered:** BR-001, BR-002, BR-003

### US-002 | Browse Rate Records from a Chosen Start Month

**As a** payroll administrator, **I want to** start the listing at any month, **so that**
I can see period rates. P0.

**Acceptance Criteria:** a typed month is validated (valid date, year range) before
reload; zero reloads from the file start; more than 15 records from the start position is
a known overflow risk.

**Business Rules Covered:** BR-003, BR-004

### US-003 | View the Full Detail and Audit Trail of a Rate Record

**As a** payroll administrator or auditor, **I want to** see a record's definition and
last-updated audit, **so that** I can verify what the system applies and when it changed.
P0.

**Acceptance Criteria:** Sel 'I' chains the row key and opens the detail overlay (months,
description, hours band, allowance %, Last Updated By number+name, date/time); a vanished
record silently does nothing; Cmd01 closes.

**Business Rules Covered:** BR-006, BR-007

### US-004 | Pick a Record for the Maintenance Module

**As a** payroll administrator inside STC907, **I want to** search and pick a rate record,
**so that** the maintenance screen opens on it. P1.

**Acceptance Criteria:** in mode 'M' the hint shows 'Sel: X-Sel Rec I-Enq'; Sel 'X'
returns the row's Effective Month and LA Hours From and ends the program; Cmd01 cancels;
in enquiry mode 'X' is inert.

**Business Rules Covered:** BR-005, BR-008

### US-005 | Re-point the Enquiry at a Different Start Month

**As a** payroll administrator, **I want to** re-point the listing without leaving, **so
that** I can compare periods. P1.

**Acceptance Criteria:** changing the Start month field triggers the change indicator and
a full reload.

**Business Rules Covered:** BR-004

---

## 9A. Embedded ERD (Business View)

> **Module:** Fixed Pay Tchr Incentive Rate Enq (STC906CL / STC906)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCFIA, MENUCTL, SCHUSR
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

Three database files are accessed by the STC906 module, all READ-ONLY. The central entity
is the **Fixed Pay Teacher Incentive Allowance** record (STCFIA) -- the same rate table
the maintenance module STC907 writes. The other two files are reference data: screen text
and updater-name resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Incentive Rate Record | STCFIA | SCSRC | Effective Month + End Month + LA Hours From (inferred) | Central -- read by chain (detail view) and sequentially (subfile load); never written here |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves the Last Updated By number to a name |

### 9A.2 Entity Definitions

**IMPORTANT:** the STCFIA physical file definition is NOT staged anywhere in
01_SOURCE_FILE. The field list below is INFERRED from RPG field names and usage in
STC906.RPG (corroborated by the maintenance module STC907's usage).

#### 9A.2.1 Incentive Rate Record (STCFIA)

One record per incentive rate band. Read-only here: sequential READ for the subfile load
and keyed CHAIN for the detail overlay.

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Effective Month | STFFYM | Numeric 6,0 (YYYYMM) | Key 1 (inferred) | Start month; SETLL leading position |
| End Month | STFTYM | Numeric 6,0 (YYYYMM) | Key 2 (inferred) | 0 = open-ended; drives the active-record test |
| LA Hours From | STFFRH | Numeric (5,2 area) | Key 3 (inferred) | Band lower bound; returned on an 'X' pick |
| LA Hours To | STFTOH | Numeric (5,2 area) | -- | Band upper bound |
| Allowance Percent | STFRAT | Numeric (5,2 area) | -- | The incentive rate % |
| Description | STFDSC | Character 40 (39 displayed) | -- | Rate description |
| Updated By | STFAUI | Numeric 5,0 | -- | Chained against SCHUSR for the name |
| Updated Time | STFAUT | Numeric 6,0 | -- | Displayed as HH:MM:SS |
| Updated Date | STFAUD | Numeric 8,0 | -- | Displayed as DD/MM/YYYY via DAT507 |

#### 9A.2.2 System Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line |

#### 9A.2.3 School User Master (SCHUSR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Matches the Updated By field |
| User Name | SCHNAM | Character 30 | -- | Updater name; missing user leaves it blank |
| (Password and audit fields) | SCHPAS, SCHCDT... | mixed | -- | Not used by STC906 |

### 9A.3 Relationship Descriptions

All relationships are **application-enforced only**. There are no database-level foreign
key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Incentive Rate Record | School User Master | STCFIA -> SCHUSR | Many-to-one, read-only | Confirmed | Updated By number resolves to the displayed name. |
| R-002 | Incentive Rate Record | Incentive Rate Record | STCFIA -> STCFIA | Sequence window | Confirmed | The subfile lists every record from the start position to end of file. |
| R-003 | Incentive Rate Record | System Control | STCFIA -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text. |
| R-004 | Incentive Rate Record | Calling Program (STC907) | STCFIA row -> return parameters | n/a (selection) | Confirmed | An 'X' pick returns the row's Effective Month and LA Hours From by reference. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | STCFIA opened IF; no writes. |
| Dual access path | Sequential READ (load) + keyed CHAIN (detail). |
| Active-record test | End Month = 0 or >= current system month; default start = first active, else last record. |
| Mode-driven selection | Indicator 61 (mode 'M') enables 'X' and changes the hint. |
| One-shot subfile load | No paging; 15-row subfile (overflow risk). |

### 9A.5 Figure 4 -- ERD

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_RATE_RECORD {
        numeric EffectiveMonth PK
        numeric EndMonth PK
        numeric LAHoursFrom PK
        numeric LAHoursTo
        numeric AllowancePercent
        string Description
        numeric UpdatedBy
        numeric UpdatedTime
        numeric UpdatedDate
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHOOL_USER_MASTER {
        numeric UserNumber PK
        string UserName
    }
    INCENTIVE_RATE_RECORD }o--|| SCHOOL_USER_MASTER : "last updated by"
    SYSTEM_CONTROL ||--o{ INCENTIVE_RATE_RECORD : "screen header for"
```

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | Start at Effective Month (non-zero) | Valid calendar date (SGM525) | "Invalid date entered." |
| V-002 | Start at Effective Month (non-zero) | Year range (DAT506) | DAT506 dynamic message |
| V-003 | Start month = 0 | Validation skipped | -- |
| V-004 | Sel 'X' | Mode must be 'M' | Ignored and cleared |
| V-005 | Sel 'I' | Row key must chain | Silent no-op |
| V-006 | Other Sel characters | -- | Silently cleared |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Start Position | The Effective Month the listing starts at. | Computed at startup; recomputed on month change. |
| Subfile Listing | The loaded rate rows with hidden key carriers. | Rebuilt by NEWOPT/LDSFLE on every reload. |
| Selection | The typed character ('I'/'X'/other) per row. | Per Enter pass. |
| Picked Key | The returned Effective Month + Hours From. | Written at the 'X' pick; consumed by the caller. |
| Detail View | The SCRN4 display of one record + audit. | Built per 'I' selection. |

---

## 12. Database Analysis

### 12.1 STCFIA -- Fixed Pay Teacher Incentive Allowance

Opened INPUT-ONLY, keyed. Two access paths: sequential READ from a SETLL position (the
subfile load) and keyed CHAIN (the detail overlay, key Effective Month + End Month + LA
Hours From). Layout NOT staged; fields inferred from usage (see 9A.2.1).

### 12.2 MENUCTL -- System Control

Opened, chained key 1, closed -- screen text only.

### 12.3 SCHUSR -- School User Master

Opened input, keyed; chained on the Updated By number for the name.

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_RATE_RECORD {
        numeric EffectiveMonth PK
        numeric EndMonth PK
        numeric LAHoursFrom PK
        numeric LAHoursTo
        numeric AllowancePercent
        string Description
        numeric UpdatedBy
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHOOL_USER_MASTER {
        numeric UserNumber PK
        string UserName
    }
    INCENTIVE_RATE_RECORD }o--|| SCHOOL_USER_MASTER : "last updated by"
    SYSTEM_CONTROL ||--o{ INCENTIVE_RATE_RECORD : "screen header for"
```

---

## 13. Data Flow

```
STC906CL (mode 'I')  --or--  STC907 Cmd03 (mode 'M', key pointers)
  |
  v
STC906 startup
  |-- read: MENUCTL   (screen text)
  |-- call: DAT508 / DAT507  (system date, current YYYYMM)
  |-- scan: STCFIA    (first active record search, or last record fallback)
  v
Subfile load (LDSFLE)
  |-- read: STCFIA    (sequential, start position to end of file)
  v
SCRN1 display
  |-- validate: DAT507 / SGM525 / DAT506  (typed start month)
  |-- Sel 'I' --> DSPDTL
  |     |-- chain: STCFIA  (row key)
  |     |-- call:  DAT507  (updated date)
  |     |-- read:  SCHUSR  (updater name)
  |     v
  |   SCRN4 detail overlay
  |-- Sel 'X' (mode M) --> return key by reference --> END
```

No data is written anywhere by this module.

---

## 14. User Interface Analysis

### 14.1 SCRN1/SCRN2 -- Subfile Listing (STC906FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,20 | Centred system name | Output (System Control) | System branding |
| 2,20 | Title "Fixed Pay Teacher Incentive Pay Rate Enquiry" | Text | Screen purpose |
| 3,28 | Start at Effective Month | Input, 6-digit 'YYYY/MM' | Listing start position |
| 5-6 | Column headers | Text | Eff Month / End Month / Description / LA Hrs From / To / Allowance % |
| 7 (rows) | Sel (turquoise, CHECK(ER)) | Input | Selection character |
| 7 (rows) | Effective Month, End Month (green), Description (39A yellow), Hrs From/To (white), Allowance % (green) | Output | Rate record display |
| (hidden) | ZTFFYM, ZTFTYM | Hidden | Row key carriers for pick/detail |

### 14.2 SCRN3 -- Overlay

| Position | Item | Business meaning |
|---|---|---|
| 22,10 | Error message (blink+highlight) | Validation failure text |
| 23,2 | System Control footer | Standard footer |
| 24,2 | 'Cmd 01 = Return' | Exit |
| 24,26 / 24,38 | 'Sel: I-Enq' (enquiry) / 'Sel: X-Sel Rec I-Enq' (selection) | Mode-dependent hint |

### 14.3 SCRN4 -- Detail Overlay ('STC906-2')

| Position | Item | Business meaning |
|---|---|---|
| 4,29 | Effective Month (pink) | Rate start month |
| 6,29 | End Month (blue) | Rate end month |
| 8,29 | Description (40A, turquoise) | Rate description |
| 10,29 | Working Hrs From | Band lower bound |
| 12,29 | Working Hrs To (green) | Band upper bound |
| 14,29 | Allowance % field -- LABELLED 'Token %' (source quirk) | The incentive rate |
| 17 | Last Updated By (number + name, blue) | Audit |
| 18 | Last Updated Date / Time (blue) | Audit |

---

## 15. Reports

No reports are produced by this module.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| DAT508 | STC906 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | STC906 | Date format conversion (YMD<->DMY) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| SGM525 | STC906 | Date validity check | Available (staged in _SUBPROGRAMS) |
| DAT506 | STC906 | Year-range check with message | Available (staged in _SUBPROGRAMS) |

### 16.2 Programs That Call This Module

| Program | Mode | Purpose |
|---|---|---|
| STC906CL | 'I' | Menu entry point |
| STC907 (Cmd03) | 'M' | Search/pick delegate (module S402) |

### 16.3 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| STC906FM | SCRN1, SCRN2, SCRN3, SCRN4 | Subfile control; subfile rows; overlay (error/command); detail overlay |

---

## 17. Error Handling

The program declares a 5-element compile-time error table, but the staged source ends
after the first entry (apparent truncation -- see Section 23). Visible handling:

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Invalid date entered." | Start month fails SGM525 |
| (DAT506) | Dynamic range message written to the ERROR field | Start month outside the year range |

All other failure paths are silent (selection cleared; detail chain not-found ignored).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | NONE -- the CL performs no check; menu visibility + IBM i object authority only |
| Mode control | Selection mode ('M') is reachable only via the internal call from STC907; the CL always passes 'I' |
| Write authority | None -- all files opened read-only |
| Selection return | By-reference parameter write; the caller must trust the returned key |
| Failure behaviour | Validation errors on screen; all other failures silent |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC906CL, no auth]
    STC907[STC907 Cmd03, module S402] --> MAIN[STC906 main program]
    CLP --> MAIN
    MAIN --> DAT508[DAT508 current date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN --> SGM525[SGM525 date validity]
    MAIN --> DAT506[DAT506 year range]
    MAIN -->|read| STCFIA[(STCFIA rate table, read-only)]
    MAIN -->|read| MENUCTL[(MENUCTL system control)]
    MAIN -->|read| SCHUSR[(SCHUSR school users)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu / STC907 Cmd03 | 0 |
| 1 | STC906CL (menu route only) | 1 |
| 2 | STC906 | 2 |
| 3 | DAT506, DAT507, DAT508, SGM525 | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[STC906FM screen file] --> RPG[STC906]
    CLP[STC906CL] --> RPG
    RPG --> STCFIA[STCFIA rate table]
    RPG --> MENUCTL[MENUCTL]
    RPG --> SCHUSR[SCHUSR]
    RPG --> UTILS[DAT506, DAT507, DAT508, SGM525]
```

All dependencies are available in staging except the STCFIA physical layout (Not found --
inferred from usage).

---

## 21. Logical Architecture

- **Compilation model:** OPM, fixed-format RPG III. Simple-name references, no library
  qualification.
- **Screen processing:** work-station display file with subfile (SCRN1/SCRN2), overlay
  records (SCRN3), and a detail overlay (SCRN4); CHANGE(02) drives reloads.
- **Data access:** sequential READ (load) + keyed CHAIN (detail); read-only.
- **Error model:** screen-level message table; mostly silent failure paths.
- **Sharing:** date utilities (DAT506/507/508), date validity (SGM525), and the rate table
  (with STC907) are shared across the application.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including mode branching |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from both entry routes |
| 4 | diagrams/fig4_erd.jpg | 12.4 / 9A.5 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Low-to-moderate: one main loop, three subroutines, no writes. The subtle parts are the
  start-position search (first-active vs last-record fallback) and the by-reference
  selection return.

### 23.2 Notable Patterns

- Standard subfile enquiry pattern (NEWOPT/LDSFLE) -- but WITHOUT the page-cap and roll
  handling used by the sibling enquiries STC873/STC875 (those cap at SFLPAG via a record
  counter and honour roll keys). This program loads to end of file unconditionally.
- Mode parameter doubling as an output channel (by-reference return of the picked key).
- Best-effort reference resolution (missing SCHUSR user leaves the name blank).

### 23.3 Missing Documentation

- STCFIA physical layout not staged (shared inference with STC907).
- The menu option number for this module was not confirmed from source code.

### 23.4 Commented-out / Removed Code and Quirks

- **Subfile overflow risk (LDSFLE, lines 182-211):** the load loop has no record counter
  against SFLPAG (15). With more than 15 records from the start position, WRITESCRN2
  exceeds the subfile capacity (SFLSIZ 16) -- a runtime error. No roll-key paging exists
  to mitigate. THE MOST SIGNIFICANT FINDING for this module.
- **Truncated staged source:** STC906.RPG ends at line 253, immediately after error-table
  entry 01 ("Invalid date entered."). The table declares 5 entries; entries 2-5 are not
  in the staged copy. The live member may contain additional messages.
- **Sequence-area residue:** lines 142-147 and 215-250 carry '02096C' markers in the
  sequence area and '|' characters in column 6 area. Per fixed-format rules the sequence
  area is ignored by the compiler and '|' lines execute (the DSPDTL subroutine body is
  written on '|' lines and IS active code). Documented behaviour reflects the active
  statements.
- **DSPF label quirks:** SCRN4 line 127 labels the Allowance % field (QTFRAT) 'Token %'
  -- copy-paste residue from the token-rate sibling family (STC904/STC905 area); SCRN4
  lines 133 and 138 both read 'Working Hrs From:' (the second sits above the Hours To
  field, while a correct 'Working Hrs To..:' label exists at row 12 col 11 via line
  140). Cosmetic only.
- **MENUCTL open/close around a single chain:** the file is opened, chained and closed
  immediately (lines 25-27) -- a pattern that avoids keeping the file allocated; harmless.
- **No error when the detail chain fails:** DSPDTL silently ends when the record cannot be
  chained (record deleted between load and selection).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| STCFIA | Read (IF, keyed + sequential) | **Not found** (layout not staged; program runs against the live file) | Rate table; fields inferred from RPG usage |
| MENUCTL | Read | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |
| SCHUSR | Read (IF, keyed) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| STC906 | This module | This module |
| STC906CL | CL controller | Available (staged with the module) |
| DAT506 | Year-range check | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date conversion | Available (CTLSRC, staged in _SUBPROGRAMS) |
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date validity check | Available (staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC906FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in STC906) | -- |

### A.5 Summary

3 database files (2 available; STCFIA layout NOT staged). 5 called programs (all
available). 1 display file (staged). No printer files. No authentication anywhere.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| STC906CL.CLP | 12 | 01_SOURCE_FILE\STC906_Fixed_Pay_Tchr_Incentive_Rate_Enq\STC906CL.CLP |
| STC906.RPG | 253 (appears truncated) | 01_SOURCE_FILE\STC906_Fixed_Pay_Tchr_Incentive_Rate_Enq\STC906.RPG |
| STC906FM.dspf | 154 | 01_SOURCE_FILE\STC906_Fixed_Pay_Tchr_Incentive_Rate_Enq\STC906FM.DSPF |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| SCHUSR.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 STC906CL (1 called program)

| CALL target | Purpose | Where staged |
|---|---|---|
| STC906 | Main program (parms: start YM, start hours, mode 'I') | This module |

### D.2 STC906 (4 active external calls)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DAT508 | Current date with century | 31 | Available (_SUBPROGRAMS) |
| DAT507 | Date conversion | 35 (startup), 87 (month validation), 236 (detail audit date) | Available (_SUBPROGRAMS) |
| SGM525 | Date validity | 95 | Available (_SUBPROGRAMS) |
| DAT506 | Year range | 105 | Available (_SUBPROGRAMS) |

### D.3 Summary Statistics

- Total CALL sites in STC906: 4 active (DAT507 called 3 times).
- Total database files opened: 3 (all read-only).
- Total subroutines: 3 (NEWOPT, LDSFLE, DSPDTL).
- Error messages visible: 1 of 5 declared (staged source truncated after entry 1).
- Called by: STC906CL (mode 'I'), STC907 Cmd03 (mode 'M').

---

*End of STC906 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: STC906CL.CLP, STC906.RPG, STC906FM.DSPF plus staged reference layouts*
*Document standard: Business View v2 | December 2026*