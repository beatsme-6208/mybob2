# KIOSK Course Enquiry
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**

> **Module:** S643 -- KIOSK Course Enquiry
> **Primary Program:** KSC520 (RPG OPM, no CLP wrapper)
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

**KIOSK Course Enquiry** (menu S643, program KSC520) is a read-only enquiry
screen that lets school administration staff browse the KIOSK course header
file (KSCCSH) -- the list of courses that are maintained for the KIOSK course
schedule. The user may position the list at any "start from course code" and
the program lists every KIOSK course header record from that point to the end
of the file, showing for each row the KIOSK course code, the course
description (resolved from the course master), and the record status. The
initial automatic list shows active ("A") records only.

The program is small (144 lines of RPG) and simple: one search screen with a
13-line subfile, two input validations, one called utility (DAT508 for the
screen date), and no updates of any kind.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| KSC520.RPG | 144 | Main and only program (RPG OPM, fixed format) |
| KSC520FM.DSPF | 85 | Display file: SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (header/error) |

Comment census (fixed-format rule: a line is a comment only when column 7 is
'-' or '*'): 0 lines with column 7 '-', 54 lines with column 7 '*'. No
commented-out active logic except one preserved disabled statement (see
Section 23.4).

### 1.2 Scope

In scope: everything the staged source of KSC520 and KSC520FM does.
Out of scope: the KIOSK booking front end that consumes the KIOSK schedule
data, and the maintenance modules that write KSCCSH (not part of this module's
staged source).

## 2. Program Overview

### 2.1 Entry Point

Menu S643 "KIOSK Course Enquiry" starts program KSC520 directly. There is no
CLP wrapper (no SGM580/GETUSR/SGM527 authority gate) -- see Sections 18 and
9 of the embedded Business Rules (BR-001).

### 2.2 KSC520 (RPG OPM, 144 lines)

Structure:

- **File specs:** KSC520FM (workstation, formats KSFILE/INFDS, subfile format
  KSFILE = SCRN2), MENUCTL (IF E DISK UC), KSCCSH (IF E K DISK), SGMCCTL1
  (IF E K DISK).
- **ERR message file:** three messages (01, 02, 03) defined in the ERR block
  at the end of the source.
- **INFDS data structure:** contains the subfile-location indicator
  (SFLLOC, 0 = subfile empty, 1 = subfile has data).
- **Main control section:** start-up (open/chain screen control, date call,
  default status, initial search), main display/validation loop with START and
  END tags, and the two subroutines:
  - **NEWOPT** (lines 93-105): clears the subfile, repositions KSCCSH at the
    start course code (SETLL), and loads the list via LDSFLE.
  - **LDSFLE** (lines 109-138): reads KSCCSH forward to end of file, skips
    rows not matching the status filter, resolves each row's course
    description from the course master, and writes subfile rows (SCRN2).

Written 15/04/2024 by Janice Tay (header comment lines 3-9); no subsequent
amendment notes in the header.

### 2.3 KSC520FM (DSPF, 85 lines)

Three record formats on a 24x80 display file (`PRINT` capability declared but
never used by the program):

| Record Format | Type | Purpose |
|---|---|---|
| SCRN1 | SFLCTL(SCRN2) | Search screen: header, date/time, status field, start course code + description, column headings; owns the subfile control indicators |
| SCRN2 | SFL (subfile, KEEP) | Result rows: selection box, KIOSK course code, description, status, hidden course number |
| SCRN3 | plain | Screen-control header line, "Cmd 01 = Return", red error line (row 21) |

Subfile control: SFLSIZ(0013), SFLPAG(0012), SFLRCDNBR(SFSTRT), SFLCLR on
indicator 50, SFLDSPCTL N50, SFLDSP N50 51, N55 ROLLUP(03), CHANGE(02),
CF01, CF09, KEEP, OVERLAY, BLINK.

## 3. Functional Specification

### 3.1 Search Screen (SCRN1 + SCRN2 + SCRN3)

On entry the user sees:

- Row 1/2: system name (from the screen control file), the "KIOSK Course
  Enquiry" title, the system date (yellow, edited as DD MM YYYY) and time.
- Row 4: "Start From Course Code.:" with the 8-character course code entry
  field and, when valid, the 40-character course description beside it.
- Row 5: "Status.................:" with a 1-character status field (prompted
  "( A-Active, I-Inactive, Blank for all)") -- default value "A".
- Row 8: column heading "Course Description - Status" (underlined).
- Rows 9-20: the subfile of KIOSK course rows (12 lines), each row: selection
  box (not acted on), KIOSK course code, course description (blue), record
  status (red), plus a hidden course number.
- Row 21: red error line (blank unless a validation failed).
- Row 22: screen-control screen name line; row 23: "Cmd 01 = Return".

### 3.2 Search and Validation

Per user response (other than Cmd 01):

1. The entered start course code is validated against the course master by
   short name. Blank is accepted (search from the first record). A non-blank
   code that does not exist raises error 03, clears the description, and
   redisplays without searching.
2. The status field is validated: any non-blank value raises error 01 and
   redisplays without searching. (See BR-007: only blank is accepted after
   start-up, even though the prompt advertises A/I/Blank.)
3. If a field was changed since the last display (change indicator 02), the
   search reruns: the subfile is cleared, KSCCSH is repositioned at the start
   course code, and records are read forward to end of file, skipping rows
   whose status does not match a non-blank filter.
4. The screen is redisplayed with the (new or unchanged) list.

### 3.3 Leave

Cmd 01 (Return) ends the program and returns to the calling menu.

## 4. Logical Application Structure

```
KSC520 (RPG, single program)
|-- start-up
|   |-- OPEN/CHAIN MENUCTL        screen header
|   |-- CALL DAT508               system date with century
|   |-- default status = A
|   `-- EXSR NEWOPT               initial search
|-- main loop (START ... END tags)
|   |-- WRITE SCRN3 / EXFMT SCRN1
|   |-- Cmd 01 -> END
|   |-- validate course code (CHAIN SGMCCTL1)
|   |-- validate status (blank only)
|   `-- change indicator -> EXSR NEWOPT
|-- NEWOPT subroutine
|   |-- clear subfile (indicators 50/51/55)
|   |-- SETLL CCODE KSCCSH
|   `-- EXSR LDSFLE
`-- LDSFLE subroutine
    |-- READ KSCCSH to end of file (indicator 55)
    |-- skip non-matching status
    |-- CHAIN course master for description
    `-- WRITE SCRN2 (subfile row)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The program opens the screen control file and chains its key record for
   the header (failure is tolerated and leads to a blank header).
2. It calls DAT508 to obtain the 8-digit system date with century.
3. It sets the status filter to "A" (Active), initialises work fields, and
   runs the initial search: the subfile is cleared, the KIOSK course header
   file is positioned at the first record (no start code yet), and every
   record with status "A" to the end of the file is loaded (description
   resolved per row), up to the subfile capacity of 13 rows.
4. The screen is displayed.
5. On each user response:
   - Cmd 01: the program ends.
   - Course code check: a non-blank code must exist in the course master,
     otherwise error 03 is shown and the screen is redisplayed (no search).
   - Status check: a non-blank status raises error 01 and the screen is
     redisplayed (no search).
   - If a field changed since the last display, the search reruns with the
     new values and the list is rebuilt; otherwise the existing list is
     redisplayed.
6. The loop repeats at step 5 until Cmd 01.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[Program start] --> B[Open screen control file and chain key record]
    B --> C[Get system date with century via DAT508]
    C --> D[Default status filter to A]
    D --> E[Run search: reposition KIOSK course header at start code, read forward to end of file, load subfile]
    E --> F[Display screen: header, date and time, status, start course code and description, subfile, error line]
    F --> G{User response}
    G -->|Cmd 01 Return| H[End program]
    G -->|Enter| I{Start course code entered}
    I -->|Yes| J{Course exists in course master}
    I -->|No, blank accepted| L{Status field blank}
    J -->|No| K[Error 03: Course Code is not exists. Redisplay without search]
    K --> F
    J -->|Yes| L
    L -->|No| M[Error 01: Status must be A I or Blank. Redisplay without search]
    M --> F
    L -->|Yes| N{Any field changed since last display}
    N -->|Yes| E
    N -->|No| F
```

## 6. Decision Logic

| # | Decision (source line) | True branch | False branch |
|---|---|---|---|
| D1 | CHAIN MENUCTL fails, indicator 99 (line 23) | Close file and continue (blank header) | Continue with header text |
| D2 | Start course code not blank (line 52) | CHAIN course master by short name: success shows the description; failure (99) shows error 03 and redisplays | Skip to status validation (blank accepted) |
| D3 | Status field not blank (line 65) | Error 01, redisplay without search | Continue |
| D4 | Change-on-screen indicator 02 (line 75) | Rerun search (NEWOPT), redisplay | Redisplay existing list |
| D5 | Subfile not empty, indicator N51 (line 82) | GOTO START | GOTO START (same destination -- the test has no observable effect; see 23.2) |
| D6 | End of file indicator 55 (line 117) | Continue reading | Stop loading rows |
| D7 | Status filter not blank AND filter differs from record status (lines 119-120) | Skip this record | Keep this record |
| D8 | CHAIN course master by KIOSK short name fails, indicator 91 (line 125) | Description left blank; row still written | Description copied to the row |

## 7. State Transitions

Indicators (and the work flag SFLLOC) and their set/reset points:

| Indicator | Meaning | Set | Reset |
|---|---|---|---|
| 01 | Cmd 01 (Return) pressed | Display file (CF01) | -- |
| 02 | A field changed on screen | Display file (CHANGE(02)) | -- |
| 21 | Error highlight on course code (reverse/intensified) | SETON when course code invalid (line 59) | Cleared at the start of every round (line 41) |
| 22 | Error highlight on status (reverse/underlined) | SETON when status not blank (line 67) | Cleared at the start of every round (line 41) |
| 50 | Subfile clear / suppress display | SETON during NEWOPT clear (line 97) | SETOF at line 99 |
| 51 | Subfile contains data | SETON per loaded row (line 131) | SETOF during NEWOPT clear (line 99) |
| 55 | End of file on KSCCSH | Set by READ KSCCSH 55 | SETOF at the start of LDSFLE (line 113) |
| 91 | CHAIN failure, course master (per row) | CHAIN KSSCSE SGMCCTL1 | -- |
| 99 | CHAIN failure, MENUCTL / course master validation | CHAIN statements (lines 23, 53) | -- |
| LR | Clear-to-return | SETON at END tag (line 87) | -- |
| SFLLOC | Subfile location (0 empty / 1 data) | Maintained by the display file (INFDS) | -- |

Subfile display state: with 50 on the subfile is cleared and not displayed
(SFLCLR 50, SFLDSPCTL N50); with 50 off and 51 on the subfile is displayed
(SFLDSP N50 51); with the subfile empty, SFLLOC = 0 is used as the first
record number and the subfile area shows no rows.

## 8. Business Rules

The following is the full Business Rules Wiki (identical to
`KSC520-Business-Rules-Wiki.md`).

---

# KIOSK Course Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** S643 -- KIOSK Course Enquiry
> **Primary Program:** KSC520 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

This wiki lists the business rules that can be traced to the staged source of module
S643 "KIOSK Course Enquiry". The module is a read-only enquiry screen: the user sees
the list of courses that are maintained on the KIOSK course schedule header file,
starting from an optional "start from course code", optionally filtered by course
status. For each listed KIOSK course the screen shows the course code, the course
description (looked up in the course master), and the KIOSK status.

Every rule carries a one-line source evidence reference. Where the staged source
cannot prove a behaviour, the text says "Unable to determine from source code."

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

The KIOSK course schedule is the set of classes and courses exposed to the KIOSK
booking front end. The courses that may appear on it are controlled by a KIOSK
course header file (physical file KSCCSH): each record carries a course short
name, a course number, and a status. This module (S643 / KSC520) is a simple
read-only browser over that file.

On start-up the program:

- opens the screen control file and chains the key record for the screen header,
- calls the date utility (DAT508) to obtain the system date with century,
- sets the status filter to "A" (Active) by default,
- performs the initial search automatically: it positions the KIOSK course header
  file at the beginning (or at the entered start course code) and reads forward to
  the end of the file, displaying every record whose status matches the filter,
  together with the course description resolved from the course master.

The user can then:

- enter a "start from course code" (a valid course short name from the course
  master) and a status value,
- press Enter: if a field was changed, a new search runs; otherwise the existing
  list is redisplayed,
- press Cmd 01 (Return) to leave the module.

The program is enquiry only. It opens every database file read-only and performs
no create, update, or delete operation anywhere in the staged source.

## 2. How to Access This Module

- Menu S643 "KIOSK Course Enquiry" calls program KSC520 directly.
- There is no CLP wrapper and no program-level authority gate (no SGM580, no
  GETUSR, no SGM527 cross-school check in the staged source). Access is enforced
  by the calling menu and IBM i object authority.

## 3. User Stories

Full user stories are in `KSC520-User-Stories.md`. Summary:

| Story | One-line summary |
|---|---|
| US-001 | Open the module from the menu with menu/object authority only |
| US-002 | See the KIOSK course list for active courses on start-up |
| US-003 | Search from a start course code and view the course description |
| US-004 | Rerun the search when a search field is changed |
| US-005 | Leave the module with Cmd 01 (Return) |

## 4. Business Rules

### BR-001: No Program-Level Authentication; Menu and Object Authority Only

The staged source contains no CLP wrapper, no SGM580/GETUSR call, and no SGM527
cross-school check. Access control is by the calling menu and IBM i object
authority on KSC520 and the files it opens.

*Evidence: KSC520.RPG has no CALL to any authority program; only DAT508 is
called (line 28).*

### BR-002: Screen Header Comes From The Screen Control File

On start-up the program opens the screen control file (MENUCTL) and chains the
key record; the control text is shown in the screen header. If the chain fails
(indicator 99) the program simply closes the file and continues -- the header
area is then blank, but the module remains usable.

*Evidence: OPEN/CHAIN MENUCTL 99 / CLOSE MENUCTL, lines 22-24; no exit path on
99.*

### BR-003: The Screen Shows The System Date And Time With Century

The screen header line shows the current date and time. The date is obtained by
calling the date utility DAT508, which reads the system date file (INVDAT) and
converts it to an 8-digit date with century.

*Evidence: CALL 'DAT508' PARM SCDATE, lines 28-29; DSPF SCRN1 displays SCDATE
and TIME at row 1.*

### BR-004: Initial List Is Loaded Automatically And Shows Active Courses Only

Before the first screen display, the status filter is initialised to "A" and the
initial search runs. The user therefore first sees the KIOSK course header
records whose status is "A" (Active), without entering anything.

*Evidence: MOVEL 'A' WSTS (line 31); EXSR NEWOPT (line 35) precedes the first
EXFMT (line 40); NEWOPT/LDSFLE skip records where the status field is not blank
and differs from the record status (lines 119-122).*

### BR-005: Search Is A Forward Read From The Start Course Code To End Of File

The "start from course code" positions the KIOSK course header file at the first
record whose course short name is greater than or equal to the entered code
(SETLL), and the program then reads forward to end of file, displaying each
record that passes the status filter. There is no end code and no range search:
the search always runs to the end of the file. A blank start code searches from
the first record in the file.

*Evidence: SETLL CCODE KSCCSH (line 101); READ KSCCSH 55 loop to end of file,
lines 115-135.*

### BR-006: Status Filter Matches Exactly, Blank Means All

The one-character status filter on the screen is compared exactly against each
KIOSK course header record status. When the filter is blank, every record is
displayed regardless of status.

*Evidence: WSTS IFNE *BLANK AND WSTS ANDNE KSSSTS -- GOTO READER (skip record),
lines 119-122.*

### BR-007: After The Initial Load, Any Non-Blank Status Is Rejected

On every user response (other than Cmd 01), if the status field is not blank the
program displays the error "Status must be A, I or Blank." and redisplay the
screen without rerunning the search. The screen prompt text advertises
"A-Active, I-Inactive, Blank for all", but the staged code rejects every
non-blank value -- including "A" and "I". The practical effect is:

- the initial automatic load (BR-004) is the only search that ever runs with a
  non-blank status, and
- to rerun a search the user must clear the status field to blank; the search
  then displays all statuses.

*Evidence: WSTS IFNE *BLANKS -- MOVEL ERR,01 ERROR, SETON 22, GOTO START
(lines 65-69); error text line 142; screen prompt text DSPF lines 74-75.*

### BR-008: The Start Course Code Must Be A Valid Course (Or Blank)

If a start course code is entered, it must exist in the course master (looked up
by course short name). If it does not exist, the error "Course Code is not
exists." is displayed, the course description is cleared, and the screen is
redisplayed without a new search. A blank start course code is valid and starts
the search at the first KIOSK course header record.

*Evidence: CCODE IFNE *BLANKS / CHAIN SGMCCTL1 99 / MOVEL ERR,03 ERROR,
SETON 21, GOTO START (lines 52-62).*

### BR-009: The Entered Course Code Shows Its Description When Valid

When the entered start course code resolves in the course master, its course
description (40 characters) is displayed next to the code on the screen.

*Evidence: CHAIN success -- MOVEL SGCDSC CRSDSC (line 54); CRSDSC displayed on
SCRN1 (DSPF line 65).*

### BR-010: A New Search Runs Only When A Search Field Has Been Changed

After validation passes, a new search (repositioning the file and reloading the
subfile) is executed only when the change-on-screen indicator is set -- that is,
only when the user has changed a field on the screen since the last display.
Otherwise the existing list is redisplayed as it was.

*Evidence: indicator 02 = CHANGE(02) in DSPF; 02 DO -- EXSR NEWOPT, GOTO START
(lines 75-78).*

### BR-011: Each Displayed Row Resolves Its Course Description From The Course Master

For every KIOSK course header record displayed, the program looks up the course
description in the course master by the KIOSK course short name. If the lookup
fails, the row is still displayed, with a blank description.

*Evidence: CHAIN KSSCSE SGMCCTL1 91 / N91 MOVEL SGCDSC YGCDSC (lines 125-126);
row is written regardless of 91 (lines 127-133).*

### BR-012: Cmd 01 (Return) Ends The Program

Cmd 01 blanks the course code and exits to the calling menu. No confirmation is
required and nothing is written.

*Evidence: KA DO -- MOVEL *BLANKS CCODE, GOTO END -- SETON LR, RETRN (lines
45-48, 86-88).*

### BR-013: The Module Is Read-Only

Every database file used by the program is declared read-only (IF E DISK) and
the only workstation file is a display file. No create, update, delete, or print
write occurs anywhere in the staged source.

*Evidence: F specs lines 12-14 (IF E); no UPDATE/DELETE/CREATE/REPLACE ops.*

### BR-014: The Subfile Holds 13 Lines, Displays 12, And No Page-Down Is Handled

The result subfile is defined with size 13 and page 12. The program has no
command that pages forward through more than one page of results: the only
commands processed are Cmd 01 (Return) and the change-on-screen indicator.
Consequently the user effectively sees at most the first 12 rows of a search;
rows loaded beyond the 13-line subfile capacity are not retained, and there is
no way in the staged program to bring them on screen. To view later parts of
the file the user must start a new search from a later start course code.

*Evidence: SFLSIZ(0013) SFLPAG(0012) (DSPF lines 25-26); only KA and 02 are
handled (lines 45, 75); ROLLUP(03) exists but no Cmd 03 logic is in the RPG.*

### BR-015: A "Course Code must not be blank" Message Is Defined But Never Triggered

The ERR file defines message 02 "Course Code must not be blank.", but no
statement in the staged source references it; a blank course code is accepted
(BR-008). The message is effectively dead text.

*Evidence: message text line 143; MOVEL ERR,xx references are 01 (line 66) and
03 (line 58) only.*

### BR-016: An Empty Result Shows An Empty Subfile

If the search produces no rows, the subfile location indicator (0) is used as
the first subfile record number, and the screen displays the (empty) subfile
area with no rows.

*Evidence: INFDS subfile-location indicator (line 19); Z-ADD SFLLOC SFSTRT
(line 71); N51 SFLDSP (DSPF line 34).*

## 5. Process Flow

1. Open and chain the screen control file for the header (BR-002).
2. Get the system date with century (DAT508) (BR-003).
3. Default the status filter to "A" (BR-004).
4. Run the initial search: position the KIOSK course header file at the start
   course code (beginning of file if blank), read forward to end of file, keep
   rows whose status matches the filter (blank = all), resolve each row's course
   description from the course master, load up to the subfile capacity (BR-005,
   BR-006, BR-011, BR-014).
5. Display the screen (date/time header, status field, start course code and its
   description, the subfile of KIOSK courses, and any error text) (BR-003).
6. Wait for the user:
   - Cmd 01 (Return) -> end (BR-012).
   - Validate the start course code: if entered and not a valid course, show
     error 03 and redisplay (BR-008).
   - Validate the status: if not blank, show error 01 and redisplay (BR-007).
   - If a field changed since the last display, rerun the search (BR-010) and
     redisplay; otherwise redisplay the existing list.
   - Loop to step 6.

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | Start From Course Code | Blank is accepted; if entered it must exist in the course master by short name | "Course Code is not exists." (03) |
| V2 | Status | Must be blank (any non-blank value is rejected, despite the "A / I / Blank" prompt) | "Status must be A, I or Blank." (01) |

Both validations run on every user response except Cmd 01. A failed validation
redisplay the screen with the error line set; no search runs in that round.

## 7. Data Entities

| Business Entity | Physical File | Role in this module |
|---|---|---|
| KIOSK Course Header | KSCCSH | Read: source of the displayed list (SETLL on course short name, forward read to end of file) |
| Course Master | SGMCCT | Read: course description for the entered code and for each listed row (via logical SGMCCTL1) |
| Course Master by Short Name | SGMCCTL1 (logical on SGMCCT) | Read: unique key on course short name used for both lookups |
| Screen Control | MENUCTL | Read: chain key record for the screen header |
| Current Date | INVDAT | Read (indirect, via DAT508): system date with century |

Detailed field-level definitions are in `KSC520-ERD.md`.

## 8. External Interfaces

| Interface | Type | Direction | Purpose |
|---|---|---|---|
| DAT508 | CALLED program | Out | Returns the 8-digit system date with century for screen display |
| KIOSK booking front end | Data consumer | Out (indirect) | Consumes the KIOSK course schedule data that this module displays; KSC520 itself only reads it |

No other external systems, interfaces, or output media are used by the staged
source. The display file is defined with the PRINT keyword, but the program
performs no printer writes.

## 9. Security and Authorization

- There is no program-level authentication: no CLP, no SGM580, no GETUSR, no
  SGM527 cross-school check (BR-001).
- Access is controlled by menu authority (who may open menu S643) and IBM i
  object authority on program KSC520 and files KSC520FM, KSCCSH, SGMCCTL1,
  MENUCTL.
- There is no user-specific filtering of the data shown: every authorised user
  sees the same KIOSK course header records.

## 10. Error Messages

Messages are defined in the program's ERR message file:

| ID | Text | Raised when |
|---|---|---|
| 01 | Status must be A, I or Blank. | Status field is not blank on a user response (any value, including A and I) |
| 02 | Course Code must not be blank. | Defined but never raised by the staged source |
| 03 | Course Code is not exists. | Entered start course code does not exist in the course master |

Errors are displayed in the red error line (row 21) of the screen; the screen
is redisplayed without rerunning the search.

## 11. Known Gaps and Business Risks

1. **Status filter is unusable after start-up (BR-007).** The screen prompts
   "A-Active, I-Inactive, Blank for all" and defaults the field to "A", but any
   non-blank value is rejected on user response. A user who simply presses
   Enter is told "Status must be A, I or Blank." even though "A" was the
   default. Only a blank status is ever accepted, so the "all" behaviour is the
   only user-selectable one. The screen text and the code are out of sync.
2. **No paging of results (BR-014).** Searches run to end of file but the
   subfile holds 13 lines with 12 displayed, and no page-down command is
   handled. For a KIOSK course header file with more than 12 matching rows the
   user cannot see the rest unless they re-search from a later course code.
3. **No end code for the search (BR-005).** The enquiry is always
   "start from code to end of file"; a bounded range cannot be requested.
4. **Untranslated messages.** The staged message texts contain English
   translation gaps (e.g. "Course Code is not exists.") as written in source.
5. **Screen control chain failure is silent (BR-002).** If MENUCTL cannot be
   chained, the program continues with a blank header instead of reporting it.

## 12. Considerations for Modernisation

- Reconcile the status validation with the screen prompt: either accept A and I
  (the skip logic in the search is already written for it) or change the prompt
  to "Blank only".
- Add a proper list/paging mechanism (or server-driven pagination) so the whole
  result set is reachable, and consider an end course code to bound the search.
- Replace the ERR message file with a message file (QCPFMRG) with message IDs
  for maintainability; remove or implement the dead message 02.
- Move the screen header into a proper screen-title mechanism; handle a failed
  screen-control chain explicitly.
- In a modern stack this module is a thin read-only list page over one table
  with a foreign-key description lookup -- a straightforward table-driven query
  with status filtering and paging.

## 9. User Stories

The following is the full User Stories document (identical to
`KSC520-User-Stories.md`).

---

# KIOSK Course Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for module S643 "KIOSK Course Enquiry" (program KSC520, no CLP
wrapper). Every story and acceptance criterion is traceable to the staged source
(KSC520.RPG, 144 lines; KSC520FM.DSPF, 85 lines). Where behaviour is not
provable from the staged source, the text says "Unable to determine from source
code."

## Metadata

| Item | Value |
|---|---|
| Module | S643 -- KIOSK Course Enquiry |
| Primary Program | KSC520 (RPG OPM) |
| Controller | None (no CLP; menu calls KSC520 directly) |
| Menu | S643 "KIOSK Course Enquiry" |
| Access Level | Menu and IBM i object authority only; no program-level authentication in staged source |
| Source Files | KSC520.RPG (144 lines), KSC520FM.DSPF (85 lines) |
| Source Folder | 01_SOURCE_FILE\KSC520_KIOSK_Course_Enquiry\ |
| Written (source) | 15/04/2024, Janice Tay |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Module Access | US-001 |
| Epic 2: Initial KIOSK Course List | US-002 |
| Epic 3: Search Criteria | US-003 |
| Epic 4: Rerun The Search | US-004 |
| Epic 5: Leave The Module | US-005 |

## How to Access This Module

The school administration user opens menu S643 "KIOSK Course Enquiry". The
program runs directly (no CLP, no program-level authority gate); access is
controlled by the menu and by IBM i object authority. The first screen shows the
system date and time, a status field, a "Start From Course Code" field, and a
list of KIOSK courses.

## Epic 1: Module Access

### US-001 | Open the module from the menu
As a school administration user, I want to open "KIOSK Course Enquiry" from the
menu, so that I can check which courses are on the KIOSK course schedule.

Acceptance criteria:
- The menu option S643 starts program KSC520 directly; there is no CLP wrapper
  and no program-level authentication step in the staged source.
- The screen header is loaded from the screen control file; if that lookup
  fails the screen still opens (header blank) and the module remains usable.
- The screen shows the system date (with century, from the DAT508 utility) and
  the time at the top, the "KIOSK Course Enquiry" title, the status field, the
  start course code field, and the subfile of KIOSK courses.

Related rules: BR-001, BR-002, BR-003

## Epic 2: Initial KIOSK Course List

### US-002 | See the active KIOSK courses on start-up
As a school administration user, I want the screen to show the active KIOSK
courses immediately, so that I can check the KIOSK course list without entering
anything.

Acceptance criteria:
- The status field defaults to "A" (Active) and the first search runs
  automatically before the first display.
- The list shows the KIOSK course header records whose status is "A", starting
  from the first record in the file (no start code entered), each row showing
  the selection indicator, the KIOSK course code, the course description
  (looked up in the course master; blank if not found), and the record status.
- The subfile holds up to 13 rows and displays 12; rows beyond that are not
  retained, and no page-down command is provided (to see later courses the user
  must re-search from a later course code).
- If there are no matching rows, the screen displays an empty subfile area.

Related rules: BR-004, BR-005, BR-006, BR-011, BR-014, BR-016

## Epic 3: Search Criteria

### US-003 | Search from a start course code
As a school administration user, I want to type a course code and see its
description, so that I know I am starting the list at the right course.

Acceptance criteria:
- The start course code may be left blank; a blank code searches from the first
  KIOSK course header record.
- If a code is entered, it is checked against the course master (by course
  short name). If it exists, its 40-character course description is shown next
  to the code.
- If the entered code does not exist in the course master, the error "Course
  Code is not exists." is shown in the red error line, the description is
  cleared, and the screen is redisplayed without a new search.
- The status field accepts only a blank value on user response: if it is not
  blank (including "A" or "I", despite the prompt text "A-Active, I-Inactive,
  Blank for all"), the error "Status must be A, I or Blank." is shown and the
  screen is redisplayed without a new search. The status filter therefore only
  takes effect for the automatic initial load (Active only).

Related rules: BR-005, BR-006, BR-007, BR-008, BR-009, BR-015

## Epic 4: Rerun The Search

### US-004 | Rerun the search when I change a search field
As a school administration user, I want to change the start course code (and/or
clear the status field) and get a new list, so that I can browse the KIOSK
course file from different starting points.

Acceptance criteria:
- When the user changes a field on the screen and presses Enter (after both
  validations pass), the file is repositioned at the new start course code and
  the list is rebuilt by reading forward to the end of the file.
- With the status field blank, the rebuilt list includes KIOSK course header
  records of every status, each row showing its status in red.
- When no field has been changed, pressing Enter simply redisplay the existing
  list (no new file access beyond the validations).
- If the entered start course code is invalid, no search runs; the error is
  shown and the previous list remains on screen.

Related rules: BR-005, BR-006, BR-007, BR-010

## Epic 5: Leave The Module

### US-005 | Leave the module with Cmd 01
As a school administration user, I want to press Cmd 01 (Return) to leave, so
that I can get back to the menu quickly.

Acceptance criteria:
- Cmd 01 on any screen response ends the program and returns to the calling
  menu.
- No data is created, updated, or deleted by this module in any scenario (the
  module is enquiry-only).
- No confirmation is required to leave.

Related rules: BR-012, BR-013

## Known Gaps and Business Risks (from the User Stories)

1. The status prompt ("A-Active, I-Inactive, Blank for all") does not match the
   code: only blank is accepted after start-up (US-003).
2. Results are capped at one 12-row page with no paging (US-002).
3. The search always runs to the end of the file; there is no end code
   (US-004).
4. No program-level authority check: an authorised-by-menu user sees all KIOSK
   course header records regardless of school (US-001).

## 9A. Embedded ERD (Business View)

The following is the full ERD document (identical to `KSC520-ERD.md`).

---

# KIOSK Course Enquiry
## Entity Relationship Diagram (Business View)
> **Module:** KIOSK Course Enquiry (KSC520)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** KSCCSH, SGMCCT, MENUCTL, INVDAT (indirect via DAT508)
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
| KIOSK_COURSE_HEADER | KSCCSH | Course short name (SETLL/READ order; definition not staged) | Read: source of the displayed list |
| COURSE_MASTER | SGMCCT | SGCNUM (course number) | Read: course description lookup |
| COURSE_MASTER_BY_SHORT_NAME | SGMCCTL1 (logical on SGMCCT) | SGCSNM (unique) | Read: lookup key used by the program |
| SCREEN_CONTROL | MENUCTL | Key 1 record | Read: screen header text |
| CURRENT_DATE | INVDAT | Key 1 record | Read (indirect, via DAT508): system date with century |

No entity is written: KSC520 is enquiry-only.

## 2. ERD Diagram

> **Figure 4 -- ERD** (rendered image to be created separately:
> `diagrams/fig4_erd.jpg`)

```mermaid
erDiagram
    KIOSK_COURSE_HEADER }o--|| COURSE_MASTER : "course short name matches"
    COURSE_MASTER ||--|| COURSE_MASTER_BY_SHORT_NAME : "keyed by short name"

    KIOSK_COURSE_HEADER {
        string KSSCSE "KIOSK course short name, search key"
        int KSSCS_number "course number"
        string KSSSTS "status, A or I"
    }
    COURSE_MASTER {
        int SGCNUM "course number, primary key"
        string SGCDSC "course description, 40 chars"
        string SGCSNM "course short name, 8 chars"
        string SGCSTS "record status, A or I"
    }
    COURSE_MASTER_BY_SHORT_NAME {
        string SGCSNM "course short name, unique key"
    }
    SCREEN_CONTROL {
        string CTLCTR "system name centered, header"
        string CTLSCR "screen name, 78 chars"
    }
    CURRENT_DATE {
        date INVDAT_date "system date with century"
    }
```

## 3. Entity Definitions

### KIOSK_COURSE_HEADER (KSCCSH)

File definition is not staged; the fields below are those referenced by the
program, with types inferred from usage.

| Field | Type (inferred) | Description |
|---|---|---|
| KSSCSE | char 8 | KIOSK course short name; SETLL key and forward-read order; used to look up the course master |
| KSSCS# | numeric 6 0 | Course number (copied to the display row; hidden field) |
| KSSSTS | char 1 | Record status; compared against the status filter (screen prompt says A = Active, I = Inactive) |

### COURSE_MASTER (SGMCCT)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf`), fields used or
relevant to this module:

| Field | Type | Description |
|---|---|---|
| SGCNUM | numeric 6 0 | Course number (primary key) |
| SGCDSC | char 40 | Course Description |
| SGCSNM | char 8 | Course Short Name |
| SGCSTS | char 1 | Record Status (A = Active, I = Inactive) |

### COURSE_MASTER_BY_SHORT_NAME (SGMCCTL1)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf`): logical file
over SGMCCT, UNIQUE, keyed on SGCSNM (course short name). This is the object
the program CHAINs for both the entered-code validation and the per-row
description lookup.

### SCREEN_CONTROL (MENUCTL)

Staged definition (`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`); key 1 record
chained at start-up:

| Field | Type | Description |
|---|---|---|
| CTLNAM | char 40 | SYSTEM NAME |
| CTLCTR | char 40 | SYSTEM NAME CENTERED (shown on SCRN1 header) |
| CTLSHT | char 10 | SHORT NAME |
| CTLSCR | char 78 | SCREEN NAME (shown on SCRN3 header) |

### CURRENT_DATE (INVDAT)

System date file, read indirectly: KSC520 calls DAT508, which chains INVDAT
(key 1) and converts the date to 8-digit DDMMYYYY with century (DAT508 staged
in `01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg`; DAT508 itself calls DATCHG).

## 4. Relationship Descriptions

1. **KIOSK_COURSE_HEADER to COURSE_MASTER (many to at-most-one, via short
   name).** Each KIOSK course header record carries a course short name that
   should match a course master record. The program resolves it through the
   unique logical file SGMCCTL1; if no course master record exists, the row is
   still shown, with a blank description.
2. **COURSE_MASTER to COURSE_MASTER_BY_SHORT_NAME (one to one, logical view).**
   SGMCCTL1 is a unique logical view of SGMCCT keyed on the course short name;
   it is the access path used by all lookups in this module.
3. **SCREEN_CONTROL, CURRENT_DATE: independent.** Both are single-record
   reference files used for screen presentation; they have no data
   relationship to the KIOSK course data.

## 5. Key Design Notes

- The KIOSK course header file is the single source of the displayed list;
  the course master is a pure description-lookup source and is never used to
  filter the list.
- The search order of KSCCSH is by course short name (SETLL on the short
  name); the displayed list is therefore in course-short-name order.
- There is no physical relationship (key) between KSCCSH and SGMCCT in the
  staged definitions; the short-name match is an application-level convention.
- KSC520 performs no writes; the ERD is therefore fully read-side.

## 6. Known Gaps and Migration Notes

- **KSCCSH definition not staged.** Field names and the search key are known
  from program usage; the DDS (key definition, field lengths) is not in the
  staged source. The types shown are inferred.
- **DATCHG (callee of DAT508) is a transitive dependency**; its definition is
  not required for this module's data model.
- **No write side to model.** When this module is modernised as a read-only
  list page, the only modelling work is a view over KIOSK_COURSE_HEADER joined
  to COURSE_MASTER on short name, with status filtering and paging.
- The logical file SGMCCTL1 (unique on a non-key field) has no index
  definition in the staged source beyond the LF source.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Not rendered in this markdown build (mermaid block above is the source) |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial markdown ERD (Business View v2) from staged source KSC520.RPG / KSC520FM.DSPF |

## 10. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | Start From Course Code (CCODE) | Blank accepted; otherwise must CHAIN in SGMCCTL1 (course master by short name) | ERR 03 "Course Code is not exists." + highlight 21 |
| V2 | Status (WSTS) | Must be blank on user response | ERR 01 "Status must be A, I or Blank." + highlight 22 |
| V3 | (implicit) Status filter in search | Non-blank filter skips rows whose status differs | No error -- silent row skip |

Note: ERR 02 "Course Code must not be blank." is defined in the ERR block but
never referenced (BR-015).

## 11. Business Objects

| Object | Kind | Notes |
|---|---|---|
| KIOSK course list row | Subfile row (SCRN2) | Selection box, KIOSK course code, description, status, hidden course number; selection box is never acted on by the program |
| Search criteria | Screen fields (SCRN1) | Start course code + description echo; status filter |
| Error line | Screen field (SCRN3) | 60-character red line, row 21 |
| Screen header | Screen-control text (MENUCTL) | Centre name (SCRN1) and screen name (SCRN3) |

## 12. Database Analysis

### 12.1 ERD Diagram

See Section 9A (embedded ERD, identical to `KSC520-ERD.md`).

### 12.2 Files Read

| File | Format/Logical | Accesses | Purpose |
|---|---|---|---|
| KSCCSH | K (keyed, as defined in production) | SETLL (line 101), READ to EOF (lines 116, 134) | Source of the displayed list |
| SGMCCTL1 | logical on SGMCCT, UNIQUE on SGCSNM | CHAIN (lines 53, 125) | Course description lookup and entered-code validation |
| MENUCTL | IF E DISK UC | OPEN, CHAIN key 1, CLOSE (lines 22-24) | Screen header |
| INVDAT | via DAT508 only | (indirect) | System date with century |

### 12.3 Files Written

None. KSC520 is enquiry-only (BR-013).

## 13. Data Flow

1. MENUCTL key record -> screen header fields (CTLCTR on SCRN1, CTLSCR on
   SCRN3).
2. INVDAT (via DAT508) -> screen date (SCDATE) on SCRN1.
3. User entry: CCODE, WSTS on SCRN1.
4. CCODE -> CHAIN SGMCCTL1 -> SGCDSC -> CRSDSC (description echo on SCRN1).
5. CCODE -> SETLL KSCCSH; forward READ -> per record: KSSSTS compared with
   WSTS; KSSCSE -> CHAIN SGMCCTL1 -> SGCDSC -> YGCDSC; KSSCSE/KSSSTS/KSSCS# ->
   YSSCSE/YSSSTS/YSSCS#; WRITE SCRN2 (subfile row).
6. Validation errors -> ERROR line (SCRN3) + highlights 21/22.

No data leaves the system (no printer output, no external call with returned
data other than the date).

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search Screen (SFLCTL of SCRN2)

| Item | Position | Attributes |
|---|---|---|
| System name | 1/18 | REFFLD CTLCTR (MENUCTL), reverse |
| 'KSC520' label | 2/2 | constant |
| 'KIOSK Course Enquiry - ' title | 2/18 | constant |
| 'Date:' / SCDATE | 1/65-1/71 | yellow, high intensity, edit '  /  /    ' |
| 'Time:' / TIME | 2/65-2/71 | yellow, high intensity |
| 'Start From Course Code.:' | 4/2 | constant |
| CCODE | 4/27 | 8A input; teal; reverse+protected on indicator 21 |
| CRSDSC | 4/36 | 40A output; reverse+protected on indicator 21 |
| 'Status.................:' | 5/2 | constant |
| WSTS | 5/27 | 1A input; teal; reverse+underline on indicator 22 |
| '( A-Active, I-Inactive, Blank for all)' | 5/36 | constant |
| Column heading 'Course Description - Status' | 8/4 | underlined |
| Subfile control | -- | SFLSIZ 13, SFLPAG 12, SFLRCDNBR SFSTRT; SFLCLR on 50; SFLDSPCTL N50; SFLDSP N50 51; CHANGE(02); CF01; N55 ROLLUP(03); KEEP/OVERLAY/BLINK |

### 14.2 SCRN2 -- Subfile Row

| Item | Position | Attributes |
|---|---|---|
| Selection box (SEL) | 7/2 | 1A input, CHECK(ER); not read by the program |
| YSSCSE (KIOSK course code) | 9/4 | 8A output; reverse+protected on 21 |
| YGCDSC (description) | 9/13 | 40A output, blue |
| YSSSTS (status) | 9/55 | 1A output, red |
| YSSCS# (course number) | hidden | 6S 0, display only (hidden field) |

### 14.3 SCRN3 -- Header and Error Screen

| Item | Position | Attributes |
|---|---|---|
| CTLSCR (screen name) | 22/2 | 78A output, REFFLD CTLSCR (MENUCTL) |
| 'Cmd 01 = Return' | 23/2 | constant |
| ERROR | 21/8 | 60A output, red |

## 15. Reports

None. The display file carries the `PRINT` capability keyword, but the program
performs no printer writes and no printer file is used.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Called at | Parameters | Purpose |
|---|---|---|---|
| DAT508 | line 28 | SCDATE (8A, returned) | 8-digit system date with century (reads INVDAT, calls DATCHG) |

No other program calls. No CALLOUTs.

### 16.2 Display Files

| File | Formats | Notes |
|---|---|---|
| KSC520FM | SCRN1 (SFLCTL), SCRN2 (SFL, RRN alias KSFILE), SCRN3 | 24x80, CHGINPDFT(CS), MSGLOC(24), PRINT capability (unused) |

## 17. Error Handling

- **ERR message file** (defined in the source, spec line 16): three messages:
  01 "Status must be A, I or Blank.", 02 "Course Code must not be blank."
  (never raised), 03 "Course Code is not exists.".
- **Display-level errors:** MOVEL of the message text into the 60-character
  ERROR field (lines 58, 66); the error line is cleared at the start of each
  round (line 42) and shown in red on row 21 (SCRN3).
- **Record-level indicators:** 99 (CHAIN failures: MENUCTL, course
  validation), 91 (per-row course master CHAIN), 55 (EOF on KSCCSH) -- all
  handled inline; no error subroutine (no 99/91 subroutine exit paths).
- **No unhandled paths visible:** a failed SETLL (KSCCSH has no explicit
  failure indicator on line 101) would leave the file at the end of file and
  produce an empty list; Unable to determine from source code whether the
  production environment can cause a SETLL failure here beyond the empty-file
  case.

## 18. Security

- Menu/object authority only (BR-001): no CLP, no SGM580, no GETUSR, no SGM527
  cross-school check.
- No user-specific data filtering: all authorised users see all KIOSK course
  header records.
- All file access is read-only; no sensitive data is written.

## 19. Program Call Hierarchy

```
Menu S643 (KIOSK Course Enquiry)
`-- KSC520 (RPG OPM)
    |-- [files] KSC520FM (display), MENUCTL, KSCCSH, SGMCCTL1
    `-- DAT508 (RPG OPM, date utility)
        |-- [file] INVDAT
        `-- DATCHG (RPG, date conversion; transitive, not staged for this module)
```

## 20. Component Dependency Diagram

```mermaid
flowchart LR
    MENU[S643 KIOSK Course Enquiry menu] --> KSC520[KSC520 RPG]
    KSC520 --> KSC520FM[KSC520FM display file SCRN1 SCRN2 SCRN3]
    KSC520 --> MENUCTL[MENUCTL screen control]
    KSC520 --> KSCCSH[KSCCSH KIOSK course header]
    KSC520 --> SGMCCTL1[SGMCCTL1 course master by short name]
    SGMCCTL1 --> SGMCCT[SGMCCT course master]
    KSC520 --> DAT508[DAT508 date utility]
    DAT508 --> INVDAT[INVDAT system date]
    DAT508 --> DATCHG[DATCHG date conversion, transitive]
```

## 21. Logical Architecture

- **Presentation:** single 24x80 green-screen enquiry form with a 13-line
  subfile (12 displayed per page); no popups, no print.
- **Application logic:** start-up initialisation, one display/validation loop,
  two subroutines (subfile clear+reposition, page/file load). All logic is
  inside KSC520; there is no sub-program fan-out except the date utility.
- **Data:** read-only access to four physical/logical files plus the display
  file; the KIOSK course header file is the queried table, the course master is
  a description lookup.

## 22. Diagram Index

| Figure | Conventional image path | Status in this build |
|---|---|---|
| Process flow | diagrams/fig1_process_flow.jpg | mermaid inline in Section 5.2 (not rendered) |
| Component dependency | diagrams/fig3_call_hierarchy.jpg | mermaid inline in Section 20 (not rendered) |
| ERD | diagrams/fig4_erd.jpg | mermaid inline in Section 9A (not rendered) |

## 23. Technical Observations

### 23.1 Code Complexity

- 144 lines; one display loop, two subroutines (NEWOPT ~13 lines, LDSFLE ~30
  lines), 8 decision points (Section 6).
- Indicator set: 01, 02, 21, 22, 50, 51, 55, 91, 99, LR plus SFLLOC (Section 7).
- Low complexity overall; the module is one of the smaller KSC programs.

### 23.2 Notable Patterns

- **Both branches of the N51 test do the same thing** (lines 82 and 84 both
  GOTO START): the "see if there was a selection" comment describes intent
  that is not implemented; the test is a no-op.
- **Status filter vs validation mismatch** (BR-007): the search contains real
  status-skip logic (lines 119-122), but the main-loop validation rejects all
  non-blank status, so the skip logic is only ever exercised by the automatic
  initial load with the default "A".
- **Change-marker convention:** the "s" characters in columns 1-5 on several
  lines are OPM change markers on active code, not comments (see 23.4).
- **Subfile-as-only-list:** no LIST/CHG/DEL subfile commands; the selection
  box (SEL) on each row is a display file CHECK field that the program never
  reads -- it has no function.
- **SCRNSZ initialised to 14** (line 32) but never used anywhere else in the
  program.

### 23.3 Missing Documentation

- KSCCSH DDS not staged (fields/types inferred from usage).
- Production library location of DAT508 not confirmed by staged source (it is
  staged in 01_SOURCE_FILE\_SUBPROGRAMS and is called by several other staged
  programs).
- Menu definition (menu name/option mapping) not in the staged source for this
  module; menu S643 "KIOSK Course Enquiry" per the module register.

### 23.4 Commented-out / removed code

- Column-7 '-' lines: **0**. Column-7 '*' comment lines: **54** (header,
  section banners, inline comments).
- One preserved disabled statement inside a comment (line 56, column 7 '*'):
  `Z-ADD *ZERO CRSNUM` -- would have zeroed the course-number work field on an
  invalid course code; the field is not otherwise used. Noted here per the
  project rule; not treated as active behaviour.
- **Change markers in columns 1-5 on ACTIVE lines** (must NOT be read as
  comments): line 37 `START TAG`, line 95 `Z-ADD 0 RRN 50`, line 115 `READER
  TAG` (marker 's'). These statements are live code.
- No other commented-out logic blocks.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access in KSC520 | Mark |
|---|---|---|
| KSC520FM | Display file (WORKSTN, CF E) | Available (SCSRC) -- staged in 01_SOURCE_FILE\KSC520_KIOSK_Course_Enquiry\ |
| KSCCSH | IF E K DISK: SETLL, READ | Not found -- definition not staged in any staged library; file is in production use (same file family as module S640) |
| SGMCCTL1 | IF E K DISK: CHAIN | Available (SCSRC) -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf (logical on SGMCCT) |
| SGMCCT | read via SGMCCTL1 only | Available (SCSRC) -- staged in 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf |
| MENUCTL | IF E DISK UC: OPEN, CHAIN, CLOSE | Available (CTLSRC) -- always-available CTLSRC program/file; staged in 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| INVDAT | read indirectly via DAT508 | Not found -- definition not staged for this module (used by DAT508) |

### A.2 Programs

| Program | Relationship | Mark |
|---|---|---|
| DAT508 | CALLED by KSC520 (line 28) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg; origin library not confirmed in staged source) |
| DATCHG | CALLED by DAT508 (transitive) | Not found -- not staged; called only inside DAT508 |

Not-found programs list for this module: **DATCHG** (transitive only),
**KSCCSH** and **INVDAT** (file definitions, not programs). No direct
dependency is missing.

### A.3 Display Files

| File | Mark |
|---|---|
| KSC520FM (SCRN1, SCRN2, SCRN3) | Available (SCSRC) -- staged |

### A.4 Printer Files

None. (KSC520FM declares PRINT capability; no printer file is used.)

### A.5 Summary

- 1 display file, 4 database access paths (1 keyed PF, 1 LF on a PF, 1
  screen-control PF, 1 date PF via utility), 1 direct program call (DAT508),
  1 transitive call (DATCHG).
- Zero files written.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Location | Lines |
|---|---|---|
| KSC520.RPG | 01_SOURCE_FILE\KSC520_KIOSK_Course_Enquiry\KSC520.RPG | 144 |
| KSC520FM.DSPF | 01_SOURCE_FILE\KSC520_KIOSK_Course_Enquiry\KSC520FM.DSPF | 85 |
| DAT508.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg | staged |
| SGMCCTL1.lf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf | staged |
| SGMCCT.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf | staged |
| MENUCTL.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf | staged |

Line references used throughout this document are to KSC520.RPG and
KSC520FM.DSPF line numbers.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial functional specification (Business View v2, markdown) from staged source; embeds BR wiki, user stories, and ERD (Sections 8, 9, 9A) |

## Appendix D: Program Call Matrix

### D.1 KSC520.RPG

| Call site (line) | Callee | Type | Parameters | Return handling |
|---|---|---|---|---|
| 28-29 | DAT508 | CALL | PARM SCDATE (8A, 80) | SCDATE displayed on SCRN1 row 1 |

No other CALL/CALLOUT statements in KSC520.RPG.
