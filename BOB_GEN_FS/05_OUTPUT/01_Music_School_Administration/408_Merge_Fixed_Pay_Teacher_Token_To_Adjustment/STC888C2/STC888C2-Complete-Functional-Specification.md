# STC888C2 -- Merge Fixed Pay Tchr Token To Adj
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency Graph | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- Entity Relationship Diagram | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A and Section 12 |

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

Merge Fixed Pay Tchr Token To Adj (menu S No 408) is the fixed-pay variant of the
token-to-adjustment merge module. Its staged controller STC888C2.CLP is a line-for-line copy
of STC888CL.CLP with one change: &PYT VALUE('F') instead of VALUE('C'). It authenticates the
user via SGM580 under the SHARED program name 'STC888' (not 'STC888C2'), then calls the
shared RPG STC888 with GRP='YMS', PYT='F'. All downstream behaviour -- process-month
derivation, batch search/create, batch and token validation, and the Cmd07 dispatch to
STC889 -- is the shared STC888 behaviour documented in full under S407.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path | Role |
|---|---|---|---|---|
| STC888C2.CLP | CLP | 31 | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\ | Controller: SGM580 auth (PRGNM='STC888'), CALL STC888 PARM(GRP='YMS', PYT='F') |
| STC888.RPG | RPG OPM | 335 | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\ | Shared main program (documented in full under S407) |
| STC888FM.DSPF | DDS DSPF | ~80 | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\ | Shared screens SCRN1/SCRN2 |

> **Staging discrepancy (flagged):** the batch instructions (section 10.2) mark STC888C2 as
> "NOT STAGED". Local verification found STC888C2.CLP staged and compared it against
> STC888CL.CLP (Compare-Object): the only differences are the &PYT default value ('F' vs
> 'C'). This document relies on that evidence.

### 1.2 Scope

In scope: the STC888C2 controller, its parameter set, and the shared behaviour it invokes.
Out of scope (sources not staged): STC889 (the merge itself, including fixed-pay-specific
write behaviour), the STCTPH / STCTPD file layouts.

---

## 2. Program Overview

### 2.1 STC888C2.CLP (CL controller)

Identical to STC888CL except &PYT VALUE('F'). Declares &GRP='YMS', &MINLVL=1,
&PRGNM='STC888'; RTVUSRPRF; CALL SGM580 ('SCH', profile, MINLVL, INNBR, USRLVL, 'STC888',
CANCOD, STRNUM, SPELVL); silent end if CANCOD <> 'OK'; else CALL STC888 PARM(&GRP &PYT).

### 2.2 STC888 (shared RPG)

See the S407 Functional Specification, section 2.2, for the full program description. The
variant enters with WGRP='YMS', WPYT='F'; these values are forwarded to STC889 and used in
the shared RPG's group/pay-type validation branching.

### 2.3 STC888FM (shared display file)

SCRN1 (entry) and SCRN2 (new-batch confirmation window) -- identical to S407. Screen title
'Merge Tchr Token Payment To Adj B-'.

---

## 3. Functional Specification

### 3.1 Entry and Command Routing

Identical to S407 (Cmd01 return, Cmd03 batch search STC544, Cmd09 new batch STC543 type
'5' with SCRN2 confirmation, Enter/Cmd07 validation chain).

### 3.2 Process-Month Derivation

Identical to S407: PYYMM from the current month with next-month rollover when today >= PDAY
(SGMTRD); missing record -> ERR,9.

### 3.3 Validation Chain

Identical to S407: batch number present; batch exists, status 'N', current period, school
access (SGM527), Token Pay type '5'; token process month present and valid; token payment
header exists; unprocessed token summary line found (sets merge target SYM/EYM).

### 3.4 Dispatch to STC889

On Cmd07 with a clean validation: CALL STC889 with INUSR#, PYYMM, SYM, EYM, PBTH#,
WGRP='YMS', WPYT='F'. Fixed-pay-specific behaviour inside STC889: Unable to determine from
source code (not staged).

---

## 4. Logical Application Structure

```
STC888C2.CLP (CLP controller)
  +-- SGM580          auth gate (MINLVL 1, PRGNM 'STC888' -- shared name)
  +-- STC888          shared RPG OPM main program (PARM GRP='YMS', PYT='F')
        +-- STC544    batch search popup (Cmd03)
        +-- STC543    adjustment batch create (Cmd09, ADJTYP='5')
        +-- SGM527    school access authority check
        +-- STC889    token-to-adjustment merge (Cmd07)
```

---

## 5. Process Flow

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Merge Fixed Pay Tchr Token To Adj] --> B{SGM580 School User check, program name STC888, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Call shared RPG STC888 with GRP YMS and PYT F]
    D --> E[Startup: user number, processing day, process month derivation]
    E --> F[SCRN1: merge screen opens with process month shown]
    F --> G{User action on SCRN1}
    G -- Cmd01 Return --> H[Exit module]
    G -- Cmd03 Search Batch --> I[Open STC544, keep picked batch number] --> F
    G -- Cmd09 Create New Batch --> J[Call STC543 with adjustment type 5, SCRN2 confirmation] --> F
    G -- Enter or Cmd07 --> K[Batch and token validation chain, same as S407]
    K --> L{All checks passed and Cmd07?}
    L -- no --> F
    L -- yes --> M[Call STC889 with group YMS and pay type F] --> F
```

---

## 6. Decision Logic

Identical to the S407 decision table (see STC888-Complete-Functional-Specification.md
section 6), with one substitution at the dispatch row: the true branch calls STC889 with
WPYT='F'.

---

## 7. State Transitions

Identical to S407 (SCRN1 active, validating, SCRN2 confirmation, merge via STC889, ended).

---

## 8. Business Rules

(Condensed from STC888C2-Business-Rules-Wiki.md; full shared-rule detail is in
STC888-Business-Rules-Wiki.md, S407.)

### BR-001: School User Authentication Required (Under Shared Program Name)

SGM580 is called with MINLVL=1 and PRGNM='STC888' -- NOT 'STC888C2'. Access control is
identical for all three merge variants.
Source: STC888C2.CLP (&PRGNM VALUE('STC888')).

### BR-002: Pay-Type Parameter Distinguishes This Variant

&PYT='F' is the only controller-level difference from the base; it is passed to the shared
RPG as WPYT and forwarded to STC889.
Source: STC888C2.CLP (&PYT VALUE('F')).

### BR-003: All Downstream Behaviour Is the Shared STC888 Behaviour

Process-month derivation, batch search/create, batch validation (exists / 'N' / current
period / SGM527 / type '5'), token record checks, and the Cmd07 dispatch are identical to
S407.
Source: STC888C2.CLP calls PGM(STC888).

---

## 9. User Stories

(Condensed from STC888C2-User-Stories.md; full detail there.)

- **US-001:** Secure access (SGM580, shared PRGNM 'STC888'); silent exit on failure.
- **US-002:** Process month derived automatically from the school's processing day.
- **US-003:** Cmd03 batch search (STC544); Cmd09 new batch (STC543, type '5', SCRN2 window).
- **US-004:** Full validation, then Cmd07 dispatch to STC889 with 'YMS'/'F'; fixed-pay
  merge internals: Unable to determine from source code (not staged).
- **US-005:** Shared error message table (ERR,1-ERR,11, identical to S407).

---

## 9A. Embedded ERD (Business View)

(Full content of STC888C2-ERD.md -- not summarised.)

> **Module:** Merge Fixed Pay Tchr Token To Adj (STC888C2CL / shared RPG STC888)
> **Physical Files:** STCPRH, STCPRD, STCTPH, STCTPD, MENUPRF, SGMTRD (same as S407)

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Adjustment Batch Header | STCPRH | SCSRC | Batch Number + Store Number | The NEW batch receiving the merged fixed-pay token payments |
| Adjustment Detail | STCPRD | SCSRC | Batch + sequence (inferred) | Adjustment detail lines (merge writes happen in STC889) |
| Token Payment Header | STCTPH | SCSRC | School/Year/Month (inferred) | Proves a token payment run exists for the process month |
| Token Payment Detail | STCTPD | SCSRC | Batch/School/Sequence (inferred) | Scanned for the unprocessed summary line that identifies the merge target |
| Menu User Profile | MENUPRF | SCSRC | User (inferred) | Provides the internal user number (INUSR# = MENUSR) |
| Payroll Processing Day | SGMTRD | SCSRC | School/period key (inferred) | Provides PDAY for the process-month rollover |

### 9A.2 Entity Definitions

| Entity | Source of definition | Key fields used by this module |
|---|---|---|
| STCPRH | Staged (_SUBPROGRAMS\STCPRH.pf) | STPNUM, STRNUM (key); STPMTH, STPTYP, STPSTS (validation) |
| STCPRD | Staged (_SUBPROGRAMS\STCPRD.pf) | Detail lines of the batch |
| STCTPH | Not staged -- full layout: Unable to determine from source code. | School/year/month chain key (inferred) |
| STCTPD | Not staged -- full layout: Unable to determine from source code. | STDBTH=0, STDBSQ=0, STDETA<>0 summary line; school/year/month -> merge target |
| MENUPRF | Staged (_SUBPROGRAMS\MENUPRF.pf) | MENUSR -> INUSR# |
| SGMTRD | Staged (_SUBPROGRAMS\SGMTRD.pf) | PDAY |

### 9A.3 Relationship Descriptions

All application-enforced (no database-level constraints):

| ID | From | To | Type | Description |
|---|---|---|---|---|
| R-001 | Adjustment Detail | Adjustment Batch Header | Many-to-one | Detail lines belong to a header batch |
| R-002 | Token Payment Detail | Token Payment Header | Many-to-one | Detail lines belong to the run header |
| R-003 | Adjustment Batch Header | Token Payment Detail | n/a (merge target) | Batch period + token summary line identify the merge target; STC889 executes the merge |
| R-004 | Menu User Profile | Adjustment Batch Header | n/a (access check) | Resolved user number checked against the batch's school via SGM527 |
| R-005 | Payroll Processing Day | Process Month Decision | n/a (startup) | PDAY drives the current/next month decision |

### 9A.4 Key Design Notes

- The only variant difference is WPYT='F' forwarded to STC889; the data model is identical
  to S407.
- Merge writes happen in STC889, not here: Unable to determine from source code.

### 9A.5 ERD Diagram (fig4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER {
        numeric BatchNumber PK
        numeric StoreNumber PK
        numeric PayrollMonth
        numeric BatchAmount
        string TransactionType
        string TransactionStatus
    }
    ADJUSTMENT_DETAIL {
        numeric BatchNumber FK
        numeric StoreNumber FK
        numeric Sequence
        numeric Amount
    }
    TOKEN_PAYMENT_HEADER {
        numeric SchoolNumber
        numeric Year
        numeric Month
    }
    TOKEN_PAYMENT_DETAIL {
        numeric SchoolNumber
        numeric Sequence
        numeric Amount
        numeric PayMonth
    }
    MENU_USER_PROFILE {
        numeric InternalUserNumber
        string MenuUser
    }
    PAYROLL_PROCESSING_DAY {
        numeric ProcessingDay
    }
    ADJUSTMENT_DETAIL }o--|| ADJUSTMENT_BATCH_HEADER : "detail lines of batch"
    TOKEN_PAYMENT_DETAIL }o--|| TOKEN_PAYMENT_HEADER : "detail lines of run"
    ADJUSTMENT_BATCH_HEADER ||--o{ TOKEN_PAYMENT_DETAIL : "merge target identified by"
    MENU_USER_PROFILE ||--o{ ADJUSTMENT_BATCH_HEADER : "user checks access to"
```

---

## 10. Validation Rules

Identical to S407 (V-001 through V-011); see STC888-Business-Rules-Wiki.md section 6.

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Merge request | Screen transaction | Batch number + token process month, dispatched to STC889 with 'YMS'/'F' |
| Payroll process month (PYYMM) | Derived value | Current/next payroll period |
| Merge target (SYM/EYM) | Derived value | School/year/month of the unprocessed token summary line |
| Work status (WRSTS) | Derived flag | 'OK' gates the Cmd07 dispatch |

---

## 12. Database Analysis

Identical to S407 sections 12.1-12.6 (STCPRH, STCPRD staged; STCTPH, STCTPD not staged --
Unable to determine from source code for full layouts; MENUPRF, SGMTRD staged).

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER {
        numeric BatchNumber PK
        numeric StoreNumber PK
        numeric PayrollMonth
        string TransactionType
        string TransactionStatus
    }
    TOKEN_PAYMENT_HEADER {
        numeric SchoolNumber
        numeric Year
        numeric Month
    }
    TOKEN_PAYMENT_DETAIL {
        numeric SchoolNumber
        numeric Sequence
        numeric Amount
        numeric PayMonth
    }
    TOKEN_PAYMENT_DETAIL }o--|| TOKEN_PAYMENT_HEADER : "detail lines of run"
```

---

## 13. Data Flow

1. CLP: user profile -> SGM580 (PRGNM='STC888') -> STC888 PARM(GRP='YMS', PYT='F').
2. Startup: MENUPRF (INUSR#), SGMTRD (PDAY), PYYMM derivation.
3. SCRN1: PBTH#, ITMYM inputs; PYYMM derived output.
4. Validation: STCPRH, SGM527, STCTPH/STCTPD.
5. Dispatch: INUSR#, PYYMM, SYM, EYM, PBTH#, 'YMS', 'F' -> STC889 (output unknown).

---

## 14. User Interface Analysis

Identical to S407 (SCRN1 entry with PYYMM output, ITMYM and PBTH# inputs, ERROR field,
action keys Cmd01/Cmd03/Cmd07/Cmd09; SCRN2 confirmation window). Screen title 'Merge Tchr
Token Payment To Adj B-'.

---

## 15. Reports

No report is produced by this module. Printing behaviour, if any, belongs to STC889 or
STC544: Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls

| Caller | Callee | Parameters | Purpose |
|---|---|---|---|
| STC888C2.CLP | SGM580 | 'SCH', profile, MINLVL=1, INNBR, USRLVL, 'STC888', CANCOD, STRNUM, SPELVL | Auth gate (shared PRGNM) |
| STC888C2.CLP | STC888 | GRP='YMS', PYT='F' | Launch shared main program |
| STC888 (shared) | STC544 / STC543 / SGM527 / STC889 | see S407 section 16.1 | Search / create / authority / merge |

---

## 17. Error Handling

Identical to S407: shared ERR table (11 texts), red ERROR field on SCRN1, silent CLP-level
auth failure.

---

## 18. Security

| Layer | Mechanism |
|---|---|
| Module entry | SGM580, MINLVL=1, PRGNM='STC888' (shared across variants) |
| Batch access | SGM527 school access check per batch |
| State guards | 'N' status, current period, type '5' only |
| Writes | None in this module; merge writes happen in STC889 |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC888C2 controller, PYT F]
    CLP --> AUTH[SGM580 auth gate, shared PRGNM STC888]
    CLP --> MAIN[STC888 shared main program]
    MAIN --> SEARCH[STC544 batch search, Cmd03]
    MAIN --> CREATE[STC543 batch create type 5, Cmd09]
    MAIN --> ACC[SGM527 school authority]
    MAIN --> MERGE[STC889 token merge, Cmd07, PYT F]
```

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC888C2CLP[STC888C2 CLP, PYT F] --> SGM580[SGM580 auth, shared PRGNM]
    STC888C2CLP --> STC888RPG[STC888 shared RPG]
    STC888RPG --> STC888FM[STC888FM shared display file]
    STC888RPG --> FILES[(STCPRH, STCPRD, STCTPH, STCTPD, MENUPRF, SGMTRD)]
    STC888RPG --> PEERS[STC544, STC543, SGM527, STC889]
```

---

## 21. Logical Architecture

Same architecture as S407: CLP wrapper for authentication, shared RPG for logic, direct file
access, peer program calls. Three CLP entry points (STC888CL/C2/C3) share one RPG via
WGRP/WPYT parameters.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1_process_flow.jpg | Process Flow | Section 5.2 |
| fig2_component_graph.jpg | Component Dependency Graph | Section 20 |
| fig3_call_hierarchy.jpg | Call Hierarchy | Section 19 |
| fig4_erd.jpg | Entity Relationship Diagram | Section 9A.5 and Section 12 |

---

## 23. Technical Observations

### 23.1 Staging Discrepancy (Rule 10.2 Deviation)

The batch instructions state STC888C2 is NOT STAGED and its 4 docs must be written from the
STC888 sources plus the menu row only. Local verification contradicts this:
01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\STC888C2.CLP exists and, per
Compare-Object, differs from STC888CL.CLP only in the &PYT default ('F' vs 'C'). This
document set was written from that evidence; every behavioural claim traces to a staged
member. Items that remain unprovable are marked "Unable to determine from source code."

### 23.2 PRGNM Quirk

&PRGNM='STC888' in all three CLPs: the SGM580 access-level check cannot distinguish the
variants. Flagged for business review; documented as-is.

### 23.3 Missing Sources

STC889 (merge) and the STCTPH/STCTPD definitions are not staged. Whether a separate RPG
member named STC888C2 exists on the live system cannot be determined from source code -- the
staged CLP calls PGM(STC888).

### 23.4 Shared Documentation Cross-Reference

Full shared-behaviour detail: STC888-Complete-Functional-Specification.md (S407 folder
407_Merge_Comm_Pay_Teacher_Token_To_Adjustment).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Used For | Availability |
|---|---|---|---|
| STCPRH | PF | Batch header validation | Available (SCSRC; staged in _SUBPROGRAMS) |
| STCPRD | PF | Adjustment detail | Available (SCSRC; staged in _SUBPROGRAMS) |
| STCTPH | PF | Token payment header | Not found (definition not staged) |
| STCTPD | PF | Token payment detail | Not found (definition not staged) |
| MENUPRF | PF | User number resolution | Available (SCSRC; staged in _SUBPROGRAMS) |
| SGMTRD | PF | Payroll processing day | Available (SCSRC; staged in _SUBPROGRAMS) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| STC888C2 | CLP controller | Available (staged; contradicts instructions rule 10.2) |
| STC888 | Shared merge RPG | Available (staged) |
| SGM580 | School user auth (MINLVL 1, PRGNM 'STC888') | Available (SCSRC) |
| STC544 | Batch search (Cmd03) | Available (staged in _SUBPROGRAMS) |
| STC543 | Batch create (Cmd09) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access authority | Available (staged in _SUBPROGRAMS) |
| STC889 | Token-to-adjustment merge (Cmd07) | Not found |

### A.3 Display Files

| File | Records | Availability |
|---|---|---|
| STC888FM | SCRN1, SCRN2 | Available (staged) |

### A.4 Summary

- 6 database objects; 2 definitions not staged (STCTPH, STCTPD).
- 7 programs; 1 not found (STC889).
- STC888C2 marked Available despite the instructions' "NOT STAGED" -- see 23.1.

---

## Appendix B: Source Code Listing

| File | Staged Path |
|---|---|
| STC888C2.CLP | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\STC888C2.CLP |
| STC888.RPG | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\STC888.RPG |
| STC888FM.DSPF | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\STC888FM.DSPF |

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026 | Initial SGM534-based prompt standard |
| 2.0 | December 2026 | Business View v2: menu-name titles, BR/US embedding, embedded ERD (section 9A), mermaid-only diagrams |

---

## Appendix D: Program Call Matrix

### D.1 STC888C2.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate ('SCH', MINLVL 1, 'STC888') | Available (SCSRC) |
| STC888 | Launch shared main program with GRP='YMS', PYT='F' | Available (staged) |

---

*End of STC888C2 Functional Specification (Business View v2.0)*
*Prepared from staged sources: STC888C2.CLP, shared STC888.RPG, STC888FM.DSPF*
*Document standard: Business View v2 | December 2026*