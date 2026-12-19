# SGM609 -- Admin. Charge Generation Date Enq
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A / 12.x |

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

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SGM609.RPG | 146 | Main subfile enquiry program |
| SGM609CL.clp | 11 | CLP for S562: passes the sentinel month 999999 |
| SGM609FM.DSPF | 85 | Display file: SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (command line) |

All files are staged in `01_SOURCE_FILE\SGM609_Admin_Charge_Generation_Date_Enq\`.

### 1.2 Scope

This specification covers the S562 menu entry (Admin. Charge Generation Date
Enq): SGM609 executed via SGM609CL. The module is read-only: it displays the
admin charge table (SGMACT) from a search item month and returns a selected
item month to its caller. The program header comment calls it "Admin. Charge
Table Search"; the on-screen label is "Search For Admin. Charge".

## 2. Program Overview

### 2.1 SGM609CL.clp (controller for S562)

- Declares &ITEMYM = 999999 (6-digit).
- CALL PGM(SGM609) PARM(&ITEMYM); then ENDPGM.
- No authority check (no SGM580, no GETUSR), no other logic.

### 2.2 SGM609.RPG (main program)

- Created 29/11/2001 by Janice Tay ("Admin. Charge Table Search").
- Changes: 06/10/2006 "Allow user to call enquiry from menu and disable sel if
  only view record" (caller-mode indicator 61); 13/06/2012 "Get system YM as
  item YM" (search-start month derivation).
- Entry parameter: item month (6-digit; 999999 = menu sentinel).
- Opens the admin charge table (SGMACT) in keyed input mode and the system
  control file (MENUCTL).
- Calls DATE10 (system date with century for the header).
- Subroutines: NEWOPT (position file and load first page), LDSFLE (load one
  page of the subfile).
- Selection: a line marked 'X' copies its item month into the (output) month
  parameter and ends the program.
- Indicator 61 (caller mode) is on when the passed month is neither 0 nor
  999999; the DSPF uses it to change the select column's colours/attributes.

### 2.3 SGM609FM.DSPF (display file)

- SCRN1: subfile control (SFLSIZ 15, SFLPAG 14), change key = CHG, roll key
  active when there are more lines, header shows system name (CTLCTR), Date and
  Time, "Search For Admin. Charge" label, "Start at Item Month....:" with a
  6-digit month entry (YYYYMM), and the column head "X Month Day Amount Remark".
- SCRN2: subfile record: select character (CHECK ER), item month (6, yellow),
  day (2), charge amount (7 digits 2 decimals, dollar edit code, pink), remark
  (40, green). Select column attributes switch with the caller-mode indicator.
- SCRN3: command line with the control-line text (CTLSCR) and prompts "Cmd 01 =
  End", "Roll Keys to Page", "X - Select Code".

## 3. Functional Specification

### 3.1 Start (from menu S562)
The CLP runs SGM609 with month 999999. The program initialises the screen,
fetches the system date with century (DATE10) for the header, computes the
search-start month (resolves to 0 in the current code), fetches the system name
from MENUCTL, and displays the first page.

### 3.2 Main screen
The subfile lists admin charge items from the search month. Each line shows:
select marker, item month (YYYYMM), day, charge amount (dollar formatted) and
remark. The header shows the system name, the system date and time, and the
"Search For Admin. Charge" label.

### 3.3 Search (CHG key)
Changing "Start at Item Month" and pressing CHG re-positions the file at the
new month and reloads the first page.

### 3.4 Paging (roll key)
The roll key reads the next page (14 lines) from the file position.

### 3.5 Selection (X)
Marking a line 'X' and confirming returns that line's item month into the
output parameter and ends the program. The menu call discards the value; a
calling program can use it as the chosen charge item month.

### 3.6 Exit (Cmd 01)
Cmd 01 ends the program normally.

## 4. Logical Application Structure

```
SGM609CL (CL, S562 entry)
  +-- SGM609 (RPG, main)
       |   +-- DATE10  (system date with century)
       |   +-- MENUCTL (CHAIN: system name)
       |   +-- SGMACT  (SETLL/READ: admin charge items)
       +-- subroutines: NEWOPT, LDSFLE
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SGM609CL passes the month 999999 and calls SGM609.
2. SGM609 sets the page size (14 lines) and, for a non-999999 non-zero month,
   raises the caller-mode indicator (menu mode: indicator off).
3. It chains MENUCTL (record 1) for the system name, then closes it.
4. DATE10 returns the system date with century for the header display.
5. The search-start month is computed (zeroed system date variable divided by
   100, i.e. 0 in the current staged code).
6. NEWOPT positions SGMACT at the start month and LDSFLE loads up to 14 lines
   (each line's select marker reset to blank).
7. The user may: press CHG (new start month, restart), press roll (next page),
   mark a line 'X' (return its item month, end), or press Cmd 01 (end).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Admin. Charge Generation Date Enq S562] --> B[SGM609CL: month parameter 999999]
    B --> C[SGM609 entry: fetch system date with century]
    C --> D[Menu mode: default search month 0, caller-mode indicator off]
    D --> E[Fetch system name from MENUCTL]
    E --> F[Search admin charge table from month 0]
    F --> G[Load one page of 14 lines: month, day, amount, remark]
    G --> H{User action}
    H -- CHG: new item month --> F
    H -- Roll key --> I[Load next page]
    I --> H
    H -- X on a line then confirm --> J[Return selected item month to caller]
    J --> K[End]
    H -- Cmd 01 --> K
```

## 6. Decision Logic

| # | Decision | Outcome | Source |
|---|---|---|---|
| D-1 | Passed month = 999999 (or 0)? | Yes: menu mode, caller-mode indicator off. No: caller mode, indicator on (changes select column display). | SGM609.RPG lines 33-35 |
| D-2 | CHG key? | Re-run NEWOPT (new search month). | SGM609.RPG line 66 |
| D-3 | Roll key (more lines exist)? | Load next page via LDSFLE. | SGM609.RPG line 74 |
| D-4 | Subfile empty? | Skip selection processing, re-display. | SGM609.RPG line 82 |
| D-5 | Line marked 'X'? | Return its item month in the output parameter, end. | SGM609.RPG lines 90-93 |
| D-6 | Cmd 01? | End program. | SGM609.RPG line 59 |

## 7. State Transitions

The module has a single screen with transient states:

| State | Entry | Exit events |
|---|---|---|
| Idle / first page | NEWOPT after start or CHG | CHG, roll, X, Cmd 01 |
| Paged view | roll key | CHG, roll, X, Cmd 01 |
| Selection pending | 'X' marked in a line | confirm (return month, end), Cmd 01 |

No persistent state changes: the module writes nothing.

## 8. Business Rules

Full list from `SGM609-Business-Rules-Wiki.md` (embedded in full):

### BR-001: No program-level authority check
The entry CLP (SGM609CL) contains no call to an authority program (no SGM580, no GETUSR). It only declares the month parameter (999999) and calls SGM609. Access is enforced by the calling menu and by IBM i object authority.
Source: SGM609CL (whole file).

### BR-002: Menu entry runs in "menu mode" with the sentinel month
SGM609CL always passes 999999 as the item month. A month other than 999999 tells the program it was started by a calling program, and the program raises a "caller mode" indicator that changes the display attributes of the select column (colours/underline) to distinguish the two modes.
Source: SGM609CL line 3; SGM609.RPG lines 33-35; SGM609FM.DSPF lines 15-18.

### BR-003: Caller mode positions the search at the passed month
When a specific item month (other than 999999 and non-zero) is passed, the search starts at that month. The 06/10/2006 change ("Allow user to call enquiry from menu and disable sel if only view record") introduced the caller-mode indicator; in the staged source the RPG selection test itself does not check the indicator, so the "X" selection is still processed (see BR-005) -- the staged evidence only proves the visual mode distinction, not a hard disable.
Source: SGM609.RPG lines 33-35, 90-93.

### BR-004: Default search month is the beginning of the list
The search-start month field is computed as system date / 100 after the system date variable is zeroed, i.e. the search starts at month 0 (the first record of the table). A change dated 13/06/2012 ("Get system YM as item YM") replaced the earlier logic that derived the start month from the actual system date (conversion of the header date via the date utility); in the current staged code the start month resolves to 0.
Source: SGM609.RPG lines 45-51 (dated 13062 changes; the DAT507 conversion of the header date is superseded).

### BR-005: Selection returns the item month to the caller
When the user marks a subfile line with "X" and confirms, the program copies the selected line's item month into its (output) month parameter and ends. The menu call discards the value; a calling program can use it as the chosen charge item month.
Source: SGM609.RPG lines 90-93.

### BR-006: Display of amount and date
Each line shows: item month (YYYYMM), day (2 digits), charge amount (dollar format, 7 digits with 2 decimals) and a 40-character remark. The "Date" in the header is the system date obtained with century (DATE10) and shown DDMMYYYY.
Source: SGM609FM.DSPF (SCRN2 fields); SGM609.RPG DATE10 call.

### BR-007: Screen page size is 14 lines
The subfile holds 15 records and displays 14 per page; CHG re-runs the search with the new "Start at Item Month", the roll key reads the next page, and Cmd 01 ends the program.
Source: SGM609FM.DSPF (SFLSIZ(0015) / SFLPAG(0014)); SGM609.RPG main loop.

### BR-008: Read-only access to the admin charge table
The module performs only keyed positioning and relative reads on the admin charge table; no write, update or delete exists in the staged source.
Source: SGM609.RPG (file specs IF E, SETLL, READ only).

## 9. User Stories

Full list from `SGM609-User-Stories.md` (embedded in full):

### US-001 | View the admin charge items
As a **school administration user**, I want to see the list of administrative charge items with their month, day, charge amount and remark, so that I can check the charge schedule at a glance.

Acceptance Criteria:
- Given I open the module from the menu, when the first screen appears, then it shows the system name, the system date and time, and a subfile with columns for month, day, amount (dollar formatted) and remark.
- Given the menu entry, when the list loads, then it starts at the first item month (the search field is defaulted to the beginning of the list).
- Given a line is displayed, when I read it, then the amount is shown in dollar format with two decimals.

### US-002 | Search from a specific item month
As a **school administration user**, I want to type a start item month (YYYYMM) and re-run the search, so that I can jump to a specific point in the charge list.

Acceptance Criteria:
- Given I enter a 6-digit month (for example 202612) in "Start at Item Month" and press the CHG key, when the screen re-displays, then the subfile lists charge items from that month forward.
- Given no item exists at or after the month I entered, when the search completes, then the subfile shows no lines (no error message is produced).

### US-003 | Page through the admin charge list
As a **school administration user**, I want to roll to the next page when the list is longer than one screen, so that I can review all items.

Acceptance Criteria:
- Given the list contains more than 14 lines, when I press the roll key, then the next 14 lines are displayed without changing the search month.
- Given the last page is displayed, when I press the roll key, then the screen stays on the last available lines.

### US-004 | Select an admin charge item month
As a **school administration user**, I want to mark one line with "X" and confirm, so that the chosen item month is returned as the result of the enquiry for my workflow.

Acceptance Criteria:
- Given the module was opened from the menu, when I mark a line with "X" and confirm, then the program returns that line's item month as its result and ends.
- Given I mark more than one line with "X", when I confirm, then the first marked line encountered in the subfile is the one returned.

### US-005 | Position the enquiry at a caller-specified month
As a **calling program** (batch or maintenance screen), I want to run the enquiry with a specific item month so that the user is positioned at that month, and I want the screen to show a different select-column appearance in that mode, so that view-only positioning is visually distinguishable from the free enquiry.

Acceptance Criteria:
- Given a caller passes an item month other than 999999 and non-zero, when the screen appears, then the list starts at that month and the select column is displayed with the caller-mode attributes.
- Given the menu entry (999999), when the screen appears, then the select column is displayed with the menu-mode attributes.
- Note: the staged source does not prove that selection is hard-disabled in caller mode; see Known Gaps in the Business Rules Wiki.

## 9A. Embedded ERD (Business View)

Full content of `SGM609-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Admin Charge Item | SGMACT | Item Month (key inferred from RPG SETLL on the month field) | Read-only subfile source; one line per charge item month |
| System Control | MENUCTL | Control key (record 1) | Supplies the system name for the header and command line |

### 9A.2 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADMIN_CHARGE_ITEM ||--o{ CHARGE_SELECTION : "chosen as"
    SYSTEM_CONTROL ||--|| APPLICATION_SCREEN : "labels"

    ADMIN_CHARGE_ITEM {
        int ItemMonth "YYYYMM item month"
        int ItemDay "Day of month"
        decimal ChargeAmount "Charge in dollars, 2 decimals"
        string Remark "Free text remark, 40 chars"
    }
    CHARGE_SELECTION {
        int SelectedItemMonth "Month returned to the caller"
    }
    SYSTEM_CONTROL {
        string SystemName "Name shown in header"
        string CenteredName "Name shown centered"
        string ShortName "Short system name"
    }
    APPLICATION_SCREEN {
        string ScreenLabel "Search For Admin. Charge"
    }
```

Note: CHARGE_SELECTION and APPLICATION_SCREEN are logical participants (the selection result and the screen itself), not database files.

### 9A.3 Entity Definitions

#### 9A.3.1 Admin Charge Item (SGMACT)

The physical file definition is not staged; the fields below are the business meaning of the fields used by the program and display file.

| Field | Type | Business meaning |
|---|---|---|
| Item Month (SACIYM) | 6-digit | Item month in YYYYMM form; the search key |
| Item Day (SACDAY) | 2-digit | Day of the month for the charge item |
| Charge Amount (SACACA) | 7-digit, 2 decimals | Charge amount in dollars |
| Remark (SACDSC) | 40-char | Free-text remark for the item |

Key: Item Month (the program SETLLs the file with the month field alone).

#### 9A.3.2 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40-char | System name |
| CTLCTR | 40-char | System name, centred (displayed in the header) |
| CTLSHT | 10-char | Short system name |
| CTLSCR | 78-char | Screen control text (displayed on the command line) |

### 9A.4 Relationship Descriptions

- **ADMIN_CHARGE_ITEM ||--o{ CHARGE_SELECTION ("chosen as")**: the user marks at most one item line with "X"; the item month of the chosen line is the output of the module. This is a transient relationship (no record is written).
- **SYSTEM_CONTROL ||--|| APPLICATION_SCREEN ("labels")**: record 1 of the system control file provides the header name and command-line text.

### 9A.5 Key Design Notes

- The admin charge table is a simple per-month schedule keyed by item month; the enquiry walks the table forward from the search month.
- Amounts are stored as packed decimal with 2 decimals and shown with a dollar edit code.
- The module is read-only: no create, update or delete of charge items exists in the staged source.
- MENUCTL is opened with update capability (UC) by convention but is only read here.

### 9A.6 Known Gaps and Migration Notes

- The SGMACT physical file definition is not staged; the field list is derived from the RPG/DSPF usage and the key is inferred from the SETLL.
- No file-level relationship exists between SGMACT and MENUCTL.
- Migration: SGMACT maps to a table keyed by item_month (YYYYMM) with a decimal amount and a text remark.

## 10. Validation Rules

| # | Rule | Source |
|---|---|---|
| V-1 | Month 999999 is the reserved "menu mode" sentinel; any other non-zero value is a literal start month and raises the caller-mode indicator. | SGM609.RPG lines 33-35 |
| V-2 | "Start at Item Month" is a 6-digit numeric entry (YYYYMM); no further format validation exists in the staged source. | SGM609FM.DSPF |
| V-3 | The select column accepts only the characters allowed by the CHECK(ER) attribute; other characters are overwritten when a page loads. | SGM609FM.DSPF; SGM609.RPG LDSFLE |

## 11. Business Objects

| Business object | Description |
|---|---|
| Admin Charge Item | One month's administrative charge: item month, day, amount, remark |
| Search Position | The item month position in the charge table the user is viewing |
| Selection | The item month the user chooses to return to the caller |

## 12. Database Analysis

### 12.1 SGMACT (Admin Charge Table)
- Access: keyed SETLL on the item month; relative READ ahead for paging.
- Read-only in this module.
- Definition not staged: field names/types used in this document are from the
  RPG/DSPF; the DDS is marked "Not found" in Appendix A.

### 12.2 MENUCTL (System Control)
- Access: CHAIN record 1, read, CLOSE.
- Opened with update capability (UC) but no writes occur.

### 12.3 ERD Diagram
See Figure 4 in Section 9A.2 (same diagram as `diagrams/fig4_erd.jpg`).

## 13. Data Flow

```
Menu (S562) --> SGM609CL: (month 999999)
SGM609CL --> SGM609: same parameter (month is also output)
DATE10 --> SGM609: system date with century (header)
MENUCTL --> SGM609: centred system name, command-line text
SGMACT --> SGM609: page of charge items (month, day, amount, remark)
SGM609 --> screen: subfile lines + header
SGM609 --> SGM609CL (back): selected item month (X selection)
```

## 14. User Interface Analysis

### 14.1 SCRN1 (subfile control screen)
- Header: system name (centred), "Date:" + system date (DDMMYYYY), "Time:",
  "Search For Admin. Charge" label.
- "Start at Item Month....:" + 6-digit month field (YYYYMM) -- the only input field.
- Column head row: "X  Month  Day     Amount  Remark".
- 14 subfile lines (SFLPAG 14).
- Keys: CHG (new search), roll (next page, when more lines), Cmd 01 = End.

### 14.2 SCRN2 (subfile record)
Per line: select character (X/E), item month (YYYYMM, 6 digits), day (2
digits), charge amount (dollar formatted, 7 digits 2 decimals), remark (40
chars). Select column attributes switch with the caller-mode indicator.

### 14.3 SCRN3 (command line screen)
- Control text from MENUCTL (CTLSCR).
- Prompts: "Cmd 01 = End", "Roll Keys to Page", "X - Select Code".

## 15. Reports

None. This module is an on-screen enquiry only; it produces no printed report
and no printer file. The display file has a PRINT keyword (standard) but no
print records are used by the program.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called program | Purpose | Where staged | Availability |
|---|---|---|---|
| SGM609 | Main enquiry program | this module's folder | Available |
| DATE10 | System date with century (header) | shared utility (CTLSRC) | Available (CTLSRC) |
| DAT507 | Date conversion (superseded in current code) | shared utility (CTLSRC) | Available (CTLSRC) -- not called in current path |

### 16.2 Display Files

| Display file | Record formats |
|---|---|
| SGM609FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (command line) |

## 17. Error Handling

- No ERR message table is defined in the display file.
- No error conditions are raised in the RPG; a search that matches nothing
  simply produces an empty subfile.
- Unexpected file errors are handled by default OPM behaviour; no explicit
  message handling exists in the staged source.

## 18. Security

- No SGM580 or GETUSR call exists in SGM609CL.
- Access control: calling menu + IBM i object authority (see BR-001).
- MENUCTL is opened UC but read-only in practice; SGMACT is input-only.
- No sensitive data beyond the charge schedule.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S562: Admin. Charge Generation Date Enq] --> CL[SGM609CL]
    CL --> P[SGM609]
    P --> D10[DATE10]
    P --> MC[MENUCTL CHAIN]
    P --> ACT[SGMACT SETLL and READ]
```

| Caller | Callee | Purpose |
|---|---|---|
| Menu (S562) | SGM609CL | Entry |
| SGM609CL | SGM609 | Main enquiry (month 999999) |
| SGM609 | DATE10 | System date with century |
| (any calling program) | SGM609 | Direct call with a specific item month |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SGM609CL] --> RPG[SGM609.RPG]
    RPG --> DSPF[SGM609FM display file]
    RPG --> ACT[SGMACT physical file]
    RPG --> MC[MENUCTL physical file]
    RPG --> UTIL[Date utility DATE10]
```

## 21. Logical Architecture

Classic OPM interactive enquiry: a thin CL wrapper, one fixed RPG program with
a subfile display, a shared parameter/schedule table keyed by item month, a
shared system-control file for screen labelling, and a shared date utility.
The program is fully read-only; the only output is the selected item month via
the call parameter.

## 22. Diagram Index

| Figure | Topic | Location in this doc |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Section 9A.2 |

## 23. Technical Observations

### 23.1 Code Complexity
Low. One 146-line RPG with two subroutines (NEWOPT, LDSFLE); a straightforward
SETLL/READ subfile loop.

### 23.2 Notable Patterns
- Sentinel month 999999 as "menu mode" flag; the complementary caller-mode
  indicator 61 drives display attributes only.
- LDSFLE uses a fixed page counter (DO SCRNSZ) rather than the relative-read
  unroll used in sibling modules; behaviour is equivalent.
- The program header ("Admin. Charge Table Search") differs from the menu name
  and the on-screen label ("Search For Admin. Charge").

### 23.3 Missing Documentation
- No DDS for SGMACT in staging (marked Not found).
- No menu definition staged, so the exact menu position of S562 cannot be
  verified from source.
- The intended "disable sel if only view record" (06/10/2006) is not provable
  in the staged RPG: only the display attributes change with indicator 61.

### 23.4 Commented-out / removed code
- SGM609.RPG lines 46-50: the DAT507 conversion of the header date into the
  search-start month is superseded by the 13/06/2012 change (zeroed system
  date variable; start month resolves to 0). The change note "Get system YM as
  item YM" no longer matches the code.
- No other commented-out blocks in the staged SGM609 files.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Purpose | Mark |
|---|---|---|
| SGMACT | Admin charge table | Not found (definition not staged; usage confirmed in RPG) |
| MENUCTL | System control / screen labelling | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Mark |
|---|---|---|
| SGM609 | Main program | Available |
| SGM609CL | CLP (this entry) | Available |
| DATE10 | System date with century | Available (CTLSRC) |
| DAT507 | Date conversion (superseded path) | Available (CTLSRC) |

### A.3 Display Files

| File | Mark |
|---|---|
| SGM609FM | Available |

### A.4 Printer Files
None.

### A.5 Summary
- Staged and read: 3 files (RPG, CLP, DSPF).
- Not found: SGMACT definition.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM609.RPG | 146 | 01_SOURCE_FILE\SGM609_Admin_Charge_Generation_Date_Enq\SGM609.RPG |
| SGM609CL.clp | 11 | 01_SOURCE_FILE\SGM609_Admin_Charge_Generation_Date_Enq\SGM609CL.clp |
| SGM609FM.DSPF | 85 | 01_SOURCE_FILE\SGM609_Admin_Charge_Generation_Date_Enq\SGM609FM.DSPF |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2, md-only generation for S562 from staged source |

## Appendix D: Program Call Matrix

### From SGM609CL.clp
| Call target | Purpose | Where staged |
|---|---|---|
| SGM609 | Main enquiry (month 999999) | This module's folder |

### From SGM609.RPG
| Call target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century (header) | CTLSRC |
