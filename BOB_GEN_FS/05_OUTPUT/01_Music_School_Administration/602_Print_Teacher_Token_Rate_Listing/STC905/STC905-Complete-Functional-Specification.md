# STC905 -- Print Teacher Token Rate Listing
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
S No: S602 (alternate entry documented: S415)

> **Provenance:** copied+adapted from the S415 set (415_Print_Teacher_Token_Rate_Listing); S-No metadata S415 -> S602; entry-point difference noted (S602 menu calls STC905 directly -- no CLP, no SBMPGM; S415 invokes STC905 via the SBMPGM batch-print driver -- same selection/report logic) per batch rule 10.2; key facts re-verified against the staged source; section 9A kept intact.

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

The Print Teacher Token Rate Listing module (STC905, S602) is a batch report program
("Printing of Teacher Token Incentive List", created 2/09/2026 by Janice Tay) that
prints the complete YMS Teacher Token Pay Rate table (STCTPX) as the "Teacher Token
Incentive Rate List". For S602 the menu calls STC905 directly (no CLP wrapper, no
SBMPGM driver); the same program is also submitted as a batch job via SBMPGM from
the Teacher Token Rate Maintenance module (STC904, S411) when the user presses Cmd05
under the S415 entry. The selection and report logic is identical on both entry
paths. The program
reads every record from the lowest key, converts stored dates to DD/MM/YYYY via
DAT507, writes one detail line per band (effective date, end date, description,
hours from/to, incentive rate %), re-issues the paginated header on page overflow, and
finishes with the "**** END OF REPORT ****" footer. There is no filtering, no
validation, and no interactive component.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC905.RPG | RPG OPM (batch) | 100 | 01_SOURCE_FILE\STC905_Print_New_Fee_Req_Payment_OS_List_YMS\STC905.RPG |
| STC905RP.PRTF | DDS printer file | 122 | 01_SOURCE_FILE\STC905_Print_New_Fee_Req_Payment_OS_List_YMS\STC905RP.PRTF |

No CLP, DSPF, JQ, or LF members are staged for this module. NOTE: the RPG declares
the printer file as STC905RPO while the staged PRTF member is named STC905RP -- see
Technical Observations and Known Gaps.

### 1.2 Scope

In scope: STC905 batch listing logic, report layout, header/footer handling, the
S602 direct menu entry, and the SBMPGM submission path (S415 entry, as observed from
the STC904 call site). Out of scope: SBMPGM internals (not staged, Available
(CTLSRC)); STC904 internals (module S411); STCTPX file definition (not staged).

---

## 2. Program Overview

### 2.1 STC905.RPG (primary program)

OPM RPG batch program. Files: MENUCTL (read), STCTPX (keyed read), STC905RPO
(PRINTER, device 01). The job's user id is read from SDS positions 254-263. Flow:
EXSR INIT (MENUCTL header + DATE10 date) -> SETON 01 / SETOF 10 -> EXSR PRTDTA
(full-table print with overflow checks) -> if overflow pending (N10) EXSR OVRFLW ->
WRITEFOOTER -> END (SETON LR / RETRN). Subroutines: INIT, OVRFLW, PRTDTA.

### 2.2 STC905RP.PRTF (printer file)

132-column (*N 132) SCS printer file, text 'Teacher Token Incentive List' (staged as
BIDEVPGM/STC905RP). Three record formats:

- **HEADER** -- 'STC905' at col 1, USERID, CTLCTR (REFFLD RMENUCTL/CTLCTR) centred,
  'Date:' + SCDATE (DD/MM/YYYY), 'Time:' + TIME, 'Page:' + PAGNBR, rule lines, and
  column headings: Effective Date / End Date / Description / From Hours / To Hours /
  Incentive Rate %.
- **DETAIL** -- WTPSDT (8S 0, DD/MM/YYYY) col 1, WTPEDT col 16, WTPDSC (60A) col 33,
  WTPFRH (5S 2, EDTCDE(3)) col 99, WTPTOH col 111, WTPRAT (5S 2, '   .  %') col 123.
- **FOOTER** -- '**** END OF REPORT ****' at col 55.

---

## 3. Functional Specification

### 3.1 INIT

1. Read USERID from SDS 254-263 (job user profile).
2. Open MENUCTL, chain key 1 (CTLCTR for the header), close.
3. CALL DATE10 -> SCDATE (run date with century, for the header's Date: field).

### 3.2 PRTDTA (print data)

SETLL STCTPX at *LOVAL; READ loop (indicator 55 = EOF). For each record: zero the
work fields; CALL DAT507 (YMD -> DMY) for STPSDT -> WTPSDT and STPEDT -> WTPEDT;
move STPFRH/STPTOH/STPRAT to WTPFRH/WTPTOH/WTPRAT; WTPDSC = STPDSC; EXSR OVRFLW
(page-overflow check); WRITEDETAIL; continue reading. No filtering, no parameters.

### 3.3 OVRFLW (page overflow)

If indicator 01 is on (first line of a new page / header needed): WRITEHEADER and
SETOF 01. The printer file's overflow mechanism keeps indicator 01 on at the top of
each new page.

### 3.4 Completion

After PRTDTA: if N10 (overflow pending -- i.e. the last read hit a page boundary),
EXSR OVRFLW (re-issue header) before WRITEFOOTER, so the footer is never orphaned on
a new page. Then END (SETON LR / RETRN).

---

## 4. Logical Application Structure

```
S602 menu "Print Teacher Token Rate Listing" (calls STC905 directly; no CLP wrapper)
  +-- STC905 (single OPM RPG batch program)
        +-- INIT        : SDS user id, MENUCTL header, DATE10 date
        +-- PRTDTA      : SETLL *LOVAL, READ loop, DAT507 conversions, WRITEDETAIL
        +-- OVRFLW      : WRITEHEADER when indicator 01 on
        +-- Completion  : conditional OVRFLW + WRITEFOOTER

Alternate S415 entry (same program, same logic):
  STC904 (Teacher Token Rate Maintenance, S411) Cmd05 -> SBMPGM (parameter 'STC905') -> STC905
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The S602 menu calls STC905 directly (the alternate S415 entry submits the same
program as a batch job via SBMPGM from the maintenance module). The job reads the
report header text and run date, then scans the entire rate table. Each band becomes one detail
line; a paginated header repeats on every page; the run ends with the
"**** END OF REPORT ****" footer (with a final header re-issue if a page break was
pending at end of data).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[S602 menu entry] --> C[Batch job STC905 starts]
    A2[STC904 Cmd05 S415 entry] --> B[CALL SBMPGM with STC905]
    B --> C
    C --> D[INIT: read MENUCTL header and DATE10 date]
    D --> E[Set page-start indicator and EXSR PRTDTA]
    E --> F[SETLL lowest key of STCTPX]
    F --> G[READ record loop until EOF]
    G --> H[Convert dates via DAT507 and move fields]
    H --> I{Page overflow indicator}
    I -->|on| J[WRITEHEADER new page]
    I -->|off| K[WRITEDETAIL]
    J --> K
    K --> G
    G -->|EOF| L{Overflow pending}
    L -->|yes| J
    L -->|no| M[WRITEFOOTER end of report]
    J --> M
    M --> N[End job]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Header needed | Indicator 01 on | WRITEHEADER, reset 01 |
| Record loop | Indicator 55 off | Process + print record; on = exit loop |
| End of data | N10 (overflow pending) | OVRFLW (header) before WRITEFOOTER |

---

## 7. State Transitions

Stateless batch job; no stored state and no state logic. Page state is managed
entirely by the printer file's overflow indicator (01).

---

## 8. Business Rules

(Embedded from STC905-Business-Rules-Wiki.md)

### BR-001: Batch-Type Program -- No Interactive Component; Two Documented Entry Paths

No display file; no operator interaction. For S602 the menu calls STC905 directly
(no CLP wrapper, no SBMPGM driver); for S415 it is submitted as a batch job via
SBMPGM (parameter 'STC905') from STC904 Cmd05. Same selection/report logic on both
paths.

### BR-002: Full-Table Print -- No Filtering

SETLL *LOVAL + READ to EOF; every band prints; no date/status/category filter and no
program parameters exist.

### BR-003: Report Header Carries Submitter, Date, Time, and Page

'STC905' + submitter user id (SDS 254-263) + centred system name (MENUCTL CTLCTR) +
title "Teacher Token Incentive Rate List" + run date (DATE10) + time + page number;
re-issued after each page overflow.

### BR-004: Detail Line Layout

Effective Date, End Date (both DD/MM/YYYY via DAT507), Description (60-char field),
From Hours, To Hours, Incentive Rate % (with % suffix), on a 132-column page.

### BR-005: Page Overflow Handling

Header re-written when the printer signals a new page (indicator 01); one final
header re-issue before the footer if an overflow is pending at end of data.

### BR-006: End-of-Report Footer

"**** END OF REPORT ****" centred at column 55 after the last record.

### BR-007: No Authorisation of Its Own

USERID is read only for the header; no SGM580/GETUSR call exists in the staged entry
point. The S602 direct menu entry and the S415 submission path (STC904 Cmd05 ->
SBMPGM) carry no authorisation check; control relies on the calling menu, IBM i
object authority, and any output-queue controls SBMPGM applies on the S415 path
(Unable to determine from source code -- SBMPGM not staged).

---

## 9. User Stories

(Embedded from STC905-User-Stories.md)

### Epic 1: On-Demand Listing

**US-001 | Print the full Teacher Token Incentive Rate List on demand**
As a school administration user I want a printed listing of the entire rate table.
Acceptance criteria: S602 menu selection calls STC905 directly (no CLP, no SBMPGM);
alternate S415 entry: Cmd05 on the STC904 browse screen submits the batch job via
SBMPGM ('STC905'); full scan on both paths; one detail line per band with all six
rate fields.

### Epic 2: Report Identity and Pagination

**US-002 | Identify who requested the print and when**
As a batch operations reviewer I want submitter/date/time/page on the header.
Acceptance criteria: header shows 'STC905', SDS user id, system name, title, Date,
Time, Page.

**US-003 | Receive paginated output with a clear end-of-report marker**
As a batch operations reviewer I want repeated headers and an end marker.
Acceptance criteria: header repeats on overflow; column headings repeat; footer
"**** END OF REPORT ****" terminates the listing.

---

## 9A. Embedded ERD (Business View)

(Embedded in full from STC905-ERD.md)

> **Module:** Print Teacher Token Rate Listing (S602 / STC905)
> **Entry paths:** S602 menu calls STC905 directly (no CLP, no SBMPGM); S415 entry via SBMPGM (parameter 'STC905')
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCTPX, MENUCTL; printer file STC905RPO (staged member STC905RP)

### 9A.1 Entity Overview

| Business Entity | Physical Object | Library | Key | Role in this module |
|---|---|---|---|---|
| Teacher Token Pay Rate band | STCTPX | SCSRC | Physical key: Unable to determine from source code (not staged) | Central -- full sequential scan, one detail line per record |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Report header centred name |
| Rate List Output | Printer file (declared STC905RPO; staged member STC905RP) | -- | n/a | HEADER / DETAIL / FOOTER formats, 132 columns |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_TOKEN_PAY_RATE {
        numeric EffectiveDate
        numeric EndDate
        numeric WorkingHoursFrom
        numeric WorkingHoursTo
        numeric TokenRatePercent
        string Description
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
    }
    RATE_LIST_OUTPUT {
        string ReportTitle
        string SubmitterUserId
        numeric RunDate
        numeric RunTime
        numeric PageNumber
        string EndMarker
    }
    TEACHER_TOKEN_PAY_RATE ||--o{ RATE_LIST_OUTPUT : "one detail line per band"
    SYSTEM_CONTROL ||--|| RATE_LIST_OUTPUT : "header text for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Teacher Token Pay Rate band (STCTPX)

Read-only data source; every record becomes one detail line. Definition NOT staged;
fields inferred from RPG usage. Full layout and physical key: Unable to determine from
source code.

| Business Field Name (report column) | Physical Field | Type | Notes |
|---|---|---|---|
| Effective Date | STPSDT | Numeric 8,0 | DD/MM/YYYY via DAT507 |
| End Date | STPEDT | Numeric 8,0 | Zero = open band |
| Description | STPDSC | Character 40 | 60-char print field |
| From Hours | STPFRH | Numeric 5,2 | EDTCDE(3) |
| To Hours | STPTOH | Numeric 5,2 | EDTCDE(3) |
| Incentive Rate % | STPRAT | Numeric 5,2 | '   .  %' edit word |

#### 9A.3.2 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | REFFLD into PRTF HEADER |
| Remaining fields | CTLNAM, CTLSHT, CTLSCR | -- | Not used |

#### 9A.3.3 Rate List Output (printer file HEADER / DETAIL / FOOTER)

132-column SCS layout. HEADER: 'STC905', USERID, CTLCTR, title, Date/Time/Page,
column headings. DETAIL: six rate fields. FOOTER: '**** END OF REPORT ****' at col 55.

### 9A.4 Relationship Descriptions

All relationships are batch-job data flows; no database constraints.

| ID | From | To | Objects | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Rate band | Rate List Output | STCTPX -> printer | One-to-many (per run) | Confirmed | One DETAIL line per band; full scan |
| R-002 | System Control | Rate List Output | MENUCTL -> printer | One-to-one (per run) | Confirmed | Header text + DATE10 date |
| R-003 | Job SDS | Rate List Output | SDS 254-263 -> HEADER | Value read | Confirmed | Submitter user id |

### 9A.5 Key Design Notes

- Full-scan report; no parameters, no filtering.
- Runtime date conversion via DAT507.
- Indicator 01 drives header repetition; final OVRFLW before footer when overflow
  pending at EOF.
- Band audit fields are NOT printed.
- Read-only.

### 9A.6 Known Gaps and Migration Notes

- Printer file name mismatch (STC905RPO vs STC905RP) -- recover the live object.
- STCTPX not staged.
- SBMPGM not staged; affects the S415 entry only -- the S602 menu entry calls STC905 directly.
- Zero end date rendering via DAT507 unconfirmed.

---

## 10. Validation Rules

| # | Field / Action | Rule | Error |
|---|---|---|---|
| -- | (none) | No data validation; every record read is printed as-is | n/a |

---

## 11. Business Objects

| Object | Type | Role |
|---|---|---|
| Teacher Token Pay Rate band | Database record (STCTPX) | The printed entity |
| Teacher Token Incentive Rate List | Report | The output document |
| Page header block | Report pattern | Identity + column headings per page |
| End-of-report footer | Report pattern | Completion marker |

---

## 12. Database Analysis

### 12.1 Teacher Token Pay Rate (STCTPX)

- Opened keyed for input; SETLL *LOVAL + sequential READ to EOF (indicator 55).
  No writes.
- Field layout: see 9A.3.1 (inferred; definition not staged).

### 12.2 System Control (MENUCTL)

Open, chain key 1, close at startup; CTLCTR used by the PRTF HEADER via REFFLD.
Read-only.

### 12.3 Printer File (STC905RPO / STC905RP)

Device 01, printer file; WRITEHEADER / WRITEDETAIL / WRITEFOOTER operations only.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_TOKEN_PAY_RATE {
        numeric EffectiveDate
        numeric EndDate
        numeric WorkingHoursFrom
        numeric WorkingHoursTo
        numeric TokenRatePercent
        string Description
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
    }
    RATE_LIST_OUTPUT {
        string ReportTitle
        string SubmitterUserId
        numeric RunDate
        numeric RunTime
        numeric PageNumber
        string EndMarker
    }
    TEACHER_TOKEN_PAY_RATE ||--o{ RATE_LIST_OUTPUT : "one detail line per band"
    SYSTEM_CONTROL ||--|| RATE_LIST_OUTPUT : "header text for"
```

---

## 13. Data Flow

1. S602 menu -> calls STC905 directly (no CLP, no SBMPGM). Alternate S415 entry:
   STC904 Cmd05 -> SBMPGM -> submits STC905 as a batch job.
2. SDS 254-263 -> USERID -> HEADER line.
3. MENUCTL -> CTLCTR -> HEADER (REFFLD); DATE10 -> SCDATE -> HEADER Date field.
4. STCTPX full scan -> DAT507 (YMD -> DMY) for dates -> work fields -> WRITEDETAIL.
5. Printer overflow indicator 01 -> OVRFLW -> WRITEHEADER repetition.
6. End of data -> conditional OVRFLW -> WRITEFOOTER.

---

## 14. User Interface Analysis

No user interface. The module is a batch job; output is the printed (spooled) report.

---

## 15. Reports

### Teacher Token Incentive Rate List

- 132-column page; header repeats per page.
- Detail: Effective Date | End Date | Description | From Hours | To Hours |
  Incentive Rate %.
- Footer: "**** END OF REPORT ****".
- No totals, no subtotals, no grouping -- a flat listing of the whole table.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose | Availability |
|---|---|---|---|---|
| S602 menu | STC905 | none | Direct entry -- no CLP, no SBMPGM | This module |
| STC904 Cmd05 (S415) | SBMPGM | 'STC905' | Batch submission (alternate entry) | Available (CTLSRC) |
| SBMPGM (S415) | STC905 | none | Submits this program (alternate entry) | This module |
| STC905 | DATE10 | SCDATE | Run date with century | Available (CTLSRC) |
| STC905 | DAT507 | dates, 'YMD' -> 'DMY' | Date conversion | Available (CTLSRC) |

### 16.2 Printer Files

| File | Formats | Purpose |
|---|---|---|
| STC905RPO (declared) / STC905RP (staged member) | HEADER, DETAIL, FOOTER | Report output |

---

## 17. Error Handling

None in-program. No error table, no message handling. Failures (authority, device)
surface only in the batch job log.

---

## 18. Security

- No authorisation logic in STC905; no SGM580/GETUSR call exists in the staged entry
  point.
- The S602 entry (menu calls STC905 directly, no CLP wrapper) has no
  application-level check; access is enforced by the calling menu and IBM i object
  authority.
- The S415 submission path (STC904 Cmd05 -> SBMPGM) also has no authorisation check;
  control additionally relies on any output-queue controls SBMPGM applies (Unable to
  determine from source code -- not staged).

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    S602[S602 menu direct call] --> STC905[STC905 batch listing]
    STC904[STC904 maintenance Cmd05 S415] --> SBMPGM[SBMPGM batch submit]
    SBMPGM --> STC905
    STC905 --> DATE10[DATE10 run date]
    STC905 --> DAT507[DAT507 date conversion]
```

| Level | Program | Role |
|---|---|---|
| 0 | S602 menu (direct entry); alternate: STC904 (interactive) Cmd05 (S415) | Triggers the report |
| 1 | SBMPGM | Batch submission utility (S415 entry only) |
| 2 | STC905 | This module |
| 3 | DATE10, DAT507 | Date utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC905R[STC905.RPG] --> PRTF[STC905RP.PRTF declared STC905RPO]
    STC905R --> PF1[STCTPX]
    STC905R --> PF2[MENUCTL]
    STC905R --> U1[DATE10 / DAT507]
    STC905R -. SDS .-> UID[Job user id 254-263]
```

---

## 21. Logical Architecture

Single-program OPM RPG batch architecture: one full scan, one detail line per record,
printer-file-driven pagination. No ILE, no SQL, no interactive component. The S602
menu calls the program directly (no CLP wrapper, no SBMPGM driver); the alternate
S415 entry submits it via SBMPGM from the maintenance module.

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

- 100-line OPM RPG batch program; three subroutines; a single READ loop. Trivial
  complexity.

### 23.2 Notable Patterns

- SDS 254-263 user-id read for report identity.
- Indicator-01 page-header pattern with a final OVRFLW guard before the footer
  (prevents an orphaned footer on a fresh page).
- DATE10 for the run date (contrast: interactive modules use DAT508 + DAT507).

### 23.3 Missing Documentation

- STCTPX definition not staged.
- SBMPGM not staged -- submission parameters (job queue, output queue) unknown
  (S415 entry only; the S602 menu entry does not use SBMPGM).
- Which printer object name is live (STC905RPO vs STC905RP) cannot be determined from
  source code.

### 23.4 Commented-out / removed code

- No commented-out code blocks (column 7 '-') were found in STC905.RPG.
- The staged folder name ("STC905_Print_New_Fee_Req_Payment_OS_List_YMS") does not
  match the program's own description ("Printing of Teacher Token Incentive List");
  the folder name appears inherited from a sibling template. Program content is
  authoritative. Re-confirmed at the S602 build: the folder holds the real
  STC905.RPG + STC905RP.PRTF (program ID 'STC905' in the RPG header; PRTF text
  'Teacher Token Incentive List').
- The PRTF carries Designer map markers (%%TS 20260902 TAYLH) and the CP metadata
  showing creation as BIDEVPGM/STC905RP.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability |
|---|---|---|
| STCTPX | PF (Teacher Token Pay Table) | Not found (not staged) |
| MENUCTL | PF | Available (CTLSRC) |

### A.2 Programs

| Program | Availability |
|---|---|
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| SBMPGM | Available (CTLSRC) -- submitter on the S415 entry only; the S602 menu entry does not use SBMPGM; not called by STC905 itself |

### A.3 Display Files

None.

### A.4 Printer Files

| File | Availability |
|---|---|
| STC905RP | Available (staged locally as PRTF; RPG declares STC905RPO -- name mismatch flagged) |

### A.5 Summary

- 2 database files (1 not staged), 2 called programs (both available), 0 display
  files, 1 printer file (name discrepancy flagged).
- No CLP of its own; the S602 menu entry calls STC905 directly; the S415 entry
  submits it via SBMPGM.
- No authorisation program called.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC905.RPG | 100 | 01_SOURCE_FILE\STC905_Print_New_Fee_Req_Payment_OS_List_YMS\STC905.RPG |
| STC905RP.PRTF | 122 | 01_SOURCE_FILE\STC905_Print_New_Fee_Req_Payment_OS_List_YMS\STC905RP.PRTF |

Full text in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 1.0 | December 2026 | Initial analysis |
| 2.0 | December 2026 | Business View v2 document standard; md-only batch S401-S450 |
| 2.1 | December 2026 | Copied+adapted from S415 set to S602 (md-only batch S601-S765): S-No metadata S415 -> S602; S602 direct menu entry documented (no CLP, no SBMPGM); S415 SBMPGM path retained as alternate entry; section 9A kept intact; key facts re-verified against the staged source |

---

## Appendix D: Program Call Matrix

### D.1 STC905.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Run date with century for the header | Not staged (Available, CTLSRC) |
| DAT507 | YMD -> DMY date conversion (per record) | Not staged (Available, CTLSRC) |

### D.2 Callers of STC905

| Caller | Mechanism | Where Staged |
|---|---|---|
| S602 menu (Print Teacher Token Rate Listing) | Calls STC905 directly (no CLP, no SBMPGM) | Menu and Programs - 16122026 SCH_Fritz.csv (S No 602 row) |
| STC904 (Cmd05, S415) | CALL 'SBMPGM' PARM 'STC905' | STC904_Teacher_Token_Rate_Maintenance\STC904.RPG |

---

*End of STC905 Complete Functional Specification -- Business View v2.0*