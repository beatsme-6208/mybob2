# SGM710 -- GIRO eDDA NETs Terminal ID Enquiry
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

The GIRO eDDA NETs Terminal ID Enquiry module (S560) is a read-only display that lists
school NETs terminal ID records configured for eDDA GIRO processing. The program
(SGM710) has NO controller CLP -- the menu calls it directly and there is no
module-level authentication check of its own; access is enforced by the calling menu
and IBM i object authority. The user optionally enters a starting terminal ID (10
characters); the program positions the school terminal master (SCHTEM) at that ID and
pages forward, showing each terminal's NETs ID, associated store number (resolved via
the POST terminal file POSTEM), store short name (from TBLSTR), printer identifier,
created/updated dates (D-M-Y), and user IDs. Records whose school program group is
'SPM885' have their store fields blanked. The module is strictly read-only with no row
selection.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SGM710.RPG | 01_SOURCE_FILE\SGM710_GIRO_eDDA_NETs_Terminal_ID_Enquiry\ | Main program |
| SGM710FM.DSPF | same folder | Display file (SCRN1, SCRN2, SCRN3) |

### 1.2 Scope

In scope: startup, terminal-ID search, subfile result loading with store resolution
and date conversion, and exit. Out of scope: the administration program that creates
or modifies SCHTEM records, and the GIRO eDDA processing itself.

---

## 2. Program Overview

### 2.1 No Controller

There is no SGM710CL. The menu calls SGM710 directly. The program has no *ENTRY PLIST
and performs no SGM580/GETUSR check. No authentication program call exists in the
staged entry point; access is enforced by the calling menu and IBM i object authority.

### 2.2 SGM710 (RPG)

Program header: "SCH eDDA NETs Terminal Id Enquiry", created by TAY LH on 03/02/2022.
OPM RPG with workstation file SGM710FM and subroutines NEWOPT (reposition + first
page) and LDSFLE (page loader). Opens MENUCTL, SCHTEM (keyed), POSTEM (keyed), and
TBLSTR -- all input (read-only). The display size control SCRNSZ is set to 15.

### 2.3 SGM710FM (Display File)

Three record formats: SCRN1 (search screen + subfile control, SFLSIZ 16 / SFLPAG 15,
CF01, CHANGE(02)), SCRN2 (subfile row), and SCRN3 (overlay footer with "Cmd 01 = End"
and "Roll Keys to Page" -- the latter is vestigial as no ROLLUP keyword is defined).
See Section 14.

---

## 3. Functional Specification

### 3.1 Startup

The program chains MENUCTL for the header, closes it, calls DATE10 for the screen
date, and if the terminal ID search field (INCDE) is blank, runs NEWOPT to load the
first page from the beginning of the file.

### 3.2 Search Screen

SCRN1 shows the terminal ID field (10 characters, default blank) and the subfile.
The footer (SCRN3) shows "Cmd 01 = End" and "Roll Keys to Page" (vestigial -- no
ROLLUP key defined in the DSPF or RPG).

### 3.3 Search (Subroutine NEWOPT)

On a new search (change key / 02, or initial startup with blank INCDE), NEWOPT
performs SETLL on SCHTEM at the entered terminal ID (INCDE), resets the row counter,
clears indicators 50/51/55, writes the subfile control, and calls LDSFLE.

### 3.4 Result Loading (Subroutine LDSFLE)

LDSFLE reads SCHTEM forward until end-of-file (indicator 55). For each record:

1. If the school program group (SCHPPG) equals 'SPM885': clear the store number
   (YTRNUM) and store short name (YTSHRT) -- no store resolution for this group.
2. Otherwise: chain POSTEM on the NETs terminal ID (SCHTID). If found, copy the store
   number (POSSTR) to YTRNUM. Then chain TBLSTR on YTRNUM for the store short name
   (YTSHRT). If POSTEM is not found, the store fields remain blank.
3. Copy display fields: YCHTID = SCHTID, YCHPR1 = SCHPR1 (printer), YCHCID = SCHCID
   (created by), YCHUID = SCHUID (updated by).
4. Convert dates: DAT507 YMD->DMY on SCHCDT (created date) into YCHCDT; DAT507
   YMD->DMY on SCHUDT (updated date) into YCHUDT.
5. Write the subfile row.

The loader has no DO SCRNSZ page bound; it reads until end of file, so the subfile
retains at most its declared 16 rows.

### 3.5 Exit

Cmd01 (End) sets the return indicator and ends the program. No writes occur anywhere.
There is no row selection logic.

---

## 4. Logical Application Structure

```
Menu -> SGM710                 (no CLP; direct call; no module auth check)
        startup   : MENUCTL (header), CLOSE, DATE10 (screen date),
                    INCDE blank -> NEWOPT
        SCRN1 loop: Cmd01 end ; change key (02) -> NEWOPT
        NEWOPT    : SETLL SCHTEM on INCDE ; LDSFLE
        LDSFLE    : READ SCHTEM forward ; SPM885 check (suppress store) ;
                    CHAIN POSTEM (store number) ; CHAIN TBLSTR (store name) ;
                    DAT507 date conversions (x2 per row) ; write rows
        SCRN2     : 16-row subfile ; no selection logic
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SGM710 directly (no controller, no module-level auth check).
2. Startup seeds the screen date and, if the search field is blank, loads the first
   page of the terminal master.
3. The user optionally enters a starting terminal ID; the change key repositions the
   list.
4. The page loader walks SCHTEM forward, checking each record's program group
   (SPM885 suppresses store resolution), resolving store number and name via
   POSTEM and TBLSTR, converting dates, and writing subfile rows.
5. Cmd01 exits the module.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: GIRO eDDA NETs Terminal ID Enquiry] --> B[SGM710 starts directly, no CLP and no module auth check]
    B --> C[Startup: screen date, whole-file position]
    C --> D[Search screen SCRN1 with terminal ID field]
    D --> E{User action}
    E -- Cmd01 End --> F[Exit module]
    E -- new terminal ID --> G[NEWOPT: SETLL SCHTEM at terminal ID, load page]
    G --> D
    E -- view list --> H[Read SCHTEM forward from position]
    H --> I{School program group SPM885?}
    I -- yes --> J[Blank store number and name]
    I -- no --> K[Chain POSTEM on NETs ID for store number]
    K --> L[Chain TBLSTR for store short name]
    J --> M[Convert dates YMD to D-M-Y, write subfile row]
    L --> M
    M --> D
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Store resolution suppression | SCHPPG = 'SPM885' | YTRNUM and YTSHRT cleared; no POSTEM/TBLSTR chain |
| Store number lookup | CHAIN POSTEM on SCHTID found | YTRNUM = POSSTR |
| Store number lookup (miss) | CHAIN POSTEM miss | YTRNUM remains blank |
| Store name lookup | YTRNUM non-blank; CHAIN TBLSTR found | YTSHRT = short name |
| Store name lookup (miss) | YTRNUM blank or CHAIN TBLSTR miss | YTSHRT remains blank |
| Exit | Cmd01 | Return to menu |

---

## 7. State Transitions

The module is a single-screen pager with no persisted state. Logical states:

| State | Entered by | Left by |
|---|---|---|
| Search screen idle | Startup | Cmd01, change key |
| Listing subfile | NEWOPT + LDSFLE | Same |

No record status fields are modified.

---

## 8. Business Rules

### BR-001: Module Starts Without a Controller or Authentication Gate

**Rule:** There is no CLP for this module. The menu calls SGM710 directly. The program
has no *ENTRY PLIST and performs no SGM580/GETUSR check of its own; access control is
menu-level plus IBM i object authority.

Source: SGM710.RPG (no CLP staged; no CALL to an auth program anywhere in the source).

### BR-002: Startup Seeds the Screen Date and the First Page

**Rule:** On startup the program chains MENUCTL for the screen header, closes it,
calls DATE10 for the screen date, and if the terminal ID search field (INCDE) is
blank, runs NEWOPT to load the first page from the beginning of the file.

Source: SGM710.RPG startup section (CHAIN MENUCTL, CLOSE, CALL DATE10, INCDE IFEQ
*BLANK -> NEWOPT).

### BR-003: Search by Starting NETs Terminal ID

**Rule:** The user may enter a starting NETs terminal ID (10 characters); blank means
start at the beginning of the file. The program positions the school terminal master
(SCHTEM) at that terminal ID using SETLL and pages forward only.

Source: SGM710.RPG NEWOPT subroutine (SETLL SCHTEM INCDE).

### BR-004: Store Resolution via POST Terminal File

**Rule:** For each terminal record (not suppressed by BR-005), the program chains the
POST terminal file (POSTEM) on the NETs terminal ID (SCHTID). If found, the store
number (POSSTR) is copied to the display field. The store number is then used to chain
the school master (TBLSTR) for the store short name (YTSHRT). If POSTEM is not found,
the store number and short name display as blank.

Source: SGM710.RPG LDSFLE subroutine (CHAIN POSTEM SCHTID; YTRNUM = POSSTR; CHAIN
TBLSTR YTRNUM; YTSHRT).

### BR-005: SPM885 Program Group Suppresses Store Resolution

**Rule:** If the terminal record's school program group field (SCHPPG) equals 'SPM885',
the store number (YTRNUM) and store short name (YTSHRT) are set to blank before any
POSTEM chain is attempted. Terminals associated with program group SPM885 do not
display a store reference.

Source: SGM710.RPG LDSFLE subroutine (SCHPPG IFEQ 'SPM885' -> CLEAR YTRNUM/YTSHRT).

### BR-006: Dates Are Stored as YMD, Displayed as D-M-Y

**Rule:** The created date (SCHCDT) and updated date (SCHUDT) are stored as numeric
YMD values. Each is converted to D-M-Y display form via DAT507 before writing the
subfile row.

Source: SGM710.RPG LDSFLE subroutine (CALL DAT507 SCHCDT YMD->DMY YCHCDT; CALL DAT507
SCHUDT YMD->DMY YCHUDT).

### BR-007: The Module Is Read-Only (Display Only)

**Rule:** No database write operations occur. All file accesses are chain/SETLL/READ.
There is no subfile row selection logic. Cmd01 (End) exits the module.

Source: SGM710.RPG (no WRITE/UPDATE/DELE; no SEL handler; KA -> END).

### BR-008: Subfile Size and Exit

**Rule:** The subfile is declared for 16 rows, 15 per page (SCRNSZ = 15). The SCRN3
footer shows "Roll Keys to Page", but the staged display file does NOT define a ROLLUP
keyword and the RPG has no 03 handler; loading a second page is not supported as
coded. A new terminal ID entry repositions and reloads the list. Cmd01 (End) exits
the module.

Source: SGM710FM.DSPF (SFLSIZ 0016 / SFLPAG 0015; no ROLLUP keyword; SCRN3 hint
"Roll Keys to Page"); SGM710.RPG (SCRNSZ = 15; no 03 handler; KA -> END).

---

## 9. User Stories

### US-001 | List NETs Terminal ID Records

**As a** school administration user,
**I want to** list the NETs terminal ID records, optionally starting at a given
terminal ID,
**so that** I can see which terminals are configured for eDDA GIRO processing and
which store each is associated with.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen ("SCH eDDA NETs Terminal Id Enquiry"): the terminal ID search field
  (10 characters, default blank), and the terminal list are visible, with the date in
  the header.
- Given I enter a terminal ID and press Enter (or the change key): the list is
  repositioned at that terminal ID and shows records from that point forward.
- Given no terminal ID: the list starts at the first record in the file.
- Given a terminal ID with no matches: the list is empty (no detail records).
- Given each row: the NETs terminal ID, store number, store short name, printer
  identifier, created date (D-M-Y), created-by user, updated date (D-M-Y), and
  updated-by user are shown.

### US-002 | See the Store Associated with Each Terminal

**As a** school administration user,
**I want** to see which store each NETs terminal is linked to,
**so that** I can verify the terminal-to-store mapping for GIRO eDDA processing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a terminal record whose NETs ID is found in the POST terminal file (POSTEM):
  the store number and store short name are displayed.
- Given a terminal record whose NETs ID is NOT found in POSTEM: the store number and
  store short name display as blank.
- Given a terminal record whose school program group is 'SPM885': the store number
  and store short name are always blank (store resolution suppressed).

### US-003 | See Terminal Creation and Update Audit Information

**As a** school administration user,
**I want** to see who created and last updated each terminal record, and when,
**so that** I can trace changes and identify the responsible person.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a terminal record: the created date and updated date are displayed in
  day-month-year format.
- Given a terminal record: the created-by user ID and updated-by user ID are
  displayed.

### US-004 | Leave the Enquiry Without Changing Anything

**As a** school administration user,
**I want** to leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (End): the module exits.
- Given the whole module: no database writes occur; it is read-only.

---

## 9A. Embedded ERD (Business View)

> **Module:** GIRO eDDA NETs Terminal ID Enquiry (SGM710, no CLP)
> **Physical Files:** SCHTEM, POSTEM, TBLSTR, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Terminal Record | SCHTEM | Terminal ID (10A) | Main list driver; NETs terminal ID, store link, audit fields |
| POST Terminal Record | POSTEM | NETs Terminal ID | Store number lookup (chain on SCHTID) |
| School Master | TBLSTR | School Number (store number) | Store short name lookup |
| Menu Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READ).

### 9A.2 Entity Definitions

#### 9A.2.1 School Terminal Record (SCHTEM)

Not staged (file layout). Fields used by SGM710:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Terminal ID | (SETLL key) | Char 10 | PK | Search position; also displayed |
| NETs Terminal ID | SCHTID | Char 10 | -- | Chain key to POSTEM; displayed |
| School Program Group | SCHPPG | Char | -- | 'SPM885' suppresses store resolution |
| Printer Identifier | SCHPR1 | Char | -- | Displayed per row |
| Created Date | SCHCDT | Numeric 8 (YMD) | -- | Displayed D-M-Y via DAT507 |
| Created By | SCHCID | Char | -- | Displayed per row |
| Updated Date | SCHUDT | Numeric 8 (YMD) | -- | Displayed D-M-Y via DAT507 |
| Updated By | SCHUID | Char | -- | Displayed per row |

#### 9A.2.2 POST Terminal Record (POSTEM)

Not staged (file layout). Fields used by SGM710:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| NETs Terminal ID | (chain key) | Char 10 | PK | Chain from SCHTEM SCHTID |
| Store Number | POSSTR | Numeric 3 | -- | Copied to YTRNUM; used to chain TBLSTR |

#### 9A.2.3 School Master (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3 | PK | Chain from POSTEM POSSTR |
| Store Short Name | (short name field) | Char | -- | Displayed as YTSHRT |

#### 9A.2.4 Menu Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Control Text | CTLCTR | Char | PK | Screen header |

### 9A.3 Relationship Descriptions

All relationships are application-enforced; no database-level constraints are provable
from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | School Terminal | POST Terminal | SCHTEM -> POSTEM | One-to-one lookup | Confirmed | Chain on NETs terminal ID; store number if found |
| R-002 | POST Terminal | School | POSTEM -> TBLSTR | Many-to-one | Confirmed | Store number resolved to short name |
| R-003 | School Terminal | School Program Group | SCHTEM (internal) | Attribute | Confirmed | SCHPPG = 'SPM885' suppresses store resolution |

### 9A.4 Key Design Notes

- The module is a forward pager over one keyed file (SCHTEM by terminal ID); there is
  no backward navigation.
- The ROLLUP key is hinted in the footer but NOT defined in the staged DSPF or RPG;
  a new terminal ID entry is the only way to reposition the list.
- Store resolution is a two-step chain: SCHTEM.SCHTID -> POSTEM.POSSTR -> TBLSTR
  (short name). The SPM885 program group check short-circuits this chain.
- Read-only module: no writes anywhere.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_TERMINAL {
        string TerminalId
        string NetsTerminalId
        string SchoolProgramGroup
        string PrinterIdentifier
        date CreatedDate
        string CreatedBy
        date UpdatedDate
        string UpdatedBy
    }
    POST_TERMINAL {
        string NetsTerminalId
        numeric StoreNumber
    }
    SCHOOL {
        numeric SchoolNumber
        string ShortName
    }
    SCHOOL_TERMINAL ||--o| POST_TERMINAL : "references via NETs ID"
    POST_TERMINAL }o--|| SCHOOL : "store number resolves to"
```

Note: The relationship from SCHOOL_TERMINAL to POST_TERMINAL is a lookup (chain), not
a foreign key constraint. Physical file layouts beyond the fields listed above are
Unable to determine from source code.

---

## 10. Validation Rules

| # | Rule | Message / Effect |
|---|---|---|
| 1 | No explicit input validation | A non-existent terminal ID simply yields an empty list |
| 2 | Store resolution | POSTEM miss or SPM885 group -> store fields blank (no error) |

No error message table exists in this module; no user error line is defined in the
staged display file.

---

## 11. Business Objects

| Object | Meaning |
|---|---|
| NETs terminal ID | A 10-character identifier linking a school terminal to the bank's eDDA NETs processing system |
| School terminal record | A row in SCHTEM describing one terminal: its NETs ID, program group, printer, and audit fields |
| Store association | The store number resolved via POSTEM for a given NETs terminal (blank for SPM885 or when POSTEM has no match) |
| Search position | Terminal ID used to position SCHTEM; blank = start of file |

---

## 12. Database Analysis

### 12.1 SCHTEM (School Terminal Master)

Read-only, SETLL/READ by terminal ID (10A key). Fields used: SCHTID, SCHPPG, SCHPR1,
SCHCID, SCHCDT, SCHUID, SCHUDT. Full layout not staged: additional fields Unable to
determine from source code.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(See Section 9A.5 for the full ERD diagram.)

### 12.2 POSTEM (POST Terminal File)

Read-only chain by NETs terminal ID (10A). Field used: POSSTR (store number). Full
layout not staged.

### 12.3 TBLSTR (School Master)

Read-only chain by school/store number; short name returned. Staged in _SUBPROGRAMS.

### 12.4 MENUCTL (Menu Control)

Read-only chain on key 1 for the screen header. Staged in _SUBPROGRAMS.

---

## 13. Data Flow

```
DATE10 --> screen date
SCHTEM --> LDSFLE --> SCRN2 subfile (terminal ID, store, name, printer, dates, users)
SCHTEM SCHTID --> CHAIN POSTEM --> YTRNUM (store number)
YTRNUM --> CHAIN TBLSTR --> YTSHRT (store short name)
Cmd01 --> return to menu
```

No data leaves the system and no file is written.

---

## 14. User Interface Analysis

### SCRN1 -- Search Screen (subfile control for SCRN2)

- Terminal ID field (10 characters, default blank).
- Date header (screen date from DATE10).
- Subfile (16 rows / 15 per page): row fields below.
- Commands: CF01 (Cmd01 End), CHANGE(02) to re-run the search. No ROLLUP key defined.

### SCRN2 -- Subfile Row

| Field | Meaning |
|---|---|
| YCHTID | NETs terminal ID |
| YTRNUM | Store number (blank for SPM885 or POSTEM miss) |
| YTSHRT | Store short name (blank for SPM885 or TBLSTR miss) |
| YCHPR1 | Printer identifier |
| YCHCDT | Created date (D-M-Y) |
| YCHCID | Created-by user ID |
| YCHUDT | Updated date (D-M-Y) |
| YCHUID | Updated-by user ID |

### SCRN3 -- Overlay Footer

"Cmd 01 = End", "Roll Keys to Page" (vestigial -- no ROLLUP key defined).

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

### 16.2 Display Files

SGM710FM (SCRN1, SCRN2, SCRN3) -- staged.

---

## 17. Error Handling

No error message array, no MONMSG, no user error line. IBM i system messages surface
directly. A failed POSTEM chain simply yields a blank store number; a failed TBLSTR
chain yields a blank name; a failed search yields an empty subfile.

---

## 18. Security

No controller CLP and no module-level SGM580/GETUSR check -- no authentication program
call exists in the staged entry point; access control is enforced by the calling menu
and IBM i object authority. The module is read-only. This reliance on menu-level
control is a documented observation, not a source defect claim.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> RPG[SGM710 direct call, no CLP]
    RPG --> DATEUTIL[DATE10 / DAT507 - dates]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SGM710 | Main program; called directly by the menu (no CLP) |
| 1 | DATE10, DAT507 | Date utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    RPG[SGM710] --> DSPF[SGM710FM display]
    RPG --> CTL[(MENUCTL)]
    RPG --> DATA[(SCHTEM)]
    RPG --> POST[(POSTEM)]
    RPG --> NAME[(TBLSTR)]
    RPG --> UTIL[DATE10 / DAT507]
```

---

## 21. Logical Architecture

Presentation: SGM710FM (SCRN1 search + SCRN2 subfile, SCRN3 overlay footer). Control:
SGM710 (single-key forward pager over SCHTEM with per-row store resolution via
POSTEM/TBLSTR chain, SPM885 suppression, and date conversion). Data: read-only access
to the school terminal master, POST terminal file, school master, and menu control.
No drill-down popups. No persistence layer beyond the IBM i files; no writes.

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

Low: one search key, one forward pager, per-row two-step store resolution chain,
SPM885 suppression check, and two date conversions. All read-only.

### 23.2 Notable Patterns

- No-CLP module: menu-level access control only.
- SPM885 program group acts as a "no store" flag for terminals that do not have a
  store association in the eDDA context.
- The two-step store chain (POSTEM then TBLSTR) mirrors the pattern in SGM669 but
  uses a different intermediate file (POSTEM vs direct TBLSTR on school number).
- The "Roll Keys to Page" footer hint has no matching ROLLUP keyword in the staged
  DSPF or 03 handler in the RPG (vestigial text).
- The page loader has no DO SCRNSZ bound, unlike sibling pagers (SST903, SPM791);
  it reads until end of file, so rows beyond the 16-row subfile are not retained.

### 23.3 Missing Documentation

- SCHTEM file layout not staged: fields beyond SCHTID / SCHPPG / SCHPR1 / SCHCID /
  SCHCDT / SCHUID / SCHUDT are Unable to determine from source code.
- POSTEM file layout not staged: fields beyond POSSTR are Unable to determine from
  source code.
- The full SCHTEM key structure (beyond the 10A terminal ID) is Unable to determine
  from source code without the file definition.

### 23.4 Commented-out / removed code

- No column-7 '-' commented-out code identified in SGM710.RPG.
- The "Roll Keys to Page" SCRN3 hint has no matching ROLLUP keyword in the staged DSPF
  or 03 handler in the RPG (vestigial text).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| MENUCTL | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| TBLSTR | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| SCHTEM | Physical (keyed) | Read (SETLL/READ) | Not found (not staged) |
| POSTEM | Physical (keyed) | Read (chain) | Not found (not staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM710FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

1 RPG + 1 DSPF staged; no CLP. 2 callee programs referenced (both Available). 4
database files referenced (2 Available, 2 Not found).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM710.RPG | (staged) | 01_SOURCE_FILE\SGM710_GIRO_eDDA_NETs_Terminal_ID_Enquiry\ |
| SGM710FM.DSPF | (staged) | 01_SOURCE_FILE\SGM710_GIRO_eDDA_NETs_Terminal_ID_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S501_S600_DOC_BUILD_INSTRUCTIONS.md (shared standard S401_S450 sections 1-8) |

---

## Appendix D: Program Call Matrix

### SGM710.RPG (no CLP exists for this module)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Screen system date | BIBASSRC/CTLSRC (Available) |
| DAT507 | Date conversion (YMD/DMY) | BIBASSRC/CTLSRC (Available) |

---

*End of SGM710 Functional Specification -- Business View v2.0*
*Built from staged sources: SGM710.RPG, SGM710FM.DSPF. No CLP exists for this module.
All SCHTEM/POSTEM-dependent fields beyond those listed are marked "Unable to
determine from source code."*
