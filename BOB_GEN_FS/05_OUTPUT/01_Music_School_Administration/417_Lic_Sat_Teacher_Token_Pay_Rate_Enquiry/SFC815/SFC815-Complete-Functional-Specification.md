# SFC815 -- LIC/SAT Teacher Token Pay Rate Enq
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

The LIC/SAT Teacher Token Pay Rate Enq module (SFC815CL/SFC815) is a read-only
subfile enquiry over the effective-dated pay rate records (SFCTPX) of the Licence/
Satellite teacher token incentive scheme. The screen opens defaulted to the first
current rate record; the user may enter a different effective date, which is validated
for calendar correctness (SGM525) and year range (DAT506) before the list is reloaded.
Each listed row shows the selection marker, effective date, end date, description,
working hours From/To, and token percentage. Typing 'I' in the Sel column opens a
detail screen with the full record plus last-updated audit information (date, time, and
user name from the School User master).

The controller performs no authority check and hard-codes enquiry mode 'I'; the
program's 'M' selection-return mode is unreachable through it.

The module targets the OPM compilation environment on IBM i (AS/400) and uses classic
fixed-format RPG with a command-key driven subfile loop.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SFC815CL.CLP | CL controller (parameter pass-through; no auth) | 01_SOURCE_FILE\SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq\SFC815CL.CLP |
| SFC815.RPG | Main RPG program (283 lines) | 01_SOURCE_FILE\SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq\SFC815.RPG |
| SFC815FM.DSPF | Display file (SCRN1/2/3/4) | 01_SOURCE_FILE\SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq\SFC815FM.DSPF |
| SCHUSR.pf | School User master layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |
| SGM525.rpg | Date validation reference | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| DAT506.rpg / DAT508.rpg | Date utility references | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### 1.2 Scope

**In scope:** everything done by SFC815CL and SFC815 with the staged sources: parameter
handling, default effective-date derivation, date validation, subfile load and paging,
Sel-column handling, the detail screen, and the update-user name lookup.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical file
definition of SFCTPX itself.

---

## 2. Program Overview

### 2.1 SFC815CL -- CL Controller

A 12-line controller. It declares three variables -- FPSDT (8,0 start date), FPFRH
(5,2 from-hours), MTDEQ (1 char, VALUE 'I') -- and calls SFC815 passing all three.
There is NO authority check (no SGM580, no RTVUSRPRF). FPSDT and FPFRH are passed
uninitialised, so the program always starts in defaulted mode. Because MTDEQ is
hard-coded to 'I', the program's 'M' selection-return mode can never be reached through
this controller.

### 2.2 SFC815 -- LIC/SAT Token Pay Rate Enquiry RPG

A fixed-format OPM RPG program (283 lines staged; created by Janice Tay, modified
19/09/2024; header note "LIC/SAT Tchr Token Incentive Pay Rate Enquiry"; modification
log line "020926 TAYLH Add SEL in browse list"). Main characteristics:

- Opens SFC815FM (WORKSTN), MENUCTL, SCHUSR, SFCTPX -- all database files input only.
- Accepts three parameters: start date (8), from hours (5,2), mode/enquiry flag (1).
- If mode = 'M', turns on indicator 61 (selection mode footer hints).
- Initialisation: chains MENUCTL; DAT508 system date; DAT507 DMY->YMD into WSYSDT.
- Default start date: when the parameter date is zero, scans SFCTPX sequentially for
  the first record with end date (SFPEDT) = 0 OR >= WSYSDT and takes its effective date
  (SFPSDT); fallback is the last SFPSDT scanned (XFPSDT). The result is converted to
  DD/MM/YYYY into the screen field VFPSDT.
- Main loop: EXFMT SCRN1; Cmd01 (KA) ends. On every pass the entered date (if non-zero)
  is re-validated: DAT507 DMY->YMD, SGM525 calendar check (failure -> ERR,1 "Invalid
  date entered.", indicator 21), DAT506 year-range check (failure -> DAT506 writes the
  message into ERROR, indicator 21).
- Indicator 02 (CHANGE) -> NEWOPT reload; N51 (no records) -> redisplay; otherwise the
  Sel column of the loaded subfile rows is processed: 'X' + mode 'M' returns the row's
  effective date and from-hours to the caller and ends; 'I' -> DSPDTL detail screen;
  any other non-blank -> cleared.
- Subroutines: NEWOPT (position + clear + reload), LDSFLE (read + format rows), DSPDTL
  (detail screen via keyed chain and EXFMT SCRN4 inside an unconditional DO/ENDDO).
- Compile-time error table ERR; one message assigned: ERR,1 "Invalid date entered."

### 2.3 SFC815FM -- Display File

Four record formats, 24x80:

- **SCRN1** (control): program name 'SFC815'; centred system name (row 1); date/time;
  title 'LIC/SAT Tchr Token Incentive Pay Rate Enq' (row 2); label 'Start at Effective
  Date' (row 3) and input VFPSDT (row 3, col 28, 8-digit DD/MM/YYYY, underlined;
  highlighted by indicator 21); column headings rows 5-6 (Sel / Effective Date / End
  Date / Description / Hrs From / Hrs To / Token %); SFLSIZ 16, SFLPAG 15, SFLRCDNBR
  SFSTRT; display indicators N50+N51 (SFLDSP), 50 (SFLCLR); CHANGE(02); CF01; KEEP.
- **SCRN2** (subfile detail, row 7): SEL (col 2, 1 char, turquoise, underlined),
  YFPSDT (Effective Date, col 4), YFPEDT (End Date, col 15), YFPDSC (Description, col
  26, 33 chars), YFPFRH (From, col 60, 5.2), YFPTOH (To, col 67), YFPRAT (Token %, col
  74, 4.2 with % edit); hidden ZFPSDT/ZFPEDT (8S 0H) carry the row's numeric keys.
- **SCRN3** (footer): system screen title (row 23); 'Cmd 01 = Return' (row 24); ERROR
  message field (row 22, col 10, red, 60 chars); selection hints: 'Sel: I-Enq' (row 24,
  col 25, when 61 off) / 'Sel: I-Enq  X-Sel Rec' (row 24, col 38, when 61 on).
- **SCRN4** (record detail, 'SFC815-2', title 'Lic/Sat Tchr Token Incentive
  Rate-Enq'): Description (row 8), Effective Date (row 4), End Date (row 6), Working
  Hrs From (row 10), Working Hrs To (row 12), Token % (row 14), Last Updated By -- user
  number (row 17, col 30) and name (row 17, col 43), Last Updated Date (row 18, col
  30) and Time (row 18, col 43). CF01 declared.

---

## 3. Functional Specification

### 3.1 SFC815CL -- Launch

Declarations only; calls SFC815 with (uninitialised date, uninitialised hours, 'I').
No security, no message handling, no return-value capture.

### 3.2 SFC815 -- Initialisation

1. Chain MENUCTL for header/footer text.
2. DAT508 system date -> SCDATE; DAT507 DMY->YMD -> WSYSDT.
3. Indicator 61 (selection mode) set only when the mode parameter = 'M'.
4. Start-date resolution: use the parameter if non-zero; otherwise scan SFCTPX for the
   first record with open (SFPEDT = 0) or current (SFPEDT >= WSYSDT) validity and take
   its effective date; fallback: the last effective date scanned.
5. Convert the resolved date to DD/MM/YYYY into VFPSDT; run NEWOPT; enter the main loop.

### 3.3 SCRN1 Command Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return, CF01) | Exit | Ends the program (returns to menu). |
| Enter (no key) | Validate / act on Sel | Re-validates the date, then processes the Sel column of loaded rows (Section 3.5). |
| Enter after a field change (CHANGE, 02) | New search | Reloads the subfile from the entered date (NEWOPT). |
| Roll keys | Page | Pages through the loaded subfile rows. |

### 3.4 Date Validation (every non-Cmd01 pass)

When VFPSDT is non-zero: convert DD/MM/YYYY -> YYYYMMDD (DAT507); SGM525 calendar
check -- 'Y' (invalid) shows "Invalid date entered." and highlights the field; DAT506
year-range check -- on failure DAT506 writes its own message into the error field; both
failures redisplay SCRN1 without reloading the list. A blank VFPSDT skips validation.

### 3.5 Sel-Column Processing (subfile not empty)

The program reads the loaded subfile rows (READC):

- **SEL = 'X' and mode = 'M':** the row's effective date and from-hours are moved into
  the parameter fields and the program ends (selection-return path). Unreachable via
  SFC815CL (mode is hard-coded 'I').
- **SEL = 'I':** DSPDTL runs (Section 3.6); afterwards the marker is cleared, the row
  is updated, and the main screen redisplays.
- **Any other non-blank SEL:** the marker is silently cleared and the row updated.

### 3.6 DSPDTL -- Record Detail Screen

Builds a 3-part key (effective date, end date, from hours) from the selected row's
hidden fields and chains SFCTPX. When found, formats the detail fields (dates converted
YMD->DMY via DAT507; description; hours band; token %; update date/time), chains SCHUSR
on the update user number and -- as written -- moves the user name when the chain does
NOT find a match (N92), then displays SCRN4 in an unconditional DO/ENDDO loop. The
staged source contains no exit-condition test inside the loop; normal exit behaviour is
Unable to determine from source code (see Section 23.4).

### 3.7 NEWOPT / LDSFLE -- List Load

NEWOPT positions SFCTPX at the validated effective date (SETLL), resets the subfile
counters, clears the subfile (indicator 50), and calls LDSFLE, which reads records
forward to end of file, formatting each row (dates converted, hours and rate moved,
description copied) and writing SCRN2 rows until the page is exhausted or the file ends.
Indicator 51 marks "records loaded"; the subfile displays only when it is on.

---

## 4. Logical Application Structure

```
Menu
 |-- SFC815CL          CL controller (params: date, hours, mode 'I'; no auth)
 |    |-- SFC815       Main program
 |         |-- SCRN1   Control: Start at Effective Date entry
 |         |-- SCRN2   Subfile detail rows with Sel column (15 per page)
 |         |-- SCRN3   Footer + error line
 |         |-- SCRN4   Record detail ('SFC815-2')
 |         |-- Validation
 |         |    |-- SGM525  Calendar date check
 |         |    |-- DAT506  Year-range check
 |         |-- Utilities
 |         |    |-- DAT508  System date with century
 |         |    |-- DAT507  Date format conversion
 |         |-- Files (read-only)
 |              |-- MENUCTL Screen text
 |              |-- SFCTPX  Rate records (list + detail)
 |              |-- SCHUSR  School user master (By name)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SFC815CL, which calls SFC815 with mode 'I' and no date.
2. SFC815 defaults the start effective date to the first current rate record.
3. The list loads from that date forward (15 rows per page).
4. Entered dates are validated (calendar, then year range) before reload; failures show
   a message and keep the user on the screen.
5. Sel 'I' opens the detail screen for a row; Sel 'X' works only in mode 'M' (dead via
   this controller). Cmd01 exits. Nothing is ever written.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu calls SFC815CL] --> B[CLP sets mode I, uninitialised date and hours]
    B --> C[CALL SFC815, chain MENUCTL for header and footer]
    C --> D{Start date parameter supplied?}
    D -- no --> E[Scan SFCTPX for first record with open or current end date, use its effective date]
    D -- yes --> F[Use supplied date]
    E --> G[SCRN1 opens with Start at Effective Date filled]
    F --> G
    G --> H{User action}
    H -- Cmd01 Return --> I[Program ends, return to menu]
    H -- Date changed and entered --> J{SGM525 calendar check}
    J -- invalid --> K[Error Invalid date entered, highlight field] --> G
    J -- valid --> L{DAT506 year range check}
    L -- invalid --> M[DAT506 message, highlight field] --> G
    L -- valid --> N[Position SFCTPX at date, clear and reload subfile 15 rows]
    N --> G
    H -- Sel I entered --> O[Chain SFCTPX on hidden row keys, open SCRN4 detail]
    O --> P[Show dates, hours band, token pct, last updated by date time] --> G
    H -- Sel X with mode M --> Q[Return selected date and hours to caller and end, unreachable via SFC815CL]
```

---

## 6. Decision Logic

### 6.1 Default Effective-Date Decision

Only when the parameter date is zero. The scan stops at the first record whose end date
is zero (open-ended) or not earlier than the system date; that record's effective date
becomes the list start. If the scan reaches end of file without a match, the last
effective date seen is used.

### 6.2 Validation Gates

Both checks run on every non-exit pass when the date field is non-zero. SGM525 returns
'Y' for invalid; DAT506 signals failure by writing a message into the error field.
Indicator 21 drives the field highlight. A failed check never reloads the list.

### 6.3 Sel Decision Table

| SEL value | Mode 'I' (normal) | Mode 'M' |
|---|---|---|
| 'X' | Silently cleared | Returns row date/hours to caller, program ends |
| 'I' | Opens detail screen SCRN4 | Opens detail screen SCRN4 |
| Other non-blank | Silently cleared | Silently cleared |
| Blank | Nothing | Nothing |

### 6.4 Detail Chain Decision

DSPDTL chains SFCTPX on the row's hidden 3-part key. If the chain fails (N91 false),
the DO loop body does not execute and the routine simply ends (the loop condition is
"N91 -- while not found"). Found rows are formatted and displayed.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Defaulted list | List loaded from the defaulted effective date | Initialisation NEWOPT | Date entry / validation |
| Searched list | List loaded from an entered, validated date | NEWOPT after successful validation | New date / Sel action |
| Detail view | SCRN4 displayed for one record | Sel 'I' | Detail loop exit (Unable to determine from source code) |
| Exited | Program ended | Cmd01; or Sel 'X' in mode 'M' | -- |

---

## 8. Business Rules

### BR-001: Controller Performs No Authority Check

**Rule:** SFC815CL contains no School User (SGM580) or any other authority check. It
only declares the three parameters and calls SFC815. Access control is whatever the
calling menu and IBM i object authority enforce.

Source: SFC815CL.CLP lines 1-12 (whole program: DCL FPSDT/FPFRH/MTDEQ, CALL PGM(SFC815)
PARM, ENDPGM).

### BR-002: Controller Hard-Codes Enquiry Mode

**Rule:** The controller passes the mode parameter as 'I' (enquiry). The program's
selection/return mode ('M') -- which lets a caller pick a rate row and receive its
effective date and from-hours back -- can never be reached through this controller. The
start-date and from-hours parameters are passed uninitialised, so the module always
starts in defaulted mode.

Source: SFC815CL.CLP line 6 (MTDEQ VALUE('I')); SFC815.RPG lines 51-53, 146-151; DSPF
SCRN3 rows 88-90.

### BR-003: Default Start Effective Date Is the First Current Rate

**Rule:** When no start date is supplied, the program scans the rate file sequentially
and picks the effective date of the first record whose end date is zero (open-ended) or
on/after the current system date. If no such record exists, it uses the effective date
of the last record scanned.

Source: SFC815.RPG lines 58-73.

### BR-004: Entered Effective Date Must Pass Calendar and Year-Range Checks

**Rule:** When a non-blank Start at Effective Date is entered, the program converts it
from DD/MM/YYYY to YYYYMMDD and checks it twice: (1) calendar validity via SGM525 -- on
failure "Invalid date entered." is shown and the entry field is highlighted; (2)
year-range validity via DAT506 -- on failure DAT506 writes its own message into the
error field and the same highlight is set. The list is not reloaded on failure.

Source: SFC815.RPG lines 96-124; DSPF lines 66-69.

### BR-005: The Listing Starts at the Effective Date and Runs to End of File

**Rule:** When the subfile is (re)loaded, the program positions the rate file at the
(validated) effective date and reads every record from that position forward until the
end of the file, displaying 15 rows per page (subfile size 16). Earlier records are
never shown.

Source: SFC815.RPG lines 181, 193-234; DSPF lines 34-35.

### BR-006: Each Detail Row Shows the Rate and Its Validity Period

**Rule:** Every listed record shows: the selection marker column, effective date and end
date (converted from YYYYMMDD to DD/MM/YYYY), description, working hours From and To,
and the token percentage rate. The hidden effective/end-date and from-hours values of
each row are retained as selection keys.

Source: SFC815.RPG lines 198-223; DSPF SCRN2 layout.

### BR-007: Sel Column 'I' Opens the Record Detail Screen

**Rule:** Typing 'I' in the Sel column of a listed row and pressing Enter opens the
detail screen (SCRN4) for that record: description, effective date, end date, working
hours From/To, token %, and the last-updated audit block. After the detail screen
closes, the marker is cleared and the list redisplays. Any other character typed in Sel
is silently cleared.

Source: SFC815.RPG lines 142-169, 238-280.

### BR-008: Last-Updated Name Is Looked Up from the School User Master

**Rule:** The detail screen resolves the last-updated-by user name by chaining the rate
record's update user number against the School User master. As written in the source,
the name is moved to the display field when the chain does NOT find a match -- the
opposite of the expected behaviour. Documented as-written and flagged as a technical
observation (same pattern as sibling module SFC814).

Source: SFC815.RPG lines 272-274.

### BR-009: The Module Is Strictly Read-Only

**Rule:** All database files are opened for input only. The module never inserts,
updates, or deletes any record and never submits a batch job.

Source: SFC815.RPG lines 16-20; no WRITE/UPDATE/DELT operations.

### BR-010: Detail Screen Loop Has No Visible Exit Test

**Rule:** The detail routine wraps the detail screen display in an unconditional loop.
The staged source contains no test that leaves the loop when a key is pressed on the
detail screen. How the user exits the detail screen in normal operation cannot be
proven from the staged source.

Source: SFC815.RPG lines 246-278; DSPF line 94. Exit behaviour: Unable to determine
from source code.

---

## 9. User Stories

### US-001 | Browse LIC/SAT Token Pay Rate Records from a Chosen Effective Date

**As a** Payroll Administration user,
**I want to** list all LIC/SAT teacher token pay rate records starting from an effective
date I choose,
**so that** I can check which token incentive rate applies and from when.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**

- Given the module opens with no date supplied by the caller, then the Start at
  Effective Date field is pre-filled with the effective date of the first rate record
  whose end date is open (zero) or still current (on/after today); if none exists, with
  the last record scanned's effective date.
- Given I enter a valid date and press Enter, then the list is cleared and reloaded with
  every rate record from that date onward, 15 rows per page.
- Given a listed record, then the row shows: effective date and end date (DD/MM/YYYY),
  description, working hours From and To, and the token percentage.
- Given no records exist from the entered date onward, then the subfile shows no rows
  and no error is raised.
- Given I use the Roll keys, then I page through the loaded rows.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006

### US-002 | View the Full Detail of One Rate Record

**As a** Payroll Administration user,
**I want to** open a detail screen for a listed rate record,
**so that** I can see its complete validity period, hours band, rate, and who last
updated it.

**Priority:** P1 -- Should Have | **Confidence:** Medium (BR-008, BR-010)

**Acceptance Criteria:**

- Given I type 'I' in the Sel column of a listed row and press Enter, then the detail
  screen (SFC815-2) opens showing description, effective date, end date, working hours
  From/To, token %, and the last-updated audit block.
- Given the detail screen is open, then it shows the last updated by (user number and
  name), last updated date (DD/MM/YYYY) and time (HH:MM:SS). NOTE: as written, the name
  is moved when the School User lookup fails (BR-008).
- Given I close the detail screen and return, then the selection marker on the list row
  is cleared and the list redisplays. Normal exit behaviour from the detail screen is
  Unable to determine from source code (BR-010).
- Given I type any character other than 'I' in the Sel column, then it is silently
  cleared when I press Enter.

**Business Rules Covered:** BR-006, BR-007, BR-008, BR-010

### US-003 | Validate the Entered Effective Date Before Listing

**As a** Payroll Administration user,
**I want to** be told when the date I type is not a real calendar date or outside the
allowed year range,
**so that** I do not get a misleading empty or wrong list.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria:**

- Given I enter a date that is not a valid calendar date (SGM525), then "Invalid date
  entered." is shown in red at row 22 and the entry field is highlighted; the list is
  not reloaded.
- Given the date fails the year-range check (DAT506), then DAT506's message is shown in
  the same error line and the field is highlighted; the list is not reloaded.
- Given I leave the date field blank, then no validation runs and the current default
  date remains in effect.

**Business Rules Covered:** BR-004

### US-004 | Exit the Enquiry at Any Time

**As a** Payroll Administration user,
**I want to** leave the enquiry with the Return key,
**so that** I can get back to the menu quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria:**

- Given I press Cmd01 (Return) on the main screen, then the program ends and I return to
  the calling menu.
- Given the module is read-only, then leaving it never changes any data.

**Business Rules Covered:** BR-009, BR-001

---

## 9A. Embedded ERD (Business View)

> **Module:** LIC/SAT Teacher Token Pay Rate Enq (SFC815CL / SFC815)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SFCTPX, SCHUSR, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| LIC/SAT Token Pay Rate Record | SFCTPX | SCSRC | 3-part key: Effective Date + End Date + From Hours (KLIST order in DSPDTL); full definition not staged | Central -- listed from the effective date forward; keyed chain for the detail screen |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Last-updated-by name resolution on the detail screen |
| System Control | MENUCTL | CTLSRC | (chain on key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAY_RATE {
        numeric EffectiveDate
        numeric EndDate
        string Description
        numeric HoursFrom
        numeric HoursTo
        numeric TokenPercent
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
    TOKEN_PAY_RATE }o--|| SCHOOL_USER : "last updated by"
    SYSTEM_CONTROL ||--o{ TOKEN_PAY_RATE : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 LIC/SAT Token Pay Rate Record (SFCTPX)

**Purpose:** Each record is one effective-dated pay rate for the LIC/SAT teacher token
incentive scheme. SFC815 only reads this file: sequential listing from a positioned
effective date, plus a keyed chain for the detail screen.

> **Gap:** the SFCTPX physical file source is not staged. The fields below are inferred
> from SFC815.RPG field names and the SCRN2/SCRN4 labels only. Full record layout:
> Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Effective Date | SFPSDT | Numeric 8,0 | Key 1 (inferred from KLIST KTPX) | Stored YYYYMMDD; displayed DD/MM/YYYY via DAT507 |
| End Date | SFPEDT | Numeric 8,0 | Key 2 (inferred) | Zero = open-ended; compared against the system date for the default listing start |
| From Hours | SFPFRH | Numeric 5,2 | Key 3 (inferred) | Start of the working-hours band the rate applies to |
| To Hours | SFPTOH | Numeric 5,2 | -- | End of the working-hours band |
| Description | SFPDSC | Character 33 (list) / 40 (detail field) | -- | Rate description |
| Token Percent | SFPRAT | Numeric 4,2 | -- | Token incentive percentage |
| Update Date | SFPDUD | Numeric 8,0 | -- | YYYYMMDD; displayed DD/MM/YYYY |
| Update Time | SFPDUT | Numeric 6,0 | -- | HHMMSS |
| Update By (user number) | SFPDUI | Numeric 5,0 | -- | Chained against School User Master |

#### 9A.3.2 School User Master (SCHUSR)

**Purpose:** Register of school users. Read-only; chained by the update user number to
resolve the display name on the detail screen.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy; keyed on SCHNUM).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chain target of SFPDUI |
| User Name | SCHNAM | Character 30 | -- | Shown as "Last Updated By" name (BR-008 quirk) |
| Updated By | SCHUID | Numeric 5,0 | -- | Not used by SFC815 |

#### 9A.3.3 System Control (MENUCTL)

**Purpose:** Centred system name (SCRN1 row 1, SCRN4 row 1) and footer text (SCRN3 row
23, SCRN4 row 21). Chain on key 1. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header line |
| Screen Title | CTLSCR | Character 78 | Footer line |

### 9A.4 Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign key
constraints.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | LIC/SAT Token Pay Rate Record | School User Master | SFCTPX -> SCHUSR | Many-to-one, read-only | Confirmed (with logic quirk) | Detail screen chains by update user number; name moved on chain failure as written (BR-008). |
| R-002 | LIC/SAT Token Pay Rate Record | System Control | SFCTPX -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text on both screens. No writes. |
| R-003 | LIC/SAT Token Pay Rate Record | itself (validity periods) | SFCTPX | One-to-many over time | Inferred | Effective/end date pairs make the file an effective-dated rate table. Uniqueness: Unable to determine from source code. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Effective-dated rate table | Rates are versioned by effective date with an open-ended end date (zero) for the current rate. |
| Default listing start | First record with end date zero or >= system date wins; otherwise the last record scanned. |
| Positioning + sequential read | SETLL at the effective date, then sequential READs to end of file for the list. |
| Keyed chain for detail | DSPDTL re-chains SFCTPX on the row's hidden Effective Date + End Date + From Hours values. |
| Read-only module | All files opened IF; no writes, no batch, no delete. |
| Display date conversion | Stored dates are YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SFCTPX file definition not staged | Full layout, key definition, and record length cannot be confirmed. | Migration risk |
| Field meanings inferred | Hours band, token %, description semantics inferred from names/labels. | Confirm against live data |
| Last-updated name logic reversed | SCHUSR chain moves the name on chain failure (N92). | Display correctness risk |
| No referential integrity | R-001 is application-enforced. | Data integrity risk |
| Shared date utilities | DAT506, DAT507, DAT508, SGM525 are external dependencies (all staged or CTLSRC). | Deployment dependency |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Start at Effective Date (non-blank) | Valid calendar date (SGM525) | "Invalid date entered." at row 22; field highlighted (indicator 21) |
| V-002 | SCRN1 | Start at Effective Date (non-blank) | Year range (DAT506) | DAT506 message shown; field highlighted |

No other validation exists; a blank date keeps the current default.

---

## 11. Business Objects

| Object | Type | Role |
|---|---|---|
| LIC/SAT token pay rate schedule | SFCTPX records | The data being enquired |
| Effective-dated rate versions | SFCTPX effective/end date pairs | Validity periods per rate |
| School User register | SCHUSR | Name resolution |
| System control record | MENUCTL | Screen text |

---

## 12. Database Analysis

### 12.1 SFCTPX -- LIC/SAT Token Pay Rate Record

Keyed file, opened input-only. Two access patterns: (1) SETLL at the effective date +
sequential READ for the list; (2) keyed CHAIN on (effective date, end date, from hours)
for the detail screen. Fields used: effective date, end date, description, hours From,
hours To, token %, update date, update time, update user. Full layout: Unable to
determine from source code (file source not staged).

### 12.2 SCHUSR -- School User Master

Keyed file, input-only. Chained by update user number (SCHNUM) for the name (SCHNAM,
30 chars). Source staged: `_SUBPROGRAMS\SCHUSR.pf`.

### 12.3 MENUCTL -- System Control

Disk file, input-only. Chained on key 1 for CTLCTR and CTLSCR.

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAY_RATE {
        numeric EffectiveDate
        numeric EndDate
        string Description
        numeric HoursFrom
        numeric HoursTo
        numeric TokenPercent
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
    TOKEN_PAY_RATE }o--|| SCHOOL_USER : "last updated by"
    SYSTEM_CONTROL ||--o{ TOKEN_PAY_RATE : "screen header for"
```

---

## 13. Data Flow

1. Menu -> SFC815CL -> SFC815: start date (blank), from hours (blank), mode 'I'.
2. SFC815 -> DAT508: system date with century -> SCDATE; DAT507 -> WSYSDT (YMD).
3. SFCTPX scan -> default effective date -> VFPSDT (DMY display).
4. User date -> DAT507 -> SGM525 / DAT506 validation gates -> WFPSDT (YMD).
5. SFCTPX (positioned from WFPSDT) -> SCRN2 rows (converted dates, hours, rate,
   description); row hidden keys -> DSPDTL chain -> SCRN4 detail fields; SFPDUI ->
   SCHUSR chain -> name field.
6. No data flows out except the mode-'M' return path (dead via this controller). No
   files are written.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record

- Entry field: Start at Effective Date (row 3, col 28; 8-digit DD/MM/YYYY, underlined;
  reverse-video highlight on validation failure).
- Display: program name, system name, date/time, title, column headings.
- Subfile control: size 16, page 15; displayed only when records loaded; cleared on
  reload.

### 14.2 SCRN2 -- Detail Row (row 7)

| Column | Field | Format | Business meaning |
|---|---|---|---|
| 2 | Sel | 1 char, turquoise | 'I' = show detail; 'X' = select (mode M only) |
| 4 | Effective Date | DD/MM/YYYY | Rate validity start |
| 15 | End Date | DD/MM/YYYY | Rate validity end (blank/zero = open) |
| 26 | Description | 33 chars | Rate description |
| 60 | From | 5.2 | Working hours band start |
| 67 | To | 5.2 | Working hours band end |
| 74 | Token % | 4.2 with % | Token incentive rate |

### 14.3 SCRN3 -- Footer and Error Line

System screen title (row 23); ERROR message (row 22, col 10, red); 'Cmd 01 = Return'
(row 24); selection hints 'Sel: I-Enq' (enquiry mode) or 'Sel: I-Enq  X-Sel Rec'
(selection mode, indicator 61).

### 14.4 SCRN4 -- Record Detail ('SFC815-2')

Description, Effective Date, End Date, Working Hrs From/To, Token %, Last Updated By
(number + name), Last Updated Date + Time. All output-only.

---

## 15. Reports

None. The module has no print or batch function.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called for | Availability |
|---|---|---|
| DAT508 | System date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC) |
| SGM525 | Calendar date validity check | Available (staged in _SUBPROGRAMS\SGM525.rpg) |
| DAT506 | Year-range check (writes its own error message) | Available (staged in _SUBPROGRAMS\DAT506.rpg) |

### 16.2 Display Files

| File | Record formats | Notes |
|---|---|---|
| SFC815FM | SCRN1, SCRN2 (subfile), SCRN3, SCRN4 | 24x80, CF01, CHANGE(02), KEEP |

---

## 17. Error Handling

One in-module message: ERR,1 "Invalid date entered." (SGM525 calendar failure), shown
in red at SCRN3 row 22 with the entry field highlighted. The DAT506 year-range failure
message text is produced by DAT506 itself. There is no other error handling; file or
authority errors would surface only as standard IBM i job messages -- Unable to
determine from source code.

---

## 18. Security

No authority check exists in the controller or the program. No CLP wrapper security --
called directly (via SFC815CL) from the menu/job; authorisation enforced by the calling
menu and IBM i object authority. All database access is read-only. The mode parameter
allows a future caller to select rows and receive values back, but the staged controller
hard-codes enquiry mode.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Calling menu] --> SFC815CL[SFC815CL controller, mode I]
    SFC815CL --> SFC815[SFC815 main program]
    SFC815 --> DAT508[DAT508 system date utility]
    SFC815 --> DAT507[DAT507 date conversion utility]
    SFC815 --> SGM525[SGM525 calendar date check]
    SFC815 --> DAT506[DAT506 year range check]
```

| Level | Program | Notes |
|---|---|---|
| 0 | Menu | Calls SFC815CL |
| 1 | SFC815CL | Pass-through controller |
| 2 | SFC815 | Main program |
| 3 | DAT508, DAT507, SGM525, DAT506 | Shared date utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SFC815CL[SFC815CL controller] --> SFC815[SFC815 RPG]
    SFC815 --> SFC815FM[SFC815FM display file]
    SFC815 --> SFCTPX[SFCTPX rate file]
    SFC815 --> SCHUSR[SCHUSR school user file]
    SFC815 --> MENUCTL[MENUCTL control file]
    SFC815 --> DAT508[DAT508 utility]
    SFC815 --> DAT507[DAT507 utility]
    SFC815 --> SGM525[SGM525 utility]
    SFC815 --> DAT506[DAT506 utility]
```

---

## 21. Logical Architecture

Presentation layer: SFC815FM (subfile + detail screens). Application layer: SFC815
(single RPG program, three subroutines) launched by the pass-through controller
SFC815CL. Data layer: three input-only disk files plus four shared utility programs. No
persistence, no batch, no messaging.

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

Moderate. 283 lines; three subroutines; two access patterns over SFCTPX (positioned
sequential read + keyed chain); dual validation gates; a dead selection-return mode.

### 23.2 Notable Patterns

- Same NEWOPT/LDSFLE subfile skeleton as sibling module SFC814, extended with a Sel
  column (modification log: "020926 TAYLH Add SEL in browse list").
- Effective-dated master pattern: open-ended records use end date = 0.
- Mode parameter pattern ('I' enquiry / 'M' selection-return) common in this family.

### 23.3 Missing Documentation

- SFCTPX file definition is not staged; field semantics are inferred from usage.
- DAT506's exact failure message text is produced at runtime by DAT506; its staged
  source confirms the interface but the message catalogue was not re-verified line by
  line for this document.

### 23.4 Commented-out / Removed Code

- SFC815.RPG lines 141, 167: sequence-number-area markers ("02096C") and pipe markers
  ("|") annotate the SEL-processing block added in the 2024-09-26 change; they are not
  comments. No column-7 '-' commented-out source lines were found.
- Quirk 1 (same as SFC814): the SCHUSR name move executes on N92 (chain failure), lines
  273-274 -- documented as-written in BR-008.
- Quirk 2: the DSPDTL DO/ENDDO loop (lines 246-278) has no exit-condition test; exit
  from SCRN4 relies on behaviour outside the staged source (Unable to determine from
  source code, BR-010).
- Dead path: the SEL='X' + mode 'M' return (lines 146-151) is unreachable via
  SFC815CL because MTDEQ is hard-coded 'I'.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SFCTPX | LIC/SAT token pay rate records | Not found (not staged; no staged copy in _SUBPROGRAMS) |
| SCHUSR | School User master | Available (staged copy in _SUBPROGRAMS\SCHUSR.pf) |
| MENUCTL | System control | Available (CTLSRC) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| DAT508 | System date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| SGM525 | Calendar date validity check | Available (staged in _SUBPROGRAMS\SGM525.rpg) |
| DAT506 | Year-range check | Available (staged in _SUBPROGRAMS\DAT506.rpg) |

### A.3 Display Files

| File | Availability |
|---|---|
| SFC815FM | Available (staged in module folder) |

### A.4 Printer Files

None.

### A.5 Summary

| Category | Available | Not found |
|---|---|---|
| Database files | 2 | 1 |
| Programs | 4 | 0 |
| Display files | 1 | 0 |
| Printer files | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SFC815CL.CLP | 12 | 01_SOURCE_FILE\SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq\SFC815CL.CLP |
| SFC815.RPG | 283 | 01_SOURCE_FILE\SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq\SFC815.RPG |
| SFC815FM.DSPF | 149 | 01_SOURCE_FILE\SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq\SFC815FM.DSPF |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document set generated from staged sources (S417 batch) |

---

## Appendix D: Program Call Matrix

### SFC815CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SFC815 | Main program (PARM FPSDT, FPFRH, MTDEQ='I') | Module folder (Available) |

### SFC815.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date with century | _SUBPROGRAMS\DAT508.rpg (Available) |
| DAT507 | Date format conversion | CTLSRC (Available (CTLSRC)) |
| SGM525 | Calendar date validity check | _SUBPROGRAMS\SGM525.rpg (Available) |
| DAT506 | Year-range check | _SUBPROGRAMS\DAT506.rpg (Available) |

---

*End of SFC815 Functional Specification -- Business View v2.0*
*Traced to local staged sources: SFC815CL.CLP, SFC815.RPG, SFC815FM.DSPF*
*Document standard: Business View v2 | December 2026*