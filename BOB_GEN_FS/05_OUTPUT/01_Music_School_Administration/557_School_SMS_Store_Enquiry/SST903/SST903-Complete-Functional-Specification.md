# SST903 -- School SMS Store Enquiry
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

The School SMS Store Enquiry module (S557) lists school stores so the user can pick
one; selecting a row returns the store number, SMS contact number, and SMS name to the
calling program. The controller (SST903CL) declares three pass-by-reference variables
(&OUTSTR, &PHONE, &STRNM) and calls SST903 -- it performs NO authentication call. The
RPG (SST903, "Search For SMS Store", created 08/12/2010 by Janice Tay, revised
29/02/2012) resolves the user profile, then pages forward through the store master
(MKTSTE) from an optional starting store number, showing only school-type stores ('S')
with company name, SMS name, and SMS phone. The 2012 revision commented out the
earlier sales team/staff file (SCHUAL) loop and the SGM527 per-store authority call,
replacing them with a comparison against the caller's store number; the row-display
gate now references a flag field (OUTCDA) not declared in the staged source, so the
effective runtime display filter is Unable to determine from source code. The module
is strictly read-only.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SST903CL.CLP | 01_SOURCE_FILE\SST903CL_School_SMS_Store_Enquiry\ | Controller (11 lines; no auth call) |
| SST903.RPG | same folder | Main program (177 lines) |
| SST903FM.DSPF | same folder | Display file (SCRN1, SCRN2, SCRN3) |

### 1.2 Scope

In scope: controller parameter flow, startup user resolution, store list loading,
selection return, and exit. Out of scope: the commented-out (disabled) SCHUAL / SGM527
access logic and the internals of any caller of SST903.

---

## 2. Program Overview

### 2.1 SST903CL (Controller)

Declares &OUTSTR (decimal 3, no initial value -- zero), &PHONE (char 20), and &STRNM
(char 8); calls SST903 with the three variables; ends. No RTVUSRPRF, no SGM580, no
GETUSR -- no authentication of any kind in the controller.

### 2.2 SST903 (RPG)

Program header: "Search For SMS Store", created 08/12/2010 by Janice Tay; change note
290212 (TAYLH) "Include check for sales team/staff file for user access stores". OPM
RPG with *ENTRY PLIST (three pass-by-reference parameters: starting/selected store
number, SMS phone, SMS name) and workstation file SST903FM. Opens MENUCTL, MENUPRF,
SCHUAL, TBLSTR, MKTSTE -- all input (read-only). Subroutines: NEWOPT (reposition +
first page), LDSFLE (page loader). The job user id and terminal id are taken from the
system description structure.

### 2.3 SST903FM (Display File)

Three record formats: SCRN1 (search screen + subfile control, SFLSIZ 15 / SFLPAG 14,
CF01, N55 ROLLUP(03), CHANGE(02)), SCRN2 (subfile row), and SCRN3 (overlay footer with
"Cmd 01 = End", "Select with an 'X'", "Roll Keys to Page"). See Section 14.

---

## 3. Functional Specification

### 3.1 Startup

The controller calls SST903 with &OUTSTR = 0, &PHONE = blanks, &STRNM = blanks. The
RPG chains MENUCTL for the header, chains MENUPRF on the job user id (internal user
number = profile value, else zero), builds a key list (user number + starting store)
that the current search does not use, gets the screen date via DATE10, and runs NEWOPT
with the search left at zero (whole file).

### 3.2 Search Screen

SCRN1 shows "Start at Store #..." (3-digit), the company-name line (pink), and the
subfile. The footer shows "Cmd 01 = End", "Select with an 'X'", and "Roll Keys to
Page".

### 3.3 Search (Subroutine NEWOPT)

On a new search (change key / 02), NEWOPT blanks the company name; if a store number
was entered it chains TBLSTR and shows the company name; then it SETLLs MKTSTE at the
entered store number, resets the row counter, clears indicators 50/51/55, writes the
subfile control, and calls LDSFLE.

### 3.4 Result Loading (Subroutine LDSFLE)

LDSFLE resumes from the saved file position and reads MKTSTE forward (page-limited to
13 iterations, the RPG's SCRNSZ default 15 rows per the SFL declaration). For each
record: store type must be 'S' (school store). When no search store number was
entered (indicator 13 clear), the row's store number must also differ from the caller's
store number. The row is then written only if the flag OUTCDA equals 'Y' (a field not
declared in the staged source -- see BR-005). On write, the row shows store number,
company name (TBLSTR chain on the store number), SMS phone, and SMS name.

### 3.5 Row Selection

With the subfile displayed, the program reads it for selections: SEL = 'X' copies the
row's store number into the first parameter, the SMS phone into the second, and the
SMS name into the third, then returns to the caller immediately. No other selection is
handled. No records in the subfile (indicator 51): selection processing is skipped.

### 3.6 Exit

Cmd01 (End) sets the return indicator and ends the program. No writes occur anywhere.

---

## 4. Logical Application Structure

```
SST903CL -> SST903                (controller passes 3 by-reference vars, no auth)
              startup   : MENUCTL (header), MENUPRF (user number), DATE10 (date),
                          KEYSTR (user + store) -- list built, not used
              SCRN1 loop: Cmd01 end ; change key (02) -> NEWOPT ; Roll key (03) -> next page
              NEWOPT    : TBLSTR chain (company name) ; SETLL MKTSTE at store number ;
                          LDSFLE
              LDSFLE    : READ MKTSTE forward ; store type 'S' only ; caller-store
                          exclusion when no search number ; OUTCDA flag gate ; TBLSTR
                          name per row ; write rows
              SCRN2     : 15-row subfile ; SEL 'X' -> return store number, SMS phone,
                          SMS name to caller
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu (or a calling program) runs SST903CL, which calls SST903 with a zero store
   number and blank phone/name variables. No authentication occurs.
2. Startup resolves the internal user number from the user-menu profile and seeds the
   screen date.
3. The user optionally enters a starting store number; the change key repositions the
   list and the Roll Keys load the next page.
4. The page loader walks the store master forward, keeping school-type stores and
   applying the caller-store exclusion and the OUTCDA flag gate, resolving company
   names, and writing subfile rows.
5. Selecting a row with 'X' returns the store's number, SMS phone, and SMS name to the
   caller; Cmd01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: School SMS Store Enquiry] --> B[SST903CL calls SST903 with zero store, blank phone and name, no auth]
    B --> C[Startup: user number from MENUPRF, screen date, whole-file position]
    C --> D[Search screen SCRN1 with Start at Store field]
    D --> E{User action}
    E -- Cmd01 End --> F[Exit module]
    E -- new store number --> G[NEWOPT: company name lookup, SETLL MKTSTE at store, load page]
    G --> D
    E -- Roll key --> H[Load next page from saved position]
    H --> D
    E -- view list --> I[Read MKTSTE forward]
    I --> J{Store type S?}
    J -- no --> I
    J -- yes --> K{Caller-store exclusion and OUTCDA flag pass?}
    K -- no --> I
    K -- yes --> L[Resolve company name, write subfile row]
    L --> D
    D --> M{Row selected with X?}
    M -- yes --> N[Return store number, SMS phone, SMS name to caller]
    M -- no --> D
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| User number | Chain MENUPRF found | Internal user number = profile value; else zero |
| Company name lookup | Store number entered, chain TBLSTR found | Show company name; else blank |
| Row type filter | Store type <> 'S' | Record not listed |
| Caller-store exclusion | No search number AND row store = caller store | Record not listed |
| Row display gate | OUTCDA <> 'Y' (out-of-source field) | Record not listed; runtime value Unable to determine from source code |
| Selection | SEL = 'X' | Return store number / phone / name to caller |
| Selection processing | Subfile empty (indicator 51) | Skipped |
| Exit | Cmd01 | Return to caller |

---

## 7. State Transitions

The module is a single-screen pager with no persisted state. Logical states:

| State | Entered by | Left by |
|---|---|---|
| Search screen idle | Startup | Cmd01, change key, roll key, row selection |
| Listing subfile | NEWOPT + LDSFLE | Same |
| Return to caller | SEL = 'X' | (terminal for this invocation) |

No record status fields are modified.

---

## 8. Business Rules

### BR-001: Controller Has No Authentication Gate

**Rule:** SST903CL declares &OUTSTR (decimal 3, no initial value -- zero), &PHONE
(char 20), and &STRNM (char 8), then calls SST903 with those three variables. No
SGM580/GETUSR or other auth program is called by the CLP or the RPG; access control is
menu-level plus IBM i object authority. The RPG receives the variables as pass-by-
reference parameters: the first is the starting store number input (and the output
store number), the second and third receive the selected store's SMS phone and SMS
name.

Source: SST903CL.CLP (lines 4-9); SST903.RPG *ENTRY PLIST (OUTSTR, OUTPHN, OUTSNM).

### BR-002: Startup Resolves the User Profile

**Rule:** On startup the program chains MENUCTL for the header, chains the user-menu
profile (MENUPRF) on the job user id, and takes the internal user number (zero if the
user is not in the profile). The user number is combined with the starting store
number into a key list, but the current search uses only the store number. The screen
date comes from DATE10.

Source: SST903.RPG startup section (CHAIN MENUPRF 97, KEYSTR KLIST, CALL DATE10).

### BR-003: Only School-Type Stores Are Listed

**Rule:** Only store master records whose store type is 'S' (school store) are
eligible for the list. Store records of any other type are skipped.

Source: SST903.RPG LDSFLE (STETYP IFEQ 'S' "only sch").

### BR-004: The Passed-In Store Number Is Excluded When No Search Number Is Entered

**Rule:** When the user does not enter a search store number, a row is listed only if
its store number differs from the store number passed in by the caller (through the
CLP this value is always zero, which excludes a store numbered zero). When a search
store number IS entered, no such exclusion applies and the list starts at that store.

Source: SST903.RPG LDSFLE (indicator 13 set only when WTESTR <> 0; OUTSTR IFNE STESTR
gate); SST903CL.CLP (&OUTSTR declared without a value).

### BR-005: Row Display Is Gated by an Out-of-Source Flag

**Rule:** Even a school-type store passing the BR-004 test is written to the subfile
only when a flag field (OUTCDA) equals 'Y'. That flag was set by the SGM527
store-authority call, which the 29022C revision commented out; OUTCDA is not declared
in the staged RPG or DSPF (it presumably belongs to the store master layout or a
hidden display field, neither staged). Its runtime value, and therefore which rows are
displayed, is Unable to determine from source code.

Source: SST903.RPG LDSFLE lines 140-164 (commented SGM527 call 145-149; OUTCDA IFEQ
'Y' gate active).

### BR-006: Name and Phone Resolution

**Rule:** Each row's company name, SMS phone, and SMS name come from the store master
record itself. The company name for the entered starting store number is looked up
separately in the school master (TBLSTR) and shown in pink above the list.

Source: SST903.RPG LDSFLE (MOVEL STEPHN/STENAM, CHAIN TBLSTR STESTR); NEWOPT (CHAIN
TBLSTR WTESTR).

### BR-007: Selection Returns the Store to the Caller

**Rule:** When a row is selected with 'X', the program returns immediately with the
row's store number in the first parameter, the SMS phone in the second, and the SMS
name in the third. The controller CLP does nothing with the returned values; any
calling program that re-enters through the same pattern consumes them. The CLP's
&STRNM is 8 characters, matching the store master's 8-character SMS name.

Source: SST903.RPG selection handling (SEL IFEQ 'X' -> MOVEL into OUTSTR/OUTPHN/OUTSNM,
GOTO END); SST903CL.CLP variable lengths.

### BR-008: The Module Is Read-Only

**Rule:** No database write operations occur. All file accesses are chain/SETLL/READ.

Source: SST903.RPG (no WRITE/UPDATE/DELE to any input file).

### BR-009: Legacy Store-Access Check Is Disabled

**Rule:** The 29/02/2012 revision added a sales team/staff file (SCHUAL) to the file
specifications and commented out the earlier logic: the KEYSTR/CHAINSCHUAL position,
the per-store SGM527 authority call, and the "exclude store zero" test (OUTSTR ANDNE
0). The file is opened but never read. The key list (user number + store number) built
at startup is likewise no longer used by the SETLL.

Source: SST903.RPG header change note 290212; commented lines marked 29022C (lines
109, 129-136, 141-149, 166-173).

### BR-010: Paging and Exit

**Rule:** The subfile holds 15 rows, 14 per page; the ROLLUP key (Cmd03) loads the next
page from the saved file position. Cmd01 (End) exits the module.

Source: SST903FM.DSPF (SFLSIZ 0015 / SFLPAG 0014, N55 ROLLUP(03)); SST903.RPG (KA ->
END).

---

## 9. User Stories

### US-001 | List Stores from a Starting Store Number

**As a** school administration user,
**I want to** list the stores, optionally starting at a given store number,
**so that** I can browse to the store I am looking for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen ("Search For SMS Store"): the "Start at Store #..." number field
  (default zero), the company-name line, and the store list are visible, with the
  date and time in the header.
- Given I enter a store number and press Enter (or the change key): the list is
  repositioned at that store and the company name for that store is shown above the
  list (blank if not found in the school master).
- Given no store number: the list starts at the first store in the file.
- Given each row: the selection column, store number, company name, SMS name, and SMS
  contact number are shown.
- Given the Roll Keys: the next page of the list loads from the saved position.

### US-002 | See Only School-Type Stores

**As a** school administration user,
**I want** non-school store types hidden,
**so that** the list is relevant to the music school SMS workflow.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a store record whose store type is 'S': it is eligible for the list.
- Given a store record of any other type: it is not listed.
- Given no search number is entered and the caller's store number is zero (the menu
  path): stores numbered zero are excluded from the list.

### US-003 | Select a Store and Return Its SMS Details

**As a** school administration user,
**I want** to select a store row and have its number, SMS phone, and SMS name passed
back,
**so that** the calling screen can use the store's SMS contact details.

**Priority:** P0 -- Must Have | **Confidence:** High for the return values; Low for
which rows actually display (see US-004)

#### Acceptance Criteria

- Given a row with 'X' in the selection column and Enter pressed: the module returns
  the store number, the store's SMS contact number, and the store's SMS name to the
  caller.
- Given the menu path (SST903CL): the controller itself does nothing further with the
  returned values.

### US-004 | Per-Store Access Restriction (Legacy)

**As a** school administration user,
**I want** the store list restricted to stores I may access,
**so that** I cannot view another school's store details.

**Priority:** P1 -- Should Have | **Confidence:** Low -- Unable to determine from
source code: the 29/02/2012 revision commented out the sales team/staff file (SCHUAL)
loop and the SGM527 per-store authority call and replaced them with a comparison
against the caller's store number; the row-display gate references a flag field not
declared in the staged source, so the effective display filter at runtime is Unable to
determine from source code.

#### Acceptance Criteria

- Given the current staged source: only the store-type 'S' filter and the caller-
  store exclusion (US-002) are provable.
- Given a row passing those filters: display additionally requires the (out-of-source)
  flag to equal 'Y'; that value is Unable to determine from source code.

### US-005 | Leave the Enquiry Without Changing Anything

**As a** school administration user,
**I want** to leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (End): the module exits.
- Given the whole module: no database writes occur; it is read-only.

---

## 9A. Embedded ERD (Business View)

> **Module:** School SMS Store Enquiry (SST903CL / SST903)
> **Physical Files:** MKTSTE, TBLSTR, MENUPRF, SCHUAL, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Store Master | MKTSTE | Store Number | Main list driver; store type, SMS phone, SMS name |
| School Master | TBLSTR | School Number | Company name lookup (search field and rows) |
| User Menu Profile | MENUPRF | User Id | Internal user number resolution at startup |
| Sales Team / Staff List | SCHUAL | (user number + store, inferred) | Declared and opened; never read (legacy, 2012) |
| Menu Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READ).

### 9A.2 Entity Definitions

#### 9A.2.1 Store Master (MKTSTE)

Not staged (file layout). Fields used by SST903:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STESTR | Numeric 3 | PK (SETLL key) | Search position; row display gate compares to caller store |
| Store Type | STETYP | Char 1 | -- | 'S' = school store; other types skipped |
| SMS Phone | STEPHN | Char 20 | -- | Returned on selection |
| SMS Name | STENAM | Char 8 | -- | Returned on selection |

Note: the row-display flag OUTCDA is referenced by the program but not declared in the
staged RPG or DSPF; it presumably belongs to this file's layout or a hidden display
field. Unable to determine from source code.

#### 9A.2.2 School Master (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3 | PK | Chain key (search school and each row store) |
| Company Name | STRNAM | Char 40 | -- | Displayed above the list and per row |

#### 9A.2.3 User Menu Profile (MENUPRF)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | USERID | Char 10 | PK | Chain from the job user profile |
| User Number | MENUSR | Numeric | -- | Internal user number (zero if not found) |

#### 9A.2.4 Sales Team / Staff List (SCHUAL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| (layout per staged file) | -- | -- | (user number + store, inferred from the commented KEYSTR) | Opened at startup, never read; all usage commented out by the 29/02/2012 revision |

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
| R-001 | Store | School | MKTSTE -> TBLSTR | Many-to-one | Confirmed | Store number is a school number; company name looked up per row and for the search |
| R-002 | User | Menu Profile | (SDS) -> MENUPRF | One-to-one lookup | Confirmed | Job user id -> internal user number (zero if absent) |
| R-003 | User + Store | Access list | MENUPRF/SCHUAL -> MKTSTE | Many-to-many (legacy) | Disabled | SCHUAL loop and SGM527 check commented out on 29/02/2012 |
| R-004 | Caller | Store | (parameter) -> MKTSTE | Exclusion | Confirmed | When no search number, the caller's store number is excluded from the list |

### 9A.4 Key Design Notes

- The module doubles as a picker: it is an enquiry screen whose 'X' selection returns
  store number / SMS phone / SMS name to the caller.
- The 29/02/2012 revision moved from a per-user access list (SCHUAL + SGM527) to a
  caller-supplied store number comparison; the access-list file remains open but dead.
- The key list (user number + store number) built at startup is no longer used by the
  SETLL (dead code from the SCHUAL era).
- Read-only module: no writes anywhere.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER {
        string UserId
        numeric UserNumber
    }
    SCHOOL {
        numeric SchoolNumber
        string CompanyName
    }
    STORE {
        numeric StoreNumber
        string StoreType
        string SmsPhone
        string SmsName
    }
    SALES_TEAM_STAFF_LIST {
        numeric UserNumber
        numeric StoreNumber
    }
    USER ||--o| SALES_TEAM_STAFF_LIST : "legacy access list, disabled"
    USER ||--o{ SCHOOL : "authorised for, legacy"
    SCHOOL ||--o{ STORE : "has stores"
```

Note: the SALES_TEAM_STAFF_LIST relationship is application-disabled (commented-out
code); STORE rows reference SCHOOL only through the store-number lookup into the
school master.

---

## 10. Validation Rules

| # | Rule | Message / Effect |
|---|---|---|
| 1 | Store type filter | Non-'S' store types are not listed (no message) |
| 2 | Caller-store exclusion | No search number: caller store excluded (no message) |
| 3 | Row display gate | OUTCDA must be 'Y'; runtime value Unable to determine from source code |
| 4 | No explicit input validation | A non-existent store number simply yields an empty list |

No error message table exists in this module; no user error line is defined in the
staged display file.

---

## 11. Business Objects

| Object | Meaning |
|---|---|
| School store | A store master record of type 'S' carrying an SMS contact number and SMS name |
| Search position | Store number used to position MKTSTE; zero = start of file |
| Caller store | Store number passed in by the caller (zero on the menu path); excluded from the list when no search number is entered |
| Selection result | Store number + SMS phone + SMS name returned to the caller |

---

## 12. Database Analysis

### 12.1 MKTSTE (Store Master)

Read-only, SETLL/READ by store number (STESTR). Fields used: STESTR, STETYP, STEPHN,
STENAM, plus the out-of-source OUTCDA flag. Full layout not staged: additional fields
Unable to determine from source code.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(See Section 9A.5 for the full ERD diagram.)

### 12.2 TBLSTR (School Master)

Read-only chain by school number; company name (STRNAM) returned. Staged in
_SUBPROGRAMS.

### 12.3 MENUPRF (User Menu Profile)

Read-only chain by user id; internal user number (MENUSR) returned. Staged in
_SUBPROGRAMS.

### 12.4 SCHUAL (Sales Team / Staff List)

Declared and opened; never read (all usage commented out on 29/02/2012). Staged in
_SUBPROGRAMS.

### 12.5 MENUCTL (Menu Control)

Read-only chain on key 1 for the screen header. Staged in _SUBPROGRAMS.

---

## 13. Data Flow

```
MENUPRF --> internal user number (key list, unused by current search)
DATE10 --> screen date
MKTSTE --> LDSFLE --> SCRN2 subfile (store number, company name, SMS phone/name)
TBLSTR --> company name (search field and per row)
SCRN2 SEL 'X' --> return store number / SMS phone / SMS name to caller (by-reference params)
```

No data leaves the system except via the returned parameters, and no file is written.

---

## 14. User Interface Analysis

### SCRN1 -- Search Screen (subfile control for SCRN2)

- "Start at Store #..." -- store number (3-digit numeric, default 0).
- Company name line (pink) for the entered store.
- Date / time header (screen date from DATE10).
- Subfile (15 rows / 14 per page): row fields below.
- Commands: CF01 (Cmd01 End), CHANGE(02) to re-run the search, N55 ROLLUP(03) for
  paging.

### SCRN2 -- Subfile Row

| Field | Meaning |
|---|---|
| SEL | Selection column ('X' to pick the row) |
| YTESTR | Store number |
| YTRNAM | Company name (resolved via school master) |
| YTENAM | SMS name (8 chars) |
| YTEPHN | SMS contact number (20 chars) |

### SCRN3 -- Overlay Footer

"Cmd 01 = End", "Select with an 'X'", "Roll Keys to Page".

---

## 15. Reports

No print function or printer file in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| DATE10 | Screen system date | Available (CTLSRC) |
| SGM527 | Per-store authority check (commented out 29/02/2012 -- not called at runtime) | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

SST903FM (SCRN1, SCRN2, SCRN3) -- staged.

---

## 17. Error Handling

No error message array, no MONMSG, no user error line. IBM i system messages surface
directly. A failed TBLSTR chain simply yields a blank name; a failed search yields an
empty subfile.

---

## 18. Security

The controller CLP performs no RTVUSRPRF, SGM580, or GETUSR call, and the RPG performs
no authentication of its own -- no authentication program call exists in the staged
entry point; access control is enforced by the calling menu and IBM i object
authority. The 2012 revision also disabled the earlier per-store access check
(SCHUAL loop + SGM527 call are commented out); the residual row-display gate on the
out-of-source OUTCDA flag leaves the effective runtime access filter Unable to
determine from source code. The module is read-only. This reliance on menu-level
control is a documented observation, not a source defect claim.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SST903CL controller, no auth]
    CLP --> RPG[SST903 with 3 by-reference variables]
    RPG --> DATEUTIL[DATE10 - screen date]
    RPG -.-> SGM527[SGM527 store authority, commented out, not called]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SST903CL | Controller; passes &OUTSTR / &PHONE / &STRNM; no auth |
| 1 | SST903 | Main program |
| 2 | DATE10 | Date utility |
| 2 | SGM527 | Disabled (commented out) -- not invoked |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SST903CL] --> RPG[SST903]
    RPG --> DSPF[SST903FM display]
    RPG --> CTL[(MENUCTL / MENUPRF)]
    RPG --> LEGACY[(SCHUAL, opened, never read)]
    RPG --> NAME[(TBLSTR)]
    RPG --> DATA[(MKTSTE)]
    RPG --> UTIL[DATE10]
    RPG -.-> AUTH[SGM527, commented out]
```

---

## 21. Logical Architecture

Presentation: SST903FM (SCRN1 search + SCRN2 subfile, SCRN3 overlay footer). Control:
SST903CL (parameter pass-through, no auth) + SST903 (single-key forward pager over
MKTSTE with type filter, caller-store exclusion, flag gate, and per-row name
resolution). Data: read-only access to the store master, school master, user-menu
profile, sales team/staff list (dead), and menu control. Handoff: selection values
returned by reference to the caller. No persistence layer beyond the IBM i files; no
writes.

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

Low: one search key, one forward pager with a type filter, per-row name lookup, and a
selection-return exit. 177 lines of RPG plus an 11-line CLP. All read-only.

### 23.2 Notable Patterns

- Picker-style enquiry: the 'X' selection writes into the caller's by-reference
  parameters (store number, phone, name).
- Date-marked revision blocks (29022C) replace logic in place, leaving the old code
  commented out directly above the replacement.
- The key list (user number + store number) survives from the disabled SCHUAL logic.

### 23.3 Missing Documentation

- MKTSTE file layout not staged: fields beyond STESTR / STETYP / STEPHN / STENAM and
  the OUTCDA flag are Unable to determine from source code.
- The runtime value of OUTCDA (and hence the effective row-display filter) is Unable
  to determine from source code.
- The caller that consumes the returned store / phone / name on the menu path is not
  part of the staged sources.

### 23.4 Commented-out / removed code

- 29/02/2012 (29022C) revision: the KEYSTR/CHAINSCHUAL position, the per-store SGM527
  authority call (with OUTCDA result), the OUTSTR ANDNE 0 exclusion test, and the
  outer READE SCHUAL loop are all commented out (lines 109, 129-136, 141-149, 166-173)
  and replaced by the OUTSTR IFNE STESTR comparison and the single-file READ loop.
- The header note (290212) describes the access-list check that the 29022C lines then
  disabled.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| MENUCTL | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| MENUPRF | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| SCHUAL | Physical | Opened, never read | Available (staged in _SUBPROGRAMS) |
| TBLSTR | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| MKTSTE | Physical | Read (SETLL/READ) | Not found (not staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| DATE10 | Available (CTLSRC) |
| SGM527 | Available (staged in _SUBPROGRAMS; call commented out, not invoked) |

### A.3 Display Files

| File | Availability |
|---|---|
| SST903FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

1 CLP + 1 RPG + 1 DSPF staged. 2 callee programs referenced (both Available; SGM527
commented out). 5 database files referenced (4 Available, 1 Not found).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SST903CL.CLP | 11 | 01_SOURCE_FILE\SST903CL_School_SMS_Store_Enquiry\ |
| SST903.RPG | 177 | 01_SOURCE_FILE\SST903CL_School_SMS_Store_Enquiry\ |
| SST903FM.DSPF | 82 | 01_SOURCE_FILE\SST903CL_School_SMS_Store_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S501_S600_DOC_BUILD_INSTRUCTIONS.md (shared standard S401_S450 sections 1-8) |

---

## Appendix D: Program Call Matrix

### SST903CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SST903 | Main program (3 by-reference parameters) | 01_SOURCE_FILE\SST903CL_School_SMS_Store_Enquiry\SST903.RPG |

### SST903.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Screen system date | BIBASSRC/CTLSRC (Available) |
| SGM527 | Per-store authority check (commented out 29/02/2012 -- not invoked) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg |

---

*End of SST903 Functional Specification -- Business View v2.0*
*Built from staged sources: SST903CL.CLP, SST903.RPG, SST903FM.DSPF. No
authentication program call exists in the staged entry point. All OUTCDA-dependent
behaviour is marked "Unable to determine from source code."*
