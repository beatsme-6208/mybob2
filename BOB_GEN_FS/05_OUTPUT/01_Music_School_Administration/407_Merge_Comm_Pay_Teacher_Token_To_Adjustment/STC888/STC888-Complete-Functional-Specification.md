# STC888 -- Merge Comm Pay Tchr Token To Adj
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

The Merge Comm Pay Tchr Token To Adj module (STC888CL/STC888, menu S No 407) lets an
authorised user merge Token Pay payment records into a Teacher Adjustment batch for the
current payroll period. The module derives the payroll process month from the school's
payroll processing day, validates a NEW adjustment batch (existence, status 'N', period,
school access, Token Pay type), locates unprocessed token payment records for the process
month, and on Cmd07 calls the merge program STC889 with the batch, target school/year/month
and the group/pay-type parameters ('YMS'/'C'). STC888 is a shared RPG also used by the
fixed-pay (STC888C2) and Lic/Sat (STC888C3) variants via different parameters.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path | Role |
|---|---|---|---|---|
| STC888CL.CLP | CLP | 31 | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\ | Controller: SGM580 auth, CALL STC888 PARM(GRP='YMS', PYT='C') |
| STC888.RPG | RPG OPM | 335 | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\ | Main program: process-month derivation, batch + token validation, dispatch to STC889 |
| STC888FM.DSPF | DDS DSPF | ~80 | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\ | SCRN1 entry screen + SCRN2 confirmation window |

Reference sources consulted (staged elsewhere): STCPRH.pf, STCPRD.pf, MENUPRF.pf, SGMTRD.pf,
STC543.rpg, STC544.rpg, SGM527.rpg (all _SUBPROGRAMS).

### 1.2 Scope

In scope: the SCRN1/SCRN2 screens, process-month derivation, batch validation chain, token
record validation, and the hand-off to STC889 / STC544 / STC543. Out of scope (sources not
staged): STC889 (the merge itself), the STCTPH / STCTPD file layouts.

---

## 2. Program Overview

### 2.1 STC888CL (CL controller)

Declares &GRP='YMS', &PYT='C', &MINLVL=1, &PRGNM='STC888'; retrieves the IBM i user profile
(RTVUSRPRF); calls SGM580 with type 'SCH', the user profile, minimum level 1, and program
name 'STC888'. If the returned cancel code is not 'OK', the program ends silently. Otherwise
it calls STC888 passing GRP and PYT.

### 2.2 STC888 (RPG OPM main program)

Entry PLIST: WGRP (6), WPYT (6). Structure:

- **Startup:** MENUPRF chain resolves the internal user number (INUSR# = MENUSR); SGMTRD
  chain reads the payroll processing day (PDAY); PYYMM defaults to the current year/month and
  rolls over to the next month (+88 normalisation) when today's day >= PDAY. Missing SGMTRD
  record -> ERR,9.
- **Main loop (START tag):** EXFMT SCRN1; route on function keys: KA (Cmd01) ends; KC
  (Cmd03) calls STC544 batch search and keeps the picked batch number; KI (Cmd09) sets
  ADJTYP='5', NEWFLG='A' and calls STC543 -- on success (CMDKEY='KG') the SCRN2 window is
  shown ("You have created Teacher Adjustment", Batch#, "Cmd 07 = to Continue"); otherwise
  run the validation chain and, if Cmd07 (KG) is active and all checks pass, call STC889.
- **Validation chain:** PBTH# blank (ERR,1); CHKACC: STCPRH exists (ERR,8), STPSTS='N'
  (else ERR,2), STPMTH=PYYMM (else ERR,4), SGM527 authority (else ERR,3), STPTYP='5' (else
  ERR,5); ITMYM blank/invalid (ERR,6/ERR,7); STCTPH exists (ERR,10); STCTPD summary-line
  scan (STDBTH=0, STDBSQ=0, STDETA<>0) sets SYM/EYM and WRSTS='OK', else ERR,11.
- **Dispatch:** CALL 'STC889' PARM INUSR#, PYYMM, SYM, EYM, PBTH#, WGRP, WPYT.

### 2.3 STC888FM (DDS display file)

SCRN1 (24x80): title 'Merge Tchr Token Payment To Adj B-' (row 2 col 18); PYYMM output
(row 8 col 40, 6Y 0, EDTCDE(Z), label 'Teacher Payrol Yr/Mth:' -- typo verbatim in source --
plus '( YYYYMM )'); ITMYM input 'Token Process Month..' (row 10 col 40, 6Y 0B); PBTH# input
'Payroll Batch Number.' (row 12 col 40, 8Y 0B); ERROR field (row 19 col 11, red); date/time
display; action keys: "Cmd 01 = Return", "Cmd 03 = SearchBatch#", "Cmd 07 = Accept",
"Cmd 09 = CrtNewBatch#". Function keys CF01, CF03, CF07, CF09. SCRN2: window with "You have
created Teacher Adjustmen-", "Batch# :" (PBTH# output, highlighted, row 4 col 11) and
"Cmd 07 = to Continue" (row 9 col 3); CF07 only.

---

## 3. Functional Specification

### 3.1 Entry (SCRN1) and command routing

On entry the screen shows the derived payroll process month (PYYMM), the Token Process Month
input (ITMYM) and the Payroll Batch Number input (PBTH#). Cmd01 returns to the menu. Cmd03
opens the batch search (STC544). Cmd09 creates a new adjustment batch (STC543, type '5') and
confirms via SCRN2. Every return of control runs the validation chain; the merge is
dispatched only on Cmd07 (Accept).

### 3.2 Process-month derivation (startup)

PYYMM = current YYYYMM. If today's day-of-month >= PDAY (from SGMTRD for the school), the
process month becomes the next month (computed as PYYMM + 88 with month normalisation). If
the SGMTRD record is missing, ERR,9 "Payroll process month not found." is shown at startup.

### 3.3 Validation chain

1. PBTH# not blank (ERR,1).
2. CHKACC: STCPRH chain on PBTH# -- not found ERR,8; STPSTS <> 'N' ERR,2; STPMTH <> PYYMM
   ERR,4; SGM527 authority not 'Y' ERR,3; STPTYP <> '5' ERR,5.
3. ITMYM not blank (ERR,6) and valid (ERR,7).
4. STCTPH exists for the process month (ERR,10).
5. STCTPD scan for the summary line (STDBTH=0, STDBSQ=0, STDETA<>0): found -> SYM/EYM set
   from the record, WRSTS='OK'; not found -> ERR,11.

### 3.4 Dispatch to STC889

On Cmd07 with WRSTS='OK': CALL STC889 with INUSR#, PYYMM, SYM, EYM, PBTH#, WGRP, WPYT.
STC889 internals: Unable to determine from source code (not staged). After it returns, the
main loop redisplays SCRN1.

---

## 4. Logical Application Structure

```
STC888CL (CLP controller)
  +-- SGM580          auth gate (MINLVL 1, PRGNM 'STC888')
  +-- STC888          RPG OPM main program (PARM GRP='YMS', PYT='C')
        +-- MENUPRF   user number resolution (file)
        +-- SGMTRD    payroll processing day (file)
        +-- STC544    batch search popup (Cmd03)
        +-- STC543    adjustment batch create (Cmd09, ADJTYP='5')
        +-- SGM527    school access authority check
        +-- STC889    token-to-adjustment merge (Cmd07)
```

Single-threaded, screen-driven. STC888 itself performs no file writes; all writes happen in
STC889 / STC543.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu selection -> STC888CL -> SGM580 check (silent exit on failure).
2. Startup: MENUPRF (user number), SGMTRD (processing day), PYYMM derivation.
3. SCRN1 displayed; user routes via Cmd01/Cmd03/Cmd09/Enter/Cmd07.
4. On Enter/Cmd07: batch validation chain, then token record checks.
5. On Cmd07 with a clean validation: CALL STC889 (merge).
6. Loop back to SCRN1 after every action; Cmd01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Merge Comm Pay Tchr Token To Adj] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Read MENUPRF for user number, SGMTRD for processing day, derive process month]
    D --> E{Processing day record found?}
    E -- no --> F[Error: payroll process month not found] --> E2[Return to menu]
    E -- yes --> G[SCRN1: merge screen opens with process month shown]
    G --> H{User action on SCRN1}
    H -- Cmd01 Return --> I[Exit module]
    H -- Cmd03 Search Batch --> J[Open STC544, keep picked batch number] --> G
    H -- Cmd09 Create New Batch --> K[Call STC543 with adjustment type 5] --> L{Created?}
    L -- yes --> M[SCRN2 window: batch created, Cmd07 to continue] --> G
    L -- no --> G
    H -- Enter or Cmd07 --> N{Batch number not blank?}
    N -- no --> O[Error: payroll batch number must not be blank] --> G
    N -- yes --> P{Batch exists, status N, current period, school access, type 5?}
    P -- no --> Q[Error: batch does not exist, not new, wrong period, no access, or not token pay] --> G
    P -- yes --> R{Token process month present and valid, token records found and unprocessed?}
    R -- no --> S[Error: token month blank, invalid, record not found, or already processed] --> G
    R -- yes --> T{Cmd07 pressed?}
    T -- no --> G
    T -- yes --> U[Call STC889 with user, period, school year month, batch, group and pay type] --> G
```

---

## 6. Decision Logic

| Decision Point | Condition | True | False |
|---|---|---|---|
| CL auth gate | CANCOD = 'OK' from SGM580 | CALL STC888 | End silently |
| Startup | SGMTRD record found | PYYMM derived | ERR,9 |
| Startup | DAY >= PDAY | PYYMM = next month | PYYMM = current month |
| KC (Cmd03) | Key pressed | CALL STC544, keep batch number | -- |
| KI (Cmd09) | Key pressed | ADJTYP='5', CALL STC543; on KG show SCRN2 | -- |
| PBTH# check | PBTH# = 0 | ERR,1, back to START | continue |
| CHKACC | STCPRH not found | ERR,8, back to START | continue |
| CHKACC | STPSTS <> 'N' | ERR,2, back to START | continue |
| CHKACC | STPMTH <> PYYMM | ERR,4, back to START | continue |
| CHKACC | SGM527 not 'Y' | ERR,3, back to START | continue |
| CHKACC | STPTYP <> '5' | ERR,5, back to START | continue |
| ITMYM check | ITMYM = 0 | ERR,6, back to START | continue |
| ITMYM check | month invalid | ERR,7, back to START | continue |
| STCTPH check | header not found | ERR,10, back to START | continue |
| STCTPD scan | summary line (0/0/non-zero) found | SYM/EYM set, WRSTS='OK' | ERR,11 |
| Dispatch | Cmd07 (KG) and WRSTS='OK' | CALL STC889 | back to START |

---

## 7. State Transitions

This module holds no persistent state; its "states" are screen modes and work flags.

| State | Entry | Exit | Notes |
|---|---|---|---|
| Entry screen active (SCRN1) | Startup or after any action | Cmd01 (exit), Cmd03 (search), Cmd09 (create), Enter/Cmd07 (validate) | Work status WRSTS gates the merge |
| Validating | Enter/Cmd07 pressed | Back to SCRN1 on first failure; WRSTS='OK' on success | Sequential checks ERR,1-ERR,11 |
| Confirmation window (SCRN2) | STC543 create success | Cmd07 -> SCRN1 | "You have created Teacher Adjustment" |
| Merge (STC889) | Cmd07 + WRSTS='OK' | Return to SCRN1 loop | STC889 internals unknown |
| Module ended | Cmd01 | -- | SETON LR, RETRN |

---

## 8. Business Rules

(Embedded from STC888-Business-Rules-Wiki.md; full detail with impact statements is in
that document.)

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. STC888CL retrieves
the IBM i user profile and calls SGM580 (school type 'SCH', minimum access level 1, program
name 'STC888'), then launches STC888 with GRP='YMS', PYT='C'. If the check fails, the
program ends silently.
Source: STC888CL.CLP lines 5-6, 13-29.

### BR-002: Payroll Process Month Is Derived From the Processing Day

PYYMM = current month, rolled to the next month when today's day >= PDAY (SGMTRD). Missing
record -> ERR,9.
Source: STC888.RPG startup block.

### BR-003: Batch Selection via Search or New-Batch Creation

Cmd03 -> STC544 search (batch number kept). Cmd09 -> STC543 create with ADJTYP='5'; on
success the SCRN2 confirmation window is shown.
Source: STC888.RPG KC/KI blocks; STC888FM.DSPF SCRN2.

### BR-004: Payroll Batch Number Is Required

PBTH# blank -> ERR,1 "Payroll Batch# must not be BLANK !".
Source: STC888.RPG line 144.

### BR-005: The Batch Must Exist and Be a NEW Adjustment Batch

STCPRH not found -> ERR,8; STPSTS <> 'N' -> ERR,2.
Source: STC888.RPG CHKACC lines 284, 290.

### BR-006: The Batch Must Belong to the Current Payroll Period

STPMTH <> PYYMM -> ERR,4.
Source: STC888.RPG line 296.

### BR-007: The User Must Have School Access to the Batch

SGM527 not 'Y' -> ERR,3.
Source: STC888.RPG line 310.

### BR-008: The Batch Must Be a Token Pay Batch

STPTYP <> '5' -> ERR,5. YMS group validation applies for this variant.
Source: STC888.RPG line 315.

### BR-009: Token Payment Records Must Exist and Be Unprocessed

ITMYM blank -> ERR,6; invalid -> ERR,7; STCTPH missing -> ERR,10; no qualifying STCTPD
summary line (STDBTH=0, STDBSQ=0, STDETA<>0) -> ERR,11.
Source: STC888.RPG lines 153, 176, 194, 248.

### BR-010: The Merge Is Performed by STC889 on Cmd07 Only

Validation runs on every return of control; STC889 is called only on Cmd07 with a clean
validation. Parameters: INUSR#, PYYMM, SYM, EYM, PBTH#, WGRP, WPYT. STC889 content: Unable
to determine from source code (not staged).
Source: STC888.RPG Cmd07 block.

### BR-011: User Identity Comes From the Menu Profile

INUSR# = MENUSR from the MENUPRF chain, not from the CLP.
Source: STC888.RPG startup block.

---

## 9. User Stories

(Embedded from STC888-User-Stories.md.)

### US-001 | Secure Access to Merge Comm Pay Tchr Token To Adj

**As a** School Administration user, **I want to** be sure that only authorised staff can
open the merge module, **so that** teacher payroll adjustment batches are protected.

Acceptance criteria:
- Only users with a School User account and access level 1 or higher are allowed in (SGM580
  check); everyone else is turned away before the screen is shown.
- On success the merge screen (SCRN1) opens with the payroll process month pre-filled.
- Batch-level school access is re-checked (SGM527) before merging.

### US-002 | See the Correct Payroll Process Month Automatically

**As a** Payroll Administrator, **I want** the module to work out the current payroll
process month for me, **so that** I cannot merge token payments into the wrong period.

Acceptance criteria:
- The process month is derived from the school's processing day (current month, or next
  month when today has reached the processing day).
- A missing processing day record blocks the module with "Payroll process month not found."

### US-003 | Select an Existing Batch or Create a New Adjustment Batch

**As a** Payroll Administrator, **I want to** pick an existing NEW batch or create a new one
from this screen, **so that** the merged token payments land in the right batch.

Acceptance criteria:
- Cmd03 opens the batch search (STC544); the picked number is kept.
- Cmd09 creates a NEW batch via STC543 (type '5') and shows the SCRN2 confirmation
  ("You have created Teacher Adjustment", Batch#, "Cmd 07 = to Continue").

### US-004 | Merge Token Payments Only When Everything Checks Out

**As a** Payroll Administrator, **I want** full validation before merging, **so that** the
adjustment batch only receives legitimate, unprocessed token payments for the current period.

Acceptance criteria:
- The batch must exist, be NEW, be for the current period, pass the school access check, and
  be a Token Pay batch.
- Token payment records for the process month must exist and be unprocessed; the summary
  line identifies the merge target.
- Cmd07 calls STC889 with user, period, target school/year/month, batch, and 'YMS'/'C'.
- STC889 internals: Unable to determine from source code (not staged).

### US-005 | Clear Error Guidance When the Merge Cannot Proceed

**As a** Payroll Administrator, **I want** specific messages when my merge is rejected,
**so that** I know exactly what to correct.

Acceptance criteria:
- ERR,1 (batch blank), ERR,8 (no such batch), ERR,2 (not NEW), ERR,4 (wrong period),
  ERR,3 (no access), ERR,5 (not token pay), ERR,6/ERR,7 (token month blank/invalid),
  ERR,10 (no token record), ERR,11 (already processed). Entered values remain for correction.

---

## 9A. Embedded ERD (Business View)

(Full content of STC888-ERD.md -- not summarised.)

> **Module:** Merge Comm Pay Tchr Token To Adj (STC888CL / STC888)
> **Physical Files:** STCPRH, STCPRD, STCTPH, STCTPD, MENUPRF, SGMTRD

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Adjustment Batch Header | STCPRH | SCSRC | Batch Number + Store Number | The NEW batch receiving the merged token payments; validated for status, period, type, school access |
| Adjustment Detail | STCPRD | SCSRC | Batch + sequence (inferred) | Adjustment detail lines (search/view flows; merge writes happen in STC889) |
| Token Payment Header | STCTPH | SCSRC | School/Year/Month (inferred) | Proves a token payment run exists for the process month |
| Token Payment Detail | STCTPD | SCSRC | Batch/School/Sequence (inferred) | Scanned for the unprocessed summary line (school 0, sequence 0, non-zero amount) |
| Menu User Profile | MENUPRF | SCSRC | User (inferred) | Provides the internal user number (INUSR# = MENUSR) |
| Payroll Processing Day | SGMTRD | SCSRC | School/period key (inferred) | Provides PDAY for the process-month rollover |

### 9A.2 Entity Definitions

#### 9A.2.1 Adjustment Batch Header (STCPRH)

Source: 01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf (staged copy). Read-only in this module.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric 8,0 | PK part 1 | Matched against the screen batch number |
| Store Number | STRNUM | Numeric 3,0 | PK part 2 | School/store of the batch |
| Payroll Month | STPMTH | Numeric 6,0 | -- | Must equal the derived process month |
| Batch Amount | STPBAM | Numeric 9,2 | -- | Not modified here |
| Transaction Type | STPTYP | Character 1 | -- | Must be '5' (Token Pay) |
| Transaction Status | STPSTS | Character 1 | -- | Must be 'N' (NEW) |
| Audit fields | STPCDT/STPCTI/STPCID, STPADT/STPATI/STPAID, STPPDT/STPPTI/STPPID | Mixed | -- | Created/Approved/Processed audit stamps |

#### 9A.2.2 Adjustment Detail (STCPRD)

Detail lines of the batch; merge writes (by STC889) target this file. Definition staged:
01_SOURCE_FILE\_SUBPROGRAMS\STCPRD.pf.

#### 9A.2.3 Token Payment Header (STCTPH)

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School / Year / Month | (chain key) | Numeric | Key (inferred) | Identifies the token payment run for the process month |

#### 9A.2.4 Token Payment Detail (STCTPD)

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| School Number | STDBTH | Numeric | Summary line has value zero |
| Sequence | STDBSQ | Numeric | Summary line has value zero |
| Amount | STDETA | Numeric | Must be non-zero on the summary line |
| School / Year / Month | (record fields) | Numeric | Read into SYM/EYM as the merge target |

#### 9A.2.5 Menu User Profile (MENUPRF)

Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf (staged copy). Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Menu User | MENUSR | Character | Copied to INUSR# for access checks and the merge call |

#### 9A.2.6 Payroll Processing Day (SGMTRD)

Source: 01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf (staged copy). Read-only. Provides PDAY;
missing record -> ERR,9.

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database-level constraints).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Adjustment Detail | Adjustment Batch Header | STCPRD -> STCPRH | Many-to-one | Inferred | Detail lines belong to a header batch |
| R-002 | Token Payment Detail | Token Payment Header | STCTPD -> STCTPH | Many-to-one | Inferred | Detail lines belong to the run header |
| R-003 | Adjustment Batch Header | Token Payment Detail | STCPRH -> STCTPD | n/a (merge target) | Confirmed | Batch period + token summary line identify the merge target; STC889 executes the merge |
| R-004 | Menu User Profile | Adjustment Batch Header | MENUPRF -> STCPRH (via SGM527) | n/a (access check) | Confirmed | Resolved user number checked against the batch's school |
| R-005 | Payroll Processing Day | Process Month Decision | SGMTRD -> PYYMM | n/a (startup decision) | Confirmed | PDAY drives the current/next month decision |

### 9A.4 Key Design Notes

- Process-month rollover via +88 normalisation when today >= PDAY.
- Only 'N' (NEW) batches can be merged; period must equal PYYMM exactly.
- Merge target identified by the token detail summary line (school 0, sequence 0, non-zero
  amount).
- WGRP='YMS' / WPYT='C' passed through to STC889; the shared RPG branches validation on
  these values.
- STC888 performs no writes; all writes happen in STC889 / STC543.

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

| ID | Screen | Field or Condition | What is Checked | Failure Message |
|---|---|---|---|---|
| V-001 | (startup) | SGMTRD record | Processing day exists | ERR,9 "Payroll process month not found." |
| V-002 | SCRN1 | Payroll Batch Number | Not blank | ERR,1 "Payroll Batch# must not be BLANK !" |
| V-003 | SCRN1 | STCPRH chain | Batch exists | ERR,8 "Payroll Batch does not exist." |
| V-004 | SCRN1 | STPSTS | Status = 'N' | ERR,2 "Batch# is not 'NEW Adjustment Batch', access not allowed!" |
| V-005 | SCRN1 | STPMTH | Equals derived PYYMM | ERR,4 "Payroll Batch selected is not for current Payroll Period." |
| V-006 | SCRN1 | SGM527 | Authority = 'Y' | ERR,3 "You have no authority to access the Payroll Batch !" |
| V-007 | SCRN1 | STPTYP | Type = '5' | ERR,5 "Payroll Batch is NOT for Token Pay, Merge not allowed." |
| V-008 | SCRN1 | Token Process Month | Not blank | ERR,6 "Token Pay Process Month must not be blank." |
| V-009 | SCRN1 | Token Process Month | Valid period | ERR,7 "Token Pay Process Month not valid." |
| V-010 | SCRN1 | STCTPH | Run header exists | ERR,10 "Token payment record not found for the process month." |
| V-011 | SCRN1 | STCTPD scan | Unprocessed summary line exists | ERR,11 "Token payment record processed, pls check." |

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Merge request | Screen transaction | Batch number + token process month, validated and dispatched to STC889 |
| Payroll process month (PYYMM) | Derived value | Current/next payroll period, drives period validation |
| Merge target (SYM/EYM) | Derived value | School/year/month of the unprocessed token summary line |
| Work status (WRSTS) | Derived flag | 'OK' when all checks pass; gates the Cmd07 dispatch |

---

## 12. Database Analysis

### 12.1 STCPRH -- Adjustment Batch Header

CHAIN by batch number; reads STPSTS, STPMTH, STPTYP, school. Definition staged
(_SUBPROGRAMS\STCPRH.pf); unique key STPNUM + STRNUM.

### 12.2 STCPRD -- Adjustment Detail

Used by the batch search/view flows; merge writes (by STC889) target this file. Definition
staged.

### 12.3 STCTPH -- Token Payment Header

CHAIN to verify the token run for the process month. Definition not staged: Unable to
determine from source code (full layout).

### 12.4 STCTPD -- Token Payment Detail

Scan for the summary line (STDBTH=0, STDBSQ=0, STDETA<>0); reads school/year/month into
SYM/EYM. Definition not staged: Unable to determine from source code (full layout).

### 12.5 MENUPRF -- Menu User Profile

CHAIN for the current user; reads MENUSR into INUSR#. Definition staged.

### 12.6 SGMTRD -- Payroll Processing Day

CHAIN for the school; reads PDAY. Definition staged.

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
    ADJUSTMENT_DETAIL }o--|| ADJUSTMENT_BATCH_HEADER : "detail lines of batch"
    TOKEN_PAYMENT_DETAIL }o--|| TOKEN_PAYMENT_HEADER : "detail lines of run"
```

---

## 13. Data Flow

1. CLP: user profile -> SGM580 -> STC888 PARM(GRP='YMS', PYT='C').
2. Startup: MENUPRF (INUSR#), SGMTRD (PDAY), PYYMM derivation.
3. SCRN1: PBTH#, ITMYM (user input); PYYMM (derived output); ERROR (message output).
4. Cmd03: STC544 search -> PBTH#. Cmd09: STC543 create -> SCRN2 -> PBTH#.
5. Validation: STCPRH (batch), SGM527 (authority), STCTPH/STCTPD (token records).
6. Dispatch: INUSR#, PYYMM, SYM, EYM, PBTH#, WGRP, WPYT -> STC889 (output unknown).

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Merge Tchr Token Payment To Adj B-

| Field (business name) | Physical | Position | Type | Notes |
|---|---|---|---|---|
| Teacher Payrol Yr/Mth (label typo verbatim) | PYYMM | Row 8 col 40 | Output, 6Y 0 | EDTCDE(Z); derived process month; '( YYYYMM )' hint at col 48 |
| Token Process Month.. | ITMYM | Row 10 col 40 | Input, 6Y 0B | EDTCDE(Z) |
| Payroll Batch Number. | PBTH# | Row 12 col 40 | Input, 8Y 0B | Picked from search or new batch |
| Error message | ERROR | Row 19 col 11 | Output, 60 char | Red |
| System date | SCDATE | Row 1 col 71 | Output | Highlighted |
| Action keys | -- | Row 22-23 | -- | Cmd 01 = Return, Cmd 03 = SearchBatch#, Cmd 07 = Accept, Cmd 09 = CrtNewBatch# |

### 14.2 SCRN2 -- New Batch Confirmation Window

"You have created Teacher Adjustmen-" (row 2), "Batch# :" with PBTH# output (row 4 col 11,
highlighted), "Cmd 07 = to Continue" (row 9 col 3). CF07 only.

---

## 15. Reports

No report is produced by STC888 itself. Any print/listing behaviour belongs to STC889 or
STC544: Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose |
|---|---|---|---|
| STC888CL | SGM580 | 'SCH', user profile, MINLVL=1, INNBR, USRLVL, 'STC888', CANCOD, STRNUM, SPELVL | Auth gate |
| STC888CL | STC888 | GRP='YMS', PYT='C' | Launch main program |
| STC888 | STC544 | batch search key | Batch search popup (Cmd03) |
| STC888 | STC543 | ADJTYP='5', NEWFLG='A', batch fields | New adjustment batch create (Cmd09) |
| STC888 | SGM527 | user number, school number, flag | School access authority check |
| STC888 | STC889 | INUSR#, PYYMM, SYM, EYM, PBTH#, WGRP, WPYT | Token-to-adjustment merge (Cmd07) |

### 16.2 Display Files

| File | Record Formats | Used By |
|---|---|---|
| STC888FM | SCRN1, SCRN2 | STC888 (WORKSTN) |

---

## 17. Error Handling

- All messages come from the ERR table (declared "ERR 1 12 60"; 11 message texts supplied).
- Errors are screen messages in the red ERROR field at SCRN1 row 19; the screen is
  re-displayed with entered values intact.
- Auth failure at CLP level: silent end (no message).
- No exception/logging framework; errors are screen messages only.

---

## 18. Security

| Layer | Mechanism |
|---|---|
| Module entry | SGM580 school user check, MINLVL=1, PRGNM='STC888' (silent exit on failure) |
| Batch access | SGM527 school access check per batch |
| State guards | Only status 'N' batches; only the current payroll period; only type '5' batches |
| Writes | None in STC888 itself; merge writes happen in STC889 |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC888CL controller]
    CLP --> AUTH[SGM580 auth gate, min level 1]
    CLP --> MAIN[STC888 main program, GRP YMS, PYT C]
    MAIN --> SEARCH[STC544 batch search, Cmd03]
    MAIN --> CREATE[STC543 batch create type 5, Cmd09]
    MAIN --> ACC[SGM527 school authority]
    MAIN --> MERGE[STC889 token merge, Cmd07]
```

| Level | Program | Role |
|---|---|---|
| 0 | STC888CL | CL controller (auth + launch with GRP/PYT) |
| 1 | STC888 | Main interactive program |
| 2 | SGM580, STC544, STC543, SGM527, STC889 | Callee programs (see Appendix A) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC888CLP[STC888CL CLP] --> SGM580[SGM580 auth]
    STC888CLP --> STC888RPG[STC888 RPG]
    STC888RPG --> STC888FM[STC888FM display file]
    STC888RPG --> FILES[(STCPRH, STCPRD, STCTPH, STCTPD, MENUPRF, SGMTRD)]
    STC888RPG --> PEERS[STC544 search, STC543 create, SGM527 authority, STC889 merge]
```

---

## 21. Logical Architecture

- Presentation: DDS screens (SCRN1 entry, SCRN2 confirmation window), command-key driven.
- Control: CLP wrapper for authentication; RPG for all logic.
- Data access: direct file access (CHAIN/scan), no SQL.
- Integration: peer programs (STC544, STC543, STC889) called directly; shared authority
  utility (SGM527).
- The RPG is shared by three CLP variants (STC888CL, STC888C2, STC888C3) via WGRP/WPYT
  parameters -- see the S408/S409 documents of this batch.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1_process_flow.jpg | Process Flow | Section 5.2 (also BR wiki section 5) |
| fig2_component_graph.jpg | Component Dependency Graph | Section 20 |
| fig3_call_hierarchy.jpg | Call Hierarchy | Section 19 |
| fig4_erd.jpg | Entity Relationship Diagram | Section 9A.5 and Section 12 |

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: ~335 lines; one main loop with a sequential validation chain and a work-status
  gate (WRSTS) before dispatch.

### 23.2 Notable Patterns

- Indicator-letter function-key convention: KA=Cmd01, KC=Cmd03, KG=Cmd07, KI=Cmd09 (house
  standard).
- Message table in the O-spec area ("O* T A B L E S") supplies the 11 error texts.
- The +88 month-rollover trick for the process month derivation.

### 23.3 Missing Documentation

- STC889 (merge) source not staged -- the module's write behaviour is undocumented.
- STCTPH / STCTPD file definitions not staged.
- Menu option number not present in source.

### 23.4 Commented-out / removed code

- No `-`-suppressed (excluded) code blocks were identified in the staged listing.

### 23.5 Source-Level Notes (flagged, not corrected)

1. **Shared RPG:** STC888.RPG is shared by STC888CL ('YMS'/'C'), STC888C2 ('YMS'/'F') and
   STC888C3 ('LIC'/'C'); the WGRP/WPYT parameters drive group-specific validation branches.
   The C2/C3 CLPs are staged in 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\ despite
   the batch instructions marking them "NOT STAGED" -- documented in the S408/S409 files.
2. **PRGNM quirk:** all three CLPs pass PRGNM='STC888' to SGM580, so the access-level check
   is identical for the three variants.
3. **Label typo:** SCRN1 label "Teacher Payrol Yr/Mth" is verbatim from the DDS source.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Used For | Availability |
|---|---|---|---|
| STCPRH | PF | Batch header validation | Available (SCSRC; staged in _SUBPROGRAMS) |
| STCPRD | PF | Adjustment detail | Available (SCSRC; staged in _SUBPROGRAMS) |
| STCTPH | PF | Token payment header | Not found (definition not staged; file accessed by program) |
| STCTPD | PF | Token payment detail | Not found (definition not staged; file accessed by program) |
| MENUPRF | PF | User number resolution | Available (SCSRC; staged in _SUBPROGRAMS) |
| SGMTRD | PF | Payroll processing day | Available (SCSRC; staged in _SUBPROGRAMS) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user auth (MINLVL 1) | Available (SCSRC) |
| STC544 | Batch search (Cmd03) | Available (staged in _SUBPROGRAMS) |
| STC543 | Batch create (Cmd09) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access authority | Available (staged in _SUBPROGRAMS) |
| STC889 | Token-to-adjustment merge (Cmd07) | Not found |

### A.3 Display Files

| File | Records | Availability |
|---|---|---|
| STC888FM | SCRN1, SCRN2 | Available (staged) |

### A.4 Printer Files

None used by this module.

### A.5 Summary

- 6 database objects referenced; 2 file definitions not staged (STCTPH, STCTPD).
- 5 external programs; 1 not found (STC889).
- All "Not found" items are listed under Known Gaps (BR wiki section 11).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC888CL.CLP | 31 | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\STC888CL.CLP |
| STC888.RPG | 335 | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\STC888.RPG |
| STC888FM.DSPF | ~80 | 01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\STC888FM.DSPF |

Full text: see the staged source folder. (Verbatim listings are not reproduced here per
batch convention; the staged files are the authoritative copy.)

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026 | Initial SGM534-based prompt standard |
| 2.0 | December 2026 | Business View v2: menu-name titles, BR/US embedding, embedded ERD (section 9A), mermaid-only diagrams |

---

## Appendix D: Program Call Matrix

### D.1 STC888CL.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate ('SCH', MINLVL 1, 'STC888') | Available (SCSRC) |
| STC888 | Launch main program with GRP='YMS', PYT='C' | Available (staged) |

### D.2 STC888.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| STC544 | Batch search (Cmd03) | Available (_SUBPROGRAMS) |
| STC543 | Batch create type '5' (Cmd09) | Available (_SUBPROGRAMS) |
| SGM527 | School access authority | Available (_SUBPROGRAMS) |
| STC889 | Token-to-adjustment merge (Cmd07) | Not found |

---

*End of STC888 Functional Specification (Business View v2.0)*
*Prepared from staged sources: STC888CL.CLP, STC888.RPG, STC888FM.DSPF*
*Document standard: Business View v2 | December 2026*