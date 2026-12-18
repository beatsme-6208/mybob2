# STC873 -- Fixed Pay Teacher Incentive Enq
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 12.5 / 9A.5 |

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

The Fixed Pay Teacher Incentive Enquiry module (STC873) answers one question: for a given
payment month, which teachers have incentive payments, and what are the amounts? It
browses the Fixed Pay Teacher Incentive Detail file (STCFID, via the enquiry logical
STCFIDL2) for one payment month, joins each row to the Teacher Master (STCMST) for the
display name (assembled by the shared name program ARR004), and computes the
Payable-Paid column LIVE by summing the manual ('M' code) adjustment amounts from the
Payment Detail file (STCPRD) chained on the row's Batch#/Seq#.

The listing is one month at a time, 13 rows per page, with roll-key paging. Two hand-offs
exist: Sel 'I' calls STC874 (per-teacher detail -- NOT staged, Not found) and Cmd02 calls
STC875 (the by-teacher enquiry, module S405) with the constant 99999 as "no teacher",
opening it in browse-all mode for the current month.

Notable findings: the CL controller performs NO authentication; the staged RPG source is
truncated after the first error-table entry (the live member may contain more); the
Payable-Paid column has no stored value -- it is always recomputed; and the two hand-off
targets are addressed with literal sentinels (99999 / 999999).

The program targets the OPM compilation environment on IBM i (AS/400) and uses classic
fixed-format RPG III with subfile processing and roll keys.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC873CL.CLP | CL controller (parameter defaults + launch; no auth) | 01_SOURCE_FILE\STC873_Fixed_Pay_Teacher_Incentive_Enq\STC873CL.CLP |
| STC873.RPG | Main RPG program (staged copy truncated) | 01_SOURCE_FILE\STC873_Fixed_Pay_Teacher_Incentive_Enq\STC873.RPG |
| STC873FM.dspf | Display file (SCRN1-SCRN3) | 01_SOURCE_FILE\STC873_Fixed_Pay_Teacher_Incentive_Enq\STC873FM.DSPF |
| STCMST.pf | Teacher Master layout (reference) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| ARR004.rpg | Name assembly (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\ARR004.rpg |

### 1.2 Scope

**In scope:** everything done by STC873CL and STC873 with the staged sources: parameter
handling, the highest-month default, the payment-month validation, the per-month subfile
load with roll keys, the teacher-name join, the live Payable-Paid computation, and the
Sel 'I' / Cmd02 hand-offs.

**Out of scope:** STC874 (per-teacher detail, NOT staged -- Not found), STC875 (documented
as module S405), and the shared utilities (DAT506/507/508, SGM525, ARR004), which are
called, not re-documented.

---

## 2. Program Overview

### 2.1 STC873CL -- CL Controller

Declares three parameters and calls the RPG:
- &TCHR# (*DEC 5,0, no VALUE) -- Teacher Number
- &WPYMN (*DEC 6,0, VALUE 999999) -- Payment Month (999999 = "not supplied")
- &WIYMN (*DEC 6,0) -- Incentive Month (derived)

No RTVUSRPRF, no SGM580, no authority check of any kind.

### 2.2 STC873 -- Incentive Enquiry RPG

A fixed-format OPM RPG program (staged copy truncated after the first error-table entry).
Main characteristics:

- Opens the work-station display file STC873FM (with RRN mapping) and the database files
  MENUCTL, STCMST, STCFID/STCFIDL2, STCPRD -- all read-only.
- Accepts three parameters: WTCNUM (teacher number), WTFPYM (payment month), WTFIYM
  (incentive month).
- At startup: SETOF 61; when WTFPYM = 999999 (the CL default) it zeroes the month and
  positions the incentive file at the HIGHEST month present (SETGT *HIVAL + READP);
  otherwise it uses the supplied month. NEWOPT then positions STCFIDL2, resets
  RRN/SAVRRN, sets indicator 50 (records present) and runs LDSFLE.
- Main loop: EXFMT SCRN1 (with the SCRN3 overlay); routes Cmd01 (END/RETRN), validates
  the payment month on Enter, honours CHANGE(02) (reload) and roll keys (03 -> reposition
  via LDSFLE), scans the subfile for Sel 'I' (CALL STC874 with the row's teacher/month
  values) and Cmd02 (CALL STC875 with literal 99999 + the months).
- Contains subroutines NEWOPT (reposition + reload) and LDSFLE (load the month's rows).
- Error table: 5 elements declared; only ERR,1 ("Payment month must be in YYYYMM
  format.") is visible in the staged source.

### 2.3 STC873FM -- Display File

Three record formats (24 rows x 80 columns), MSGLOC(24):

- **SCRN1** ('STC873', title "Fixed Pay Teacher Incentive Enquiry"): subfile control for
  SCRN2 (SFLSIZ 14, SFLPAG 13, ROLLUP(03) N55, CHANGE(02), SFLRCDNBR SFSTRT). Input:
  'Payment Month' (row 4, col 28, '    /  ' edit). Two-line column headers (rows 6-7):
  row 6 groups '<-- Incentive -->' over 'Teacher Pay Incentive-LA Teach Fixed Computed';
  row 7 lists 'Number Name Month Month -Hrs Hrs Pay Commission Payable-Paid'.
- **SCRN2** (subfile record): SEL (1A, CHECK(ER), UL), Teacher Number (yellow), Name
  (11A), Payment Month (red), Incentive Month (yellow), LA Hrs From/To (blue/'  .  '),
  Fixed Pay (pink), Commission Pay, Computed Pay (pink), Payable-Paid (red, right-aligned,
  the computed column).
- **SCRN3** (overlay): command line 'Cmd 01 = Return', 'Cmd 02 = Enq Detail By Tchr',
  'Sel: I - View Details', 'Roll Keys to Page'; System Control footer; ERROR message
  (row 21, col 11, red).

---

## 3. Functional Specification

### 3.1 STC873CL -- Parameter Setup and Launch

The controller declares the three parameters (Teacher Number blank; Payment Month 999999;
Incentive Month) and calls STC873. No security check.

### 3.2 STC873 -- Startup and Month Default

1. SETOF 61.
2. If WTFPYM <> 999999: SETON 61 and use the supplied payment month; position the
   incentive file (SETGT/READP) to take the first record's incentive month.
3. Else (999999 -- the normal menu route): zero the payment month, SETGT *HIVAL + READP
   the incentive file to take the HIGHEST record's payment month and incentive month.
4. NEWOPT: SETLL STCFIDL2 on (WTCNUM, WTFPYM), reset RRN/SAVRRN, SETON 50, run LDSFLE.

### 3.3 STC873 -- LDSFLE (Per-Month Load)

Read the incentive records for the current month position; for each record until the
month changes or end-of-file:

1. Chain STCMST on the teacher number; if found, assemble the display name via ARR004
   (name parts -> TNAME1 -> YTCNAM). Missing teacher: blank name.
2. Copy the row values to the subfile fields: Teacher Number, Payment Month, Incentive
   Month, LA Hours From/To, Fixed Pay, Commission Pay, Computed Pay.
3. Zero the Payable-Paid accumulator (YTFPAD); SETLL/READ STCPRD on (Batch#, Seq#) from
   the record; for each payment detail line with code 'M', ADD its amount; display the
   accumulator.
4. WRITESCRN2; advance RRN. Roll keys re-enter LDSFLE from the file's current position
   (repositioned), so the 13-row page rolls through the month.

### 3.4 STC873 -- Main Loop (SCRN1)

| Key / Condition | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Return | END/RETRN. |
| Cmd02 (KB) | By-teacher enquiry | CALL 'STC875' with literal 99999 (no teacher) + the current payment/incentive months. STC875 opens in browse-all mode. |
| Enter with a typed month | Validate | Non-zero: DAT507 conversion, SGM525 -> "Payment month must be in YYYYMM format." (ERR,1); DAT506 -> range message. Zero: skips validation (highest-month default). |
| CHANGE(02) | Reload | EXSR NEWOPT. |
| Roll (03) | Page | Reposition the file and EXSR LDSFLE. |
| Sel = 'I' | Detail | UPDAT the subfile row, then CALL 'STC874' PARM (Teacher Number, Payment Month, Incentive Month). STC874 NOT staged -- behaviour Unable to determine from source code. |
| Sel = other non-blank | Clear | Silently blank and UPDAT. |

---

## 4. Logical Application Structure

```
STC873CL (CL controller -- no auth)
 |-- STC873            Main program
      |-- SCRN1/2      Subfile listing: one month, 13 rows, roll keys
      |    |-- Cmd01   Return
      |    |-- Cmd02   By-teacher enquiry (STC875, teacher 99999)
      |    |-- Enter   Validate payment month; CHANGE -> reload
      |    |-- Roll 03 Reposition + reload
      |    |-- Sel 'I' Per-teacher detail (STC874 -- Not found)
      |-- SCRN3        Overlay: command line, footer, error line
      |-- Reference joins (read-only)
      |    |-- STCMST  teacher name (via ARR004)
      |    |-- STCPRD  manual adjustments -> Payable-Paid
      |-- Listing data
      |    |-- STCFIDL2 (logical over STCFID)  sequential read per month
      |-- Utilities
           |-- DAT506, DAT507, DAT508, SGM525, ARR004
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The controller starts the program with the 999999 month sentinel.
2. Startup uses the supplied month or defaults to the highest month in the incentive file.
3. The listing loads for one month; each row joins the teacher master for the name and
   sums manual payment details into Payable-Paid.
4. The user pages with roll keys, re-points the month, opens the per-teacher detail
   (Sel 'I' -> STC874), or jumps to the by-teacher enquiry (Cmd02 -> STC875).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu calls STC873CL, no auth, month 999999] --> B[STC873 startup]
    B --> C{Payment month supplied non-zero?}
    C -- no, 999999 --> D[Zero month, position at highest month in file, READP]
    C -- yes --> E[Use supplied month]
    D --> F[NEWOPT: position incentive file, reset subfile, records-present on]
    E --> F
    F --> G[LDSFLE: read incentive records for the month]
    G --> H[Per record: chain STCMST, ARR004 name, zero accumulator, sum STCPRD M-code lines into Payable-Paid]
    H --> I[SCRN1 subfile: 13 rows per page, roll keys reposition]
    I --> J{User action}
    J -- Cmd01 Return --> K[End program]
    J -- Enter with new month --> L{Month valid date and year range?}
    L -- no --> M[Error: Payment month must be in YYYYMM format or range message] --> I
    L -- yes --> F
    J -- Roll 03 --> N[Reposition file, reload page] --> I
    J -- Sel I --> O[UPDAT row, call STC874 with teacher and months, Not found in staging] --> I
    J -- Cmd02 --> P[Call STC875 with 99999 teacher, browse all for the month] --> I
    J -- other Sel char --> Q[Silently clear] --> I
```

---

## 6. Decision Logic

### 6.1 Month Sentinel Handling

999999 is the "no month supplied" marker. The zeroed-then-READP-*HIVAL sequence lands on
the highest payment month physically present; an empty file leaves the month at zero and
the listing empty.

### 6.2 Payable-Paid Accumulation

For each row: YTFPAD = 0; chain/read STCPRD by (Batch#, Seq#); only lines with STPPCF =
'M' add STPAMT. No other codes, no stored value.

### 6.3 Hand-Off Sentinels

- Sel 'I': pass the row's (Teacher Number, Payment Month, Incentive Month) to STC874.
- Cmd02: pass literal 99999 as the teacher number -- STC875's convention for "no
  teacher", opening its browse-all mode.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Listing displayed | Subfile loaded for one month | Startup; NEWOPT after month change/roll | Cmd01 / Sel / Cmd02 |
| Detail hand-off | STC874 called (Not found) | Sel 'I' | Return to this listing |
| By-teacher hand-off | STC875 called in browse-all mode | Cmd02 | STC875 controls its own screens |
| Program ended | Return to menu | Cmd01 | -- |

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: No Authentication in the Controller

STC873CL performs no security check; protection relies on the calling menu and IBM i
object authority.

Source: STC873CL.CLP (12 lines).

### BR-002: Payment Month Defaults to the Highest Month Present

With the 999999 sentinel, the program zeroes the month and READPs from *HIVAL to take the
highest month in the file. Empty file -> month stays zero, listing empty.

Source: STC873.RPG startup block (surviving staged statements).

### BR-003: Payment Month Is Validated on Every Entry

Non-zero months must pass SGM525 (ERR,1 "Payment month must be in YYYYMM format.") and
DAT506 year range; zero/blank skips validation.

Source: STC873.RPG main-loop validation block.

### BR-004: The Listing Loads One Month at a Time, 13 Rows Per Page

SETLL/position on the (teacher, month) key of STCFIDL2; read the month's rows into a 13
row page (SFLSIZ 14); roll keys reposition and reload.

Source: STC873.RPG NEWOPT/LDSFLE; STC873FM.DSPF SCRN1 keywords.

### BR-005: Each Row Shows the Teacher Name from the Teacher Master

CHAIN STCMST per row; name parts assembled via ARR004; missing teacher -> blank name.

Source: STC873.RPG LDSFLE.

### BR-006: Payable-Paid Is Computed Live from Manual Payment Details

YTFPAD = 0 per row; chain STCPRD on (Batch#, Seq#); add STPAMT for every STPPCF = 'M'
line; display the sum. Not stored anywhere.

Source: STC873.RPG LDSFLE.

### BR-007: Sel 'I' Opens the Per-Teacher Detail (STC874)

CALL STC874 with the row's teacher/payment/incentive months. STC874 NOT staged -- Unable
to determine from source code. Other Sel characters silently cleared.

Source: STC873.RPG main-loop Sel handlers.

### BR-008: Cmd02 Launches the By-Teacher Enquiry (STC875)

CALL STC875 with literal 99999 ("no teacher") + the current months -> browse-all mode.

Source: STC873.RPG KB handler.

### BR-009: All Database Access Is Read-Only

Every database file opened IF; no writes in this program.

Source: STC873.RPG file specs.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Open the Incentive Enquiry

**As a** payroll administrator, **I want to** open the enquiry from the menu, **so that**
I can review monthly incentive payments. P0.

**Acceptance Criteria:** the controller passes 999999; the program defaults to the
highest month present; an empty file opens an empty listing; no auth gate.

**Business Rules Covered:** BR-001, BR-002, BR-009

### US-002 | Browse All Incentive Payments for One Month

**As a** payroll administrator, **I want to** list a month's rows, **so that** I can see
the whole pay picture. P0.

**Acceptance Criteria:** typed months validated (format + range); 13 rows per page; roll
keys reposition; blank month re-defaults to highest.

**Business Rules Covered:** BR-003, BR-004

### US-003 | Understand the Payable-Paid Figure

**As a** finance reviewer, **I want to** trust the Payable-Paid column, **so that** I see
what is actually payable. P0.

**Acceptance Criteria:** the column is the live sum of 'M' payment detail lines per
row's batch/seq; zero when no manual lines exist; no snapshot is kept.

**Business Rules Covered:** BR-006

### US-004 | Hand Off to the By-Teacher Enquiry

**As a** payroll administrator, **I want to** jump to the teacher view for the month,
**so that** I can switch perspectives. P2.

**Acceptance Criteria:** Cmd02 calls STC875 with 99999 + the months; STC875 opens in
browse-all mode.

**Business Rules Covered:** BR-008

### US-005 | View a Teacher's Incentive Detail for the Month

**As a** payroll administrator, **I want to** open a row's detail, **so that** I can
inspect one teacher's breakdown. P1.

**Acceptance Criteria:** Sel 'I' calls STC874 with the row values; other Sel characters
are cleared; STC874 behaviour Unable to determine from source code (Not found).

**Business Rules Covered:** BR-007

---

## 9A. Embedded ERD (Business View)

> **Module:** Fixed Pay Teacher Incentive Enq (STC873CL / STC873)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCFID (via logical STCFIDL2), STCMST, STCPRD, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

Four database files are accessed by the STC873 module, all READ-ONLY. The central entity
is the **Fixed Pay Teacher Incentive Detail** record (STCFID, accessed through the
enquiry logical STCFIDL2) -- one row per teacher per incentive batch. The module joins
each row to the **Teacher Master** for the display name and to the **Payment Detail** for
the manual adjustments summed into Payable-Paid.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Incentive Detail Record | STCFID (logical STCFIDL2) | SCSRC | Teacher Number + Payment Month (+ Incentive Month / Batch# / Seq#) | Central -- read sequentially per month; never written |
| Teacher Master | STCMST | SCSRC | Teacher Number (STCNUM) | Name resolution per row (via ARR004) |
| Payment Detail | STCPRD | SCSRC | Batch# + Seq# (STFBTH + STFBSQ) | Manual ('M') adjustment amounts summed into Payable-Paid |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

### 9A.2 Entity Definitions

**IMPORTANT:** the STCFID, STCFIDL2 and STCPRD physical file definitions are NOT staged
anywhere in 01_SOURCE_FILE. The field lists below are INFERRED from RPG field names and
usage in STC873.RPG. STCMST is confirmed from the staged layout.

#### 9A.2.1 Incentive Detail Record (STCFID, via STCFIDL2)

One row per teacher per incentive batch. Read-only: sequential read via STCFIDL2 for the
month's listing; keyed chain on Batch# + Seq# for the payment detail lookup.

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STFTCH | Numeric 5,0 | Key 1 (inferred) | Chains STCMST |
| Payment Month | STFPYM | Numeric 6,0 (YYYYMM) | Key 2 (inferred) | The month this listing filters on |
| Incentive Month | STFIYM | Numeric 6,0 (YYYYMM) | -- | Displayed; passed to hand-offs |
| Batch Number | STFBTH | Numeric | -- | Keys the payment detail chain |
| Batch Sequence | STFBSQ | Numeric | -- | Keys the payment detail chain |
| LA Hours From | STFLAH | Numeric (4,0 area) | -- | Band lower bound |
| LA Hrs To | STFTHR | Numeric (4,2 area) | -- | Band upper bound |
| Fixed Pay | STFFPA | Numeric (6,2 area) | -- | Fixed component |
| Commission Pay | STFCMA | Numeric (6,2 area) | -- | Commission component |
| Computed Pay | STFTPA | Numeric (6,2 area) | -- | Computed component |

#### 9A.2.2 Teacher Master (STCMST)

Source: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | Matches the incentive row's teacher |
| First Name (Surname) | STFNAM | Character 12 | -- | Passed to ARR004 |
| Middle or Last Name | STLNAM | Character 16 | -- | Passed to ARR004 |
| Last or Maiden Name | STONAM | Character 16 | -- | Passed to ARR004 |
| (Address, contact and audit fields) | STCAD1... | mixed | -- | Not used by STC873 |

#### 9A.2.3 Payment Detail (STCPRD)

Source: layout inferred from STC873.RPG usage.

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Batch Number | STFBTH | Numeric | Key 1 (inferred) | From the incentive row |
| Batch Sequence | STFBSQ | Numeric | Key 2 (inferred) | From the incentive row |
| Payment Code | STPPCF | Character 1 | -- | 'M' = manual adjustment (only code summed) |
| Amount | STPAMT | Numeric (6,2 area) | -- | Added to the accumulator per 'M' line |

#### 9A.2.4 System Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Header row |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line |

### 9A.3 Relationship Descriptions

All relationships are **application-enforced only**. There are no database-level foreign
key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Incentive Detail Record | Teacher Master | STCFID -> STCMST | Many-to-one, read-only | Confirmed | Teacher Number chains the master; missing teacher leaves the name blank. |
| R-002 | Incentive Detail Record | Payment Detail | STCFID -> STCPRD | Many-to-one per row, read-only | Confirmed | Batch#/Seq# chains STCPRD; only 'M' lines summed into Payable-Paid. |
| R-003 | Incentive Detail Record | Incentive Detail Record | STCFID -> STCFID | Sequence window | Confirmed | The listing reads every record for one payment month. |
| R-004 | Incentive Detail Record | System Control | STCFID -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text. |
| R-005 | Incentive Detail Record | Hand-off Targets (STC874/STC875) | row -> program parameters | n/a (hand-off) | Confirmed / STC874 Not found | Sel 'I' passes teacher + months to STC874; Cmd02 passes 99999 + months to STC875. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | Every database file opened IF; no writes. |
| Computed column | Payable-Paid is the live sum of 'M' payment detail lines per row. |
| Month sentinel | 999999 = "not supplied" -> default to the highest month present. |
| Hand-off sentinel | Cmd02 passes 99999 as "no teacher" to STC875. |
| Name assembly | Display names come from ARR004, not stored per row. |

### 9A.5 Figure 4 -- ERD

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_DETAIL_RECORD {
        numeric TeacherNumber PK
        numeric PaymentMonth PK
        numeric IncentiveMonth
        numeric BatchNumber
        numeric BatchSequence
        numeric LAHoursFrom
        numeric LAHoursTo
        numeric FixedPay
        numeric CommissionPay
        numeric ComputedPay
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleOrLastName
        string LastOrMaidenName
    }
    PAYMENT_DETAIL {
        numeric BatchNumber PK
        numeric BatchSequence PK
        string PaymentCode
        numeric Amount
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    INCENTIVE_DETAIL_RECORD }o--|| TEACHER_MASTER : "belongs to"
    INCENTIVE_DETAIL_RECORD }o--o{ PAYMENT_DETAIL : "sums manual lines"
    SYSTEM_CONTROL ||--o{ INCENTIVE_DETAIL_RECORD : "screen header for"
```

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | Payment Month (non-zero) | Valid calendar date (SGM525) | "Payment month must be in YYYYMM format." |
| V-002 | Payment Month (non-zero) | Year range (DAT506) | DAT506 dynamic message |
| V-003 | Payment Month = 0/blank | Validation skipped | Highest-month default re-applied |
| V-004 | Sel characters | Only 'I' acted on | Others silently cleared |
| V-005 | Teacher chain (per row) | STCMST record exists | Name stays blank (no error) |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Payment Month | The month the listing shows. | Typed or defaulted at startup; drives every reload. |
| Listing Rows | The month's incentive rows with joined name and computed Payable-Paid. | Rebuilt by NEWOPT/LDSFLE. |
| Payable-Paid | Live sum of manual adjustments per row. | Recomputed per row per load. |
| Selection | The typed character per row ('I' or cleared). | Per Enter pass. |
| Hand-off Request | The parameter pack passed to STC874 or STC875. | Transient. |

---

## 12. Database Analysis

### 12.1 STCFIDL2 / STCFID -- Fixed Pay Teacher Incentive Detail

Opened input-only, keyed + sequential. Positioned with SETLL on (teacher, payment month)
and read for the month's rows. Layout NOT staged; fields inferred (see 9A.2.1).

### 12.2 STCMST -- Teacher Master

Opened input-only, keyed; chained per row for name parts (ARR004 assembly). Staged layout
available (SST930 folder).

### 12.3 STCPRD -- Payment Detail

Opened input-only, keyed; chained per row on (Batch#, Seq#); 'M' lines summed. Layout NOT
staged.

### 12.4 MENUCTL -- System Control

Opened input; chained key 1 for header/footer text.

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_DETAIL_RECORD {
        numeric TeacherNumber PK
        numeric PaymentMonth PK
        numeric IncentiveMonth
        numeric BatchNumber
        numeric BatchSequence
        numeric FixedPay
        numeric CommissionPay
        numeric ComputedPay
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
    }
    PAYMENT_DETAIL {
        numeric BatchNumber PK
        numeric BatchSequence PK
        string PaymentCode
        numeric Amount
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    INCENTIVE_DETAIL_RECORD }o--|| TEACHER_MASTER : "belongs to"
    INCENTIVE_DETAIL_RECORD }o--o{ PAYMENT_DETAIL : "sums manual lines"
    SYSTEM_CONTROL ||--o{ INCENTIVE_DETAIL_RECORD : "screen header for"
```

---

## 13. Data Flow

```
STC873CL (month 999999 sentinel)
  |
  v
STC873 startup
  |-- read: MENUCTL   (screen text)
  |-- position: STCFIDL2 (highest-month default or supplied month)
  v
NEWOPT / LDSFLE (per month)
  |-- read: STCFIDL2  (sequential, month's rows)
  |-- chain: STCMST   (teacher name parts)
  |-- call: ARR004    (name assembly)
  |-- chain: STCPRD   (batch/seq -> 'M' lines -> Payable-Paid sum)
  v
SCRN1 display
  |-- validate: DAT507 / SGM525 / DAT506  (typed payment month)
  |-- Sel 'I' --> CALL STC874 (teacher, months)  [Not found]
  |-- Cmd02   --> CALL STC875 (99999, months)    [module S405]
```

No data is written anywhere by this module.

---

## 14. User Interface Analysis

### 14.1 SCRN1/SCRN2 -- Subfile Listing (STC873FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| (header) | System name, date/time | Output | Session header |
| (title) | "Fixed Pay Teacher Incentive Enquiry" | Text | Screen purpose |
| 4,28 | Payment Month ('    /  ' edit) | Input | The month to list |
| 6-7 | Two-line column headers | Text | Teacher grouping + '<-- Incentive -->' band hints |
| rows | Sel (CHECK(ER)), Teacher Number (yellow), Name, Payment Month (red), Incentive Month, LA Hrs From/To, Fixed Pay, Commission Pay, Computed Pay, Payable-Paid (red) | Output/selection | One incentive row |

### 14.2 SCRN3 -- Overlay

| Position | Item | Business meaning |
|---|---|---|
| (command line) | 'Cmd 01 = Return', 'Cmd 02 = Enq Detail By Tchr', 'Sel: I - View Details', 'Roll Keys to Page' | Commands |
| (footer) | System Control footer | Standard footer |
| 21,11 | Error message (red) | Validation failure text |

---

## 15. Reports

No reports are produced by this module.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| DAT508 | STC873 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | STC873 | Date format conversion | Available (CTLSRC, staged in _SUBPROGRAMS) |
| SGM525 | STC873 | Date validity check | Available (staged in _SUBPROGRAMS) |
| DAT506 | STC873 | Year-range check with message | Available (staged in _SUBPROGRAMS) |
| ARR004 | STC873 | Name assembly | Available (staged in _SUBPROGRAMS -- real source, 5709 bytes) |
| STC874 | STC873 (Sel 'I') | Per-teacher incentive detail | **Not found** (not staged) |
| STC875 | STC873 (Cmd02) | By-teacher enquiry (module S405) | Available (staged in its own module folder) |

### 16.2 Programs That Call This Module

| Program | Purpose |
|---|---|
| STC873CL | Menu entry point |

### 16.3 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| STC873FM | SCRN1, SCRN2, SCRN3 | Subfile control; subfile rows; overlay (command/footer/error) |

---

## 17. Error Handling

The program declares a 5-element compile-time error table, but the staged source ends
after the first entry (apparent truncation -- see Section 23). Visible handling:

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Payment month must be in YYYYMM format." | Payment month fails SGM525 |
| (DAT506) | Dynamic range message | Payment month outside the year range |

All other failure paths are silent (missing teacher -> blank name; unknown Sel ->
cleared; missing batch/seq -> Payable-Paid 0.00).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | NONE -- the CL performs no check; menu visibility + IBM i object authority only |
| Write authority | None -- all files opened read-only |
| Hand-offs | Literal sentinels (99999 teacher / 999999 month) carry intent; the callees must honour them |
| Failure behaviour | Validation errors on screen; all other failures silent |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC873CL, no auth]
    CLP --> MAIN[STC873 main program]
    MAIN --> DAT508[DAT508 current date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN --> SGM525[SGM525 date validity]
    MAIN --> DAT506[DAT506 year range]
    MAIN --> ARR004[ARR004 name assembly]
    MAIN --> STC874[STC874 per-teacher detail, Not found]
    MAIN --> STC875[STC875 by-teacher enquiry, module S405]
    MAIN -->|read| STCFIDL2[(STCFIDL2 over STCFID, read-only)]
    MAIN -->|read| STCMST[(STCMST teacher master)]
    MAIN -->|read| STCPRD[(STCPRD payment detail)]
    MAIN -->|read| MENUCTL[(MENUCTL system control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | STC873CL | 1 |
| 2 | STC873 | 2 |
| 3 | DAT506, DAT507, DAT508, SGM525, ARR004, STC874, STC875 | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[STC873FM screen file] --> RPG[STC873]
    CLP[STC873CL] --> RPG
    RPG --> STCFIDL2[STCFIDL2 incentive detail]
    RPG --> STCMST[STCMST teacher master]
    RPG --> STCPRD[STCPRD payment detail]
    RPG --> MENUCTL[MENUCTL]
    RPG --> ARR004[ARR004 name assembly]
    RPG --> STC874[STC874 detail, Not found]
    RPG --> STC875[STC875 by-teacher enquiry]
    RPG --> UTILS[DAT506, DAT507, DAT508, SGM525]
```

Dependencies NOT found in staging: STC874 (per-teacher detail program), STCFID/STCFIDL2
and STCPRD physical layouts. All others available.

---

## 21. Logical Architecture

- **Compilation model:** OPM, fixed-format RPG III. Simple-name references, no library
  qualification.
- **Screen processing:** work-station display file with subfile + roll keys + CHANGE
  reload; overlay records for the command line/footer/error.
- **Data access:** sequential read per month (STCFIDL2) with keyed chains (STCMST,
  STCPRD); read-only.
- **Error model:** screen-level message table; mostly silent failure paths.
- **Sharing:** date utilities, ARR004 name assembly, the incentive tables (with the
  by-teacher enquiry S405 and the maintenance family) are shared across the application.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including hand-offs |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 12.5 / 9A.5 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: two subroutines, no writes, but per-row double-chain (teacher + payment
  detail) inside the load loop, plus roll-key repositioning.

### 23.2 Notable Patterns

- Sentinel-driven defaults: 999999 (month) and 99999 (teacher) encode "not supplied" /
  "all".
- Live computation instead of stored totals: Payable-Paid is recomputed per row per load.
- Best-effort joins: missing teacher/adjustments degrade silently (blank name / 0.00).

### 23.3 Missing Documentation

- STCFID / STCFIDL2 / STCPRD physical layouts not staged; fields inferred from usage.
- STC874 (per-teacher detail) not staged -- Not found; its behaviour is undocumented.
- The menu option number for this module was not confirmed from source code.

### 23.4 Commented-out / Removed Code and Quirks

- **Truncated staged source:** STC873.RPG ends after the first error-table entry and
  within the load logic; statements after the truncation point cannot be documented.
  Everything in this document is traced to surviving staged text only. THE MOST
  SIGNIFICANT FINDING for this module -- re-trace against the live member.
- **Sentinel literals:** the KB handler passes literal 99999 to STC875; the CL passes
  999999 as the month. Both are magic numbers with no named constants.
- **Payable-Paid display edit:** right-aligned red 6,2 field with (L) -- the value is
  purely computed; nothing on screen marks it as derived.
- **ROLLUP(03) N55:** the roll-up key is only honoured when records are present.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| STCFID (via STCFIDL2) | Read (IF, keyed + sequential) | **Not found** (layout not staged; program runs against the live file) | Incentive detail rows; fields inferred |
| STCMST | Read (IF, keyed chain) | Available | Staged in 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| STCPRD | Read (IF, keyed chain) | **Not found** (layout not staged) | Payment detail; fields inferred |
| MENUCTL | Read | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| STC873 | This module | This module |
| STC873CL | CL controller | Available (staged with the module) |
| DAT506 | Year-range check | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date conversion | Available (CTLSRC, staged in _SUBPROGRAMS) |
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date validity check | Available (staged in _SUBPROGRAMS) |
| ARR004 | Name assembly | Available (staged in _SUBPROGRAMS -- real source) |
| STC874 | Per-teacher incentive detail (Sel 'I') | **Not found** |
| STC875 | By-teacher enquiry (Cmd02) | Available (staged in its own module folder -- S405) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC873FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in STC873) | -- |

### A.5 Summary

4 database files (2 available; STCFID/STCFIDL2 and STCPRD layouts NOT staged). 8 called
programs (7 available; STC874 Not found). 1 display file (staged). No printer files. No
authentication anywhere.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| STC873CL.CLP | 12 | 01_SOURCE_FILE\STC873_Fixed_Pay_Teacher_Incentive_Enq\STC873CL.CLP |
| STC873.RPG | truncated staging | 01_SOURCE_FILE\STC873_Fixed_Pay_Teacher_Incentive_Enq\STC873.RPG |
| STC873FM.dspf | 97 | 01_SOURCE_FILE\STC873_Fixed_Pay_Teacher_Incentive_Enq\STC873FM.DSPF |
| STCMST.pf (reference) | staged | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| ARR004.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\ARR004.rpg |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 STC873CL (1 called program)

| CALL target | Purpose | Where staged |
|---|---|---|
| STC873 | Main program (parms: teacher number, payment month 999999, incentive month) | This module |

### D.2 STC873 (active external calls)

| CALL target | Purpose | Availability |
|---|---|---|
| DAT508 | Current date with century | Available (_SUBPROGRAMS) |
| DAT507 | Date conversion | Available (_SUBPROGRAMS) |
| SGM525 | Date validity | Available (_SUBPROGRAMS) |
| DAT506 | Year range | Available (_SUBPROGRAMS) |
| ARR004 | Name assembly | Available (_SUBPROGRAMS) |
| STC874 | Per-teacher detail (Sel 'I') | **Not found** |
| STC875 | By-teacher enquiry (Cmd02, teacher 99999) | Available (S405 folder) |

### D.3 Summary Statistics

- Total database files opened: 4 (all read-only).
- Error messages visible: 1 of 5 declared (staged source truncated after entry 1).
- Called by: STC873CL (month 999999 default).
- Calls out: 2 sibling programs (STC874 Not found, STC875 available).

---

*End of STC873 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: STC873CL.CLP, STC873.RPG (truncated staging), STC873FM.DSPF plus staged reference layouts*
*Document standard: Business View v2 | December 2026*