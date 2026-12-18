# STC875 -- Fixed Pay Teacher Incentive-ByTchr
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

The Fixed Pay Teacher Incentive-ByTchr module (STC875) answers one question: for one
teacher -- or for ALL teachers -- what incentive batches exist in a payment month, and
what are the school and pay figures? It browses the Fixed Pay Teacher Incentive Detail
file (STCFID, via the enquiry logical STCFIDL2) with SETLL on (Teacher Number, Payment
Month) and READE forward while the teacher matches, resolves the header name from the
Teacher Master (via the shared SST508 name split), resolves each row's school short name
from the school table (when the row's school id is 0) or the school cross-reference
(otherwise), and computes the Payable-Paid column LIVE by summing the manual ('M' code)
adjustment amounts from the Payment Detail file (STCPRD).

The module is reached two ways: from the menu via STC875CL (teacher number optional --
blank means ALL teachers) and as the Cmd02 hand-off from the month enquiry STC873, which
passes the constant 99999 ("no teacher") and lands in browse-all mode. When a specific
teacher is passed, indicator 61 protects the teacher-number field on the display.

Notable findings: the CL controller performs NO authentication; the staged RPG source is
truncated after error-table entry 03; SST508 is staged only as a 3-line placeholder; the
listing is a pure browse (no Sel column, no drill-down); and five physical file layouts
(STCFID/STCFIDL2, TBLSTR, SFCSTR, STCPRD) are not staged.

The program targets the OPM compilation environment on IBM i (AS/400) and uses classic
fixed-format RPG III with subfile processing and roll keys.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC875CL.CLP | CL controller (parameter defaults + launch; no auth) | 01_SOURCE_FILE\STC875_Fixed_Pay_Teacher_Incentive_By_Teacher\STC875CL.CLP |
| STC875.RPG | Main RPG program (staged copy truncated after ERR entry 03) | 01_SOURCE_FILE\STC875_Fixed_Pay_Teacher_Incentive_By_Teacher\STC875.RPG |
| STC875FM.dspf | Display file (SCRN1-SCRN3) | 01_SOURCE_FILE\STC875_Fixed_Pay_Teacher_Incentive_By_Teacher\STC875FM.DSPF |
| STCMST.pf | Teacher Master layout (reference) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| SST508.rpg | Name-split program (STUB -- 3-line placeholder) | 01_SOURCE_FILE\_SUBPROGRAMS\SST508.rpg |

### 1.2 Scope

**In scope:** everything done by STC875CL and STC875 with the staged sources: parameter
handling, the 99999/blank "all teachers" convention, teacher/month validation, the
forward browse per (teacher, month), the dual school-name lookup, and the live
Payable-Paid computation.

**Out of scope:** STC873 (the month enquiry, module S404), SST508 internals (placeholder),
and the shared utilities (DAT506/507/508, SGM525), which are called, not re-documented.

---

## 2. Program Overview

### 2.1 STC875CL -- CL Controller

Declares two parameters and calls the RPG:
- &TCHR# (*DEC 5,0, no VALUE / 99999 convention per staged header) -- Teacher Number
- &WPYMN (*DEC 6,0, no VALUE) -- Payment Month

No RTVUSRPRF, no SGM580, no authority check of any kind.

### 2.2 STC875 -- By-Teacher Enquiry RPG

A fixed-format OPM RPG program (staged copy truncated after error-table entry 03). Main
characteristics:

- Opens the work-station display file STC875FM (with RRN mapping) and the database files
  MENUCTL, STCMST, TBLSTR, SFCSTR, STCFID/STCFIDL2 (renamed WTFIDL2), STCPRD -- all
  read-only.
- Accepts two parameters: WTCNUM (teacher number) and WTFPYM (payment month).
- At startup: SETOF 61. If WTCNUM <> 99999: SETON 61, chain STCMST, call SST508 for the
  header name split, and go to NEWOPT. Else: zero WTCNUM and SETGT *HIVAL + READP STCFID
  to take the highest payment month present as the default.
- NEWOPT: SETLL STCFIDL2 on (WTCNUM, WTFPYM), reset RRN/SAVRRN, SETON 50, run LDSFLE.
- Main loop: EXFMT SCRN1 (with the SCRN3 overlay); routes Cmd01 (END), validates the
  teacher number and payment month on Enter, honours roll keys (reposition + LDSFLE).
  There is NO selection scan (pure browse).
- Contains subroutines NEWOPT and LDSFLE.
- Error table: entries visible are ERR,1 (payment month format), ERR,2 (teacher number
  must not be blank), ERR,3 (teacher number not valid); later entries not visible in
  staging.

### 2.3 STC875FM -- Display File

Three record formats (24 rows x 80 columns), MSGLOC(24):

- **SCRN1** ('STC875', title "Fixed Pay Tchr Details Enquiry-By-Tchr#"): subfile control
  for SCRN2 (SFLSIZ 13, SFLPAG 12). Inputs: Teacher Number (row 4, col 23; highlighted
  and colour-forced when 61, i.e. protected, when a specific teacher was passed) with the
  teacher name output beside it (row 4, col 31, yellow) and the '(Blank for all)' hint
  (row 5, col 31); Payment Month (row 5, col 23, '    /  ' edit). Two-line headers
  (rows 7-8): 'Pay Incentive - Fixed <-- Incentive-->' / 'Month Month <--- School --->
  Batch#/Seq# Pay/Sch Payable Paid'.
- **SCRN2** (subfile record): Payment Month (red), Incentive Month (yellow), School Id /
  School Number, School short name (8A), birth-date Batch#/Seq# (blue), School Pay
  (3-decimal edit), Paid (pink, right-aligned), Payable-Paid (red, right-aligned, the
  computed column). NO Sel field.
- **SCRN3** (overlay): command line 'Cmd 01 = Return' and 'Roll Keys to Page'; System
  Control footer; ERROR message (row 21, col 11, red).

---

## 3. Functional Specification

### 3.1 STC875CL -- Parameter Setup and Launch

The controller declares the two parameters and calls STC875. No security check.

### 3.2 STC875 -- Startup and Mode Selection

1. SETOF 61.
2. If WTCNUM <> 99999 (a specific teacher was passed): SETON 61; chain STCMST on the
   teacher number; call SST508 with the name parts to build the header display name
   (WTCNAM); go to NEWOPT.
3. Else (99999 = "no teacher given", or blank): zero WTCNUM; SETGT *HIVAL + READP STCFID
   to take the highest payment month present as the default WTFPYM; proceed to NEWOPT.
4. NEWOPT: SETLL STCFIDL2 on (WTCNUM, WTFPYM), reset RRN/SAVRRN, SETON 50 (records
   present), run LDSFLE.

### 3.3 STC875 -- LDSFLE (Forward Browse per Teacher/Month)

Read STCFIDL2 forward (READE) while the record's teacher number matches WTCNUM (in
browse-all mode the loop covers the month's whole row set); per row until the month
changes or end-of-file:

1. Copy the row values: Payment Month, Incentive Month, School Id, School Number,
   birth-date Batch#/Seq#, School Pay (STFSFP), second pay figure (STFSPA) into the
   YTF* display fields.
2. Resolve the school display text:
   - School Id = 0: chain TBLSTR on the School Number; take STSHRT (short name).
   - Else: chain SFCSTR on (School Id, School Number); take SFLOSN.
   Missing reference -> blank name (no error).
3. Zero the Payable-Paid accumulator (YTFPAD); chain/read STCPRD on (STFBTH, STFBSQ);
   for each line with payment code 'M', ADD STPAMT; display the accumulator.
4. WRITESCRN2; advance RRN. Roll keys re-enter the load from the file's repositioned
   point, so pages roll through the row set.

### 3.4 STC875 -- Main Loop (SCRN1)

| Key / Condition | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Return | END. |
| Enter with a teacher number | Validate | Blank where one is required -> ERR,2 "Teacher Number must not be blank."; a number that does not chain STCMST -> ERR,3 "Teacher Number is not valid. Please check."; a valid number -> chain + SST508 name, NEWOPT reload. |
| Enter with a payment month | Validate | Non-zero: DAT507 conversion, SGM525 -> ERR,1 "Payment month must be in YYYYMM format."; DAT506 -> range message. Zero -> highest-month default. |
| Roll keys | Page | Reposition the file, reload via LDSFLE. |
| (no Sel scan) | -- | The subfile has no selection column; nothing else to process. |

---

## 4. Logical Application Structure

```
STC875CL (CL controller -- no auth)          STC873 Cmd02 (teacher 99999)
 |-- STC875            Main program  <---------------------+
      |-- SCRN1/2      Subfile listing: forward browse, 12 rows per page, roll keys
      |    |-- Cmd01   Return
      |    |-- Enter   Validate teacher number + payment month; reload
      |    |-- Roll    Reposition + reload
      |-- SCRN3        Overlay: command line, footer, error line
      |-- Reference joins (read-only)
      |    |-- STCMST  header name (via SST508 split)
      |    |-- TBLSTR  short name (school id = 0 path)
      |    |-- SFCSTR  short name (named-school path)
      |    |-- STCPRD  manual adjustments -> Payable-Paid
      |-- Listing data
      |    |-- STCFIDL2 (logical over STCFID)  SETLL + READE forward
      |-- Utilities
           |-- DAT506, DAT507, DAT508, SGM525, SST508
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The controller (menu) or STC873 Cmd02 starts the program with a teacher number (or
   the 99999/blank convention) and a payment month.
2. A given teacher gets header name resolution (SST508) and field protection (61);
   "all" mode zeroes the teacher and defaults the month to the highest present.
3. The listing reads forward for the teacher/month; each row resolves its school name via
   one of two files and sums manual payment details into Payable-Paid.
4. The user validates new inputs, pages with roll keys, or returns.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A1[Menu calls STC875CL, no auth] --> B[STC875 startup]
    A2[STC873 Cmd02 calls STC875 with teacher 99999] --> B
    B --> C{Teacher number given, not 99999?}
    C -- yes --> D[Set 61, chain STCMST, SST508 header name, NEWOPT]
    C -- no --> E[Zero teacher, default month from highest month in file]
    E --> F[NEWOPT: SETLL incentive file at teacher and month, reset subfile, records present on]
    D --> F
    F --> G[LDSFLE: READE forward while teacher matches]
    G --> H{School id on the row}
    H -- zero --> I[Chain school table for short name]
    H -- not zero --> J[Chain school cross-reference for short name]
    I --> K[Zero accumulator, chain payment detail on batch seq, sum M-code lines into Payable-Paid]
    J --> K
    K --> L[SCRN1 subfile: 12 rows per page, roll keys reposition]
    L --> M{User action}
    M -- Cmd01 Return --> N[End program]
    M -- Enter --> O{Teacher number valid? Month valid?}
    O -- no --> P[Error: teacher blank or not valid, or month format or range message] --> L
    O -- yes --> F
    M -- Roll keys --> Q[Reposition file, reload page] --> L
```

---

## 6. Decision Logic

### 6.1 Teacher-Number Sentinel Handling

99999 (and blank/zero) is the "no teacher given" marker: the program zeroes the number,
defaults the month to the highest present, and browses the whole month. A real number
turns on indicator 61 (protected teacher field) and resolves the header name.

### 6.2 Dual School Lookup

The row's School Id selects the lookup file: 0 -> TBLSTR (school table), otherwise SFCSTR
(cross-reference). Both yield a short name; a missing record leaves the name blank.

### 6.3 Payable-Paid Accumulation

Per row: YTFPAD = 0; chain STCPRD on the row's birth-date (Batch#, Seq#); only 'M'
(code) lines add STPAMT. School Pay (STFSFP) is displayed as stored; Payable-Paid is
never stored.

### 6.4 Forward-Only Browse

STCFIDL2 is positioned with SETLL and read with READE while the teacher matches -- there
is no key-set random access; roll keys reposition the file, not the subfile.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Listing displayed | Subfile loaded for a teacher/month (or whole month) | Startup; reload after validation | Cmd01 / re-validation |
| Teacher mode | Indicator 61 on; teacher field protected | Startup with a specific teacher | Program end |
| Browse-all mode | Teacher field editable, '(Blank for all)' hint | Startup with 99999/blank | Program end |
| Program ended | Return to menu or caller | Cmd01 | -- |

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: No Authentication in the Controller

STC875CL performs no security check; protection relies on the calling menu and IBM i
object authority.

Source: STC875CL.CLP (11-15 lines).

### BR-002: Teacher Number 99999 (or Blank) Means "All Teachers"

With 99999 the program zeroes the teacher number and defaults the payment month to the
highest present; with a real number it chains the Teacher Master, resolves the header
name via SST508 and protects the teacher field (indicator 61).

Source: STC875.RPG startup block.

### BR-003: Teacher Number and Payment Month Are Validated on Every Entry

Blank-required -> ERR,2; teacher not in the master -> ERR,3; month format -> ERR,1 +
DAT506 range.

Source: STC875.RPG main-loop validation block.

### BR-004: The Listing Reads Forward from the Teacher Number for One Month

SETLL on (teacher, month) then READE forward while the teacher matches; 12 rows per page
(SFLSIZ 13 / SFLPAG 12); roll keys reposition and reload.

Source: STC875.RPG NEWOPT/LDSFLE; STC875FM.DSPF SCRN1 keywords.

### BR-005: The School Name Comes from Two Paths

School Id = 0 -> TBLSTR short name; otherwise SFCSTR (School Id + School Number) short
name. Missing reference -> blank.

Source: STC875.RPG LDSFLE.

### BR-006: Payable-Paid Is Computed Live from Manual Payment Details

YTFPAD = 0 per row; chain STCPRD on (Batch#, Seq#); add STPAMT for every STPPCF = 'M'
line. School Pay is displayed as stored.

Source: STC875.RPG LDSFLE.

### BR-007: Pure Browse -- No Selection Column

SCRN2 has no Sel field; there is no drill-down from this listing.

Source: STC875FM.DSPF SCRN2; STC875.RPG main loop (no Sel scan).

### BR-008: All Database Access Is Read-Only

Every database file opened IF; no writes in this program.

Source: STC875.RPG file specs.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Open the By-Teacher Enquiry

**As a** payroll administrator, **I want to** open the enquiry from the menu (or arrive
via STC873 Cmd02), **so that** I can inspect incentive batches per teacher. P0.

**Acceptance Criteria:** no auth gate; a specific teacher gets header name + protected
field; 99999/blank opens browse-all mode with the month defaulted to the highest present.

**Business Rules Covered:** BR-001, BR-002

### US-002 | Browse One Teacher's Incentive Batches for a Month

**As a** payroll administrator, **I want to** list a teacher's batches, **so that** I see
everything feeding that teacher's pay. P0.

**Acceptance Criteria:** valid teacher + month loads the rows forward, 12 per page; roll
keys page; no rows -> empty listing.

**Business Rules Covered:** BR-003, BR-004

### US-003 | Browse ALL Teachers' Batches for a Month

**As a** finance reviewer, **I want to** leave the teacher blank and list the month,
**so that** I can reconcile every batch. P0.

**Acceptance Criteria:** blank/99999 browses the whole month; roll keys page 12 at a
time; empty file -> empty listing.

**Business Rules Covered:** BR-002, BR-004

### US-004 | Get Clear Errors for Bad Input

**As a** payroll administrator, **I want** immediate feedback on a bad teacher number or
month, **so that** I do not misread an empty listing. P0.

**Acceptance Criteria:** "Teacher Number must not be blank." / "Teacher Number is not
valid. Please check." / "Payment month must be in YYYYMM format." + range message, as
applicable; the listing is not reloaded on failure.

**Business Rules Covered:** BR-003

### US-005 | Understand the School, School Pay and Payable-Paid Columns

**As a** finance reviewer, **I want to** trust the columns, **so that** I can attribute
batches to schools and see what is payable. P0.

**Acceptance Criteria:** school short name resolves via TBLSTR (id 0) or SFCSTR (named);
School Pay is stored; Payable-Paid is the live sum of 'M' payment detail lines (0 when
none exist).

**Business Rules Covered:** BR-005, BR-006

---

## 9A. Embedded ERD (Business View)

> **Module:** Fixed Pay Teacher Incentive-ByTchr (STC875CL / STC875)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCFID (via logical STCFIDL2), STCMST, TBLSTR, SFCSTR, STCPRD, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

Six database files are accessed by the STC875 module, all READ-ONLY. The central entity is
the **Fixed Pay Teacher Incentive Detail** record (STCFID, read forward from the teacher
number via the enquiry logical STCFIDL2). Each row joins the **Teacher Master** (header
name), one of two school sources (**School Table** or **School Cross-Reference**,
depending on the row's school id), and the **Payment Detail** (manual adjustments summed
into Payable-Paid).

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Incentive Detail Record | STCFID (logical STCFIDL2) | SCSRC | Teacher Number + Payment Month (+ Batch# / Seq#) | Central -- READE forward per teacher/month; never written |
| Teacher Master | STCMST | SCSRC | Teacher Number (STCNUM) | Header name resolution (via SST508 split) |
| School Table | TBLSTR | SCSRC | School Number (STFSTR) | Short name when the row's school id = 0 |
| School Cross-Reference | SFCSTR | SCSRC | School Id + School Number | Short name when the row carries a school id |
| Payment Detail | STCPRD | SCSRC | Batch# + Seq# | Manual ('M') adjustment amounts summed into Payable-Paid |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

### 9A.2 Entity Definitions

**IMPORTANT:** the STCFID, STCFIDL2, TBLSTR, SFCSTR and STCPRD physical file definitions
are NOT staged anywhere in 01_SOURCE_FILE. The field lists below are INFERRED from RPG
field names and usage in STC875.RPG. STCMST is confirmed from the staged layout.

#### 9A.2.1 Incentive Detail Record (STCFID, via STCFIDL2)

One row per teacher per incentive batch. Read-only: SETLL on (Teacher Number, Payment
Month) then READE forward while the teacher matches.

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (key part) | Numeric 5,0 | Key 1 (inferred) | The browse filter |
| Payment Month | STFPYM | Numeric 6,0 (YYYYMM) | Key 2 (inferred) | The month being listed |
| Incentive Month | STFIYM | Numeric 6,0 (YYYYMM) | -- | Displayed |
| School Id | STFLID | Numeric 3,0 | -- | 0 -> school-table path; else cross-reference |
| School Number | STFSTR | Numeric 3,0 | -- | School lookup key |
| Batch Number (birth-date ref) | STFBTH | Numeric | -- | Keys the payment detail chain |
| Batch Sequence (birth-date ref) | STFBSQ | Numeric | -- | Keys the payment detail chain |
| Fixed School Pay | STFSFP | Numeric (6,2 area) | -- | Displayed as School Pay |
| (Second pay figure) | STFSPA | Numeric (6,2 area) | -- | Displayed (Paid column area) |

#### 9A.2.2 Teacher Master (STCMST)

Source: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | The typed/passed teacher number |
| First Name (Surname) | STFNAM | Character 12 | -- | Passed to SST508 |
| Middle or Last Name | STLNAM | Character 16 | -- | Passed to SST508 |
| Last or Maiden Name | STONAM | Character 16 | -- | Passed to SST508 |
| (Address, contact and audit fields) | STCAD1... | mixed | -- | Not used by STC875 |

#### 9A.2.3 School Table (TBLSTR)

Source: layout inferred from STC875.RPG usage (not staged).

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| School Number | STFSTR | Numeric | PK | From the incentive row |
| School Short Name | STSHRT | Character | -- | School column display |

#### 9A.2.4 School Cross-Reference (SFCSTR)

Source: layout inferred from STC875.RPG usage (not staged).

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| School Id | (key part 1) | Numeric 3,0 | Key 1 (inferred) | From the incentive row |
| School Number | (key part 2) | Numeric | Key 2 (inferred) | From the incentive row |
| School Short Name | SFLOSN | Character | -- | School column display |

#### 9A.2.5 Payment Detail (STCPRD)

Source: layout inferred from STC875.RPG usage (not staged).

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Batch Number | STFBTH | Numeric | Key 1 (inferred) | From the incentive row |
| Batch Sequence | STFBSQ | Numeric | Key 2 (inferred) | From the incentive row |
| Payment Code | STPPCF | Character 1 | -- | 'M' = manual adjustment (only code summed) |
| Amount | STPAMT | Numeric (6,2 area) | -- | Added to the accumulator per 'M' line |

#### 9A.2.6 System Control (MENUCTL)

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
| R-001 | Incentive Detail Record | Teacher Master | STCFID -> STCMST | Many-to-one, read-only | Confirmed | Teacher number chains the master for the header name (SST508 split). |
| R-002 | Incentive Detail Record | School Table | STCFID -> TBLSTR | Many-to-one, conditional | Confirmed | Used ONLY when the row's School Id = 0. |
| R-003 | Incentive Detail Record | School Cross-Reference | STCFID -> SFCSTR | Many-to-one, conditional | Confirmed | Used ONLY when the row's School Id is not 0. |
| R-004 | Incentive Detail Record | Payment Detail | STCFID -> STCPRD | Many-to-one per row, read-only | Confirmed | Batch#/Seq# chains STCPRD; only 'M' lines summed into Payable-Paid. |
| R-005 | Incentive Detail Record | Incentive Detail Record | STCFID -> STCFID | Sequence window | Confirmed | READE forward while the teacher matches (whole month in browse-all mode). |
| R-006 | Incentive Detail Record | System Control | STCFID -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | Every database file opened IF; no writes. |
| Dual school lookup | School Id = 0 -> TBLSTR; otherwise SFCSTR; missing records degrade to blank. |
| Computed column | Payable-Paid is the live sum of 'M' payment detail lines per row. |
| Teacher sentinel | 99999 (and blank/zero) = "all teachers"; indicator 61 protects the teacher field. |
| Forward-only browse | STCFIDL2 read with READE from the (teacher, month) position. |

### 9A.5 Figure 4 -- ERD

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_DETAIL_RECORD {
        numeric TeacherNumber PK
        numeric PaymentMonth PK
        numeric IncentiveMonth
        numeric SchoolId
        numeric SchoolNumber
        numeric BatchNumber
        numeric BatchSequence
        numeric SchoolPay
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleOrLastName
        string LastOrMaidenName
    }
    SCHOOL_TABLE {
        numeric SchoolNumber PK
        string SchoolShortName
    }
    SCHOOL_CROSS_REFERENCE {
        numeric SchoolId PK
        numeric SchoolNumber PK
        string SchoolShortName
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
    INCENTIVE_DETAIL_RECORD }o--o| SCHOOL_TABLE : "school id zero resolves via"
    INCENTIVE_DETAIL_RECORD }o--o| SCHOOL_CROSS_REFERENCE : "named school resolves via"
    INCENTIVE_DETAIL_RECORD }o--o{ PAYMENT_DETAIL : "sums manual lines"
    SYSTEM_CONTROL ||--o{ INCENTIVE_DETAIL_RECORD : "screen header for"
```

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | Teacher Number | Non-blank where required | "Teacher Number must not be blank." |
| V-002 | Teacher Number | Chains the Teacher Master | "Teacher Number is not valid. Please check." |
| V-003 | Payment Month (non-zero) | Valid calendar date (SGM525) | "Payment month must be in YYYYMM format." |
| V-004 | Payment Month (non-zero) | Year range (DAT506) | DAT506 dynamic message |
| V-005 | Payment Month = 0/blank | Validation skipped | Highest-month default applies |
| V-006 | Row school lookups | TBLSTR / SFCSTR chain | Name stays blank (no error) |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Teacher Filter | The teacher number the listing is filtered by (or "all"). | Typed at startup or on Enter; drives every reload. |
| Payment Month | The month the listing shows. | Typed or defaulted at startup. |
| Listing Rows | The browsed rows with school name and computed Payable-Paid. | Rebuilt by NEWOPT/LDSFLE. |
| Payable-Paid | Live sum of manual adjustments per row. | Recomputed per row per load. |
| Header Name | The teacher's display name (SST508 split). | Built once at startup in teacher mode. |

---

## 12. Database Analysis

### 12.1 STCFIDL2 / STCFID -- Fixed Pay Teacher Incentive Detail

Opened input-only. SETLL on (Teacher Number, Payment Month); READE forward while the
teacher matches. Layout NOT staged; fields inferred (see 9A.2.1).

### 12.2 STCMST -- Teacher Master

Opened input-only, keyed; chained for the given teacher's name parts (SST508 split).
Staged layout available (SST930 folder).

### 12.3 TBLSTR -- School Table

Opened input-only, keyed; chained when the row's School Id = 0 (short name STSHRT).
Layout NOT staged.

### 12.4 SFCSTR -- School Cross-Reference

Opened input-only, keyed; chained on (School Id, School Number) otherwise (short name
SFLOSN). Layout NOT staged.

### 12.5 STCPRD -- Payment Detail

Opened input-only, keyed; chained per row on (Batch#, Seq#); 'M' lines summed. Layout NOT
staged.

### 12.6 MENUCTL -- System Control

Opened input; chained key 1 for header/footer text.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_DETAIL_RECORD {
        numeric TeacherNumber PK
        numeric PaymentMonth PK
        numeric SchoolId
        numeric SchoolNumber
        numeric BatchNumber
        numeric BatchSequence
        numeric SchoolPay
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
    }
    SCHOOL_TABLE {
        numeric SchoolNumber PK
        string SchoolShortName
    }
    SCHOOL_CROSS_REFERENCE {
        numeric SchoolId PK
        numeric SchoolNumber PK
        string SchoolShortName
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
    INCENTIVE_DETAIL_RECORD }o--o| SCHOOL_TABLE : "school id zero resolves via"
    INCENTIVE_DETAIL_RECORD }o--o| SCHOOL_CROSS_REFERENCE : "named school resolves via"
    INCENTIVE_DETAIL_RECORD }o--o{ PAYMENT_DETAIL : "sums manual lines"
    SYSTEM_CONTROL ||--o{ INCENTIVE_DETAIL_RECORD : "screen header for"
```

---

## 13. Data Flow

```
STC875CL (teacher + month, as typed)   STC873 Cmd02 (teacher 99999 + months)
  |                                              |
  v                                              v
STC875 startup
  |-- chain: STCMST + call SST508  (teacher mode only; header name)
  |-- position: STCFID/STCFIDL2    (highest-month default in browse-all mode)
  v
NEWOPT / LDSFLE (forward browse)
  |-- read: STCFIDL2  (READE forward while teacher matches)
  |-- chain: TBLSTR   (school id = 0)  or  chain: SFCSTR (named school)
  |-- chain: STCPRD   (batch/seq -> 'M' lines -> Payable-Paid sum)
  v
SCRN1 display
  |-- validate: DAT507 / SGM525 / DAT506  (teacher number, payment month)
  v
Roll keys / Enter -> reposition and reload
```

No data is written anywhere by this module.

---

## 14. User Interface Analysis

### 14.1 SCRN1/SCRN2 -- Subfile Listing (STC875FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 4,23 | Teacher Number (protected blue when 61) | Input | The teacher filter; blank = all |
| 4,31 | Teacher name (yellow) | Output | Header name (SST508 split) |
| 5,31 | '(Blank for all)' | Text | Hint for browse-all mode |
| 5,23 | Payment Month ('    /  ' edit) | Input | The month to list |
| 7-8 | Two-line column headers | Text | Pay Incentive grouping + school/batch/pay column hints |
| rows | Payment Month (red), Incentive Month, School Id/Number, School short name, Batch#/Seq# (blue), School Pay, Paid (pink), Payable-Paid (red) | Output | One incentive batch row; NO Sel column |

### 14.2 SCRN3 -- Overlay

| Position | Item | Business meaning |
|---|---|---|
| (command line) | 'Cmd 01 = Return', 'Roll Keys to Page' | Commands |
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
| DAT508 | STC875 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | STC875 | Date format conversion | Available (CTLSRC, staged in _SUBPROGRAMS) |
| SGM525 | STC875 | Date validity check | Available (staged in _SUBPROGRAMS) |
| DAT506 | STC875 | Year-range check with message | Available (staged in _SUBPROGRAMS) |
| SST508 | STC875 | Header name split | **Stub only** (3-line placeholder staged; real source at BIBASSRC/SCSRC/SST508.RPG) |

### 16.2 Programs That Call This Module

| Program | Teacher Number Passed | Purpose |
|---|---|---|
| STC875CL | (as typed) | Menu entry point |
| STC873 (Cmd02) | 99999 (literal) | By-teacher hand-off from the month enquiry (module S404) |

### 16.3 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| STC875FM | SCRN1, SCRN2, SCRN3 | Subfile control; subfile rows; overlay (command/footer/error) |

---

## 17. Error Handling

The program declares a compile-time error table; the staged source is truncated after
entry 03 (apparent truncation -- see Section 23). Visible handling:

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Payment month must be in YYYYMM format." | Payment month fails SGM525 |
| ERR,2 | "Teacher Number must not be blank." | Teacher number blank where required |
| ERR,3 | "Teacher Number is not valid. Please check." | Teacher number does not chain STCMST |
| (DAT506) | Dynamic range message | Payment month outside the year range |

All other failure paths are silent (missing school reference -> blank name; missing
batch/seq -> Payable-Paid 0.00).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | NONE -- the CL performs no check; menu visibility + IBM i object authority only |
| Field protection | Indicator 61 protects the Teacher Number field when a specific teacher was passed |
| Write authority | None -- all files opened read-only |
| Failure behaviour | Validation errors on screen; all other failures silent |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC875CL, no auth]
    STC873[STC873 Cmd02, teacher 99999] --> MAIN[STC875 main program]
    CLP --> MAIN
    MAIN --> DAT508[DAT508 current date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN --> SGM525[SGM525 date validity]
    MAIN --> DAT506[DAT506 year range]
    MAIN --> SST508[SST508 name split, stub in staging]
    MAIN -->|read| STCFIDL2[(STCFIDL2 over STCFID, read-only)]
    MAIN -->|read| STCMST[(STCMST teacher master)]
    MAIN -->|read| TBLSTR[(TBLSTR school table)]
    MAIN -->|read| SFCSTR[(SFCSTR school cross-reference)]
    MAIN -->|read| STCPRD[(STCPRD payment detail)]
    MAIN -->|read| MENUCTL[(MENUCTL system control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu / STC873 Cmd02 | 0 |
| 1 | STC875CL (menu route only) | 1 |
| 2 | STC875 | 2 |
| 3 | DAT506, DAT507, DAT508, SGM525, SST508 | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[STC875FM screen file] --> RPG[STC875]
    CLP[STC875CL] --> RPG
    STC873[STC873 Cmd02 hand-off] --> RPG
    RPG --> STCFIDL2[STCFIDL2 incentive detail]
    RPG --> STCMST[STCMST teacher master]
    RPG --> TBLSTR[TBLSTR school table]
    RPG --> SFCSTR[SFCSTR school cross-reference]
    RPG --> STCPRD[STCPRD payment detail]
    RPG --> MENUCTL[MENUCTL]
    RPG --> SST508[SST508 name split, stub]
    RPG --> UTILS[DAT506, DAT507, DAT508, SGM525]
```

Dependencies NOT found in staging: STCFID/STCFIDL2, TBLSTR, SFCSTR and STCPRD physical
layouts; SST508 real source (placeholder only). All others available.

---

## 21. Logical Architecture

- **Compilation model:** OPM, fixed-format RPG III. Simple-name references, no library
  qualification.
- **Screen processing:** work-station display file with subfile + roll keys; overlay
  records for the command line/footer/error; no selection scan.
- **Data access:** SETLL + READE forward (STCFIDL2) with keyed chains (STCMST, TBLSTR,
  SFCSTR, STCPRD); read-only.
- **Error model:** screen-level message table; mostly silent failure paths.
- **Sharing:** date utilities, SST508 name split, the incentive tables (with STC873 and
  the maintenance family) are shared across the application.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including both entry routes |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from both entry routes |
| 4 | diagrams/fig4_erd.jpg | 12.7 / 9A.5 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: two subroutines, no writes, but a per-row TRIPLE lookup (school + payment
  detail) inside the forward browse loop, plus the mode branch (teacher vs browse-all).

### 23.2 Notable Patterns

- Sentinel-driven modes: 99999 = "all teachers" (shared convention with STC873 Cmd02);
  the CL passes no defaults, the RPG handles both routes.
- Live computation instead of stored totals: Payable-Paid is recomputed per row per load.
- Best-effort joins: missing school/payment references degrade silently (blank name /
  0.00).

### 23.3 Missing Documentation

- STCFID / STCFIDL2 / TBLSTR / SFCSTR / STCPRD physical layouts not staged; fields
  inferred from usage.
- SST508 real source not staged (3-line placeholder) -- header name behaviour is
  Unable to determine from source code.
- The menu option number for this module was not confirmed from source code.

### 23.4 Commented-out / Removed Code and Quirks

- **Truncated staged source:** STC875.RPG ends after error-table entry 03; statements
  after the truncation point cannot be documented. Everything in this document is traced
  to surviving staged text only. THE MOST SIGNIFICANT FINDING for this module -- re-trace
  against the live member.
- **Logical rename:** STCFIDL2 is renamed WTFIDL2 in the RPG's F-spec; the live logical's
  definition (key list, path) is not staged.
- **Sentinel literals:** 99999 (teacher) is a magic number shared with STC873's Cmd02
  hand-off; no named constants.
- **Payable-Paid display:** right-aligned red field with (M) markers in the DSPF -- the
  value is purely computed; nothing on screen marks it as derived.
- **Indicator 61 dual role:** set from the mode parameter at startup AND used by the DSPF
  to protect the teacher-number field; the browse-all route keeps it off so the field
  stays editable.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| STCFID (via STCFIDL2) | Read (IF, SETLL + READE) | **Not found** (layout not staged) | Incentive rows; fields inferred |
| STCMST | Read (IF, keyed chain) | Available | Staged in 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| TBLSTR | Read (IF, keyed chain) | **Not found** (layout not staged) | School table; fields inferred |
| SFCSTR | Read (IF, keyed chain) | **Not found** (layout not staged) | School cross-reference; fields inferred |
| STCPRD | Read (IF, keyed chain) | **Not found** (layout not staged) | Payment detail; fields inferred |
| MENUCTL | Read | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| STC875 | This module | This module |
| STC875CL | CL controller | Available (staged with the module) |
| DAT506 | Year-range check | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date conversion | Available (CTLSRC, staged in _SUBPROGRAMS) |
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date validity check | Available (staged in _SUBPROGRAMS) |
| SST508 | Header name split | **Stub only** (real source: BIBASSRC/SCSRC/SST508.RPG) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC875FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in STC875) | -- |

### A.5 Summary

6 database files (2 available; 4 layouts NOT staged). 6 called programs (5 available;
SST508 stub only). 1 display file (staged). No printer files. No authentication anywhere.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| STC875CL.CLP | ~15 | 01_SOURCE_FILE\STC875_Fixed_Pay_Teacher_Incentive_By_Teacher\STC875CL.CLP |
| STC875.RPG | truncated staging (after ERR entry 03) | 01_SOURCE_FILE\STC875_Fixed_Pay_Teacher_Incentive_By_Teacher\STC875.RPG |
| STC875FM.dspf | 104 | 01_SOURCE_FILE\STC875_Fixed_Pay_Teacher_Incentive_By_Teacher\STC875FM.DSPF |
| STCMST.pf (reference) | staged | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| SST508.rpg (STUB) | 3 | 01_SOURCE_FILE\_SUBPROGRAMS\SST508.rpg |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 STC875CL (1 called program)

| CALL target | Purpose | Where staged |
|---|---|---|
| STC875 | Main program (parms: teacher number, payment month) | This module |

### D.2 STC875 (active external calls)

| CALL target | Purpose | Availability |
|---|---|---|
| DAT508 | Current date with century | Available (_SUBPROGRAMS) |
| DAT507 | Date conversion | Available (_SUBPROGRAMS) |
| SGM525 | Date validity | Available (_SUBPROGRAMS) |
| DAT506 | Year range | Available (_SUBPROGRAMS) |
| SST508 | Header name split (teacher mode) | **Stub only** |

### D.3 Summary Statistics

- Total database files opened: 6 (all read-only).
- Error messages visible: 3 (table truncated after entry 03 in staging).
- Called by: STC875CL (menu), STC873 Cmd02 (teacher 99999).
- Pure browse: no Sel scan, no writes, no reports.

---

*End of STC875 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: STC875CL.CLP, STC875.RPG (truncated staging), STC875FM.DSPF plus staged reference layouts*
*Document standard: Business View v2 | December 2026*