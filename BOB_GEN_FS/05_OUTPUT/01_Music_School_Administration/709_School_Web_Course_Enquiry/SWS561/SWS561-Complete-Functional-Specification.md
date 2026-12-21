# SWS561 -- School Web Course Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Document |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A (Embedded ERD) and Section 12.4 |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (embedded full Business Rules Wiki)
9. User Stories (embedded full User Stories)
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

The School Web Course Enquiry module (S No 709) is a read-only interactive subfile
enquiry over the school web course schedule records. An authorised school user (school
user group 'SCH', minimum level 1) opens the module from the Music School
Administration menu; the controller runs the standard school user authority check
(SGM580) and only then starts the enquiry program. The user chooses a starting course
code and a status filter (Active / Inactive / blank-for-all), browses the resulting
list of web course rows (course code, description, opening date, closing date), and
can either mark a row X (select record, ends the module with the course code handed
back to the controller) or mark a row I (open the course details enquiry program
SWS584 for that row).

The module is the enquiry side of the SWS5xx web-schedule family (sibling S705
School Web Courses Entry maintains the web schedule data; sibling S710 lists the web
class schedules to upload). This module updates no file.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| SWS561CL.CLP | CL controller | 26 | 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry |
| SWS561.RPG | RPG OPM | 247 (95 lines commented, column 7 '*'; 0 lines column 7 '-') | 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry |
| SWS561FM.DSPF | DDS display file | 104 | 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry |

No companion JQ, PRTF or LF members are staged for this module. No batch job is
submitted anywhere in the staged source.

### 1.2 Scope

In scope: everything the three staged files do, end to end. Out of scope / not
provable: the behaviour of SWS584 (details enquiry, not staged); the complete key
layout and field lists of SGMWCH and SGMCCTL1 (file definitions not staged); the
exact menu option number (not present in the staged source). Where a behaviour
cannot be proven from the staged source, this document states exactly: "Unable to
determine from source code."

## 2. Program Overview

### 2.1 SWS561CL (CL controller, 26 lines)

Declares nine working variables (user ID, minimum level = 1, user number, program
name = 'SWS561', cancel code, and others), retrieves the signed-on user ID, calls
SGM580 for the school user authority check, and if the check returns anything other
than 'OK' ends the program. Otherwise it calls SWS561 passing the user number and an
8-character course code variable (declared without an initial value, i.e. blank per
CL defaults). After the call the controller ends the program; it does not act on the
returned values. The CLP is smaller (1,342 bytes) than the family's usual CLPs: it
contains no opcode dispatch, no batch submission and no job-queue message call.

### 2.2 SWS561 (RPG OPM, 247 lines)

The interactive enquiry program. Opens and chains the screen header control file,
fetches today's date with century (DAT508) and converts it to the internal year-month
day numeric form (DAT507), presets the status filter to 'A' (Active), loads the first
subfile page, and then runs a main input loop. The loop re-validates the search
criteria (course code against the course master; status must be A, I or blank),
reloads the list when the criteria changed, and processes row selections: an invalid
marker raises an error, X writes the selected course code back and exits, I calls the
details enquiry (SWS584) and redisplay. Two subroutines (NEWOPT = reload list;
LDSFLE = load rows from the web course file) hold the loading logic. Cmd 01 (Return)
exits at any time. Four error messages are defined; one of them (message 2) is dead.

### 2.3 SWS561FM (DDS display file, 104 lines)

Three record formats. SCRN1 is the subfile control (selection screen): title, date
and time, start course code input with description, status input with the hint
"(A-Active, I-Inactive, Blank for all rec)", and the subfile control section
(SFLSIZ 14, SFLPAG 13, KEEP, BLINK, OVERLAY, CHANGE(02), CF01, CF09, ROLLUP(03)).
SCRN2 is the subfile row: selection marker, course code, description, opening date
(pink) and closing date, plus hidden working fields. SCRN3 is the command key legend
("Cmd 01 = Return", "I = Details Enquiry", "X = Select Record") and the red error
line. The file is defined as PRINT; the program contains no print processing.

## 3. Functional Specification

### 3.1 Controller: authentication and hand-off (SWS561CL)

1. The controller obtains the signed-on user ID.
2. It calls the school user authority program (SGM580) with access type 'SCH',
   minimum level 1, program name 'SWS561', and receives back the user number, the
   user's level, a cancel code, and a string/spell level.
3. If the cancel code is not 'OK', the program ends silently (return to menu).
4. Otherwise it calls the enquiry program (SWS561) with the user number and a blank
   initial course code, then ends. The returned values are not used.

### 3.2 Selection screen (SCRN1 / SCRN2 / SCRN3)

The screen shows (green-screen title: '       School Web Courses List    - Opening
    Closing  '):

- The standard screen header (filled from the screen header control record) and the
  current date and time at the top right.
- "Start From Course Code.:" -- an 8-character input field; when a valid code is
  entered, the course description from the course code master is shown beside it in
  pink.
- "Course Status..........:" -- a 1-character input field with the hint
  "(A-Active, I-Inactive, Blank for all rec)"; preset to A on first display.
- The course list (subfile, 14 rows): Sel | Course | Description | Opening Date |
  Closing Date.
- The command key legend: "Cmd 01 = Return", "X = Select Record",
  "I = Details Enquiry", and a red message line for errors.

### 3.3 List loading (NEWOPT / LDSFLE)

When the list (re)loads: the subfile is cleared and the web course file (SGMWCH) is
positioned at the start course code, or at the first record when the field is blank.
Records are then read in sequence to the end of the file. For each record the
status-window test is applied (see Section 6): with status A only records whose
schedule window covers today (or that have no closing date) pass; with status I only
records whose window does not cover today pass; with a blank status all records pass.
Accepted records are formatted (dates converted to day/month/year) and written to the
subfile. The original bounded read (up to 99 records) is commented out; no other
page-size guard is active (see Section 23).

### 3.4 Row actions

- Blank marker: the row is ignored.
- X: the selected course code is written back to the controller's course code
  variable and the program ends (return to menu).
- I: the details enquiry program (SWS584) is called with the user number, the
  selected course code and the current status choice; on return the marker is
  cleared and the list is redisplayed from the top.
- Any other character: the error "Please select by 'X' only !" is shown and the
  offending row is highlighted.

### 3.5 Exit paths

- Cmd 01 (F1, Return): ends the module at any time (house idiom; see Section 23.2).
- X selection: ends the module with the selected course code in the controller
  variable.
- After the details enquiry (I): the module does not end; it redisplay the list.

## 4. Logical Application Structure

The program is one interactive RPG with a GOTO-driven main loop and two subroutines:

- ENTRY: parameter list (user number, course code), screen header chain, date
  fetch/convert, filter preset, first list load, then the main loop.
- Main loop (START): reset per-round flags, display the legend and selection screen,
  validate course code (course master chain) and status, detect changed criteria
  (reload), then scan the subfile rows for selections (error / X / I handling), and
  repeat.
- NEWOPT (reload): clear the subfile, position the web course file at the start
  course code (or first record), and call LDSFLE.
- LDSFLE (load rows): sequential read to end of file, status-window filter, date
  formatting, row write; then reset the subfile record number for the next round.

Control passes upward only to the details enquiry (I selection) and back.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu option "School Web Course Enquiry" starts SWS561CL.
2. The controller runs the school user authority check (SGM580, 'SCH', level 1,
   'SWS561'). Failure ends the run silently.
3. The controller calls SWS561 with the user number and a blank course code.
4. SWS561 chains the screen header control, fetches today's date (DAT508 + DAT507),
   presets the status filter to Active, and loads the first list page from the first
   web course record.
5. The selection screen is displayed with the list.
6. On every user input the per-round flags and error line are reset, then:
   - a non-blank start course code is chained against the course master (description
     shown, or error and locked field);
   - the status choice is validated (A, I or blank, else error and locked field);
   - if the criteria changed, the list is reloaded (step 6 loops back);
   - otherwise each subfile row is scanned: an invalid marker errors; X hands the
     course code back and ends; I calls the details enquiry (SWS584), clears the
     marker and redisplays; blank rows are skipped.
7. Cmd 01 at any point ends the module. After I returns or after the row scan, the
   loop repeats at step 6.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: School Web Course Enquiry] --> B{School user check: group SCH, level 1, program SWS561}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Call enquiry with user number and blank course code]
    D --> E[Load screen header, get today's date, preset status to Active]
    E --> F[Load web course rows from start course code, apply status window test]
    F --> G[Show selection screen: start course code, status, course list]
    G --> H{User action}
    H -- Cmd 01 Return --> I[End module, return to menu]
    H -- Change course code or status, Enter --> J{Validate: code exists, status A or I or blank}
    J -- invalid --> G
    J -- valid --> F
    H -- Row marked X --> K[Write selected course code back to controller, end module]
    H -- Row marked I --> L[Call details enquiry SWS584, clear marker, redisplay list]
    L --> G
    K --> M[Done]
```

## 6. Decision Logic

| # | Decision | Condition | True Path | False Path |
|---|---|---|---|---|
| D1 | Authority check result | SGM580 cancel code = 'OK' | Call the enquiry program | End silently (return to menu) |
| D2 | Start course code entered? | Field not blank | Chain the course code master | Skip the course-master check; list starts at the first course |
| D3 | Course master chain found? | Record found | Show the course description beside the field | Clear description, error "Course Code is not exists !", lock the field |
| D4 | Status choice valid? | A, I or blank | Continue | Error "Status must be 'A'-Active, 'I'-Inactive or Blank for all.", lock the field |
| D5 | Search criteria changed? | Change indicator on (Enter after edit) | Reload the list, redisplay | Continue to row selection processing |
| D6 | Subfile contains rows? | At least one row loaded | Scan rows for selections | Skip selection processing, wait for next input |
| D7 | Row marker value | blank / X / I / other | skip / hand back and exit / call details enquiry / error "Please select by 'X' only !" and highlight row | -- |
| D8 | Status A window test | (closing date earlier than today AND closing date not zero) OR (opening date later than today) | Skip the record | Include the record |
| D9 | Status I window test | (opening date on/before today AND closing date on/after today) OR (opening date on/before today AND closing date zero) | Skip the record | Include the record |
| D10 | End of file reached? | Read reached end of web course file | Finish the loader | Read next record |

## 7. State Transitions

| State | Meaning | Entering Event |
|---|---|---|
| S0 Menu | Module not running | -- (menu shows the option) |
| S1 Initial display | List loaded (first course, status A preset) | Authority check passed |
| S2 Error display | Red message line shown, offending field or row locked | Validation or selection error (D3, D4, D7-other) |
| S3 Reloaded list | List reloaded with new criteria | Criteria change accepted (D5) |
| S4 Details enquiry | SWS584 running (behaviour not staged) | Row marked I (D7) |
| S5 Exit | Module ended, back to menu | Cmd 01, or X selection (course code handed back) |

Transitions: S0 -> S1 (auth OK); S1 -> S2 (invalid input); S2 -> S3 (correction,
valid); S1/S3 -> S4 (I selection); S4 -> S3 (details enquiry returns, marker
cleared); S1/S2/S3/S4 -> S5 (Cmd 01 or X selection). No data is written in any state.

## 8. Business Rules (embedded full Business Rules Wiki)

# School Web Course Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki records the business rules enforced by the School Web Course Enquiry module
(S No 709, called program SWS561CL). The module lets an authorised school user list the
school web course schedules, filter them by a starting course code and by an
Active / Inactive / All status choice, and either pick a course (X) or open the course
details enquiry (I) for a listed row.

Every rule below is traceable to the staged source files listed in the metadata table.
Where the staged source cannot prove a behaviour, the rule says exactly:
"Unable to determine from source code."

| Item | Value |
|---|---|
| Module | School Web Course Enquiry (S No 709) |
| Primary program | SWS561 (RPG OPM) |
| Controller | SWS561CL (CL) |
| Display file | SWS561FM (SCRN1 control / SCRN2 subfile / SCRN3 key legend) |
| Source folder | 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry |
| Source line counts | SWS561.RPG 247 lines (95 commented), SWS561CL.CLP 26 lines, SWS561FM.DSPF 104 lines |

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

---

## 1. System Overview

The School Web Course Enquiry module is the enquiry side of the school web schedule
family. A school web course record holds a course code, a description, and an opening
date / closing date pair that defines the window during which the course is offered on
the web. The module lists those records in course-code order, starting from a user
chosen course code, and lets the user narrow the list by "status" -- where the status
choice is interpreted through the schedule window against today's date (see BR-007,
BR-008, BR-009) rather than through a stored per-record flag.

| Program | Type | Purpose |
|---|---|---|
| SWS561CL | CL controller | Runs the school user authority check, then calls the enquiry program with the user number and an initial course code variable |
| SWS561 | RPG OPM | Interactive subfile enquiry: selection screen, course-code and status validation, web course list, X / I row actions |
| SWS561FM | DDS display file | SCRN1 (selection screen + subfile control), SCRN2 (subfile row), SCRN3 (command key legend and error line) |

The module is read-only: it updates no master file. The only write-back is the selected
course code returned to the controller's working variable (BR-014).

## 2. How to Access This Module

This module is offered as menu option "School Web Course Enquiry" (S No 709) in the
Music School Administration menu. Entry is protected by the standard school-user access
check (user group 'SCH', minimum access level 1, program name 'SWS561'); a user who
fails the check never sees the screen. All work runs in the same interactive job: no
batch job is submitted and no job-queue announcement is made.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 709) | (option number not confirmed from source) | SWS561CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SWS561-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Enquiry After the Access Check Passes | P0 | BR-001, BR-002, BR-003 |
| US-002 | List Web Courses From a Start Course Code | P0 | BR-004, BR-012 |
| US-003 | Filter the List by Active, Inactive or All | P0 | BR-006, BR-007, BR-008, BR-009 |
| US-004 | Confirm the Start Course Code Against the Course Master | P1 | BR-005 |
| US-005 | Select a Listed Course With X | P0 | BR-013, BR-014 |
| US-006 | Open the Details Enquiry With I | P0 | BR-013, BR-015 |
| US-007 | See a Clear Error Message and Correct the Locked Field | P1 | BR-005, BR-006, BR-013, BR-017 |
| US-008 | Leave the Module With Cmd 01 (Return) | P1 | BR-016 |

## 4. Business Rules

### BR-001: Access is gated by the school user authority check

The controller obtains the signed-on user ID, calls the school user authority program
(SGM580) with access type 'SCH', minimum level 1 and program name 'SWS561', and ends
the program silently (return to menu) unless the check returns 'OK'. The enquiry
program is only ever reached by an authorised user.

Source: SWS561CL.CLP lines 17-20 (RTVUSRPRF; CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL VALUE(1) ... 'SWS561' ...); IF &CANCOD *NE 'OK' THEN(GOTO CMDLBL(END))).

### BR-002: The controller hands over the user number and a blank initial course code

After the authority check passes, the controller calls the enquiry program with the
user number and an 8-character course code variable. That variable is declared without
an initial value; per CL language rules a character variable declared without a value
is blank, so the enquiry starts from the first course. After the program returns, the
controller ends the program without acting on the returned values.

Source: SWS561CL.CLP lines 4 (DCL &CRSEC LEN(8), no VALUE), 24 (CALL PGM(SWS561) PARM(&INNBR &CRSEC)), 26 (END: ENDPGM with no further use of the variables).

### BR-003: The enquiry starts with today's date and the Active status filter

On start, the module obtains the current system date with century (DAT508) and converts
it to the internal year-month-day numeric form used by all date comparisons (DAT507).
The course status filter is preset to 'A' (Active), so the first listing shows only web
courses whose schedule window covers today. The first listing page is loaded before the
screen is shown.

Source: SWS561.RPG lines 35-36 (CALL DAT508), 38-43 (working date initialised to zero then filled by DAT507 DMY to YMD), 49 (MOVEL 'A' STS), 50 (EXSR NEWOPT before first display).

### BR-004: The list loads from the start course code; blank starts at the first course

The web course records are read in course-code order from the position of the entered
"Start From Course Code.". If the field is blank, the read starts at the lowest course
code in the web course file (effectively the first course). The list therefore behaves
as a "from here" listing, not a free-text search.

Source: SWS561.RPG lines 157-161 (SETLL on SGMWCH by course code, or at low values when blank).

### BR-005: A non-blank start course code must exist in the course code master

When a start course code is entered, the module checks it against the course code
master and, on success, shows the course description beside the field as confirmation.
If the course code does not exist, the description is cleared, the error "Course Code
is not exists !" is shown, and the course code field is locked until corrected. (A
blank start course code is allowed; the former "must not be blank" check is commented
out -- see Known Gaps.)

Source: SWS561.RPG lines 70-81 (CHAIN SGMCCTL1; not found: clear description, error 3, lock field); commented-out lines 64-68 (former blank check).

### BR-006: The status choice is limited to Active, Inactive or blank

The course status selection must be 'A' (Active), 'I' (Inactive) or blank (all
records). Any other value shows the error "Status must be 'A'-Active, 'I'-Inactive or
Blank for all." and locks the status field until corrected.

Source: SWS561.RPG lines 83-89 (status not 'A' and not 'I' and not blank: error 4, lock field).

### BR-007: The Active filter shows web courses whose schedule window covers today

When the status filter is 'A', a web course row is included only when its opening date
is on or before today AND its closing date is on or after today, or the record carries
no closing date (zero). Records whose window has already closed, and records that have
not started yet, are excluded from the Active listing.

Source: SWS561.RPG lines 190-196 (skip record when closing date is earlier than today and not zero, or opening date is later than today).

### BR-008: The Inactive filter shows web courses whose window does NOT cover today

When the status filter is 'I', a web course row is included only when its schedule
window does not cover today: the course has ended (closing date before today), or it
has not started yet (opening date after today), including future courses with no
closing date. Records whose window currently covers today are excluded from the
Inactive listing.

Source: SWS561.RPG lines 198-205 (skip record when opening date is on or before today and closing date is on or after today, or opening date is on or before today and closing date is zero).

### BR-009: A blank status choice lists every record without window filtering

When the status field is blank, neither date-window test is applied and all web course
records from the start course code to the end of the file are listed, including expired
and not-yet-started courses.

Source: SWS561.RPG lines 190-205 (both window tests are entered only when the status is 'A' or 'I').

### BR-010: Each row shows the course code, description and formatted dates

Each subfile row shows the selection marker, the web course code, the 40-character
course description, the opening date and the closing date. The stored dates are
8-digit year-month-day numbers; the module converts both to day/month/year display
form before the row is shown.

Source: SWS561.RPG lines 207-223 (DAT507 YMD to DMY for opening and closing display dates; course code and description copied to the row); SWS561FM.DSPF lines 14-23 (row fields: selection, course code, opening date, closing date, description).

### BR-011: The loader has no active page-size limit; it reads to the end of the file

The list loader reads web course records sequentially from the start position and
writes every accepted record to the subfile until the end of the file. The original
bounded read loop (up to 99 records per load) and its loop terminator are commented
out, and no other page-size guard is active. The subfile holds 14 rows. What happens
to rows beyond the subfile capacity in this configuration is Unable to determine from
source code.

Source: SWS561.RPG lines 173 and 232 (bounded loop and its terminator commented out), 177-233 (unbounded read-to-end loop); SWS561FM.DSPF line 33 (SFLSIZ 14).

### BR-012: Changing the search criteria reloads the list

Pressing Enter after changing the start course code and/or the status choice re-runs
the validation chain and, if it passes, reloads the web course list from the new start
position. The status choice also changes which records pass the date-window test
(BR-007 to BR-009).

Source: SWS561FM.DSPF line 37 (CHANGE(02)); SWS561.RPG lines 96-99 (change detected: re-run loader, redisplay).

### BR-013: A row selection is valid only as X or I

The selection marker on a listed row must be blank, X (select record) or I (details
enquiry). Any other character is rejected: the error "Please select by 'X' only !" is
shown and the offending row is highlighted so it can be corrected. The command legend
on screen reads "X = Select Record" and "I = Details Enquiry".

Source: SWS561.RPG lines 108-116 (marker not blank, not X, not I: error 1, highlight row, redisplay); SWS561FM.DSPF lines 100 and 103 (legend text).

### BR-014: X selection ends the module with the selected course code

When a row is marked X, the selected web course code is written back into the
controller's course code variable and the program ends, returning to the menu. The
controller does nothing further with the returned value (it simply ends), so the
visible effect is that the enquiry finishes with that course held in the controller's
working variable.

Source: SWS561.RPG lines 118-122 (marker X: copy row course code into the parameter variable, go to exit); SWS561CL.CLP lines 24-26 (no further use of the returned value, ENDPGM).

### BR-015: I selection opens the course details enquiry

When a row is marked I, the module calls the details enquiry program (SWS584), passing
the user number, the selected web course code and the current status choice. After the
call returns, the selection marker on that row is cleared and the listing is
redisplayed from the top. The behaviour of the details enquiry itself is Unable to
determine from source code (SWS584 is not staged).

Source: SWS561.RPG lines 124-132 (marker I: CALL SWS584 with user number, row course code and status; clear marker; update row; redisplay).

### BR-016: Cmd 01 (Return) ends the module at any time

Pressing Cmd 01 (F1, Return) at any point ends the module and returns to the menu. The
screen legend explicitly advertises "Cmd 01 = Return".

Source: SWS561.RPG lines 59-62 (house idiom: KA DO -> clear start course code -> go to exit; same Cmd 01 handler pattern as SST957.RPG lines 82-86, commented there as "Cmd 01 = Return"); SWS561FM.DSPF line 98 (legend "Cmd 01 = Return").

### BR-017: Errors are shown on a red message line with the offending field locked

Errors are displayed on a red message line on the selection screen. Each redisplay
clears the previous error text and re-validates; the field that failed (course code or
status) is highlighted and locked until its value is corrected, and the row that
carried an invalid selection marker is highlighted.

Source: SWS561.RPG lines 56-57 (error indicators and message text cleared on each redisplay); SWS561.RPG E-spec line 20 with messages at lines 244-247 (ERR 1 20 70); SWS561FM.DSPF lines 19-20, 77-78, 85-87 (field highlight and lock attributes), 102 (red error line).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: School Web Course Enquiry] --> B{School user check: group SCH, level 1, program SWS561}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Call enquiry with user number and blank course code]
    D --> E[Load screen header, get today's date, preset status to Active]
    E --> F[Load web course rows from start course code, apply status window test]
    F --> G[Show selection screen: start course code, status, course list]
    G --> H{User action}
    H -- Cmd 01 Return --> I[End module, return to menu]
    H -- Change course code or status, Enter --> J{Validate: code exists, status A or I or blank}
    J -- invalid --> G
    J -- valid --> F
    H -- Row marked X --> K[Write selected course code back to controller, end module]
    H -- Row marked I --> L[Call details enquiry SWS584, clear marker, redisplay list]
    L --> G
    K --> M[Done]
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Start course code must exist in the course code master (when not blank) | Start From Course Code | "Course Code is not exists !" shown; description cleared; field locked; list not reloaded |
| Course status must be A, I or blank | Course Status | "Status must be 'A'-Active, 'I'-Inactive or Blank for all." shown; field locked; list not reloaded |
| Row selection marker must be blank, X or I | Sel marker on a listed row | "Please select by 'X' only !" shown; offending row highlighted |
| Blank start course code is allowed (legacy "must not be blank" check commented out) | Start From Course Code | No error; list starts at the first course. The legacy message "Course Code must not be blank !" is defined but never shown |

## 7. Data Entities

| Business Entity | Physical File | Role in this module |
|---|---|---|
| School Web Course | SGMWCH | Read sequentially from the start course code; supplies course code, description, opening date, closing date, status, sequence number for each listed row |
| Course Code Master | SGMCCTL1 | Chained (read) to verify the entered start course code and to display its description |
| Screen Header Control | MENUCTL | Chained once at start to fill the standard screen header; not found case is not tested (see Known Gaps) |

No entity is updated by this module.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority level check (called by the controller with 'SCH', level 1, 'SWS561') | Available (CTLSRC, staged in 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT508 | Current system date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD for the working date; YMD to DMY for row display) | Available (CTLSRC) |
| SWS584 | Course details enquiry (called on I selection with user number, course code, status) | Not found |

### Database Files Used

| File | Purpose | Availability |
|---|---|---|
| SGMWCH | School web course schedule records (read-only, keyed sequential access) | Not found (file definition not staged; fields inferred from usage) |
| SGMCCTL1 | Course code master (read-only, keyed) | Not found (file definition not staged; fields inferred from usage) |
| MENUCTL | Screen header control record | Available (CTLSRC) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user authority check: group 'SCH', minimum level 1, program 'SWS561' | Performed in the controller (SGM580); failure ends the run silently with no message |
| List web courses | Same as above | No per-record or per-school restriction visible in the staged source |
| Select a course (X) or open details (I) | Same as above | No additional check in the staged source |

Risk note: the authority check is performed once in the controller before the enquiry
program starts; the enquiry program itself performs no further security check. The
program name passed to the authority check is the module's own name ('SWS561'), with
no cross-name quirk.

## 10. Error Messages

All messages are displayed on the red message line (screen position line 21, column 8).

| Message (verbatim from source) | When Shown |
|---|---|
| Please select by 'X' only ! | A listed row carries a selection marker that is not blank, X or I |
| Course Code must not be blank ! | Defined in the source but never displayed -- the validation that would show it is commented out (see Known Gaps) |
| Course Code is not exists ! | The entered start course code is not found in the course code master |
| Status must be 'A'-Active, 'I'-Inactive or Blank for all. | The course status selection is something other than A, I or blank |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Details enquiry not staged | The program opened by the I selection (SWS584) is not in the staged source; its screen and rules are Unable to determine from source code | US-006 |
| No active page-size limit | The loader reads web course records to the end of the file; the 99-row bounded loop is commented out. With a broad filter (blank status) the 14-row subfile may receive far more rows than it holds; behaviour on overflow is Unable to determine from source code | US-002, US-003 |
| Screen header chain failure unhandled | If the screen header control record cannot be chained at start, the program continues without reporting the failure (house pattern shared with sibling modules) | US-001 |
| Dead error message | "Course Code must not be blank !" is defined but unused after its validation was commented out; a blank start course code is now valid | US-002, US-004 |
| Unhandled Cmd 09 | The display file enables Cmd 09 (F9) on the selection screen, but the program contains no handler for it; its effect is Unable to determine from source code | US-007 |
| File definitions not staged | SGMWCH and SGMCCTL1 physical file definitions are not staged; key layout and complete field lists are inferred from program usage only | US-002 |
| Controller discards the X selection | The controller receives the selected course code back but ends the program without using it; any downstream use of that value is Unable to determine from source code | US-005 |
| Status semantics are window-based | "Active" and "Inactive" are computed from the schedule window versus today, not from a stored flag; a stored status field on the web course record exists in the source but is only referenced in commented-out code | US-003 |
| Staging artifact | 14 high bytes (change-mark bytes) occur in the sequence-number area of the staged RPG file; they carry no business meaning | All |

## 12. Considerations for Modernisation

1. Replace the indicator-driven main loop and GOTO-based flow with structured
   navigation (per-action handlers) so that dead or commented-out branches cannot be
   mistaken for live logic.
2. Adopt native date data types and eliminate the 8-digit numeric dates and the
   DAT507 / DAT508 conversion calls.
3. Restore an explicit page-size guard (or standard subfile paging) in the loader; the
   commented-out 99-row loop shows the original design intent.
4. Remove dead code: the commented-out blank-course-code check, the unused error
   message 2, the unhandled Cmd 09 command, and the unused course-number working
   fields.
5. Handle the screen header chain failure explicitly (the not-found case is currently
   ignored).
6. Either give the controller a purpose for the X-selection return value or drop the
   parameter hand-back.
7. Clarify the Active / Inactive semantics: if a stored status flag on the web course
   record is meant to drive the filter, re-enable and document it; otherwise document
   the window-based definition as the business rule.
8. Re-stage or obtain the SWS584 details-enquiry source and the SGMWCH / SGMCCTL1 file
   definitions before refactoring the hand-off or the list loading.

## 9. User Stories (embedded full User Stories)

# School Web Course Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the School Web Course Enquiry module
(S No 709, controller SWS561CL, program SWS561). The module is a read-only subfile
enquiry over the school web course records: the user chooses a starting course code
and a status filter (Active / Inactive / All), browses the resulting list, and can
select a row (X) or open the course details enquiry (I) for a row.

Stories are written in plain business language. Acceptance criteria are testable
against the staged source behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | School Web Course Enquiry (S No 709) |
| Primary Program | SWS561 |
| Controller | SWS561CL |
| Menu | Music School Administration -- "School Web Course Enquiry" (option number not confirmed from source) |
| Access Level | School user group 'SCH', minimum level 1 (SGM580 check in the controller) |
| Source Files | SWS561.RPG (247 lines), SWS561CL.CLP (26 lines), SWS561FM.DSPF (104 lines) in 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authorised entry, safe start-up state |
| Epic 2: Searching and Filtering Web Courses | US-002, US-003, US-004 | Start course code, status window filter, course master confirmation |
| Epic 3: Selecting a Web Course | US-005, US-006 | X select-record hand-back, I details enquiry |
| Epic 4: Error Handling and Navigation | US-007, US-008 | Red error line with locked fields, Cmd 01 exit |

## How to Access This Module

The user selects the menu option "School Web Course Enquiry" (S No 709) from the
Music School Administration menu. The controller first runs the school user authority
check (group 'SCH', minimum level 1, program 'SWS561'); only then does the enquiry
screen appear. All processing is interactive -- no batch job is submitted.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 709) | (option number not confirmed from source) | SWS561CL |

## Epic 1: Access and Security

### US-001 | Open the Enquiry After the Access Check Passes

**As a** school administration user
**I want to** open the School Web Course Enquiry and have the system verify my access
before anything is shown
**So that** only authorised education users can browse web course schedules

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I am signed in to the system, when I select "School Web Course Enquiry", then
  the controller obtains my user ID and runs the school user authority check with
  access type 'SCH', minimum level 1 and program name 'SWS561'.
- Given the check does not return 'OK', when I select the menu option, then no screen
  is shown and control returns to the menu silently.
- Given the check returns 'OK', when I select the menu option, then the selection
  screen appears with today's date, the command key legend, and the course list loaded
  from the first course with the status filter preset to Active.
- Given the module is open, when I observe the screen header area, then it is filled
  from the standard screen header control record.

Business Rules Covered: BR-001, BR-002, BR-003

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Key Entry / Detail. Fields visible: Date (top right), Time, Start From Course
Code, with the course description shown beside it, Course Status with the hint
'(A-Active, I-Inactive, Blank for all rec)', and the course list with columns Sel,
Course, Description, Opening Date, Closing Date. Action keys: Cmd 01 = Return, X =
Select Record, I = Details Enquiry.

Notes for Business Owners: the controller passes my user number into the enquiry and
also passes an initial course code variable that it never sets (it is blank), so every
session starts at the first course. The screen header chain failure is not handled:
if the header record is missing the module still opens.

## Epic 2: Searching and Filtering Web Courses

### US-002 | List Web Courses From a Start Course Code

**As a** school administration user
**I want to** start the list from a course code of my choice
**So that** I can jump straight to the part of the web course list I need instead of
browsing from the beginning

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the selection screen is open, when I type a course code into Start From Course
  Code and press Enter, then the list is loaded from that course code forward, in
  course code order.
- Given I leave Start From Course Code blank and press Enter, when the list loads,
  then it starts at the very first course in the web course file.
- Given a broad filter (for example status blank), when the list loads, then the
  loader reads web course records to the end of the file; the on-screen subfile holds
  14 rows and the effect of loading more rows than that is not provable from the
  staged source (see Known Gaps).

Business Rules Covered: BR-004, BR-011, BR-012

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Key Entry. Fields: Start From Course Code (8 characters, underlined input
position). Action keys: Enter reloads, Cmd 01 returns to menu.

### US-003 | Filter the List by Active, Inactive or All

**As a** school administration user
**I want to** choose Active, Inactive or blank for the course status
**So that** I can see either the web courses that are live right now, the ones that
are not, or everything

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I choose status A (Active) and press Enter, when the list loads, then it
  contains only courses whose opening date is on or before today and whose closing
  date is on or after today, plus courses that have no closing date; courses whose
  window has ended or has not started are excluded.
- Given I choose status I (Inactive) and press Enter, when the list loads, then it
  contains only courses whose schedule window does not cover today (already ended, or
  not yet started, including future courses with no closing date).
- Given I leave the status blank and press Enter, when the list loads, then no date
  window test is applied and all courses from the start code are listed.
- Given I type any other character in the status field and press Enter, when the
  screen is redisplayed, then the message "Status must be 'A'-Active, 'I'-Inactive or
  Blank for all." is shown in red and the status field is locked.
- Given the screen opens, when I look at the status field, then it already contains
  A (Active) as the default.

Business Rules Covered: BR-006, BR-007, BR-008, BR-009

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Key Entry. Field: Course Status (1 character) with the on-screen hint
'(A-Active, I-Inactive, Blank for all rec)'.

Notes for Business Owners: Active/Inactive is computed from the schedule window
versus today's date; it is not read from a stored status flag.

### US-004 | Confirm the Start Course Code Against the Course Master

**As a** school administration user
**I want to** see the course description when I type a start course code
**So that** I can confirm I am starting from the right course before browsing

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given I type a course code that exists in the course code master and press Enter,
  when the screen is redisplayed, then the course description is shown beside the field.
- Given I type a course code that does not exist and press Enter, when the screen
  is redisplayed, then the message "Course Code is not exists !" is shown in red, the
  description is cleared, and the course code field is locked for correction.
- Given I leave the course code blank, when I press Enter, then no course-master
  check is made and the list simply starts at the first course.

Business Rules Covered: BR-005

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Key Entry. Fields: Start From Course Code (input), course description (display,
shown in pink beside the field).

## Epic 3: Selecting a Web Course

### US-005 | Select a Listed Course With X

**As a** school administration user
**I want to** mark a listed row with X and finish
**So that** the selected course code is handed back and the enquiry ends

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the course list is displayed, when I type X in the Sel position of a row and
  press Enter, then the selected course code is written back to the controller's
  course code variable and the program ends, returning to the menu.
- Given the controller receives the value back, when it ends, then it performs no
  further action with it (no further screen, no batch job, no message).

Business Rules Covered: BR-013, BR-014

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Detail. Field: Sel (1 character, first column of each row). Action key: legend
"X = Select Record".

Notes for Business Owners: the hand-back value is currently discarded by the
controller; if a future caller is expected to use it, that must be confirmed with the
business owner.

### US-006 | Open the Details Enquiry With I

**As a** school administration user
**I want to** mark a listed row with I
**So that** I can open the full details of that web course and then return to the
list

Priority: P0 | Confidence: Medium

Acceptance Criteria:
- Given the course list is displayed, when I type I in the Sel position of a row and
  press Enter, then the details enquiry program (SWS584) is called with my user
  number, the selected course code and the current status choice.
- Given the details enquiry returns, when the list is redisplayed, then the selection
  marker on that row is cleared and the list starts again from the top row.
- Given the staged source does not contain SWS584, when I assess the details screen
  itself, then its behaviour is Unable to determine from source code.

Business Rules Covered: BR-013, BR-015

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Detail. Field: Sel (1 character, first column of each row). Action key: legend
"I = Details Enquiry".

## Epic 4: Error Handling and Navigation

### US-007 | See a Clear Error Message and Correct the Locked Field

**As a** school administration user
**I want to** see exactly what was wrong and have the offending field highlighted
**So that** I can correct my input quickly without guessing

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given I enter an invalid start course code, an invalid status, or an invalid row
  selection, when I press Enter, then a red message line on the selection screen shows
  the specific message ("Course Code is not exists !", "Status must be 'A'-Active,
  'I'-Inactive or Blank for all." or "Please select by 'X' only !").
- Given an error is shown, when the screen is redisplayed, then the previous message is
  cleared and the field that failed (or the row with the bad selection marker) is
  highlighted and locked until I correct it.
- Given I correct the field and press Enter, when all validations pass, then the list
  is reloaded and no message is shown.

Business Rules Covered: BR-005, BR-006, BR-013, BR-017

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Detail. Field: red error line (line 21 of the screen); highlighted/locked
fields per error.

Notes for Business Owners: the display file also enables Cmd 09 (F9) on this screen,
but the program has no handler for it; the effect of pressing F9 is not provable from
the staged source. A fourth message ("Course Code must not be blank !") is defined in
the source but can never be shown because its check is commented out.

### US-008 | Leave the Module With Cmd 01 (Return)

**As a** school administration user
**I want to** press Cmd 01 (F1, Return) at any point
**So that** I can abandon the enquiry and go back to the menu

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given the module is open at any point, when I press Cmd 01, then the module ends
  and control returns to the menu with no message and no data changed.
- Given I pressed Cmd 01, when I re-open the module, then the module starts fresh
  (first course, status preset to Active).

Business Rules Covered: BR-016

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Action key: legend "Cmd 01 = Return".

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Details enquiry source missing | SWS584 (opened by the I selection) is not staged; its screen, validations and data needs are Unknown -- documented as Unable to determine from source code | US-006 |
| No active page-size limit | The loader reads to the end of the file; the original 99-row bounded loop is commented out. The subfile holds 14 rows; overflow behaviour is not provable from the staged source | US-002, US-003 |
| File definitions not staged | SGMWCH and SGMCCTL1 file layouts are inferred from program usage; complete key and field definitions are not available | US-002, US-004 |
| X selection discarded | The controller receives the selected course code but ends without using it; downstream use is not provable | US-005 |
| Window-based status semantics | Active/Inactive are derived from the schedule window versus today, not a stored flag; business owners should confirm this matches the intended definition | US-003 |
| Unhandled Cmd 09 and dead message | F9 is enabled on screen but unhandled; the "must not be blank" message is defined but unreachable | US-007 |
| Screen header failure silent | If the screen header control record cannot be read, the module opens anyway without reporting it | US-001 |

## Considerations for Modernisation

1. Move the Active/Inactive decision into an explicit field or view so the business
   definition is visible in data, not only in program logic.
2. Add proper subfile paging (page size 13, next/previous page) with a visible
   guard, replacing the read-to-end loader.
3. Give the X selection a real destination (a hand-off to a maintenance or booking
   screen, or removal of the parameter) so the enquiry connects to downstream work.
4. Consolidate the red error line and field locking into a shared validation component
   shared with sibling enquiry modules.
5. Replace the CL controller's discarded return value with an explicit hand-off
   contract (or drop it).
6. Handle the screen header read failure with a user-visible message.
7. Remove dead code (unreachable message, unhandled F9, commented-out checks) to make
   the live behaviour self-evident.
8. Re-stage SWS584 and the SGMWCH/SGMCCTL1 file definitions to complete the data
   contract for this module.

## 9A. Embedded ERD (Business View)

# School Web Course Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** School Web Course Enquiry (SWS561CL / SWS561)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMWCH, SGMCCTL1, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Web Course | SGMWCH | Inferred: course code leading (list is positioned by course code; full key not staged) | Read-only source of every listed row: course code, description, opening date, closing date, status, sequence number |
| Course Code Master | SGMCCTL1 | Inferred: course code (chained by the 8-character start course code) | Read-only validation of the entered start course code; supplies the course description |
| Screen Header Control | MENUCTL | Fixed control record (chained by constant) | Fills the standard screen header area once at start; not a business master |

This module updates no entity. All three files are opened read-only.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_WEB_COURSE {
        string web_course_code
        string course_description
        numeric opening_date
        numeric closing_date
        string status_code
        numeric course_sequence
    }
    COURSE_CODE_MASTER {
        string course_code
        string course_description
    }
    SCREEN_HEADER_CONTROL {
        string screen_title_header
    }
    SCHOOL_WEB_COURSE }o--|| COURSE_CODE_MASTER : "web course code refers to (inferred)"
    SCREEN_HEADER_CONTROL ..> SCHOOL_WEB_COURSE : "screen header control (chained at start)"
```

## 3. Entity Definitions

### 3.1 School Web Course (SGMWCH)

Read-only. Accessed by keyed sequential read: positioned at the start course code
(or the first record when the field is blank), then read in order to the end of the
file. Only the fields actually used by the staged program are listed; the complete
file definition is not staged.

| Field | Type | Business meaning |
|---|---|---|
| web course code | character (8 per the display copy; file definition not staged) | Identifies the web course; the list is ordered by it and can be started from any existing code |
| course description | character (40 per the display copy; file definition not staged) | Shown in the Description column of each row |
| opening date | packed numeric (8,0 per the display copy) | Schedule start date, stored as a year-month-day number; shown on screen as day/month/year |
| closing date | packed numeric (8,0 per the display copy) | Schedule end date, year-month-day number; zero means the course has no closing date (open-ended) |
| status code | character (length not staged; compared with 'A' in commented-out code only) | Stored status of the web course; not referenced by any active line of the staged program |
| course sequence number | packed numeric (6,0 per the display copy) | Sequence/number on the record; held in a hidden display field but unused by the active code |
| row opening date (hidden copy) | packed numeric (8,0), hidden | Working copy of the row's opening date; populated when the row is written so selection actions can act on the row without re-reading the file |
| row closing date (hidden copy) | packed numeric (8,0), hidden | Working copy of the row's closing date; populated when the row is written |

### 3.2 Course Code Master (SGMCCTL1)

Read-only. Chained by the start course code entered on the selection screen.

| Field | Type | Business meaning |
|---|---|---|
| course code | character (8 per use; file definition not staged) | Chained key; the entered start course code is looked up here |
| course description | character (40 per the display copy) | Shown beside the start course code field as confirmation of the chosen course |
| course number (commented-out usage only) | not determinable from source code | Appears only in commented-out lines of the staged program; no active use |

### 3.3 Screen Header Control (MENUCTL)

Read-only control file (shared utility, Available CTLSRC). Chained once at program
start to fill the screen header; the not-found case is not tested by the program.

| Field | Type | Business meaning |
|---|---|---|
| screen title header | character (length not staged) | Standard header text displayed at the top left of the screen |
| command key control | character (length not staged) | Second control field referenced by the command key legend screen area |

## 4. Relationship Descriptions

1. **School Web Course refers to Course Code Master (inferred).** Each web course
   row carries a course code, and the module validates the entered start course code
   against the course code master and displays its description. The two files are not
   explicitly keyed together in the staged source (no file definitions are staged and
   no join is coded), so the relationship is inferred from program usage: the web
   course code domain is expected to be a subset of the course master codes.
2. **Screen Header Control headers the enquiry screen (control relationship).** The
   control record is chained once at start purely to populate the screen header area.
   It is a display concern, not a business relationship, and carries no data about
   any web course.

No relationship is written by this module.

## 5. Key Design Notes

- **Numeric dates.** Both schedule dates are stored as 8-digit year-month-day
  numbers (packed 8,0) and converted to day/month-year display form by the shared
  date-conversion utility before a row is shown. A closing date of zero is a
  deliberate "no closing date" sentinel used by the Active / Inactive window test.
- **Window-based status.** The Active / Inactive filter compares the schedule window
  (opening date, closing date) against today's date; the stored status code field is
  not used by any active line of the staged program (its only reference is
  commented out).
- **Positioned sequential access.** The list uses a keyed positioning read at the
  start course code followed by an unbounded sequential read to the end of the file;
  the bounded (99-record) loop present in the source is commented out. The subfile
  holds 14 rows.
- **Read-only module.** No file is opened for update; the only data leaving the
  program is the selected course code returned to the controller variable.
- **Subfile display copies.** The subfile row carries a visible course-code copy and
  hidden opening-date / closing-date copies, all populated when the row is written, so
  that selection actions can act on the row without re-reading the file. The original
  X-selection hand-back read the file field directly; it was replaced by the row copy
  and commented out (Functional Specification section 23.3).

## 6. Known Gaps and Migration Notes

- SGMWCH and SGMCCTL1 physical file definitions are NOT staged: key layouts, field
  lengths and additional fields are inferred from program usage only. Mark: Not
  found (definitions).
- MENUCTL is a known-available shared utility file (CTLSRC); its field lengths are
  not staged with this module.
- The details enquiry opened by the I selection (SWS584) is not staged; any entities
  it reads are outside this document. Mark: Not found.
- Migration: replace the 8-digit numeric dates with native date types; define the
  Active / Inactive semantics in a stored or view-level attribute; document the
  SGMWCH key formally; re-enable or formally retire the stored status code.

## 7. Diagram File Index

| Figure | File | Mermaid source | Status |
|---|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Section 2 of this document (erDiagram block) | to be rendered separately |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for School Web Course Enquiry (S709 / SWS561), generated from staged source |

## 10. Validation Rules

| # | Validation point | Condition checked | On failure (message / screen effect) | Recovery |
|---|---|---|---|---|
| V1 | Start From Course Code (when not blank) | The code must exist in the course code master | "Course Code is not exists !" shown on the red line; the description beside the field is cleared; the course code field is highlighted and locked; the list is not reloaded | User corrects the code; the check re-runs on the next Enter |
| V2 | Course Status | Must be 'A' (Active), 'I' (Inactive) or blank | "Status must be 'A'-Active, 'I'-Inactive or Blank for all." shown on the red line; the status field is highlighted and locked; the list is not reloaded | User corrects the status; the check re-runs on the next Enter |
| V3 | Row selection marker | Must be blank, 'X' or 'I' | "Please select by 'X' only !" shown on the red line; the subfile is repositioned to the offending row, which is highlighted and updated back; the list is not reloaded | User corrects or clears the marker on the row |
| V4 | Blank start course code (legacy rule) | Formerly "must not be blank" | DEAD: the check and its message ("Course Code must not be blank !") are commented out / unreachable; a blank code is valid and starts the list at the first course | -- (no action possible; see section 23.3) |

Notes:
- The red message line and the previous message are cleared at the start of every
  display round, so only the latest error is ever visible.
- V1 is skipped entirely when the course code field is blank (blank = "from the
  first course").
- No validation exists on the SWS584 details-enquiry return path; whatever that
  program does with its parameters is Unable to determine from source code.

## 11. Business Objects

| Object | Kind | Source / origin | Purpose in this module |
|---|---|---|---|
| School Web Course record | Business master data (read-only) | SGMWCH file | Every listed row: course code, description, opening date, closing date |
| Course Code Master entry | Business master data (read-only) | SGMCCTL1 file | Confirms the entered start course code and supplies its description |
| Screen header record | Control data | MENUCTL file | Standard screen header area, read once at start |
| Search criteria | Session input | Selection screen | Start From Course Code + Course Status (A / I / blank) |
| Listed rows (subfile) | Session working data | Loaded from SGMWCH | Browsable result list; carries hidden working copies of the row values |
| Selected course code | Session output | Row marked 'X' | Handed back to the controller variable; the controller does not use it (section 23.5) |
| Session user number | Session input | SGM580 via the controller | Passed into the enquiry; forwarded to the details enquiry on 'I' |

## 12. Database Analysis

### 12.1 Files and access

| File | Declared capability | Access operations in source | Written? |
|---|---|---|---|
| SGMWCH (School Web Course) | Keyed, input | SETLL at the start course code (or at low values when blank), then sequential READ to end of file on every load | No |
| SGMCCTL1 (Course Code Master) | Keyed, input | CHAIN by the entered start course code, once per Enter when the code is not blank | No |
| MENUCTL (Screen Header Control) | Update-capable declaration, but only CHAIN is ever coded | OPEN / CHAIN (single control record) / CLOSE at program start | No |
| SWS561FM (display file) | Work station | EXFMT of the selection screen each round; subfile row write (load), read (selection scan) and update (marker correction) | n/a (display) |

No file is opened for update in practice; the only data leaving the program is the
selected course code in the controller's parameter variable.

### 12.2 Keys and ordering (inferred -- file definitions not staged)

- SGMWCH is positioned by course code, so the file is ordered / keyed by course code
  (the list is a "from this code onward" browse). Complete key layout: Unable to
  determine from source code.
- SGMCCTL1 is chained by the 8-character course code. Complete key layout: Unable to
  determine from source code.
- MENUCTL is chained by a fixed control-record key (single shared header record).

### 12.3 Field usage (inferred from program usage only)

See the embedded ERD (section 9A), sections 3.1-3.3, for the field-level business
definitions. Two inferred fields deserve emphasis:

- Closing date zero is a deliberate "no closing date" sentinel: the Active window
  test accepts a record with a zero closing date as open-ended; the Inactive test
  treats it as "not yet closed" only when the opening date is also in the future.
- The stored status field on the web course record is referenced only by commented-
  out code (section 23.3). The live Active / Inactive semantics are computed from the
  schedule window versus today.

### 12.4 ERD (Business View)

Full entity definitions, relationship descriptions and design notes: section 9A
(embedded ERD, byte-identical to SWS561-ERD.md). Mermaid source (same as section 9A):

```mermaid
erDiagram
    SCHOOL_WEB_COURSE {
        string web_course_code
        string course_description
        numeric opening_date
        numeric closing_date
        string status_code
        numeric course_sequence
    }
    COURSE_CODE_MASTER {
        string course_code
        string course_description
    }
    SCREEN_HEADER_CONTROL {
        string screen_title_header
    }
    SCHOOL_WEB_COURSE }o--|| COURSE_CODE_MASTER : "web course code refers to (inferred)"
    SCREEN_HEADER_CONTROL ..> SCHOOL_WEB_COURSE : "screen header control (chained at start)"
```

## 13. Data Flow

| Step | Input | Processing | Output |
|---|---|---|---|
| 1 | Menu selection | Controller obtains the signed-on user ID | User ID passed to the authority check |
| 2 | User ID | SGM580 authority check ('SCH', level 1, 'SWS561') | User number, level, cancel code -- or silent end |
| 3 | User number + blank course code | Enquiry program starts: header record, today's date (DAT508 then DAT507 DMY to YMD), status preset 'A' | Initial screen state |
| 4 | Start course code + status | Position SGMWCH (or first record), apply the window test per record, format dates (DAT507 YMD to DMY) | Subfile rows on screen |
| 5 | Enter with edited criteria | Re-validate (course master chain; status domain) and reload | New row set, or error line + locked field |
| 6 | Row marker 'X' | Copy the row's course code into the hand-back parameter | Program ends; controller ends (value unused) |
| 7 | Row marker 'I' | CALL SWS584 (user number, row course code, status) | Details enquiry runs (not staged); on return the marker is cleared and the list redisplays |
| 8 | Cmd 01 at any point | Exit idiom: clear the start course code field, end the program | Return to menu, no data changed |

No output flows to any file, spool file, job queue or message queue anywhere in the
module.

## 14. User Interface Analysis

### 14.1 Selection screen (SCRN1 with SCRN2 subfile rows, SCRN3 legend)

Green-screen title: '       School Web Courses List    - Opening    Closing  '.

| Screen area | Content | Type | Behaviour |
|---|---|---|---|
| Top right | Current date (8-digit, with century) and time | Output | Refreshed each display round |
| Start From Course Code | 8-character input field, underlined | Input | Validated against the course code master when not blank (V1); locked on failure |
| Beside the code | Course description (40 chars, pink) | Output | Shown only when the code is found; cleared on failure |
| Course Status | 1-character input with hint "(A-Active, I-Inactive, Blank for all rec)" | Input | Preset to 'A'; validated (V2); locked on failure |
| Course list | Subfile, 14 rows: Sel / Course / Description / Opening Date / Closing Date | Output | Dates shown day/month/year; loaded from SGMWCH (section 3.3) |
| Sel column | 1-character check field per row | Input | Validated (V3); 'X' exits with hand-back, 'I' opens details |
| Legend (SCRN3) | "Cmd 01 = Return", "X = Select Record", "I = Details Enquiry" | Output | Written before every screen display |
| Error line | 60-character red message line (screen line 21) | Output | Cleared each round; shows the latest error |

### 14.2 Command keys

| Key | Handling | Notes |
|---|---|---|
| Cmd 01 (F1, Return) | Enabled (CF01); the exit idiom at the top of each round ends the program | Advertised in the legend |
| Enter | CHANGE(02): a change to the search criteria reloads the list; unchanged criteria fall through to the row-selection scan | |
| Cmd 03 | ROLLUP(03) conditioned on an internal flag | Effect in normal use: no rows loaded means the screen simply redisplays; Unable to determine from source code for any other state |
| Cmd 09 (F9) | Enabled (CF09) but NOT handled by the program | Anomaly: pressing F9 produces no defined response (section 23.6) |

### 14.3 Input readiness and locking

Failed fields are highlighted and locked (protected) until corrected; the subfile is
repositioned to the offending row on a bad marker. The screen uses KEEP so entry
assist positions survive redisplay.

## 15. Reports

None. The display file is declared with a PRINT attribute, but the program contains
no print operation, no printer file is staged, and no spool output is produced. This
module is a pure screen enquiry.

## 16. External Interfaces

| Interface | Direction | Purpose | Availability |
|---|---|---|---|
| SGM580 | Outbound call (controller) | School user authority check: access type 'SCH', minimum level 1, program name 'SWS561'; returns user number, level, cancel code and string/special level values | Available (CTLSRC) |
| DAT508 | Outbound call | Current system date with century | Available (CTLSRC) |
| DAT507 | Outbound call (x3: once for the working date, twice per listed row for opening/closing display conversion) | Date format conversion | Available (CTLSRC) |
| SWS584 | Outbound call (on 'I' selection) | Course details enquiry; receives user number, course code and status | Not found |
| MENUCTL | File interface | Screen header record | Available (CTLSRC) |

No batch job submission (no SBMJOB, no SBMPGM), no job-queue message (no MSGJOBQ),
no data-queue or API interface anywhere in the staged source.

## 17. Error Handling

| Situation | Detection | Response |
|---|---|---|
| Start course code not in the course master | Chain not-found indicator | Error 3 on the red line; description cleared; code field locked; redisplay |
| Status not A / I / blank | Value comparison | Error 4 on the red line; status field locked; redisplay |
| Row marker not blank / X / I | Value comparison | Error 1 on the red line; subfile repositioned to the row; row highlighted; redisplay |
| "Course Code must not be blank !" (error 2) | -- | DEAD: defined at the end of the source but its validation block is commented out; it can never be shown |
| Screen header record not found | Chain not-found indicator | NOT HANDLED: the program proceeds without any message (house pattern; section 23.4) |
| Cmd 09 pressed | -- | NOT HANDLED: no code path exists; effect Unable to determine from source code |
| SWS584 details enquiry | Call only | Whatever SWS584 reports is its own business; on return this program clears the marker and redisplays (Unable to determine from source code for SWS584 internals) |

Error texts (verbatim, source lines 244-247): "Please select by 'X' only !",
"Course Code must not be blank !", "Course Code is not exists !", "Status must be
'A'-Active, 'I'-Inactive or Blank for all."

## 18. Security

| Layer | Control | Detail |
|---|---|---|
| Entry gate | SGM580 school user authority check | Access type 'SCH'; minimum level 1; program name 'SWS561' (the module's own name -- no cross-name quirk); failure ends the run silently with no message |
| Session | User number hand-down | The controller's internal user number is passed into the enquiry and forwarded to SWS584 on 'I' |
| Per-record | None | No school-level, user-level or record-level restriction is visible in the staged source |
| Data protection | Read-only | No file is written; the only data egress is the selected course code in the controller variable (unused -- section 23.5) |

The enquiry program itself performs no further security check: the single controller
gate is the whole security model for this module.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SWS561CL controller]
    CLP --> AUTH[SGM580 school user authority check]
    CLP --> RPG[SWS561 enquiry program]
    RPG --> D508[DAT508 current date with century]
    RPG --> D507A[DAT507 working date conversion]
    RPG --> D507B[DAT507 row date conversion x2 per row]
    RPG --> D584[SWS584 course details enquiry - Not found]
```

All calls are synchronous. There is no batch layer: the module never submits a job.

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SWS561CL CL controller] --> SGM580[SGM580 authority check]
    CLP --> RPG[SWS561 RPG programme]
    RPG --> DSPF[SWS561FM display file]
    RPG --> MENUCTL[MENUCTL screen header file]
    RPG --> SGMWCH[SGMWCH web course file]
    RPG --> SGMCCTL1[SGMCCTL1 course code master]
    RPG --> DATEU[DAT507 and DAT508 date utilities]
    RPG --> SWS584[SWS584 details enquiry - Not found]
```

## 21. Logical Architecture

The module follows the family's standard three-part pattern:

1. **Controller (SWS561CL):** authentication and parameter hand-off only. No
   business logic, no dispatch table, no batch code (unusually small at 1,342 bytes;
   section 23.5).
2. **Presentation + logic (SWS561):** one RPG programme with a GOTO-driven main loop
   (START tag) and two subroutines -- NEWOPT (clear, position, invoke the loader) and
   LDSFLE (read to end of file, window-filter, format, write rows). Error handling
   is inline at each validation point; exit paths converge on the END tag (set last-
   record, return).
3. **Data (read-only):** three files -- the web course list source, the course code
   master for confirmation, and the shared screen header control record.

Cross-cutting concerns: date handling is entirely delegated to DAT508 / DAT507;
screen layout entirely to SWS561FM; the subfile pattern (control record, row format,
legend record) is the house standard for list enquiries.

## 22. Diagram Index

| Figure | File | Mermaid source | Status |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | Section 5.2 | to be rendered separately |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | Section 20 | to be rendered separately |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | Section 19 | to be rendered separately |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Section 9A (Embedded ERD) and Section 12.4 | to be rendered separately |

## 23. Technical Observations

These observations are recorded exactly as found in the staged source; they are
anomalies and house idioms, not prescriptions.

### 23.1 Staging layout and comment classification

The staged RPG uses a non-standard column layout: change identifiers occupy columns
1-5 with the spec letter in column 6 (e.g. a line starting '21054C'), and column 7
carries the comment marker. Classification follows the column-7 rule exclusively: a
line is commented only when column 7 is '*' or '-'. For SWS561.RPG: 247 lines, 95
commented (column 7 '*'), 0 with column 7 '-', 146 with column 7 blank, plus a
handful of lines carrying stray spec letters ('S', 'I', 'M') or short of column 7 --
all treated as ACTIVE. 14 high bytes (change-mark bytes in the sequence area) occur
in the staged file; they render as replacement characters and carry no business
meaning.

### 23.2 The 'KA DO' exit idiom (lines 59-62)

At the top of each display round the source contains the house idiom: a conditional
DO block whose body is "clear the start course code field, go to END". The same
idiom appears in 40+ staged programmes of this family, and the completed sibling
documents (SST957 BR-018, SFC760 BR-14) interpret it as the Cmd 01 (Return) exit
path -- consistent with the legend "Cmd 01 = Return" and the CF01 key on the screen.
ANOMALY: the idiom's body also clears the Start From Course Code field
("MOVEL *BLANKS CCODE") on the exit path; this looks like copy/paste residue (the
exit would equally work without clearing the field, and the controller discards the
value anyway). Flagged, documented, not "fixed" in the narrative.

### 23.3 Commented-out and dead logic (all verified against column 7)

| Item | Lines | Status |
|---|---|---|
| Blank course code check + error 2 | 64-68 | Commented out -- error 2 ("Course Code must not be blank !") is unreachable; blank start code is now valid |
| Original visible course-code field on the row (SGHCDE) | DSPF line 14 | Commented out; replaced by the row copy field (DSPF line 15) |
| Original X hand-back source (file field instead of row copy) | 120 | Commented out; replaced by the row-copy hand-back (line 119, active) |
| Course-number working field fill (SGCNUM to CRSNUM) | 72, 75 | Commented out -- the working field is unused |
| Bounded read loop head (DO 99) and terminator (ENDDO) | 173, 232 | Commented out -- the active loop (READ to end of file, END at line 233) is UNBOUNDED; see section 23.9 |
| READE variant of the row read | 181-183 | Commented out; the active line is a plain READ (line 180) |
| Stored-status filter (SGHSTS not 'A' then skip) | 186-188 | Commented out -- the stored status field is referenced by NO active line |
| Subfile size working field 14 (SCRNSZ) | 46 | Commented out; replaced by active Z-ADD 13 SCRNSZ (line 45). SCRNSZ is then never read by any other active line -- an effectively dead working field; the display file holds SFLSIZ 14 / SFLPAG 13 |
| Subfile start from row count | 236 | Commented out; replaced by active Z-ADD 1 (line 235) -- every load restarts the subfile at row 1 |

### 23.4 Untested not-found indicators

- MENUCTL chain (line 30): the not-found indicator (99) is never tested after the
  chain; if the screen header record is missing, the program continues silently.
  House pattern shared with sibling modules, but still a gap.
- SGMCCTL1 chain (line 71): its not-found indicator IS tested (error 3 path, lines
  74-80) -- correctly handled.

### 23.5 Controller hand-back is discarded

The enquiry program hands the selected course code back in the CCODE parameter
(line 119, active). The controller (SWS561CL) receives it and immediately ends the
program without using it. The staged CLP is also smaller (1,342 bytes) than the
family's usual CLPs (~1,655 bytes): it contains no opcode dispatch, no batch
submission and no job-queue announcement. Any intended downstream use of the
hand-back value is Unable to determine from source code.

### 23.6 Unhandled command key

The display file enables Cmd 09 (CF09, DSPF line 38) but the programme contains no
handler for it. Cmd 03 is conditioned (ROLLUP(03) with an internal flag). Pressing
F9 produces no defined response: Unable to determine from source code.

### 23.7 File capability declarations

MENUCTL is declared update-capable but is only ever chained (read); SGMWCH and
SGMCCTL1 are declared keyed-input and only positioned/chain/read operations are
coded. There are no explicit OPEN/CLOSE statements for SGMWCH or SGMCCTL1 (they
open with the programme); only MENUCTL carries an explicit OPEN / CLOSE pair around
its start-up chain.

### 23.8 Date handling

All dates are 8-digit year-month-day numbers. Today is fetched once per session with
century (DAT508) and converted once (DAT507 DMY to YMD) into the working date used
by every window comparison. Row display dates are converted per row (two DAT507
calls per accepted row, YMD to DMY). A closing date of zero is the "no closing date"
sentinel used by both window tests.

### 23.9 Subfile overflow risk

The active loader reads the web course file to end of file with no page-size guard
(the 99-record bounded loop is commented out -- section 23.3). The subfile holds 14
rows. With a broad filter (blank status) far more than 14 rows can be produced in one
load; what the display layer does with the surplus is Unable to determine from
source code. Business impact: on large web-course files the list may not display
completely.

## Appendix A: Dependency Inventory

### A.1 Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SWS561CL | Menu | CL controller (this module) | Available (SCSRC) -- staged with this module |
| SWS561 | SWS561CL | Interactive enquiry programme (this module) | Available (SCSRC) -- staged with this module |
| SGM580 | SWS561CL | School user authority check ('SCH', minimum level 1, 'SWS561') | Available (CTLSRC) |
| DAT508 | SWS561 | Current system date with century | Available (CTLSRC) |
| DAT507 | SWS561 | Date format conversion (x3 call sites) | Available (CTLSRC) |
| SWS584 | SWS561 | Course details enquiry (on 'I' selection) | Not found |

### A.2 Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SWS561FM | SWS561 | Enquiry screen (display file: SCRN1 / SCRN2 / SCRN3) | Available (SCSRC) -- staged with this module |
| SGMWCH | SWS561 | School web course schedule records (read-only, keyed sequential) | Not found (definition not staged; fields inferred from usage) |
| SGMCCTL1 | SWS561 | Course code master (read-only, chained) | Not found (definition not staged; fields inferred from usage) |
| MENUCTL | SWS561 | Screen header control record | Available (CTLSRC) |

### A.3 Not-found summary

SWS584 (the details enquiry opened by the 'I' selection) and the file definitions
SGMWCH and SGMCCTL1 are not staged. Everything else this module calls or reads is
available per the batch standard's known-available list (SGM580, DAT507, DAT508 and
MENUCTL from CTLSRC) or is staged with this module (SWS561CL, SWS561, SWS561FM).

## Appendix B: Source Code Listing

Per the build standard for this batch, the full staged text is reproduced in the
staged source folder rather than embedded here:

### B.1 Source File Index

| File | Type | Staged Path |
|---|---|---|
| SWS561CL.CLP | CL | 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry\SWS561CL.CLP |
| SWS561.RPG | RPG | 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry\SWS561.RPG |
| SWS561FM.DSPF | DSPF | 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry\SWS561FM.DSPF |

Full text is in the staged source folder. Modification history as staged: created by
Tee Chong Hong 20/08/2009 ("SCHOOL Web Courses Listing"); change 230524 TAYLH "Add
Sts to show web course"; older change identifiers 21054 / 21045 appear on individual
lines. Commented-out code is catalogued in section 23.3.

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard | Notes |
|---|---|---|---|
| 1.0 | earlier project sessions | Original technical prompt series (RPG-Reverse-Engineering-Prompt.md, prompt-user-stories.txt, DB2_ERD_Generation_Prompt.md, prompt-convert-logical-v2.txt) | Superseded by v2 for this batch |
| 2.0 | December 2026 | BUSINESS_VIEW_PROMPT.md (v2 Business View) + S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 1-10 | Business View v2: menu name as title, no RPG field names in prose, markdown-only build (mermaid blocks, no images, no docx), ASCII-only, "Unable to determine from source code." rule, fixed-format col-7 comment rule (this module: 247 lines, 95 col-7 '*', 0 col-7 '-') |

## Appendix D: Program Call Matrix

### D.1 Outbound calls

| Target | Caller | Kind | Notes |
|---|---|---|---|
| SGM580 | SWS561CL | Outbound call | School user authority check ('SCH', minimum level 1, 'SWS561'); returns user number, level, cancel code |
| SWS561 | SWS561CL | Outbound call | Interactive enquiry programme; receives the user number and a blank initial course code; returned values are discarded |
| DAT508 | SWS561 | Outbound call | Current system date with century (once per session) |
| DAT507 | SWS561 | Outbound call | Date format conversion: once DMY to YMD for the working date at start, twice per accepted row YMD to DMY for the display dates |
| SWS584 | SWS561 | Outbound call | Course details enquiry on 'I' selection; receives user number, row course code and status. Program Not found in staging |

Total CALL statements traced: 2 in SWS561CL (SGM580, SWS561) and 5 in SWS561
(DAT508 x1, DAT507 x3, SWS584 x1), all synchronous; no SBMJOB, no SBMPGM, no
MSGJOBQ -- no asynchronous job submission anywhere.

### D.2 File I/O

| File | Program | Access |
|---|---|---|
| SWS561FM | SWS561 | EXFMT selection screen (SCRN1) each round; legend (SCRN3) written before display; subfile rows (SCRN2) written on load, read during the selection scan, updated to correct a bad marker |
| MENUCTL | SWS561 | OPEN / CHAIN (single control record, not-found indicator untested) / CLOSE at start |
| SGMCCTL1 | SWS561 | CHAIN by the entered start course code on every Enter when the field is not blank |
| SGMWCH | SWS561 | SETLL at the start course code (or low values when blank), then READ loop to end of file on every load; no update operation exists in the source |