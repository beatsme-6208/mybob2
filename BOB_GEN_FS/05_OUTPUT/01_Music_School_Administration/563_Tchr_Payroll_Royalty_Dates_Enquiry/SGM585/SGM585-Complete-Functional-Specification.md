# SGM585 -- Tchr Payroll/Royalty Dates Enquiry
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
| SGM585.RPG | 147 | Main subfile enquiry program |
| SGM585CL.CLP | 43 | CLP for S562: SGM580 authority check, date chain, call with current YM |
| SGM585FM.DSPF | 86 | Display file: SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (command line) |

All files are staged in `01_SOURCE_FILE\SGM585_Teacher_Payroll_Royalty_Dates_Enquiry\`.
The SGMTRD physical file definition is staged in `01_SOURCE_FILE\_SUBPROGRAMS\`.

### 1.2 Scope

This specification covers the S563 menu entry (Tchr Payroll/Royalty Dates
Enquiry): SGM585 executed via SGM585CL. The module is read-only: it lists the
teacher payroll/royalty processing date schedule (SGMTRD) from a search month,
resolves each line's updated-by user to a name, and ends on Cmd 01 or an "X"
selection (which returns nothing).

## 2. Program Overview

### 2.1 SGM585CL.CLP (controller for S563)

- Retrieves the signed-on user (RTVUSRPRF).
- Calls SGM580 with user group SCH, minimum level 1, program ID 'SGM585'; on a
  non-OK cancel code the CLP jumps to END.
- Computes the current date: GETDAT (6-digit DMY), DATCHG (DMY to DMY with
  century), DAT505 (to 8-digit), DAT507 (to YYYYMMDD), then YRMTH = date / 100
  (current YYYYMM).
- CALL PGM(SGM585) PARM(&YRMTH &TPDTE &RYDTE) with TPDTE = 0, RYDTE = 0.

### 2.2 SGM585.RPG (main program)

- Header: created/modified by Tee Chong Hong (13/07/2005); change 12/06/12
  (TAYLH) "By CLP, pass in Yr/Mth". Header note "Search E-Commerce Course Unit
  Records" is stale (see Technical Observations).
- Entry parameters: processing month (from CLP current YM), payroll day and
  royalty day (both 0 from the CLP; they double as subfile display fields).
- Opens SGMTRD in keyed input mode, SCHUSR and MENUCTL.
- Sets the search month (INCDE) to the passed month (12/06/2012 change;
  previously defaulted to 0 in-program), page size 15.
- Chains MENUCTL for the system name; DATE10 returns the header date with
  century.
- Subroutines: NEWOPT (SETLL SGMTRD by month, load first page), LDSFLE (load
  one page; per line: description to display field, DAT507 update date YMD to
  DMY, CHAIN SCHUSR by updated-by user number to show the user name or blank).
- Main loop: Cmd 01 ends; CHG re-searches; roll pages; a line marked 'X' ends
  the program (no output).

### 2.3 SGM585FM.DSPF (display file)

- SCRN1: subfile control (SFLSIZ 16, SFLPAG 15), change key = CHG, roll key
  active when there are more lines, header shows system name (CTLCTR), Date and
  Time, "Search Payroll/Royalty Processing - Dates" label, "Start at Yr/Mth.."
  6-digit month entry, and column heads "X Yr/mth Day Day Description / Date By".
- SCRN2: subfile record: select character (CHECK ER), processing month (6,
  green), payroll day (2, red), royalty day (2, yellow), description (28),
  update date (8, DDMMYYYY), updated-by user name (20, green).
- SCRN3: command line with the control-line text (CTLSCR) and prompts "Cmd 01 =
  Return", "Select with an 'X'", "Roll Keys to Page".

## 3. Functional Specification

### 3.1 Start (from menu S563)
The CLP runs the SGM580 authority check (SCH / level 1 / SGM585). On OK it
computes the current YYYYMM and calls SGM585. The program sets the search month
to the passed value, fetches the system name (MENUCTL) and header date
(DATE10), positions SGMTRD at that month, and displays the first page.

### 3.2 Main screen
The subfile lists schedule lines from the search month. Each line shows:
select marker, processing month (YYYYMM), payroll processing day, royalty
processing day, description, last update date (DDMMYYYY) and the updated-by
user name. The header shows the system name, date and time.

### 3.3 Search (CHG key)
Changing "Start at Yr/Mth" and pressing CHG re-positions SGMTRD and reloads the
first page.

### 3.4 Paging (roll key)
The roll key reads the next page (15 lines) from the file position.

### 3.5 Selection (X)
Marking a line 'X' and confirming ends the program. No value is returned; the
module is view-only.

### 3.6 Exit (Cmd 01)
Cmd 01 ends the program normally.

## 4. Logical Application Structure

```
SGM585CL (CL, S563 entry)
  +-- SGM580   (school user authority check)
  +-- GETDAT / DATCHG / DAT505 / DAT507  (current date chain)
  +-- SGM585 (RPG, main)
       |   +-- DATE10  (system date with century)
       |   +-- DAT507  (update date YMD to DMY)
       |   +-- MENUCTL (CHAIN: system name)
       |   +-- SGMTRD  (SETLL/READ: date schedule)
       |   +-- SCHUSR  (CHAIN per line: updated-by name)
       +-- subroutines: NEWOPT, LDSFLE
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu runs SGM585CL.
2. SGM585CL retrieves the signed-on user and calls SGM580 (SCH, level 1,
   SGM585); a non-OK result ends the CLP.
3. The CLP computes the current YYYYMM via GETDAT/DATCHG/DAT505/DAT507 and
   calls SGM585 with it (payroll day 0, royalty day 0).
4. SGM585 sets the search month to the passed value, page size 15, chains
   MENUCTL for the system name, and fetches the header date (DATE10).
5. NEWOPT positions SGMTRD at the search month; LDSFLE loads up to 15 lines:
   per line it formats the update date (DAT507 YMD to DMY) and chains SCHUSR by
   the updated-by user number to obtain the user name (blank if not found).
6. The user may: press CHG (new month, restart), press roll (next page), mark a
   line 'X' (end), or press Cmd 01 (end).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Tchr Payroll/Royalty Dates Enquiry S563] --> B[SGM585CL: SGM580 authority check, SCH level 1]
    B --> C{Authority OK}
    C -- No --> Z[End, no enquiry]
    C -- Yes --> D[Compute current system month via date chain]
    D --> E[SGM585: search start = current month]
    E --> F[Fetch system name from MENUCTL, date from DATE10]
    F --> G[Search date schedule from current month]
    G --> H[Load page of 15 lines, resolve updated-by name via SCHUSR]
    H --> I{User action}
    I -- CHG: new Yr/Mth --> G
    I -- Roll key --> J[Load next page]
    J --> I
    I -- X on a line then confirm --> K[End, no return value]
    I -- Cmd 01 --> K
```

## 6. Decision Logic

| # | Decision | Outcome | Source |
|---|---|---|---|
| D-1 | SGM580 returned OK? | No: CLP ends. Yes: continue. | SGM585CL lines 26-28 |
| D-2 | CHG key? | Re-run NEWOPT (new search month). | SGM585.RPG line 54 |
| D-3 | Roll key (more lines exist)? | Load next page via LDSFLE. | SGM585.RPG line 62 |
| D-4 | Subfile empty? | Skip selection processing, re-display. | SGM585.RPG line 70 |
| D-5 | Line marked 'X'? | End the program (no output). | SGM585.RPG lines 79-81 |
| D-6 | CHAIN SCHUSR found for updated-by number? | Yes: show user name. No: show blank. | SGM585.RPG LDSFLE |
| D-7 | Cmd 01? | End program. | SGM585.RPG line 47 |

## 7. State Transitions

| State | Entry | Exit events |
|---|---|---|
| Idle / first page | NEWOPT after start or CHG | CHG, roll, X, Cmd 01 |
| Paged view | roll key | CHG, roll, X, Cmd 01 |
| Selection pending | 'X' marked in a line | confirm (end), Cmd 01 |

No persistent state changes: the module writes nothing.

## 8. Business Rules

Full list from `SGM585-Business-Rules-Wiki.md` (embedded in full):

### BR-001: School user authority check at entry
The CLP retrieves the signed-on user profile and calls the school user authority program (SGM580) with user group SCH, minimum level 1, program ID SGM585. If the check does not return OK, the CLP ends immediately and the enquiry does not run.
Source: SGM585CL lines 25-28.

### BR-002: Search starts at the current system month
Before calling the program, the CLP computes the current date via the date utility chain (GETDAT, DATCHG, DAT505, DAT507) and derives the current year-month (date / 100). That year-month is passed as the first parameter and used as the search-start month. A change dated 12/06/2012 ("By CLP, pass in Yr/Mth") moved this defaulting from the program into the CLP; previously the program started at month 0.
Source: SGM585CL lines 34-41; SGM585.RPG lines 29-30.

### BR-003: The schedule is listed month by month from the search month
The file is positioned at the search year-month and read forward; each line shows the processing month, payroll processing day, royalty processing day and description. The file is keyed by processing month.
Source: SGM585.RPG NEWOPT; SGMTRD.pf (key SGMYMN, "Teacher Payroll/Royalty Processing Dates File").

### BR-004: Last-update date is shown day-month-year
Each line's last-update date is stored as a numeric year-month-day value and converted to day-month-year display format by DAT507.
Source: SGM585.RPG LDSFLE.

### BR-005: The updated-by user number is resolved to a user name
For each line, the updated-by user number is looked up in the school user table (SCHUSR); if found, the user's name is shown; if not found, the column is blank.
Source: SGM585.RPG LDSFLE.

### BR-006: The X selection ends the program without returning a value
Marking a line with "X" and confirming ends the program (no output parameter). The enquiry is view-only; the "X" behaves as an alternative exit key.
Source: SGM585.RPG lines 79-81.

### BR-007: Screen page size is 15 lines
The subfile holds 16 records and displays 15 per page; CHG re-runs the search, the roll key reads the next page, and Cmd 01 ends the program.
Source: SGM585FM.DSPF (SFLSIZ(0016) / SFLPAG(0015)); SGM585.RPG main loop.

### BR-008: Read-only access to the date schedule
The module performs only keyed positioning and relative reads on SGMTRD and SCHUSR; no write, update or delete exists in the staged source.
Source: SGM585.RPG (file specs IF E, SETLL, READ, CHAIN only).

## 9. User Stories

Full list from `SGM585-User-Stories.md` (embedded in full):

### US-001 | View the payroll/royalty processing dates
As a **school administration user**, I want to see the monthly schedule of teacher payroll and royalty processing dates, so that I know on which day of each month payroll and royalty processing runs.

Acceptance Criteria:
- Given I am authorised and open the module, when the first screen appears, then it shows the system name, the system date and time, and a subfile with columns for Yr/mth, Payroll Day, Royalty Day, Description, Updated Date and Updated By.
- Given the menu entry, when the list loads, then it starts at the current system month (the "Start at Yr/Mth" field is pre-filled with the current YYYYMM by the CLP).
- Given a line is displayed, when I read it, then the updated date is shown in day-month-year format.

### US-002 | Search from a specific processing month
As a **school administration user**, I want to type a start year/month (YYYYMM) and re-run the search, so that I can review the schedule for a specific period.

Acceptance Criteria:
- Given I enter a 6-digit year/month (for example 202601) in "Start at Yr/Mth" and press the CHG key, when the screen re-displays, then the subfile lists schedule lines from that month forward.
- Given no schedule line exists at or after the month I entered, when the search completes, then the subfile shows no lines (no error message is produced).

### US-003 | Page through the date schedule
As a **school administration user**, I want to roll to the next page when the list is longer than one screen, so that I can review all months.

Acceptance Criteria:
- Given the schedule contains more than 15 lines, when I press the roll key, then the next 15 lines are displayed without changing the search month.
- Given the last page is displayed, when I press the roll key, then the screen stays on the last available lines.

### US-004 | See who last updated each month
As a **school administration user**, I want to see the last update date and the name of the user who last updated each schedule line, so that I can trust the currency of the schedule and identify its maintainer.

Acceptance Criteria:
- Given a schedule line has an updated-by user that exists in the school user table, when the line is displayed, then the "Updated By" column shows that user's name.
- Given a schedule line has an updated-by user that does not exist in the school user table, when the line is displayed, then the "Updated By" column is blank.
- Given a line is displayed, when I read it, then the update date is in day-month-year format.

### US-005 | Be checked against the school user authority
As the **system**, I want the module to verify that the signed-on user is a school user at minimum level 1 for program SGM585 before the enquiry runs, so that only authorised users see the payroll/royalty schedule.

Acceptance Criteria:
- Given a signed-on user passes the SGM580 check (group SCH, level 1, program SGM585), when the menu is selected, then the enquiry runs.
- Given a signed-on user fails the SGM580 check, when the menu is selected, then the CLP ends and the enquiry screen does not appear.

### US-006 | End the enquiry
As a **school administration user**, I want to leave the enquiry at any time, so that I can return to my previous task.

Acceptance Criteria:
- Given I am on the enquiry screen, when I press Cmd 01, then the program ends.
- Given I mark a line with "X" and confirm, when the screen closes, then the program ends without returning any value (view-only behaviour).

## 9A. Embedded ERD (Business View)

Full content of `SGM585-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Teacher Payroll/Royalty Processing Date | SGMTRD | Processing Yr/Mth | Read-only subfile source; one line per processing month |
| School User | SCHUSR | User number | Read-only lookup; resolves the updated-by user number to a name |
| System Control | MENUCTL | Control key (record 1) | Supplies the system name for the header and command line |

### 9A.2 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_PAYROLL_ROYALTY_DATE }o--|| SCHOOL_USER : "last updated by"
    SYSTEM_CONTROL ||--|| APPLICATION_SCREEN : "labels"

    TEACHER_PAYROLL_ROYALTY_DATE {
        int ProcessingYearMonth "Processing Yr/Mth, YYYYMM"
        int PayrollProcessingDay "Day payroll processing runs"
        int RoyaltyProcessingDay "Day royalty processing runs"
        string Description "Description of the month"
        int CreationDate "Created date, YMD"
        int CreatedBy "User number who created"
        int UpdatedDate "Last update date, YMD"
        int UpdatedBy "User number who last updated"
    }
    SCHOOL_USER {
        int UserNumber "User number"
        string UserName "User name shown on the screen"
    }
    SYSTEM_CONTROL {
        string SystemName "Name shown in header"
        string CenteredName "Name shown centered"
        string ShortName "Short system name"
    }
    APPLICATION_SCREEN {
        string ScreenLabel "Search Payroll/Royalty Processing Dates"
    }
```

Note: APPLICATION_SCREEN is a logical participant (the screen itself), not a database file.

### 9A.3 Entity Definitions

#### 9A.3.1 Teacher Payroll/Royalty Processing Date (SGMTRD)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf` (file text: "Teacher Payroll/Royalty Processing Dates File").

| Field | Type | Business meaning |
|---|---|---|
| SGMYMN | 6-digit | Processing Yr/Mth (YYYYMM); the file key |
| SGMPRD | 2-digit | Payroll processing day |
| SGMRYD | 2-digit | Royalty processing day |
| SGMDSC | 60-char | Description |
| SGMCDT | 8-digit | Creation date (YYYYMMDD) |
| SGMCTI | 6-digit | Creation time |
| SGMCID | 5-digit | Created by (user number) |
| SGMUDT | 8-digit | Updated date (YYYYMMDD); shown DDMMYYYY on screen |
| SGMUTI | 6-digit | Updated time |
| SGMUID | 5-digit | Updated by (user number); looked up in SCHUSR |

Key: SGMYMN (Processing Yr/Mth).

#### 9A.3.2 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| User number key | 5-digit | User number (the CHAIN key used by this module) |
| SCHNAM | 20-char | User name (displayed in the "Updated By" column) |

The module chains this file by the updated-by user number of each schedule line and, when found, displays the user name.

#### 9A.3.3 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40-char | System name |
| CTLCTR | 40-char | System name, centred (displayed in the header) |
| CTLSHT | 10-char | Short system name |
| CTLSCR | 78-char | Screen control text (displayed on the command line) |

### 9A.4 Relationship Descriptions

- **TEACHER_PAYROLL_ROYALTY_DATE }o--|| SCHOOL_USER ("last updated by")**: each schedule line carries an updated-by user number that references a school user; the lookup is display-only (a missing user shows a blank name and does not error).
- **SYSTEM_CONTROL ||--|| APPLICATION_SCREEN ("labels")**: record 1 of the system control file provides the header name and command-line text.

### 9A.5 Key Design Notes

- The schedule is a simple per-month table keyed by processing month; the enquiry walks it forward from the search month.
- Dates are stored as numeric YYYYMMDD / YYYYMM and converted for display.
- The module is read-only: no create, update or delete of schedule lines exists in the staged source.
- MENUCTL and SCHUSR are opened with update capability (UC) by convention but are only read here.

### 9A.6 Known Gaps and Migration Notes

- The exact key field name of SCHUSR is inferred from the RPG usage (a 5-digit user number chain); the staged SCHUSR.pf definition confirms the file's general purpose.
- No file-level relationship exists between SGMTRD and MENUCTL.
- Migration: SGMTRD maps to a table keyed by processing_month (YYYYMM) with integer day fields and native date fields for creation/update; updated_by becomes a foreign key to the user table.

## 10. Validation Rules

| # | Rule | Source |
|---|---|---|
| V-1 | Authority: SGM580 must return OK (SCH, level 1, SGM585) or the module does not run. | SGM585CL lines 25-28 |
| V-2 | "Start at Yr/Mth" is a 6-digit numeric entry (YYYYMM); no further format validation exists in the staged source. | SGM585FM.DSPF |
| V-3 | The select column accepts only the characters allowed by CHECK(ER); other characters are overwritten when a page loads. | SGM585FM.DSPF; SGM585.RPG LDSFLE |

## 11. Business Objects

| Business object | Description |
|---|---|
| Processing Date Line | One month's payroll/royalty processing parameters: month, payroll day, royalty day, description, audit fields |
| Search Position | The month position in the schedule the user is viewing |
| Updated-By Resolution | The mapping of a line's updated-by user number to a user name (or blank) |

## 12. Database Analysis

### 12.1 SGMTRD (Teacher Payroll/Royalty Processing Dates File)
- Access: keyed SETLL on the processing month; relative READ ahead for paging.
- Read-only in this module.
- Definition staged (01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf).

### 12.2 SCHUSR (School User)
- Access: CHAIN per subfile line by the updated-by user number.
- Opened UC; read-only in practice.

### 12.3 MENUCTL (System Control)
- Access: CHAIN record 1, read, CLOSE.
- Opened UC; read-only in practice.

### 12.4 ERD Diagram
See Figure 4 in Section 9A.2 (same diagram as `diagrams/fig4_erd.jpg`).

## 13. Data Flow

```
Menu (S563) --> SGM585CL: (none)
SGM585CL --> SGM580: (SCH, user, level 1, 0, level out, SGM585, cancel, school, special)
SGM585CL --> GETDAT/DATCHG/DAT505/DAT507: current date YYYYMMDD
SGM585CL --> SGM585: (current YYYYMM, 0, 0)
DATE10 --> SGM585: header date with century
MENUCTL --> SGM585: centred system name, command-line text
SGMTRD --> SGM585: page of schedule lines (month, days, description, audit)
DAT507 --> SGM585: DDMMYYYY formatted update date per line
SCHUSR --> SGM585: user name per line (or blank)
SGM585 --> screen: subfile lines + header
SGM585 --> SGM585CL (back): no output
```

## 14. User Interface Analysis

### 14.1 SCRN1 (subfile control screen)
- Header: system name (centred), "Date:" + system date (DDMMYYYY), "Time:",
  "Search Payroll/Royalty Processing - Dates" label.
- "Start at Yr/Mth.." + 6-digit month field (YYYYMM) -- the only input field.
- Column head row: "X Yr/mth Day Day Description - Date By -".
- 15 subfile lines (SFLPAG 15).
- Keys: CHG (new search), roll (next page, when more lines), Cmd 01 = Return.

### 14.2 SCRN2 (subfile record)
Per line: select character (X/E), processing month (6 digits), payroll day (2
digits), royalty day (2 digits), description (28 chars), update date
(DDMMYYYY), updated-by user name (20 chars).

### 14.3 SCRN3 (command line screen)
- Control text from MENUCTL (CTLSCR).
- Prompts: "Cmd 01 = Return", "Select with an 'X'", "Roll Keys to Page".

## 15. Reports

None. This module is an on-screen enquiry only; it produces no printed report
and no printer file. The display file has a PRINT keyword (standard) but no
print records are used by the program.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called program | Purpose | Where staged | Availability |
|---|---|---|---|
| SGM585 | Main enquiry program | this module's folder | Available |
| SGM580 | School user authority check | shared utility | Available (CTLSRC) |
| GETDAT | Current date (CLP date chain) | shared utility | Available (CTLSRC) |
| DATCHG | Date format change (CLP date chain) | shared utility | Available (CTLSRC) |
| DAT505 | Date conversion (CLP date chain) | shared utility | Available (CTLSRC) |
| DAT507 | Date conversion (CLP chain; RPG display conversion) | shared utility | Available (CTLSRC) |
| DATE10 | System date with century (header) | shared utility | Available (CTLSRC) |

### 16.2 Display Files

| Display file | Record formats |
|---|---|
| SGM585FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (command line) |

## 17. Error Handling

- No ERR message table is defined in the display file.
- Authority failure: the CLP ends silently (any message comes from SGM580
  itself, outside this module's staged source).
- A search that matches nothing produces an empty subfile; SCHUSR lookup
  misses produce a blank name.
- No explicit file-error handling in the staged RPG.

## 18. Security

- Entry check: SGM580 with user group SCH, minimum level 1, program ID SGM585
  (BR-001).
- MENUCTL and SCHUSR are opened UC but read-only in practice; SGMTRD is
  input-only.
- The module exposes payroll/royalty processing schedules; the SGM580 check is
  the only program-level control.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S563: Tchr Payroll/Royalty Dates Enquiry] --> CL[SGM585CL]
    CL --> A580[SGM580 authority check]
    CL --> DC[GETDAT, DATCHG, DAT505, DAT507 date chain]
    CL --> P[SGM585]
    P --> D10[DATE10]
    P --> D7[DAT507]
    P --> MC[MENUCTL CHAIN]
    P --> TRD[SGMTRD SETLL and READ]
    P --> USR[SCHUSR CHAIN per line]
```

| Caller | Callee | Purpose |
|---|---|---|
| Menu (S563) | SGM585CL | Entry |
| SGM585CL | SGM580 | School user authority check |
| SGM585CL | GETDAT/DATCHG/DAT505/DAT507 | Current date chain |
| SGM585CL | SGM585 | Main enquiry (current YM, 0, 0) |
| SGM585 | DATE10 / DAT507 | Header date / line date conversion |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SGM585CL] --> RPG[SGM585.RPG]
    CLP --> AUTH[SGM580]
    CLP --> DATEUTIL[Date chain utilities]
    RPG --> DSPF[SGM585FM display file]
    RPG --> TRD[SGMTRD physical file]
    RPG --> USR[SCHUSR physical file]
    RPG --> MC[MENUCTL physical file]
    RPG --> UTIL[DATE10, DAT507]
```

## 21. Logical Architecture

Classic OPM interactive enquiry behind an authoritative CL wrapper: the CLP
owns the security check and the default search month; the RPG owns the subfile
loop with a per-line user-name lookup. The program is fully read-only with no
output.

## 22. Diagram Index

| Figure | Topic | Location in this doc |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Section 9A.2 |

## 23. Technical Observations

### 23.1 Code Complexity
Low. One 147-line RPG with two subroutines (NEWOPT, LDSFLE); per-line CHAIN of
SCHUSR and a DAT507 conversion per record.

### 23.2 Notable Patterns
- The CLP owns the authority check and the date default; the program simply
  uses the passed month (12/06/2012 change "By CLP, pass in Yr/Mth").
- The entry parameter list includes the payroll/royalty day fields (both
  passed as 0) which double as subfile display fields -- a common OPM pattern
  of sharing parameter names with file fields.
- Per-line user-name resolution with a silent blank on miss.

### 23.3 Missing Documentation
- The RPG header note "Search E-Commerce Course Unit Records" is stale and
  contradicts the actual function; the SGMTRD file text
  ("Teacher Payroll/Royalty Processing Dates File") is the reliable
  description.
- No menu definition staged, so the exact menu position of S563 cannot be
  verified from source.
- The purpose of the "Select with an 'X'" prompt is not provable from the
  staged source (the selection returns nothing).

### 23.4 Commented-out / removed code
- SGM585.RPG line 29: the original in-program default "Z-ADD0 INCDE" is
  commented out and superseded by "Z-ADD SGMYMN INCDE" (12/06/2012 change: the
  CLP now passes the Yr/Mth).
- SGM585.RPG line 38: the comment "Get the screen system date with the century
  inclusive" remains above the DATE10 call (informative only).
- The CLP date chain uses DAT505, a utility not in the current known-utility
  shortcut list but confirmed staged (DAT505.rpg, CTLSRC).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Purpose | Mark |
|---|---|---|
| SGMTRD | Teacher Payroll/Royalty Processing Dates File | Available (definition staged in _SUBPROGRAMS) |
| SCHUSR | School user (updated-by name lookup) | Available (definition staged) |
| MENUCTL | System control / screen labelling | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Mark |
|---|---|---|
| SGM585 | Main program | Available |
| SGM585CL | CLP (this entry) | Available |
| SGM580 | School user authority check | Available (CTLSRC) |
| GETDAT | Current date | Available (CTLSRC) |
| DATCHG | Date format change | Available (CTLSRC) |
| DAT505 | Date conversion YYMMDD to DDMMYYYY | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| DATE10 | System date with century | Available (CTLSRC) |

### A.3 Display Files

| File | Mark |
|---|---|
| SGM585FM | Available |

### A.4 Printer Files
None.

### A.5 Summary
- Staged and read: 3 module files + SGMTRD.pf definition.
- Not found: none for this module.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM585.RPG | 147 | 01_SOURCE_FILE\SGM585_Teacher_Payroll_Royalty_Dates_Enquiry\SGM585.RPG |
| SGM585CL.CLP | 43 | 01_SOURCE_FILE\SGM585_Teacher_Payroll_Royalty_Dates_Enquiry\SGM585CL.CLP |
| SGM585FM.DSPF | 86 | 01_SOURCE_FILE\SGM585_Teacher_Payroll_Royalty_Dates_Enquiry\SGM585FM.DSPF |
| SGMTRD.pf | (def) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2, md-only generation for S563 from staged source |

## Appendix D: Program Call Matrix

### From SGM585CL.CLP
| Call target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority check (SCH, 1, SGM585) | CTLSRC |
| GETDAT | Current date (6-digit DMY) | CTLSRC |
| DATCHG | DMY to DMY with century | CTLSRC |
| DAT505 | To 8-digit date | CTLSRC |
| DAT507 | To YYYYMMDD | CTLSRC |
| SGM585 | Main enquiry (current YM, 0, 0) | This module's folder |

### From SGM585.RPG
| Call target | Purpose | Where staged |
|---|---|---|
| DATE10 | Header date with century | CTLSRC |
| DAT507 | Line update date YMD to DMY | CTLSRC |
