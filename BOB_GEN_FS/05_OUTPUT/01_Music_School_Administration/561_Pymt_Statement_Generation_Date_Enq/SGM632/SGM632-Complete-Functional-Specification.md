# SGM632 -- Pymt Statement Generation Date Enq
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
| SGM632.RPG | 179 | Main subfile enquiry program (shared by 3 entries) |
| SGM632CL.clp | 32 | CLP for this entry (S561): passes program key SPM649, month 999999 |
| SGM632C2.CLP | 32 | CLP for S537 entry: passes program key SEN500 (documented in S537) |
| SGM632C3.CLP | 22 | CLP for SMS entry: passes program key SST979 |
| SGM632FM.DSPF | 92 | Display file: SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (command line) |

All files are staged in `01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\`.

### 1.2 Scope

This specification covers the S561 menu entry (Pymt Statement Generation Date
Enq), i.e. SGM632 executed via SGM632CL with the payment statement program key
SPM649. The shared program SGM632 and its other two CLP entries are described to
the extent needed; the S537 (SEN500) entry is cross-referenced to its own
package. The module is read-only: it displays the generation-date lines of the
generation-date table (SGMPTB) scoped to the caller program, and returns a
selected generate month and day to its caller.

## 2. Program Overview

### 2.1 SGM632CL.clp (controller for S561)

- Written 16 Jun 2004 by Janice Tay; change 02/05/2017 (TAYLH) "Change item YM
  to 999999 - for Enq only".
- Declares: &PBPGM = 'SPM649', &PBIYM = 999999, &PBDAY (zero by default).
- A date-utility chain (GETDAT, DATCHG, DAT505, DAT507, CHGVAR computing the
  current YM into &PBIYM) is fully commented out -- superseded by the fixed
  999999 value.
- CALL PGM(SGM632) PARM(&PBPGM &PBIYM &PBDAY); then ENDPGM.
- No authority check (no SGM580, no GETUSR).

### 2.2 SGM632.RPG (main program)

- Created 29/09/2003 by Janice Tay. Changes: 02/05/2017 "Add Send SMS reminder
  for payment due date" (added the third caller/title); 12/04/2024 "Default sys
  month for month" (default search month changed to 0).
- Entry parameters: program ID (8), month key (6-digit), day (2-digit, output).
- Opens the generation-date table (SGMPTB) in keyed input mode and the system
  control file (MENUCTL).
- Subroutines: NEWOPT (position file and load first page), LDSFLE (load one
  page of the subfile).
- Calls DAT508 (system date with century for the header) and DAT507 (YMD to DMY
  date conversion per subfile line).
- Title logic: blank by default; 'SPM649' gives title 01, 'SEN500' gives title
  02; the 'SST979' title-03 branch is commented out.
- Selection logic: in menu mode only (month key 999999), a line marked 'X'
  returns its month and day into the output parameters and ends the program.

### 2.3 SGM632FM.DSPF (display file)

- SCRN1: subfile control (SFLSIZ 15, SFLPAG 14), change key = CHG, roll key
  active when there are more lines, header shows system name (CTLCTR), Date and
  Time, "Start at Generate Month:" with a 6-digit month entry (YYYYMM), and the
  column head "Month Day Remark - Date By-"; a "X" indicator in row 7 when
  selection is enabled.
- SCRN2: subfile record: select character (CHECK ER), month (6, yellow), day
  (2), remark (40, green), formatted date (8, blue, DMY), updated-by (5, pink).
- SCRN3: command line with the control-line text (CTLSCR) and prompts "Cmd 01 =
  End", "Roll Keys to Page", and "X - Select Code".

### 2.4 SGM632C2.CLP / SGM632C3.CLP (other shared entries)

- SGM632C2: same shape as SGM632CL but &PBPGM = 'SEN500' (S537 entry).
- SGM632C3: &PBPGM = 'SST979', no commented date chain (written 02/05/2017).
- Behaviour of the S537 entry is documented in the S537 package; not duplicated
  here.

## 3. Functional Specification

### 3.1 Start (from menu S561)
The CLP runs SGM632 with program key SPM649, month 999999 and day 0. The
program reads the current system date with century for the header, sets the
search-start month to 0 (menu mode), enables selection, fetches the system name
from MENUCTL, and sets the header title to "Statement Generation Date Enquiry".

### 3.2 Main screen
The subfile lists the generation-date lines of SPM649 starting at the search
month. Each line shows: select marker, generate month (YYYYMM), day, remark,
last update date (DDMMYYYY) and updated-by user number. The header shows the
system name, system date and time; the "X" marker appears in row 7 when
selection is enabled.

### 3.3 Search (CHG key)
Changing the "Start at Generate Month" field and pressing CHG re-positions the
file at (SPM649, new month) and reloads the first page.

### 3.4 Paging (roll key)
The roll key reads the next page (14 lines) from the file position.

### 3.5 Selection (X)
In menu mode, marking a line 'X' and confirming returns that line's month and
day to the caller (output parameters) and ends the program. In caller mode
(specific month passed, selection disabled) the 'X' is ignored.

### 3.6 Exit (Cmd 01)
Cmd 01 ends the program normally.

## 4. Logical Application Structure

```
SGM632CL (CL, S561 entry)
  +-- SGM632 (RPG, main)
       |   +-- DAT508  (system date with century)
       |   +-- DAT507  (date conversion YMD to DMY)
       |   +-- MENUCTL (CHAIN: system name)
       |   +-- SGMPTB  (SETLL/READ: generation dates)
       +-- subroutines: NEWOPT, LDSFLE
SGM632C2 (CL, S537 entry) -- same SGM632 (see S537 package)
SGM632C3 (CL, SMS entry)  -- same SGM632
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SGM632CL builds the three parameters (program key SPM649, month 999999, day
   0) and calls SGM632.
2. SGM632 fetches the system date with century (DAT508) for the header.
3. The month key 999999 is detected as menu mode: the search-start month is set
   to 0 and the menu-mode (select-enabled) indicator is on. For any other
   non-zero month key, the search starts at that month and selection is off.
4. MENUCTL is chained (record 1) for the system name, then closed.
5. The title is chosen by caller: SPM649 gives the payment statement title.
6. NEWOPT positions SGMPTB at (SPM649, 0) and LDSFLE loads up to 14 lines,
   converting each update date from YYYYMMDD to DDMMYYYY for display.
7. The user may: press CHG (new search month, restart), press roll (next page),
   mark a line 'X' (menu mode: return month and day, end), or press Cmd 01
   (end).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Pymt Statement Generation Date Enq S561] --> B[SGM632CL: program ID SPM649, month key 999999, day 0]
    B --> C[SGM632: fetch system date with century]
    C --> D[Menu mode: default month 0, select enabled]
    D --> E[Fetch system title from MENUCTL]
    E --> F[Title: Statement Generation Date Enquiry]
    F --> G[Search SGMPTB for SPM649 from month 0]
    G --> H[Load page of 14 lines, dates to day-month-year]
    H --> I{User action}
    I -- CHG: new month --> G
    I -- Roll key --> J[Load next page]
    J --> I
    I -- X selected, menu mode --> K[Return selected month and day]
    K --> L[End]
    I -- Cmd 01 --> L
```

## 6. Decision Logic

| # | Decision | Outcome | Source |
|---|---|---|---|
| D-1 | Month key = 999999 (menu mode)? | Yes: search month 0, selection enabled. No (and non-zero): search at passed month, selection disabled. | SGM632.RPG lines 47-53 |
| D-2 | Caller = 'SPM649'? | Yes: title "Statement Generation Date Enquiry". | SGM632.RPG line 62 |
| D-3 | Caller = 'SEN500'? | Yes: title "Enrolment Generation Date Enquiry" (S537). | SGM632.RPG line 66 |
| D-4 | Caller = 'SST979'? | Branch commented out: title stays blank for that entry. | SGM632.RPG lines 69-70 (commented) |
| D-5 | CHG key? | Re-run NEWOPT (new search month). | SGM632.RPG line 86 |
| D-6 | Roll key (more lines exist)? | Load next page via LDSFLE. | SGM632.RPG line 94 |
| D-7 | Subfile empty? | Skip selection processing, re-display. | SGM632.RPG line 102 |
| D-8 | Line marked 'X' and menu mode? | Return month and day, end. Otherwise ignore / clear the mark. | SGM632.RPG lines 110-115 |
| D-9 | Cmd 01? | End program. | SGM632.RPG line 79 |

## 7. State Transitions

The module has a single screen with transient states:

| State | Entry | Exit events |
|---|---|---|
| Idle / first page | NEWOPT after start or CHG | CHG, roll, X, Cmd 01 |
| Paged view | roll key | CHG, roll, X, Cmd 01 |
| Selection pending | 'X' marked in a line | confirm (return and end in menu mode), Cmd 01 |

No persistent state changes: the module writes nothing.

## 8. Business Rules

Full list from `SGM632-Business-Rules-Wiki.md` (embedded in full):

### BR-001: No program-level authority check
The entry CLP (SGM632CL) contains no call to an authority program (no SGM580, no GETUSR). Access to the module is enforced by the calling menu and by IBM i object authority.
Source: SGM632CL (no CALL to SGM580/GETUSR; only CALL PGM(SGM632)).

### BR-002: Menu entry always runs in enquiry (selectable) mode
SGM632CL always passes the month key 999999 to SGM632 (the day parameter is passed as zero). A month key of 999999 tells the program it was started from a menu: the search starts at the beginning of the list and the "X" select function is enabled. The older CLP logic that computed the current system month from the date utility chain (GETDAT/DATCHG/DAT505/DAT507) is present but fully commented out, replaced by the fixed 999999 value (change dated 02/05/2017, "for Enq only").
Source: SGM632CL lines 11-13 and 23-30; SGM632.RPG lines 47-53.

### BR-003: The list is scoped to the payment statement program
The search key is the two-part key of the generation-date table: the program ID (passed by the caller, SPM649 for this entry) and the generate month. Only generation-date records belonging to that program are ever displayed; the S537 entry (SEN500) and the SMS entry (SST979) see their own records.
Source: SGM632.RPG NEWOPT (KLIST of program ID and month; SETLL on SGMPTB).

### BR-004: Default search month is the beginning of the list
When started from the menu (month key 999999), the "Start at Generate Month" search field is defaulted to 0 (i.e. the first month for the program), not to the current system month. A change dated 12/04/2024 replaced the previous logic that derived the default month from the system date; the screen date (with century) is still fetched and displayed in the header.
Source: SGM632.RPG lines 36-50 (dated 12/04/2024 changes; system-date conversion block superseded).

### BR-005: Selection returns the generate month and day to the caller
When the user marks a subfile line with "X" and confirms (in menu mode only), the program copies the selected line's generate month and day into its output parameters and ends. The calling program can therefore use the user's choice as the generation month/day for its run.
Source: SGM632.RPG lines 110-115.

### BR-006: Selection is disabled when a specific month was passed in
If SGM632 is called with a month key other than 0 or 999999 (a calling program positions the enquiry at a particular month), the menu-mode indicator is off and the "X" selection is ignored -- the screen behaves as view-only and the search starts at the passed-in month.
Source: SGM632.RPG lines 47-53 and line 111.

### BR-007: The screen title depends on which caller started the program
The title area is blank by default, then: caller SPM649 (this entry) shows "Statement Generation Date Enquiry"; caller SEN500 (S537 entry) shows "Enrolment Generation Date Enquiry"; the branch for caller SST979 (which would show "Payment Due Dt SMS Reminder Send Dt Enq") is commented out, so that entry displays a blank title.
Source: SGM632.RPG lines 61-71 and the title table at the end of the file.

### BR-008: Dates are stored year-month-day and shown day-month-year
The generate-date field on the subfile is stored as a numeric year-month-day value and converted to day-month-year display format by DAT507.
Source: SGM632.RPG LDSFLE subroutine.

### BR-009: Screen page size is 14 lines
The subfile holds 15 records but displays 14 per page; the roll key reads the next page, the CHG key re-runs the search, and Cmd 01 ends the program.
Source: SGM632FM.DSPF (SFLSIZ(0015) / SFLPAG(0014)); SGM632.RPG main loop.

### BR-010: The three caller entries share one program and one screen definition
SGM632, SGM632CL, SGM632C2, SGM632C3 and the display file are one shared set. Any change affects all three menu entries. S561 is the SPM649 caller; S537 is the SEN500 caller.
Source: SGM632CL / SGM632C2 / SGM632C3.

## 9. User Stories

Full list from `SGM632-User-Stories.md` (embedded in full):

### US-001 | View the payment statement generation dates
As a **school administration user**, I want to see the list of monthly payment-statement generation dates (generate month, day and remark) maintained for the payment statement program, so that I know which months have a scheduled generation date and on what day it runs.

Acceptance Criteria:
- Given I open the module from the menu, when the first screen appears, then it shows the system name, the system date and time, and a subfile of generation date lines with columns for month, day, remark, date and updated-by.
- Given the menu entry, when the list loads, then it is scoped to the payment statement program only (no enrolment or SMS records appear).
- Given the list loads from the menu, when the search field is not changed, then the list starts at the first month (the search field is defaulted to 0).

### US-002 | Search from a specific generate month
As a **school administration user**, I want to type a start month (YYYYMM) and re-run the search, so that I can jump to a specific point in the generation-date list.

Acceptance Criteria:
- Given I enter a 6-digit month (for example 202612) in "Start at Generate Month" and press the CHG key, when the screen re-displays, then the subfile lists generation dates from that month forward.
- Given no record exists at or after the month I entered, when the search completes, then the subfile shows no lines (no error message is produced).

### US-003 | Page through the generation date list
As a **school administration user**, I want to roll to the next page when the list is longer than one screen, so that I can review all months.

Acceptance Criteria:
- Given the list contains more than 14 lines, when I press the roll key, then the next 14 lines are displayed without changing the search month.
- Given the last page is displayed, when I press the roll key, then the screen stays on the last available lines.

### US-004 | Select a generate month and day
As a **school administration user**, I want to mark one line with "X" and confirm, so that the chosen generate month and day are returned to the calling process for its run.

Acceptance Criteria:
- Given the module was opened from the menu, when I mark a line with "X" and confirm, then the program returns that line's generate month and day as its result and ends.
- Given a line is marked "X" while the module was opened with a specific month by a caller program (not from the menu), when I confirm, then the selection is ignored and the screen simply re-displays (view-only mode).

### US-005 | See the correct screen title per entry
As a **user**, I want the header to identify which enquiry I am in, so that I am not confused between the payment statement, enrolment and SMS reminder entries that share this screen.

Acceptance Criteria:
- Given I entered via S561 (payment statement), when the screen appears, then the header title reads "Statement Generation Date Enquiry".
- Given the S537 entry (enrolment, documented separately), when the screen appears, then the header title reads "Enrolment Generation Date Enquiry".
- Given the SMS reminder entry (SST979 caller), when the screen appears, then the title area is blank because the title branch for that caller is commented out in the current source.

### US-006 | Use the module without a program-level authority prompt
As a **school administration user**, I want to open the module from my menu without an additional authority prompt, so that my workflow is uninterrupted; access is controlled by which menus my user profile is allowed to use.

Acceptance Criteria:
- Given my user profile includes the S561 menu, when I select it, then the enquiry opens without an SGM580/GETUSR authority call (none exists in the CLP).
- Given my user profile does not include the S561 menu, when I attempt to reach it, then the menu system (and IBM i object authority) prevents entry.

## 9A. Embedded ERD (Business View)

Full content of `SGM632-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Payment Statement Generation Date | SGMPTB | Program ID + Generate Month (two-part key inferred from RPG KLIST) | Read-only subfile source; one line per program and generate month |
| System Control | MENUCTL | Control key (record 1) | Supplies the system name for the header and command line |

### 9A.2 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PROGRAM_SCOPE ||--o{ PAYMENT_STATEMENT_GEN_DATE : "owns"
    SYSTEM_CONTROL ||--|| APPLICATION_SCREEN : "labels"

    PROGRAM_SCOPE {
        string ProgramId "Record key, SPM632 entry uses SPM649"
    }
    PAYMENT_STATEMENT_GEN_DATE {
        string ProgramId "Program the dates belong to"
        int GenerateMonth "YYYYMM"
        int GenerateDay "Day of month for generation"
        string Remark "Free text remark"
        int UpdateDate "Last update date, stored YMD"
        int UpdatedBy "User number of last update"
    }
    SYSTEM_CONTROL {
        string SystemName "Name shown in header"
        string CenteredName "Name shown centered"
        string ShortName "Short system name"
    }
    APPLICATION_SCREEN {
        string ScreenTitle "Depends on caller program id"
    }
```

Note: PROGRAM_SCOPE and APPLICATION_SCREEN are logical participants (the caller program ID and the screen itself), not database files.

### 9A.3 Entity Definitions

#### 9A.3.1 Payment Statement Generation Date (SGMPTB)

The physical file definition is not staged; the fields below are the business meaning of the fields used by the program and display file.

| Field | Type | Business meaning |
|---|---|---|
| Program ID (SPBPGM key part, e.g. XPBPGM) | 8-char | Identifies which program the generation dates belong to (SPM649 for this entry) |
| Generate Month (SPBIYM) | 6-digit | Generate month in YYYYMM form |
| Generate Day (SPBDAY) | 2-digit | Day of the month on which generation runs |
| Remark (SPBDSC) | 40-char | Free-text remark for the month |
| Update Date (SPBUDT, shown as VPBUDT) | 8-digit | Date the line was last updated (stored YYYYMMDD, shown DDMMYYYY) |
| Updated By (SPBUID) | 5-digit | User number who last updated the line |

Key: Program ID + Generate Month (two-part key list of program ID and month used for SETLL).

#### 9A.3.2 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40-char | System name |
| CTLCTR | 40-char | System name, centred (displayed in the header) |
| CTLSHT | 10-char | Short system name |
| CTLSCR | 78-char | Screen control text (displayed on the command line) |

### 9A.4 Relationship Descriptions

- **PROGRAM_SCOPE ||--o{ PAYMENT_STATEMENT_GEN_DATE ("owns")**: each caller program (SPM649 for this entry, SEN500 for S537, SST979 for the SMS entry) has zero or more generation-date lines, one per generate month. The module never displays lines belonging to another program.
- **SYSTEM_CONTROL ||--|| APPLICATION_SCREEN ("labels")**: record 1 of the system control file provides the header name and command-line text for every screen, including this one.

### 9A.5 Key Design Notes

- The generation-date table is shared across at least three batch processes (payment statements, enrolment generation, SMS due-date reminders) and is scoped by a program-ID key field.
- Dates are stored as numeric YYYYMMDD and converted for display; the month key is YYYYMM.
- The module is read-only: no create, update or delete of generation dates exists in the staged source.
- MENUCTL is opened with update capability (UC) by convention but is only read here.

### 9A.6 Known Gaps and Migration Notes

- The SGMPTB physical file definition is not staged; the field list is derived from the RPG/DSPF usage and the key is inferred from the KLIST.
- No file-level relationship exists between SGMPTB and MENUCTL.
- Migration: SGMPTB maps to a table keyed by (program_id, generate_month) with the date fields converted to native date types.

## 10. Validation Rules

| # | Rule | Source |
|---|---|---|
| V-1 | Month key 999999 = reserved "menu enquiry mode" sentinel; any other non-zero value is a literal start month and disables selection. | SGM632.RPG lines 47-53 |
| V-2 | "Start at Generate Month" is a 6-digit numeric entry (YYYYMM); no additional format validation exists in the staged source. | SGM632FM.DSPF |
| V-3 | The select column accepts only the characters allowed by the CHECK(ER) attribute; other characters are cleared on confirm. | SGM632FM.DSPF; SGM632.RPG selection loop |

## 11. Business Objects

| Business object | Description |
|---|---|
| Generation Date Line | One month's generation parameters for one program: month, day, remark, audit date/user |
| Search Position | The (program ID, month) position in the generation-date table the user is viewing |
| Selection | The (month, day) pair the user chooses to return to the caller |

## 12. Database Analysis

### 12.1 SGMPTB (Payment Statement Generation Date table)
- Access: keyed SETLL on (program ID, month); relative READ ahead for paging.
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
Menu (S561) --> SGM632CL: (program key SPM649, month 999999, day 0)
SGM632CL --> SGM632: same parameters (day is output)
DAT508 --> SGM632: system date with century (header)
MENUCTL --> SGM632: centred system name, command-line text
SGMPTB --> SGM632: page of generation-date lines (month, day, remark, update date/user)
DAT507 --> SGM632: DDMMYYYY formatted update date per line
SGM632 --> screen: subfile lines + header
SGM632 --> SGM632CL (back): selected month and day (menu mode, X selection)
```

## 14. User Interface Analysis

### 14.1 SCRN1 (subfile control screen)
- Header: system name (centred), "Date:" + system date (DDMMYYYY), "Time:".
- "Start at Generate Month:" + 6-digit month field (YYYYMM) -- the only input field.
- Column head row: "X  Month   Day       Remark         - Date       By-" (the X cell shows only when selection is enabled).
- 14 subfile lines (SFLPAG 14).
- Keys: CHG (new search), roll (next page, when more lines), Cmd 01 = End.

### 14.2 SCRN2 (subfile record)
Per line: select character (X/E), generate month (YYYYMM, 6 digits), day (2
digits), remark (40 chars), last update date (DDMMYYYY), updated-by user number (5 digits).

### 14.3 SCRN3 (command line screen)
- Control text from MENUCTL (CTLSCR).
- Prompts: "Cmd 01 = End", "Roll Keys to Page", "X - Select Code" (X prompt shown only when selection is enabled).

## 15. Reports

None. This module is an on-screen enquiry only; it produces no printed report
and no printer file. The display file has a PRINT keyword (standard) but no
print records are used by the program.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called program | Purpose | Where staged | Availability |
|---|---|---|---|
| SGM632 | Main enquiry program | this module's folder | Available |
| DAT508 | System date with century | shared utility (CTLSRC) | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY) | shared utility (CTLSRC) | Available (CTLSRC) |
| GETDAT / DATCHG / DAT505 | (commented out in SGM632CL) | shared utilities | Available (CTLSRC) -- not called |
| SPM649 | Referenced by name as record key only; not called | -- | Not found (name reference only) |
| SEN500 | Referenced by name (S537 entry) only | -- | Not found (name reference only) |
| SST979 | Referenced by name (SMS entry) only | -- | Not found (name reference only) |

### 16.2 Display Files

| Display file | Record formats |
|---|---|
| SGM632FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (command line) |

## 17. Error Handling

- No ERR message table is defined in the display file.
- No error conditions are raised in the RPG; a search that matches nothing simply
  produces an empty subfile.
- Unexpected file errors are handled by default OPM behaviour (unrecoverable
  error message to the user); no explicit message handling exists in the staged
  source.

## 18. Security

- No SGM580 or GETUSR call exists in SGM632CL (or in the shared CLPs).
- Access control: calling menu + IBM i object authority (see BR-001).
- MENUCTL is opened UC but read-only in practice; SGMPTB is input-only.
- No sensitive data beyond per-month batch scheduling data and update audit
  user numbers.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S561: Pymt Statement Generation Date Enq] --> CL[SGM632CL]
    CL --> P[SGM632]
    P --> D8[DAT508]
    P --> D7[DAT507]
    P --> MC[MENUCTL CHAIN]
    P --> PTB[SGMPTB SETLL and READ]
    CL2[SGM632C2, S537 entry] --> P
    CL3[SGM632C3, SMS entry] --> P
```

| Caller | Callee | Purpose |
|---|---|---|
| Menu (S561) | SGM632CL | Entry |
| SGM632CL | SGM632 | Main enquiry (SPM649 key, month 999999) |
| SGM632 | DAT508 | System date with century |
| SGM632 | DAT507 | Date conversion |
| SGM632C2 | SGM632 | S537 entry (SEN500 key) -- see S537 package |
| SGM632C3 | SGM632 | SMS entry (SST979 key) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SGM632CL / SGM632C2 / SGM632C3] --> RPG[SGM632.RPG]
    RPG --> DSPF[SGM632FM display file]
    RPG --> PTB[SGMPTB physical file]
    RPG --> MC[MENUCTL physical file]
    RPG --> UTIL[Date utilities DAT508 / DAT507]
```

## 21. Logical Architecture

Classic OPM interactive enquiry: a thin CL wrapper per menu entry, one fixed
RPG program with a subfile display, shared parameter table keyed by program ID,
shared system-control file for screen labelling, and shared date utilities. The
program is fully read-only; the only output is the selected month/day pair via
call parameters.

## 22. Diagram Index

| Figure | Topic | Location in this doc |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Section 9A.2 |

## 23. Technical Observations

### 23.1 Code Complexity
Low. One 179-line RPG with two subroutines (NEWOPT, LDSFLE); a straightforward
SETLL/READ subfile loop with no nested file logic.

### 23.2 Notable Patterns
- Three near-identical CLPs differ only in the 8-character program key and the
  header comment -- a menu-per-key pattern shared by the S537/S561 family.
- Sentinel month 999999 doubles as "menu mode" flag and drives both the search
  default and the select-enable indicator.
- The title is chosen by comparing the caller program ID against a 3-entry
  string table (TTL,1 / TTL,2 / TTL,3).

### 23.3 Missing Documentation
- No DDS for SGMPTB in staging (marked Not found).
- No menu definition (MENUCTL records) staged, so the exact menu position of
  S561 cannot be verified from source.

### 23.4 Commented-out / removed code
- SGM632CL: the entire date-utility chain (GETDAT, DATCHG, DAT505, DAT507,
  CHGVAR) is commented out (change 02/05/2017, "Change item YM to 999999 - for
  Enq only"); the CLP now hard-codes 999999.
- SGM632.RPG: the system-month derivation (Z-ADD of system month, DAT507
  conversion) is superseded by the 12/04/2024 change (default month 0).
- SGM632.RPG: the 'SST979' title branch (MOVEL TTL,3) is commented out, leaving
  the SMS entry with a blank header title; the 'ELSE' comment near the title
  chain is also commented.
- SGM632.RPG: a SCRNSZ = 14 constant is commented out (14 is set by the DSPF
  page size).
- SGM632C3: no commented code; the simplest of the three CLPs.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Purpose | Mark |
|---|---|---|
| SGMPTB | Generation-date table (scoped by program ID) | Not found (definition not staged; usage confirmed in RPG) |
| MENUCTL | System control / screen labelling | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Mark |
|---|---|---|
| SGM632 | Main program | Available |
| SGM632CL | CLP (this entry) | Available |
| SGM632C2 | CLP (S537 entry) | Available |
| SGM632C3 | CLP (SMS entry) | Available |
| DAT508 | System date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| GETDAT | Date fetch (commented out in CLP) | Available (CTLSRC) |
| DATCHG | Date format change (commented out) | Available (CTLSRC) |
| DAT505 | Date conversion (commented out) | Available (CTLSRC) |
| SPM649 | Payment statement generation (name reference only) | Not found |
| SEN500 | Enrolment generation (name reference only) | Not found |
| SST979 | SMS reminder (name reference only) | Not found |

### A.3 Display Files

| File | Mark |
|---|---|
| SGM632FM | Available |

### A.4 Printer Files
None.

### A.5 Summary
- Staged and read: 5 files (RPG, 3 CLPs, DSPF).
- Not found: SGMPTB definition; SPM649, SEN500, SST979 (name references only).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM632.RPG | 179 | 01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\SGM632.RPG |
| SGM632CL.clp | 32 | 01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\SGM632CL.clp |
| SGM632C2.CLP | 32 | 01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\SGM632C2.CLP |
| SGM632C3.CLP | 22 | 01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\SGM632C3.CLP |
| SGM632FM.DSPF | 92 | 01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\SGM632FM.DSPF |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2, md-only generation for S561 from staged source |

## Appendix D: Program Call Matrix

### From SGM632CL.clp
| Call target | Purpose | Where staged |
|---|---|---|
| SGM632 | Main enquiry (SPM649, 999999, 0) | This module's folder |
| GETDAT (commented) | Date fetch (superseded) | CTLSRC |
| DATCHG (commented) | Date format change (superseded) | CTLSRC |
| DAT505 (commented) | Date conversion (superseded) | CTLSRC |
| DAT507 (commented) | Date conversion (superseded) | CTLSRC |

### From SGM632.RPG
| Call target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date with century (header) | CTLSRC |
| DAT507 | YMD to DMY per subfile line | CTLSRC |
