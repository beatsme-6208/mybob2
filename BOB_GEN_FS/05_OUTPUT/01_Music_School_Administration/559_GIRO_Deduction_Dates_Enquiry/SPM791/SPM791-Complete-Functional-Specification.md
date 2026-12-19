# SPM791 -- GIRO Deduction Dates Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.1 and Section 9A |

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

The GIRO Deduction Dates Enquiry module (S559) is a read-only display that lists, for
a given year, all GIRO deduction schedule records with their submission date,
scheduled deduction date, actual submission date, actual value date, created/updated
date, and created-by user name. The controller (SPM791CL) retrieves the user profile
and calls SGM580 with program name 'SPM791', minimum level 1; if the cancellation code
is not 'OK', the CLP ends without calling the RPG. The user enters a 4-digit year
(default: current system year); the program validates it (non-blank, valid date,
within range) then pages forward through the GIRO schedule header file (SPTGSH)
showing up to 13 records per page. For each record, the program resolves the actual
submission and value dates from the GIRO history file (SPTGOH) or the SPM GIRO file
(SPMGOH via logical view SPMGOHL1) and resolves the created-by name from the user
profile. The module is strictly read-only with no row selection.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SPM791CL.clp | 01_SOURCE_FILE\SPM791_GIRO_Deduction_Dates_Enquiry\ | Controller (20 lines; SGM580 auth) |
| SPM791.rpg | same folder | Main program (219 lines) |
| SPM791FM.dspf | same folder | Display file (SCRN1, SCRN2, SCRN3) |

### 1.2 Scope

In scope: controller auth gate, startup year default, year validation, GIRO schedule
list loading with actual-date resolution and user name lookup, paging, and exit. Out
of scope: the GIRO processing that creates SPTGSH / SPTGOH / SPMGOH records, and the
internals of SGM580 (documented under shared utilities).

---

## 2. Program Overview

### 2.1 SPM791CL (Controller)

Retrieves the user profile via RTVUSRPRF into &ASUSR. Calls SGM580 with parameters
('SCH', &ASUSR, &MINLVL(1), &INNBR, &USRLVL, 'SPM791', &CANCOD, &STRNUM, &SPELVL).
If &CANCOD <> 'OK', the CLP ends. Otherwise it calls SPM791 with &INNBR (the internal
number or user-level code returned by SGM580).

### 2.2 SPM791 (RPG)

Program header: created and modified by Tee Chong Hong (2004; 11/08/2006 change "To
fetch dates from SPMGOH instead of SPTGOH"). OPM RPG with *ENTRY PLIST (single
parameter INNUMB char 50, receives &INNBR) and workstation file SPM791FM. Opens
MENUCTL, SPTGSH (keyed), SPTGOH, SPMGOHL1 (rename SPMGOH), MENUPRL2 (MENUPRF L2
record) -- all input (read-only). Subroutines: NEWOPT (reposition + first page),
LDSFLE (page loader with DO SCRNSZ loop). SCRNSZ = 13.

### 2.3 SPM791FM (Display File)

Three record formats: SCRN1 (search screen with year field + subfile control, SFLSIZ
14 / SFLPAG 13, CF01, N55 ROLLUP(03), CHANGE(02)), SCRN2 (subfile row), and SCRN3
(overlay footer with "Cmd 01 = Return" and "Select with an 'X'" -- the latter is a
leftover hint with no corresponding handler). See Section 14.

---

## 3. Functional Specification

### 3.1 Startup

The controller calls SPM791 with &INNBR. The RPG:

1. Chains MENUCTL for the screen header.
2. Calls DATE10 for the screen date (SCDATE).
3. Converts SCDATE from DMY to YMD via DAT507 into CURDTE.
4. Extracts the first 4 characters (the year) as the default YEAR field value.
5. Runs NEWOPT with the default year to load the first page.

### 3.2 Search Screen

SCRN1 shows the year field (4 digits, pre-filled with the current system year) and
the subfile. The footer (SCRN3) shows "Cmd 01 = Return" and "Select with an 'X'"
(vestigial -- no selection handler exists in the RPG).

### 3.3 Validation (on Enter / Change Key)

The year field is validated in sequence:

1. If YEAR = 0 (blank/zero): display error 01 "Year must not be blanks !"; stop.
2. Build XYYMM = YEAR + '0101' (a YMD date). Convert to DMY (ZYYMM) via DAT507.
3. Call SGM525 with ZYYMM; if ERRFDT = 'Y' (invalid date), display error 02 "Year
   keyed in is Invalid !"; stop.
4. Call DAT506 with ZYYMM for year-range check; if an error text is returned, display
   it in the error line; stop.
5. If all checks pass, run NEWOPT.

### 3.4 Search (Subroutine NEWOPT)

NEWOPT sets INCDEF = YEAR (padded to 80 characters with trailing blanks to form the
full SPTGSH key), performs SETLL on SPTGSH, resets the row counter, clears indicators
50/51/55, writes the subfile control, and calls LDSFLE.

### 3.5 Result Loading (Subroutine LDSFLE)

LDSFLE uses a DO SCRNSZ (13) loop with ROLLUP(03) for paging. Each iteration reads
SPTGSH (indicator 55 for end-of-data). For each record:

1. Convert dates: DAT507 YMD->DMY on SGSBDT (submission date) into SUBDTE; SGSVDT
   (scheduled deduction date) into VALDTE; SGRCDT (created/updated date) into CREDTE.
2. Resolve actual dates: CHAIN SPTGOH on SGSBDT. If found, copy SGHCDT to ASDTE
   (actual submission) and SGHUDT to AVDTE (actual value date). If not found, CHAIN
   SPMGOHL1 (SPMGOH) on SGSBDT. If found there, copy the same two fields. If found in
   neither, set ASDTE = 0 and AVDTE = 0 (display as blank).
3. Resolve created-by name: CHAIN MENUPRL2 on SGRCID. If found, copy MENPRF to CRENAM;
   otherwise CRENAM = blank.
4. Write the subfile row.

### 3.6 Exit

Cmd01 (Return) sets the return indicator and ends the program. No writes occur
anywhere. There is no row selection logic.

---

## 4. Logical Application Structure

```
SPM791CL -> SPM791                (SGM580 auth gate, min level 1)
              startup   : MENUCTL (header), DATE10 (date), DAT507 (YMD),
                          YEAR = current system year
              SCRN1 loop: Cmd01 end ; change key (02) -> validate + NEWOPT ;
                          Roll key (03) -> next page
              VALIDATE  : YEAR non-zero ; SGM525 date format ; DAT506 year range
              NEWOPT    : SETLL SPTGSH on YEAR key ; LDSFLE
              LDSFLE    : DO 13 READ SPTGSH ; DAT507 date conversions (x3 per row) ;
                          CHAIN SPTGOH (actual dates) ; ELSE CHAIN SPMGOHL1 ;
                          CHAIN MENUPRL2 (created-by name) ; write row
              SCRN2     : 14-row subfile (13 displayed) ; no selection logic
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu runs SPM791CL, which retrieves the user profile, calls SGM580 (min level
   1, program 'SPM791'), and if authorised calls SPM791 with the internal number.
2. Startup seeds the year field with the current system year and loads the first page.
3. The user enters (or accepts) a year; the change key or Enter triggers validation.
4. Validation checks non-blank, date format, and year range; on failure an error
   message is displayed and the search does not proceed.
5. On valid year, the page loader reads SPTGSH forward (13 per page), converting
   dates, resolving actual dates from SPTGOH or SPMGOH, and resolving created-by
   names.
6. The Roll Keys load the next page; Cmd01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: GIRO Deduction Dates Enquiry] --> B[SPM791CL: RTVUSRPRF, SGM580 auth level 1]
    B --> C{CANCOD = OK?}
    C -- no --> D[CLP ends, no screen]
    C -- yes --> E[SPM791 starts with current year default]
    E --> F[Search screen SCRN1 with year field]
    F --> G{User action}
    G -- Cmd01 Return --> H[Exit module]
    G -- Enter / Change --> I[Validate year]
    I --> J{Year non-zero?}
    J -- no --> K[Error 01: Year must not be blanks]
    J -- yes --> L{Valid date format? SGM525}
    L -- no --> M[Error 02: Year keyed in is Invalid]
    L -- yes --> N{Within year range? DAT506}
    N -- no --> O[Display range error]
    N -- yes --> P[NEWOPT: SETLL SPTGSH on year, load page]
    P --> F
    G -- Roll key --> Q[Load next page, 13 rows]
    Q --> F
    F --> R[Display subfile: dates D-M-Y, actual dates, created-by name]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Auth gate | SGM580 CANCOD <> 'OK' | CLP ends; RPG not called |
| Year blank | YEAR = 0 | Error 01 displayed; no search |
| Year format | SGM525 ERRFDT = 'Y' | Error 02 displayed; no search |
| Year range | DAT506 returns error text | Error displayed; no search |
| Actual dates (primary) | CHAIN SPTGOH on SGSBDT found | ASDTE = SGHCDT; AVDTE = SGHUDT |
| Actual dates (fallback) | SPTGOH miss; CHAIN SPMGOHL1 on SGSBDT found | ASDTE / AVDTE from SPMGOH fields |
| Actual dates (miss) | Both SPTGOH and SPMGOH miss | ASDTE = 0; AVDTE = 0 (blank display) |
| Created-by name | CHAIN MENUPRL2 on SGRCID found | CRENAM = MENPRF |
| Created-by name (miss) | CHAIN MENUPRL2 miss | CRENAM = blank |
| Paging | ROLLUP key (03) | Next page of 13 from saved position |
| Exit | Cmd01 | Return to caller |

---

## 7. State Transitions

The module is a single-screen pager with no persisted state. Logical states:

| State | Entered by | Left by |
|---|---|---|
| Search screen idle | Startup | Cmd01, change key (validate), roll key |
| Validating | Change key / Enter | Error display (return to idle) or NEWOPT |
| Listing subfile | NEWOPT + LDSFLE | Roll key (next page), Cmd01 (exit) |

No record status fields are modified.

---

## 8. Business Rules

### BR-001: Controller Enforces School-Level Authority via SGM580

**Rule:** SPM791CL first retrieves the user profile (RTVUSRPRF), then calls SGM580
with program name 'SPM791', minimum level 1, and the caller's internal number. If the
cancellation code returned by SGM580 is not 'OK', the CLP ends without calling SPM791.
Only an authorised school user proceeds.

Source: SPM791CL.clp (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR 1 &INNBR &USRLVL
'SPM791' &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Startup Seeds the System Year as the Default

**Rule:** On startup the program chains MENUCTL for the header, calls DATE10 for the
screen date, converts it via DAT507 (DMY to YMD) into CURDTE, and extracts the first
4 characters (the year) as the default value in the YEAR field. The user then presses
Enter to search or overrides the year.

Source: SPM791.rpg startup section (CHAIN MENUCTL, CALL DATE10, CALL DAT507 SCDATE
DMY->YMD = CURDTE, YEAR = CURDTE(4A)).

### BR-003: Year Must Be Non-Blank

**Rule:** If the user leaves the year field at zero (all digits blank/zero), the
program displays error message 01 "Year must not be blanks !" and does not search.

Source: SPM791.rpg validation (YEAR IFEQ 0 -> ERR 1); SPM791.rpg table (01).

### BR-004: Year Must Be a Valid Date

**Rule:** The 4-digit year is combined with '0101' to form a YMD date (XYYMM). This is
converted to DMY (ZYYMM) via DAT507 and passed to SGM525 for format validation. If
SGM525 returns ERRFDT = 'Y' (invalid date), error message 02 "Year keyed in is
Invalid !" is displayed.

Source: SPM791.rpg validation (MOVEL YEAR+'0101' XYYMM; CALL DAT507 XYYMM YMD->DMY
ZYYMM; CALL SGM525 ZYYMM ERRFDT; ERRFDT IFEQ 'Y' -> ERR 2).

### BR-005: Year Must Be Within the Allowed Range

**Rule:** After the format check passes, the program calls DAT506 with the DMY date,
which performs a year-range check. If the year is out of range, DAT506 returns an
error text in the ERROR parameter, which is displayed in the screen's error line.

Source: SPM791.rpg validation (CALL DAT506 ZYYMM ERRFDT ERROR; ERROR IFNE *BLANK ->
display ERROR).

### BR-006: Records Are Listed by Year (Forward Page)

**Rule:** On a valid search, the program sets INCDEF to the 4-digit year (padded with
80 trailing blanks to form the full SPTGSH key), performs SETLL on SPTGSH, and reads
forward through the GIRO schedule header records for that year. Each page shows up to
13 rows (SCRNSZ = 13); the ROLLUP key (Cmd03) loads the next page.

Source: SPM791.rpg NEWOPT (INCDEF = YEAR + 80 blanks; SETLL SPTGSH); LDSFLE (DO
SCRNSZ, READ SPTGSH 55, ROLLUP 03).

### BR-007: Dates Are Stored as YMD, Displayed as D-M-Y

**Rule:** The submission date (SGSBDT), scheduled deduction date (SGSVDT), and
created/updated date (SGRCDT) are stored as numeric YMD values. Each is converted to
D-M-Y display form via DAT507 before writing the subfile row.

Source: SPM791.rpg LDSFLE (CALL DAT507 SGSBDT YMD->DMY SUBDTE; SGSVDT -> VALDTE;
SGRCDT -> CREDTE).

### BR-008: Actual Dates Are Resolved from GIRO History or SPM GIRO File

**Rule:** For each schedule record, the program chains the GIRO history file (SPTGOH)
on the submission date (SGSBDT). If found, the actual submission date (SGHCDT) and
actual value date (SGHUDT) are displayed. If not found in SPTGOH, it chains the SPM
GIRO file (SPMGOH via logical view SPMGOHL1) on the same key. If found there, the
same two fields are used. If found in neither, the actual date fields display as zero
(blank). This two-file lookup was introduced by the 11/08/2006 change ("To fetch dates
from SPMGOH instead of SPTGOH").

Source: SPM791.rpg LDSFLE (CHAIN SPTGOH SGSBDT; ELSE CHAIN SPMGOHL1 SGSBDT; ELSE
ASDTE/AVDTE = 0).

### BR-009: Created-By Name Is Resolved from the User Profile

**Rule:** The created-by field (SGRCID) is used to chain the second-level user profile
file (MENUPRF L2 record via MENUPRL2). If found, the user's display name (MENPRF) is
shown; otherwise the field is blank.

Source: SPM791.rpg LDSFLE (CHAIN MENUPRL2 SGRCID; MENPRF -> CRENAM; ELSE CRENAM =
*BLANK).

### BR-010: The Module Is Read-Only (Display and Paging Only)

**Rule:** No database write operations occur. There is no subfile row selection logic
(no 'X' handler). The SCRN3 footer shows "Select with an 'X'" but this is a leftover
hint with no corresponding RPG handler. Cmd01 (Return) exits the module.

Source: SPM791.rpg (no WRITE/UPDATE/DELE; no SEL handler); SPM791FM.dspf SCRN3
("Select with an 'X'" text present but no 02 handler in RPG).

### BR-011: Paging and Exit

**Rule:** The subfile holds 14 rows, 13 per page (SCRNSZ = 13). The ROLLUP key (Cmd03)
loads the next page from the saved file position. Cmd01 (Return) exits the module.

Source: SPM791FM.dspf (SFLSIZ 0014 / SFLPAG 0013, N55 ROLLUP(03)); SPM791.rpg
(SCRNSZ = 13; KA -> END).

---

## 9. User Stories

### US-001 | Access the Enquiry Only If Authorised

**As a** school administration user,
**I want** the system to verify my authority before showing GIRO deduction dates,
**so that** only authorised staff can view sensitive payment schedule information.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am a school user with level 1 authority for program 'SPM791': the CLP
  calls SGM580, receives 'OK', and the RPG launches.
- Given I am not authorised: the CLP receives a non-'OK' cancellation code and ends
  without calling SPM791; no screen is displayed.

### US-002 | Search GIRO Deduction Schedules by Year

**As a** school administration user,
**I want to** enter a 4-digit year and see all GIRO deduction schedules for that year,
**so that** I can review the submission and deduction dates planned and actually
processed.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen ("GIRO Deduction Dates Enquiry"): the year field is pre-filled with
  the current system year, and the result subfile is visible.
- Given I press Enter with a valid year: the list shows up to 13 records per page,
  each with submission date, scheduled deduction date, actual submission date, actual
  value date, created date, and created-by name (all dates in day-month-year format).
- Given a year with no records: the subfile is empty (no detail records).
- Given the Roll Keys: the next page loads from the saved position.
- Given I press Cmd01 (Return): the module exits.

### US-003 | See Actual Processing Dates

**As a** school administration user,
**I want** to see the actual submission and value dates alongside the scheduled dates,
**so that** I can verify whether the GIRO deduction was processed on time.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a schedule record whose submission date is found in the GIRO history file
  (SPTGOH): the actual submission date and actual value date are displayed.
- Given a schedule record not found in SPTGOH but found in the SPM GIRO file
  (SPMGOH): the actual dates are displayed from that file.
- Given a schedule record found in neither file: the actual date fields display as
  blank (zero).

### US-004 | Validate the Year Input

**As a** school administration user,
**I want** clear error messages if my year entry is invalid,
**so that** I can correct the input and retry.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the year blank (zero): the error "Year must not be blanks !" is
  displayed.
- Given I enter a value that forms an invalid date (e.g., year '99'): the error "Year
  keyed in is Invalid !" is displayed.
- Given I enter a year outside the allowed range: a range error message is displayed
  in the error line.

### US-005 | See Who Created Each Schedule

**As a** school administration user,
**I want** to see the name of the user who created each GIRO schedule record,
**so that** I can identify the responsible person for queries.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a record whose created-by code matches a user profile: the user's display name
  is shown in the created-by column.
- Given a record whose created-by code has no matching profile: the created-by column
  is blank.

### US-006 | Leave the Enquiry Without Changing Anything

**As a** school administration user,
**I want** to leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (Return): the module exits.
- Given the whole module: no database writes occur; it is read-only.

---

## 9A. Embedded ERD (Business View)

> **Module:** GIRO Deduction Dates Enquiry (SPM791CL / SPM791)
> **Physical Files:** SPTGSH, SPTGOH, SPMGOH, MENUPRF, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| GIRO Schedule Header | SPTGSH | Year + Sequence | Main list driver; one record per GIRO deduction schedule |
| GIRO History | SPTGOH | Submission Date | Actual submission/value date lookup (primary) |
| SPM GIRO File | SPMGOH (via logical SPMGOHL1) | Submission Date | Actual date lookup (secondary, 2006 change) |
| User Profile | MENUPRF (L2 record via MENUPRL2) | User Code | Created-by name resolution |
| Menu Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READ).

### 9A.2 Entity Definitions

#### 9A.2.1 GIRO Schedule Header (SPTGSH)

Not staged (file layout). Fields used by SPM791:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Year | (first 4 of key) | Numeric 4 | PK part 1 | Search key; 80 trailing blanks complete the key |
| Submission Date | SGSBDT | Numeric 8 (YMD) | PK part 2 / chain key | Also used to chain SPTGOH / SPMGOH |
| Scheduled Deduction Date | SGSVDT | Numeric 8 (YMD) | -- | Displayed D-M-Y via DAT507 |
| Created/Updated Date | SGRCDT | Numeric 8 (YMD) | -- | Displayed D-M-Y via DAT507 |
| Created By | SGRCID | Char | -- | Chain key to MENUPRL2 for name resolution |

#### 9A.2.2 GIRO History (SPTGOH)

Not staged (file layout). Fields used by SPM791:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Submission Date | (chain key) | Numeric 8 (YMD) | PK | Chain from SPTGSH SGSBDT |
| Actual Submission Date | SGHCDT | Numeric 8 (YMD) | -- | Displayed D-M-Y |
| Actual Value Date | SGHUDT | Numeric 8 (YMD) | -- | Displayed D-M-Y |

#### 9A.2.3 SPM GIRO File (SPMGOH)

Not staged (file layout). Accessed via logical view SPMGOHL1. Fields used by SPM791:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Submission Date | (chain key) | Numeric 8 (YMD) | PK | Chain from SPTGSH SGSBDT (secondary lookup) |
| Actual Submission Date | SGHCDT | Numeric 8 (YMD) | -- | Same fields as SPTGOH |
| Actual Value Date | SGHUDT | Numeric 8 (YMD) | -- | Same fields as SPTGOH |

Note: The 11/08/2006 change added this as a fallback when SPTGOH has no matching
record. The physical field names are inferred from the RPG MOVEL statements.

#### 9A.2.4 User Profile (MENUPRF L2)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (L2 record format).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Code | (chain key) | Char | PK | Chain from SPTGSH SGRCID |
| Display Name | MENPRF | Char | -- | Shown in the created-by column |

#### 9A.2.5 Menu Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Control Text | CTLCTR | Char | PK | Screen header |

### 9A.3 Relationship Descriptions

All relationships are application-enforced; no database-level constraints are provable
from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | GIRO Schedule | GIRO History | SPTGSH -> SPTGOH | One-to-one lookup | Confirmed | Chain on submission date; actual dates if found |
| R-002 | GIRO Schedule | SPM GIRO | SPTGSH -> SPMGOH (via SPMGOHL1) | One-to-one lookup (fallback) | Confirmed | Chain on submission date; used when SPTGOH miss (2006) |
| R-003 | GIRO Schedule | User Profile | SPTGSH -> MENUPRF (L2) | Many-to-one | Confirmed | Created-by code resolved to display name |
| R-004 | Year | GIRO Schedule | (search) -> SPTGSH | One-to-many | Confirmed | SETLL on year positions the file; forward page |

### 9A.4 Key Design Notes

- The module is a year-based forward pager over SPTGSH; there is no row selection
  (display-only).
- The two-file actual-date lookup (SPTGOH then SPMGOH) was introduced in 2006 to cover
  schedules processed through the SPM GIRO path rather than the standard GIRO path.
- The created-by name resolution uses the L2 record of MENUPRF (a different key than
  the main user-profile chain used for authority).
- Read-only module: no writes anywhere.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    GIRO_SCHEDULE_HEADER {
        numeric Year
        numeric SubmissionDate
        numeric ScheduledDeductionDate
        numeric CreatedDate
        string CreatedBy
    }
    GIRO_HISTORY {
        numeric SubmissionDate
        numeric ActualSubmissionDate
        numeric ActualValueDate
    }
    SPM_GIRO_FILE {
        numeric SubmissionDate
        numeric ActualSubmissionDate
        numeric ActualValueDate
    }
    USER_PROFILE {
        string UserCode
        string DisplayName
    }
    GIRO_SCHEDULE_HEADER ||--o| GIRO_HISTORY : "actual dates from"
    GIRO_SCHEDULE_HEADER ||--o| SPM_GIRO_FILE : "fallback actual dates from"
    GIRO_SCHEDULE_HEADER }o--|| USER_PROFILE : "created by"
```

Note: The relationship to SPM_GIRO_FILE is a fallback (used only when GIRO_HISTORY
has no matching record). Physical file layouts beyond the fields listed above are
Unable to determine from source code.

---

## 10. Validation Rules

| # | Rule | Message / Effect |
|---|---|---|
| 1 | Year must be non-blank | "Year must not be blanks !" (error 01) |
| 2 | Year must form a valid date | "Year keyed in is Invalid !" (error 02) |
| 3 | Year must be within allowed range | DAT506 error text displayed in error line |

Error messages are defined in the SPM791 error table (columns 40-60):
- 01: "Year must not be blanks !"
- 02: "Year keyed in is Invalid !"

---

## 11. Business Objects

| Object | Meaning |
|---|---|
| GIRO deduction schedule | A record in SPTGSH representing one planned bank deduction with a submission date and a scheduled deduction date |
| Actual submission date | The date the GIRO file was actually submitted to the bank (from SPTGOH or SPMGOH) |
| Actual value date | The date the deduction was actually processed (from SPTGOH or SPMGOH) |
| Year search key | 4-digit year used to position SPTGSH; padded to 80 chars for the full key |

---

## 12. Database Analysis

### 12.1 SPTGSH (GIRO Schedule Header)

Read-only, SETLL/READ by year key (padded to 80 chars). Fields used: SGSBDT, SGSVDT,
SGRCDT, SGRCID. Full layout not staged: additional fields Unable to determine from
source code.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(See Section 9A.5 for the full ERD diagram.)

### 12.2 SPTGOH (GIRO History)

Read-only chain by submission date (SGSBDT). Fields used: SGHCDT (actual submission),
SGHUDT (actual value date). Full layout not staged.

### 12.3 SPMGOH (SPM GIRO File, via logical SPMGOHL1)

Read-only chain by submission date (fallback after SPTGOH miss). Fields used: SGHCDT,
SGHUDT (same field names as SPTGOH). Full layout not staged.

### 12.4 MENUPRF L2 (User Profile, second-level key)

Read-only chain by user code (SGRCID). Field used: MENPRF (display name). Staged in
_SUBPROGRAMS.

### 12.5 MENUCTL (Menu Control)

Read-only chain on key 1 for the screen header. Staged in _SUBPROGRAMS.

---

## 13. Data Flow

```
DATE10 --> SCDATE --> DAT507 --> CURDTE (YMD) --> YEAR (default)
SPTGSH --> LDSFLE --> SCRN2 subfile (dates D-M-Y, actual dates, created-by name)
SPTGSH SGSBDT --> CHAIN SPTGOH --> ASDTE / AVDTE
SPTGSH SGSBDT --> CHAIN SPMGOHL1 --> ASDTE / AVDTE (fallback)
SPTGSH SGRCID --> CHAIN MENUPRL2 --> CRENAM (display name)
Cmd01 --> return to caller
```

No data leaves the system and no file is written.

---

## 14. User Interface Analysis

### SCRN1 -- Search Screen (subfile control for SCRN2)

- Year field (4-digit numeric, pre-filled with current system year).
- Subfile (14 rows / 13 per page): row fields below.
- Commands: CF01 (Cmd01 Return), N55 ROLLUP(03), CHANGE(02) to re-validate and
  re-search.

### SCRN2 -- Subfile Row

| Field | Meaning |
|---|---|
| SUBDTE | Submission date (D-M-Y) |
| VALDTE | Scheduled deduction date (D-M-Y) |
| ASDTE | Actual submission date (D-M-Y, blank if not found) |
| AVDTE | Actual value date (D-M-Y, blank if not found) |
| CREDTE | Created/updated date (D-M-Y) |
| CRENAM | Created-by user name (blank if not resolved) |

### SCRN3 -- Overlay Footer

"Cmd 01 = Return", "Select with an 'X'" (vestigial -- no selection handler in RPG).

---

## 15. Reports

No print function or printer file in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| DATE10 | Screen system date | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DAT506 | Year-range validation | Available (CTLSRC) |
| SGM525 | Date-format validation | Available (staged in _SUBPROGRAMS) |
| SGM580 | School user authority check (called by CLP) | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

SPM791FM (SCRN1, SCRN2, SCRN3) -- staged.

---

## 17. Error Handling

The program has a 2-entry error table:

| Code | Message |
|---|---|
| 01 | "Year must not be blanks !" |
| 02 | "Year keyed in is Invalid !" |

Additionally, DAT506 may return a free-text error for out-of-range years, which is
displayed directly in the error line. No MONMSG, no program-level exception handling
beyond these checks.

---

## 18. Security

The controller CLP enforces school-level authority: RTVUSRPRF retrieves the user id;
SGM580 is called with program name 'SPM791' and minimum level 1; if the cancellation
code is not 'OK', the CLP ends. This is the only module in the S556-S560 batch with
an SGM580 auth gate. The RPG itself performs no additional checks. The module is
read-only.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SPM791CL controller]
    CLP --> AUTH[SGM580 - school auth level 1]
    CLP --> RPG[SPM791 with INNUMB param]
    RPG --> DATEUTIL[DATE10 / DAT507 / DAT506 - dates]
    RPG --> VALIDATE[SGM525 - date format check]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SPM791CL | Controller; SGM580 auth gate; passes &INNBR |
| 1 | SGM580 | School authority check (min level 1, program 'SPM791') |
| 1 | SPM791 | Main program |
| 2 | DATE10, DAT507, DAT506 | Date utilities |
| 2 | SGM525 | Date-format validation |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SPM791CL] --> AUTH[SGM580]
    CLP --> RPG[SPM791]
    RPG --> DSPF[SPM791FM display]
    RPG --> CTL[(MENUCTL)]
    RPG --> DATA[(SPTGSH)]
    RPG --> HIST[(SPTGOH)]
    RPG --> SPMGIRO[(SPMGOH via SPMGOHL1)]
    RPG --> USER[(MENUPRF L2)]
    RPG --> UTIL[DATE10 / DAT507 / DAT506 / SGM525]
```

---

## 21. Logical Architecture

Presentation: SPM791FM (SCRN1 search + SCRN2 subfile, SCRN3 overlay footer). Control:
SPM791CL (SGM580 auth gate, parameter pass) + SPM791 (year-based forward pager over
SPTGSH with per-row date conversion, two-file actual-date resolution, and user name
lookup). Data: read-only access to the GIRO schedule header, GIRO history, SPM GIRO
file, user profile (L2), and menu control. No persistence layer beyond the IBM i
files; no writes.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process Flow | Section 5.2 |
| fig2 | Component Dependency | Section 20 |
| fig3 | Call Hierarchy | Section 19 |
| fig4 | ERD | Section 12.1 / 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Low-moderate: single year search key, 3-step validation (non-blank, format, range),
page-limited read loop (DO 13) with per-row date conversions (3x DAT507), two-file
actual-date chain, and user name chain. 219 lines of RPG plus a 20-line CLP. All
read-only.

### 23.2 Notable Patterns

- Only module in S556-S560 with SGM580 auth (school level 1).
- Two-file actual-date lookup (SPTGOH primary, SPMGOH fallback) reflects a 2006
  system change where some GIRO schedules moved to the SPM GIRO processing path.
- The "Select with an 'X'" hint in SCRN3 is vestigial -- no selection handler exists.
- The year key is padded with 80 trailing blanks to match the full SPTGSH key
  definition (unusual length; the file key is wider than just the year).

### 23.3 Missing Documentation

- SPTGSH file layout not staged: fields beyond SGSBDT / SGSVDT / SGRCDT / SGRCID are
  Unable to determine from source code.
- SPTGOH file layout not staged: fields beyond SGHCDT / SGHUDT are Unable to
  determine from source code.
- SPMGOH file layout not staged: fields inferred from MOVEL targets; Unable to
  determine from source code.
- The full SPTGSH key structure (why 80 trailing blanks) is Unable to determine from
  source code without the file definition.

### 23.4 Commented-out / removed code

- No column-7 '-' commented-out code identified in SPM791.rpg.
- The "Select with an 'X'" SCRN3 hint has no matching 02 handler in the RPG (vestigial
  text, likely copied from a template used by other enquiry programs).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| MENUCTL | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| SPTGSH | Physical (keyed) | Read (SETLL/READ) | Not found (not staged) |
| SPTGOH | Physical | Read (chain) | Not found (not staged) |
| SPMGOH (via SPMGOHL1) | Physical (via logical) | Read (chain) | Not found (not staged) |
| MENUPRF (L2 via MENUPRL2) | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |

### A.2 Programs

| Program | Availability |
|---|---|
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DAT506 | Available (CTLSRC) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| SGM580 | Available (staged in _SUBPROGRAMS; called by CLP) |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM791FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

1 CLP + 1 RPG + 1 DSPF staged. 5 callee programs referenced (all Available). 5
database files referenced (2 Available, 3 Not found).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SPM791CL.clp | 20 | 01_SOURCE_FILE\SPM791_GIRO_Deduction_Dates_Enquiry\ |
| SPM791.rpg | 219 | 01_SOURCE_FILE\SPM791_GIRO_Deduction_Dates_Enquiry\ |
| SPM791FM.dspf | (staged) | 01_SOURCE_FILE\SPM791_GIRO_Deduction_Dates_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S501_S600_DOC_BUILD_INSTRUCTIONS.md (shared standard S401_S450 sections 1-8) |

---

## Appendix D: Program Call Matrix

### SPM791CL.clp

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School authority check (min level 1, program 'SPM791') | 01_SOURCE_FILE\_SUBPROGRAMS\SGM580.rpg (Available) |
| SPM791 | Main program (single parameter &INNBR) | 01_SOURCE_FILE\SPM791_GIRO_Deduction_Dates_Enquiry\SPM791.rpg |

### SPM791.rpg

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Screen system date | BIBASSRC/CTLSRC (Available) |
| DAT507 | Date conversion (DMY<->YMD) | BIBASSRC/CTLSRC (Available) |
| DAT506 | Year-range validation | BIBASSRC/CTLSRC (Available) |
| SGM525 | Date-format validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg (Available) |

---

*End of SPM791 Functional Specification -- Business View v2.0*
*Built from staged sources: SPM791CL.clp, SPM791.rpg, SPM791FM.dspf. SGM580 auth
gate at CLP level (min level 1). All SPTGSH/SPTGOH/SPMGOH-dependent fields beyond
those listed are marked "Unable to determine from source code."*
