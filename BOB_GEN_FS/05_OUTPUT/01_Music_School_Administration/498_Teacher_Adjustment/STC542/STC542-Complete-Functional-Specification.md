# STC542 -- Teacher Adjustment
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

The Teacher Adjustment module (STC542CL/STC542, menu S No 410) is the maintenance screen
for Teacher Payroll Adjustment batches. It searches for a batch (STC544), loads and displays
the batch header with resolved descriptions (RTRBTH), maintains (amends) detail records
(STC545, or STC861 for store 150/EDU), adds new batches (STC543, ADJUST='2'), approves
batches (special access level + approval period), prints batch listings (STC546CL), and
opens the batch detail view (STC739). All batch acquisition paths run the same access
checks (CHKACC): batch existence, SGM527 school access, and the program access level for
'STC542' (ordinary level gate, special level grants approve authority).

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path | Role |
|---|---|---|---|---|
| STC542CL.clp | CLP | ~31 | 01_SOURCE_FILE\STC542_Teacher_Adjustment\ | Controller: SGM580 auth, CALL STC542 |
| STC542.rpg | RPG OPM | 593 | 01_SOURCE_FILE\STC542_Teacher_Adjustment\ | Main program: search/load/maintain/approve/print/view |
| STC542FM.dspf | DDS DSPF | 164 | 01_SOURCE_FILE\STC542_Teacher_Adjustment\ | SCRN1 entry + SCRN2 batch header screens |

Reference sources consulted (staged elsewhere): STCPRH.pf, STCPRD.pf, SCHUSR.pf,
SCHUALL1.lf, SCHPAL.pf, TBLSTR.pf, TBLFLD.pf, SGMTRD.pf, MENUCTL.pf, STC543.rpg,
STC544.rpg, STC545.rpg, STC546CL.clp, STC739.rpg, STC861.rpg, SGM527.rpg (all
_SUBPROGRAMS unless noted).

### 1.2 Scope

In scope: SCRN1/SCRN2, the access-check model (CHKACC), header load/resolve (RTRBTH), the
maintain/approve/add/print/view actions, and the hand-offs to STC544/STC543/STC545/STC861/
STC546CL/STC739. Out of scope: the internals of those called programs beyond their staged
CLP/parameter interfaces.

---

## 2. Program Overview

### 2.1 STC542CL (CL controller)

Standard control variables (&MINLVL=1, &PRGNM='STC542'); RTVUSRPRF; CALL SGM580 ('SCH',
profile, MINLVL, INNBR, USRLVL, 'STC542', CANCOD, STRNUM, SPELVL); silent end if CANCOD
<> 'OK'; else CALL STC542 with the internal user number.

### 2.2 STC542 (RPG OPM main program)

Header history (H-spec comments): 07/08/24 TAYLH add header Txn Type for Teacher Token
Payment, not allow amend for Txn type=5 (Token Pay); 18/09/25 add new error msg; 15/01/26
add Header Txn Type for Student Leave Relief; 14/04/26 add Type=7 (Teacher Exam Grade
Incentive). Entry PLIST: INNUMB (5,0). Files: STC542FM (WORKSTN), MENUCTL, STCPRH, STCPRD,
SCHUSR, SCHUALL1, SCHPAL, TBLSTR, TBLFLD, SGMTRD (F*PTIONS declaration commented out).

- **Startup:** SGMTRD chain for PDAY (ERR,10 when missing); PYYMM/WYYMM derived from the
  current month with +88 next-month rollover when today >= PDAY.
- **Main loop (START):** EXFMT SCRN1; KA (Cmd01) ends; KC (Cmd03) calls STC544 search,
  keeps the batch number, runs CHKACC, GOTO TAG01; KE (Cmd05) calls STC546CL (print; a PARM
  line for 'STC507' is commented out); KI (Cmd09) sets ADJUST='2' and calls STC543, on
  success GOTO ADDREC; fall-through checks BATCH not zero (ERR,1); NKG gates to START;
  CHKACC then TAG02.
- **TAG01/TAG02:** TAG02 runs EXFMT SCRN2 and CHKACC. On SCRN2: KA (Cmd01) back to START;
  KB (Cmd02, Maint Batch Detail) runs the maintain guards (ALLOWA -> ERR,13; month window
  -> ERR,12) then ADDREC (STC545, or STC861 when SNUM=150); KC (Cmd03, Approve Batch) runs
  the approval flow (STPMTH < WYYMM -> ERR,15 with the GOTO commented out -- falls through;
  APPFLG set and PYYMM=WYYMM -> approve with FLAG='V'; else ERR,11); KD (Cmd04, View Batch
  Detail) calls STC739 with BATCH and INNUMB (the ERR,14 type guard is commented out).
- **RTRBTH subroutine:** chains STCPRH; PYYMM=STPMTH, SNUM=STRNUM; school name via TBLSTR;
  type description via a MOVEL chain ('7'='GrdInct', '6'='StdRelf', '5'='Token  ',
  '4'='Inctive' [typo verbatim], '3'='ExrFee ', '2'='Adjment', '1'='ClsRelf'); types
  1/3/4/5/6/7 set ALLOWA='N' (else 'Y'); status descriptions via TBLFLD (FLD1='STPSTS',
  FLD2='ASTS'); user names for STPCID/STPAID/STPPID via SCHUSR; DAT507 date conversions
  (the STPPDT call passes DMY/YMD reversed -- anomaly); STCPRD detail total loop
  (WRKAMT += STPAMT; TOTNUM = last STPSEQ).
- **CHKACC subroutine:** STCPRH chain (ERR,3); SGM527 with WDFSC='Y' (ERR,7); SCHUALL1
  chain (INNUMB + 'Y') with SCHALN default 0; SCHPAL chain for 'STC542' (ERR,9 when
  missing; SCHALN < SCHPCL -> ERR,8; SCHALN >= SCHPSL -> APPFLG='A').

### 2.3 STC542FM (DDS display file)

SCRN1 (24x80, 'STC542-1'): title 'Teacher Adjustment' (row 2 col 18); CTLCTR/CTLSCR from
MENUCTL; Adjustment Batch# input (BATCH, 8Y 0B, row 9 col 39, EDTCDE(Z), indicator 21
highlight); ERROR field (row 19 col 11, red); date/time; keys: "Cmd 01 = Return",
"Cmd 03 = Srch Adjustm Batch", "Cmd 05 = Print", "Cmd 07 = Accept", "Cmd 09 = Add Batch".
Function keys CF01, CF03, CF05, CF07, CF09; KEEP.

SCRN2 ('STC542-2'): batch header display -- Payment Year/Month, Payment Store/School
(SNUM output), Adjustment Batch No, Adjustment Status, plus resolved descriptions and the
detail total; ERROR field (row 20 col 11); keys: "Cmd 01 = Return", "Cmd 02 = Maint Batch
Detail", "Cmd 03 = Approve Batch", "Cmd 04 = View Batch Detail". Function keys CF01-CF05,
CF07, CF09; KEEP. Indicator 34 non-display control.

---

## 3. Functional Specification

### 3.1 Entry (SCRN1) and command routing

The entry screen takes an Adjustment Batch#. Cmd03 searches (STC544); Cmd05 prints
(STC546CL); Cmd09 adds a new batch (STC543, ADJUST='2'); Cmd07 validates the entered batch
number (ERR,1 when zero), runs CHKACC, and loads the header onto SCRN2.

### 3.2 Access checks (CHKACC)

Run after every batch acquisition: STCPRH exists (ERR,3); SGM527 school access 'Y'
(ERR,7); user access level from SCHUALL1 (flag 'Y'; default 0) vs SCHPAL for 'STC542':
missing record ERR,9, below SCHPCL ERR,8, at/above SCHPSL sets APPFLG='A' (approve
authority).

### 3.3 Header load and resolve (RTRBTH)

Reads the STCPRH record into the work area (PYYMM=STPMTH, SNUM=STRNUM), resolves the
school name (TBLSTR), transaction-type description and the ALLOWA amendment guard, status
descriptions (TBLFLD), user names (SCHUSR), converts dates (DAT507 -- with the STPPDT
reversal anomaly), and totals the STCPRD detail lines (WRKAMT, TOTNUM).

### 3.4 SCRN2 actions

- **Cmd02 Maint Batch Detail:** blocked when ALLOWA='N' (ERR,13) or when the payment month
  differs from the approval window month (ERR,12); otherwise ADDREC maintains the detail
  via STC545 (or STC861 for store 150) with 11 parameters.
- **Cmd03 Approve Batch:** the ERR,15 past-period test has its GOTO commented out (falls
  through); approval proceeds when APPFLG is set and PYYMM=WYYMM (FLAG='V'); otherwise
  ERR,11.
- **Cmd04 View Batch Detail:** CALL STC739 with BATCH and INNUMB; the ERR,14 type guard is
  commented out.

### 3.5 Add flow (KI / ADDREC)

Cmd09 -> STC543 with ADJUST='2'; on success ADDREC calls STC545 (or STC861 when SNUM=150)
with the same 11 parameters to create/maintain the detail record.

---

## 4. Logical Application Structure

```
STC542CL (CLP controller)
  +-- SGM580          auth gate (MINLVL 1, PRGNM 'STC542')
  +-- STC542          RPG OPM main program
        +-- STC544    batch search (Cmd03)
        +-- STC543    batch create (Cmd09, ADJUST='2')
        +-- STC545    adjust-record maintenance (ADDREC, non-EDU)
        +-- STC861    adjust-record maintenance (ADDREC, store 150/EDU)
        +-- STC546CL  batch print controller (Cmd05)
        +-- STC739    batch detail view (Cmd04 on SCRN2)
        +-- SGM527    school access authority check
        +-- DAT507    date format conversion (header display)
```

Screen-driven; STC542 itself performs no file writes.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu selection -> STC542CL -> SGM580 check (silent exit on failure).
2. Startup: SGMTRD (PDAY), PYYMM/WYYMM derivation.
3. SCRN1: Cmd03 search / Cmd05 print / Cmd09 add / Cmd07 validate-and-load.
4. CHKACC on every batch acquisition; TAG02 shows SCRN2.
5. SCRN2: Cmd02 maintain / Cmd03 approve / Cmd04 view / Cmd01 back.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Teacher Adjustment] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Startup: processing day, payment month and approval window month]
    D --> E{Processing day record found?}
    E -- no --> F[Error: processing day not set up] --> E2[Return to menu]
    E -- yes --> G[SCRN1: Teacher Adjustment entry opens]
    G --> H{User action}
    H -- Cmd01 Return --> I[Exit module]
    H -- Cmd03 Search Batch --> J[Open STC544 search, keep batch number, run access checks]
    J --> K{Batch exists and accessible?}
    K -- no --> L[Error: not exist or no access] --> G
    K -- yes --> M[Load header data, show SCRN2]
    H -- Cmd05 Print --> N[Call STC546CL batch print] --> G
    H -- Cmd09 Add Batch --> O[Call STC543 with adjust type 2, then ADDREC via STC545 or STC861 for store 150] --> G
    H -- Cmd07 Accept --> P{Batch number not zero, batch exists, access checks?}
    P -- no --> Q[Error: batch zero, not exist, or no access] --> G
    P -- yes --> M
    M --> R{Action on SCRN2}
    R -- Cmd02 Maint Detail --> S{Type allows amend and month in window?}
    S -- no --> T[Error: amendment not allowed or maintain not allowed] --> M
    S -- yes --> U[Maintain detail via STC545 or STC861 for store 150] --> M
    R -- Cmd03 Approve --> V{Special authority and within approval period?}
    V -- no --> W[Error: not authorised to approve or past approval period] --> M
    V -- yes --> X[Approve batch] --> M
    R -- Cmd04 View Detail --> Y[Call STC739 with batch number and user] --> M
    R -- Cmd01 Return --> G
```

---

## 6. Decision Logic

| Decision Point | Condition | True | False |
|---|---|---|---|
| CL auth gate | CANCOD = 'OK' from SGM580 | CALL STC542 | End silently |
| Startup | SGMTRD found | PYYMM/WYYMM derived | ERR,10 |
| Startup | DAY >= PDAY | next month | current month |
| KC (Cmd03) | Key pressed | CALL STC544; CHKACC; TAG01 | -- |
| KE (Cmd05) | Key pressed | CALL STC546CL | -- |
| KI (Cmd09) | Key pressed | ADJUST='2'; CALL STC543; on success ADDREC | -- |
| Cmd07 | BATCH = 0 | ERR,1, back to START | continue |
| Cmd07 | NKG (not Cmd07) | back to START | continue |
| CHKACC | STCPRH not found | ERR,3 | continue |
| CHKACC | SGM527 not 'Y' | ERR,7 | continue |
| CHKACC | SCHPAL missing | ERR,9 | continue |
| CHKACC | SCHALN < SCHPCL | ERR,8 | continue |
| CHKACC | SCHALN >= SCHPSL | APPFLG='A' | APPFLG unset |
| SCRN2 KB | ALLOWA='N' | ERR,13 | continue |
| SCRN2 KB | PYYMM <> WYYMM | ERR,12 | ADDREC (STC545 / STC861 for 150) |
| SCRN2 KC | STPMTH < WYYMM | ERR,15 set (GOTO commented; falls through) | continue |
| SCRN2 KC | APPFLG set and PYYMM=WYYMM | approve (FLAG='V') | ERR,11 |
| SCRN2 KD | Key pressed | CALL STC739 (ERR,14 guard commented out) | -- |

---

## 7. State Transitions

| State | Entry | Exit | Notes |
|---|---|---|---|
| Entry screen active (SCRN1) | Startup or after actions | Cmd01/03/05/07/09 | Error indicators cleared per redisply |
| Batch loaded (SCRN2) | TAG02 after successful CHKACC | Cmd01 (back), Cmd02/03/04 (actions) | Header resolved by RTRBTH |
| Maintaining | SCRN2 Cmd02 with guards passed | ADDREC via STC545/STC861, then SCRN2 | ERR,13/ERR,12 block |
| Approving | SCRN2 Cmd03 with APPFLG | Approve flow (FLAG='V'), then SCRN2 | ERR,11/ERR,15 guard commented |
| Adding | Cmd09 -> STC543 success | ADDREC, then START | ADJUST='2' |
| Module ended | Cmd01 | -- | SETON LR, RETRN |

---

## 8. Business Rules

(Embedded from STC542-Business-Rules-Wiki.md; full detail with impact statements is in
that document.)

### BR-001: School User Authentication Required

SGM580 gate, MINLVL=1, PRGNM='STC542'; silent exit on failure.
Source: STC542CL.clp.

### BR-002: Payment Year/Month Is Derived From the Processing Day

PYYMM/WYYMM from the current month with +88 next-month rollover when today >= PDAY (SGMTRD);
missing record -> ERR,10.
Source: STC542.rpg lines ~90-113.

### BR-003: Batch Number Is Required and the Batch Must Exist

ERR,1 (zero) / ERR,3 (not found); on success RTRBTH loads the header.
Source: STC542.rpg lines 195, 515; RTRBTH subroutine.

### BR-004: Access to a Batch Requires School Access and Program Access Level

CHKACC: SGM527 (ERR,7); SCHUALL1 level vs SCHPAL 'STC542' (ERR,8 below SCHPCL, ERR,9 missing
record, APPFLG='A' at/above SCHPSL).
Source: STC542.rpg CHKACC lines 510-575.

### BR-005: Search Fills the Batch and Loads the Header

Cmd03 -> STC544 -> CHKACC -> TAG01/TAG02 (SCRN2).
Source: STC542.rpg lines ~140-160, 206, 214.

### BR-006: Add Batch Creates a New Adjustment Batch (Type 2)

Cmd09 -> STC543 (ADJUST='2') -> ADDREC -> STC545 (or STC861 for store 150), same 11 params.
Source: STC542.rpg lines ~168-197; ADDREC subroutine.

### BR-007: Amend Is Restricted by Transaction Type and Period

ALLOWA='N' for types 1/3/4/5/6/7 -> ERR,13; month outside window -> ERR,12; otherwise
ADDREC maintains via STC545/STC861.
Source: STC542.rpg lines 229, 236; RTRBTH lines ~403-432.

### BR-008: Approve Requires Special Authority and the Approval Period

APPFLG='A' required (ERR,11 otherwise); the STPMTH < WYYMM -> ERR,15 guard's GOTO is
commented out in the staged source (falls through).
Source: STC542.rpg lines 284, 286, 331, 563.

### BR-009: View Batch Detail Calls STC739

Cmd04 -> CALL STC739 (BATCH, INNUMB); ERR,14 type guard commented out.
Source: STC542.rpg lines ~341-355.

### BR-010: Print Calls STC546CL

Cmd05 -> CALL STC546CL (auth under 'STC546', output queue from menu option 8228 via MENU16);
commented PARM 'STC507' noted.
Source: STC542.rpg KE block; STC546CL.clp.

### BR-011: Transaction-Type Descriptions and Status Resolution

Type descriptions ('1'-'7'), ALLOWA mapping, TBLFLD status descriptions, SCHUSR name
lookups, STCPRD detail totals.
Source: STC542.rpg RTRBTH lines ~390-505.

---

## 9. User Stories

(Embedded from STC542-User-Stories.md.)

### US-001 | Secure Access to Teacher Adjustment

Only users with a School User account and access level 1 or higher are allowed in (SGM580,
silent exit on failure). Missing processing-day setup blocks startup (ERR,10). Batch-level
access is checked on every acquisition (CHKACC).

### US-002 | Find and View an Adjustment Batch

Cmd03 search (STC544); access checks; SCRN2 shows the resolved header (payment month,
school, status, type description, user names, detail total). Errors: ERR,3 / ERR,7 / ERR,8.

### US-003 | Add a New Adjustment Batch

Cmd09 -> STC543 (ADJUST='2') -> ADDREC via STC545/STC861. ERR,1 when the batch number is
zero.

### US-004 | Amend Adjustment Detail Records Under Controlled Rules

Cmd02 on SCRN2: allowed only for type 2 (Adjustment) and only when the payment month
matches the approval window; otherwise ERR,13 / ERR,12.

### US-005 | Approve a Batch Within the Approval Period

Cmd03 on SCRN2: requires APPFLG='A' (special level SCHPSL) and the batch within the
approval period; ERR,11 otherwise; the ERR,15 past-period guard is commented out in the
staged source (intended behaviour documented, effective behaviour flagged).

### US-006 | Print Batch Listings and View Batch Detail

Cmd05 -> STC546CL (re-authenticates as 'STC546', submits the print job). Cmd04 -> STC739
with batch number and user number (type guard commented out).

### US-007 | Clear Error Guidance When an Action Is Rejected

15-entry message table; red ERROR field; screen redisplays with values intact; silent exit
at the access gate.

---

## 9A. Embedded ERD (Business View)

(Full content of STC542-ERD.md -- not summarised.)

> **Module:** Teacher Adjustment (STC542CL / STC542)
> **Physical Files:** STCPRH, STCPRD, MENUCTL, SCHUSR, SCHUALL1 (over SCHUAL), SCHPAL, TBLSTR, TBLFLD, SGMTRD

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Adjustment Batch Header | STCPRH | SCSRC | Batch Number + Store Number | The batch being searched, viewed, amended, approved |
| Adjustment Detail | STCPRD | SCSRC | Batch + sequence (inferred) | Detail lines; totalled for the header display; amended via STC545/STC861 |
| School Master | TBLSTR | SCSRC | Store Number | School name for the batch's store |
| School User | SCHUSR | SCSRC | User Number | Names for created/approved/processed user IDs |
| User School Access | SCHUALL1 (logical over SCHUAL) | SCSRC | User Number + Access Flag | User access level for the access checks |
| Program Access Level | SCHPAL | SCSRC | Program Name | Ordinary (SCHPCL) and special (SCHPSL) levels for 'STC542' |
| Field Description | TBLFLD | MMSRC | Field/table key | Status descriptions (STPSTS, ASTS) |
| System Control | MENUCTL | CTLSRC | (key 1) | Screen header/footer text |
| Payroll Processing Day | SGMTRD | SCSRC | School/period key (inferred) | PDAY for the payment-month rollover |

### 9A.2 Entity Definitions

#### 9A.2.1 Adjustment Batch Header (STCPRH)

Source: 01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf (staged copy). Read-only in STC542.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric 8,0 | PK part 1 | Matched against the screen batch number |
| Store Number | STRNUM | Numeric 3,0 | PK part 2 | School of the batch; 150 routes ADDREC to STC861 |
| Payroll Month | STPMTH | Numeric 6,0 | -- | Compared with PYYMM/WYYMM for maintain and approve guards |
| Batch Amount | STPBAM | Numeric 9,2 | -- | Header amount |
| Transaction Type | STPTYP | Character 1 | -- | '1'-'7'; description chain; types 1/3/4/5/6/7 block amend |
| Transaction Status | STPSTS | Character 1 | -- | Status resolved via TBLFLD |
| Created Date/Time/By | STPCDT / STPCTI / STPCID | Mixed | -- | STPCID resolved via SCHUSR |
| Approved Date/Time/By | STPADT / STPATI / STPAID | Mixed | -- | STPAID resolved via SCHUSR |
| Processed Date/Time/By | STPPDT / STPPTI / STPPID | Mixed | -- | STPPID via SCHUSR; STPPDT conversion anomaly flagged |

#### 9A.2.2 Adjustment Detail (STCPRD)

Definition staged (01_SOURCE_FILE\_SUBPROGRAMS\STCPRD.pf). Fields used by STC542:

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Amount | STPAMT | Numeric | Accumulated into WRKAMT |
| Sequence | STPSEQ | Numeric | Last value kept as TOTNUM |

#### 9A.2.3 School Master (TBLSTR)

Chained by store number for the school name. Definition staged (_SUBPROGRAMS\TBLSTR.pf).

#### 9A.2.4 School User (SCHUSR)

Chained by user number to resolve STPCID/STPAID/STPPID to names. Definition staged
(_SUBPROGRAMS\SCHUSR.pf).

#### 9A.2.5 User School Access (SCHUALL1 over SCHUAL)

Source: _SUBPROGRAMS\SCHUALL1.lf: UNIQUE logical, PFILE (SCHUAL), keys SCHNUM, SCHDFS
(DESCEND), STRNUM. Chained with (INNUMB, 'Y'); SCHALN defaults to 0.

#### 9A.2.6 Program Access Level (SCHPAL)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Program Name | SCHPGM | Character 8 | PK | Chained with 'STC542' |
| Program Access Level | SCHPCL | Numeric 1,0 | -- | Below it -> ERR,8 |
| Special Access Level | SCHPSL | Numeric 1,0 | -- | At/above it -> APPFLG='A' |

#### 9A.2.7 Field Description (TBLFLD)

Status descriptions for STPSTS/ASTS. Definition staged (_SUBPROGRAMS\TBLFLD.pf).

#### 9A.2.8 System Control (MENUCTL)

CTLCTR/CTLSCR screen text. Definition staged (_SUBPROGRAMS\MENUCTL.pf).

#### 9A.2.9 Payroll Processing Day (SGMTRD)

PDAY for the month rollover; missing -> ERR,10. Definition staged (_SUBPROGRAMS\SGMTRD.pf).

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database-level constraints).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Adjustment Detail | Adjustment Batch Header | STCPRD -> STCPRH | Many-to-one | Inferred | Detail lines belong to a header batch |
| R-002 | Adjustment Batch Header | School Master | STCPRH -> TBLSTR | Many-to-one | Confirmed | Store number resolved to school name |
| R-003 | Adjustment Batch Header | School User | STCPRH -> SCHUSR | Many-to-one (x3) | Confirmed | Created/Approved/Processed IDs resolved to names |
| R-004 | User School Access | Adjustment Batch Header | SCHUALL1 -> (CHKACC) | n/a (access gate) | Confirmed | Access level gates batch access and sets approve authority |
| R-005 | Program Access Level | Adjustment Batch Header | SCHPAL -> (CHKACC) | n/a (access gate) | Confirmed | SCHPCL/SCHPSL for 'STC542' drive ERR,8/ERR,9 and APPFLG |
| R-006 | Field Description | Adjustment Batch Header | TBLFLD -> (display) | n/a (description) | Confirmed | Status descriptions |
| R-007 | Payroll Processing Day | Month Decisions | SGMTRD -> PYYMM/WYYMM | n/a (startup) | Confirmed | PDAY drives the month decisions |

### 9A.4 Key Design Notes

- Two screens, one batch: SCRN1 entry, SCRN2 loaded batch.
- CHKACC on every lookup (existence, SGM527, SCHPAL levels).
- Type-driven amend rules (ALLOWA); store 150 routes ADDREC to STC861.
- Approve/maintain are period-bound via PYYMM/WYYMM.
- STC542 never writes STCPRH/STCPRD directly.
- Commented control flow: ERR,14 guard, ERR,15 GOTO, old KI block, F*PTIONS declaration.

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
        numeric CreatedBy
        numeric ApprovedBy
        numeric ProcessedBy
    }
    ADJUSTMENT_DETAIL {
        numeric BatchNumber FK
        numeric StoreNumber FK
        numeric Sequence
        numeric Amount
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string SchoolName
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        string AccessFlag PK
        numeric AccessLevel
    }
    PROGRAM_ACCESS_LEVEL {
        string ProgramName PK
        numeric OrdinaryLevel
        numeric SpecialLevel
    }
    FIELD_DESCRIPTION {
        string FieldName PK
        string StatusValue PK
        string StatusDescription
    }
    PAYROLL_PROCESSING_DAY {
        numeric ProcessingDay
    }
    ADJUSTMENT_DETAIL }o--|| ADJUSTMENT_BATCH_HEADER : "detail lines of batch"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_MASTER : "batch belongs to school"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER : "created by user"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER : "approved by user"
    USER_SCHOOL_ACCESS ||--o{ ADJUSTMENT_BATCH_HEADER : "user access level gates"
    PROGRAM_ACCESS_LEVEL ||--o{ ADJUSTMENT_BATCH_HEADER : "approve authority gates"
    FIELD_DESCRIPTION ||--o{ ADJUSTMENT_BATCH_HEADER : "status description for"
```

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | Failure Message |
|---|---|---|---|---|
| V-001 | (startup) | SGMTRD record | Processing day exists | ERR,10 "Teacher Payroll Processing Day not being set up !" |
| V-002 | SCRN1 | Adjustment Batch# | Not zero | ERR,1 "Adjustment Batch Number cannot be zero !" |
| V-003 | (CHKACC) | STCPRH | Batch exists | ERR,3 "Batch record not exist, please check !" |
| V-004 | (CHKACC) | SGM527 | School access confirmed | ERR,7 "Batch is not accessible, please check your access school !" |
| V-005 | (CHKACC) | SCHPAL vs SCHUALL1 | Level >= SCHPCL | ERR,8 "You are not allow to access the school Adjustment records !" |
| V-006 | (CHKACC) | SCHPAL record | Record exists for 'STC542' | ERR,9 "Program Access Level Control record not being set up !" |
| V-007 | SCRN2 | Batch type (ALLOWA) | Type 2 only may amend | ERR,13 "Amendment not allow for MC Ref/Exam/Incentive/Token Batch." |
| V-008 | SCRN2 | PYYMM vs WYYMM | Months match for maintain | ERR,12 "Sorry, you are not allowed to MAINTAIN records !" |
| V-009 | SCRN2 | APPFLG | Special authority to approve | ERR,11 "Sorry, you are not authorised to Approve the batch !" |
| V-010 | SCRN2 | STPMTH vs WYYMM | Not past approval period | ERR,15 "Batch past approval period.Not allow to approve." (guard commented out) |

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Adjustment batch | Database record (STCPRH/STCPRD) | The maintained object |
| Access decision (APPFLG) | Derived flag | Approve authority from the special access level |
| Amendment guard (ALLOWA) | Derived flag | Type-driven amend permission |
| Payment month / approval window (PYYMM/WYYMM) | Derived values | Period guards for maintain/approve |
| Detail total (WRKAMT/TOTNUM) | Derived values | Header display totals from STCPRD |

---

## 12. Database Analysis

### 12.1 STCPRH -- Adjustment Batch Header

CHAIN by batch number; read for display and guards. Definition staged (_SUBPROGRAMS).

### 12.2 STCPRD -- Adjustment Detail

Scan for totals (STPAMT sum, last STPSEQ); amendment via STC545/STC861. Definition staged.

### 12.3 TBLSTR / SCHUSR / TBLFLD -- Reference Lookups

School name, user names, status descriptions. Definitions staged.

### 12.4 SCHUALL1 / SCHPAL -- Access Authority

User level (flag 'Y', default 0) vs program levels for 'STC542'. Definitions staged (LF +
PF).

### 12.5 MENUCTL / SGMTRD -- Control and Setup

Screen text; processing day. Definitions staged.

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
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string SchoolName
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    ADJUSTMENT_DETAIL }o--|| ADJUSTMENT_BATCH_HEADER : "detail lines of batch"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_MASTER : "batch belongs to school"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER : "created by user"
```

---

## 13. Data Flow

1. CLP: user profile -> SGM580 -> STC542 (INNUMB).
2. Startup: SGMTRD (PDAY), PYYMM/WYYMM.
3. SCRN1: BATCH (input); ERROR (output).
4. Search/create/maintain/approve/view: STC544 / STC543+ADDREC / STC545|STC861 / approve
   flow / STC739.
5. CHKACC: STCPRH, SGM527, SCHUALL1, SCHPAL.
6. RTRBTH: STCPRH + TBLSTR + TBLFLD + SCHUSR + STCPRD + DAT507 -> SCRN2 display fields.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Teacher Adjustment Entry ('STC542-1')

| Field (business name) | Physical | Position | Type | Notes |
|---|---|---|---|---|
| Adjustment Batch#.. | BATCH | Row 9 col 39 | Input, 8Y 0B | EDTCDE(Z); indicator 21 highlight |
| Error message | ERROR | Row 19 col 11 | Output, 60 char | Red |
| System date | SCDATE | Row 1 col 71 | Output | Highlighted |
| Header/footer | CTLCTR / CTLSCR | Rows 1/21 | Output | From MENUCTL |

Action keys: Cmd 01 = Return, Cmd 03 = Srch Adjustm Batch, Cmd 05 = Print,
Cmd 07 = Accept, Cmd 09 = Add Batch. Function keys CF01/CF03/CF05/CF07/CF09; KEEP.

### 14.2 SCRN2 -- Batch Header ('STC542-2')

Displays Payment Year/Month, Payment Store/School (SNUM), Adjustment Batch No, Adjustment
Status, resolved descriptions, user names and the detail total; ERROR field row 20 col 11;
indicator 34 non-display control. Action keys: Cmd 01 = Return, Cmd 02 = Maint Batch
Detail, Cmd 03 = Approve Batch, Cmd 04 = View Batch Detail. Function keys CF01-CF05,
CF07, CF09; KEEP.

---

## 15. Reports

Batch printing is delegated to STC546CL (Cmd05), which submits a batch print job (output
queue from menu option 8228; for TYPE '7' it overrides printer SXM715RP). The report content
itself is defined inside STC546CL/the print program: see the STC546CL source for details.

---

## 16. External Interfaces

### 16.1 Program Calls

| Caller | Callee | Parameters | Purpose |
|---|---|---|---|
| STC542CL | SGM580 | 'SCH', profile, MINLVL=1, INNBR, USRLVL, 'STC542', CANCOD, STRNUM, SPELVL | Auth gate |
| STC542CL | STC542 | INNUMB | Launch main program |
| STC542 | STC544 | batch search key | Batch search (Cmd03) |
| STC542 | STC543 | ADJUST='2' + batch fields | Batch create (Cmd09) |
| STC542 | STC545 | 11 parameters (batch/detail fields) | Adjust-record maintenance (ADDREC, non-EDU) |
| STC542 | STC861 | same 11 parameters | Adjust-record maintenance (ADDREC, store 150/EDU) |
| STC542 | STC546CL | batch, user | Batch print (Cmd05) |
| STC542 | STC739 | BATCH, INNUMB | Batch detail view (Cmd04 on SCRN2) |
| STC542 | SGM527 | user number, school number, flag | School access authority (CHKACC) |
| STC542 | DAT507 | date fields, format pair | Date conversions (RTRBTH; STPPDT call reversed -- anomaly) |

### 16.2 Display Files

| File | Record Formats | Used By |
|---|---|---|
| STC542FM | SCRN1, SCRN2 | STC542 (WORKSTN) |

---

## 17. Error Handling

- ERR table: "ERR 1 15 60"; 15 message texts supplied; ERR,2/4/5/6 declared but never
  assigned in the staged source.
- Errors shown in the red ERROR field (SCRN1 row 19, SCRN2 row 20); screen redisplays with
  values intact.
- Auth failure at CLP level: silent end.
- Commented error assignments: ERR,14 (view guard) and the ERR,15 GOTO path.

---

## 18. Security

| Layer | Mechanism |
|---|---|
| Module entry | SGM580, MINLVL=1, PRGNM='STC542' (silent exit) |
| Batch access | SGM527 per batch + SCHPAL ordinary level (SCHPCL) |
| Approve authority | Special level (SCHPSL) sets APPFLG='A' |
| Amendment guard | Type-driven ALLOWA + period window |
| Print authority | STC546CL re-authenticates under 'STC546' |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC542CL controller]
    CLP --> AUTH[SGM580 auth gate, min level 1]
    CLP --> MAIN[STC542 main program]
    MAIN --> SEARCH[STC544 batch search, Cmd03]
    MAIN --> CREATE[STC543 batch create type 2, Cmd09]
    MAIN --> MAINT[STC545 or STC861 for store 150, ADDREC]
    MAIN --> PRINT[STC546CL batch print, Cmd05]
    MAIN --> VIEW[STC739 batch detail view, Cmd04]
    MAIN --> ACC[SGM527 school authority]
```

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC542CLP[STC542CL CLP] --> SGM580[SGM580 auth]
    STC542CLP --> STC542RPG[STC542 RPG]
    STC542RPG --> STC542FM[STC542FM display file]
    STC542RPG --> FILES[(STCPRH, STCPRD, MENUCTL, SCHUSR, SCHUALL1, SCHPAL, TBLSTR, TBLFLD, SGMTRD)]
    STC542RPG --> PEERS[STC544, STC543, STC545, STC861, STC546CL, STC739, SGM527, DAT507]
```

---

## 21. Logical Architecture

- Presentation: two DDS screens (SCRN1 entry, SCRN2 batch header), command-key driven.
- Control: CLP wrapper for authentication; RPG for all logic.
- Data access: direct file access (CHAIN/scan), no SQL.
- Integration: peer programs for search/create/maintain/print/view; shared utilities for
  authority and dates.
- All writes delegated to STC545/STC861 (maintain) and the approve flow; STC542 is
  read-only against STCPRH/STCPRD.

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

- High for this batch: ~593 lines, two screens, six delegated peer programs, and three
  subroutines (RTRBTH, CHKACC, ADDREC) plus tagged flows (START, TAG01, TAG02, ADDREC,
  MORE).

### 23.2 Notable Patterns

- Indicator-letter function-key convention: KA=Cmd01, KB=Cmd02, KC=Cmd03, KD=Cmd04,
  KE=CF05 (Cmd05 Print on SCRN1), KG=Cmd07, KI=Cmd09 (house standard).
- CHKACC as a single gate reused after every batch acquisition.
- Type description chain via MOVEL constants; ALLOWA derived from the same chain.

### 23.3 Missing Documentation

- Menu option number not present in source.
- STC739/STC546CL internals are documented in their own module sets, not here.

### 23.4 Commented-out / removed code

- `F*PTIONS IF E K DISK` -- options file declaration commented out (file removed from the
  program at some point).
- ERR,15 approval-period guard: the MOVELERR,15 and its GOTO TAG02 are change-bar commented;
  the flow falls through to the approval authority test.
- ERR,14 view type guard on the KD (Cmd04) block: commented out; all types reach STC739.
- An older KI block is commented out (replaced by the current ADJUST='2' flow).
- KE (print) block: a PARM line for 'STC507' is commented out.
- SETON for the ERR,12 path is commented (the error still displays).

### 23.5 Source-Level Anomalies (flagged, not corrected)

1. **STPPDT date conversion:** the DAT507 call for the processed-date field passes the
   DMY/YMD parameters reversed relative to the other conversions; whether the processed date
   displays incorrectly cannot be determined from source code.
2. **'Inctive' typo:** type '4' description is 'Inctive' (apparently 'Incentive') verbatim.
3. **Store 150 (EDU) routing:** ADDREC calls STC861 instead of STC545 with identical
   parameters; the rationale is not documented in source.
4. All anomalies are documented as-is; whether the live members match the staged listing
   cannot be determined from source code.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Used For | Availability |
|---|---|---|---|
| STCPRH | PF | Batch header | Available (SCSRC; staged in _SUBPROGRAMS) |
| STCPRD | PF | Batch detail totals | Available (SCSRC; staged in _SUBPROGRAMS) |
| MENUCTL | PF | Screen text | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SCHUSR | PF | User name lookups | Available (SCSRC; staged in _SUBPROGRAMS) |
| SCHUALL1 | LF (over SCHUAL) | User access level | Available (SCSRC; staged in _SUBPROGRAMS) |
| SCHUAL | PF | Underlying access file | Not found as definition here (accessed via SCHUALL1/SGM527) |
| SCHPAL | PF | Program access level | Available (SCSRC; staged in _SUBPROGRAMS) |
| TBLSTR | PF | School master | Available (SCSRC; staged in _SUBPROGRAMS) |
| TBLFLD | PF | Field/status descriptions | Available (MMSRC; staged in _SUBPROGRAMS) |
| SGMTRD | PF | Payroll processing day | Available (SCSRC; staged in _SUBPROGRAMS) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user auth (MINLVL 1) | Available (SCSRC) |
| STC544 | Batch search (Cmd03) | Available (staged in _SUBPROGRAMS) |
| STC543 | Batch create (Cmd09) | Available (staged in _SUBPROGRAMS) |
| STC545 | Adjust-record maintenance (ADDREC) | Available (staged in _SUBPROGRAMS) |
| STC861 | Adjust-record maintenance (EDU store 150) | Available (staged in _SUBPROGRAMS) |
| STC546CL | Batch print controller (Cmd05) | Available (staged in _SUBPROGRAMS) |
| STC739 | Batch detail view (Cmd04) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access authority | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC) |

### A.3 Display Files

| File | Records | Availability |
|---|---|---|
| STC542FM | SCRN1, SCRN2 | Available (staged) |

### A.4 Printer Files

SXM715RP (referenced inside STC546CL for TYPE '7' print override).

### A.5 Summary

- 10 database objects referenced; SCHUAL layout not staged here.
- 9 external programs; all found except the SCHUAL physical definition.
- Known Gaps listed in the BR wiki section 11.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC542CL.clp | ~31 | 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542CL.clp |
| STC542.rpg | 593 | 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542.rpg |
| STC542FM.dspf | 164 | 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542FM.dspf |

Full text: see the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026 | Initial SGM534-based prompt standard |
| 2.0 | December 2026 | Business View v2: menu-name titles, BR/US embedding, embedded ERD (section 9A), mermaid-only diagrams |

---

## Appendix D: Program Call Matrix

### D.1 STC542CL.clp

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate ('SCH', MINLVL 1, 'STC542') | Available (SCSRC) |
| STC542 | Launch main program with INNUMB | Available (staged) |

### D.2 STC542.rpg

| CALL Target | Purpose | Where Staged |
|---|---|---|
| STC544 | Batch search (KC, Cmd03) | Available (_SUBPROGRAMS) |
| STC543 | Batch create (KI, Cmd09, ADJUST='2') | Available (_SUBPROGRAMS) |
| STC545 | Adjust-record maintenance (ADDREC) | Available (_SUBPROGRAMS) |
| STC861 | Adjust-record maintenance (ADDREC, store 150) | Available (_SUBPROGRAMS) |
| STC546CL | Batch print (KE, Cmd05) | Available (_SUBPROGRAMS) |
| STC739 | Batch detail view (KD, Cmd04) | Available (_SUBPROGRAMS) |
| SGM527 | School access authority (CHKACC) | Available (_SUBPROGRAMS) |
| DAT507 | Date conversion (RTRBTH) | Available (CTLSRC) |

---

*End of STC542 Functional Specification (Business View v2.0)*
*Prepared from staged sources: STC542CL.clp, STC542.rpg, STC542FM.dspf*
*Document standard: Business View v2 | December 2026*
*Provenance: S498 documentation set -- copy+adapt of the S410 set (05_OUTPUT\01_Music_School_Administration\410_Teacher_Adjustment\STC542). S-No metadata updated to S498 (Teacher Adjustment, module S498). Spot-checked against staged sources 01_SOURCE_FILE\STC542_Teacher_Adjustment\ (STC542.rpg, STC542CL.clp, STC542FM.dspf) -- BR set, auth section, and file names current.*
