# SFC814 -- LIC/SAT Tchr Token Pay Gen Dt Enq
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A and 12.4 |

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

The LIC/SAT Tchr Token Pay Gen Dt Enq module (SFC814) is a read-only subfile enquiry
that lists the Licence/Satellite teacher token pay generation process timing records
(SFCTPT) from a user-chosen process month onward. The screen opens with the current
system month pre-filled; each detail row shows the process month, process item day,
start month, end month, number of months, and the update date, time, and by-user name
(School User master lookup).

The module has no CL controller and performs no authorisation check, no field
validation, and no error messaging. All database files are opened for input only.

The module targets the OPM compilation environment on IBM i (AS/400) and uses classic
fixed-format RPG with a command-key driven subfile loop.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SFC814.RPG | Main RPG program (125 lines) | 01_SOURCE_FILE\SFC814_LIC_SAT_Teacher_Token_Pay_Gen_Dt_Enq\SFC814.RPG |
| SFC814FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\SFC814_LIC_SAT_Teacher_Token_Pay_Gen_Dt_Enq\SFC814FM.DSPF |

### 1.2 Scope

**In scope:** everything done by SFC814 with the staged sources: initialisation, default
process month derivation, subfile load and paging, and the update-by name lookup.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical file
definition of SFCTPT itself. (SCHUSR.pf, DAT508.rpg, and DAT507 are staged references.)

---

## 2. Program Overview

### 2.1 SFC814 -- LIC/SAT Token Pay Generate Date Enquiry RPG

A fixed-format OPM RPG program (125 lines staged; created by Janice Tay, modified
19/09/2024; header note: "LIC/SAT Tchr Token Incentive Generate Date Enq"). Main
characteristics:

- Opens the work-station display file SFC814FM and the database files MENUCTL (system
  header, chain key 1), SFCTPT (generation timing, keyed), SCHUSR (school user master,
  keyed). All database files are opened for input only.
- Takes no parameters.
- Initialisation: chains MENUCTL for header/footer; calls DAT508 for the system date
  with century; converts it with DAT507 (DMY -> YMD) into WSYSDT; derives the default
  start process month WFTPYM = WSYSDT / 100 (YYYYMM).
- Main loop: writes SCRN3 (footer), exchanges SCRN1; Cmd01 (KA) ends the program; a
  change on screen (indicator 02, CHANGE) reloads the subfile; indicator N51 (no
  records loaded) simply redisplays.
- Subroutine NEWOPT: positions SFCTPT at WFTPYM (SETLL), resets subfile counters,
  clears the subfile, and calls LDSFLE.
- Subroutine LDSFLE: reads SFCTPT sequentially while records are found; for each record
  moves the period fields to the SCRN2 detail fields, converts the update date
  (YMD -> DMY via DAT507), moves the update time, blanks the By field, chains SCHUSR on
  the update-by user number, and -- as written -- moves the user name to the By field
  when the chain does NOT find a match; sets indicator 51 (records loaded), increments
  the row counter, and writes the subfile row.

### 2.2 SFC814FM -- Display File

Three record formats, 24 rows x 80 columns:

- **SCRN1** (control record, SFLCTL of SCRN2): program name 'SFC814' (row 2, col 2);
  centred system name from MENUCTL (row 1, col 20); 'Date:' label and SCDATE (row 1,
  col 65/71); title 'LIC/SAT Tchr Token Incentive Gen Dt Enq' (row 2, col 20);
  'Time:' and TIME (row 2, col 65/71); label 'Start at Process Month:' (row 3, col 2)
  and input field WFTPYM (row 3, col 26, 6-digit zero-edited); column headings
  (rows 5-6): Process Mth / Proc Item Day / Str Mth / End Mth / Mths / Updated Date /
  Time / By; subfile settings: SFLSIZ 16, SFLPAG 15, SFLRCDNBR SFSTRT; display
  indicators N50+N51 (SFLDSP) and 50 (SFLCLR); CHANGE(02); CF01; KEEP; BLINK; OVERLAY.
- **SCRN2** (subfile detail, row 7): YFTPYM (Process Mth, col 7), YFTPDY (Proc Item
  Day, col 12), YFTSYM (Str Mth, col 16), YFTEYM (End Mth, col 25), YFTNMN (Mths,
  col 34), YFTUDT (Updated Date, col 39, DD/MM/YYYY edit), YFTUTI (Time, col 50,
  HH:MM:SS edit), YFTUIT (By, col 59, 20 chars).
- **SCRN3** (footer): system screen title from MENUCTL (row 23, col 2); 'Cmd 01 =
  Return' (row 24, col 2).

---

## 3. Functional Specification

### 3.1 Initialisation (before the loop)

1. Chain MENUCTL (key 1) for the screen header/footer text.
2. Call DAT508 to get the system date with century (SCDATE).
3. Convert SCDATE with DAT507 from day/month/year to year/month/day (WSYSDT).
4. If WSYSDT is not zero, set the default Start at Process Month: WFTPYM = WSYSDT /
   100 (current YYYYMM).
5. Execute NEWOPT to load the first subfile page, then enter the main loop.

### 3.2 SCRN1 Command Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return, CF01) | Exit | Ends the program normally (returns to menu). |
| Enter with a changed field (CHANGE, indicator 02) | New search | Executes NEWOPT (reload the subfile from the entered month) and redisplays. |
| Roll keys | Page | Pages through the loaded subfile rows. |

### 3.3 NEWOPT -- (Re)load the Subfile

Positions SFCTPT at the entered process month (SETLL WFTPYM), resets the subfile row
counter and saved record number, turns on indicator 50 (SFLCLR -- the subfile is
cleared on write), writes SCRN1, turns off indicators 50/51/55, and executes LDSFLE.

### 3.4 LDSFLE -- Read and Format Detail Rows

While a SFCTPT record is read without end-of-file (indicator 55):

1. Move to display fields: process month (YFTPYM), process item day (YFTPDY), start
   month (YFTSYM), end month (YFTEYM), number of months (YFTNMN).
2. Convert the update date from YMD to DMY via DAT507 into YFTUDT.
3. Move the update time to YFTUTI.
4. Blank YFTUIT (By), chain SCHUSR on the update-by user number (SFTUID) with indicator
   99; as written, when the chain does NOT find a match (N99) the user name (SCHNAM) is
   moved to YFTUIT.
5. Set indicator 51 (records loaded), increment the row counter, write the SCRN2 row,
   read the next record.

At end of file: set the subfile start number to 1 and save the final row counter.

---

## 4. Logical Application Structure

```
Menu (direct call -- no CLP)
 |-- SFC814            Main program
      |-- SCRN1        Control record: Start at Process Month entry (default = current month)
      |-- SCRN2        Subfile detail rows (15 per page)
      |-- SCRN3        Footer
      |-- Utilities
      |    |-- DAT508  System date with century (not staged)
      |    |-- DAT507  Date format conversion (CTLSRC)
      |-- Subroutines
      |    |-- NEWOPT  Position SFCTPT, clear and reload subfile
      |    |-- LDSFLE  Read SFCTPT forward, format rows, SCHUSR name lookup
      |-- Files (read-only)
           |-- MENUCTL Screen header/footer
           |-- SFCTPT  Generation timing records
           |-- SCHUSR  School user master (By name)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SFC814 directly; no controller, no authority check inside the module.
2. The program reads the screen text from System Control and derives the current system
   month to pre-fill "Start at Process Month".
3. NEWOPT positions SFCTPT at that month and LDSFLE reads records forward to end of
   file, filling 15-row subfile pages.
4. Re-entering a month reloads the list; Cmd01 exits. Nothing is ever written.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu calls SFC814 directly, no CLP] --> B[Chain MENUCTL for screen header and footer]
    B --> C[DAT508 system date, DAT507 convert, default Start at Process Month = current month]
    C --> D[SCRN1 opens with current month pre-filled]
    D --> E{User action}
    E -- Cmd01 Return --> F[Program ends, return to menu]
    E -- New search month entered --> G[Position SFCTPT at entered month, clear subfile]
    G --> H[Read timing records forward to end of file, one page of 15 rows]
    H --> I[For each record show month, day, start and end month, months, update date and time]
    I --> J[Chain SCHUSR for update-by user name, as written see BR-005]
    J --> D
    E -- Roll keys --> K[Page through loaded subfile rows] --> D
```

---

## 6. Decision Logic

### 6.1 Subfile Display Decision

Indicator 51 is turned on as soon as the first record is written to the subfile. SCRN1
displays the subfile only when indicator 51 is on (N50 51 SFLDSP), so an empty result
set shows no subfile. Indicator 50 turns on only inside NEWOPT and drives SFLCLR (clear
before reload).

### 6.2 Change Handling

A change on the screen sets indicator 02 (CHANGE). The program then reloads the subfile
from whatever month is currently entered -- there is no comparison against the previous
value and no validation.

### 6.3 Update-By Name Decision (as written)

The SCHUSR chain sets indicator 99 on a successful match. The source moves the user name
on N99 (no match), which is the opposite of the apparent intent -- documented as-written
and flagged in Section 23.4.

---

## 7. State Transitions

The module has one screen and three indicator-driven states.

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| List loaded | Subfile holds rows for months >= entered month | NEWOPT/LDSFLE completes with at least one record | New search month entered |
| List cleared | Subfile emptied, ready for reload | NEWOPT (indicator 50) | LDSFLE completion |
| Exited | Program ended | Cmd01 | -- |

---

## 8. Business Rules

### BR-001: No Module-Level Authorisation Check

**Rule:** The module has no CL controller and performs no School User authority check of
its own. Access control is whatever the calling menu and the IBM i object authority on
SFC814 enforce.

Source: staged folder contains only SFC814.RPG and SFC814FM.DSPF (no CLP member);
SFC814.RPG contains no CALL to SGM580 or any other authority program.

### BR-002: Start Process Month Defaults to the Current System Month

**Rule:** When the screen opens, the "Start at Process Month" field is pre-filled with
the current system month. The program obtains the system date with century from the
shared utility DAT508, converts it from day/month/year to year/month/day with DAT507,
and divides by 100 to obtain the 6-digit year-month value.

Source: SFC814.RPG lines 31-44 (CALL DAT508 PARM SCDATE; CALL DAT507 DMY->YMD into
WSYSDT; WSYSDT DIV 100 -> WFTPYM).

### BR-003: The Listing Starts at the Entered Process Month and Runs to End of File

**Rule:** When the subfile is (re)loaded, the program positions the timing file at the
entered process month and reads every record from that position forward until the end of
the file. Records for earlier process months are never shown.

Source: SFC814.RPG lines 79 (WFTPYM SETLL SFCTPT) and 93-119 (READ SFCTPT loop, DOWEQ
on end-of-file indicator 55).

### BR-004: Each Detail Row Shows Period and Update Audit Information

**Rule:** Every listed record shows: process month, process item day, start month, end
month, number of months covered, update date (converted from year-month-day to
day/month/year for display), update time, and the update-by user name.

Source: SFC814.RPG lines 98-113 and SFC814FM.DSPF SCRN2 field layout row 7.

### BR-005: Update-By Name Is Looked Up from the School User Master

**Rule:** The update-by user number on each timing record is chained against the School
User master (SCHUSR) to resolve the display name. As written in the source, the name is
moved to the display field when the chain does NOT find a match -- the opposite of the
expected behaviour; on a successful match the field keeps its previous value. This is
documented as-written and flagged as a technical observation (Section 23.4).

Source: SFC814.RPG lines 111-113 (MOVEL *BLANKS YFTUIT; SFTUID CHAIN SCHUSR 99; N99
MOVEL SCHNAM YFTUIT).

### BR-006: Subfile Paging -- 15 Rows Per Page, 16-Entry Subfile

**Rule:** The detail list is a subfile holding 15 rows per page (subfile size 16). The
subfile is displayed only when records have been loaded; it is cleared automatically
whenever a new search month is entered.

Source: SFC814FM.DSPF lines 37-41; SFC814.RPG lines 82-85, 115-122.

### BR-007: The Module Is Strictly Read-Only

**Rule:** All three database files are opened for input only. The module never inserts,
updates, or deletes any record, and never submits a batch job.

Source: SFC814.RPG lines 14-18 (F-specs, all IF); no WRITE/UPDATE/DELT operations.

### BR-008: No Field Validation Is Performed

**Rule:** The entered process month is not validated. If the field is left blank or
holds zero, the positioning uses that value as-is. The module has no error message table
at all.

Source: SFC814.RPG (no validation logic between EXFMT and SETLL; no ERR array declared).

---

## 9. User Stories

### US-001 | Browse Token Pay Generation Timing Records from a Chosen Month

**As a** Payroll Administration user,
**I want to** list all LIC/SAT teacher token pay generation process timing records
starting from a month I choose,
**so that** I can see when the token pay generation processes are scheduled to run.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**

- Given the module opens, then the "Start at Process Month" field is pre-filled with the
  current system month (6-digit year-month derived from the system date).
- Given I change the month and trigger a change, then the list is cleared and reloaded
  with every timing record from that month onward, up to 15 rows on screen at a time.
- Given records exist from the entered month onward, then each row shows: process month,
  process item day, start month, end month, number of months, update date (DD/MM/YYYY),
  update time, and the update-by name.
- Given no records exist from the entered month onward, then the subfile is displayed
  empty with no error message.
- Given I use the Roll keys, then I page through the loaded rows of the list.
- Given I leave the month field blank or enter an invalid value, then no validation
  message is produced; the list simply reflects the file positioning result.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-006, BR-008

### US-002 | See When Each Generation Process Item Was Last Updated and By Whom

**As a** Payroll Administration user,
**I want to** see the update date, update time, and update-by user for each generation
timing record,
**so that** I can confirm when and by whom the token pay schedule was last changed.

**Priority:** P1 -- Should Have | **Confidence:** Medium (name lookup logic reversed as
written -- BR-005)

**Acceptance Criteria:**

- Given a listed record, then its update date is shown in DD/MM/YYYY format and its
  update time in HH:MM:SS format.
- Given the update-by user number exists in the School User master, then the "By" column
  shows the user's name -- NOTE: as written, the name is moved on lookup failure;
  confirm effective behaviour on the live system (BR-005).

**Business Rules Covered:** BR-004, BR-005

### US-003 | Exit the Enquiry at Any Time

**As a** Payroll Administration user,
**I want to** leave the enquiry with the Return key,
**so that** I can get back to the menu quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria:**

- Given I press Cmd01 (Return), then the program ends and I return to the calling menu.
- Given the module is read-only, then leaving it never changes any data.

**Business Rules Covered:** BR-007, BR-001

---

## 9A. Embedded ERD (Business View)

> **Module:** LIC/SAT Tchr Token Pay Gen Dt Enq (SFC814, no CLP)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SFCTPT, SCHUSR, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

Three database files are accessed by the SFC814 module. The central entity is the
**Token Pay Generation Process Timing** record (SFCTPT). The other files are read-only
reference data.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Token Pay Generation Process Timing | SFCTPT | SCSRC | Keyed by process month (positioned with SETLL); exact key definition not staged | Central -- listed sequentially from the entered process month to end of file |
| School User Master | SCHUSR | SCSRC | User number (keyed chain) | Update-by name resolution for the By column |
| System Control | MENUCTL | CTLSRC | (chain on key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAY_GEN_TIMING {
        numeric ProcessMonth
        numeric ProcessItemDay
        numeric StartMonth
        numeric EndMonth
        numeric NumberOfMonths
        numeric UpdateDate
        numeric UpdateTime
        numeric UpdateByUserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TOKEN_PAY_GEN_TIMING }o--|| SCHOOL_USER : "last updated by"
    SYSTEM_CONTROL ||--o{ TOKEN_PAY_GEN_TIMING : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Token Pay Generation Process Timing (SFCTPT)

**Purpose:** Each record describes one LIC/SAT teacher token pay generation process item
for a process month. SFC814 only reads this file (sequential read from a positioned
start month).

> **Gap:** the SFCTPT physical file source is not staged. The fields below are inferred
> from SFC814.RPG field names and the SCRN2 column labels only. Full record layout and
> key definition: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Process Month | SFTPYM | Numeric 6,0 | Inferred positioning key (SETLL uses the 6-digit month value WFTPYM) | Column "Process Mth" |
| Process Item Day | SFTPDY | Numeric 2,0 | -- | Column "Proc Item Day" |
| Start Month | SFTSYM | Numeric 6,0 | -- | Column "Str Mth" (meaning inferred from name and label) |
| End Month | SFTEYM | Numeric 6,0 | -- | Column "End Mth" |
| Number of Months | SFTNMN | Numeric 3,0 | -- | Column "Mths" |
| Update Date | SFTUDT | Numeric 8,0 | -- | YYYYMMDD stored; displayed DD/MM/YYYY after DAT507 conversion |
| Update Time | SFTUTI | Numeric 6,0 | -- | HHMMSS |
| Update By (user number) | SFTUID | Numeric | -- | Chained against School User Master |

#### 9A.3.2 School User Master (SCHUSR)

**Purpose:** Register of school users. Read-only in this module; chained by the
update-by user number to resolve the display name for the "By" column.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHUSR chain key | Numeric | PK | Chain target of SFTUID |
| User Name | SCHNAM | Character 20 (display field length) | -- | Moved to the By column (see BR-005 quirk) |

#### 9A.3.3 System Control (MENUCTL)

**Purpose:** Provides the centred system name (SCRN1 row 1) and the screen footer text
(SCRN3 row 23). Chain on key 1. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in SCRN1 header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN3 row 23 |

### 9A.4 Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign key
constraints.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Token Pay Generation Timing | School User Master | SFCTPT -> SCHUSR | Many-to-one, read-only | Confirmed (with logic quirk) | Update-by user number chained for display; name moved on chain failure as written (BR-005). |
| R-002 | Token Pay Generation Timing | System Control | SFCTPT -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text; no writes. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Positioning + sequential read | SETLL at the entered process month followed by sequential READs to end of file. |
| Read-only module | All files opened IF; no writes, no batch submission, no delete. |
| Single entry field | 6-digit start process month, defaulted to current system month (system date / 100). |
| Subfile paging | 15 rows per page, subfile size 16; cleared and reloaded on every new search month. |
| Display date conversion | Stored dates are YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SFCTPT file definition not staged | Full layout, key definition, and record length cannot be confirmed. | Migration risk |
| Field meanings inferred | Start/End Month and Number of Months semantics inferred from names and labels. | Confirm against live data |
| Update-by name logic reversed | SCHUSR chain moves the name on chain failure (N99). | Display correctness risk |
| No referential integrity | R-001 is application-enforced. | Data integrity risk |
| Shared date utilities | DAT507 (and DAT508, not staged) are external dependencies. | Deployment dependency |

---

## 10. Validation Rules

None. The module performs no validation and declares no error messages.

---

## 11. Business Objects

| Object | Type | Role |
|---|---|---|
| LIC/SAT token pay generation schedule | SFCTPT records | The data being enquired |
| School User register | SCHUSR | Name resolution |
| System control record | MENUCTL | Screen text |

---

## 12. Database Analysis

### 12.1 SFCTPT -- Token Pay Generation Process Timing

Keyed file, opened input-only. Positioned with SETLL at the entered process month, then
read sequentially to end of file. Fields used: process month, process item day, start
month, end month, number of months, update date, update time, update-by user number.
Full layout: Unable to determine from source code (file source not staged).

### 12.2 SCHUSR -- School User Master

Keyed file, opened input-only. Chained by update-by user number for name resolution.

### 12.3 MENUCTL -- System Control

Disk file, opened input-only. Chained on key 1 for CTLCTR (header) and CTLSCR (footer).

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAY_GEN_TIMING {
        numeric ProcessMonth
        numeric ProcessItemDay
        numeric StartMonth
        numeric EndMonth
        numeric NumberOfMonths
        numeric UpdateDate
        numeric UpdateTime
        numeric UpdateByUserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TOKEN_PAY_GEN_TIMING }o--|| SCHOOL_USER : "last updated by"
    SYSTEM_CONTROL ||--o{ TOKEN_PAY_GEN_TIMING : "screen header for"
```

---

## 13. Data Flow

1. Menu -> SFC814: no parameters.
2. SFC814 -> DAT508: request system date with century -> SCDATE.
3. SFC814 -> DAT507: convert SCDATE (DMY) to WSYSDT (YMD); later each record's update
   date (YMD) to display format (DMY); WFTPYM = WSYSDT / 100.
4. SFCTPT -> SCRN2 subfile: period fields moved directly; dates and times edited by
   DDS; By name from SCHUSR via chain.
5. No data flows out of the module; no files are written.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record

- Entry field: Start at Process Month (row 3, col 26; 6-digit, zero-edited, underlined)
  -- the only input.
- Display: program name, centred system name, current date, current time, module title,
  column headings (Process Mth, Proc Item Day, Str Mth, End Mth, Mths, Updated Date,
  Time, By).
- Subfile control: size 16, page 15, record number from SFSTRT; displayed only when
  records are loaded; cleared on reload.

### 14.2 SCRN2 -- Detail Row (row 7)

| Column | Field | Format | Business meaning |
|---|---|---|---|
| 7 | Process Month | 6-digit, '/ ' edit | Process month the record belongs to |
| 12 | Proc Item Day | 2-digit, zero | Process item day |
| 16 | Str Mth | 6-digit, '/ ' edit | Start month of covered period (inferred) |
| 25 | End Mth | 6-digit, '/ ' edit | End month of covered period (inferred) |
| 34 | Mths | 3-digit, zero | Number of months covered |
| 39 | Updated Date | 8-digit, DD/MM/YYYY | Last update date |
| 50 | Time | HH:MM:SS | Last update time |
| 59 | By | 20 chars | Update-by user name (see BR-005) |

### 14.3 SCRN3 -- Footer

System screen title (row 23) and 'Cmd 01 = Return' (row 24).

---

## 15. Reports

None. The module has no print or batch function.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called for | Availability |
|---|---|---|
| DAT508 | System date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC; staged copy in _SUBPROGRAMS) |

### 16.2 Display Files

| File | Record formats | Notes |
|---|---|---|
| SFC814FM | SCRN1, SCRN2 (subfile), SCRN3 | 24x80, CF01, CHANGE(02), KEEP |

---

## 17. Error Handling

None. The module declares no error message table, has no error indicators, and cannot
display messages. File-not-found or authority errors at run time would surface only as
standard IBM i job messages -- Unable to determine from source code (no monitoring code
exists).

---

## 18. Security

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the
calling menu and IBM i object authority. There is no in-module authority check. All
database access is read-only.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Calling menu] --> SFC814[SFC814 main program]
    SFC814 --> DAT508[DAT508 system date utility]
    SFC814 --> DAT507[DAT507 date conversion utility]
```

| Level | Program | Notes |
|---|---|---|
| 0 | Menu | Direct call (no CLP) |
| 1 | SFC814 | Main program |
| 2 | DAT508, DAT507 | Shared date utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SFC814[SFC814 RPG] --> SFC814FM[SFC814FM display file]
    SFC814 --> SFCTPT[SFCTPT timing file]
    SFC814 --> SCHUSR[SCHUSR school user file]
    SFC814 --> MENUCTL[MENUCTL control file]
    SFC814 --> DAT508[DAT508 utility]
    SFC814 --> DAT507[DAT507 utility]
```

---

## 21. Logical Architecture

Presentation layer: SFC814FM (subfile enquiry). Application layer: SFC814 (single RPG
program, two subroutines). Data layer: three input-only disk files plus two shared
utility programs. No persistence, no batch, no messaging.

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| Figure 1 | Process flow | Section 5.2 |
| Figure 2 | Component dependency | Section 20 |
| Figure 3 | Program call hierarchy | Section 19 |
| Figure 4 | ERD | Section 9A.2 and 12.4 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Low. 125 lines, one main loop, two subroutines, no validation, no error handling.

### 23.2 Notable Patterns

- Standard Yamaha subfile enquiry skeleton: NEWOPT (position + clear) / LDSFLE (read +
  format) with indicators 50/51/55 and SFLLOC-based start record number.
- System month default derived as system date / 100.

### 23.3 Missing Documentation

- SFCTPT file definition is not staged; its field semantics are inferred from usage.
- SCHUSR.pf, DAT508.rpg and DAT507 are staged in _SUBPROGRAMS; SCHUSR is keyed on
  SCHNUM (User Number, 5,0) with name field SCHNAM (30 chars).

### 23.4 Commented-out / Removed Code

- SFC814.RPG lines 63-68: the "SEE IF THERE WAS A SELECTION" block is vestigial -- both
  the N51 branch and the fall-through simply GOTO START; unlike the sibling module
  SFC815, there is no SEL column or detail screen. No column-7 '-' commented-out source
  lines were found.
- Quirk (not commented-out code): the SCHUSR name move executes on N99 (chain failure),
  lines 112-113 -- likely a typo for a plain 99 condition; documented as-written in
  BR-005.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SFCTPT | LIC/SAT token pay generation process timing | Not found (not staged; no entry in _SUBPROGRAMS\README.md) |
| SCHUSR | School User master | Available (staged copy in _SUBPROGRAMS\SCHUSR.pf; keyed on User Number, name field SCHNAM 30 chars) |
| MENUCTL | System control | Available (CTLSRC) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| DAT508 | System date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date format conversion | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SFC814FM | Available (staged in module folder) |

### A.4 Printer Files

None.

### A.5 Summary

| Category | Available | Not found |
|---|---|---|
| Database files | 2 | 1 |
| Programs | 2 | 0 |
| Display files | 1 | 0 |
| Printer files | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SFC814.RPG | 125 | 01_SOURCE_FILE\SFC814_LIC_SAT_Teacher_Token_Pay_Gen_Dt_Enq\SFC814.RPG |
| SFC814FM.DSPF | 83 | 01_SOURCE_FILE\SFC814_LIC_SAT_Teacher_Token_Pay_Gen_Dt_Enq\SFC814FM.DSPF |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document set generated from staged sources (S416 batch) |

---

## Appendix D: Program Call Matrix

### SFC814.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date with century | _SUBPROGRAMS\DAT508.rpg (Available) |
| DAT507 | Date format conversion | CTLSRC (Available (CTLSRC)) |

No other programs are called. No CLP exists.

---

*End of SFC814 Functional Specification -- Business View v2.0*
*Traced to local staged sources: SFC814.RPG, SFC814FM.DSPF*
*Document standard: Business View v2 | December 2026*