# SXM517 -- Exam Fee Enquiry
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.6 |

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

The Exam Fee Enquiry module (SXM517) lets an authorised user review the examination fee
table. For an exam grade code (optional -- blank starts at the beginning of the grade
master) and a status filter (A = Active, I = Inactive, blank = All, default 'A'), the
module lists every examination fee record from the positioning point to the end of the
file, showing the grade, description, fee start date, fee end date, the GST-adjusted fee
total, and the fee record status.

The fee total is the sum of four fee components on the fee record, adjusted by the
record's GST flag: 'N'/blank adds the current GST rate (fetched once at startup from the
shared GETGST program using the company alpha value from OPTIONS key 7503 and the current
date/century from INVDAT RRN 1); 'Y' means the fee already includes GST (shown unchanged);
'A' means no GST applies (external-body collections such as ABRSM, shown unchanged).

This is a pure enquiry: no selection column, no update, no delete, no return value. The
module runs as fixed-format OPM RPG III under a School User security gate (SGM580, type
'SCH', minimum level 1) applied by the CL controller.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM517CL.CLP | CL controller (SGM580 gate + launch) | 01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517CL.CLP |
| SXM517.RPG | Main RPG program (299 lines) | 01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517.RPG |
| SXM517FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517FM.DSPF |
| OPTIONS.pf | Options file layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf |
| INVDAT.pf | Date control layout (reference) | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DAT508.rpg | Screen date utility (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| GETGST.rpg | GST rate utility (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\GETGST.rpg |

### 1.2 Scope

**In scope:** everything done by SXM517CL and SXM517 with the staged sources, including
the authentication gate, the GST-rate fetch, the grade-code positioning, the status and
date filters, the GST-adjusted fee arithmetic, and the paging/reload behaviour.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical/logical
file definitions of SGMGRDL1 and SGMEXF (including the meanings of the four fee component
fields), and the internal behaviour of GETGST beyond its call contract.

---

## 2. Program Overview

### 2.1 SXM517CL -- CL Controller

The controller performs the standard School User gate:

1. Declares the SGM580 parameter variables, including &MINLVL = 1 and &PRGNM = 'SXM517'.
2. Retrieves the current IBM i user profile (RTVUSRPRF &ASUSR).
3. Calls SGM580 with program type 'SCH', the user profile, minimum level 1; SGM580
   returns the internal user number (&INNBR), user level, school number, and special
   level. If &CANCOD is not 'OK', the program ends silently.
4. Calls SXM517 passing the internal user number (&INNBR).

### 2.2 SXM517 -- Examination Fee Enquiry RPG

A fixed-format OPM RPG program (299 lines staged). Main characteristics:

- Opens the work-station display file SXM517FM and the database files MENUCTL (system
  header), SGMGRDL1 (Examination Grade Master, keyed), SGMEXF (Examination Fee records,
  keyed), OPTIONS (options, keyed), INVDAT (date control). All database files are opened
  for input only.
- Accepts one parameter: INNBR (5-digit numeric, the internal user number) -- never used
  by the program.
- Initialisation: reads the system control record (chain key 1); calls DAT508 for the
  screen date with century; converts it with DAT507 (DMY -> YMD) into the internal system
  date SDATE; chains OPTIONS key 7503 for the company alpha value (blank when missing);
  runs the RTRGST subroutine (chains INVDAT RRN 1 for the current date/century; calls
  GETGST for the rate; stores the rate divided by 100); defaults the status filter GSTS
  to 'A'; runs NEWOPT to position and load.
- Main loop (EXFMT on SCRN1 with subfile SCRN2, SFLSIZ 15 / SFLPAG 14) routing on the
  command keys and the change indicator.
- Two subroutines: NEWOPT (resolve the grade number, reposition, clear and reload) and
  LDSFLE (read the grade master forward to end of file, read each grade's fee records,
  apply the status/date filters, compute the GST-adjusted total, write subfile rows).
- One error message in the compile-time table: the status-filter message.

### 2.3 SXM517FM -- Display File

Three record formats:

- **SCRN1** (control record, SFLCTL of SCRN2, SFLSIZ 15 / SFLPAG 14): header 'SXM517'
  (row 1, col 2), centred system name (row 1), 'Date:' + current date (row 1), title
  'Examination Fee Enquiry' (row 2), 'Time:' + current time (row 2), column headers
  (rows 6-7: Grade / Description / Date / Date / (w.- GST) / Status), and two input
  fields: Exam Grade Code (GRDCDE, 8 chars, row 3 col 21, check-validated, red when
  indicator 21) with the resolved grade number display (INCDE, 6-digit zero-edited, row 3
  col 30), and Exam Grade Status (GSTS, 1 char, row 4 col 21, yellow when indicator 22)
  with hint "( A=Active, I=Inactive, Blank=All )" (row 4, col 23). Command keys: CF01
  (Cmd01), ROLLUP(03) gated on N55, CHANGE(02) change detection.
- **SCRN2** (subfile detail row): Grade Code (SXMGNM, 8 chars, red), Description (EXMDSC,
  33 chars), Fee Start Date (FEESDT, 8-digit with '  /  /    ' separators, pink), Fee End
  Date (ENDDTE, 8-digit with separators, blue), Fee Total (TOTFEE, 6-digit 2-decimal,
  yellow, edit code 3), Fee Status (SXESTS, 1 char, white). Hidden fields: SXEEDT,
  SXENDT (raw dates), WXMGNU (chain working field). There is NO Sel column.
- **SCRN3** (overlay): error message line (row 22, col 9, red, 60 chars), screen footer
  from System Control (row 23), command-key labels: 'Cmd 01 = Return' (row 24, col 2),
  'Roll Keys to Page' (row 24, col 63).

---

## 3. Functional Specification

### 3.1 SXM517CL -- User Authentication and Program Launch

When the user selects the module from the menu, the controller retrieves the IBM i user
profile and calls SGM580 (program type 'SCH', minimum level 1, program name 'SXM517'). If
the returned code is not 'OK', the program ends without any message. Otherwise SXM517 is
launched with the internal user number.

### 3.2 SXM517 -- Initialisation (before the loop)

1. Zeros GRDNUM and STRDTE (both unused afterwards), sets SCRNSZ = 14 (unused -- see
   Section 23.4).
2. Reads the system control record (chain key 1) for the screen header/footer text.
3. Calls DAT508 for the screen date with century (SCDATE); converts it with DAT507
   (DMY -> YMD) into SDATE, the internal comparison date.
4. Chains OPTIONS key 7503: when found, VCODE = CTLQAL (company alpha value); when not
   found, VCODE = blank.
5. Runs RTRGST: chains INVDAT RRN 1 -- when found, QDATE = DATCUR (current date, YMD) and
   ICENT = DATCEN (current century); then calls GETGST with VCODE, ICENT, QDATE, the rate
   output (IRATE), and a validity flag (IVALID = 1). GSTRAT = IRATE; when non-zero,
   GST = GSTRAT / 100, else GST = 0.
6. Defaults the status filter GSTS to 'A'.
7. Runs NEWOPT to position and load the first listing pass.

### 3.3 SXM517 -- Main Loop and Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return) | Exit | Zeros GRDNUM/STRDTE and ends. Nothing is returned. |
| Enter (every pass) | Validate status | GSTS must be 'A', 'I', or blank; else the status message is shown, indicator 22 highlights the field, and the screen redisplays. |
| Enter with field changes | Reload | Change indicator 02 -> NEWOPT (reposition at the current grade code, reload). |
| Roll-Up | Reload + load | Indicator 03 -> NEWOPT then LDSFLE (repositions at the current grade code and loads again). |
| Enter (no changes) | Read-only scan | If the subfile has rows (N51), the program reads the loaded rows (READC) and processes nothing -- there is no selection function -- then redisplays. |

### 3.4 SXM517 -- Positioning and Load (NEWOPT / LDSFLE)

NEWOPT:

1. Chains SGMGRDL1 on the entered grade code. When found (N99), INCDE = the record's
   grade number (SXMGNU) -- the numeric value displayed beside the code field. When not
   found (indicator 99), INCDE = 0.
2. SETLL SGMGRDL1 on the grade code (positions at the code or the next higher existing
   code).
3. Clears the subfile (indicator 50), writes SCRN1, clears indicators 50/51/55, and runs
   LDSFLE.

LDSFLE (the page-size DO loop is commented out -- see Section 23.4):

1. Reads SGMGRDL1 forward (end-of-file indicator 55). While records are read:
2. Copies the grade's number to the fee chain field (WXMGNU = SXMGNU) and the description
   to the display field (EXMDSC = SXMGDS).
3. SETLL SGMEXF on the grade number, then loops (AGAIN): READE SGMEXF; when a fee record
   is found:
   - **Status filter (only when GSTS is not blank):**
     - GSTS = 'A': skip the fee record when its status (SXESTS) is 'I'; skip when its end
       date (SXENDT) is non-zero and earlier than SDATE (expired).
     - GSTS = 'I': include when SXESTS = 'I'; otherwise skip when the end date is zero or
       today or later -- i.e. include only records with a non-zero end date earlier than
       today (expired through date alone).
   - **Dates:** FEESDT = DAT507(SXEEDT, YMD -> DMY); ENDDTE = DAT507(SXENDT, YMD -> DMY).
   - **Fee total:** TOTAMT = SXEEXM + SXEFAC + SXEMIS + SXEEXR. Then by GST flag
     (SXEGST): 'N' or blank -> TOTFEE = TOTAMT + (TOTAMT x GST) with the GST portion
     truncated to 2 decimals; 'Y' -> TOTFEE = TOTAMT; 'A' -> TOTFEE = TOTAMT.
   - Sets indicator 33 when the fee record's end date is non-zero and earlier than SDATE
     (expired) -- no screen field uses indicator 33 in the staged DSPF.
   - Sets indicator 51 (subfile has records), increments the row counter, writes SCRN2,
     and loops for the next fee record of the same grade.
4. When the grade master reaches end of file, the load stops.

### 3.5 SXM517 -- Exit

Cmd01 ends the program (SETON LR, RETRN). There is no selection, no detail view, and no
return value: the single parameter (the user number) is input-only in practice.

---

## 4. Logical Application Structure

```
SXM517CL (CL controller)
 |-- SGM580            School User authentication (type SCH, MINLVL = 1, PRGNM = SXM517)
 |-- SXM517            Main screen program (parm: internal user number -- unused)
 |-- SXM517 internals
      |-- Initialisation
      |    |-- MENUCTL        Screen header/footer (chain key 1)
      |    |-- DAT508         Screen date with century
      |    |-- DAT507         DMY -> YMD conversion (system date SDATE)
      |    |-- OPTIONS        Company alpha value (chain key 7503 -> VCODE)
      |    |-- INVDAT         Current date/century (chain RRN 1 -> QDATE, ICENT)
      |    |-- GETGST         GST rate fetch (VCODE, ICENT, QDATE -> IRATE; /100 -> GST)
      |    |-- GSTS default 'A'
      |-- SCRN1/2/3    Grade code + status filter + subfile listing + error/footer overlay
      |-- Cmd01        Exit (nothing returned)
      |-- Enter        Status validation; change -> NEWOPT reload; else read-only subfile scan
      |-- Roll-Up      NEWOPT + LDSFLE reload
      |-- NEWOPT       CHAIN SGMGRDL1 (grade number -> INCDE); SETLL; clear + reload
      |-- LDSFLE       Read grades to EOF; per grade READE fees; status/date filter;
      |                TOTAMT = 4 components; GST flag treatment; DAT507 dates; WRITESCRN2
      |-- Files read
      |    |-- SGMGRDL1  Examination Grade Master (chain + positioned sequential)
      |    |-- SGMEXF    Examination Fee records (SETLL/READE per grade)
      |    |-- OPTIONS, INVDAT, MENUCTL  (reference reads)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects the module from the menu. SXM517CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently.
2. SXM517 fetches the GST rate once (OPTIONS company value, INVDAT current date/century,
   GETGST rate / 100), defaults the status filter to 'A', and runs the first load.
3. The listing positions at the entered grade code (or the beginning), reads the grade
   master forward to end of file, and for each grade reads its fee records, applying the
   status/date filter and the GST-adjusted total.
4. The user reviews the fee records, changes the grade code or status filter (Enter
   reloads after status validation), or presses Roll-Up (reposition + reload).
5. Cmd01 exits. There is no selection function.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Fee Enquiry] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM517: fetch GST rate from OPTIONS, INVDAT, GETGST]
    D --> E[Status filter defaults to A, NEWOPT positions at grade code or beginning]
    E --> F[Load fee rows to end of file with status and date filters, GST-adjusted totals]
    F --> G[SCRN1/SCRN2: fee listing opens]
    G --> H{User action}
    H -- Cmd01 Return --> I[Program ends]
    H -- Edit grade code or status, Enter --> J{Status is A, I, or blank?}
    J -- no --> K[Error: key in A, I or Blank only, highlight, redisplay] --> G
    J -- yes --> L[NEWOPT: resolve grade number, reposition, reload listing] --> G
    H -- Roll-Up --> M[NEWOPT plus LDSFLE reload] --> G
    H -- Enter, no changes --> N[Read subfile rows, process nothing, redisplay] --> G
```

---

## 6. Decision Logic

### 6.1 Status Filter

Three branches drive every listed row: 'A' excludes inactive (SXESTS = 'I') and expired
(non-zero end date before today) records; 'I' includes inactive records and
date-expired-but-not-inactive records (non-zero end date before today), excluding records
with no end date and no inactive status; blank applies no filter at all.

### 6.2 GST Treatment

Three branches per fee record: 'N'/blank adds the GST portion (component sum x rate,
truncated to 2 decimals) to the component sum; 'Y' passes the component sum through
(fee already includes GST); 'A' passes the component sum through with no GST (external
collection). Any other flag value leaves TOTFEE untouched from its previous state (the
three IF branches do not cover it -- see Section 23.4).

### 6.3 Reload vs Read-Only Scan

The change indicator (02) forces a NEWOPT reload; the Roll-Up indicator (03) forces
NEWOPT + LDSFLE; a plain Enter with no changes runs the (dead) read-only subfile scan.

### 6.4 Grade Code Resolution

The grade code is chained, not validated: found -> the numeric grade number is displayed
(INCDE); not found -> INCDE = 0 and the SETLL still positions at the next existing code.
No message is raised either way.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Listing loaded | Subfile shows the fee rows for the current criteria | Program start; after every reload | Any user action |
| Criteria edited | Grade code / status changed by the user | User input | Enter validation + reload |
| Status rejected | Status holds an invalid value | Enter with invalid status | Corrected Enter |
| Program ended | Return to menu | Cmd01 | -- |

Screen state note: a reload clears the subfile (indicator 50) and rewrites rows, so the
listing always reflects the current criteria. There are no Sel marks (no Sel column).

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. SXM517CL calls
SGM580 (program type 'SCH', minimum level 1, program name 'SXM517') before launching
SXM517; on failure the program ends silently.

Source: SXM517CL.CLP lines 12-23.

### BR-002: The Internal User Number Is Passed but Not Used

The controller passes the internal user number (INNBR) to SXM517, but the program never
uses it: there is no per-user or per-school filtering. Any authorised user sees the whole
fee table.

Source: SXM517CL.CLP line 29; SXM517.RPG line 48 (no further INNBR reference).

### BR-003: GST Rate Is Fetched Once at Startup

The module fetches the GST rate from GETGST using the company alpha value from OPTIONS
(key 7503; blank when the record is missing) and the current date/century from INVDAT
(RRN 1). The rate is stored divided by 100; a zero rate leaves the GST factor at zero.

Source: SXM517.RPG lines 70-80 and subroutine RTRGST lines 273-292.

### BR-004: Status Filter Defaults to Active

The Exam Grade Status filter defaults to 'A'. Accepted values: 'A', 'I', blank.

Source: SXM517.RPG line 82; DSPF hint at (4,23).

### BR-005: Status Filter Must Be A, I, or Blank

Any other value is rejected on every Enter with "Please key in A=Active, I-Inactive or
Blank only !" and the field highlighted.

Source: SXM517.RPG lines 98-104; error table line 299.

### BR-006: The Listing Starts at the Entered Grade Code (or the Beginning)

The grade code is optional and not validated. When found, the resolved numeric grade
number is displayed and the listing positions at the code; when not found, the resolved
number is zeroed and positioning still happens. Blank starts at the beginning.

Source: SXM517.RPG subroutine NEWOPT lines 144-157.

### BR-007: Active Filter -- Only Current, Non-Expired Fee Records

With 'A': list fee records whose status is not 'I' and whose end date is zero or today
or later.

Source: SXM517.RPG lines 184-192.

### BR-008: Inactive Filter -- Only Inactive or Expired Fee Records

With 'I': list fee records whose status is 'I' (any dates), plus records with a non-zero
end date earlier than today. Records with no end date and no inactive status are never
listed.

Source: SXM517.RPG lines 197-209.

### BR-009: Blank Filter -- No Status Filtering

With blank: every fee record from the positioning point is listed.

Source: SXM517.RPG lines 180-209 (filter block inside GSTS IFNE *BLANK).

### BR-010: The Fee Total Is the Sum of Four Fee Components

TOTAMT = SXEEXM + SXEFAC + SXEMIS + SXEEXR. Component business meanings beyond the field
names: Unable to determine from source code (SGMEXF not staged).

Source: SXM517.RPG lines 227-229.

### BR-011: GST Treatment Depends on the Fee Record's GST Flag

'N'/blank: display total = component sum + GST portion (sum x rate, 2 decimals). 'Y':
display total = component sum (fee includes GST). 'A': display total = component sum (no
GST -- external-body collection, e.g. ABRSM for SSO, per the 14/11/2012 modification).

Source: SXM517.RPG lines 231-246; header comments lines 20-27.

### BR-012: Fee Dates Are Shown as Day/Month/Year

SXEEDT and SXENDT (YMD) are converted to DMY by DAT507 for display.

Source: SXM517.RPG lines 211-225.

### BR-013: The Listing Reads to End of File -- No Page Cap in the Load Loop

The 14-row page-size DO loop is commented out in the staged source; LDSFLE reads the
grade master to end of file in one pass. The display still shows 14 rows per page
(SFLPAG 14).

Source: SXM517.RPG line 164 (commented-out DO), lines 166-264; DSPF SFLSIZ/SFLPAG.

### BR-014: Cmd01 Exits; There Is No Selection Function

No Sel column, no Accept key, no return value. The mainline reads the loaded rows but
processes nothing.

Source: SXM517.RPG lines 92-96, 126-135; DSPF (CF01 only; no SEL field).

### BR-015: Change Detection Reloads; Roll-Up Reloads Plus Loads Again

Change (02) -> NEWOPT. Roll-Up (03) -> NEWOPT + LDSFLE.

Source: SXM517.RPG lines 109-121; DSPF CHANGE(02), ROLLUP(03).

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Secure Access to the Fee Enquiry

**As a** School administration user,
**I want to** be sure that only authorised staff can open the examination fee enquiry,
**so that** fee structures are only visible to authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users with
  a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the controller passes the
  resolved internal user number to the program and the screen opens with the status filter
  defaulted to 'A'.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given a user is authorised, then the whole fee table is visible: the internal user
  number is passed but never used for filtering (BR-002).

**Business Rules Covered:** BR-001, BR-002, BR-004

### US-002 | List Examination Fee Records for a Grade

**As a** Exam administration user,
**I want to** list the examination fee records starting from a grade code,
**so that** I can review the fees configured for that grade.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a blank grade code, then the listing starts at the beginning of the grade master.
- Given an existing grade code, then the numeric grade number is displayed beside the
  field and the listing positions at that code.
- Given a non-existent grade code, then the resolved number is zeroed and the listing
  positions at the next existing code -- no error.
- Given each listed row, then it shows grade code, description, fee start date, fee end
  date, GST-adjusted fee total, and fee status.
- Given the load, then it reads to end of file in one pass (page cap commented out).

**Business Rules Covered:** BR-006, BR-010, BR-012, BR-013

### US-003 | Read the GST-Adjusted Fee Total

**As a** Fee administration user,
**I want to** see each fee record's total the way the customer would be charged,
**so that** I can verify what the fee looks like with GST applied.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a fee record, then the total starts from the sum of the four components.
- Given GST flag 'N' or blank, then the total adds the GST portion (sum x rate, 2
  decimals).
- Given GST flag 'Y', then the total is the component sum unchanged (fee includes GST).
- Given GST flag 'A', then the total is the component sum unchanged (no GST).
- Given startup, then the rate was fetched once from GETGST with the OPTIONS company
  value and the INVDAT current date/century.
- Given the component business meanings: Unable to determine from source code.

**Business Rules Covered:** BR-003, BR-010, BR-011

### US-004 | Filter by Grade Status

**As a** Exam administration user,
**I want to** filter the fee listing by grade status -- Active, Inactive, or All,
**so that** I only see the fee records relevant to my question.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given the screen opens, then the filter defaults to 'A'.
- Given 'A', then only non-inactive, non-expired records are listed.
- Given 'I', then only inactive records plus date-expired records are listed.
- Given blank, then every record is listed.
- Given any other value, then "Please key in A=Active, I-Inactive or Blank only !" is
  shown, the field is highlighted, and no reload occurs.

**Business Rules Covered:** BR-004, BR-005, BR-007, BR-008, BR-009

### US-005 | Page Through the Fee Listing and Exit

**As a** Exam administration user,
**I want to** reload the listing when I change the criteria, page forward, and close the
enquiry at any time,
**so that** I can work through the fee table at my own pace.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I change the grade code or status and press Enter, then the status is validated
  and the listing reloads from the new positioning point.
- Given I press Roll-Up, then the module repositions at the current grade code and loads
  again.
- Given I press Cmd01 at any time, then the module closes; nothing is returned.
- Given there is no Sel column or Accept key: this is a pure enquiry.

**Business Rules Covered:** BR-013, BR-014, BR-015

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Fee Enquiry (SXM517CL / SXM517)
> **Physical Files:** SGMGRDL1, SGMEXF, OPTIONS, INVDAT, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Grade Master | SGMGRDL1 | SCSRC | Grade code (8 chars) -- keyed | Positioning (SETLL) and sequential read; resolves the numeric grade number for display |
| Examination Fee Records | SGMEXF | SCSRC | Grade number -- keyed | Central -- fee rows are read per grade (SETLL/READE) and written to the subfile |
| Options | OPTIONS | CTLSRC | Option key (7503) | Company alpha value (CTLQAL) used as GST-rate context |
| Invoice Date Control | INVDAT | SCSRC | RRN 1 (no key defined in this program) | Current date (DATCUR) and century (DATCEN) used as GST-rate context |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE {
        string GradeCode PK
        string GradeDescription
        numeric GradeNumber
    }
    EXAM_FEE {
        numeric GradeNumber FK
        string FeeStatus
        numeric FeeStartDate
        numeric FeeEndDate
        string GstFlag
        numeric FeeComponentExm
        numeric FeeComponentFac
        numeric FeeComponentMis
        numeric FeeComponentExr
    }
    OPTIONS {
        numeric OptionKey PK
        string CompanyAlphaValue
    }
    INVOICE_DATE_CONTROL {
        numeric Key PK
        numeric CurrentDate
        numeric CurrentCentury
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_FEE }o--|| EXAM_GRADE : "fee configured for grade"
    OPTIONS ||--o{ EXAM_FEE : "gst context for"
    INVOICE_DATE_CONTROL ||--o{ EXAM_FEE : "gst context for"
    SYSTEM_CONTROL ||--o{ EXAM_FEE : "screen header for"
```

> **Rendering note:** the OPTIONS and INVOICE_DATE_CONTROL relationships are
> application-level GST-rate context (via GETGST), not database relationships on the fee
> records.

### 9A.3 Entity Definitions

#### 9A.3.1 Examination Grade Master (SGMGRDL1)

Register of examination grades. Read-only; chained on the grade code and read
sequentially. Gap: file source not staged; fields provable from SXM517.RPG usage only.
Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | SXMGNM | Character 8 | PK (inferred) | Chain/positioning key (the screen's Exam Grade Code) |
| Grade Description | SXMGDS | Character (inferred) | -- | Copied to the Description column |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Resolved number displayed beside the code; chain key into the fee records |

#### 9A.3.2 Examination Fee Records (SGMEXF)

The central data store: examination fee records, positioned by grade number and read
sequentially per grade. Read-only. Gap: file source not staged; component business
meanings: Unable to determine from source code. Full layout: Unable to determine from
source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | (chain field WXMGNU) | Numeric 6,0 | Key (inferred) | SETLL/READE key from the grade row |
| Fee Record Status | SXESTS | Character 1 | -- | 'I' = inactive; drives the status filter |
| Fee Start Date | SXEEDT | Numeric 8,0 | -- | YMD; converted to DMY via DAT507 |
| Fee End Date | SXENDT | Numeric 8,0 | -- | YMD; zero = no end date; converted to DMY via DAT507 |
| GST Flag | SXEGST | Character 1 | -- | 'Y' inclusive, 'N'/blank exclusive (GST added), 'A' no GST |
| Fee Component (Exam) | SXEEXM | Numeric (inferred) | -- | In the component sum; meaning beyond field name: Unable to determine from source code |
| Fee Component (Facility) | SXEFAC | Numeric (inferred) | -- | In the component sum; meaning: Unable to determine from source code |
| Fee Component (Misc) | SXEMIS | Numeric (inferred) | -- | In the component sum; meaning: Unable to determine from source code |
| Fee Component (Exam Room) | SXEEXR | Numeric (inferred) | -- | In the component sum; meaning: Unable to determine from source code |

#### 9A.3.3 Options (OPTIONS)

System options file. Read-only; chained at key 7503. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Option Key | (chain key 7503) | Numeric | PK | Fixed option address used by this module |
| Company Alpha Value | CTLQAL | Character 10 | -- | Passed to GETGST; blank when the record is missing |

#### 9A.3.4 Invoice Date Control (INVDAT)

Date control file. Read-only; chained by relative record number 1 (the F-spec defines no
key). Source: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Record Position | (RRN 1) | -- | -- | The control record carrying the current date/century |
| Current Date | DATCUR | Numeric 6,0 | -- | YMD date passed to GETGST |
| Current Century | DATCEN | Numeric 1,0 | -- | Century digit passed to GETGST |

#### 9A.3.5 System Control (MENUCTL)

Screen header/footer source. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer at SCRN3 row 23 |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Examination Fee Records | Examination Grade Master | SGMEXF -> SGMGRDL1 | Many-to-one (by grade number) | The grade master is positioned and read forward; each grade's fee records are read by grade number. |
| R-002 | Options | Examination Fee Records | OPTIONS -> (GST context) | Application context | Company alpha value (key 7503) feeds GETGST; the rate adjusts the displayed totals. |
| R-003 | Invoice Date Control | Examination Fee Records | INVDAT -> (GST context) | Application context | Current date/century (RRN 1) feed GETGST as the rate lookup date. |
| R-004 | Examination Fee Records | System Control | SGMEXF -> MENUCTL | n/a (screen header) | Header/footer text read at startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Two-level read | Grade master positioned and read forward; per grade, fee records read by grade number until none remain. |
| No page cap | The 14-row DO loop is commented out; the load runs to end of file in one pass. |
| Status filter | 'A' excludes inactive/expired; 'I' includes inactive plus date-expired; blank = no filter. |
| GST arithmetic | 'N'/blank adds the GST portion (2-decimal truncation); 'Y'/'A' pass the component sum through. Rate = GETGST / 100, fetched once. |
| Best-effort lookups | Missing OPTIONS/INVDAT records leave the GST context blank/zero; no messages. |
| Runtime date conversion | YMD numerics converted to DMY by DAT507 for display. |

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | School User account (controller) | SGM580, type 'SCH', minimum level 1 | Silent exit, no message |
| V-002 | Exam Grade Status (every Enter) | Must be 'A', 'I', or blank | "Please key in A=Active, I-Inactive or Blank only !" (field highlighted, indicator 22) |
| V-003 | Exam Grade Code | NOT validated -- a non-existent code silently repositions | None |

The DSPF declares CHECK(ER) on the grade code field, but no RPG validation code targets
it.

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Criteria | Grade code (optional positioning point) + status filter (A/I/blank, default A) | Entered on the screen; drives every reload |
| GST Context | Company alpha value + current date/century | Assembled at startup; consumed by GETGST |
| GST Factor | The rate divided by 100 | Fixed for the session |
| Fee Row | One listed fee record with converted dates and the GST-adjusted total | Loaded during the single load pass |
| Grade Resolution | The numeric grade number resolved from the entered code (displayed beside the code) | Recomputed on every NEWOPT |

---

## 12. Database Analysis

### 12.1 SGMGRDL1 -- Examination Grade Master

Opened read-only (IF, keyed). Chained on the grade code (resolves the grade number for
display); SETLL + sequential READ (end-of-file indicator 55) drives the listing. Fields
used: grade code (SXMGNM), grade description (SXMGDS), grade number (SXMGNU). File
definition not staged: full layout Unable to determine from source code.

### 12.2 SGMEXF -- Examination Fee Records

Opened read-only (IF, keyed). Per grade: SETLL on the grade number, then READE loop.
Fields used: fee status (SXESTS), fee start/end dates (SXEEDT/SXENDT), GST flag (SXEGST),
fee components (SXEEXM, SXEFAC, SXEMIS, SXEEXR). File definition not staged.

### 12.3 OPTIONS -- Options

Opened read-only (IF, keyed). Chained at key 7503 for the company alpha value (CTLQAL,
10 chars). Staged at `01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf`.

### 12.4 INVDAT -- Invoice Date Control

Opened read-only (IF, no key in the F-spec). Chained by RRN 1 for the current date
(DATCUR, 6,0) and century (DATCEN, 1,0). Staged copy at
`01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf`.

### 12.5 MENUCTL -- System Control

Single control record (chain on key 1) for the header (CTLCTR) and footer (CTLSCR).
Staged at `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE {
        string GradeCode PK
        string GradeDescription
        numeric GradeNumber
    }
    EXAM_FEE {
        numeric GradeNumber FK
        string FeeStatus
        numeric FeeStartDate
        numeric FeeEndDate
        string GstFlag
        numeric FeeComponentExm
        numeric FeeComponentFac
        numeric FeeComponentMis
        numeric FeeComponentExr
    }
    OPTIONS {
        numeric OptionKey PK
        string CompanyAlphaValue
    }
    INVOICE_DATE_CONTROL {
        numeric Key PK
        numeric CurrentDate
        numeric CurrentCentury
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_FEE }o--|| EXAM_GRADE : "fee configured for grade"
    OPTIONS ||--o{ EXAM_FEE : "gst context for"
    INVOICE_DATE_CONTROL ||--o{ EXAM_FEE : "gst context for"
    SYSTEM_CONTROL ||--o{ EXAM_FEE : "screen header for"
```

(The OPTIONS / INVOICE_DATE_CONTROL relationships are application-level GST context via
GETGST, not database relationships.)

---

## 13. Data Flow

```
User selection (menu)
  |
  v
SXM517CL
  |-- RTVUSRPRF -> &ASUSR
  |-- SGM580 ('SCH', MINLVL 1, PRGNM 'SXM517') -> &INNBR, &CANCOD
  |-- CANCOD <> OK -> end silently
  |-- CALL SXM517 PARM(&INNBR)        (INNBR never used inside)
  v
SXM517 initialisation
  |-- read: MENUCTL (header/footer)
  |-- call: DAT508 -> SCDATE; DAT507 DMY->YMD -> SDATE
  |-- read: OPTIONS key 7503 -> VCODE (CTLQAL or blank)
  |-- read: INVDAT RRN 1 -> QDATE (DATCUR), ICENT (DATCEN)
  |-- call: GETGST (VCODE, ICENT, QDATE) -> IRATE; GST = IRATE/100
  |-- GSTS := 'A'
  v
NEWOPT
  |-- read: SGMGRDL1 chain on GRDCDE -> INCDE = SXMGNU (or 0)
  |-- SETLL SGMGRDL1 at GRDCDE; clear subfile
  v
LDSFLE (single pass to end of file)
  |-- read: SGMGRDL1 forward
  |-- per grade: SETLL/READE SGMEXF by grade number
  |    |-- filter: GSTS 'A' -> skip SXESTS='I' and expired (SXENDT<>0 and <SDATE)
  |    |-- filter: GSTS 'I' -> include SXESTS='I'; else include only expired (0<SXENDT<SDATE)
  |    |-- call: DAT507 (SXEEDT, SXENDT -> FEESDT, ENDDTE)
  |    |-- TOTAMT = SXEEXM + SXEFAC + SXEMIS + SXEEXR
  |    |-- GST flag: N/blank -> TOTFEE = TOTAMT + (TOTAMT x GST); Y/A -> TOTFEE = TOTAMT
  |    |-- write SCRN2 row
  v
User action
  |-- Cmd01 -> end
  |-- change -> status validation -> NEWOPT reload
  |-- Roll-Up -> NEWOPT + LDSFLE
  |-- Enter (no changes) -> READC scan (processes nothing) -> redisplay
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM517FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,2 | 'SXM517' | Text | Program id |
| 1,20 | Centred system name (System Control) | Output | System branding |
| 1,65 | 'Date:' + current date (yellow, '  /  /    ' separators) | Output (DAT508) | Screen date |
| 2,20 | Title 'Examination Fee Enquiry' | Text | Screen purpose |
| 2,65 | 'Time:' + current time | Output | Current time |
| 3,2 | 'Exam Grade Code..:' label | Text | Code prompt |
| 3,21 | Exam Grade Code (GRDCDE) | Input, 8 chars, check-validated; red when indicator 21 | Positioning point for the listing |
| 3,30 | Resolved grade number (INCDE) | Output, 6-digit zero-edited | Numeric grade number resolved from the code |
| 4,2 | 'Exam Grade Status:' label | Text | Status prompt |
| 4,21 | Exam Grade Status (GSTS) | Input, 1 char; yellow when indicator 22 | 'A' / 'I' / blank filter |
| 4,23 | '( A=Active, I=Inactive, Blank=All )' | Text | Filter hint |
| 6-7 | Column headers: Grade / Description / Date / Date / (w.- GST) / Status | Text | Column titles |

### 14.2 SCRN2 -- Subfile Detail Row

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 8,2 | Grade Code (SXMGNM) | Output, 8 chars, red | From the grade master |
| 8,11 | Description (EXMDSC) | Output, 33 chars | Grade description |
| 8,46 | Fee Start Date (FEESDT) | Output, 8-digit with '  /  /    ' separators, pink | SXEEDT converted to DMY |
| 8,57 | Fee End Date (ENDDTE) | Output, 8-digit with separators, blue | SXENDT converted to DMY |
| 8,69 | Fee Total (TOTFEE) | Output, 6-digit 2-decimal, yellow, edit code 3 | GST-adjusted total |
| 8,78 | Fee Status (SXESTS) | Output, 1 char, white | Fee record status |
| (hidden) | SXEEDT, SXENDT, WXMGNU | Hidden | Raw dates and chain working field |

There is NO Sel column -- the screen is enquiry-only.

### 14.3 SCRN3 -- Overlay

| Position | Item | Business meaning |
|---|---|---|
| 22,9 | Error message (60 chars, red) | Status-filter error text |
| 23,2 | Screen footer (System Control) | Standard footer |
| 24,2 | 'Cmd 01 = Return' | Exit |
| 24,63 | 'Roll Keys to Page' | Browse help |

Field highlighting on error: Exam Grade Status (indicator 22, reverse video with
protection). The grade code field's indicator-21 highlighting exists in the DSPF but no
code sets indicator 21.

---

## 15. Reports

None. The module produces no printed or spooled output.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SXM517CL | Menu | Controller (SGM580 gate + launch) | This module |
| SXM517 | SXM517CL | Main screen program | This module |
| SGM580 | SXM517CL | School User authentication gate (type 'SCH', minimum level 1) | Available (SCSRC) |
| DAT508 | SXM517 | Screen date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | SXM517 | Date format conversion (system date; fee dates) | Available (CTLSRC) |
| GETGST | SXM517 | GST rate retrieval | Available (staged in _SUBPROGRAMS\GETGST.rpg; README lists it as SCSRC not found -- the staged copy is the evidence used here) |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SXM517FM | SCRN1 (control), SCRN2 (subfile row), SCRN3 (overlay) | Criteria, fee listing, error/footer |

---

## 17. Error Handling

Errors are handled with a compile-time message table (1 element, 60 characters). No
errors are raised to the operating system; the single failure mode is shown on screen and
the user corrects and retries.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Please key in A=Active, I-Inactive or Blank only !" | Exam Grade Status holds a value other than A, I, or blank | Exam Grade Status (22) |

The grade code is not validated (no message path). GETGST's internal validity handling
(IVALID parameter) is not visible from this module: Unable to determine from source code.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SXM517CL with type 'SCH' and minimum level 1 |
| Access level | Hardcoded as 1 in SXM517CL (fixed value) |
| Internal user number | Passed to the program but never used -- no per-user filtering |
| Per-school authority | None -- the whole fee table is visible to any authorised user |
| Write authority | None -- the module only reads |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SXM517CL]
    CLP --> SGM580[SGM580 School User check]
    CLP --> MAIN[SXM517 main program]
    MAIN --> DAT508[DAT508 screen date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN --> GETGST[GETGST GST rate]
    MAIN -->|read| SGMGRDL1[(SGMGRDL1 grade master)]
    MAIN -->|read| SGMEXF[(SGMEXF fee records)]
    MAIN -->|read| OPTIONS[(OPTIONS options)]
    MAIN -->|read| INVDAT[(INVDAT date control)]
    MAIN -->|read| MENUCTL[(MENUCTL system control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | SXM517CL | 1 |
| 2 | SGM580, SXM517, DAT508, DAT507, GETGST | 2 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SXM517FM screen file] --> RPG[SXM517]
    CLP[SXM517CL] --> RPG
    CLP --> SGM580[SGM580]
    RPG --> SGMGRDL1[SGMGRDL1 not staged]
    RPG --> SGMEXF[SGMEXF not staged]
    RPG --> OPTIONS[OPTIONS staged]
    RPG --> INVDAT[INVDAT staged in SST930 folder]
    RPG --> MENUCTL[MENUCTL]
    RPG --> UTILS[DAT508, DAT507, GETGST]
```

Dependencies not available in staging: SGMGRDL1 and SGMEXF file definitions (marked Not
found).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III; files and
  programs referenced by simple name without library qualification.
- **Screen processing:** classic work-station display file with EXFMT-driven main loop,
  command-key routing, and change detection; subfile SFLSIZ 15 / SFLPAG 14.
- **Data access:** two-level read (grade master positioned sequential; fee records keyed
  per grade) plus three reference chains. No write operations.
- **Controller pattern:** standard SGM580 gate controller; the CLP contributes no
  post-call logic.
- **GST model:** the rate is fetched once per session and applied per fee record by the
  record's GST flag; the displayed total is always the amount relevant to the customer
  (inclusive for 'N'/blank records).
- **Error model:** a single screen-level message (the status filter); everything else is
  best effort.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including GST fetch, filters, and reload paths |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu through controller to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A.2 / 12.6 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: one screen, two subroutines (NEWOPT, LDSFLE), a two-level read with status
  and date filters, and per-row GST arithmetic.
- Control flow is tag/goto based (START, END, READER, AGAIN, NEXT), typical of OPM RPG
  III.

### 23.2 Notable Patterns

- Standard SGM580 School User gate with program type 'SCH' and a hardcoded minimum level
  (1); PRGNM matches the program's own name ('SXM517') -- no PRGNM quirk.
- One-shot GST rate fetch at startup; the rate is applied per row by flag.
- Positioned two-level read: grade master (SETLL + READ) driving fee records (SETLL +
  READE per grade).
- Best-effort reference lookups (OPTIONS, INVDAT, grade chain) with no error branching.
- Dates carried as YMD numerics internally; DAT507 converts to DMY for display.

### 23.3 Missing Documentation

- SGMGRDL1 and SGMEXF file definitions not staged; key definitions and full layouts
  inferred from usage only. The business meanings of SXEEXM, SXEFAC, SXEMIS, and SXEEXR
  beyond their field names cannot be documented.
- GETGST's internal behaviour (rate table, the IVALID validity flag) is not analysed here;
  only its call contract is documented.

### 23.4 Commented-out / Removed Code

- **The 14-row page-size DO loop is commented out** (line 164: `*****      1         DO
  SCRNSZ`). With it disabled, LDSFLE reads the grade master to end of file in one pass.
  This is the single most significant behavioural quirk of the module.
- **Unused parameter:** INNBR (the internal user number from the controller) is received
  at entry (line 48) and never referenced again.
- **Unused variables:** GRDNUM and STRDTE are zeroed at startup and again at exit but
  never used elsewhere; SCRNSZ is set to 14 (line 52) but its only consumer (the DO loop)
  is commented out.
- **Dead selection scan:** lines 131-135 read the loaded subfile rows (READC) and
  process nothing -- template residue from a selectable search program.
- **Indicator 33** is set for expired fee records (lines 247-253) but no field in the
  staged DSPF consumes indicator 33.
- **Indicator 21** (grade-code highlighting) exists in the DSPF but no code path sets
  indicator 21.
- **GST flag coverage:** the three IF branches cover 'N', blank, 'Y', and 'A'; a fee
  record with any other SXEGST value falls through all three and its TOTFEE keeps the
  value from the previous row (TOTFEE is not cleared per row).
- **Sequence-area residue:** several lines carry stray characters in the leading
  sequence-number area (columns 1-5, e.g. lines 28, 41-43, 270-272, 293). In OPM
  fixed-format RPG the sequence area is ignored; a line is a comment only when column 7
  holds a star or dash. These markers have no effect on behaviour.
- **Roll-up double load:** the Roll-Up handler runs NEWOPT (which loads) and then LDSFLE
  again (lines 117-121); because LDSFLE reads to end of file anyway, the second call
  re-reads from the same positioning point. Harmless but redundant.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SGMGRDL1 | Read (IF, chain + SETLL/READ) | Not found | Grade master; definition not staged |
| SGMEXF | Read (IF, SETLL/READE) | Not found | Fee records; definition not staged |
| OPTIONS | Read (IF, chain 7503) | Available | Staged in _SUBPROGRAMS\OPTIONS.pf |
| INVDAT | Read (IF, chain RRN 1) | Available | Staged copy in SST930 folder |
| MENUCTL | Read (IF) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM517CL | Controller | This module |
| SXM517 | Main program | This module |
| SGM580 | School User authentication | Available (SCSRC) |
| DAT508 | Screen date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date conversion | Available (CTLSRC) |
| GETGST | GST rate retrieval | Available (staged in _SUBPROGRAMS\GETGST.rpg; README lists SCSRC not found) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM517FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM517) | -- |

### A.5 Summary

5 database files (3 available: OPTIONS, INVDAT, MENUCTL; 2 not found: SGMGRDL1, SGMEXF).
6 programs in the call map (all available -- 2 are this module, 4 are shared utilities).
1 display file (staged). No printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM517CL.CLP | 31 | 01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517CL.CLP |
| SXM517.RPG | 299 | 01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517.RPG |
| SXM517FM.DSPF | 97 | 01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517FM.DSPF |
| OPTIONS.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf |
| INVDAT.pf (reference) | staged | 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\INVDAT.pf |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DAT508.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| GETGST.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\GETGST.rpg |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SXM517CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (type 'SCH', MINLVL=1, PRGNM='SXM517') | Available (SCSRC) |
| SXM517 | Main program (parm: internal user number) | This module |

### D.2 SXM517 (3 called programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DAT508 | Screen date with century | 60 | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date conversion (system date; per-row fee dates) | 63 (startup), 213/221 (per row) | Available (CTLSRC) |
| GETGST | GST rate retrieval | 284 | Available (staged in _SUBPROGRAMS\GETGST.rpg) |

### D.3 Summary Statistics

- Total CALL sites in SXM517: 4 (DAT508 x1, DAT507 x3, GETGST x1); 3 distinct programs.
- Total CALL sites in SXM517CL: 2.
- Total database files opened by SXM517: 5 (all read-only).
- Total subroutines: 2 (NEWOPT, LDSFLE) plus RTRGST (3 in total).
- Error messages: 1 of 1 declared.

---

*End of SXM517 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: SXM517CL.CLP, SXM517.RPG, SXM517FM.DSPF plus staged reference layouts OPTIONS.pf, INVDAT.pf, MENUCTL.pf, DAT508.rpg, GETGST.rpg*
*Document standard: Business View v2 | December 2026*