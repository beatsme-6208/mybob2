# SGM632 -- Enrolment Generate Date Enquiry
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 (also in BR wiki section 5) |
| fig2 Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 and Section 12.x |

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

| File | Type | Role |
|---|---|---|
| SGM632C2.CLP | CL | Menu entry controller for S537 (program key SEN500) -- THIS module |
| SGM632.RPG | OPM RPG | Shared subfile enquiry program (called by all three controllers) |
| SGM632FM.DSPF | DDS display file | Shared screen definition (SCRN1 control, SCRN2 subfile, SCRN3 command line) |
| SGM632C3.CLP | CL | Sibling controller in the same shared folder (SMS reminder entry, program key SST979) -- documented for folder completeness |
| SGM632CL.clp | CL | Sibling controller (payment statement entry, program key SPM649) -- documented in the S561 package, cross-referenced only |

All files staged in `01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\`.

### 1.2 Scope

This document covers the **Enrolment Generate Date Enquiry** menu entry (S537): the
SGM632C2 controller and its use of the shared SGM632 subfile enquiry program against
the enrolment generation program key (SEN500). The shared program and screen are
documented here because this entry is one of the three callers; the S561 package
documents the same shared assets from the SPM649 caller's perspective and the two
packages cross-reference each other instead of duplicating controller detail. The
generation-date table (SGMPTB) itself is read-only for this module; its maintenance
path is out of scope.

## 2. Program Overview

### 2.1 SGM632C2.CLP (menu entry controller -- THIS module)
Written 2 May 2017 by Janice Tay ("CL for SPM632-Enrolement Generation Date"). Change
02/05/2017 by TAYLH: "Change item YM to 999999 - for Enq only". Declares the program
key SEN500, the month key 999999 and a zero day, then calls SGM632 with those three
parameters. The earlier date-computation call chain (GETDAT, DATCHG, DAT505, DAT507 and
a CHGVAR) is fully commented out. There is no authority call (no SGM580, no GETUSR).

### 2.2 SGM632.RPG (shared subfile enquiry program)
Created 29/09/2003 by Janice Tay. Changes: 02/05/2017 (add SMS reminder support,
month-key 999999 menu mode) and 12/04/2024 (default the start month instead of deriving
it from the system date). Opens the display file, the system control table (MENUCTL)
and the generation-date table (SGMPTB). Entry parameters: caller program key (8),
month key (6-numeric), day (2-numeric). Fetches the system date with century (DAT508),
resolves the default start month, chains the system control table for the header,
sets the title per caller, then loops: search (NEWOPT), page load (LDSFLE), change
(02), roll (03), select (X) or end (Cmd 01). A 3-line title table at the end of the
source maps caller program keys to screen titles.

### 2.3 SGM632FM.DSPF (shared display file)
24x80 screen with title, system date/time, "Start at Generate Month" (YYYYMM) field,
a 15-record/14-line subfile (generate month, day, remark, updated date, updated by,
select check), a command line (Cmd 01 = End, Roll keys to Page, X = Select Code), and
header columns "Generate Month Day Remark / Updated Date By".

### 2.4 SGM632C3.CLP (sibling controller, SST979)
Written 2 May 2017 ("CL for SPM632-SMS Payment Due Date Reminder"). Declares program
key SST979, month key 999999 and zero day, then calls SGM632. No authority call. Its
screen title branch in SGM632.RPG is commented out, so the SMS entry displays a blank
title. Noted for completeness of the shared folder; no separate module documents it.

### 2.5 SGM632CL.clp (sibling controller, SPM649)
The payment statement entry (S561). Structurally identical to SGM632C2 (program key
SPM649, month key 999999, zero day, commented-out date chain, no authority call).
Documented in the S561 package; cross-referenced only.

## 3. Functional Specification

### 3.1 Controller (SGM632C2)
The menu runs SGM632C2, which builds the three call parameters (program key SEN500,
month key 999999, day 0) and calls SGM632. When SGM632 ends (with or without a
selection), the controller ends. No validation, no authority check, no other calls.

### 3.2 Entry and mode resolution (SGM632)
On entry the program fetches the system date with century for the header. It then
resolves the search month: if the passed month key is 999999 (menu mode), the start
month defaults to 0 and the "select enabled" mode is on; if a real month (other than 0)
was passed, the search starts at that month and selection is disabled; month key 0
means start of list. (Change 12/04/2024: the previous logic that derived the default
month from the system date was superseded; the system-date conversion block remains
but only feeds the header display.)

### 3.3 Search and subfile display
The program builds a two-part key (caller program key + start month) and positions the
generation-date table (SETLL). It then loads one page (up to 14 lines) of records:
each record's stored year-month-day update date is converted to day-month-year for
display (DAT507) and the select field is cleared. The CHG key re-runs the search with
the newly entered month; the roll key loads the next page; Cmd 01 ends the program
with no selection returned.

### 3.4 Selection return
In menu mode only, if the user marks a subfile line with "X" and confirms, the program
copies that line's generate month and day into the output parameters and returns to the
controller, which in turn returns them to the menu/calling program for use as the
enrolment generation month/day.

## 4. Logical Application Structure

- Menu (S537) -> SGM632C2 (controller) -> SGM632 (subfile enquiry) -> SGMPTB
  (read-only) + MENUCTL (read-only) + DAT508/DAT507 (date utilities).
- The same SGM632 is reached from SGM632CL (S561, SPM649) and SGM632C3 (SST979) with
  different program keys; the screen behaviour is identical except the title and the
  record scope.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
1. The user selects Enrolment Generate Date Enquiry from the menu.
2. SGM632C2 calls SGM632 with program key SEN500, month key 999999, day 0.
3. SGM632 fetches the system date with century (header) and resolves menu mode: start
   month 0, selection enabled.
4. It chains the system control table for the header system name, sets the title to
   "Enrolment Generation Date Enquiry", and positions the generation-date table on
   (SEN500, 0).
5. It loads the first 14-line page of SEN500 generation-date records, converting each
   update date to DD/MM/YYYY.
6. The user may: press CHG with a new month to re-search; roll for the next page; mark
   a line X and confirm to select; or press Cmd 01 to end.
7. On selection, the selected month and day are returned to SGM632C2 and on to the
   caller; on Cmd 01 the program simply ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Enrolment Generate Date Enquiry S537] --> B[SGM632C2: build parameters, program key SEN500, month key 999999, day 0]
    B --> C[SGM632 entry: fetch system date with century]
    C --> D[Menu mode detected: default month 0, select enabled]
    D --> E[Fetch system name from system control table]
    E --> F[Set screen title Enrolment Generation Date Enquiry]
    F --> G[Search generation dates for SEN500 from month 0]
    G --> H[Load one page of subfile, convert dates to day-month-year]
    H --> I{User action}
    I -- CHG key: new month --> G
    I -- Roll key --> J[Load next page]
    J --> I
    I -- X on a line then confirm --> K[Return selected generate month and day to caller]
    K --> L[End]
    I -- Cmd 01 --> L
```

## 6. Decision Logic

| Decision | Where | Outcomes |
|---|---|---|
| Month key = 999999 (menu mode) | entry | start month 0, selection enabled, title per caller |
| Month key other than 0/999999 | entry | search from passed month, selection disabled (view-only) |
| Caller program key = SEN500 | title resolution | title "Enrolment Generation Date Enquiry" (this entry) |
| Caller program key = SPM649 | title resolution | title "Statement Generation Date Enquiry" (S561) |
| Caller program key = SST979 | title resolution | branch commented out -- title stays blank |
| CHG key on screen | main loop | re-run search with entered month |
| Roll key on screen | main loop | load next page |
| Cmd 01 | main loop | end program, no selection returned |
| Select column = X and menu mode on | selection pass | copy month/day to outputs, end |

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Initialising (date fetch, mode resolution, header, title) | completion | Searching |
| Searching (positioning SGMPTB) | page load complete | Displaying page |
| Displaying page | CHG with new month | Searching |
| Displaying page | roll key | Loading next page |
| Loading next page | load complete (or EOF) | Displaying page |
| Displaying page | X selected + confirm (menu mode) | Returning selection |
| Displaying page | Cmd 01 | Ending |
| Returning selection | outputs set | Ending |

## 8. Business Rules

Full rule text from the Business Rules Wiki (`SGM632-Business-Rules-Wiki.md`, section 4):

### BR-001: No program-level authority check in the controller
The entry controller (SGM632C2) contains no call to an authority program (no SGM580, no
GETUSR). It only declares its parameters and calls SGM632. Access to the module is
enforced by the calling menu and by IBM i object authority.
Source: SGM632C2.CLP (no CALL to SGM580/GETUSR; only CALL PGM(SGM632) with SEN500/999999/0).

### BR-002: The menu entry always runs in enquiry (selectable) mode
SGM632C2 always passes the month key 999999 to SGM632 (the day parameter is passed as
zero) together with the program key SEN500. A month key of 999999 tells the program it
was started from a menu: the search starts at the beginning of the list and the "X"
select function is enabled. The older controller logic that computed the current system
month from the date utility chain (GETDAT/DATCHG/DAT505/DAT507) is present but fully
commented out, replaced by the fixed 999999 value (change dated 02/05/2017, "Change
item YM to 999999 - for Enq only").
Source: SGM632C2.CLP lines 11-13 and 23-30; SGM632.RPG lines 47-53 (month key 999999 test).

### BR-003: The list is scoped to the enrolment generation program
The search key is the two-part key of the generation-date table: the program ID (passed
by the controller, SEN500 for this entry) and the generate month. Only
generation-date records belonging to SEN500 are ever displayed; the S561 entry
(SPM649) and the SMS entry (SST979) see their own records.
Source: SGM632.RPG NEWOPT subroutine (KLIST of program ID + month; SETLL on SGMPTB).

### BR-004: Default search month is the beginning of the list
When started from the menu (month key 999999), the "Start at Generate Month" search
field is defaulted to 0 (i.e. the first month for SEN500), not to the current system
month. A change dated 12/04/2024 ("Default sys month for month") replaced the previous
logic that derived the default month from the system date; the screen date (with
century) is still fetched via the date utility and displayed in the header.
Source: SGM632.RPG lines 32-50 (dated 12/04/2024 changes; superseded system-month derivation marked 14044).

### BR-005: The screen title identifies the enrolment entry
The title area is blank by default; for this entry (caller program key SEN500) the
program sets the title to "Enrolment Generation Date Enquiry" from the 3-line title
table at the end of the program. (Caller SPM649 shows "Statement Generation Date
Enquiry"; the branch for caller SST979, which would show "Payment Due Dt SMS Reminder
Send Dt Enq", is commented out in the current source.)
Source: SGM632.RPG lines 61-71 and the 3-line title table at the end of the file.

### BR-006: Selection returns the generate month and day to the caller
When the user marks a subfile line with "X" and confirms (in menu mode only), the
program copies the selected line's generate month and day into its output parameters
and ends. The enrolment generation caller can therefore use the user's choice as the
generation month/day for its run.
Source: SGM632.RPG lines 110-115 (SEL = 'X' test with the menu-mode indicator; Z-ADD of month and day to the output parameters).

### BR-007: Selection is disabled when a specific month was passed in
If SGM632 is called with a month key other than 0 or 999999 (i.e. a calling program
positions the enquiry at a particular month), the menu-mode indicator is off and the
"X" selection is ignored -- the screen behaves as view-only and the search starts at
the passed-in month.
Source: SGM632.RPG lines 47-53 (indicator set only for 999999); line 111 (SEL test requires the menu-mode indicator on).

### BR-008: Dates are stored year-month-day and shown day-month-year
The generate-date field on the subfile is stored as a numeric year-month-day value and
is converted to day-month-year display format for the screen by the date conversion
utility (DAT507).
Source: SGM632.RPG LDSFLE subroutine (DAT507 call, YMD to DMY).

### BR-009: Screen page size is 14 lines
The subfile holds 15 records but displays 14 per page; the roll key reads the next page
from the table, the CHG key re-runs the search with the new "Start at Generate Month"
value, and Cmd 01 ends the program without returning a selection.
Source: SGM632FM.DSPF (SFLSIZ(0015) / SFLPAG(0014)); SGM632.RPG main loop (02 = change, 03 = rollup, KA = end).

### BR-010: The three caller entries share one program and one screen definition
SGM632, SGM632CL, SGM632C2, SGM632C3 and the display file SGM632FM are one shared set
staged in a single folder. Any change to the program affects all three menu entries.
This entry (S537) is the SEN500 enrolment caller; S561 is the SPM649
payment-statement caller; the S561 wiki documents the shared program and controller
detail in full and cross-references this package.
Source: SGM632CL / SGM632C2 / SGM632C3 (each passes a different 8-character program key).

### BR-011: A sibling controller (SGM632C3) reaches the same screen for SMS reminders
The staged shared folder also contains SGM632C3 ("CL for SPM632-SMS Payment Due Date
Reminder"), written 2 May 2017. It passes program key SST979, month key 999999 and day
0 to the same SGM632, so the SMS reminder send-date enquiry shows the same subfile
screen scoped to SST979 records. Its title branch in SGM632 is commented out, so that
entry displays a blank title. No separate module documents SGM632C3; it is noted here
for completeness of the shared folder.
Source: SGM632C3.CLP lines 8-20; SGM632.RPG lines 69-71 (commented-out SST979 title branch).

### BR-012: The generation-date table is read-only for this module
The module performs no write, update or delete operation against the generation-date
table (SGMPTB); it only positions and reads pages of records.
Source: SGM632.RPG file specifications (SGMPTB open-for-input) and the NEWOPT/LDSFLE subroutines.

## 9. User Stories

Full stories from `SGM632-User-Stories.md`:

### US-001 | View enrolment generation dates
As a school administration user responsible for enrolment processing, I want to see
the list of enrolment generation dates (month, day, remark, updated date and updated
by) so that I can check which generation date is planned for each month.
Acceptance Criteria:
- The screen shows the title "Enrolment Generation Date Enquiry" and the system name,
  date and time in the header.
- The subfile lists the generate month (YYYYMM), day, remark, updated date
  (DD/MM/YYYY) and updated-by user ID for enrolment (SEN500) records only.
- The list starts at the first month for the program (default search month 0).
- No records for other programs (SPM649, SST979) are shown.

### US-002 | Search from a specific generate month
As a school administration user, I want to enter a "Start at Generate Month" (YYYYMM)
and re-run the search so that I can jump directly to the month I am interested in
instead of paging from the top.
Acceptance Criteria:
- Changing the month field and pressing the CHG command re-displays the list starting
  at that month.
- The entered month is a 6-digit YYYYMM value.
- If no record matches, the subfile is shown empty (no error text).

### US-003 | Page through the generation date list
As a school administration user, I want to roll to the next page of the list so that I
can review all months when there are more than 14 records.
Acceptance Criteria:
- Each page shows up to 14 subfile lines (the subfile buffer holds 15).
- The roll key loads the next page from the table.
- Cmd 01 ends the program without returning a selection.

### US-004 | Select a generate month and day
As a school administration user running enrolment generation, I want to mark a line
with "X" and confirm so that the selected generate month and day are returned to my
calling program for the run.
Acceptance Criteria:
- Marking "X" in the select column of a subfile line and confirming copies that line's
  generate month and day into the program's output and ends the program.
- Selection is only possible in menu mode (the entry this module uses).
- The select column only accepts X or E (clear) characters.

### US-005 | View generation dates in read-only mode (caller-specified month)
As a calling batch program that positions the enquiry at a particular month, I want the
screen to show records from that month and ignore any selection so that the enquiry
acts as a display only when embedded in another run.
Acceptance Criteria:
- When a month key other than 0 or 999999 is passed, the search starts at that month.
- The "X" select function is not available in this mode (selection is ignored).
- The screen title is blank in this mode unless the caller matches one of the known
  menu program keys.

## 9A. Embedded ERD (Business View)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Generation Date Record | SGMPTB | Program ID + Generate Month | Read-only subfile source; one record per program per generate month |
| System Control | MENUCTL | Control Code | Read-only; supplies the system name and command line shown in the header |

### 9A.2 ERD Diagram

> **Figure 1 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    GENERATION_DATE_RECORD {
        string ProgramID "Record key: which batch program the dates belong to"
        string GenerateMonth "YYYYMM, part of the key"
        numeric GenerateDay "Day of the generate month"
        string Remark "Free-text remark for the month"
        numeric UpdatedDate "YMD date the record was last updated"
        string UpdatedBy "User ID of the last update"
    }
    SYSTEM_CONTROL {
        string ControlCode "Key of the control record"
        string ControlText "Text displayed by the program (system name)"
    }
```

Note: the two tables are independent read-only lookups; there is no physical or
logical relationship between them. Both are chained/positioned by key and read only.

### 9A.3 Entity Definitions

#### 9A.3.1 Generation Date Record (SGMPTB)

The shared generation-date table. One record per (program, generate month) pair; used
by the three shared enquiry entries (enrolment SEN500, payment statement SPM649, SMS
reminder SST979). The physical file definition is NOT staged, so the field list below
is derived from the RPG and display file usage only.

| Field | Type | Business meaning |
|---|---|---|
| Program ID | 8-char (inferred from parameter length) | Which batch/report program the generation dates belong to (record key part 1) |
| Generate Month | 6-numeric (YYYYMM) | The month for which the generation date applies (record key part 2) |
| Generate Day | 2-numeric | The day within the month used for generation |
| Remark | 40-char | Free-text remark displayed in the subfile |
| Updated Date | 8-numeric (YMD) | Date the record was last updated; displayed as DD/MM/YYYY |
| Updated By | 5-numeric (user ID) | User ID of the last update |

#### 9A.3.2 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control Code | key (record 1 chained) | Identifies the system control record |
| Control Text | character | System name shown in the screen header (reference field CTLCTR) and the command line |

### 9A.4 Relationship Descriptions

- There is no foreign-key or parent-child relationship between the two tables.
- GENERATION_DATE_RECORD is positioned by (Program ID, Generate Month); for this module
  the Program ID is always SEN500 (enrolment generation).
- SYSTEM_CONTROL is chained on its key record (code 1) once at program start to obtain
  the system name, then the file is closed.

### 9A.5 Key Design Notes

- The generation-date table is a per-program calendar: each batch program that needs a
  user-selectable generation date has its own set of monthly rows, all in one table.
- The module is read-only; the table is maintained by a separate (not staged)
  maintenance path.
- The 8-character program key means the table can host dates for any program whose ID
  fits in 8 characters.

## 10. Validation Rules

| # | Rule | Source |
|---|---|---|
| V-1 | The month key 999999 is a reserved value meaning "menu enquiry mode"; any other non-zero value is treated as a literal start month and disables selection. | SGM632.RPG lines 47-53 |
| V-2 | The "Start at Generate Month" field is a 6-digit YYYYMM numeric entry; no format validation beyond the field type is performed in the staged source. | SGM632FM.DSPF (WPBIYM 6 numeric) |
| V-3 | Only the characters allowed by the select field (X/E) are accepted in the select column; any other character is silently cleared when the screen is confirmed. | SGM632FM.DSPF (SEL CHECK(ER)); SGM632.RPG selection loop |

## 11. Business Objects

| Business object | Representation |
|---|---|
| Generation date (per program, per month) | One SGMPTB record: program key, month, day, remark, updated date, updated by |
| Search request | Caller program key + start month (YYYYMM) |
| Selection result | Generate month (YYYYMM) + day, returned to the caller |
| Screen session state | Menu mode (select enabled) vs view-only mode; current page position |

## 12. Database Analysis

### 12.1 SGMPTB (generation date table)
Read-only. Positioned by (program ID, month) via SETLL, then read sequentially for
paging (READE). Opened as input (K) only. The physical file definition is Not found in
staging; fields are inferred from usage (see 9A.3.1).

### 12.2 MENUCTL (system control table)
Read-only for this module (opened update-capable but never written). Chained on key
record 1 once at start for the system name, then closed.

### 12.x ERD Diagram

> **Figure 1 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    GENERATION_DATE_RECORD {
        string ProgramID "Record key: which batch program the dates belong to"
        string GenerateMonth "YYYYMM, part of the key"
        numeric GenerateDay "Day of the generate month"
        string Remark "Free-text remark for the month"
        numeric UpdatedDate "YMD date the record was last updated"
        string UpdatedBy "User ID of the last update"
    }
    SYSTEM_CONTROL {
        string ControlCode "Key of the control record"
        string ControlText "Text displayed by the program (system name)"
    }
```

## 13. Data Flow

1. Menu -> SGM632C2: program key SEN500, month key 999999, day 0.
2. SGM632C2 -> SGM632: same three parameters.
3. DAT508 -> SGM632: system date with century (header).
4. MENUCTL -> SGM632: system name (header/command line).
5. SGMPTB -> SGM632: pages of SEN500 generation-date records (subfile display).
6. DAT507 -> SGM632: YMD-to-DMY conversion of the updated-date display field (per line).
7. SGM632 -> SGM632C2: on selection, the selected month and day (output parameters);
   otherwise nothing.
8. SGM632C2 -> menu/caller: same month/day values.

## 14. User Interface Analysis

### SCRN1 (control header)
- Title "SGM632" at top left; system name (reference from system control table).
- "Date:" system date (YYYYMMDD, DD/MM/YYYY edit) and "Time:" on lines 1-2.
- "Start at Generate Month" field (6 numeric, YYYYMM) on line 4, underlined, teal.
- Column headings on lines 6-7: "Generate Month Day Remark" and "Updated Date By",
  with an "X" marker when menu mode is on.

### SCRN2 (subfile, 14 lines)
- Select check (X/E only).
- Generate month (6 numeric, comma edit, yellow).
- Day (2 numeric, white).
- Remark (40 chars, green).
- Updated date (8 numeric, DD/MM/YYYY edit, blue).
- Updated by (5 numeric, comma edit, pink).
- Subfile size 15, page 14; KEEP; roll (03) when more pages exist; CHANGE (02); Cmd 01.

### SCRN3 (command line)
- "Cmd 01 = End", "Roll Keys to Page", and (menu mode only) "X - Select Code" in the
  message area.

## 15. Reports

None. This module is an on-screen enquiry only; it writes no print output.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Called | Purpose | Where staged |
|---|---|---|---|
| Menu (S537) | SGM632C2 | Module entry | Shared SGM632 folder |
| SGM632C2 | SGM632 | Subfile enquiry with SEN500/999999/0 | Shared SGM632 folder |
| SGM632 | DAT508 | System date with century | CTLSRC |
| SGM632 | DAT507 | YMD to DMY conversion (per subfile line) | CTLSRC |
| SGM632C3 | SGM632 | (Sibling entry, SST979) | Shared SGM632 folder |
| SGM632CL | SGM632 | (Sibling entry, SPM649 -- see S561) | Shared SGM632 folder |

Commented-out (never executed): GETDAT, DATCHG, DAT505 in the controllers; the
superseded system-month derivation block in SGM632.RPG.

### 16.2 Display Files

| Display file | Used by | Record formats |
|---|---|---|
| SGM632FM | SGM632 | SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (command line) |

## 17. Error Handling

- No program-level error messages are defined (no ERR table in the display file; no
  error-message call in the controller).
- If the search key matches no records, the subfile is empty and the user can adjust
  the month.
- No commitment control or recoverable write path exists (read-only module).

## 18. Security

- No SGM580/GETUSR or other authority call exists in the staged entry path (BR-001).
- Access is enforced by the calling menu and IBM i object authority.
- The module is read-only against SGMPTB and MENUCTL; no user data is written, so no
  audit trail is produced by this module.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S537 Enrolment Generate Date Enquiry] --> C2[SGM632C2 controller SEN500]
    C2 --> P[SGM632 subfile enquiry]
    P --> D508[DAT508 system date with century]
    P --> D507[DAT507 date format conversion]
    P --> F1[(SGMPTB generation date table, read-only)]
    P --> F2[(MENUCTL system control, read-only)]
    M2[Menu S561 Pymt Statement Generation Date Enq] --> CL[SGM632CL controller SPM649]
    CL --> P
    M3[Menu other, SMS reminder entry] --> C3[SGM632C3 controller SST979]
    C3 --> P
```

| Level | Component | Role |
|---|---|---|
| 0 | Menu | Entry point |
| 1 | SGM632C2 / SGM632CL / SGM632C3 | Per-entry controllers (this module: SGM632C2) |
| 2 | SGM632 | Shared subfile enquiry |
| 3 | DAT508, DAT507, SGMPTB, MENUCTL | Date utilities and data tables |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    C2[SGM632C2] --> P[SGM632]
    CL[SGM632CL] --> P
    C3[SGM632C3] --> P
    P --> DSP[SGM632FM display file]
    P --> D508[DAT508]
    P --> D507[DAT507]
    P --> SGMPTB[(SGMPTB)]
    P --> MENUCTL[(MENUCTL)]
```

## 21. Logical Architecture

- Presentation: 24x80 fixed screen with a 14-line subfile (green screen).
- Control: per-entry CLP wrappers that parameterise one shared RPG enquiry.
- Data: one shared generation-date table keyed by (program, month) plus the system
  control table.
- The architecture intentionally centralises the enquiry logic in one program and one
  screen; only the program key and title differ per entry.

## 22. Diagram Index

| Figure | Name | Section |
|---|---|---|
| fig1 | Process Flow | 5.2 |
| fig2 | Component Dependency | 20 |
| fig3 | Call Hierarchy | 19 |
| fig4 | ERD | 9A.2 / 12.x |

## 23. Technical Observations

### 23.1 Code Complexity
Low. The controller is a 3-line call; the shared program is a straightforward
subfile-search page-load-select loop. The main subtlety is the month-key sentinel
(999999) that doubles as the "menu mode" flag.

### 23.2 Notable Patterns
- Sentinel-parameter pattern: 999999 = "menu enquiry, select enabled"; any other
  non-zero month = view-only from that month.
- Title table pattern: a 3-line literal table at the end of the RPG maps caller
  program keys to screen titles.
- Shared-folder multi-entry pattern: three CLPs, one RPG, one DSPF.

### 23.3 Missing Documentation
- SGMPTB physical file definition is not staged: key structure and full field list are
  "Unable to determine from source code."
- No separate module documents the SGM632C3 (SST979) entry; it is covered here only
  for folder completeness.
- The maintenance path for SGMPTB records is not staged and is not documented.

### 23.4 Commented-out / removed code
- SGM632C2.CLP / SGM632CL.clp: the GETDAT/DATCHG/DAT505/DAT507/CHGVAR date chain is
  fully commented out (superseded 02/05/2017 by the fixed 999999 value).
- SGM632.RPG: lines marked 14044 (dated 12/04/2024) supersede the previous
  system-month derivation; the old block remains commented.
- SGM632.RPG: the SST979 title branch (which would show "Payment Due Dt SMS Reminder
  Send Dt Enq") is commented out, leaving that entry with a blank title.
- The SCRNSZ 14 constant line is commented out (subfile size comes from the DSPF).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SGMPTB | Read (SETLL/READE) | Not found (physical file definition not staged; usage-traced only) |
| MENUCTL | CHAIN then CLOSE | Available (CTLSRC) |

### A.2 Programs

| Program | Availability | Notes |
|---|---|---|
| SGM632C2 | Available | Staged in shared SGM632 folder (this entry) |
| SGM632 | Available | Staged in shared SGM632 folder |
| SGM632CL | Available | Staged in shared SGM632 folder (S561 entry) |
| SGM632C3 | Available | Staged in shared SGM632 folder (SST979 entry) |
| DAT508 | Available (CTLSRC) | System date with century |
| DAT507 | Available (CTLSRC) | Date format conversion |
| SEN500 | Not found | Record key only -- never called from this module |
| SPM649 | Not found | Record key only -- never called from this module (S561 entry key) |
| SST979 | Not found | Record key only -- never called from this module (S562/SMS entry key) |
| GETDAT | Not found | Referenced only in commented-out controller code |
| DATCHG | Available (CTLSRC) | Referenced only in commented-out controller code |
| DAT505 | Available (CTLSRC) | Referenced only in commented-out controller code |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM632FM | Available (staged in shared SGM632 folder) |

### A.4 Printer Files

None.

### A.5 Summary

| Category | Count |
|---|---|
| Database files | 2 (1 Not found) |
| Programs called (live code) | 4 (SGM632, DAT508, DAT507, MENUCTL) |
| Display files | 1 |
| Printer files | 0 |

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM632C2.CLP | 32 | 01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\SGM632C2.CLP |
| SGM632.RPG | 179 | 01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\SGM632.RPG |
| SGM632FM.DSPF | 92 | 01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\SGM632FM.DSPF |
| SGM632C3.CLP | 22 | 01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\SGM632C3.CLP |
| SGM632CL.clp | 32 | 01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq\SGM632CL.clp |

Full text in the staged source folder (not reproduced here).

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2. Module S537 (SGM632C2 entry). Generated by takeover subagent for the S536-S540 batch after the original agent's build stalled (original S537 START logged 2026-12-19 11:03, no files produced). Shared-program detail cross-referenced to the S561 package; no controller detail duplicated between the two packages. |

## Appendix D: Program Call Matrix

| Calling file | CALL target | Purpose | Where staged |
|---|---|---|---|
| SGM632C2.CLP | SGM632 | Subfile enquiry (SEN500, 999999, 0) | Same folder |
| SGM632C2.CLP | GETDAT / DATCHG / DAT505 / DAT507 | (commented out -- not executed) | -- |
| SGM632.RPG | DAT508 | System date with century (header) | CTLSRC |
| SGM632.RPG | DAT507 | YMD to DMY per subfile line | CTLSRC |
| SGM632C3.CLP | SGM632 | Subfile enquiry (SST979, 999999, 0) | Same folder |
| SGM632CL.clp | SGM632 | Subfile enquiry (SPM649, 999999, 0) -- see S561 | Same folder |
