# MKT686 -- Common Address Enquiry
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

The Common Address Enquiry module (S558) is a read-only address picker that searches
the SingPost 6-digit address database (MKT6DF, exposed through four keyed logical
views). The controller (MKT686CL) declares nine variables (all blank) and calls MKT686
-- it performs NO authentication call. The user enters a search key (postal code by
default; street name, block/house number, and building name are defined but not
operable due to commented-out command handlers); the program pages forward through
matching records showing street name, postal code, building name, block/house number,
and a composed floor/unit string. Caller-supplied floor/unit and postal code
parameters further filter the list. Selecting a row with 'X' returns the postal code
and address components (ADD1 through ADD3, CMDKEY='KG') to the calling program.
Cmd01 (Return) sets CMDKEY='KA' and exits. The module is strictly read-only.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| MKT686CL.CLP | 01_SOURCE_FILE\MKT686CL_Common_Address_Enquiry\ | Controller (16 lines; no auth call) |
| MKT686.RPG | same folder | Main program (406 lines) |
| MKT686FM.DSPF | same folder | Display file (SCRN1, SCRN2, SCRN3, SCRN4) |

### 1.2 Scope

In scope: controller parameter flow, startup key/flag/A2 parsing, address list
loading with filters, selection return, and exit. Out of scope: the commented-out
toggle/popup commands (Cmd04/Cmd05/02-CHANGE) and the internals of any calling
program.

---

## 2. Program Overview

### 2.1 MKT686CL (Controller)

Declares &POSCDE (char 6), &ADD1/&ADD2/&ADD3 (char 40 each), &CMDKEY (char 2), &A1
(char 30), &A2 (char 30), &A3 (char 29), &FLAG (char 1) -- all without initial values
(blank) -- then calls MKT686 with the nine variables in order. No RTVUSRPRF, SGM580,
or GETUSR -- no authentication of any kind in the controller.

### 2.2 MKT686 (RPG)

Program header: "Common Address Search", created 30/08/2017 by TAYLH ("Chg program
logic - old version MKT686Z, Chg Files and add parameter ADD2"); change 26/07/2019
TAYLH ("stop go to next if postal code <> pass in postal code"). OPM RPG with *ENTRY
PLIST (9 parameters) and workstation file MKT686FM. Opens MKT6DF (physical, rename
RKT6DF), MKT6DFL1/L2/L3 (keyed logicals, rename RKT6DF), and MENUCTL -- all input
(read-only). A fifth file view RMKTSTT (KRENAMELOGL1) is present but commented out.
Subroutines: NEWOPT (reposition + first page), LDSFLE (page loader), TOGGLE (key
cycle), KEYS (key popup -- called only from commented-out Cmd04). SCRNSZ = 12.

### 2.3 MKT686FM (Display File)

Four record formats: SCRN1 (search screen + subfile control, SFLSIZ 13 / SFLPAG 12,
CF01, CF04, CF05, N55 ROLLUP(03), CHANGE(02)), SCRN2 (subfile row), SCRN3 (overlay
footer with command hints and 60-char error field), SCRN4 (key-fields popup --
declared but only reachable from commented-out code). See Section 14.

---

## 3. Functional Specification

### 3.1 Startup

The controller calls MKT686 with all nine parameters blank. The RPG:

1. Chains MENUCTL for the header.
2. Calls DATE10 for the screen date.
3. Sets the active search key: TOGGLE runs once, setting TOG = 1 (postal code,
   indicator 41 ON).
4. Parses FLAG: if blank, sets indicator 14 (suppresses the "Enquiry On Postal Code"
   display field); if non-blank, loads the passed postal code into the display field
   PC.
5. Parses A2 (floor/unit filter): extracts the '#' position, '-' position, and space
   position; derives FLR (floor part, between '#' and '-') and UNT (unit part,
   between '-' and space or end-of-string). If no '-', FLR = whole A2.
6. Runs NEWOPT with all search fields blank (whole file).

### 3.2 Search Screen

SCRN1 shows "Searching On.." (the active key label), the postal code field (active
when key = 1), the street name / block-house# / building name fields (protected when
not the active key), the floor/unit field, and the subfile. The "Enquiry On Postal
Code:" field (PC) is suppressed when FLAG is blank. The footer (SCRN3) shows "Cmd 01 =
Return", "Cmd04=SrchKeyField" (vestigial), "Cmd05=ToggleSrch" (vestigial), "Select
with an 'X'", and "Roll Keys to Page".

### 3.3 Search (Subroutine NEWOPT)

On a new search (change key 02 -- currently commented out -- or initial startup),
NEWOPT selects the SETLL view based on the active key indicator:

- *IN41 (postal code): SETLL MKT6DF on POSTAL
- *IN42 (street name): SETLL MKT6DFL2 on STRNAM
- *IN43 (block/house#): SETLL MKT6DFL1 on BH#
- *IN44 (building name): SETLL MKT6DFL3 on BLDNAM

Then it resets the row counter, clears indicators 50/51/55, writes the subfile
control, and calls LDSFLE.

### 3.4 Result Loading (Subroutine LDSFLE)

LDSFLE reads the active view forward (bounded to SCRNSZ = 12 iterations per page).
For each record, the caller-filter skip conditions are evaluated:

- If FLR is non-blank: skip if (MKTFLR < FLR) OR (MKTFLR is non-blank but differs)
  OR (MKTPCD <> POSTAL).
- Else if UNT is non-blank: skip if (MKTUNT < UNT) OR (MKTUNT is non-blank but
  differs) OR (MKTPCD <> POSTAL).

(260719 change: the comparison MKTPCD <> POSTAL means records whose file postal code
DIFFERS from the passed postal code are skipped; records matching the passed code are
kept. The source note "stop go to next if postal code <> pass in postal code" is
consistent with this reading.)

On a kept record, the row is written with:
- POSCDE = MKTPCD
- HSE# = MKTBLK (block/house number)
- SNAME = MKTSTM (street name)
- BLGNAM = MKTBLM (building name)
- UNT# = assembled: if MKTFLR non-blank then '#' + MKTFLR + '-' + MKTUNT; else MKTUNT

### 3.5 Row Selection

With the subfile displayed, the program reads it for selections:

- XSEL = 'X': POSTAL = POSCDE; ADD1 = HSE# & SNAME (block/house + street name);
  ADD2 = UNT#; ADD3 = BLGNAM; CMDKEY = 'KG'; GOTO END (return to caller).
- Cmd01: CMDKEY = 'KA'; END.
- Any other non-blank selection: cleared without return.

### 3.6 Exit

CMDKEY is always set before returning ('KG' on selection, 'KA' on Cmd01). No writes
occur anywhere.

---

## 4. Logical Application Structure

```
MKT686CL -> MKT686                (controller passes 9 blank vars, no auth)
              startup   : MENUCTL (header), DATE10 (date), TOGGLE (key=1),
                          FLAG parse (indicator 14 / PC), A2 parse (FLR/UNT),
                          NEWOPT
              SCRN1 loop: Cmd01 -> CMDKEY='KA', END
                          (Cmd04/Cmd05/02 commented out -- inactive)
                          Roll key (03) -> next page
              NEWOPT    : SETLL on active key view (postal/street/blk/bldg) ;
                          LDSFLE
              LDSFLE    : READ forward (12 per page) ; caller floor/unit + postal
                          filter ; assemble UNT# ; write rows
              SCRN2     : 13-row subfile ; XSEL 'X' -> return POSTAL, ADD1-3,
                          CMDKEY='KG' to caller
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu (or a calling program) runs MKT686CL, which calls MKT686 with nine blank
   parameters. No authentication occurs.
2. Startup sets the search key to postal code, parses FLAG and A2, and loads the
   first page.
3. The user enters a postal code and presses Enter (or the change key -- currently
   commented out).
4. The page loader walks the address view forward, applying the caller floor/unit and
   postal code filters, and writes subfile rows.
5. Selecting a row with 'X' returns the address components to the caller; Cmd01
   returns 'KA' and exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Common Address Enquiry] --> B[MKT686CL calls MKT686 with 9 blank params, no auth]
    B --> C[Startup: key=postal, FLAG parse, A2 parse, first page]
    C --> D[Search screen SCRN1 with postal code field]
    D --> E{User action}
    E -- Cmd01 Return --> F[CMDKEY=KA, exit]
    E -- new search --> G[NEWOPT: SETLL on active key view, load page]
    G --> D
    E -- Roll key --> H[Load next page from saved position]
    H --> D
    E -- view list --> I[Read address view forward, 12 per page]
    I --> J{Caller floor/unit and postal filter pass?}
    J -- no --> I
    J -- yes --> K[Assemble row: postal, street, blk/hse, bldg, floor-unit]
    K --> D
    D --> L{Row selected with X?}
    L -- yes --> M[Return POSTAL, ADD1-3, CMDKEY=KG to caller]
    L -- no --> D
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Search key | TOG = 1 (default, only operable) | SETLL on postal code view |
| Search key | TOG = 2/3/4 (toggle commented out) | Defined but not reachable from screen |
| Postal display | FLAG blank | Indicator 14 set; PC field suppressed |
| Postal display | FLAG non-blank | PC = passed postal code, displayed |
| Floor filter | FLR non-blank | Skip if MKTFLR < FLR OR MKTFLR mismatch OR MKTPCD <> POSTAL |
| Unit filter | FLR blank AND UNT non-blank | Skip if MKTUNT < UNT OR MKTUNT mismatch OR MKTPCD <> POSTAL |
| No filter | FLR and UNT both blank | No caller filtering applied |
| Selection | XSEL = 'X' | Return address components, CMDKEY='KG' |
| Selection | Other non-blank | Clear mark only |
| Exit | Cmd01 | CMDKEY='KA', END |

---

## 7. State Transitions

The module is a single-screen pager with no persisted state. Logical states:

| State | Entered by | Left by |
|---|---|---|
| Search screen idle | Startup | Cmd01, change key (commented out), roll key, row selection |
| Listing subfile | NEWOPT + LDSFLE | Same |
| Return to caller | XSEL = 'X' or Cmd01 | (terminal for this invocation) |

No record status fields are modified.

---

## 8. Business Rules

### BR-001: Controller Has No Authentication Gate and Passes Nine Blanks

**Rule:** MKT686CL declares &POSCDE (char 6), &ADD1/&ADD2/&ADD3 (char 40 each),
&CMDKEY (char 2), &A1 (char 30), &A2 (char 30), &A3 (char 29), and &FLAG (char 1) --
all without initial values (blank) -- and calls MKT686 with them. No RTVUSRPRF, SGM580,
or GETUSR occurs; access control is menu-level plus IBM i object authority.

Source: MKT686CL.CLP (lines 4-14); MKT686.RPG *ENTRY PLIST (9 parameters).

### BR-002: Four Search Keys Are Defined; Postal Code Is the Only Operable One

**Rule:** The enquiry defines four search keys: 01 postal code, 02 street name, 03
block/house number, 04 building name. A TOGGLE subroutine cycles the active key
(1-4, wrapping) and a KEYS subroutine presents them as an 'X'-selectable popup
(SCRN4). In the staged source the command handlers for Cmd04 (key-fields popup), Cmd05
(toggle), and the change key (02) are all commented out (column 7 '-'), so the active
key is set once at startup to postal code (TOGGLE runs once, TOG = 1) and cannot be
changed from the screen.

Source: MKT686.RPG startup (EXSR TOGGLE), NEWOPT (SETLL per active key), commented
blocks; MKT686.RPG end-of-file comment listing keys 01-04.

### BR-003: Caller Floor/Unit Parameter Filters the List

**Rule:** The caller's A2 parameter (format "nn#ff-uuu": number, '#', floor, '-',
unit) is parsed at startup into a floor part (FLR) and a unit part (UNT). When a
floor part is present, records are skipped unless the file's floor field matches that
part and the file postal code equals the passed postal code; when only a unit part is
present, the same applies to the unit field. The 26/07/2019 change added the postal
code equality condition to the skip logic.

Source: MKT686.RPG startup A2 parsing and LDSFLE skip conditions (26079C lines).

### BR-004: Address Components Are Displayed Pre-Assembled

**Rule:** Each row shows the street name, the postal code, the building name, the
block/house number, and a composed floor/unit string: '#floor' when the file has a
floor, plus '-unit' when it also has a unit; otherwise just the unit field.

Source: MKT686.RPG LDSFLE display composition; MKT686FM.DSPF SCRN2.

### BR-005: Selection Returns the Address to the Caller

**Rule:** When a row is selected with 'X', the program returns: the row's postal code
into the POSTAL parameter, ADD1 = block/house number concatenated with the street
name, ADD2 = the composed floor/unit string, ADD3 = the building name, and CMDKEY =
'KG'. Any other non-blank selection is cleared without returning. Cmd01 (Return) sets
CMDKEY = 'KA' and ends the program.

Source: MKT686.RPG selection handling (XSEL IFEQ 'X' block; KA block).

### BR-006: Caller Flag Controls the Postal-Code Display Line

**Rule:** If the caller's FLAG parameter is blank (as on the menu path), indicator 14
is set and the "Enquiry On Postal Code" display field is suppressed. If the caller
passes a non-blank flag, the passed postal code is shown in that field instead.

Source: MKT686.RPG startup (FLAG IFEQ *BLANK -> SETON 14; else MOVEL POSTAL PC);
MKT686FM.DSPF (PC field, *IN14 DSPATR(ND)).

### BR-007: The Module Is Read-Only

**Rule:** No database write operations occur. All file accesses are chain/SETLL/READ.
The only subfile update is the clear of the on-screen selection flag.

Source: MKT686.RPG (no WRITE/UPDATE/DELE to any input file).

### BR-008: Paging and Exit

**Rule:** The subfile holds 13 rows, 12 per page; the ROLLUP key (Cmd03) loads the
next page from the saved file position. Cmd01 (Return) ends the program.

Source: MKT686FM.DSPF (SFLSIZ 0013 / SFLPAG 0012, N55 ROLLUP(03)); MKT686.RPG
(SCRNSZ = 12; KA -> END).

### BR-009: Legacy Building-Status View Is Removed

**Rule:** A fifth file view (RMKTSTT, renamed LOGL1) is present in the file
specifications but commented out (column 7 '*'); no active code references it.

Source: MKT686.RPG F-specs (`F* RMKTSTT KRENAMELOGL1`).

---

## 9. User Stories

### US-001 | Search Addresses by Postal Code

**As a** school administration user,
**I want to** search the address database by postal code,
**so that** I can pick the correct street address for a record.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen ("Common Address Search"): the "Searching On.." line shows the
  active key, the postal code field is active, and the street name, block/house
  number, building name, and floor/unit fields are protected.
- Given I enter a postal code and press Enter: the address list starts at that postal
  code in the SingPost address database.
- Given a postal code with no matches: the list is empty (no detail records).
- Given each row: the street name, postal code, building name, block/house number,
  and floor/unit are shown.
- Given the Roll Keys: the next page of the list loads from the saved position.

### US-002 | Switch the Search Key (Currently Disabled)

**As a** school administration user,
**I want to** search by street name, block/house number, or building name as
alternatives to postal code,
**so that** I can find an address when I do not know the postal code.

**Priority:** P2 -- Could Have | **Confidence:** High that the code exists; the
feature is NOT operable in the staged source

#### Acceptance Criteria

- Given the staged source: the four keys (01 postal code, 02 street name, 03
  block/house number, 04 building name) are defined, with a toggle subroutine and an
  'X'-selectable key popup (SCRN4).
- Given Cmd04 (Search Key Field) or Cmd05 (Toggle Search): the corresponding handlers
  are commented out (column 7 '-'), so neither command changes the active key; only
  postal code is operable.
- Given the footer: the "Cmd04=SrchKeyField" and "Cmd05=ToggleSrch" hints are
  vestigial.

### US-003 | Filter by Floor/Unit and Postal Code (Caller-Supplied)

**As a** calling program,
**I want** to pass a floor/unit value and a postal code so the picker lists only
matching addresses,
**so that** the user is shown only addresses relevant to the data being entered.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given A2 in the form "nn#ff-uuu" (number, '#', floor, '-', unit): the floor part and
  unit part are parsed at startup.
- Given a floor part: records are kept only if the file floor matches that part and
  the file postal code equals the passed postal code.
- Given a unit part (no floor part): records are kept only if the file unit matches
  that part and the file postal code equals the passed postal code.
- Given the menu path (CLP): A2 and the postal code are blank, so no filtering
  applies.

### US-004 | Select an Address and Return Its Components

**As a** school administration user,
**I want** to select an address row and have the postal code and address components
passed back,
**so that** the calling screen can fill its address fields.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a row with 'X' in the selection column and Enter pressed: the module returns
  the row's postal code, block/house number plus street name, the composed
  floor/unit string, the building name, and a 'KG' command key.
- Given Cmd01 (Return): a 'KA' command key is returned and the module exits.
- Given any other non-blank selection: the mark is cleared and nothing is returned.

### US-005 | Leave the Enquiry Without Changing Anything

**As a** school administration user,
**I want** to leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (Return): the module exits.
- Given the whole module: no database writes occur; it is read-only.

---

## 9A. Embedded ERD (Business View)

> **Module:** Common Address Enquiry (MKT686CL / MKT686)
> **Physical Files:** MKT6DF (address master), MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| SingPost Address Record | MKT6DF | Postal Code (view MKT6DF), Street Name (view MKT6DFL2), Block/House# (view MKT6DFL1), Building Name (view MKT6DFL3) | Main list driver; four keyed views of the same physical table |
| Menu Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READ).

The commented-out file RMKTSTT (renamed LOGL1) is a legacy building-status view that
is not staged and not used by active code.

### 9A.2 Entity Definitions

#### 9A.2.1 SingPost Address Record (MKT6DF)

Not staged (file layout). Fields used by MKT686:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Postal Code | MKTPCD | Char 6 | PK (view MKT6DF) | Search key 1; returned on selection |
| Street Name | MKTSTM | Char | PK (view MKT6DFL2) | Search key 2; row display and ADD1 |
| Block/House Number | MKTBLK | Char | PK (view MKT6DFL1) | Search key 3; row display and ADD1 prefix |
| Building Name | MKTBLM | Char | PK (view MKT6DFL3) | Search key 4; row display and ADD3 |
| Floor | MKTFLR | Char | -- | Used in floor/unit assembly and caller filter |
| Unit | MKTUNT | Char | -- | Used in floor/unit assembly and caller filter |

#### 9A.2.2 Menu Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Control Text | CTLCTR | Char | PK | Screen header |

### 9A.3 Relationship Descriptions

All relationships are application-enforced; no database-level constraints are provable
from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Caller | Address Record | (parameters) -> MKT6DF | Filter | Confirmed | Caller postal code and floor/unit (A2) narrow the list at load time |
| R-002 | Address Record | Postal Code | MKT6DF | Attribute | Confirmed | Postal code is the primary search key and the return value |

### 9A.4 Key Design Notes

- The address master is a single physical file (MKT6DF) exposed through four keyed
  logical views (MKT6DF, MKT6DFL1, MKT6DFL2, MKT6DFL3 -- all renaming RKT6DF), one
  per search key.
- The active search key is set once at startup (postal code); the toggle and popup
  commands are commented out, so only the postal-code key is operable.
- The commented-out file RMKTSTT (LOGL1) was a legacy building-status view; it is not
  staged and has no active usage.
- Read-only module: no writes anywhere.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SINGPOST_ADDRESS {
        string PostalCode
        string StreetName
        string BlockHouseNumber
        string BuildingName
        string Floor
        string Unit
    }
    MENU_CONTROL {
        string ControlText
    }
    SINGPOST_ADDRESS ||--|| SINGPOST_ADDRESS : "postal key view"
    SINGPOST_ADDRESS ||--|| SINGPOST_ADDRESS : "street key view"
    SINGPOST_ADDRESS ||--|| SINGPOST_ADDRESS : "block key view"
    SINGPOST_ADDRESS ||--|| SINGPOST_ADDRESS : "building key view"
```

Note: the four self-references represent the four keyed logical views (MKT6DF,
MKT6DFL2, MKT6DFL1, MKT6DFL3) over the single physical file. The layout fields beyond
those listed above are Unable to determine from source code (file not staged).

---

## 10. Validation Rules

| # | Rule | Message / Effect |
|---|---|---|
| 1 | No explicit input validation | A non-existent postal code simply yields an empty list |
| 2 | Caller filter (floor) | FLR non-blank: records not matching floor and postal are skipped silently |
| 3 | Caller filter (unit) | FLR blank AND UNT non-blank: records not matching unit and postal are skipped silently |
| 4 | Leftover error table | "Year must not be blanks !" / "Year keyed in is Invalid !" -- unused in this module |

No active error message table is referenced by the program logic. The SCRN3 error
field (60A) is declared but never populated by active code.

---

## 11. Business Objects

| Object | Meaning |
|---|---|
| Address record | A row in the SingPost 6-digit address database: street, postal code, building, block/house, floor, unit |
| Search key | One of four field types (postal, street, block, building) used to position the file; only postal is operable |
| Floor/unit filter | Caller-supplied A2 parameter parsed into floor and unit parts for list narrowing |
| Selection result | Postal code + ADD1 (blk/hse + street) + ADD2 (floor/unit) + ADD3 (building) + CMDKEY returned to caller |

---

## 12. Database Analysis

### 12.1 MKT6DF (SingPost Address Master)

Read-only. Accessed through four keyed logical views:

| View | Key | Purpose |
|---|---|---|
| MKT6DF (rename RKT6DF) | MKTPCD (postal code) | Default search |
| MKT6DFL1 (rename RKT6DF) | MKTBLK (block/house#) | Key 3 (inoperable) |
| MKT6DFL2 (rename RKT6DF) | MKTSTM (street name) | Key 2 (inoperable) |
| MKT6DFL3 (rename RKT6DF) | MKTBLM (building name) | Key 4 (inoperable) |

Fields used: MKTPCD, MKTSTM, MKTBLK, MKTBLM, MKTFLR, MKTUNT. Full layout not staged:
additional fields Unable to determine from source code.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(See Section 9A.5 for the full ERD diagram.)

### 12.2 MENUCTL (Menu Control)

Read-only chain on key 1 for the screen header. Staged in _SUBPROGRAMS.

---

## 13. Data Flow

```
DATE10 --> screen date
MKT6DF (active key view) --> LDSFLE --> SCRN2 subfile (street, postal, bldg, blk, floor/unit)
Caller params (POSTAL, A2) --> FLR/UNT filter in LDSFLE
SCRN2 XSEL 'X' --> return POSTAL, ADD1, ADD2, ADD3, CMDKEY='KG' to caller (by-reference params)
Cmd01 --> CMDKEY='KA'
```

No data leaves the system except via the returned parameters, and no file is written.

---

## 14. User Interface Analysis

### SCRN1 -- Search Screen (subfile control for SCRN2)

- "Searching On.." line showing the active key label.
- Postal code field (6 chars, active when key = 1).
- Street name / Block-House# / Building name fields (protected when not the active
  key -- currently always protected).
- Floor/Unit field.
- "Enquiry On Postal Code:" field (PC, suppressed when FLAG blank via *IN14).
- Subfile (13 rows / 12 per page): row fields below.
- Commands: CF01 (Cmd01 Return), CF04 (Search Key Field -- vestigial), CF05 (Toggle
  Search -- vestigial), N55 ROLLUP(03), CHANGE(02 -- commented out in RPG).

### SCRN2 -- Subfile Row

| Field | Meaning |
|---|---|
| XSEL | Selection column ('X' to pick the row) |
| POSCDE | Postal code |
| SNAME | Street name |
| BLGNAM | Building name |
| HSE# | Block/house number |
| UNT# | Composed floor/unit string |

### SCRN3 -- Overlay Footer

"Cmd 01 = Return", "Cmd04=SrchKeyField" (vestigial), "Cmd05=ToggleSrch" (vestigial),
"Select with an 'X'", "Roll Keys to Page". ERROR field (60A) -- declared, never
populated by active code.

### SCRN4 -- Key Fields Popup (inoperable)

Shows the four search keys as an 'X'-selectable list. Only reachable from the
commented-out Cmd04 handler.

---

## 15. Reports

No print function or printer file in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| DATE10 | Screen system date | Available (CTLSRC) |

No other program calls in the active code.

### 16.2 Display Files

MKT686FM (SCRN1, SCRN2, SCRN3, SCRN4) -- staged.

---

## 17. Error Handling

No active error message table is referenced. The error table in the source
("Year must not be blanks !" / "Year keyed in is Invalid !") is a leftover from a
different program and is never used. The SCRN3 ERROR field (60A) is declared but
never populated by active code. IBM i system messages surface directly. A failed
search yields an empty subfile.

---

## 18. Security

The controller CLP performs no RTVUSRPRF, SGM580, or GETUSR call, and the RPG
performs no authentication of its own -- no authentication program call exists in the
staged entry point; access control is enforced by the calling menu and IBM i object
authority. The module is read-only. This reliance on menu-level control is a
documented observation, not a source defect claim.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[MKT686CL controller, no auth]
    CLP --> RPG[MKT686 with 9 by-reference variables]
    RPG --> DATEUTIL[DATE10 - screen date]
```

| Level | Program | Notes |
|---|---|---|
| 0 | MKT686CL | Controller; passes 9 blank variables; no auth |
| 1 | MKT686 | Main program |
| 2 | DATE10 | Date utility |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[MKT686CL] --> RPG[MKT686]
    RPG --> DSPF[MKT686FM display]
    RPG --> CTL[(MENUCTL)]
    RPG --> DATA[(MKT6DF + 3 logical views)]
    RPG --> LEGACY[(RMKTSTT, commented out)]
    RPG --> UTIL[DATE10]
```

---

## 21. Logical Architecture

Presentation: MKT686FM (SCRN1 search + SCRN2 subfile, SCRN3 overlay footer, SCRN4
key popup -- inoperable). Control: MKT686CL (parameter pass-through, no auth) +
MKT686 (single-key forward pager over MKT6DF views with caller filter and selection
return). Data: read-only access to the SingPost address master (4 keyed views) and
menu control. Handoff: selection values returned by reference to the caller. No
persistence layer beyond the IBM i files; no writes.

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

Moderate: four-key search structure (only one operable), A2 parameter parsing,
caller floor/unit filter with postal code condition, and selection return. 406 lines
of RPG plus a 16-line CLP. All read-only.

### 23.2 Notable Patterns

- Picker-style enquiry: the 'X' selection writes into the caller's by-reference
  parameters (postal, ADD1-3, CMDKEY).
- Four keyed logical views over one physical file (MKT6DF / RKT6DF) provide
  multi-field search without joins.
- The 26/07/2019 change (26079C) added the postal code equality condition to the
  skip logic, tightening the caller filter.
- The 30/08/2017 header note indicates this program replaced an older version
  (MKT686Z) with a different file structure and an added ADD2 parameter.

### 23.3 Missing Documentation

- MKT6DF file layout not staged: fields beyond MKTPCD / MKTSTM / MKTBLK / MKTBLM /
  MKTFLR / MKTUNT are Unable to determine from source code.
- The commented-out RMKTSTT (LOGL1) file layout is Unable to determine from source
  code.
- The caller that consumes the returned address on the menu path is not part of the
  staged sources.

### 23.4 Commented-out / removed code

- Cmd04 (KEYS subroutine / SCRN4 popup), Cmd05 (TOGGLE key), and 02-CHANGE handling
  are all commented out (column 7 '-'). The DSPF still declares CF04/CF05 and the
  screen text still shows "Cmd04=SrchKeyField" / "Cmd05=ToggleSrch" -- dead screen
  code.
- F-spec `F* RMKTSTT KRENAMELOGL1` is commented out (column 7 '*').
- The error table ("Year must not be blanks !" / "Year keyed in is Invalid !") is
  present but never referenced by active logic -- leftover from a different program.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| MENUCTL | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| MKT6DF | Physical | Read (SETLL/READ via 4 keyed views) | Not found (not staged) |
| MKT6DFL1 | Logical (rename RKT6DF) | Read (block/house key) | Not found (not staged) |
| MKT6DFL2 | Logical (rename RKT6DF) | Read (street name key) | Not found (not staged) |
| MKT6DFL3 | Logical (rename RKT6DF) | Read (building name key) | Not found (not staged) |
| RMKTSTT | Logical (commented out) | None | Not found (not staged; commented out) |

### A.2 Programs

| Program | Availability |
|---|---|
| DATE10 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| MKT686FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

1 CLP + 1 RPG + 1 DSPF staged. 1 callee program referenced (Available). 5 database
files referenced in active code (1 Available, 4 Not found); 1 commented-out (Not
found).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| MKT686CL.CLP | 16 | 01_SOURCE_FILE\MKT686CL_Common_Address_Enquiry\ |
| MKT686.RPG | 406 | 01_SOURCE_FILE\MKT686CL_Common_Address_Enquiry\ |
| MKT686FM.DSPF | (staged) | 01_SOURCE_FILE\MKT686CL_Common_Address_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S501_S600_DOC_BUILD_INSTRUCTIONS.md (shared standard S401_S450 sections 1-8) |

---

## Appendix D: Program Call Matrix

### MKT686CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MKT686 | Main program (9 by-reference parameters) | 01_SOURCE_FILE\MKT686CL_Common_Address_Enquiry\MKT686.RPG |

### MKT686.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Screen system date | BIBASSRC/CTLSRC (Available) |

---

*End of MKT686 Functional Specification -- Business View v2.0*
*Built from staged sources: MKT686CL.CLP, MKT686.RPG, MKT686FM.DSPF. No
authentication program call exists in the staged entry point. All commented-out
command handlers (Cmd04/Cmd05/02) are documented as vestigial.*
