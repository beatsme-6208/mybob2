# Waiting List Enquiry
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**

> **Module:** S644 -- Waiting List Enquiry
> **Primary Program:** SST988 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

## Diagram Files

No rendered images are produced in this markdown build. All diagrams are given
inline as fenced mermaid blocks (process flow, component dependency, ERD). The
diagram index in Section 22 lists the conventional image paths for later
rendering.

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

**Waiting List Enquiry** (menu S644, program SST988) is a read-only enquiry
screen that lets school administration staff browse the waiting list detail
file (SSTWLSL3) -- the list of students who have registered interest in a
course but are not yet enrolled in an active class. The user may filter the
list by school (or all authorised schools), course (or all courses), minimum
remove date, preferred class number, contact number, and any combination of
preferred intake month/day/time/AM-PM. Each list row shows the school, the
course code, the student's date of birth, and up to three of the student's
five preferred intake choices. Typing 'I' on a row opens a detail screen with
the full student information and all five preferred choices. As staged, the
rollup (page-down) key shares its response indicator with the course-search
command and opens the course picker instead of paging (Section 3.4).

The program is medium-sized (861 lines of RPG) with four subroutines, one
24x80 display file with four record formats (subfile control, subfile row,
criteria/error panel, detail screen), seven called utility/search programs
(DAT508, DAT507, DAT506, SGM525, SGM526, SGM527, SWS561), and no updates of
any kind. School-level data restriction is enforced in program via the SGM527
authority check (error 03), because there is no CLP wrapper.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST988.RPG | 861 | Main and only program (RPG OPM, fixed format) |
| SST988FM.DSPF | 239 | Display file: SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (criteria panel + error/commands), SCRN4 (detail screen) |

Comment census (fixed-format rule: a line is a comment only when column 7 is
'-' or '*'): 0 lines with column 7 '-', 156 lines with column 7 '*'.
Commented-out active logic: 3 lines (349-351), all remnants of the pre-091019
screen layout referencing subfile fields that no longer exist (see Section
23.4). Lines with characters in columns 1-5 (change markers: digits, '-', '|')
and column 7 = space are ACTIVE code and are documented as such.

### 1.2 Scope

In scope: everything the staged source of SST988 and SST988FM does.
Out of scope: the waiting list maintenance module (SST989, which writes
SSTWLSL3) and the internal behaviour of the called search/authority/date
programs (SGM526, SWS561, SGM527, SGM525, DAT506, DAT507, DAT508), which are
documented as external interfaces.

## 2. Program Overview

### 2.1 Entry Point

Menu S644 "Waiting List Enquiry" starts program SST988 directly. There is no
CLP wrapper (no SGM580/GETUSR authority gate); school-level restriction is
enforced inside the program via SGM527 -- see Sections 18 and 9 of the
embedded Business Rules (BR-001, BR-007).

### 2.2 SST988 (RPG OPM, 861 lines)

Structure:

- **File specs:** SST988FMCF (workstation, KINFDS/INFDS, subfile format alias
  RRN = SCRN2), MENUCTL (IF E DISK UC), MENUPRF (IF E K DISK), SGMCCTL1
  (IF E K DISK), TBLSTR (IF E K DISK), SCHUALL1 (IF E K DISK), SSTWLSL3
  (IF E K DISK).
- **E specs:** DSC (1 x 2, 40 chars: the "blank means all" default texts) and
  ERR (1 x 20, 60 chars: error message array; only slots 01-03 carry text in
  the staged source, slot 13 is referenced but undefined -- BR-010).
- **I specs:** INFDS data structure holding the subfile-location indicator
  (SFLLOC, display-file relative position); system data structure for *PROGRAM,
  *PARMS, TERMID (244-253), USERID (254-263).
- **C specs:** start-up block, main display/validation loop (SCR01 ... END
  tags), and four subroutines:
  - **NEWOPT** (lines 247-260): resets row counters, clears the subfile
    (indicator 50), repositions the waiting list file at the school filter
    (SETLL), and loads one page via LDSFLE.
  - **LDSFLE** (lines 265-379): reads the waiting list file forward from the
    saved position, applies all seven filters (remove date, school, per-record
    authority, course, preferred class, contact number, preferred intake via
    CHKCON), and writes subfile rows (SCRN2) up to the page size.
  - **DSPDTL** (lines 384-456): re-fetches the selected waiting list record by
    its hidden key, resolves school/course names, converts dates, and displays
    the detail screen (SCRN4).
  - **CHKCON** (lines 460-853): the preferred-intake matching logic -- 14
    explicit blocks covering all 15 non-blank combinations of the entered
    month/day/time/AM-PM, each tested against the record's five stored
    choices (sets the match indicator 80).

Written 25/01/2019 by Janice Tay (header lines 3-7). Amendment history in the
header: 260719 TAYLH "Chg heading title for detail screen"; 091019 TAYLH "Chg
program logic, design and file add fields" (the 091019 redesign is visible in
the source as change markers 08109/09109 and '|' continuation marks on active
lines, and in the DSPF %%TS timestamps of 09/10 October 2019 for SCRN1/SCRN2
and SCRN4).

### 2.3 SST988FM (DSPF, 239 lines)

Four record formats on a 24x80 display file (`PRINT` capability declared but
never used by the program; `CHGINPDFT(CS)`, `MSGLOC(24)`):

| Record Format | Type | Purpose |
|---|---|---|
| SCRN1 | SFLCTL(SCRN2) | Main screen: title, date/time, school + name, course code + description, remove date, preferred month/day/time/AM-PM, preferred class, contact number, subfile column heading; owns the subfile control indicators |
| SCRN2 | SFL (subfile, KEEP) | Result rows: 'I' selection field, school, course code, date of birth, three preferred-choice groups (month/day/time/AM-PM), hidden creation date and creation time fields |
| SCRN3 | plain | Criteria panel bottom: red error line (row 20), screen-control line, "Cmd 01 = Return", "Cmd 02 = School", "Cmd 03 = Course", "'I' = View Details" hint (shown when the subfile has rows) |
| SCRN4 | plain | Detail screen: school, course, student names, student number, DOB, contact name/number, email, trial lesson flag, preferred class, remark, remove date, five preferred choices, "Cmd 01 = Return" |

Subfile control: SFLSIZ(0011), SFLPAG(0010), SFLRCDNBR(SFSTRT), SFLCLR on
indicator 50, SFLDSPCTL N50, SFLDSP N50 51, N55 ROLLUP(03), CHANGE(02),
CF01, CF02, CF03, KEEP, BLINK, OVERLAY.

## 3. Functional Specification

### 3.1 Main Screen (SCRN1 + SCRN2 + SCRN3)

On entry the user sees:

- Row 1: system name (from the screen control file), the "SST988" label, the
  system date (yellow, edited DD MM YYYY).
- Row 2: "Waiting List Enquiry - " title, "Time:" and the time (yellow).
- Row 4: "School.........:" with the 3-digit school entry field (reverse,
  highlighted on error) and the 30-character school name (yellow).
- Row 5: "Course Code....:" with the 8-character course code entry field and
  the 40-character course description.
- Row 6: "Preferred Mth/Day/Time/AM or PM:" with the four optional entry
  fields (month, day, time, AM/PM) and "Prefer Cls#:" with the 8-digit
  preferred class number field.
- Row 7: "Remove Date >= :" with the 8-digit date field (prompted "Blank For
  All"), and "Contact #..:" with the 8-character contact number field.
- Row 9: subfile column heading "I Sch Course DOB <- 1st Choice --> <- 2nd
  Choice --> <- 3rd Choice -->" (underlined).
- Rows 10-19: the subfile of waiting list rows (10 lines): 'I' selection
  field, school (red), course code (yellow), date of birth, and three
  preferred-choice groups (intake month pink, day yellow, start time, AM/PM
  blue).
- Row 20: red error line (blank unless a validation failed).
- Row 21: screen-control line; row 22: "Cmd 01 = Return"; row 23: "Cmd 02 =
  School", "'I' = View Details" (green, shown only when the subfile has rows);
  row 24: "Cmd 03 = Course".

### 3.2 School Search (Cmd 02) and Course Search (Cmd 03)

- Cmd 02 opens the school search program (SGM526) with the user number and a
  zero initial school; a non-zero returned school is adopted as the school
  filter, a zero result (cancel) leaves the field unchanged. The re-search
  flag (indicator 02) is on for the whole response (set by the Cmd 02 key
  itself, and re-set at line 101 when a school is adopted), so after the
  picker closes the subfile is rebuilt from page 1 (BR-006). Typing into any
  of the nine search fields and pressing Enter sets the same indicator
  (record-level CHANGE keyword) and therefore also opens the school picker
  first (BR-021).
- Cmd 03 -- and, as staged, the rollup (page-down) key, which shares the
  course-search indicator -- opens the course code search program (SWS561)
  passing the entered course code; a blank result (cancel) returns to the
  screen with no change (line 112); a returned code is looked up in the
  course master and either adopted (code + description shown) or silently
  cleared, and then the next-page block appends one further page (BR-008,
  BR-014).
- The re-search flag is read at lines 210-213 (one-shot block, BR-015): it is
  set by Cmd 02 responses (selection or cancel) and by a field change +
  Enter, but never by a course selection -- the course-found branch sets the
  flag at line 119, but the flow returns to the screen at line 131 before
  the flag can be read (dead set, BR-020). A plain Enter with no field
  changed re-searches nothing and goes straight to the 'I' selection scan
  (BR-016).

### 3.3 Validation (on Cmd 02 responses and on every Enter)

1. School: blank = all authorised schools (name line shows "Blank for all
   authorised schools"). Non-blank: must exist in the school table (error 01,
   school field highlighted) and the user must be authorised for it (SGM527;
   error 03, school field highlighted). On failure the screen is redisplayed
   without a new search.
2. Course code: blank = all courses (description "Blank for all courses").
   Non-blank: must exist in the course master (error 02, course field
   highlighted).
3. Remove Date >=: zero = no filter. Non-zero: must be a valid DDMMYYYY
   calendar date (SGM525; on failure message slot 13 is shown, which is
   undefined in the source so the error line is blank, and the date field is
   highlighted) and within the permitted year range (DAT506, which supplies
   its own message). On success the date is converted to YYYYMMDD for the
   filter comparison.

Validation runs on Cmd 02 responses (selection or cancel) and on every Enter
(with or without a field change); it is skipped on the Cmd 03 / page-down
path, where the program returns to the screen at line 112 or line 131 before
the validation section (Section 10).

### 3.4 Paging

The rollup (page-down) key and the Cmd 03 (Course) key share the same
response indicator, so as staged pressing page-down opens the course picker
rather than paging directly (BR-014). The next-page block (lines 129-132)
runs only when the course picker returns a non-blank result: the forward read
continues from the relative record position saved at the end of the previous
page load, and the new rows are appended to the subfile without clearing it
or repositioning the file -- so the first page stays as originally loaded and
is not refiltered by the newly selected course. There is no pure page-down
behaviour as staged; this is a confirmed defect (BR-014).

### 3.5 Detail Screen (SCRN4)

With 'I' entered in the selection column of a list row and Enter pressed (a
plain Enter: validation runs first and a failing field blocks the detail
view), the row's selection is blanked and written back, and the detail
screen is shown:
school number + name, course code + description, student first name, last
name, and owner name, student number, date of birth (converted), contact name,
contact number, email, trial-lesson flag, preferred class number, remark,
remove date (converted), and all five preferred choices (intake month, day,
start time, AM/PM). The record is re-fetched by chaining the waiting list
file with the row's hidden key (school + creation date + creation time); a
failed re-fetch skips the detail silently. Any key on the detail screen
returns to the main screen (BR-019).

### 3.6 Leave

Cmd 01 (Return) ends the program and returns to the calling menu (BR-017).

## 4. Logical Application Structure

```
SST988 (RPG, single program)
|-- start-up
|   |-- OPEN/CHAIN MENUCTL            screen header (failure tolerated)
|   |-- CHAIN MENUPRF by user ID      menu user number (or 0)
|   |-- CHAIN SCHUALL1 (user, 'Y')    default school (assigned school or 0)
|   |-- CHAIN TBLSTR                  default school name
|   |-- CALL DAT508 / DAT507          system date, default remove date = today
|   `-- EXSR NEWOPT                   initial page load
|-- main loop (SCR01 ... END tags)
|   |-- WRITE SCRN3 / EXFMT SCRN1     display main screen
|   |-- Cmd 01 -> END
|   |-- Cmd 02 / field change + Enter -> CALL SGM526
|   |       school search, adopt school or keep on cancel; re-search flag on
|   |-- Cmd 03 / page-down -> CALL SWS561
|   |       course picker; blank = cancel; else adopt or silently clear
|   |-- after confirmed course -> EXSR LDSFLE
|   |       append next page (no subfile clear, no reposition, BR-014)
|   |-- validate school (TBLSTR, SGM527)   errors 01 / 03
|   |-- validate course (SGMCCTL1)          error 02
|   |-- validate remove date (SGM525, DAT506)  format / year range
|   |-- re-search flag -> EXSR NEWOPT rebuild subfile from page 1 (BR-006)
|   `-- 'I' selection -> EXSR DSPDTL  detail screen, back on any key
|-- NEWOPT subroutine
|   |-- reset counters, clear subfile (indicator 50)
|   |-- SETLL SSTWLSL3 at school filter
|   `-- EXSR LDSFLE
|-- LDSFLE subroutine
|   |-- READ SSTWLSL3 forward to end of file (indicator 55)
|   |-- filters: remove date, school, SGM527 per-record authority,
|   |            course, preferred class, contact number,
|   |            preferred intake (EXSR CHKCON)
|   `-- WRITE SCRN2 (subfile row), up to page size
`-- DSPDTL subroutine
    |-- build hidden key (school, creation date, creation time)
    |-- CHAIN SSTWLSL3 (indicator 91)
    |-- resolve school name (TBLSTR), course number/description (SGMCCTL1)
    |-- convert DOB and remove date (DAT507)
    `-- EXFMT SCRN4 (detail screen), Cmd 01 returns
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The program opens the screen control file and chains its key record for
   the header (failure is tolerated and leads to a blank header).
2. It loads the menu user number (MENUPRF by user ID; 0 if absent), the
   default school (SCHUALL1 by user number + 'Y'; blank/all if absent), and
   the default school name (TBLSTR).
3. It calls DAT508 to obtain the 8-digit system date with century, converts
   it to YYYYMMDD with DAT507, and loads it into the "Remove Date >=" filter
   (default = today).
4. It runs the initial page load: the subfile is cleared, the waiting list
   file is positioned at the default school (SETLL, beginning of file for all
   schools), and records are read forward, each tested against the remove
   date, school (or per-record SGM527 authority when all schools), course,
   preferred class, contact number, and preferred-intake filters, up to the
   page size.
5. The main screen is displayed (header with date/time, criteria fields with
   default texts, the subfile, command lines, blank error line).
6. On each user response:
   - Cmd 01: the program ends.
   - Cmd 02 (or a search field changed + Enter, BR-021): the school search
     runs; a returned school is adopted as the filter, a cancel leaves it
     unchanged; the re-search flag is on for the response.
   - Cmd 03 (or the page-down key, which shares the course indicator,
     BR-014): the course picker runs; a blank result (cancel) returns to the
     screen with no change; a returned code is looked up in the course master
     and either adopted (code + description) or silently cleared.
   - After a confirmed course the next page is appended from the saved
     position without clearing the subfile (BR-014).
   - Validations (on Cmd 02 responses and every Enter; skipped on the Cmd 03
     / page-down path) run in order: school existence (error 01) and school
     authority (error 03), course existence (error 02), remove date format
     (slot 13, blank message) and year range (DAT506 message). Any failure
     redisplays the screen with the error line and field highlight set,
     without a new search or reload.
   - If the re-search flag is on (every Cmd 02 response including cancel,
     and every field change + Enter, BR-006): the subfile is rebuilt from
     page 1 with the current criteria and the screen is redisplayed.
   - Otherwise (plain Enter with no field changed), if any row has 'I'
     marked: the selection is blanked and the detail screen is displayed;
     any key on the detail screen returns (BR-016, BR-019).
   - The screen is redisplayed and the loop repeats at step 6 until Cmd 01.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[Program start] --> B[Read screen header, user number, default school]
    B --> C[Get system date, default remove date to today]
    C --> D[Initial page load: clear subfile, position waiting list file, apply filters]
    D --> E[Display main screen with criteria, subfile, commands, error line]
    E --> F{User response}
    F -->|Cmd 01 Return| G[End program]
    F -->|Cmd 02 School or field change + Enter| H[School search SGM526]
    H --> I[Adopt returned school or keep on cancel, re-search flag on]
    I --> M
    F -->|Cmd 03 Course or page-down key| J[Course picker SWS561]
    J --> K{Picker result blank}
    K -->|Yes cancel| E
    K -->|No| K2[Validate code in course master, adopt or silently clear]
    K2 --> L[Append next page from saved position, no subfile clear]
    L --> E
    F -->|Enter| M{School valid and authorised}
    M -->|No| N[Error 01 or 03, highlight school, redisplay]
    N --> E
    M -->|Yes| O{Course code valid or blank}
    O -->|No| P[Error 02, highlight course, redisplay]
    P --> E
    O -->|Yes| Q{Remove date valid or blank}
    Q -->|No| R[Error slot 13 blank or DAT506 message, highlight date, redisplay]
    R --> E
    Q -->|Yes| S{Re-search flag set, i.e. Cmd 02 used or a field changed}
    S -->|Yes| T[Rebuild subfile from page 1 with current criteria]
    T --> E
    S -->|No| U{Any row marked I}
    U -->|No| E
    U -->|Yes| V[Blank selection, re-fetch record, show detail screen SCRN4]
    V --> W[Key pressed on detail]
    W --> E
```

## 6. Decision Logic

| # | Decision (source line) | True branch | False branch |
|---|---|---|---|
| D1 | CHAIN MENUCTL fails, indicator 99 (line 45) | Close file and continue (blank header) | Continue with header text |
| D2 | CHAIN MENUPRF by user ID fails, indicator 97 (lines 48-50) | User number = menu user number field | User number = 0 |
| D3 | CHAIN SCHUALL1 by user + 'Y' succeeds, N96 (lines 52-53) | Default school = assigned school number | Default school = 0 (all schools) |
| D4 | Default school found in TBLSTR, N96 (lines 55-56) | School name loaded | School name blank |
| D5 | Cmd 02 pressed, *INKB (line 94) | School search loop runs | Skip |
| D6 | School search returned non-zero, line 99 | Adopt school as filter (re-search flag set by the key either way) | Filter unchanged (cancel); re-search flag still on |
| D7 | Cmd 03 pressed, *INKC (line 107) | Course search loop runs | Skip |
| D8 | Course search result blank, line 112 | Return to main screen (cancel, no validation, no change) | Look up code in course master: adopt or silently clear; then next-page append runs (BR-014) |
| D9 | Entered course (from search) in course master, N96 (lines 114-125) | Adopt number/code/description | Clear course filter (all courses) |
| D10 | Next-page block entry, indicator 03 still on (lines 129-132) | Append next page from saved position (no clear, no reposition), redisplay | Skip (course picker cancelled, or plain Enter) |
| D11 | Entered school = 0, line 135 | All-schools path (name = default text 01) | Validate school (D12, D13) |
| D12 | Entered school in TBLSTR, indicator 99 (lines 139-146) | School name loaded | Error 01, highlight school, redisplay |
| D13 | SGM527 authority returns OK, line 153 | Continue | Error 03, highlight school, redisplay |
| D14 | Entered course blank, line 163 | All-courses path (description = default text 02) | Validate course (D15) |
| D15 | Entered course in course master, N96 (lines 166-173) | Adopt number/description | Error 02, highlight course, redisplay |
| D16 | Entered remove date = 0, line 178 | No remove-date filter | Validate date (D17, D18) |
| D17 | SGM525 format check fails, line 185 | Error slot 13 (blank message), highlight date, redisplay | Continue to year-range check |
| D18 | DAT506 year range fails, line 196 | DAT506 message, highlight date, redisplay | Convert to YYYYMMDD |
| D19 | Re-search flag set, indicator 02 (lines 210-213) | Rebuild subfile from page 1, redisplay | Continue to selection scan (plain Enter with no field changed; the flag is cleared by the next screen display, it is not sticky) |
| D20 | Subfile has rows, N51 (line 221) | Process selections | Redisplay (no detail rows) |
| D21 | CHAIN subfile row by RRN found, *IN57 (lines 227-228) | Test row selection | Skip row |
| D22 | Row selection = 'I', line 229 | Blank selection, write back, show detail (DSPDTL) | Skip row |
| D23 | Detail re-fetch CHAIN SSTWLSL3 fails, indicator 91 (line 392) | Skip detail, return to main screen | Populate and display detail |
| D24 | Detail course description lookup fails, indicator 92 (line 400) | Description left blank | Description copied |
| D25 | Remove-date filter active AND record remove date earlier AND record has a remove date, lines 290-294 | Skip record | Keep (records without remove date always pass) |
| D26 | School filter set AND differs from record school, lines 296-299 | Skip record | Keep |
| D27 | School filter blank AND SGM527 for record school fails, lines 302-311 | Skip record (silent) | Keep |
| D28 | Course filter set AND differs from record course, lines 313-316 | Skip record | Keep |
| D29 | Preferred class filter set AND differs, lines 318-321 | Skip record | Keep |
| D30 | Contact number filter set AND differs, lines 323-326 | Skip record | Keep |
| D31 | Preferred-intake criteria all blank, lines 328-334 | Keep record (match indicator on) | Run CHKCON: keep only if a stored choice matches the entered subset (match indicator off = skip) |

## 7. State Transitions

Indicators and their set/reset points:

| Indicator | Meaning | Set | Reset |
|---|---|---|---|
| 02 | Re-search flag (set by the Cmd 02 key and by the record-level change-detection keyword CHANGE(02) when a search field is typed into; see DSPF line 43) | Display file response on Cmd 02 / field change; SETON at line 101 (redundant, school adopted) and line 119 (dead, course found -- BR-020) | Cleared by the next screen display (EXFMT resets its own response indicators); not sticky (BR-006) |
| 09 | (reserved) | -- | SETOF at line 74 (no observable effect) |
| 10-17 | (blanked in bulk) | -- | MOVEA '00000000' *IN,10 at start-up (line 75) |
| 20 | Error highlight on course code (reverse + protected) | SETON when course invalid (line 171) | Cleared after every screen display (line 83) |
| 21 | Error highlight on school number (reverse + protected) | SETON on school not found (line 144) or authority failure (line 155) | Cleared after every screen display (line 83) |
| 22 | Error highlight on remove date (reverse + protected) | SETON on format failure (line 187) or year-range failure (line 197) | Cleared after every screen display (line 83) |
| 50 | Subfile clear / suppress display | SETON during NEWOPT clear (line 251) | SETOF at line 253 |
| 51 | Subfile contains rows | SETON when the first row of a load is written (line 367) | SETOF during NEWOPT clear (line 253) |
| 55 | End of file on SSTWLSL3 | Set by READ SSTWLSL3 N 55 (lines 270, 373) | SETOF at line 253 |
| 57 | CHAIN subfile row failed | CHAIN SCR2 RRN1 57 (line 227) | -- |
| 80 | Preferred-intake match (record passes the preference filter) | SETON in the CHKCON matching blocks (14 blocks, lines 472-850) | SETOF before each CHKCON run (line 328); N80 = skip record (line 338) |
| 91 | CHAIN failure, waiting list detail re-fetch | CHAINSSTWLSL3 91 (line 391) | -- |
| 92 | CHAIN failure, course description (detail) | CHAINSGMCCTL1 92 (line 400) | -- |
| 96 | CHAIN failure, high value: SCHUALL1 / TBLSTR / SGMCCTL1 | CHAIN statements (lines 52, 55, 114, 166) | -- |
| 97 | CHAIN failure, MENUPRF | CHAINMENUPRF 97 (line 48) | -- |
| 99 | CHAIN failure, high value: MENUCTL / TBLSTR school validation | CHAINMENUCTL 99 (line 45), CHAINTBLSTR 99 (line 139) | -- |
| KA / KB / KC | Cmd 01 / Cmd 02 / Cmd 03 pressed (OPM letter indicators A / B / C alias response indicators 01 / 02 / 03); indicator 03 is also set by the subfile rollup key (ROLLUP(03)) and indicator 02 by the control-record change-detection keyword CHANGE(02) | Display file key / rollup / change handling | Cleared by the next screen display (EXFMT resets its response indicators) |
| LR | Clear-to-return | SETON at END tag (line 240) | -- |
| SFLLOC | Subfile location (display-file relative record number) | Maintained by the display file (INFDS) | Z-ADD SFLLOC SFSTRT after each display (line 86) |

Subfile display state: with indicator 50 on, the subfile is cleared on write
(SFLCLR 50); with 50 off and 51 on, the subfile is displayed (SFLDSP N50 51)
and the "'I' = View Details" hint is shown (SCRN3 row 23); with the subfile
empty (51 off), the subfile area shows no rows. The rollup key 03 is active
while indicator 55 is off (N55 ROLLUP(03)).

## 8. Business Rules

The following is the full Business Rules Wiki (identical to
`SST988-Business-Rules-Wiki.md`).

---

# Waiting List Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** S644 -- Waiting List Enquiry
> **Primary Program:** SST988 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

This wiki lists the business rules that can be traced to the staged source of
module S644 "Waiting List Enquiry". The module is an enquiry screen over the
student waiting list file: the user can specify a school, a course code, a
remove date, a preferred class time (intake month, day, start time, AM/PM), a
preferred class number, and a contact number; the program lists matching
waiting list entries (school, course, date of birth, and the entry's first
three preferred class slots), and the user can mark a row with 'I' to open
the full detail record for that entry.

Every rule carries a one-line source evidence reference. Where the staged
source cannot prove a behaviour, the text says "Unable to determine from
source code."

**Reading the main-loop structure.** The command blocks in the main screen
loop (school picker, course picker, course found, course not found, next
page, re-search) are written as counted loop statements whose start and limit
factors are blank, each gated by a conditioning indicator. Per the IBM DO(Do)
reference, blank start/limit factors default to one iteration (start 1, limit
1), and the conditioning indicator is evaluated once at the beginning of the
loop. A block whose indicator is off at entry is skipped entirely; a block
whose indicator is on runs exactly once and exits at its own end marker. No
block can hang the program (BR-015). The one genuine counted loop in the
program is the row scan over the loaded subfile rows for 'I' selections
(BR-016).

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

## 1. System Overview

The student waiting list (physical file SSTWLS, "Student Waiting List File")
holds one record per waiting student per school: student names, date of
birth, student number, contact name and contact number, e-mail, course code,
trial-lesson flag, preferred class number, remark, remove date, up to five
preferred class slots (intake month, day, start time, AM/PM), and
creation/update audit fields. Records are keyed by school number, then by
creation date and creation time.

This module (S644 / SST988) is an enquiry screen over that file, accessed
through the logical file SSTWLSL3 (school number ascending, creation date and
creation time both descending).

On start-up the program:

- opens the screen control file and chains its key record for the screen
  header (BR-002),
- resolves the user's system user number from the user profile file (keyed by
  user ID); a user with no profile record gets user number 0 (BR-003),
- resolves the default school from the user's access record (the record with
  default flag 'Y'); if no such record exists the school field is left blank,
  which means "all authorised schools" (BR-004),
- obtains the system date with century (DAT508, DDMMYYYY) and pre-fills the
  "Remove Date >= " screen field with today's date (BR-005),
- runs the initial search automatically: it positions the waiting list at the
  school number, reads forward to end of file, applies the filters
  (BR-007 to BR-012), and loads the first page of results (BR-006, BR-013).

After the initial display the program waits for user responses and, on each
response, handles the command key and any field changes: Cmd 02 opens the
school picker, Cmd 03 (or the page-down key, as staged) opens the course
picker, a search field changed plus Enter re-searches from the first page
(BR-006, BR-021), and rows marked 'I' open the detail screen (BR-016,
BR-019). Validation of the entered school, course, and remove date runs on
Cmd 02 responses and on every Enter (with or without a field change); it is
skipped on the Cmd 03 / page-down path (Section 6).

The program is enquiry-only by construction: every database file is declared
read-only, and the only write anywhere in the source is a display-file
subfile write-back in the selection path (BR-018).

## 2. How to Access This Module

- Menu S644 "Waiting List Enquiry" calls program SST988 directly.
- There is no CLP wrapper and no SGM580/GETUSR authority gate. Access is
  enforced by the calling menu and IBM i object authority.
- In addition, the program performs in-program school-level data
  authorization via the school authority check (SGM527): a specific entered
  school must be authorised for the user (BR-007), and in "all schools" mode
  each candidate record's school is checked individually during the list
  load (BR-007). Denial raises error 03 "You are not authorised to access
  this school." (as an explicit check) or silently skips the record (during
  the list load).

## 3. User Stories

Full user stories are in `SST988-User-Stories.md`. Summary:

| Story | One-line summary |
|---|---|
| US-001 | Open the module from the menu with menu/object authority plus in-program school authorization |
| US-002 | See the initial waiting list page (entries not yet removed -- remove date on/after today or blank -- for the default school or all authorised schools) |
| US-003 | Restrict the list to a specific school (Cmd 02 school picker) |
| US-004 | Restrict the list by course code (Cmd 03 course picker) |
| US-005 | Filter by remove date, preferred class time, class number, contact number |
| US-006 | Page down through the results (as staged, the page-down key opens the course picker instead -- BR-014) |
| US-007 | View the full detail of a waiting list entry (mark a row 'I' and press Enter) |
| US-008 | Leave the module with Cmd 01 (Return) |

## 4. Business Rules

### BR-001: No Program-Level Authentication; Menu and Object Authority Plus In-Program School Authorization

The staged source contains no CLP wrapper, no SGM580/GETUSR call. Access
control is by the calling menu and IBM i object authority, plus an in-program
school-level data check: the school authority check (SGM527) is called for a
specific entered school (error 03 on denial) and per candidate record when
the school field is blank.

*Evidence: no CLP; F specs lines 13-20; CALL 'SGM527' lines 149-156 (entered
school) and lines 302-311 (per record in list load).*

### BR-002: Screen Header Comes From The Screen Control File

On start-up the program opens the screen control file (MENUCTL) and chains
the key record; the control text is shown in the screen header. If the chain
fails the program simply closes the file and continues -- the header area is
blank, but the module remains usable.

*Evidence: OPEN/CHAIN 1 MENUCTL 99 / CLOSE MENUCTL, lines 44-46; no exit
path on 99.*

### BR-003: The User Number Is Resolved From The User Profile; An Unknown User Gets User Number 0

The program chains the user profile file (MENUPRF) by the sign-on user ID.
When a profile record exists, the user number stored in it is used for all
subsequent lookups and authorization checks. When no profile record exists,
the user number is zeroed -- a user without a profile therefore has no
default school (BR-004) and will not be authorised for any school by the
school authority check (BR-007).

*Evidence: CHAIN MENUPRF (user ID) 97; found branch copies profile user
number, not-found branch zeroes the user number, lines 48-50.*

### BR-004: The School Field Is Pre-filled With The User's Default School

The program chains the user access level control file (SCHUALL1) on user
number plus default flag 'Y'. When the user's default access record is found,
its store number is loaded into the school field and the store name is
resolved from the store table for display. When no default record is found,
the school field is left blank, which the search interprets as "all
authorised schools" (per-record authorization, BR-007).

*Evidence: key list user number + 'Y'; CHAIN SCHUALL1 96; found branch copies
store number to school field (line 53); CHAIN TBLSTR for store name, lines
55-56.*

### BR-005: The Remove Date Field Defaults To Today, So The Initial List Shows Entries Not Yet Removed

The remove date screen field is pre-filled with the current system date
(DDMMYYYY) before the first display, and the work copy used by the search is
the same date in YYYYMMDD form. Because the field is not blank, the remove
date filter is active for the initial load; it keeps records whose remove
date is on or after the entered date, or whose remove date is zero (not yet
scheduled for removal) (BR-009). The initial page therefore shows the
current waiting list -- entries for the default school (or all authorised
schools) that have not yet been removed. The screen prompt "Remove Date >= :
(Blank For All)" matches the coded comparison; clearing the field (blank = no
remove-date filter) additionally reveals entries that have already been
removed.

*Evidence: CALL 'DAT508' lines 59-60; date conversion lines 64-68; screen
field and work copy defaulted to today, lines 69-70; filter in list load
lines 290-294; screen label DSPF lines 87-94.*

### BR-006: When The Search Runs -- Initial Load Plus Explicit Re-Search Triggers

The search (clear the subfile, position the waiting list at the school
number, load the first page) runs automatically during start-up, before the
first screen display. After that it re-runs only when the re-search flag is
set at the end-of-response point, which happens exactly in these cases:

- Cmd 02 (School) is pressed -- whether the school picker confirms a
  selection or the user cancels it;
- the school picker confirms a selection (the selection branch sets the flag
  again, redundantly);
- any of the nine input-capable search fields is changed and the user presses
  Enter without a command key (the screen's change-detection keyword maps a
  field change to the same flag as Cmd 02 -- BR-021).

A plain Enter with no field changed and no command key does not re-search. A
course selection does not re-search either: the course-found branch sets the
flag, but the flow returns to the screen before the re-search block can read
it (BR-020); a course selection only appends a page (BR-014).

*Evidence: EXSR NEWOPT at line 78 precedes the first EXFMT at line 82;
re-search flag set at lines 101, 119 (dead); re-search block lines 210-213
(reads the flag, then GOTOs back to the screen); screen change-detection
keyword on the control record, DSPF line 43; NEWOPT lines 247-260.*

### BR-007: School Filter -- Blank Means All Authorised Schools; A Specific School Must Exist And Be Authorised

Two-part behaviour:

- List load (runs on every search, including the initial load): when the
  school field is blank, every candidate record's school is individually
  checked against the school authority check (SGM527) and records for schools
  the user is not authorised for are silently skipped; when a specific school
  is entered, records of any other school are skipped (and the load stops at
  the first school beyond it, since the file is ordered by school).
- Explicit validation (runs on Cmd 02 responses and every Enter, with or
  without a field change; skipped on the Cmd 03 / page-down path -- Section
  6): a blank school is accepted and the school name shows the default text
  "Blank for all authorised schools"; an entered school must exist in the
  store table (error 01 "Please enter valid school number.") and must be
  authorised for the user (error 03 "You are not authorised to access this
  school."). A failed validation redisplay the screen with the error and no
  re-search, so the failing field blocks the selection path until corrected.

*Evidence: list-load school skip lines 296-299; per-record SGM527 lines
302-311; validation lines 135-157.*

### BR-008: Course Filter -- The Entered Course Must Exist In The Course Master (Or Be Blank)

- List load (runs on every search): when a course code is entered, waiting
  list records with a different course code are skipped.
- Explicit validation (runs as per BR-007; skipped on the Cmd 03 / page-down
  path): a blank course is accepted and the course description shows "Blank
  for all courses"; an entered course must resolve in the course master by
  short name (error 02 "Please enter valid course code." otherwise); on
  success the 40-character course description is echoed beside the code.
- Course picker result: when the course picker (Cmd 03 / page-down path)
  returns a course, it is looked up in the course master; on success the
  code and description are shown on the screen; on failure the course fields
  are silently cleared (no error message).

*Evidence: list-load course skip lines 313-316; validation lines 161-174;
picker result look-up lines 114-125; default texts DSC,1 / DSC,2, lines
855-857.*

### BR-009: The Remove Date Filter Keeps Entries Not Removed Before The Entered Date

When the remove date field is non-blank, a waiting list record is displayed
if its remove date is on or after the entered date, or if its remove date is
zero (blank, i.e. not yet removed); records removed strictly before the
entered date are skipped. The screen label "Remove Date >= :" matches the
coded comparison -- there is no label/code mismatch. With the default of
today (BR-005) the list is the current waiting list; entering an earlier
date still shows entries removed after that date plus all not-yet-removed
entries; a blank field shows every entry regardless of remove date.

*Evidence: list-load skip when the record remove date is non-zero and before
the entered date (which is non-zero), lines 290-294; screen label DSPF lines
87-94.*

### BR-010: Remove Date Validation (Format And Year Range)

When the remove date field is non-blank, on the responses that run
validation (Cmd 02 responses and every Enter, with or without a field
change; Cmd 03 / page-down responses skip validation -- Section 6): first a
date format validity check (SGM525) runs; on failure error slot 13 is
displayed -- message 13 is referenced but its text is not defined in the ERR
block (see Section 11), so a blank error line is shown. Then a year range
check (DAT506) runs; on failure the utility-supplied message is displayed. On
success the date is converted from screen form (DDMMYYYY) to YYYYMMDD for the
list filter (BR-009).

*Evidence: validation lines 177-208; CALL 'SGM525' lines 182-184, error slot
13 load line 186; CALL 'DAT506' lines 192-194; CALL 'DAT507' conversion lines
203-207.*

### BR-011: The Preferred Class Time Filter Matches Any Of The Entry's Up-To-Five Preferred Slots

Each waiting list entry carries up to five preferred class slots (intake
month, day, start time, AM/PM). When any of the four preference elements on
the screen is entered, a record passes the filter only if at least one of
its slots matches every entered element. When all four elements are blank,
the preference filter is off and every record passes. The check subroutine
(CHKCON, lines 460-853, entirely active code) implements all 15 non-blank
combinations of the four elements, including the single-element cases:
day-only, time-only, and AM/PM-only compare the entered element against the
corresponding values of all five slots.

*Evidence: filter gate lines 328-338 (all blank passes; otherwise EXSR
CHKCON; no-match skips the record); CHKCON blocks lines 463-852.*

### BR-012: Preferred Class Number And Contact Number Filters Are Exact-Match, Blank Means All

A preferred class number (numeric; zero = all) and a contact number (blank =
all) further restrict the list: when entered, waiting list records whose
class number or contact number differ are skipped. Both filters are applied
in the list load.

*Evidence: class number skip lines 318-321; contact number skip lines
323-326.*

### BR-013: Each Page Loads Up To 20 Rows, But The Display File Subfile Holds 11

The list load writes rows until a page counter reaches the page size, which
is initialised to 20. The display file, however, defines the result subfile
with size 11 and page 10. At most 10 rows are visible per page; the extra
rows loaded beyond the subfile's defined area cannot be viewed, and what
happens to those extra row writes is display-file runtime behaviour --
Unable to determine from source code. Because the page-down key is routed
through the course picker as staged (BR-014), the user cannot page forward
intentionally either.

*Evidence: page size line 62; load stop condition lines 371-372; subfile
SFLSIZ(0011) SFLPAG(0010), DSPF lines 38-39.*

### BR-014: The Page-Down Key Opens The Course Picker; The Next-Page Block Runs Only As A Side Effect

The subfile control displays ROLLUP (page-down) while the subfile is not
empty. As staged, the page-down key and the Cmd 03 (Course) key set the same
response indicator, so pressing page-down opens the course picker exactly
like Cmd 03. The next-page block (continue the forward read of the waiting
list from where the previous page stopped, and append the new rows to the
subfile) runs only when the course picker returns a non-blank result -- that
is, only as a side effect of a confirmed course selection -- and it appends
without clearing the subfile or repositioning the file, so the first page
stays as originally loaded and is not refiltered by the newly selected
course. If the user cancels the picker (blank result), the program returns
to the screen with no change. There is no pure page-down behaviour as
staged; this is a confirmed defect.

*Evidence: ROLLUP on the subfile control, DSPF line 42, and the course
command key, DSPF line 44, on the same indicator; course picker block lines
107-126; picker-cancel exit line 112; next-page block lines 129-132 (EXSR
LDSFLE, GOTO back to screen); LDSFLE continues the read from the saved
position, lines 265-379.*

### BR-015: The Command Blocks Are One-Shot Conditioned Loops (No Hang)

The command blocks in the main screen loop are written as counted loop
statements with blank start and limit factors, each gated by a conditioning
indicator:

| Lines | Block | Runs when | Exit |
|---|---|---|---|
| 94-103 | School picker (tag KB) | Cmd 02 pressed, or a search field changed + Enter (BR-021) | one iteration, exits at its end marker |
| 107-126 | Course picker (tag KC) | Cmd 03 pressed, or page-down (BR-014) | GOTO back to the screen when the picker returns blank; otherwise falls through |
| 115-120 | Course found (tag N96) | picker course found in the course master | one iteration |
| 121-125 | Course not found (tag 96) | picker course not found (silent clear) | one iteration |
| 129-132 | Next page (tag 03) | the course-pick indicator is still on after a non-cancelled picker result | GOTO back to the screen (one iteration) |
| 210-213 | Re-search (tag 02) | Cmd 02 responses and field change + Enter (BR-006) | GOTO back to the screen (one iteration) |
| 215-218 | Re-search duplicate (dead) | never -- BR-020 | -- |

Per the IBM DO(Do) reference, a counted loop with blank start/limit factors
defaults to one iteration (start 1, limit 1) and evaluates its conditioning
indicator once, at the beginning of the loop; a block whose indicator is off
at entry is skipped entirely. The called pickers (school search, course
picker) run their own display loops inside themselves and return control to
this program when the user finishes with them; the pickers' own screen
responses set the pickers' indicators, not this program's, so this program's
response indicators are preserved across the call. Every user response
therefore terminates normally; the module is fully operational from the
initial display. The only other loop in the program is the row scan over the
loaded rows (BR-016), a genuine counted loop bounded by the number of rows
loaded.

*Evidence: DO statements with conditioning indicators and blank start/limit
factors, lines 94, 107, 115, 121, 129, 210, 215; ENDDO lines 103, 120, 125,
126, 132, 213, 218; row-scan counted loop line 226 (start 1, limit = number
of loaded rows, index field); IBM DO(Do) reference, IBM i 7.5.*

### BR-016: The 'I' = View Details Selection Scan Works

The selection scan runs on a plain Enter (no command key, no field changed)
that passes validation: every Cmd 02 / field-change response returns to the
screen after the re-search, and every Cmd 03 / page-down response returns
after the picker, so a plain Enter is the only response that reaches the
scan. When the subfile is not empty, the program scans every loaded subfile
row in order, from row 1 to the number of rows loaded (a counted loop over
the loaded row count). For each row it re-reads
the row from the display file by its row number; when the user has marked
that row 'I' (screen prompt "'I' = View Details"), the mark is cleared, the
row is written back, and the detail screen is displayed for that entry
(BR-019). The scan continues over the remaining rows, so multiple 'I' rows
are shown in sequence, one detail screen per marked row; rows that no longer
exist in the subfile area simply fail the re-read and are skipped. After the
scan the program returns to the list screen. Marking 'I' in a subfile row
and pressing Enter does not open any picker (subfile row fields are not part
of the control record's change detection -- BR-021) and goes straight to
this scan.

*Evidence: subfile-not-empty guard line 221; row counter initialised line
225; counted DO loop line 226 (index field, limit = loaded row count); row
re-read by row number with failure indicator line 227; 'I' test lines
229-233; mark cleared and row written back line 231; EXSR detail lines
232-233; GOTO back to the screen line 237.*

### BR-017: Cmd 01 (Return) Ends The Program

Cmd 01 on the main screen ends the program and returns to the calling menu.
No confirmation is required and nothing is written.

*Evidence: main-screen Cmd 01 GOTO END line 89; END tag set-done / return
lines 239-241.*

### BR-018: The Module Is Enquiry-Only

Every database file is declared read-only, and the only UPDATE in the source
is against the display file's subfile in the working selection path (the
'I'-mark clear in BR-016). No create, update, delete, or replace of any
database file occurs.

*Evidence: F specs lines 14-20 all read-only; UPDATE of the subfile row
format line 231; no other update operations.*

### BR-019: The Detail Screen

The detail subroutine re-chains the waiting list record by school number
plus creation date and creation time (the file's full key); on failure it
returns to the list. On success it resolves the store name (blank on
failure) and the course description (blank on failure), copies the full
profile (names, student number, date of birth converted for display, contact
name and contact number, e-mail, trial-lesson flag, preferred class number,
remark, remove date converted for display) and all five preferred class
slots, and displays the detail screen. The detail screen carries a single
command (Cmd 01 Return) and all output fields; any key pressed on it
returns to the list.

*Evidence: detail subroutine lines 384-456: key list school + creation date
+ creation time, chain lines 391-392 with failure return; lookups lines
396-401; field copies lines 394-445; display line 449; return line 452;
detail screen DSPF lines 128-239 (single command, output-only).*

### BR-020: Latent And Redundant Code

- The re-search block is duplicated: lines 210-213 and lines 215-218 are
  identical; the first copy executes and the second can never be reached
  (control never returns to it).
- The course-found branch sets the re-search flag (line 119), but this is
  effectively dead: on a confirmed course selection the next-page block runs
  first and returns to the screen, so the flag is cleared by the next screen
  read before any re-search block can see it. A course selection therefore
  never triggers the clear-and-reload re-search; it only appends a page
  (BR-014).
- The subfile selection column is defined in the display file with a
  highlight tied to an indicator that the program never sets anywhere.
- The default description texts "Blank for all authorised schools" (school
  blank) and "Blank for all courses" (course blank) are message texts 01 and
  02 of the program's DSC text array, displayed in the name/description
  fields.

*Evidence: duplicated blocks lines 210-218; SETON line 119 vs GOTO line 131;
DSPF lines 13-15 (highlight indicator never set in the 861-line source);
DSC array line 22, texts lines 855-857, used at lines 77, 137, 164.*

### BR-021: Typing In A Search Field Then Pressing Enter Behaves Like Cmd 02

The screen's field-change detection is set up at the control-record level:
when any of the nine input-capable search fields on the control record (school
number, course code, remove date, preferred intake month, preferred day,
start time, AM/PM flag, class number, contact number) has been typed into,
pressing Enter -- without any command key -- sets the same response
indicator as the Cmd 02 key. Per the IBM CHANGE reference, a record-level
change-detection keyword sets its indicator when any input-capable field of
the record format carries a modified-data tag (set when the user types; not
set by command or other keys). Consequences:

- the school picker opens first (exactly as for Cmd 02);
- after the picker closes (selection or cancel) the program always re-searches
  from the first page (BR-006), even when the picker was cancelled and no
  school changed.

So there is no way to apply a changed filter without passing through the
school picker, and every field-change + Enter response restarts the list
from page 1. Fields in the subfile rows (the 'I' column) are not part of the
control record, so they do not trigger this detection (BR-016).

*Evidence: record-level change-detection keyword on the control record, DSPF
line 43; nine input-capable fields on the control record, DSPF lines 48-112;
school picker block gated on the same indicator, lines 94-103; re-search
block lines 210-213; IBM CHANGE keyword reference, IBM i 7.5.*

## 5. Process Flow

As written in the staged source:

1. Open and chain the screen control file for the header (BR-002).
2. Resolve the user number from the user profile; unknown user gets user
   number 0 (BR-003).
3. Resolve the default school from the user access record (default flag
   'Y'); no record means blank school (BR-004).
4. Get the system date with century; pre-fill the remove date field with
   today (BR-005).
5. Run the initial search (BR-006): clear the subfile, position the waiting
   list at the school number, read forward to end of file, keep records that
   pass the remove date (BR-009), school (BR-007), course (BR-008), class
   number and contact number (BR-012), and preferred class time (BR-011)
   filters, and load a page of up to 20 rows (BR-013).
6. Display the screen (date/time header, school + name, course code +
   description, remove date, preference fields, subfile, error line).
7. Wait for the user; on each response:
   - Cmd 01 (Return) -> end (BR-017).
   - Cmd 02 (School), or a search field changed + Enter (BR-021) -> school
     picker; a confirmed selection updates the school field, a cancel leaves
     it unchanged (BR-006).
   - Cmd 03 (Course) or page-down (BR-014) -> course picker; a blank result
     (cancel) returns to the screen with no change; a confirmed course is
     looked up in the course master -- found: code and description shown
     (plus the dead re-search flag, BR-020); not found: course fields
     silently cleared (BR-008); on a confirmed course the next page is
     appended as a side effect (BR-014).
   - Validate the entered school, course, and remove date (BR-007, BR-008,
     BR-010); a failed validation redisplays the screen with the error and
     no re-search, so the failing field blocks the selection path until
     corrected.
   - If the re-search flag is set (every Cmd 02 response, including cancel,
     and every field change + Enter) -> clear the subfile, reposition at the
     school, reload the first page (BR-006).
   - If the subfile is not empty -> scan the loaded rows for 'I' marks; for
     each marked row clear the mark, write the row back, and display the
     detail screen (BR-016, BR-019).
   - Return to the screen and wait again.

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | School | Blank accepted ("all authorised schools"); if entered it must exist in the store table | "Please enter valid school number." (01) |
| V1a | School | Entered school must be authorised for the user (SGM527) | "You are not authorised to access this school." (03) |
| V2 | Course Code | Blank accepted ("all courses"); if entered it must resolve in the course master by short name | "Please enter valid course code." (02) |
| V3 | Remove Date | Must be a valid date in DDMMYYYY format (SGM525) | Message 13 -- referenced but not defined in the ERR block (blank error line) |
| V4 | Remove Date | Must be within the accepted year range (DAT506) | Message text supplied by DAT506 itself |

When validation runs: on Cmd 02 responses (selection or cancel) and on every
Enter (with or without a field change). It is skipped on the Cmd 03 /
page-down path (the program returns to the screen before the validation
section). A failed validation redisplays the screen with the error in the red
error line and does not re-run the search; because validation runs again on
the next qualifying response, a failing field blocks the re-search and the
selection scan until it is corrected.

## 7. Data Entities

| Business Entity | Physical File | Role in this module |
|---|---|---|
| Student Waiting List | SSTWLS | Read (via logical SSTWLSL3): source of the displayed list (position at school number, forward read to end of file; detail re-chain on school + creation date/time) |
| Store Table | TBLSTR | Read: store name for the school field and for detail; existence check for an entered school |
| Course Master | SGMCCT | Read: course description for the entered code and for detail (via logical SGMCCTL1) |
| Course Master By Short Name | SGMCCTL1 (logical on SGMCCT, unique on short name) | Read: the lookup path used for course validation and for the picker result |
| User Profile | MENUPRF | Read: chain by user ID to obtain the user number |
| User Access Level Control | SCHUAL | Read (via logical SCHUALL1): user's default school (default flag 'Y') |
| Screen Control | MENUCTL | Read: chain key record for the screen header |
| Current Date | INVDAT | Read (indirect, via DAT508): system date with century |

Detailed field-level definitions are in `SST988-ERD.md`.

## 8. External Interfaces

| Interface | Type | Direction | Purpose |
|---|---|---|---|
| SGM526 | CALLED program | Out | School search utility (Cmd 02 block); returns the selected school or blank (cancel). Source staged as a placeholder only -- its screen and behaviour are Unable to determine from source code |
| SWS561 | CALLED program | Out | Course picker (Cmd 03 / page-down block); returns a course short name or blank (cancel). Source staged (module SWS561CL) |
| SGM527 | CALLED program | Out | School authority check (user number, school number -> Y/N) |
| SGM525 | CALLED program | Out | Date format validity check (DDMMYYYY -> Y/N) |
| DAT506 | CALLED program | Out | Year range validation (returns its own error text) |
| DAT507 | CALLED program | Out | Date format conversion (DDMMYYYY <-> YYYYMMDD) |
| DAT508 | CALLED program | Out | 8-digit system date with century (reads INVDAT) |

No other external systems, interfaces, or output media are used by the
staged source. The display file is defined with the PRINT keyword, but the
program performs no printer writes.

## 9. Security and Authorization

- No program-level authentication: no CLP, no SGM580, no GETUSR (BR-001).
- Access is controlled by menu authority (who may open menu S644) and IBM i
  object authority on program SST988 and the files it opens.
- School-level data authorization is enforced in-program via the school
  authority check (SGM527): in "all schools" mode the list is restricted to
  records for schools the user is authorised for (per-record, silent skip);
  a specific entered school must be authorised (error 03).
- A user without a profile record gets user number 0 (BR-003): no default
  school, and the school authority checks will not authorise them.

## 10. Error Messages

Messages are defined in the program's ERR message array (only three texts
are defined):

| ID | Text | Raised when |
|---|---|---|
| 01 | Please enter valid school number. | Entered school not in the store table |
| 02 | Please enter valid course code. | Entered course not in the course master |
| 03 | You are not authorised to access this school. | SGM527 denies the entered school (the per-record variant during the list load skips silently) |
| 13 | (not defined in the ERR block) | Invalid remove date format -- the undefined slot displays a blank error line (BR-010) |

Errors are displayed in the red error line (row 20) of the screen; the
screen is redisplayed without rerunning the search. In addition, DAT506
supplies its own year-range error text.

## 11. Known Gaps and Business Risks

1. **Page-down (ROLLUP) is hijacked by the course picker (BR-014).** The
   page-down key and Cmd 03 share the same response indicator; pressing
   page-down opens the course picker. The next-page block runs only as a
   side effect of a non-cancelled picker result, appending rows without
   clearing the subfile or repositioning the file -- the first page stays as
   originally loaded and is not refiltered by the newly selected course.
   There is no pure page-down behaviour as staged.
2. **Page-size mismatch (BR-013).** The program loads up to 20 rows per page
   but the subfile holds 11 (displays 10); rows 11-20 are loaded but cannot
   be viewed, and the overflow behaviour is undeterminable from source.
3. **Field change + Enter opens the school picker (BR-021).** Typing into
   any of the nine search fields and pressing Enter (without Cmd 02)
   behaves like Cmd 02: the school picker opens first, then a full re-search
   from page 1 always runs -- even when the picker is cancelled and no school
   changed. There is no way to apply a changed filter without passing through
   the picker.
4. **A course selection never re-searches (BR-020).** The course-found branch
   sets the re-search flag, but the flow returns to the screen before the
   re-search block can read it; selecting a course only appends one page, so
   the first page remains unfiltered by the new course.
5. **Message 13 is referenced but not defined (BR-010).** An invalid remove
   date format displays an undefined message slot (blank error line).
6. **Unknown users get user number 0 (BR-003).** Such users have no default
   school and no authorised records; the initial page would be empty.
7. **SGM526 (school search utility) content not staged.** Only a placeholder
   stub is staged; its screen and behaviour are Unable to determine from
   source code.
8. **Silent screen-control failure (BR-002).** If MENUCTL cannot be chained,
   the program continues with a blank header instead of reporting it.
9. **Transitive date utilities only partially staged (BR-010).** The
   date-check chain includes a date-change utility staged as a stub and the
   INVDAT file definition is not staged, so some failure-mode detail of the
   year-range check is Unable to determine from source code.

## 12. Considerations for Modernisation

- Restore paging: give the page-down key its own response path (separate
  from the course command) and implement a true next-page read, and align the
  in-program page size with the subfile size so every loaded row is
  viewable.
- Make a course selection trigger the clear-and-reload re-search (the dead
  flag in the course-found branch shows the intent) so all pages reflect the
  newly selected course.
- Decide the field-change + Enter behaviour: either keep it as a re-query
  shortcut (and make the school picker optional in that path) or restrict the
  change detection to the fields the user expects.
- Define the missing error text for an invalid remove date format, and
  replace the ERR message array with a message file (QCPFMRG).
- Remove the dead duplicated re-search block and the never-set highlight
  indicator on the selection column.
- In a modern stack this module is a parameterised read-only query over one
  table with school authorization applied in the data layer, server-side
  pagination, and a detail page -- the authorization and filter logic
  (BR-007 to BR-012) translates directly.
---

## 9. User Stories

The following is the full User Stories document (identical to
`SST988-User-Stories.md`).

---

# Waiting List Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for module S644 "Waiting List Enquiry" (program SST988, no CLP
wrapper). Every story and acceptance criterion is traceable to the staged
source (SST988.RPG, 861 lines; SST988FM.DSPF, 239 lines). Where behaviour is
not provable from the staged source, the text says "Unable to determine from
source code."

The module is functional from the initial display: the command blocks in the
main loop are one-shot conditioned loops (BR-015), so every user response
terminates normally. Where the staged wiring deviates from the obvious
intended behaviour (page-down routed through the course picker, BR-014;
field change + Enter routed through the school picker, BR-021), the story
states the behaviour exactly as staged.

## Metadata

| Item | Value |
|---|---|
| Module | S644 -- Waiting List Enquiry |
| Primary Program | SST988 (RPG OPM) |
| Controller | None (no CLP; menu calls SST988 directly) |
| Menu | S644 "Waiting List Enquiry" |
| Access Level | Menu and IBM i object authority, plus in-program school-level authorization (SGM527) |
| Source Files | SST988.RPG (861 lines), SST988FM.DSPF (239 lines) |
| Source Folder | 01_SOURCE_FILE\SST988_Waiting_List_Enquiry\ |
| Written (source) | 25/01/2019, Janice Tay; amended 26/07/2019 (detail screen title) and 09/10/2019 (logic, design, file fields) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Module Access | US-001 |
| Epic 2: Initial Waiting List Page | US-002 |
| Epic 3: Refine The Search | US-003, US-004, US-005 |
| Epic 4: Page Through The Results | US-006 |
| Epic 5: View Entry Details | US-007 |
| Epic 6: Leave The Module | US-008 |

## How to Access This Module

The school administration user opens menu S644 "Waiting List Enquiry". The
program runs directly (no CLP, no program-level authority gate); access is
controlled by the menu and by IBM i object authority, and school-level data
authorization is enforced in-program. The first screen shows the system date
and time, a school field (pre-filled with the user's default school), a
course code field, a remove date field (pre-filled with today), preferred
class time fields (month/day/time/AM-PM), a preferred class number, a contact
number, and a subfile of waiting list entries.

## Epic 1: Module Access

### US-001 | Open the module from the menu
As a school administration user, I want to open "Waiting List Enquiry" from
the menu, so that I can check the waiting list.

Acceptance criteria:
- The menu option S644 starts program SST988 directly; there is no CLP
  wrapper and no program-level authentication step in the staged source.
- The screen header is loaded from the screen control file; if that lookup
  fails the screen still opens (header blank) and the module remains usable
  (BR-002).
- My user number is taken from my user profile record; if I have no profile
  record, user number 0 is used and I get no default school and no authorised
  records (BR-003).
- The school field is pre-filled with my default school (the store number
  from my access record with default flag 'Y') and the store name is shown
  beside it; if I have no default record the school field is blank, meaning
  "all authorised schools" (BR-004).
- The screen shows the system date (with century, from the DAT508 utility)
  and time at the top, the "Waiting List Enquiry" title, the filter fields,
  the subfile, and the help lines "Cmd 01 = Return", "Cmd 02 = School",
  "Cmd 03 = Course".

Related rules: BR-001, BR-002, BR-003, BR-004

## Epic 2: Initial Waiting List Page

### US-002 | See the initial waiting list page
As a school administration user, I want the screen to show waiting list
entries immediately, so that I can check the current waiting list without
entering anything.

Acceptance criteria:
- The remove date field is pre-filled with today's date (not blank); the
  initial list therefore shows entries not yet removed -- entries whose
  remove date is on or after today, or whose remove date is blank -- for the
  default school (BR-005, BR-009).
- With my default school pre-filled, the list shows entries for that school;
  with a blank school it shows entries for every school I am authorised for
  (per-record authorization, unauthorized schools silently excluded)
  (BR-004, BR-007).
- Each row shows: the selection column (for 'I'), the school number (red),
  the course code (yellow), the date of birth (DD MM YYYY), and the entry's
  first three preferred class slots (intake month, day, start time, AM/PM)
  under the column heading "1st Choice / 2nd Choice / 3rd Choice".
- The subfile displays at most 10 rows per page (subfile size 11, page 10);
  the program loads up to 20 rows, and rows beyond the subfile capacity are
  not visible (BR-013).
- If there are no matching entries, the screen displays an empty subfile
  area.
- The remove date filter is active for the initial load in its default
  (today) form (BR-005).

Related rules: BR-005, BR-006, BR-007, BR-009, BR-013

## Epic 3: Refine The Search

### US-003 | Restrict the list to a specific school
As a school administration user, I want to enter a school number (or use
Cmd 02 to look my school up) and get the waiting list for that school, so
that I can work on one school at a time.

Acceptance criteria:
- Cmd 02 (School) opens the school search utility; a confirmed selection
  loads the returned school number into the school field, a cancel leaves
  the field unchanged (BR-006). The utility's own screen and behaviour are
  Unable to determine from source code (its staged source is a placeholder
  stub).
- A blank school is accepted and the school name shows "Blank for all
  authorised schools"; an entered school must exist in the store table
  (error "Please enter valid school number.") and must be authorised for me
  (error "You are not authorised to access this school.") (BR-007).
- After the picker closes -- whether I select a school or cancel -- the
  search re-runs from the first page: the subfile is cleared, the waiting
  list is repositioned at the school number, and the first page is reloaded
  (BR-006).
- The store name is displayed beside the school field when valid.

Related rules: BR-006, BR-007, BR-021

### US-004 | Restrict the list by course code
As a school administration user, I want to enter a course code (or use
Cmd 03 to pick a course) and get the waiting list for that course, so that I
can see who is waiting for a specific course.

Acceptance criteria:
- Cmd 03 (Course) opens the course picker; a blank result (cancel) returns
  to the screen with no change (BR-014).
- A picked course is looked up in the course master: when found, the course
  code and its description are shown on the screen; when not found, the
  course fields are silently cleared (no error message) (BR-008).
- A blank course is accepted in the explicit validation (which runs on Cmd 02
  responses and every Enter, not on the Cmd 03 / page-down path) and the
  description shows "Blank for all courses"; an entered course must resolve
  in the course master by short name (error "Please enter valid course
  code."), and its description is echoed beside the code (BR-008).
- Behaviour as staged: a confirmed course selection does not re-run the
  search. It appends one further page of rows to the subfile (read forward
  from where the previous page stopped) without clearing the subfile or
  repositioning the file, so the first page stays as originally loaded and
  is not refiltered by the newly selected course (BR-014, BR-020). The
  course filter takes effect for the user when the course code field is then
  part of a re-search (for example a subsequent Cmd 02 or field change +
  Enter, BR-006).

Related rules: BR-006, BR-008, BR-014, BR-020

### US-005 | Filter by remove date, preferred class time, class number, and contact number
As a school administration user, I want to combine the remove date,
preferred class time (month/day/time/AM-PM), preferred class number, and
contact number filters, so that I can find entries matching specific
criteria.

Acceptance criteria:
- Remove date: must be a valid date in DDMMYYYY format (on failure an error
  line is shown from a message slot whose text is not defined in the staged
  source) and within the accepted year range (utility-supplied message)
  (BR-010). Entries shown are those not removed before the entered date:
  records whose remove date is on or after the entered date, plus records
  with a blank remove date; records removed strictly before the entered date
  are excluded; a blank field shows every entry (BR-009).
- Preferred class time: an entry matches when any of its up to five
  preferred slots matches every preference element I entered; all-blank
  preferences apply no preference filter (BR-011).
- Preferred class number (zero = all) and contact number (blank = all) are
  exact-match filters (BR-012).
- Changing any of the nine search fields and pressing Enter (without a
  command key) re-runs the search from the first page -- but as staged it
  first opens the school picker (the field change sets the same response
  indicator as Cmd 02), and the re-search runs after the picker closes,
  whether I select a school or cancel (BR-021, BR-006).
- Validation of the entered school, course, and remove date runs on Cmd 02
  responses and on every Enter (with or without a field change); a failed
  validation shows the error and does not re-search, so I must correct the
  field before the new filter can take effect (Section 6 of the Business
  Rules Wiki).

Related rules: BR-006, BR-009, BR-010, BR-011, BR-012, BR-021

## Epic 4: Page Through The Results

### US-006 | Page down through the results
As a school administration user, I want to press the page-down (rollup) key
to see the next page of waiting list entries, so that I can view all
matching entries.

Acceptance criteria as staged:
- Page-down is shown on the subfile when it is not empty.
- Behaviour as staged: the page-down key and Cmd 03 (Course) share the same
  response indicator, so pressing page-down opens the course picker (BR-014).
  If I cancel the picker (blank result), I return to the screen with no
  change. If I confirm a course, one further page of rows is appended to
  the subfile (forward read from where the previous page stopped) -- but the
  subfile is not cleared and the file is not repositioned, so the first page
  stays as originally loaded (BR-014, BR-020).
- There is no pure page-down behaviour as staged; this is a confirmed
  defect (Known Gap 1).
- Each page holds at most 10 visible rows (subfile size 11, page 10), even
  though the program loads up to 20 rows (BR-013).

Related rules: BR-013, BR-014, BR-020

## Epic 5: View Entry Details

### US-007 | View the full detail of a waiting list entry
As a school administration user, I want to mark a row with 'I' and press
Enter to see the full detail of that waiting list entry, so that I can check
the student's complete profile and all five preferred class slots.

Acceptance criteria:
- The help line "'I' = View Details" is shown when the subfile has rows.
- Marking 'I' on a row and pressing Enter (a plain Enter with no command key
  and no field changed) goes directly to the selection scan: marking 'I'
  does not open the school picker (subfile row fields are not part of the
  control record's change detection, BR-021).
- For each 'I' marked row, in row order: the mark is cleared, the row is
  written back, and the detail screen is displayed for that entry; multiple
  marked rows are shown in sequence, one detail screen per marked row
  (BR-016).
- Before the scan, validation of the entered school, course, and remove date
  runs (as on every Enter): if any entered field is invalid, the error is
  shown and the detail view is not opened until the field is corrected
  (Section 6 of the Business Rules Wiki).
- The detail screen shows: school number and store name, course code and
  description, the student's names (first/surname, middle/last, other),
  student number, date of birth, contact name, contact number, e-mail,
  trial-lesson flag, preferred class number, remark, remove date, and all
  five preferred class slots (intake month, day, start time, AM/PM) (BR-019).
- The detail record is re-read by school number plus creation date and
  creation time; if that re-read fails the program returns to the list
  (BR-019).
- Any key on the detail screen returns to the list.

Related rules: BR-016, BR-019, BR-021

## Epic 6: Leave The Module

### US-008 | Leave the module with Cmd 01
As a school administration user, I want to press Cmd 01 (Return) to leave,
so that I can get back to the menu quickly.

Acceptance criteria:
- Cmd 01 on the main screen ends the program and returns to the calling
  menu (BR-017).
- No data is created, updated, or deleted by this module in any scenario
  (the module is enquiry-only; the only write in the source is a
  display-file subfile write-back in the selection path) (BR-018).
- No confirmation is required to leave.

Related rules: BR-017, BR-018

## Known Gaps and Business Risks (from the User Stories)

1. **Page-down (ROLLUP) is hijacked by the course picker (US-006).** The
   page-down key and Cmd 03 share the same response indicator; pressing
   page-down opens the course picker, and the next page is only appended as
   a side effect of a confirmed course selection (subfile not cleared, file
   not repositioned). There is no pure page-down behaviour as staged
   (BR-014).
2. **A course selection never re-searches (US-004).** The course-found
   branch sets the re-search flag, but the flow returns to the screen before
   it can be read; the first page remains unfiltered by the new course
   (BR-020).
3. **Field change + Enter opens the school picker (US-005).** Typing into
   any of the nine search fields and pressing Enter behaves like Cmd 02: the
   school picker opens first, then a full re-search from page 1 always runs,
   even if the picker is cancelled (BR-021).
4. **Page-size mismatch (US-002, US-006).** The program loads up to 20 rows
   per page but the subfile holds 11 (displays 10); rows 11-20 are loaded
   but cannot be viewed (BR-013).
5. **The initial list is the current waiting list, not the history (US-002).**
   The remove date field is pre-filled with today, so the initial page shows
   entries not yet removed; the "Blank For All" option (clear the field) is
   the way to see already-removed entries (BR-005). The screen label "Remove
   Date >= :" matches the coded comparison (BR-009).
6. **Message 13 (invalid remove date format) has no defined text in the
   staged source (US-005)** (BR-010).
7. **The school search utility (SGM526) content is not staged (US-003).**
   Only a placeholder stub is staged; its screen and behaviour are Unable to
   determine from source code.
---

## 9A. Embedded ERD (Business View)

The following is the full ERD document (identical to `SST988-ERD.md`).

---

# Waiting List Enquiry
## Entity Relationship Diagram (Business View)
> **Module:** S644 -- Waiting List Enquiry (SST988)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SSTWLS (logical SSTWLSL3), TBLSTR, SGMCCT (logical SGMCCTL1), MENUPRF, SCHUAL (logical SCHUALL1), MENUCTL, INVDAT (indirect via DAT508)
> **Document Standard:** Business View v2 -- entity names in UPPER_SNAKE with business-term attributes
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Entity | Physical Object | Key | Role in this module |
|---|---|---|---|
| WAITING_LIST_ENTRY | SSTWLS (accessed via logical SSTWLSL3) | School number, creation date, creation time | Read: source of the displayed list (position at school number, forward read to end of file) and of the detail record (re-chain on the full key) |
| STORE | TBLSTR | Store number | Read: store name for the school field and detail; existence check for an entered school |
| COURSE_MASTER | SGMCCT | Course number | Read: course description lookup |
| COURSE_MASTER_BY_SHORT_NAME | SGMCCTL1 (logical on SGMCCT, unique) | Course short name | Read: the lookup path used by the program |
| USER_PROFILE | MENUPRF | User profile (user ID) | Read: chain by sign-on user ID to obtain the user number |
| USER_ACCESS | SCHUAL (accessed via logical SCHUALL1) | User number, store number | Read: the user's default school (default flag 'Y') |
| SCREEN_CONTROL | MENUCTL | Key 1 record | Read: screen header text |
| CURRENT_DATE | INVDAT | Key 1 record | Read (indirect, via DAT508): system date with century |

No entity is written: SST988 is enquiry-only (the only write in the source
is a display-file subfile write-back in the selection path).

## 2. ERD Diagram

> **Figure 4 -- ERD** (rendered image to be created separately:
> `diagrams/fig4_erd.jpg`)

```mermaid
erDiagram
    WAITING_LIST_ENTRY }o--|| STORE : "school number"
    WAITING_LIST_ENTRY }o--|| COURSE_MASTER_BY_SHORT_NAME : "course code matches short name"
    COURSE_MASTER ||--|| COURSE_MASTER_BY_SHORT_NAME : "keyed by course short name"
    USER_ACCESS }o--|| USER_PROFILE : "user number"
    USER_ACCESS }o--o| STORE : "default school"

    WAITING_LIST_ENTRY {
        int SWTRNM "school number, key field 1"
        string SWFNAM "first or surname"
        string SWLNAM "middle or last name"
        string SWONAM "other name"
        int SWBDAT "date of birth, DDMMYYYY"
        int SWNUMB "student number"
        string SWCNAM "contact name"
        string SWSHPN "contact number"
        string SWEMIL "e-mail"
        string SWGCNM "course code"
        string SWTRIL "trial lesson flag"
        int SWCLSN "preferred class number"
        string SWSRMK "remark"
        int SWRMVD "remove date, DDMMYYYY"
        int SWMSCD "creation date, key field 2"
        int SWMSCH "creation time, key field 3"
        int SWMTH1 "preferred slot 1 intake month"
        string SWDAY1 "preferred slot 1 day"
        int SWTIM1 "preferred slot 1 start time"
        string SWDAP1 "preferred slot 1 AM or PM"
    }
    STORE {
        int STRNUM "store number, primary key"
        string STRNAM "store name"
    }
    COURSE_MASTER {
        int SGCNUM "course number, primary key"
        string SGCDSC "course description, 40 chars"
        string SGCSNM "course short name, 8 chars"
    }
    COURSE_MASTER_BY_SHORT_NAME {
        string SGCSNM "course short name, unique key"
    }
    USER_PROFILE {
        string MENPRF "user profile, user ID, primary key"
        int MENUSR "user number"
    }
    USER_ACCESS {
        int SCHNUM "user number, key field 1"
        int STRNUM "store number, key field 2"
        string SCHALN "user access level"
        string SCHDFS "default flag"
    }
    SCREEN_CONTROL {
        string CTLNAM "system name"
        string CTLCTR "system name centered, header"
        string CTLSCR "screen name"
    }
    CURRENT_DATE {
        date INVDAT_date "system date with century"
    }
```

Note: WAITING_LIST_ENTRY carries five preferred class slots; the attribute
block above shows slot 1 (SWMTH1/SWDAY1/SWTIM1/SWDAP1 through
SWMTH5/SWDAY5/SWTIM5/SWDAP5) for brevity. The list rows display slots 1-3;
the detail screen shows all five.

## 3. Entity Definitions

### WAITING_LIST_ENTRY (SSTWLS, "Student Waiting List File")

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SSTWLS.pf`); accessed in this
module via logical `SSTWLSL3` (key: school number, creation date and
creation time, both descending). Business terms from the file's column
headings:

| Field | Type | Business term |
|---|---|---|
| SWTRNM | numeric 3 0 | School (key field 1) |
| SWFNAM | char 12 | First/Surname |
| SWLNAM | char 16 | Middle/Last Name |
| SWONAM | char 16 | Other Name |
| SWBDAT | numeric 8 0 | Date Of Birth |
| SWNUMB | numeric 8 0 | Student Number |
| SWCNAM | char 44 | Contact Name |
| SWSHPN | char 8 | Contact Number |
| SWEMIL | char 80 | E-mail |
| SWGCNM | char 8 | Course Code |
| SWTRIL | char 1 | Trail Lesson ? |
| SWCLSN | numeric 8 0 | Class # (preferred) |
| SWSRMK | char 250 | Remark |
| SWRMVD | numeric 8 0 | Remove Date |
| SWMSCD | numeric 8 0 | Creation Date (key field 2) |
| SWMSCH | numeric 6 0 | Creation Time (key field 3) |
| SWMSCM | numeric 5 0 | Creation By |
| SWMSUD | numeric 8 0 | Updated Date |
| SWMSUH | numeric 6 0 | Updated Time |
| SWMSUM | numeric 5 0 | Updated By |
| SWMTH1..SWMTH5 | numeric 6 0 | Month 1..5 (preferred intake month) |
| SWDAY1..SWDAY5 | char 1 | Day 1..5 |
| SWTIM1..SWTIM5 | numeric 4 0 | Time 1..5 (start time) |
| SWDAP1..SWDAP5 | char 2 | AM/PM 1..5 |

### STORE (TBLSTR, "MMS Store Table")

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`), UNIQUE, keyed on
STRNUM. Fields used by this module:

| Field | Type | Business term |
|---|---|---|
| STRNUM | numeric 3 0 | Store Number (primary key) |
| STRNAM | char 30 | Store Name |

### COURSE_MASTER (SGMCCT)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf`). Fields used:

| Field | Type | Description |
|---|---|---|
| SGCNUM | numeric 6 0 | Course number (primary key) |
| SGCDSC | char 40 | Course description |
| SGCSNM | char 8 | Course short name |

### COURSE_MASTER_BY_SHORT_NAME (SGMCCTL1)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf`): logical file
over SGMCCT, UNIQUE, keyed on SGCSNM (course short name). This is the access
path the program uses for course validation and detail.

### USER_PROFILE (MENUPRF)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`), UNIQUE, keyed
on MENPRF:

| Field | Type | Business term |
|---|---|---|
| MENPRF | char 10 | User Profile (user ID; the chain key is the sign-on user ID) |
| MENDEF | char 6 | Default Menu |
| MENJBD | char 10 | Default Job Desc |
| MENPRQ | char 10 | Override OutQ |
| MENUJQ | char 10 | Users Override JobQ |
| MENCMP | numeric 3 0 | Default G/L Company |
| MENUSR | numeric 5 0 | User Number (copied to the program's user number) |

### USER_ACCESS (SCHUAL, "User Access Level Control")

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf`), UNIQUE, keyed on
SCHNUM + STRNUM; accessed in this module via logical `SCHUALL1` (key: user
number, default flag descending, store number):

| Field | Type | Business term |
|---|---|---|
| SCHNUM | numeric 5 0 | User Number |
| STRNUM | numeric 3 0 | Store Number (the user's school for this access record) |
| SCHALN | numeric 1 0 | User Access Level |
| SCHDFS | char 1 | Default Flag ('Y' = the user's default school record) |

### SCREEN_CONTROL (MENUCTL)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`); key 1 record
chained at start-up:

| Field | Type | Description |
|---|---|---|
| CTLNAM | char 40 | System name |
| CTLCTR | char 40 | System name centered (shown on the list and detail headers) |
| CTLSHT | char 10 | Short name |
| CTLSCR | char 78 | Screen name (shown on the screen-control line) |

### CURRENT_DATE (INVDAT)

System date file, read indirectly: SST988 calls DAT508, which chains INVDAT
(key 1) and converts the date to 8-digit DDMMYYYY with century (DAT508 staged
in `01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg`; DAT508 itself calls DATCHG and
DAT505).

## 4. Relationship Descriptions

1. **WAITING_LIST_ENTRY to STORE (many to one, via school number).** Each
   waiting list entry carries a school number that should match a store
   record. The program resolves the store name for display (list-load school
   echo at start-up, entered-school validation, detail screen); an entered
   school that has no store record raises error 01.
2. **WAITING_LIST_ENTRY to COURSE_MASTER_BY_SHORT_NAME (many to at-most-one,
   via course code).** Each entry carries a course code that should match a
   course master short name. The program resolves the description for detail
   (blank on failure); there is no physical key relationship in the staged
   definitions -- the match is an application-level convention.
3. **COURSE_MASTER to COURSE_MASTER_BY_SHORT_NAME (one to one, logical
   view).** SGMCCTL1 is a unique logical view of SGMCCT keyed on the course
   short name; it is the access path used by all course lookups in this
   module.
4. **USER_ACCESS to USER_PROFILE (many to at-most-one, via user number).**
   The user profile (keyed by user ID) stores the user number; each access
   record carries that user number. The program chains the profile by the
   sign-on user ID to obtain the user number, then chains the access records
   by user number + default flag 'Y'. A user without a profile record gets
   user number 0 and matches no access record.
5. **USER_ACCESS to STORE (many to one, via store number).** Each access
   record points at the school it applies to; the record with default flag
   'Y' supplies the default school shown on the screen.
6. **SCREEN_CONTROL, CURRENT_DATE: independent.** Both are single-record
   reference files used for screen presentation; they have no data
   relationship to the waiting list data.

## 5. Key Design Notes

- The waiting list file is the single source of the displayed list; the
  store table and course master are pure description-lookup sources.
- The search order of the logical file is school number, then creation date
  and creation time (both descending): within a school, newer entries come
  first. The list load positions at the school number and reads forward, so
  each page shows the most recent entries of the school first.
- The creation date + creation time pair acts as the record identity: the
  detail screen re-chains on school + creation date + creation time, so
  paging plus selection can always recover the exact entry.
- The five preferred class slots are repeating groups stored inline (no
  child file). The list rows carry only slots 1-3; the detail screen shows
  all five; the preference filter compares against all five.
- SST988 performs no writes; the ERD is fully read-side.

## 6. Known Gaps and Migration Notes

- **No write side to model.** When this module is modernised as a read-only
  list page, the modelling work is a view over WAITING_LIST_ENTRY joined to
  STORE and COURSE_MASTER, with school authorization applied in the data
  layer, server-side pagination, and a detail page keyed on (school,
  creation date, creation time).
- **The course-code to course-master match is application-level** (no key
  relationship in the staged definitions); a data-quality join in a modern
  schema.
- **DATCHG and DAT505 (cal callees) and INVDAT (file)** are transitive
  dependencies of the date utility; not required for this module's data
  model.
- **The repeating preferred-slot group** (5 slots x 4 fields) is a classic
  1NF violation; a modern schema would use a child table
  WAITING_LIST_PREFERENCE (entry key, slot number, month, day, time, ampm).

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Not rendered in this markdown build (mermaid block above is the source) |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial markdown ERD (Business View v2) from staged source SST988.RPG / SST988FM.DSPF and staged file definitions |
---

## 10. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | School (WTRNUM) | Blank accepted (all authorised schools); otherwise must CHAIN in TBLSTR | ERR 01 "Please enter valid school number." + highlight 21 |
| V2 | School authority | User must be authorised for the entered school (SGM527 OUTCDA = 'Y') | ERR 03 "You are not authorised to access this school." + highlight 21 |
| V3 | Course code (WGCSNM) | Blank accepted (all courses); otherwise must CHAIN in SGMCCTL1 | ERR 02 "Please enter valid course code." + highlight 20 |
| V4 | Remove Date >= (VRMVDT) | Zero accepted (no filter); otherwise must be a valid DDMMYYYY calendar date (SGM525) | ERR slot 13 -- not defined in staged source, so a blank error line + highlight 22 |
| V5 | Remove Date >= (VRMVDT) | If entered, the year must be in the permitted range (DAT506) | DAT506-supplied message + highlight 22 |

Validation runs on Cmd 02 responses (selection or cancel) and on every Enter,
whether or not a field was changed. It is skipped on the Cmd 03 / page-down
path: the program returns to the screen at line 112 (picker cancelled) or
line 131 (after the appended page) before reaching this section. A failed
validation redisplays the screen with the error line and highlight set; no
search, reload, or selection processing runs in that round. The error line
and highlights 20-23 are cleared at the start of every round (line 83-84).

## 11. Business Objects

| Object | Kind | Notes |
|---|---|---|
| Waiting list list row | Subfile row (SCRN2) | 'I' selection, school, course code, DOB, three preferred choices, hidden creation date and creation time fields (used to re-fetch the record) |
| Waiting list detail | Detail screen (SCRN4) | Full record: names, student number, DOB, contact details, email, trial-lesson flag, preferred class, remark, remove date, five preferred choices |
| Search criteria | Screen fields (SCRN1) | School + name echo, course code + description echo, remove date, preferred month/day/time/AM-PM, preferred class, contact number |
| Error line | Screen field (SCRN3) | 60-character red line, row 20 |
| Screen header | Screen-control text (MENUCTL) | Centre name (SCRN1/SCRN4 header) and screen name (SCRN3/SCRN4 command lines) |

## 12. Database Analysis

### 12.1 ERD Diagram

See Section 9A (embedded ERD, identical to `SST988-ERD.md`).

### 12.2 Files Read

| File | Format/Logical | Accesses | Purpose |
|---|---|---|---|
| SSTWLSL3 | K (keyed, as defined in production) | SETLL (line 255), READ to EOF (lines 270, 373), CHAIN by hidden key (line 391) | Source of the displayed list and the detail record |
| TBLSTR | K (keyed) | CHAIN (lines 55, 139, 396) | Default/entered school name, school existence validation, detail school name |
| SGMCCTL1 | K (keyed; course-master access path) | CHAIN (lines 114, 166, 400) | Course validation and course number/description lookup (search result, entered code, detail) |
| SCHUALL1 | K (keyed) | CHAIN by user number + 'Y' (line 52) | Default school (user's assigned school) |
| MENUPRF | K (keyed) | CHAIN by user ID (line 48) | Menu user number passed to the search/authority programs |
| MENUCTL | IF E DISK UC | OPEN, CHAIN key 1, CLOSE (lines 44-46) | Screen header |
| INVDAT | via DAT508 only | (indirect) | System date with century |

### 12.3 Files Written

None. SST988 is enquiry-only (BR-018). The single UPDAT to the display-file
subfile (line 231) blanks the 'I' selection after a detail view; it does not
touch any database file.

## 13. Data Flow

1. MENUCTL key record -> screen header fields (CTLCTR on SCRN1/SCRN4, CTLSCR
   on SCRN3/SCRN4).
2. MENUPRF (by user ID) -> menu user number -> user-number parameter of
   SGM526, SWS561, SGM527.
3. SCHUALL1 (by user + 'Y') -> default school number -> TBLSTR -> school name
   echo on the main screen.
4. INVDAT (via DAT508) -> screen date (header) and the default "Remove Date >="
   filter (converted to YYYYMMDD via DAT507).
5. User entry: school, course code, remove date, preferred month/day/time/
   AM-PM, preferred class, contact number on SCRN1.
6. School/course searches (Cmd 02 / Cmd 03 or page-down) -> SGM526 / SWS561 ->
   adopted school / course code -> TBLSTR / SGMCCTL1 -> name/description
   echoes; a Cmd 02 response or a search-field change + Enter re-searches the
   list from page 1 (BR-006, BR-021).
7. Page load (NEWOPT -> LDSFLE): SETLL SSTWLSL3 at school; forward READ ->
   per record: remove-date, school, SGM527 authority, course, preferred
   class, contact number, and preferred-intake (CHKCON) tests; passing record
   -> subfile row fields (school, course, DOB converted via DAT507, choices
   1-3, hidden key fields) -> WRITE SCRN2.
8. Detail (DSPDTL): hidden row key -> CHAIN SSTWLSL3 -> TBLSTR school name,
   SGMCCTL1 course number/description -> DOB and remove date converted via
   DAT507 -> detail work fields -> EXFMT SCRN4.
9. Validation failures -> ERROR line (SCRN3) + highlights 20/21/22.

No data leaves the system (no printer output; the only out-and-back calls are
the date/search/authority utilities).

## 14. User Interface Analysis

### 14.1 SCRN1 -- Main Screen (SFLCTL of SCRN2)

| Item | Position | Attributes |
|---|---|---|
| System name | 1/19 | REFFLD CTLCTR (MENUCTL), reverse, white |
| 'SST988' label | 1/3 | constant, white |
| 'Date:' / SCDATE | 1/65-1/71 | yellow, edit '  /  /    ' |
| 'Waiting List Enquiry - ' title | 2/19 | white, reverse |
| 'Time:' / TIME | 2/65-2/71 | yellow |
| 'School.........:' / WTRNUM | 4/3-4/20 | 3-digit numeric input; underlined; reverse+protected on indicator 21 |
| WTRNAM (school name) | 4/32 | 30A output, yellow |
| 'Course Code....:' / WGCSNM | 5/3-5/20 | 8A input; underlined; reverse+protected on indicator 20 |
| WGCDSC (course description) | 5/32 | 40A output |
| 'Preferred Mth/Day/Time/AM or PM:' | 6/3 | constant |
| WSWMTH / WSWDAY / WSWTIM / WSWDAP | 6/36, 6/45, 6/49, 6/56 | optional preference inputs (month 6-digit, day 1A, time 4-digit, AM/PM 2A), underlined |
| 'Prefer Cls#:' / WWCLSN | 6/60-6/73 | 8-digit numeric input, underlined |
| 'Contact #..:' / WWSHPN | 7/3-7/16 | 8A input, underlined |
| 'Remove Date >= :' / VRMVDT | 7/32-7/49 | 8-digit numeric input, edit '  /  /    ', underlined; reverse+protected on indicator 22 |
| '(Blank For All)' | 7/60 | constant |
| Subfile column heading | 9/2 | underlined: "I Sch Course DOB <- 1st Choice --> <- 2nd Choice --> <- 3rd Choice -->" |
| Subfile control | -- | SFLSIZ 11, SFLPAG 10, SFLRCDNBR SFSTRT; SFLCLR on 50; SFLDSPCTL N50; SFLDSP N50 51; N55 ROLLUP(03); CHANGE(02); CF01/CF02/CF03; KEEP/BLINK/OVERLAY |

### 14.2 SCRN2 -- Subfile Row

| Item | Position | Attributes |
|---|---|---|
| SEL ('I' selection) | 10/2 | 1A input; underlined; reverse+protected on indicator 29 (not referenced by the program) |
| XWTRNM (school) | 10/4 | 3-digit numeric output, zero-decimals, red |
| XWGCSN (course code) | 10/8 | 8A output, yellow |
| XWBDAT (DOB) | 10/17 | 8-digit numeric output, edit '  /  /    ' |
| 1st choice: XWMTH1 / XWDAY1 / XWTIM1 / XWDAP1 | 10/28, 10/35, 10/37, 10/43 | month (pink), day (yellow), time (edit '  :  '), AM/PM (blue) |
| 2nd choice: XWMTH2 / XWDAY2 / XWTIM2 / XWDAP2 | 10/46, 10/53, 10/55, 10/61 | same attributes |
| 3rd choice: XWMTH3 / XWDAY3 / XWTIM3 / XWDAP3 | 10/64, 10/71, 10/73, 10/79 | same attributes |
| XWMSCD (creation date) | hidden | 8-digit numeric, part of the detail re-fetch key |
| XWMSCH (creation time) | hidden | 6-digit numeric, part of the detail re-fetch key (with school + creation date it identifies the entry) |

### 14.3 SCRN3 -- Criteria Panel Bottom / Error Screen

| Item | Position | Attributes |
|---|---|---|
| ERROR | 20/9 | 60A output, red |
| CTLSCR (screen name) | 21/2 | REFFLD CTLSCR (MENUCTL), white |
| 'Cmd 01 = Return' | 22/2 | constant, white |
| "'I' = View Details" | 23/24 | constant, green; shown only when the subfile has rows (indicator 51) |
| 'Cmd 02 = School' | 23/2 | constant, white |
| 'Cmd 03 = Course' | 24/2 | constant, white |

### 14.4 SCRN4 -- Detail Screen

| Item | Position | Attributes |
|---|---|---|
| 'SST988-2' label | 1/2 | constant, white |
| CTLCTR (system name) | 1/18 | REFFLD CTLCTR (MENUCTL), reverse, white |
| 'Date:' / SCDATE | 1/65-1/71 | high intensity, yellow, edit '  /  /    ' |
| 'Waiting List Enquiry - ' title | 2/18 | white, reverse |
| 'Time:' / TIME | 2/65-2/71 | yellow |
| 'School..............:' / YWTRNM / YTRNAM | 3/2-3/34 | 3-digit numeric output (green) + 30A output (blue) |
| 'Course Code.........:' / YWGCNM / YGCDSC | 4/2-4/34 | 8A output (green) + 40A output (yellow) |
| 'Waiting List Name...:' / YWFNAM / YWLNAM / YWONAM | 5/2-5/56 | first name (12A), last name (16A), owner name (16A), all blue |
| 'Student #...........:' / YWNUMB | 6/24 | 8-digit numeric output, pink |
| 'Date Of Birth.......:' / YWBDAT | 6/61 | 8-digit numeric output, edit '  /  /    ', red |
| 'Contact Name........:' / YYCNAM | 7/24 | 44A output, yellow |
| 'Contact #...........:' / YWSHPN | 8/24 | 8A output, pink |
| 'Email:' / YWEMIL | 9/9 | 70A output, green |
| 'Trial Lesson ?......:' / YWTRIL | 10/24 | 1A output, red |
| 'Preferred Class #...:' / YYCLSN | 10/52 | 8-digit numeric output, teal |
| 'Remark:' / YWSRMK | 11/10 | 250A output |
| 'Remove Date.........:' / YWRMVD | 15/23 | 8-digit numeric output, edit '  /  /    ', yellow |
| Choice 1-5 rows: YWMTHn / YWDAYn / YWTIMn / YWDAPn | 17-21 | month (pink, edit '    /  '), day, start time (edit '  :  ', red), AM/PM (blue); column heading row 16 |
| CTLSCR (screen name) | 22/2 | REFFLD CTLSCR (MENUCTL), underlined, white |
| 'Cmd 01 = Return' | 23/2 | constant, white |

CF01 (clear fields on Cmd 01) and KEEP are defined on SCRN4.

## 15. Reports

None. The display file carries the `PRINT` capability keyword, but the program
performs no printer writes and no printer file is used.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Called at | Parameters | Purpose |
|---|---|---|---|
| DAT508 | lines 59-60 | SCDATE (8, returned) | 8-digit system date with century (DDMMYYYY) |
| DAT507 | lines 64-68 | SCDATE in, 'DMY'->'YMD', WSYSDT out | System date to YYYYMMDD |
| SGM526 | lines 96-98 | INUSR# (50) in, ZTRNUM (30) out | Interactive school search (Cmd 02); returns selected school number (0 = none) |
| SWS561 | lines 109-111 | INUSR# (50) in, WGCSNM in / XGCSNM (8) out | Interactive course code search (Cmd 03); returns selected course code (blank = none) |
| SGM527 | lines 149-152 | INUSR# (50), WTRNUM (30) in, OUTCDA (1) out | School authority check for the entered school ('Y' = OK, else error 03) |
| SGM525 | lines 182-184 | VRMVDT (80) in, ERRFDT (1) out | DDMMYYYY calendar-date format check ('Y' = invalid) |
| DAT506 | lines 192-195 | VRMVDT (80) in, ERRFDT (1) out, ERROR out | Permitted year-range check (supplies its own message) |
| DAT507 | lines 203-207 | VRMVDT in, 'DMY'->'YMD', WRMVDT out | Remove date to YYYYMMDD for the filter |
| SGM527 | lines 304-307 | INUSR# (50), SWTRNUM (30) in, OUTCDA (1) out | Per-record school authority check when listing all schools |
| DAT507 | lines 344-348 | SWBDAT in, 'YMD'->'DMY', XWBDAT out | List-row DOB to display format |
| DAT507 | lines 408-412 | SWBDAT in, 'YMD'->'DMY', YWBDAT out | Detail DOB to display format |
| DAT507 | lines 420-424 | SWRMVD in, 'YMD'->'DMY', YWRMVD out | Detail remove date to display format |

No CALLOUTs. No other program calls.

### 16.2 Display Files

| File | Formats | Notes |
|---|---|---|
| SST988FM | SCRN1 (SFLCTL), SCRN2 (SFL, RRN alias), SCRN3 (panel), SCRN4 (detail) | 24x80, CHGINPDFT(CS), MSGLOC(24), PRINT capability (unused) |

## 17. Error Handling

- **ERR message array** (E spec line 23: 1 x 20, 60 chars): slots 01-03 carry
  text ("Please enter valid school number.", "Please enter valid course
  code.", "You are not authorised to access this school."); slot 13 is
  referenced (line 186) but undefined in the staged source, so the remove-date
  format failure shows a blank error line (BR-010).
- **Display-level errors:** MOVEL of the message text into the 60-character
  ERROR field (lines 143, 154, 170, 186); the error line is cleared after each
  screen display (line 84) and shown in red on row 20 (SCRN3). The offending
  field is highlighted via indicators 20/21/22 (reverse + protected), cleared
  in bulk after each display (line 83).
- **Record-level indicators:** 99 (CHAIN failures: MENUCTL, school
  validation), 96 (SCHUALL1 / TBLSTR default / course lookups), 97 (MENUPRF),
  91 (detail re-fetch), 92 (detail course description), 55 (EOF on SSTWLSL3),
  57 (subfile-row chain) -- all handled inline; no error subroutine.
- **Silent paths:** a failed MENUPRF chain passes user number 0 (BR-003); a
  failed SCHUALL1 chain defaults the school to all schools (BR-004); a failed
  MENUCTL chain gives a blank header (BR-002); a failed detail re-fetch skips
  the detail silently (BR-019); unauthorised schools are skipped silently in
  all-schools mode (BR-007).
- **SETLL without a failure indicator** (line 255): if the waiting list file
  has no record at/after the school key, the file is positioned at end of file
  and the page load produces an empty subfile; no error is raised.

## 18. Security

- Menu/object authority only (BR-001): no CLP, no SGM580, no GETUSR.
- School-level data restriction is enforced in program via SGM527: an
  explicitly entered school must be authorised (error 03), and in all-schools
  mode every record's school is individually authority-checked and
  unauthorised schools are silently excluded (BR-007).
- The menu user number (MENUPRF) is passed to the school search, course
  search, and authority programs; a missing preference record results in user
  number 0 (BR-003).
- All file access is read-only; student personal data (names, DOB, contact
  number, email) is displayed only to menu-authorised users with school
  authority for the record's school.

## 19. Program Call Hierarchy

```
Menu S644 (Waiting List Enquiry)
`-- SST988 (RPG OPM)
    |-- [files] SST988FM (display), MENUCTL, MENUPRF, SGMCCTL1,
    |           TBLSTR, SCHUALL1, SSTWLSL3
    |-- DAT508 (RPG OPM, system date)
    |   |-- [file] INVDAT
    |   `-- DATCHG (RPG, date conversion; transitive)
    |-- DAT507 (RPG OPM, date format conversion)
    |-- DAT506 (RPG OPM, year-range check)
    |-- SGM525 (RPG OPM, date format check)
    |-- SGM526 (RPG OPM, interactive school search)
    |-- SGM527 (RPG OPM, school authority check)
    `-- SWS561 (RPG OPM, interactive course code search)
```

## 20. Component Dependency Diagram

```mermaid
flowchart LR
    MENU[S644 Waiting List Enquiry menu] --> SST988[SST988 RPG]
    SST988 --> SST988FM[SST988FM display file SCRN1 SCRN2 SCRN3 SCRN4]
    SST988 --> MENUCTL[MENUCTL screen control]
    SST988 --> MENUPRF[MENUPRF menu user preference]
    SST988 --> SCHUALL1[SCHUALL1 school-user assignment]
    SST988 --> TBLSTR[TBLSTR school table]
    SST988 --> SGMCCTL1[SGMCCTL1 course master by short name]
    SST988 --> SSTWLSL3[SSTWLSL3 waiting list detail]
    SST988 --> SGM526[SGM526 school search]
    SST988 --> SWS561[SWS561 course code search]
    SST988 --> SGM527[SGM527 school authority check]
    SST988 --> SGM525[SGM525 date format check]
    SST988 --> DAT506[DAT506 year-range check]
    SST988 --> DAT507[DAT507 date conversion]
    SST988 --> DAT508[DAT508 system date]
    DAT508 --> INVDAT[INVDAT system date file]
```

## 21. Logical Architecture

- **Presentation:** single 24x80 green-screen enquiry form with an 11-row
  subfile (10 displayed per page), a criteria/error panel record, and a
  separate detail screen record on the same display file; no popups, no print.
- **Application logic:** start-up initialisation, one display/validation loop
  with two command-driven interactive searches, and four subroutines (subfile
  clear + reposition, page load with seven filters, detail display, preferred
  intake matching). All logic is inside SST988.
- **Data:** read-only access to six physical/logical files plus the display
  file; the waiting list detail file is the queried table, the school table
  and course master are name/description lookups, and the school-user and
  menu-user files supply start-up defaults.

## 22. Diagram Index

| Figure | Conventional image path | Status in this build |
|---|---|---|
| Process flow | diagrams/fig1_process_flow.jpg | mermaid inline in Section 5.2 (not rendered) |
| Component dependency | diagrams/fig3_call_hierarchy.jpg | mermaid inline in Section 20 (not rendered) |
| ERD | diagrams/fig4_erd.jpg | mermaid inline in Section 9A (not rendered) |

## 23. Technical Observations

### 23.1 Code Complexity

- 861 lines; one display loop, four subroutines (NEWOPT ~14 lines, LDSFLE
  ~115 lines, DSPDTL ~73 lines, CHKCON ~394 lines), 20 decision points
  (Section 6).
- Indicator set: 02, 09, 10-17 (bulk), 20, 21, 22, 50, 51, 55, 57, 80, 91, 92,
  96, 97, 99, KA, KB, KC, LR plus SFLLOC (Section 7).
- Medium complexity overall; the bulk of the code is the CHKCON matching
  blocks (14 near-identical blocks covering the 15 entered-subset
  combinations) and the per-field copies into the list row and detail fields.

### 23.2 Notable Patterns

- **One-shot DO blocks around the pickers (BR-015):** the Cmd 02 school-search
  block (lines 94-103), the Cmd 03 course-search block (lines 107-126), the
  next-page block (lines 129-132) and the re-search block (lines 210-213) are
  `DO` ... `ENDDO indicator` constructs whose control variable is the (blank)
  F1/F2 fields: a counted loop of start 1, limit 1, with the conditioning
  indicator evaluated once at entry. Each block therefore runs at most once per
  screen response -- this is the family-wide idiom, not a loop and not a hang.
  Indicator 02 is set at lines 101 and 119 (the latter dead) and is reset by
  the screen input operation each round, so the re-search runs only for a
  Cmd 02 response or a changed field + Enter (BR-006); the duplicate 02 block
  (lines 215-218) is unreachable dead code (BR-020).
- **Page-down shares the course-search key (BR-014):** the subfile rollup key
  is conditioned by indicator 03 (`N55 ROLLUP(03)`, DSPF line 42) and Cmd 03 is
  `CF03(03)` (DSPF line 44). Pressing page-down leaves 03 on, so the course
  picker runs; the next page is appended only when the picker returns a
  non-blank code, and the append does not clear the subfile or reposition the
  file (BR-014).
- **Change-triggered reload (BR-021):** the control record's `CHANGE(02)`
  keyword (DSPF line 43) sets indicator 02 when any of the nine input-capable
  control fields is changed with Enter, which also opens the school picker and
  forces a rebuild from page 1 even when the picker is cancelled.
- **Per-record authority call:** in all-schools mode SGM527 is called once per
  candidate record inside the read loop (lines 302-311) -- a performance
  characteristic of the staged design.
- **ERR slot 13 referenced but undefined (BR-010):** the remove-date format
  error line is blank; only the field highlight signals the failure.
- **Page size vs subfile capacity (BR-013):** the page size variable is 20
  (line 62, change marker 09109) while the display file subfile holds 11 rows
  and displays 10, so rows 11-20 of each load are never visible.
- **Redundant copy:** the detail contact number is copied twice from the same
  source field (lines 405 and 415) -- no visible effect.
- **Detail key composition:** the detail re-fetch key list (lines 386-389) is
  school number + the two hidden subfile fields XWMSCD and XWMSCH, set from the
  record's creation date and creation time (lines 364-365) -- together with the
  school they identify the entry uniquely; the fields are not a duplicated
  value.
- **Indicator bulk-clears:** MOVEA '00000000' *IN,10 at start-up (line 75)
  and MOVEA '0000' *IN,20 after each display (line 83) -- the standard OPM
  idiom for clearing indicator ranges 10-17 and 20-23.
- **SGM526 / SWS561 invocation count:** each picker is called exactly once per
  corresponding key press (one-shot block, BR-015); the returned value is
  adopted when non-blank / non-zero and otherwise ignored (cancel).
- **Change-marker convention:** digits (08109, 09109), '-', and '|' in columns
  1-5 with column 7 = space are OPM change markers on ACTIVE code, not
  comments (see 23.4).

### 23.3 Missing Documentation

- SSTWLSL3 logical definition IS staged (`01_SOURCE_FILE\_SUBPROGRAMS\SSTWLSL3.lf`):
  file SSTWLS, key SWTRNM ascending, SWMSCD descending, SWMSCH descending --
  confirming the school + creation date + creation time access path.
- SGMCCTL1, TBLSTR, SCHUALL1, MENUPRF definitions are staged in
  `01_SOURCE_FILE\_SUBPROGRAMS\` (SGMCCTL1.lf, TBLSTR.pf, SCHUALL1.lf,
  MENUPRF.pf); the field names used by SST988 were checked against them.
- INVDAT (the system-date file used by DAT508) is not staged.
- SGM526 source is staged only as a placeholder (SGM526.rpg, 155 bytes), so its
  internal behaviour cannot be documented; SGM526 is confirmed in production
  BIBASSRC/SCSRC by earlier module verification. The transitive date helper
  DATCHG is likewise staged only as a stub.
- Menu definition (menu name/option mapping) not in the staged source for
  this module; menu S644 "Waiting List Enquiry" per the task assignment.

### 23.4 Commented-out / removed code

- Column-7 '-' lines: **0**. Column-7 '*' comment lines: **156** (header,
  section banners, inline comments, ERR message data-area labels).
- Three preserved disabled statements inside comments (lines 349-351, column
  7 '*'), in the page-load subroutine: `Z-ADDSWCLSN XWCLSN`, `MOVELSWCNAM
  XWCNAM`, `MOVELSWSHPN XWSHPN`. They copy preferred class number, contact
  name, and contact number into subfile row fields (XWCLSN, XWCNAM, XWSHPN)
  that no longer exist in the current SCRN2 definition -- remnants of the
  pre-091019 screen layout. Noted here per the project rule; not treated as
  active behaviour.
- **Change markers in columns 1-5 on ACTIVE lines** (must NOT be read as
  comments): lines 62 (marker 09109), 129-132 ('-'/'|'), 229-233 ('-'/'|'),
  352-363 ('|' and 08109), 426-445 ('|' and 08109), 462-852 ('|'), 853 (08109).
  These statements are live code, including the entire CHKCON matching body
  (lines 462-852) and the rollup page-load block (lines 129-132).
- Header amendment history: 260719 TAYLH "Chg heading title for detail
  screen" (visible in SCRN4 title text); 091019 TAYLH "Chg program logic,
  design and file add fields" (the redesign reflected in the 08109/09109
  markers and the DSPF %%TS timestamps of 09/10 October 2019).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access in SST988 | Mark |
|---|---|---|
| SST988FM | Display file (WORKSTN, CF E) | Available -- staged in 01_SOURCE_FILE\SST988_Waiting_List_Enquiry\ |
| SSTWLSL3 | IF E K DISK: SETLL, READ, CHAIN | Available -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\SSTWLSL3.lf (logical over SSTWLS.pf, also staged); key SWTRNM asc, SWMSCD desc, SWMSCH desc |
| TBLSTR | IF E K DISK: CHAIN (3x) | Available -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf |
| SGMCCTL1 | IF E K DISK: CHAIN (3x) | Available -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf (logical over SGMCCT.pf, also staged); fields SGCSNM / SGCNUM / SGCDSC |
| SCHUALL1 | IF E K DISK: CHAIN (user number + 'Y') | Available -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf (logical over SCHUAL.pf, also staged) |
| MENUPRF | IF E K DISK: CHAIN (user ID) | Available -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf |
| MENUCTL | IF E DISK UC: OPEN, CHAIN, CLOSE | Available (CTLSRC) -- always-available CTLSRC object; staged in 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| INVDAT | read indirectly via DAT508 | Not found -- definition not staged for this module (used by DAT508) |

### A.2 Programs

| Program | Relationship | Mark |
|---|---|---|
| SGM526 | CALLED by SST988 (line 96) -- interactive school search | Available (SCSRC) -- confirmed in BIBASSRC/SCSRC by earlier module verification; staged copy in _SUBPROGRAMS is a placeholder |
| SGM527 | CALLED by SST988 (lines 149, 304) -- school authority check | Available (SCSRC) -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg |
| SGM525 | CALLED by SST988 (line 182) -- DDMMYYYY format check | Available (SCSRC) -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| SWS561 | CALLED by SST988 (line 109) -- interactive course code search | Available -- staged in 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry\SWS561.RPG (real content) |
| DAT508 | CALLED by SST988 (line 59) -- system date | Available (CTLSRC) -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
| DAT506 | CALLED by SST988 (line 192) -- year-range check | Available (CTLSRC) -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |
| DAT507 | CALLED by SST988 (lines 64, 203, 344, 408, 420) -- date conversion | Available (CTLSRC) -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg |

Not-found programs list for this module: **none direct**. Two caveats from the
staged corpus: the transitive date helper DATCHG (called by DAT508) is staged
only as a stub, and the INVDAT file definition (used by DAT508) is not staged.
No CLP is involved; no JDA library programs MBRGET/ADDMBR/ADDLFMBR/ZAPMBR are
used.

### A.3 Display Files

| File | Mark |
|---|---|
| SST988FM (SCRN1, SCRN2, SCRN3, SCRN4) | Available -- staged in 01_SOURCE_FILE\SST988_Waiting_List_Enquiry\ |

### A.4 Printer Files

None. (SST988FM declares PRINT capability; no printer file is used.)

### A.5 Summary

- 1 display file, 6 database access paths (5 keyed PF/LF + 1 screen-control
  PF) + 1 date PF via utility, 7 distinct program calls (12 call sites), 1
  transitive call (DATCHG inside DAT508).
- Zero files written.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Location | Lines |
|---|---|---|
| SST988.RPG | 01_SOURCE_FILE\SST988_Waiting_List_Enquiry\SST988.RPG | 861 |
| SST988FM.DSPF | 01_SOURCE_FILE\SST988_Waiting_List_Enquiry\SST988FM.DSPF | 239 |
| DAT508.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg | staged |
| DAT506.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg | staged |
| DAT507.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg | staged |
| SGM525.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg | staged |
| SGM527.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg | staged |
| SGM526.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM526.rpg | staged placeholder only (live: BIBASSRC/SCSRC) |
| SWS561.RPG (callee) | 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry\SWS561.RPG | staged |
| DATCHG.rpg (transitive callee of DAT508) | 01_SOURCE_FILE\_SUBPROGRAMS\DATCHG.rpg | staged stub only |
| SSTWLS.pf / SSTWLSL3.lf (file defs) | 01_SOURCE_FILE\_SUBPROGRAMS\ | staged |
| TBLSTR.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf | staged |
| SGMCCT.pf / SGMCCTL1.lf (file defs) | 01_SOURCE_FILE\_SUBPROGRAMS\ | staged |
| SCHUAL.pf / SCHUALL1.lf (file defs) | 01_SOURCE_FILE\_SUBPROGRAMS\ | staged |
| MENUPRF.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf | staged |
| MENUCTL.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf | staged |

Line references used throughout this document are to SST988.RPG and
SST988FM.DSPF line numbers.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial functional specification (Business View v2, markdown) from staged source; embeds BR wiki, user stories, and ERD (Sections 8, 9, 9A) |
| 2.1 | December 2026 | Correction pass: the main-loop structure was re-read against the OPM DO/ENDDO semantics (one-shot blocks, not loops), the remove-date filter direction corrected to match the "Remove Date >=" label, the page-down / Cmd 03 indicator collision documented, the CHANGE(02) field-change behaviour documented, the detail re-fetch key identified as school + creation date + creation time, staged file definitions credited (SSTWLSL3, SGMCCTL1, TBLSTR, SCHUAL/SCHUALL1, MENUPRF), and BR numbering aligned with the corrected Business Rules Wiki; Sections 8, 9, 9A re-embedded |

## Appendix D: Program Call Matrix

### D.1 SST988.RPG

| Call site (line) | Callee | Type | Parameters | Return handling |
|---|---|---|---|---|
| 59-60 | DAT508 | CALL | PARM SCDATE (8, returned) | Screen date: header display and default remove-date filter |
| 64-68 | DAT507 | CALL | PARM SCDATE, 'DMY', 'YMD'; PARM WSYSDT (80) out | System date YYYYMMDD (WSYSDT) -> default filter value |
| 96-98 | SGM526 | CALL | PARM INUSR# (50), PARM 0 ZTRNUM (30) out | Once per Cmd 02 response (one-shot block); non-zero school adopted as filter, zero (cancel) leaves the field unchanged; the re-search runs either way |
| 109-111 | SWS561 | CALL | PARM INUSR# (50), PARM WGCSNM in / XGCSNM (8) out | Once per Cmd 03 / page-down response; blank = return to screen (cancel); else look up in SGMCCTL1, adopt or silently clear |
| 149-152 | SGM527 | CALL | PARM INUSR# (50), WTRNUM (30); PARM OUTCDA (1) out | OUTCDA <> 'Y' -> error 03, highlight school, redisplay |
| 182-184 | SGM525 | CALL | PARM VRMVDT (80); PARM ERRFDT (1) out | ERRFDT = 'Y' -> error slot 13 (blank), highlight date, redisplay |
| 192-195 | DAT506 | CALL | PARM VRMVDT (80); PARM ERRFDT (1) out; PARM ERROR out | ERRFDT = 'Y' -> DAT506 message, highlight date, redisplay |
| 203-207 | DAT507 | CALL | PARM VRMVDT, 'DMY', 'YMD'; PARM WRMVDT (80) out | Remove date YYYYMMDD for the list filter |
| 304-307 | SGM527 | CALL | PARM INUSR# (50), SWTRNUM (30); PARM OUTCDA (1) out | OUTCDA <> 'Y' -> record skipped (all-schools mode) |
| 344-348 | DAT507 | CALL | PARM SWBDAT, 'YMD', 'DMY'; PARM XWBDAT (80) out | List-row DOB display format |
| 408-412 | DAT507 | CALL | PARM SWBDAT, 'YMD', 'DMY'; PARM YWBDAT (80) out | Detail DOB display format |
| 420-424 | DAT507 | CALL | PARM SWRMVD, 'YMD', 'DMY'; PARM YWRMVD (80) out | Detail remove date display format |

No other CALL/CALLOUT statements in SST988.RPG.

