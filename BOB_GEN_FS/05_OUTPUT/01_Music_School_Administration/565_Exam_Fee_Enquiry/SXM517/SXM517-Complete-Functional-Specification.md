# SXM517 -- Examination Fee Enquiry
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

---

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SXM517.RPG | 299 | Main subfile enquiry program |
| SXM517CL.CLP | 31 | CLP for S565: SGM580 authority check, then CALL SXM517 |
| SXM517FM.DSPF | 97 | Display file: SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (command line) |

All files are staged in `01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\`.

### 1.2 Scope

This specification covers the S565 menu entry (Examination Fee Enquiry):
SXM517 executed via SXM517CL. The module is read-only: after an Education-user
authority check (SGM580) in the CLP, it lists examination fee records per exam
grade -- exam description, exam start/end dates and the fee amount, with GST
added when the record's fee is not GST-inclusive. A status filter
(default "A" = Active, "I" = Inactive, blank = All) controls which records are
shown. The program writes nothing and returns no output.

### 1.3 Key Findings at a Glance

- CLP authority pattern: SGM580, group 'SCH', minimum level 1, PRGNM 'SXM517'.
- Fee display is derived per record: sum of four fee components, plus GST
  (current rate from OPTIONS key 7503 + INVDAT + GETGST) when the record's
  GST-inclusive flag is 'N' or blank.
- Status filter default 'A' (change 09/12/15); records are "active" unless
  their status is 'I' or their end date has passed.
- The rollup key re-runs the positioning routine and reloads the list from the
  start of the positioned exam grade (see Section 23.4).
- The education user number passed to SXM517 is declared in the entry list but
  not referenced in the staged RPG (see Section 23.4).

## 2. Program Overview

### 2.1 SXM517CL.CLP (controller for S565)

- RTVUSRPRF retrieves the signed-on user ID.
- CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD
  &STRNUM &SPELVL), with &MINLVL = 1 and &PRGNM = 'SXM517'.
- If the returned cancellation code is not 'OK', the CLP goes to END (ends
  without any screen).
- Otherwise CALL PGM(SXM517) PARM(&INNBR) -- the education user number
  returned by SGM580 -- then ENDPGM.

### 2.2 SXM517.RPG (main program)

- History (header comment): created 02/07/2002 by Tee Chong Hong; 25/01/2008
  "To allow Fee Amount to be inclusive of GST thus to eliminate cent
  collection for exam fee collection for external party"; 19/03/2008 "To show
  Exam fee amount correctly as SGMEXF added new fields, SXEGST, SXESTS, to
  reflect incl GST and not inclusive"; 14/11/2012 ".SSR - Added Examination
  collection with NO GST eg. ABRSM examination where collection on behalf for
  SSO"; 091215 (09/12/15) TAYLH "Set status as 'A' - load active rec first";
  210116 (21/01/16) TAYLH "Recompile due to SGMEXF add fields".
- Entry parameter: education user number (INNBR, 5-digit). Internal fields
  initialised: grade number 0, search date 0, screen size 14.
- Initialisation:
  - MENUCTL chain (record 1) for the system name.
  - DAT508 returns the system date with century; DAT507 converts it to
    day-month-year display; the numeric system date (SDATE) is kept for the
    "ended record" tests.
  - OPTIONS chain on key 7503: if present, the GST control code (CTLQAL) is
    moved to VCODE; if absent, VCODE is blank.
  - Subroutine RTRGST: INVDAT chain (record 1) gives the current date (DATCUR)
    and century (DATCEN); GETGST is called with the VAT code, century and
    date to return the GST rate; the rate (GSTRAT) is divided by 100 to form
    the program's GST factor (zero if no rate).
  - Exam grade status field set to 'A' (Active).
  - NEWOPT positions the files and loads the first page.
- Main loop (tag START): display the command-line screen (SCRN3) and the
  subfile control screen (SCRN1).
  - Cmd 01 (KA): reset the grade number and search date, end the program.
  - Status filter: any value other than 'A', 'I' or blank -> error message
    01, re-display.
  - CHG (02): NEWOPT (new position, clear subfile, load first page).
  - Rollup (03): NEWOPT + LDSFLE (re-position and load).
  - If the subfile has no lines (51), simply re-display.
- NEWOPT: the entered exam grade code is chained to the exam grade file
  (SGMGRDL1); if found, the grade's exam number is copied to the display code
  (INCDE), otherwise the display code is 0; the grade file is then positioned
  at the entered code (SETLL); the line counter is reset; the subfile is
  cleared and LDSFLE loads the first page.
- LDSFLE: starting from the saved position, for each exam grade record
  (SGMGRDL1) read: take its exam number and description, position the fee
  file (SGMEXF) at that exam number, and for each fee record: apply the status
  filter; format the exam start and end dates (DAT507, YMD to DMY); compute
  the displayed fee (sum of the four components, plus GST when the record's
  GST flag is 'N' or blank); flag the line when the record is ended (non-zero
  end date before the system date); write the line.
- Subroutines: NEWOPT, LDSFLE, RTRGST.

### 2.3 SXM517FM.DSPF (display file)

- DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24), PRINT (no print records used
  by the program).
- SCRN1 (SFLCTL over SCRN2): SFLSIZ 15, SFLPAG 14; CF01, ROLLUP(03) (active
  when file-end indicator 55 is off), CHANGE(02); KEEP, BLINK, OVERLAY;
  SFLRCDNBR = SFSTRT. Header: "SXM517" label, centred system name (CTLCTR),
  Date (SDATE), title "Examination Fee Enquiry -", Time. Search fields:
  "Exam Grade Code..:" (GRDCDE, 8-char entry, CHECK(ER)) with the grade
  internal code display (INCDE, edited Z); "Exam Grade Status:" (GSTS, 1-char
  entry) with the hint "( A=Active, I=Inactive, Blank=All -)". Column heads:
  Grade / Description / Date / Date (w.-GST) / Record Status.
- SCRN2 (SFL, KEEP): per line -- exam grade code (SXMGNM, red), exam
  description (EXMDSC, 33-char), fee start date (FEESDT, DDMMYYYY, pink), fee
  end date (ENDDTE, DDMMYYYY, blue), fee amount (TOTFEE, 6Y2, yellow, edited)
  and record status (SXESTS, 1-char).
- SCRN3: system control text (CTLSCR), "Cmd 01 = Return", "Roll Keys to Page",
  and the red 60-char error message line.
- ERR table: one message, number 01, "Please key in A=Active, I-Inactive or
  Blank only !".

## 3. Functional Specification

### 3.1 Start (from menu S565)
The CLP performs the SGM580 authority check (group 'SCH', level 1, program
'SXM517'); on failure it ends without any screen. On success it calls SXM517
with the education user number. SXM517 fetches the system name, the system
date and the current GST rate (OPTIONS key 7503 + INVDAT + GETGST), sets the
status filter to 'A', and loads the first page of the exam fee list.

### 3.2 Main screen
The subfile lists exam fee records. Each line shows: exam grade code, exam
description, fee start date (DDMMYYYY), fee end date (DDMMYYYY), the fee
amount (with GST where applicable) and the record status. The header shows
the system name, the title "Examination Fee Enquiry", the system date and
time, the entered exam grade code with its internal code, and the exam grade
status with the A/I/Blank hint.

### 3.3 Search (CHG key)
Entering an exam grade code and/or an exam grade status and pressing CHG
validates the status (A/I/blank only) and re-positions the list: the entered
grade code is chained to the exam grade file (the list starts at that
grade's fee records), and the first page is loaded with the status filter
applied. A grade code that does not exist starts the list at the first fee
record overall.

### 3.4 Rollup
The rollup key re-runs the positioning routine and loads the list again from
the start of the positioned exam grade (see BR-011 note and Section 23.4).

### 3.5 Exit (Cmd 01)
Cmd 01 resets the grade number and search date fields and ends the program
normally (return to menu).

## 4. Logical Application Structure

```
SXM517CL (CL, S565 entry)
  +-- SGM580 (authority check, group SCH, level 1, PRGNM SXM517)
  +-- SXM517 (RPG, main)
       |   +-- MENUCTL (system name, record 1)
       |   +-- DAT508 (system date with century)
       |   +-- DAT507 (date conversion YMD to DMY)
       |   +-- OPTIONS (key 7503, GST control code)
       |   +-- INVDAT (current date and century)
       |   +-- GETGST (GST rate)
       |   +-- SGMGRDL1 (exam grade list: CHAIN, SETLL, READ)
       |   +-- SGMEXF (exam fee records: SETLL, READ)
       +-- subroutines: NEWOPT, LDSFLE, RTRGST
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SXM517CL runs SGM580 for program 'SXM517' at minimum level 1 in group
   'SCH'; a cancelled check ends the CLP silently.
2. SXM517 initialises: system name (MENUCTL), system date (DAT508 + DAT507),
   GST rate (OPTIONS key 7503 -> INVDAT -> GETGST -> rate/100), status
   filter 'A'.
3. NEWOPT positions the exam grade file at the entered grade code (or the
   first grade) and LDSFLE loads the first page: for each grade, its fee
   records are read; the status filter skips records (A: skip inactive or
   ended; I: skip still-active; blank: keep all); the displayed fee is the
   sum of the four fee components plus GST when the record is not
   GST-inclusive; ended records are flagged for line attributes.
4. The user may: press CHG (validate status + re-position), press the rollup
   key (reload the list), or press Cmd 01 (reset fields, end).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Examination Fee Enquiry S565] --> B[SXM517CL: SGM580 authority check, group SCH, level 1]
    B -- cancelled --> Z[End, no screen]
    B -- OK --> C[SXM517: system name, system date, GST rate]
    C --> D[Defaults: status filter A, page size 14]
    D --> E{User action}
    E -- CHG with invalid status --> F[Error message 01, re-display]
    F --> E
    E -- CHG --> G[Chain and position exam grade file at entered grade]
    G --> H[Load fee records: status filter, fee sum, GST add when not inclusive, end-date flag]
    H --> E
    E -- rollup key --> G
    E -- Cmd 01 --> Y[Reset search fields, end]
```

## 6. Decision Logic

| # | Decision | Outcome | Source |
|---|---|---|---|
| D-1 | SGM580 cancellation code = 'OK'? | No: CLP ends without calling SXM517. Yes: call SXM517 with the education user number. | SXM517CL lines 21-23, 29-31 |
| D-2 | OPTIONS record 7503 found? | Yes: GST control code (CTLQAL) used. No: VAT code blank. | SXM517.RPG lines 70-72 |
| D-3 | INVDAT record 1 found? | Yes: current date and century used. No: date and century stay 0. | SXM517.RPG RTRGST lines 278-280 |
| D-4 | GST rate (GSTRAT) non-zero? | Yes: GST factor = rate/100. No: GST factor 0. | SXM517.RPG lines 76-80 |
| D-5 | Exam grade status other than A, I or blank? | Yes: error 01, re-display. No: continue. | SXM517.RPG lines 98-104 |
| D-6 | CHG key? | NEWOPT (re-position + first page). | SXM517.RPG lines 109-112 |
| D-7 | Rollup key? | NEWOPT + LDSFLE (re-position + load). | SXM517.RPG lines 117-121 |
| D-8 | Entered grade code chained to SGMGRDL1? | Yes: internal code displayed, position at that grade. No: internal code 0, position at first grade. | SXM517.RPG NEWOPT lines 146-150 |
| D-9 | Status filter 'A' and record inactive or ended? | Skip the record. | SXM517.RPG LDSFLE lines 180-193 |
| D-10 | Status filter 'I' and record still active? | Skip the record. | SXM517.RPG LDSFLE lines 197-209 |
| D-11 | Record GST flag 'N' or blank? | Displayed fee = component sum + component sum times GST factor. | SXM517.RPG lines 231-238 |
| D-12 | Record GST flag 'Y' or 'A'? | Displayed fee = component sum (GST-inclusive). | SXM517.RPG lines 240-246 |
| D-13 | Record end date non-zero and before system date? | "Ended" line indicator set. | SXM517.RPG lines 247-252 |
| D-14 | Cmd 01? | Reset grade number and search date, end. | SXM517.RPG lines 92-95 |

## 7. State Transitions

| State | Entry | Exit events |
|---|---|---|
| CLP authority check | Menu S565 entry | Cancelled (end) or OK (call SXM517) |
| Start defaults | Initialisation (date, GST, filter 'A') | CHG, rollup, Cmd 01 |
| Validation error | Invalid status entry | CHG (re-validate) |
| List displayed | NEWOPT + LDSFLE complete | CHG, rollup, Cmd 01 |

No persistent state changes: the module writes nothing.

## 8. Business Rules

Full list from `SXM517-Business-Rules-Wiki.md` (embedded in full):

### BR-001: Authority check is performed by the CLP
The CLP (SXM517CL) retrieves the signed-on user profile and calls the
authority program SGM580 with access group 'SCH', the user's education user
number, minimum level 1, and the program name 'SXM517'. If the returned
cancellation code is not 'OK', the CLP ends immediately without calling the
enquiry program.
Source: SXM517CL (lines 20-23, 29-31).

### BR-002: GST rate is taken from the system control options for the user
At start, the program chains the system options file (OPTIONS) on key 7503
to get the GST control code (CTLQAL): if a code is present it is used to
retrieve the GST rate; otherwise the VAT code is blank. The GST rate is then
looked up for the current date (and century) via the date-change table
(INVDAT) and the GST utility (GETGST); the resulting rate is divided by 100
to become the program's GST factor (zero if no rate is found).
Source: SXM517.RPG lines 70-80 and subroutine RTRGST (lines 273-292).

### BR-003: The exam grade status defaults to Active
The "Exam Grade Status" field is initialised to 'A' (Active) at start (change
09/12/15, "Set status as 'A' - load active rec first"), so the first screen
shows only active exam fee records. The user may change it to 'I' (Inactive)
or blank (All) and press CHG.
Source: SXM517.RPG line 82; SXM517FM.DSPF row 4.

### BR-004: Status values other than A, I or blank are rejected
If the Exam Grade Status field contains any character other than 'A', 'I' or
blank, the message "Please key in A=Active, I-Inactive or Blank only !" is
shown and the screen is re-displayed without a new search.
Source: SXM517.RPG lines 98-104; ERR table line 299.

### BR-005: Active filter skips inactive or ended records
When the status filter is 'A', each fee record is skipped if its record
status is 'I' (inactive) or if it has a non-zero end date that is earlier
than the system date (the record has ended).
Source: SXM517.RPG LDSFLE lines 180-193.

### BR-006: Inactive filter shows inactive or ended records
When the status filter is 'I', a fee record is shown if its record status is
'I'; records still active (not ended, i.e. zero end date or end date on/after
the system date) are skipped. When the filter is blank, no record is
skipped by the status filter.
Source: SXM517.RPG LDSFLE lines 197-209.

### BR-007: Ended records are flagged on the line
For every displayed record the program clears the "ended" indicator and then
sets it when the record has a non-zero end date earlier than the system date;
the display file uses this indicator to change the line attributes (the record
status column is displayed differently for ended records).
Source: SXM517.RPG lines 247-252; SXM517FM.DSPF (SXESTS output).

### BR-008: The displayed fee is the sum of four fee components
For each record the displayed fee starts as the sum of the exam fee, the
facilitator fee, the missing-fee component and the examination fee re-
collection component.
Source: SXM517.RPG lines 227-229.

### BR-009: GST is added only when the record is not GST-inclusive
If the record's GST-inclusive flag is 'N' or blank, the displayed fee is the
sum from BR-008 plus that sum multiplied by the GST factor (rounded to the
nearest cent). If the flag is 'Y' or 'A' (GST inclusive), the displayed fee is
the sum from BR-008 with no GST added. The 'Y'/'A' treatment covers the
change of 19/03/2008 which added the SXEGST and SXESTS fields to distinguish
GST-inclusive records, and the change of 14/11/2012 which added exam
collections with no GST (e.g. ABRSM examinations collected on behalf of SSO).
Source: SXM517.RPG lines 231-246; header comment block lines 12-27.

### BR-010: Search positions at the entered exam grade (or the first grade)
On a new search the entered Exam Grade Code is chained to the exam grade
file (SGMGRDL1): if the grade exists, the list starts at the fee records of
that grade (and the grade's internal code is shown); if not, the list starts
at the very first fee record overall. The CHG key triggers a new search; the
rollup key reloads the list.
Source: SXM517.RPG NEWOPT lines 144-157.

### BR-011: Page size is 14 lines
The subfile holds 15 records and displays 14 per page (SFLSIZ 15 / SFLPAG
14). The rollup key loads the next page. Note: in the staged source the rollup
handler re-runs NEWOPT (which re-positions the exam grade file at the start),
so pressing rollup reloads the list from the first fee record of the
positioned grade; see Known Gaps in the wiki and Section 23.4.
Source: SXM517FM.DSPF lines 30-31; SXM517.RPG line 52.

### BR-012: Read-only access to all files
The module performs only chains, keyed positioning and relative reads; no
write, update or delete exists in the staged source, and the program returns
no output values.
Source: SXM517.RPG file specs and operations.

### BR-013: Dates are stored year-month-day and shown day-month-year
The exam start date and exam end date are stored as numeric year-month-day
values and converted to day-month-year display format by DAT507. The header
date is the system date with century (DAT508).
Source: SXM517.RPG lines 60-68 and lines 211-225.

## 9. User Stories

Full list from `SXM517-User-Stories.md` (embedded in full):

### US-001 | View examination fees for an exam grade
As an **examination administration user**, I want to enter an exam grade code
and see the list of examination fee records for that grade, so that I can
check what fee applies for each exam record.

Acceptance Criteria:
- Given I open the module from the menu (after the authority check passes),
  when the first screen appears, then it shows the system name, the title
  "Examination Fee Enquiry", the system date and time, the Exam Grade Code
  and Exam Grade Status fields, and a subfile with 14 lines of exam fee
  records.
- Given I enter an exam grade code that exists and press CHG, when the new
  list loads, then it starts at the fee records of that exam grade and each
  line shows the fee start date, the fee end date, the exam grade code, the
  exam description, the fee amount and the record status.
- Given I enter an exam grade code that does not exist and press CHG, when
  the list loads, then it starts at the very first exam fee record overall.

### US-002 | Filter the list by exam grade status
As an **examination administration user**, I want to filter the displayed
exam fee records by exam grade status (default Active), so that I can focus
on active records, look at inactive records, or see everything.

Acceptance Criteria:
- Given the default status "A" is shown, when the list loads, then only
  records that are active (not inactive and not past their end date) are
  displayed.
- Given I set the status to "I" and press CHG, when the list loads, then
  inactive or ended records are displayed and still-active records are not.
- Given I clear the status to blank and press CHG, when the list loads, then
  all records are displayed.
- Given I set the status to any other character and press CHG, when the
  screen re-displays, then the message "Please key in A=Active, I-Inactive
  or Blank only !" is shown and the list is not re-loaded.

### US-003 | See the fee amount the way it is actually collected
As an **examination administration user**, I want the fee shown on each line
to reflect whether that exam record's fee is GST-inclusive, so that the
amount I see matches the amount that will actually be collected from the
student or the external party.

Acceptance Criteria:
- Given a record whose fee amount is not GST-inclusive (GST flag "N" or
  blank), when the line is displayed, then the fee shown is the sum of the
  exam fee, facilitator fee, missing fee and re-collection components plus
  the current GST rate applied to that sum.
- Given a record whose fee amount is GST-inclusive (GST flag "Y" or "A"),
  when the line is displayed, then the fee shown is the sum of the exam fee,
  facilitator fee, missing fee and re-collection components with no GST added.
- Given a record that has ended (its end date is before the system date),
  when the line is displayed, then its record status is shown with different
  line attributes from an active record.

### US-004 | Page through a long exam fee list
As an **examination administration user**, I want to press the rollup key to
see more lines when a list is longer than one screen, so that I can browse
the full list of fee records.

Acceptance Criteria:
- Given a list of fee records longer than 14 lines, when I press the rollup
  key, then the list reloads from the start of the positioned exam grade
  (the staged source re-runs the positioning routine; see Known Gaps in the
  business rules wiki).
- Given the rollup key, when the subfile has no more records, then the screen
  shows no lines.

### US-005 | Return to the menu cleanly
As an **examination administration user**, I want to press Cmd 01 to leave
the module, so that I can return to the menu without leaving a partial search
behind.

Acceptance Criteria:
- Given I am on the enquiry screen, when I press Cmd 01, then the internal
  search fields are reset (exam grade number and search date zeroed) and the
  program ends normally, returning to the menu.

### US-006 | Be stopped from using an invalid status entry
As an **examination administration user**, I want an on-screen message when I
enter an invalid exam grade status, so that I can correct my input without
guessing.

Acceptance Criteria:
- Given I enter a character that is not "A", "I" or blank in the Exam Grade
  Status field, when I confirm the screen, then the message "Please key in
  A=Active, I-Inactive or Blank only !" is shown in the message line.
- Given the error message is shown, when I correct the field to a valid value
  and re-confirm, then the message is cleared and the list is re-loaded.

## 9A. Embedded ERD (Business View)

Full content of `SXM517-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Exam Grade | SGMGRDL1 | Exam Grade Code | The list of exam grades the user can search; positions the search |
| Exam Fee Record | SGMEXF | Exam Number | The fee records shown on the subfile (start/end date, fee components, GST flag, status) |
| System Options | OPTIONS | Option key 7503 | Holds the GST control code (CTLQAL) |
| Date Change Table | INVDAT | Record 1 | Current date and century for the GST lookup |
| System Control | MENUCTL | Control key (record 1) | System name for the header and command line |

### 9A.2 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE ||--o{ EXAM_FEE_RECORD : "grade has"
    EXAM_FEE_RECORD }o--|| SYSTEM_OPTIONS : "GST code from"
    SYSTEM_OPTIONS ||--|| DATE_CHANGE_TABLE : "rate looked up with"
    SYSTEM_CONTROL ||--|| APPLICATION_SCREEN : "labels"

    EXAM_GRADE {
        string ExamGradeCode "Grade code entered on screen"
        int ExamNumber "Exam number, links to fee records"
        string ExamDescription "Exam description shown per line"
    }
    EXAM_FEE_RECORD {
        int ExamNumber "Exam number (key)"
        int ExamStartDate "Exam/fee start date, YMD"
        int ExamEndDate "Exam/fee end date, YMD, zero means open"
        decimal ExamFee "Exam fee component"
        decimal FacilitatorFee "Facilitator fee component"
        decimal MissingFee "Missing fee component"
        decimal ReCollectionFee "Exam fee re-collection component"
        string GSTInclusiveFlag "N or blank means add GST, Y or A means fee is inclusive"
        string RecordStatus "A active, I inactive"
    }
    SYSTEM_OPTIONS {
        int OptionKey "7503, GST control option"
        string GSTControlCode "CTLQAL, the VAT control code"
    }
    DATE_CHANGE_TABLE {
        int CurrentDate "System date with century"
    }
    APPLICATION_SCREEN {
        string ScreenLabel "Examination Fee Enquiry"
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Grade (SGMGRDL1)

The physical file definition is not staged; the fields below are the business
meaning of the fields used by the program and display file.

| Field | Type | Business meaning |
|---|---|---|
| Exam Grade Code (GRDCDE) | 8-char | Grade code entered on screen; the CHAIN/SETLL key |
| Exam Number (SXMGNU) | 6-digit | The exam number; links the grade to its fee records |
| Exam Description (SXMGDS) | 33-char | Exam description shown on each subfile line |

The exam grade code is the key used by the search (CHAIN then SETLL).
Whether this file is a per-user list keyed partly on the user number is not
provable from the staged source (see Known Gaps).

#### 9A.3.2 Exam Fee Record (SGMEXF)

The physical file definition is not staged; the fields below are the business
meaning of the fields used by the program and display file.

| Field | Type | Business meaning |
|---|---|---|
| Exam Number (SXMGNU) | 6-digit | Key; links the fee record to its exam grade |
| Exam Start Date (SXEEDT) | 8-digit | Exam/fee start date (YYYYMMDD; shown DDMMYYYY) |
| Exam End Date (SXENDT) | 8-digit | Exam/fee end date (YYYYMMDD; zero means open-ended; shown DDMMYYYY) |
| Exam Fee (SXEEXM) | decimal | Exam fee component |
| Facilitator Fee (SXEFAC) | decimal | Facilitator fee component |
| Missing Fee (SXEMIS) | decimal | Missing fee component |
| Re-collection Fee (SXEEXR) | decimal | Exam fee re-collection component |
| GST Inclusive Flag (SXEGST) | 1-char | N or blank: add GST to the displayed fee; Y or A: fee is GST-inclusive (added 19/03/2008) |
| Record Status (SXESTS) | 1-char | A = active, I = inactive (added 19/03/2008) |

#### 9A.3.3 System Options (OPTIONS)

Shared control options file. Key 7503 holds the GST control code (CTLQAL);
if absent the VAT code used for the GST lookup is blank.

| Field | Type | Business meaning |
|---|---|---|
| Option Key | 4-digit | 7503 = GST control option |
| GST Control Code (CTLQAL) | 2-char | VAT control code passed to the GST lookup |

#### 9A.3.4 Date Change Table (INVDAT)

| Field | Type | Business meaning |
|---|---|---|
| Record 1 key | 1-digit | Key 1 |
| Current Date (DATCUR) | 6-digit | System date (YMD) used for the GST lookup |
| Current Century (DATCEN) | 2-digit | Century (YMD-CENTRY) used for the GST lookup |

#### 9A.3.5 System Control (MENUCTL)

Definition staged in `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40-char | System name |
| CTLCTR | 40-char | System name, centred (displayed in the header) |
| CTLSCR | 78-char | Screen control text (displayed on the command line) |

### 9A.4 Relationship Descriptions

- **EXAM_GRADE ||--o{ EXAM_FEE_RECORD ("grade has")**: each exam grade carries
  an exam number; all fee records for that exam number form the list shown on
  the subfile (SETLL SGMEXF by exam number).
- **EXAM_FEE_RECORD }o--|| SYSTEM_OPTIONS ("GST code from")** and
  **SYSTEM_OPTIONS ||--|| DATE_CHANGE_TABLE ("rate looked up with")**: the GST
  control code from OPTIONS key 7503 and the current date/century from
  INVDAT are passed to the GST utility to obtain the rate applied to
  non-GST-inclusive fee records.
- **SYSTEM_CONTROL ||--|| APPLICATION_SCREEN ("labels")**: record 1 of the
  system control file provides the header name and command-line text.

### 9A.5 Key Design Notes

- The displayed fee is derived per record, not stored: the sum of four fee
  components, plus GST when the record's GST-inclusive flag is N or blank.
- "Ended" is derived from the exam end date (non-zero and before the system
  date) rather than stored; it drives both the status filter and the line
  attributes.
- The module is read-only against every file.
- The education user number passed by the CLP is declared in the entry list
  but not referenced in the staged RPG; any per-user scoping of the exam
  grade list would have to happen inside SGMGRDL1, which is not provable from
  the staged source.

### 9A.6 Known Gaps and Migration Notes

- SGMEXF and SGMGRDL1 definitions are not staged; field names, types and keys
  are from the RPG/DSPF usage.
- The full key structure of SGMGRDL1 (whether it includes a user number) is
  not provable from the staged source.
- The content of OPTIONS key 7503 and of the GST tables behind GETGST is not
  staged.
- Migration: the grade/fee structure maps to two related tables
  (exam_grade, exam_fee_record with exam_number as foreign key); the per-line
  fee derivation becomes a SQL expression or a stored computed column; the
  status filter becomes WHERE record_status / end-date predicates.

## 10. Validation Rules

| # | Rule | Message | Source |
|---|---|---|---|
| V-1 | Exam grade status: only 'A', 'I' or blank are accepted | "Please key in A=Active, I-Inactive or Blank only !" | SXM517.RPG lines 98-104; ERR 01 |

There is no separate validation of the exam grade code: a code that does not
exist simply starts the list at the first grade (BR-010).

## 11. Business Objects

| Business object | Description |
|---|---|
| Exam Grade | One exam grade the user can search: grade code, exam number, description |
| Exam Fee Record | One fee record: dates, four fee components, GST-inclusive flag, status |
| Displayed Fee | The derived amount: component sum, plus GST when the record is not GST-inclusive |
| Status Filter | A (active) / I (inactive) / blank (all), applied per record |
| GST Factor | Current GST rate from the control options and date tables, as a fraction |

## 12. Database Analysis

### 12.1 SGMGRDL1 (Exam Grade list)
- Access: CHAIN by exam grade code (display the internal code when found);
  SETLL by exam grade code (position); READ ahead per grade.
- Read-only. Definition not staged (Not found in Appendix A).

### 12.2 SGMEXF (Exam Fee records)
- Access: SETLL by exam number; READ (relative) per record.
- Read-only. Definition not staged (Not found in Appendix A).

### 12.3 OPTIONS (System Options)
- Access: CHAIN on key 7503 (GST control code).
- Read-only in practice.

### 12.4 INVDAT (Date Change Table)
- Access: CHAIN record 1 (current date and century).
- Read-only in practice.

### 12.5 MENUCTL (System Control)
- Access: CHAIN record 1 (system name).
- Opened UC; read-only in practice.

### 12.6 ERD Diagram
See Figure 4 in Section 9A.2 (same diagram as `diagrams/fig4_erd.jpg`).

## 13. Data Flow

```
Menu (S565) --> SXM517CL: (none)
SXM517CL --> SGM580: 'SCH', signed-on user, level 1, program 'SXM517'
SGM580 --> SXM517CL: education user number (INNBR), cancellation code
SXM517CL --> SXM517: (INNBR)
MENUCTL --> SXM517: centred system name, command-line text
DAT508 --> SXM517: system date with century
DAT507 --> SXM517: formatted header date
OPTIONS --> SXM517: GST control code (key 7503)
INVDAT --> SXM517: current date and century
GETGST --> SXM517: GST rate (by code, century, date)
SGMGRDL1 --> SXM517: exam grade list (grade code, exam number, description)
SGMEXF --> SXM517: fee records (dates, fee components, GST flag, status)
SXM517 --> screen: subfile lines + header + error line
```

## 14. User Interface Analysis

### 14.1 SCRN1 (subfile control screen)
- Header: "SXM517" label, centred system name (CTLCTR), Date (SDATE), title
  "Examination Fee Enquiry -", Time.
- Search fields:
  - Exam Grade Code..: (GRDCDE, 8-char entry, CHECK(ER)) with the grade
    internal code display (INCDE, edited Z) at row 3;
  - Exam Grade Status: (GSTS, 1-char entry) with the blue hint
    "( A=Active, I=Inactive, Blank=All -)" at row 4.
- Column heads (two rows): Grade / Description / Date / Date (w.-GST) /
  Record Status, and Exam / Start / End / F-ee / Record.
- 14 subfile lines (SFLPAG 14); SFLRCDNBR = SFSTRT.
- Keys: CF01, ROLLUP(03) (active when file-end indicator 55 is off),
  CHANGE(02); KEEP, BLINK, OVERLAY.

### 14.2 SCRN2 (subfile record)
Per line: exam grade code (SXMGNM, 8-char, red), exam description (EXMDSC,
33-char), fee start date (FEESDT, DDMMYYYY, pink), fee end date (ENDDTE,
DDMMYYYY, blue), fee amount (TOTFEE, 6Y2, yellow, edited) and record status
(SXESTS, 1-char, white). Hidden fields: SXEEDT, SXENDT, WXMGNU.

### 14.3 SCRN3 (command line screen)
- System control text (CTLSCR).
- Prompts: "Cmd 01 = Return", "Roll Keys to Page".
- Red 60-char error message line (MSGLOC 24).

## 15. Reports

None. This module is an on-screen enquiry only; it produces no printed report
and no printer file. The display file has a PRINT keyword (standard) but no
print records are used by the program.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called program | Purpose | Where staged | Availability |
|---|---|---|---|
| SGM580 | Education-user authority check (in the CLP) | shared utility | Available (CTLSRC) |
| DAT508 | System date with century | shared utility | Available (CTLSRC) |
| DAT507 | Date conversion (YMD to DMY) | shared utility | Available (CTLSRC) |
| GETGST | GST rate for the given code/century/date | shared utility | Available (MMSRC) |

### 16.2 Display Files

| Display file | Record formats |
|---|---|
| SXM517FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (command line) |

## 17. Error Handling

- One message in the ERR table (number 01): shown in the red message line;
  the program re-displays the screen (does not end).
- CHAIN misses in the initialisation lookups (MENUCTL, OPTIONS, INVDAT)
  produce blank/zero defaults, not errors.
- No explicit file-error handling in the staged RPG.

## 18. Security

- Authority: SGM580 in the CLP with group 'SCH', minimum level 1, PRGNM
  'SXM517' (BR-001). A failing check ends the CLP silently with no screen.
- The education user number returned by SGM580 is passed to SXM517; in the
  staged RPG it is declared but not referenced (Section 23.4).
- All files are read-only in practice (BR-012).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S565: Examination Fee Enquiry] --> CL[SXM517CL]
    CL --> A5[SGM580 authority check]
    CL --> P[SXM517]
    P --> D8[DAT508]
    P --> D7[DAT507]
    P --> G[GETGST]
    P --> MC[MENUCTL CHAIN]
    P --> OP[OPTIONS CHAIN 7503]
    P --> IV[INVDAT CHAIN 1]
    P --> GD1[SGMGRDL1 CHAIN, SETLL, READ]
    P --> EXF[SGMEXF SETLL, READ]
```

| Caller | Callee | Purpose |
|---|---|---|
| Menu (S565) | SXM517CL | Entry |
| SXM517CL | SGM580 | Authority check (SCH, 1, SXM517) |
| SXM517CL | SXM517 | Main enquiry (education user number) |
| SXM517 | DAT508 / DAT507 / GETGST | Date and GST utilities |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM517CL] --> A5[SGM580]
    CLP --> RPG[SXM517.RPG]
    RPG --> DSPF[SXM517FM display file]
    RPG --> GD1[SGMGRDL1]
    RPG --> EXF[SGMEXF]
    RPG --> MC[MENUCTL]
    RPG --> OP[OPTIONS]
    RPG --> IV[INVDAT]
    RPG --> UTIL[DAT508, DAT507, GETGST]
```

## 21. Logical Architecture

A single-level subfile enquiry with a two-file (grade list to fee records)
nested read and a per-line fee derivation (four components plus conditional
GST). The GST rate is resolved once at start from the control options, the
date-change table and the GST utility, and applied per record according to
the record's GST-inclusive flag. No writes, no line actions other than paging
and exit.

## 22. Diagram Index

| Figure | Topic | Location in this doc |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Section 9A.2 |

## 23. Technical Observations

### 23.1 Code Complexity
Low-moderate: 299 lines, three subroutines (NEWOPT, LDSFLE, RTRGST), one
status filter, one derived-fee computation per line.

### 23.2 Notable Patterns
- Two-level nested read (grade list SGMGRDL1 -> fee records SGMEXF by exam
  number) with an inner relative read loop.
- Per-line derived amount (component sum + conditional GST) instead of a
  stored total.
- End-date-driven "ended" state (non-zero end date before the system date)
  used both by the status filter and the line attributes.
- Standard CLP authority pattern (SGM580, group 'SCH', level 1, PRGNM).

### 23.3 Missing Documentation
- SGMEXF and SGMGRDL1 definitions not staged (marked Not found).
- The content of OPTIONS key 7503 and of the GST tables behind GETGST is not
  staged; only the lookup pattern is provable.

### 23.4 Commented-out / removed code
- SXM517.RPG: the line-count limit of the page-load loop ("1 DO SCRNSZ") is
  commented out; the loop instead runs until the grade file is exhausted and
  the display is capped by SFLPAG (14 lines).
- SXM517.RPG: the direct SGMEXF relative read inside the inner loop (line 259)
  is commented out; the loop continues via the AGAIN tag instead.
- SXM517.RPG: an older GST line ("Z-ADD TOTAMT ORIAMT 72") is commented out
  and replaced by the current XXXGST/WXXGST computation.
- Behavioural quirk (not commented code): the rollup handler (03) calls NEWOPT
  and LDSFLE; NEWOPT resets the line counter and re-positions the grade file
  at the start, so rollup reloads the list from the first fee record of the
  positioned grade. Whether this is intended cannot be determined from the
  staged source.
- The education user number (INNBR) passed by the CLP is declared in the
  entry list but not referenced anywhere else in the staged RPG; the role of
  the per-user grade list SGMGRDL1 (if any) is therefore not provable.
- Header changes are recorded in the RPG comment block (25/01/2008,
  19/03/2008, 14/11/2012, 091215, 210116); the DSPF was last saved
  14/11/2012 (SD timestamp in the A*%%TS line).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Purpose | Mark |
|---|---|---|
| SGMGRDL1 | Exam grade list (positions the search) | Not found (definition not staged; usage confirmed in RPG) |
| SGMEXF | Exam fee records | Not found (definition not staged; usage confirmed in RPG) |
| OPTIONS | System options (GST control code, key 7503) | Available (staged) |
| INVDAT | Date change table | Available (staged) |
| MENUCTL | System control | Available (CTLSRC; definition staged) |

### A.2 Programs

| Program | Purpose | Mark |
|---|---|---|
| SXM517 | Main program | Available |
| SXM517CL | CLP (this entry) | Available |
| SGM580 | Authority check | Available (CTLSRC) |
| DAT508 | System date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| GETGST | GST rate lookup | Available (MMSRC) |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM517FM | Available |

### A.4 Printer Files
None.

### A.5 Summary
- Staged and read: 3 module files + 1 file definition from the shared library
  area (MENUCTL.pf); OPTIONS and INVDAT staged.
- Not found: SGMEXF, SGMGRDL1 definitions.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SXM517.RPG | 299 | 01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517.RPG |
| SXM517CL.CLP | 31 | 01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517CL.CLP |
| SXM517FM.DSPF | 97 | 01_SOURCE_FILE\SXM517_Exam_Fee_Enquiry\SXM517FM.DSPF |
| MENUCTL.pf | (def) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2, md-only generation for S565 from staged source |

## Appendix D: Program Call Matrix

### From SXM517CL.CLP
| Call target | Purpose | Where staged |
|---|---|---|
| SGM580 | Authority check (SCH, level 1, PRGNM SXM517) | CTLSRC |
| SXM517 | Main enquiry (education user number) | This module's folder |

### From SXM517.RPG
| Call target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date with century | CTLSRC |
| DAT507 | Header date and per-line date conversion (YMD to DMY) | CTLSRC |
| GETGST | GST rate (VAT code, century, date) | MMSRC |
