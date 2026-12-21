# SWS556 -- School Web Courses Entry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 of this document |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 of this document |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 of this document |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Sections 12.4 and 9A of this document |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full Business Rules Wiki embedded)
9. User Stories (full User Stories document embedded)
9A. Embedded ERD (Business View) (full ERD document embedded)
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

School Web Courses Entry (module S705, program SWS556) is the screen where a school
administration user chooses which course is to be published to the Yamaha Music School web
site for a new class opening. The program header states the purpose: "Screen for input of
Courses to be published to Yamaha Music School New Class Opening. This table will serve as
control for COURSES that allowed to be keyed in by location users."

The module is interactive and read-only: SWS556 itself never writes a record. It validates
the entered Course Code For Web against the course control file (showing back the course
number and description), offers the shared course search (Cmd02) and the web course enquiry
(Cmd03), lets the user browse the web course table one record at a time with the roll keys,
and on Accept (Cmd07) hands off to program SWS557 with the user's internal number and the
course code. SWS557 is NOT staged, so the actual maintenance of the web course table is
"Unable to determine from source code."

Entry is gated by the CLP controller SWS556CL, which calls SGM580 (function group 'SCH',
minimum level 1, program name 'SWS556') and ends before any screen when the returned cancel
code is not 'OK'. The module runs interactively: no SBMJOB, no SBMPGM, no MSGJOBQ.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SWS556.RPG | 149 (45 comment lines, column 7 = '*'; 0 dash lines) | Main screen program (OPM RPG) |
| SWS556CL.CLP | 31 | Interactive controller (SGM580 authorisation gate) |
| SWS556FM.DSPF | 58 | Display file (SCRN1 course-code entry screen) |

Staged reference sources (read for interface facts, not documented here): MENUCTL.pf,
SGMCCTL1.lf, SGMCCT.pf and SGM580 (01_SOURCE_FILE\_SUBPROGRAMS), SGM507
(01_SOURCE_FILE\SGM507_Course_Search), SWS561 (01_SOURCE_FILE\SWS561CL_School_Web_Course_
Enquiry), DAT507/DAT508 (BIBASSRC/CTLSRC shared utilities).

### 1.2 Scope

In scope: the controller gate, the SCRN1 entry screen, the typed-code validation against the
course control file, the roll-key browse of the web course table, the two hand-off paths
(search/enquiry), and the Accept hand-off to SWS557. Out of scope (not staged): SWS557
internals, the SGMWCH physical layout, and everything the downstream programs do with the
accepted course code.

---

## 2. Program Overview

### 2.1 SWS556CL.CLP -- Controller

The controller declares its working variables (flag, counters, user level, cancel code, and
&PRGNM with VALUE 'SWS556'), then:

1. RTVUSRPRF returns the signed-in user profile into &ASUSR.
2. CALL PGM(SGM580) with PARM('SCH' &ASUSR &MINLVL(1) &INNBR &USRLVL &PRGNM &CANCOD
   &STRNUM &SPELVL) -- the school-user authority check for program 'SWS556'.
3. IF &CANCOD is not 'OK' the controller branches to END (no screen is shown).
4. Otherwise CALL PGM(SWS556) PARM(&INNBR) -- the user's internal number is the only
   parameter passed to the main program.

The controller is purely interactive; it contains no SBMJOB, no SBMPGM, and no MSGJOBQ.

### 2.2 SWS556.RPG -- Main Program

File specifications: SWS556FM (workstation, combined with error handling), MENUCTL (input,
disk), SGMWCH (keyed input, disk), SGMCCTL1 (keyed input, disk). A compile-time error
message table ERR is declared ("ERR 1 15 60", commented "ERROR MESSAGE") with two entries at
the end of the source: "Course Code must not be blank !" (01) and "Course Code not exist !"
(02).

Input specifications: the SDS area provides the job name and user name; a date work area
commented "DATE - YYYYMMDD" (TEMDAT/TEMMM/TEMDD) and a second work area commented "Class End
Date - YYYYMM" (ENDMSG/ERREND) are declared -- both are never used later in the program
(template residue, see Technical Observations).

Calculation logic (single EXFMT loop, GOTO-driven):

- *ENTRY PLIST receives INNUMB (the user's internal number from the controller).
- Startup: CHAIN MENUCTL (fail indicator 99), CALL DAT508 (system date with century into
  SCDATE), TIME (system time), CALL DAT507 (DMY-to-YMD conversion), then the YMD date is
  copied to CURDTE and its first six characters to CURYM (neither is consumed later).
- START: EXFMT SCRN1; indicators 21-27 are cleared (MOVEA '0000000' into the indicator area
  at position 21); the ERROR field is blanked.
- KA (Cmd01): GOTO END.
- KB (Cmd02): CALL SGM507 (shared course search) with CCODE and CRSNUM by reference; a
  blank return re-displays START, a selected code goes to NXTSCR.
- KC (Cmd03): CALL SWS561 (web course enquiry) with INNUMB and CCODE; a non-blank returned
  code goes to NXTSCR; a blank return falls through to the validation block.
- Indicator 88 (roll-up key) block: forward read of SGMWCH; at end of file the key is
  cleared, the file repositioned at the first record, and the first record read again; the
  record's web course code, course number, and description fill CCODE/CRSNUM/CRSDSC; GOTO
  START.
- Indicator 89 (roll-down key) block: backward read (READP) of SGMWCH; when there is no
  previous record the key is set to its highest value, the file repositioned (SETGT), and a
  backward read returns the last record; the fields fill as above; GOTO START.
- Validation: a blank CCODE clears number/description, moves ERR,01 into ERROR, sets
  indicator 21 (field highlight), and re-displays. A non-blank CCODE is chained against
  SGMCCTL1: found -- the course number and description are copied to CRSNUM/CRSDSC; not
  found -- number/description are cleared, ERR,02 is moved to ERROR, indicator 21 is set,
  and the screen re-displays.
- Hand-off gate: unless the Cmd07 key indicator (KG) drove this cycle the screen re-displays;
  with KG, NXTSCR calls SWS557 with INNUMB and CCODE, then re-displays START.
- END: end-of-run indicator set; the program ends.

### 2.3 SWS556FM.DSPF -- Display File

Device 24x80 *DS3, CHGINPDFT, message line at row 24, PRINT (screen printing allowed),
ROLLUP(88) and ROLLDOWN(89) key indicators. Record SCRN1: KEEP, command keys F01/F02/F03/
F07; static texts "SWS556", "School Web Courses Entry", "Cmd 01 = Return", "Cmd 02 = Search
Course", "Cmd 03 = View Web Courses", "Cmd 07 = Accept", "Date:", "Time:"; the centered
system name (CTLCTR) and screen name (CTLSCR) referenced from the MENUCTL record; SCDATE
(8-position numeric output, edit word '  /  /    ', highlighted); TIME (yellow); ERROR
(60-character output field, red, row 20); "Course Code For Web:" label; CCODE (8-character
input/output field at row 8, col 39, reverse-image + pen-contrast + turquoise when indicator
21 is on); CRSNUM (6-digit zero-suppressed output); CRSDSC (40-character output, pink).

---

## 3. Functional Specification

### 3.1 Controller authorisation

SWS556CL gates entry through SGM580 (function 'SCH', minimum level 1, program name
'SWS556'); a cancel code other than 'OK' ends the program before any screen. The program
name passed matches the module's own name (no family mismatch quirk). The user's internal
number (&INNBR, filled by SGM580) is the only value passed on to SWS556.

### 3.2 Startup defaults

The screen shows the current date (fetched with century by DAT508 and converted for display
by DAT507) and the current time. The screen name and centered system name come from the
MENUCTL control record. No business defaults are set -- the Course Code For Web field starts
empty and the number/description fields start blank.

### 3.3 Course Code For Web entry and validation

The user types a course code. On the next screen cycle the program: (1) rejects a blank code
with "Course Code must not be blank !" and highlights the field; (2) chains the code against
the course control file -- a known code shows back its course number and course description,
an unknown code is rejected with "Course Code not exist !", the show-back fields are cleared,
and the field is highlighted. The validation checks existence only; the course-master record
status is not tested.

### 3.4 Accept (Cmd07)

When the Accept key drives a cycle in which the code passed both validations, the program
calls SWS557 with the user's internal number and the course code, then re-displays the
screen. SWS557 is not staged: its handling of the accepted code (the actual web-course table
maintenance) is "Unable to determine from source code."

### 3.5 Search Course (Cmd02)

Calls the shared course search SGM507 with the course-code and course-number fields by
reference. SGM507 displays the active course codes; when a course is selected it returns the
code (and number), and SWS556 goes directly to the SWS557 hand-off with the selected code
(no re-validation). When the search is abandoned (blank return) the screen simply re-displays.

### 3.6 View Web Courses (Cmd03)

Calls the web course enquiry SWS561 with the user's internal number and the course-code
field. When the enquiry returns a non-blank code the flow goes directly to the SWS557
hand-off. When the code comes back blank the flow falls through to the validation block --
because SWS561 blanks the shared field when the user backs out with Cmd01, this path
produces the "Course Code must not be blank !" message (a quirk; see Technical Observations).

### 3.7 Browse the web course table (roll keys)

The roll-up indicator (88) block reads the next record of SGMWCH from the current file
position; at end of file it clears the key, repositions at the first record (SETLL), and
reads the first record -- wrap-around. The roll-down indicator (89) block reads the previous
record (READP); when there is none it sets the key to its highest value, repositions
(SETGT), and reads backwards -- returning the last record -- wrap-around. Either way the
record's web course code, course number, and description fill the screen fields and the
screen re-displays. No data is written. Edge case: with an empty SGMWCH table the second
read also reaches end of file, but the field copies execute unconditionally and stale
record-area values would be shown (see Technical Observations).

### 3.8 Return (Cmd01)

Cmd01 ends the program immediately (end-of-run indicator set). No hand-off call, no writes.

---

## 4. Logical Application Structure

- Controller layer: SWS556CL -- user profile retrieval, SGM580 authority gate, hand-off of
  the user's internal number.
- Presentation layer: SWS556FM SCRN1 -- single-record entry screen with a red error line,
  command-key labels, and a highlighted course-code field on failure.
- Application layer: SWS556 -- one EXFMT loop; key dispatch (KA/KB/KC/88/89/KG), date
  setup, validation, browse, hand-off.
- Shared services: DAT508/DAT507 (date utilities), SGM507 (course search), SWS561 (web
  course enquiry), SWS557 (hand-off target -- not staged).
- Data layer: MENUCTL (screen text), SGMCCTL1 over SGMCCT (course control validation),
  SGMWCH (web course table browse). All access is read-only from this module.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu option "School Web Courses Entry" calls SWS556CL.
2. SWS556CL retrieves the user profile and calls SGM580 ('SCH', level 1, 'SWS556'); a
   non-'OK' cancel code ends the program with no screen.
3. SWS556 starts: chains the MENUCTL screen-text record, fetches the system date (DAT508)
   and time, converts the date (DAT507), and displays SCRN1.
4. The user acts:
   - Cmd01 ends the program.
   - Cmd02 opens the shared course search (SGM507); a selected code goes to the SWS557
     hand-off, a blank return re-displays the screen.
   - Cmd03 opens the web course enquiry (SWS561); a returned code goes to the SWS557
     hand-off, a blank return falls through to validation.
   - The roll keys step through the web course table (SGMWCH) with wrap-around at both
     ends, filling the code/number/description fields.
   - Enter (or any other return) runs validation: blank code -- "Course Code must not be
     blank !"; unknown code -- "Course Code not exist !"; known code -- number and
     description are shown back.
   - Cmd07 (Accept) with a validated code calls SWS557 with the user number and the code,
     then re-displays the screen.
5. After every non-exit path the screen re-displays (START) until Cmd01 ends the program.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: School Web Courses Entry] --> B[SWS556CL: SGM580 gate, function SCH, level 1]
    B --> C{Authorised, cancel code OK}
    C -- no --> Z[Controller ends, no screen shown]
    C -- yes --> D[Startup: chain screen text, fetch date and time]
    D --> H[SCRN1: Course Code For Web entry]
    H --> I{User action}
    I -- Cmd01 Return --> X[Exit program]
    I -- Cmd02 Search --> J[SGM507 shared course search]
    J --> K{Course code returned}
    K -- blank --> H
    K -- selected --> S
    I -- Cmd03 View --> L[SWS561 web course enquiry]
    L --> M{Course code returned}
    M -- blank --> H
    M -- returned --> S
    I -- Roll keys --> N[Step through web course table, wrap at both ends, fill code, number, description] --> H
    I -- Enter or Cmd07 --> O{Course code entered}
    O -- blank --> P[Error: Course Code must not be blank, highlight field] --> H
    O -- entered --> Q{Code exists in course control file}
    Q -- no --> R[Error: Course Code not exist, highlight field] --> H
    Q -- yes --> T{Show course number and description}
    T --> U{Cmd07 Accept drove this cycle}
    U -- no --> H
    U -- yes --> S[Call SWS557 with user number and course code, not staged] --> H
```

---

## 6. Decision Logic

Key dispatch after each EXFMT of SCRN1 (the program is a single loop; every path returns to
START unless it exits):

| Condition (key indicator / state) | Action |
|---|---|
| KA on (Cmd01) | GOTO END -- program ends |
| KB on (Cmd02) | CALL SGM507; blank return -> GOTO START; non-blank -> GOTO NXTSCR |
| KC on (Cmd03) | CALL SWS561; non-blank return -> GOTO NXTSCR; blank return -> fall through to validation |
| Indicator 88 on (roll-up) | Forward read of SGMWCH; wrap to first record at end of file; fill fields; GOTO START |
| Indicator 89 on (roll-down) | Backward read (READP) of SGMWCH; wrap to last record via highest-value key; fill fields; GOTO START |
| CCODE blank | ERROR = ERR,01; indicator 21 on (highlight); GOTO START |
| CCODE non-blank, chain SGMCCTL1 found (indicator 99 off) | CRSNUM = course number, CRSDSC = course description; fall through to the Accept gate |
| CCODE non-blank, chain SGMCCTL1 not found (indicator 99 on) | CRSNUM/CRSDSC cleared; ERROR = ERR,02; indicator 21 on; GOTO START |
| KG on (Cmd07) after a successful chain | GOTO NXTSCR: CALL SWS557(INNUMB, CCODE); GOTO START |
| KG off after a successful chain | GOTO START -- screen re-displays with the show-back values |

Notes: (a) indicator 99 is reused -- it first fails the startup MENUCTL chain (never tested)
and is then re-used (after SETOF) for the SGMCCTL1 validation chain; (b) the NXTSCR hand-off
is reached from three paths (Cmd02 selection, Cmd03 pick, Cmd07 Accept) but the validation
block runs only on the typed-entry path; (c) indicators 21-27 are cleared at the top of each
cycle, so the highlight never persists across cycles.

---

## 7. State Transitions

The module performs no record-level state transitions: it adds, changes, and deletes nothing.
All state changes related to web-course publication happen inside SWS557 (not staged --
Unable to determine from source code). Screen-cycle states:

| State | Entered when | Exit |
|---|---|---|
| Entry | SCRN1 displayed with empty fields | Any key or Enter |
| Show-back | A valid code was validated; number/description visible | Enter, Cmd07, roll keys, Cmd02/Cmd03 |
| Validation error | Blank or unknown code; ERROR line + highlighted field | Next key or Enter |
| Browse | Roll key stepped SGMWCH; fields show the reached record | Next key or Enter |
| Hand-off | Cmd07 (or search/enquiry pick) reached NXTSCR; SWS557 ran | Screen re-displays |
| Exit | Cmd01 | Program ends |

Context note: the course-master file carries a record status (A = Active, I = Inactive), but
SWS556 never tests it -- validation is existence-only (see Technical Observations).

---

## 8. Business Rules# School Web Courses Entry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the School Web
Courses Entry module (SWS556, module S705) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is the entry point for choosing which course is to be published to the Yamaha
Music School web site for a new class opening. Per the program header, the table maintained
here "will serve as control for COURSES that allowed to be keyed in by location users". The
user types (or searches for) a Course Code For Web; the screen shows the course number and
description back from the course control file; on Accept the flow hands off to program
SWS557, which is NOT staged.

**Screen reference:** SCRN1 -- confirmed from local read of
01_SOURCE_FILE\SWS556CL_School_Web_Courses_Entry\SWS556FM.DSPF. The on-screen title reads
"SWS556" with the subtitle "School Web Courses Entry"; it shows the system name/screen name
from the screen control record, the current date and time, a red error line, and the fields
Course Code For Web (input), Course Number and Course Description (output). Command keys
advertised on the screen: Cmd 01 = Return, Cmd 02 = Search Course, Cmd 03 = View Web
Courses, Cmd 07 = Accept.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

| Property | Value |
|---|---|
| Module Name | School Web Courses Entry |
| Primary Program | SWS556 |
| Controller | SWS556CL (SGM580 authorisation gate) |
| Screen File | SWS556FM |
| DDS Record Format | SCRN1 (course-code entry; single-record screen) |
| Primary Database Files | SGMWCH (web course table -- browse source), SGMCCTL1 (course control -- validation source) |
| Reference Files | MENUCTL (screen text) |
| Business Area | Music School Administration -- Web Course Publication Control |

The module supports:

1. **Controller gate**: SWS556CL retrieves the signed-in user profile (RTVUSRPRF) and calls
   SGM580 with function group 'SCH', minimum level 1, and program name 'SWS556'. When the
   returned cancel code is not 'OK' the controller ends without showing any screen;
   otherwise it calls SWS556 with the user's internal number.
2. **Startup defaults**: the screen date and time (system date fetched with century by
   DAT508 and converted to year-month-day display form by DAT507), and the current
   year/month.
3. **Course Code For Web entry (Cmd07 = Accept)**: the entered course code is validated --
   it must not be blank, and it must exist in the course control file. On a valid code the
   course number and description are shown back; on Accept (Cmd07) the flow calls SWS557
   with the user's internal number and the course code.
4. **Search Course (Cmd02)**: the shared course search SGM507. When a course is selected
   there, the flow calls SWS557 directly with the selected code.
5. **View Web Courses (Cmd03)**: the web course enquiry SWS561. When a course code comes
   back from that enquiry, the flow calls SWS557 directly with it.
6. **Browse the web course table**: the roll-up and roll-down keys step through the records
   of the SGMWCH file (wrapping at both ends) and fill the Course Code For Web, course
   number, and course description from each record.

---

## 2. How to Access This Module

Menu option "School Web Courses Entry" -> SWS556CL -> SGM580 gate -> SWS556.

The controller performs the entry authorisation itself: RTVUSRPRF returns the user
profile, then SGM580 is called with PARM('SCH' &ASUSR &MINLVL(1) &INNBR &USRLVL
&PRGNM('SWS556') &CANCOD &STRNUM &SPELVL). A cancel code other than 'OK' ends the program
before any screen is shown. The program name passed to SGM580 matches the module's own
name (no SGM664CL-style mismatch). The controller runs interactively: it contains no
SBMJOB and no MSGJOBQ.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SWS556-User-Stories.md.

- **US-001:** Choose the course code that will be published to the web for a new class opening
- **US-002:** Find a course code through the shared course search
- **US-003:** View and pick from the published web courses enquiry
- **US-004:** Browse the web course table one record at a time
- **US-005:** Be blocked with clear reasons when the course code is blank or unknown
- **US-006:** Be admitted only when authorised for the function
- **US-007:** Return to the menu without choosing a course

---

## 4. Business Rules

### BR-001: Controller Enforces SGM580 Authorisation

**Rule:** The CLP controller SWS556CL retrieves the user profile (RTVUSRPRF) and calls
SGM580 with function group 'SCH', minimum level 1, and program name 'SWS556'. When the
returned cancel code is not 'OK' the controller ends (no screen is shown). On success the
user's internal number is passed to SWS556 as its only parameter.

Source: SWS556CL.CLP lines 20-29 (RTVUSRPRF line 20, CALL SGM580 lines 21-22, cancel code
test line 23, CALL SWS556 line 29).

---

### BR-002: Startup Fetches Date/Time and Screen Text

**Rule:** At startup the program chains the MENUCTL screen-control record (to supply the
centered system name and screen name shown on SCRN1), fetches the system date with century
from DAT508, reads the system time, and converts the date from day-month-year to
year-month-day form with DAT507 so the current date and year/month can be displayed and
kept. The MENUCTL chain's fail indicator is set but never tested (see Known Gaps).

Source: SWS556.RPG lines 36-52 (MENUCTL chain line 36, DAT508 call lines 40-41, TIME line
43, DAT507 call lines 45-49, CURDTE/CURYM copies lines 50-52).

---

### BR-003: Cmd01 Returns to the Menu

**Rule:** Cmd01 (Return) ends the program immediately. No file is written and no hand-off
program is called.

Source: SWS556.RPG line 59 (Cmd01 to END), END tag lines 141-142 (end-of-run set).

---

### BR-004: Cmd02 Runs the Shared Course Search and Hands Off On Selection

**Rule:** Cmd02 (Search Course) calls the shared course search program SGM507, passing the
Course Code For Web field and the course number field by reference. When the search returns
with a non-blank course code (a course was selected), the flow calls SWS557 with the user's
internal number and that code. When the search returns with a blank code (the user backed
out without selecting), the screen simply re-displays.

Source: SWS556.RPG lines 64-73 (Cmd02 block; CALL SGM507 lines 65-67; blank/non-blank test
lines 68-72).

---

### BR-005: Cmd03 Runs the Web Course Enquiry and Hands Off On a Returned Code

**Rule:** Cmd03 (View Web Courses) calls the web course enquiry program SWS561 with the
user's internal number and the Course Code For Web field. When SWS561 returns with a
non-blank course code, the flow calls SWS557 with the user's internal number and that
code. When the code comes back blank, control falls through to the normal screen cycle
(the screen re-displays with whatever is in the field).

Source: SWS556.RPG lines 79-86 (Cmd03 block; CALL SWS561 lines 80-82; non-blank test lines
83-85).

---

### BR-006: Roll Keys Browse the Web Course Table with Wrap-Around

**Rule:** The roll-up and roll-down keys step through the records of the web course table
(SGMWCH) one at a time and fill the Course Code For Web, course number, and course
description from the record reached. The roll-up path reads the next record in key order and,
when the end of the file is reached, wraps to the first record (the code clears the key and
repositions at the start). The roll-down path reads the previous record and, when there is
no previous record, wraps to the last record (the code sets the key to its highest value,
repositions, and reads backwards once). Either way the screen re-displays with the chosen
record's values.

Source: SWS556.RPG lines 88-98 (roll-up block: first read with end indicator, blank-key
reset, reposition at start, re-read, field copies) and lines 100-110 (roll-down block:
backward read with end indicator, highest-value key, reposition, backward re-read, field
copies); SWS556FM.DSPF lines 9-10 (roll-up/roll-down key indicators).

---

### BR-007: The Entered Course Code Must Not Be Blank

**Rule:** On every screen cycle that reaches validation, a blank Course Code For Web is
rejected: the course number and description are cleared, the message "Course Code must not
be blank !" is shown in the red error line, and the course-code field is highlighted for
re-entry.

Source: SWS556.RPG lines 112-118 (blank test; clears lines 113-114; error text move line
115; highlight set line 116); SWS556FM.DSPF lines 52-55 (highlighted course-code field)
and lines 148-149 (message table).

---

### BR-008: The Course Code Must Exist in the Course Control File

**Rule:** A non-blank course code is chained against the course control file (SGMCCTL1).
When the code is found, the course number and course description from that record are shown
back on the screen. When the code is not found, the course number and description are
cleared, the message "Course Code not exist !" is shown, and the course-code field is
highlighted for re-entry.

Source: SWS556.RPG lines 120-130 (chain line 121 with not-found indicator; found-branch
copies lines 122-123; not-found branch lines 124-130); message table lines 148-149.

---

### BR-009: Cmd07 (Accept) Hands Off to SWS557 After a Valid Code

**Rule:** When the Accept key (Cmd07) drives a screen cycle in which the course code
passed both validations, the program calls SWS557 with the user's internal number and the
course code. SWS557 is NOT staged, so what it does with the code (the actual web-course
table maintenance for the new class opening) is "Unable to determine from source code." In
all other cases (Accept pressed with a blank or unknown code) the validation messages apply
and the screen re-displays. After the hand-off the screen re-displays for further use.

Source: SWS556.RPG line 132 (hand-off gate: re-display unless the Accept key drove this
cycle), NXTSCR tag lines 134-139 (CALL SWS557 lines 135-137, re-display line 139).

---

### BR-010: The Program Itself Writes No Data

**Rule:** Nowhere in the staged program is a record added, changed, or deleted: SWS556 only
reads the screen-control record, the web course table, and the course control file. All
data maintenance is delegated to SWS557 (and to the search/enquiry programs), so this module
cannot corrupt the course tables itself.

Source: SWS556.RPG -- no write/update/delete operation appears in the calculation logic
(only reads, chains, and calls); F-specs lines 10-13 declare one workstation file and three
input files.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: School Web Courses Entry] --> B[SWS556CL: SGM580 gate, function SCH, level 1]
    B --> C{Authorised, cancel code OK}
    C -- no --> Z[Controller ends, no screen shown]
    C -- yes --> D[Startup: chain screen text, fetch date and time]
    D --> H[SCRN1: Course Code For Web entry]
    H --> I{User action}
    I -- Cmd01 Return --> X[Exit program]
    I -- Cmd02 Search --> J[SGM507 shared course search]
    J --> K{Course code returned}
    K -- blank --> H
    K -- selected --> S
    I -- Cmd03 View --> L[SWS561 web course enquiry]
    L --> M{Course code returned}
    M -- blank --> H
    M -- returned --> S
    I -- Roll keys --> N[Step through web course table, wrap at both ends, fill code, number, description] --> H
    I -- Enter or Cmd07 --> O{Course code entered}
    O -- blank --> P[Error: Course Code must not be blank, highlight field] --> H
    O -- entered --> Q{Code exists in course control file}
    Q -- no --> R[Error: Course Code not exist, highlight field] --> H
    Q -- yes --> T{Show course number and description}
    T --> U{Cmd07 Accept drove this cycle}
    U -- no --> H
    U -- yes --> S[Call SWS557 with user number and course code, not staged] --> H
```

---

## 6. Validation Rules

| ID | Where | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | (CLP) | SGM580 cancel code | Equals 'OK' | Program ends before any screen |
| V-002 | SCRN1 | Course Code For Web | Not blank | "Course Code must not be blank !" + field highlighted |
| V-003 | SCRN1 | Course Code For Web vs course control file | Code exists (chain) | "Course Code not exist !" + field highlighted; number/description cleared |

---

## 7. Data Entities

### Web Course Table (SGMWCH)

**Purpose:** The table of courses published to the Yamaha Music School web site. This module
only reads it: the roll keys step through its records and fill the screen with each
record's web course code, course number, and course description. The physical file
definition is NOT staged; the fields used in source are the web course code, the course
number, and the course description. Full layout: Unable to determine from source code.

### Course Control File (SGMCCTL1)

**Purpose:** The course control master used to validate the entered course code and to show
back the course number and description. A logical file definition (SGMCCTL1.lf) is staged in
_SUBPROGRAMS; the fields used here are the course code (key), the course number, and the
course description.

### Screen Control (MENUCTL)

**Purpose:** Supplies the centered system name and screen name shown at the top of SCRN1.
Staged in _SUBPROGRAMS (MENUCTL.pf, record RMENUCTL). The chain's fail indicator is set but
never tested (see Known Gaps).

### Course Search Results (via SGM507)

**Purpose:** The shared course search displays the active course codes and, on selection,
returns the course code and course number to this module (by reference). SGM507 is staged
(Course Search folder).

### Web Course Enquiry Results (via SWS561)

**Purpose:** The web course enquiry lists the school's web courses; when the user picks one
it returns the course code to this module. SWS561 is staged (School Web Course Enquiry
folder, module S709).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SWS556CL | Controller with the SGM580 gate | Available (staged in this folder) |
| SGM580 | Entry authorisation ('SCH', level 1, PRGNM 'SWS556') | Available (staged in _SUBPROGRAMS) |
| DAT508 | System date with century | Available (CTLSRC; confirmed-availability utility) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC; confirmed-availability utility) |
| SGM507 | Shared Course Search (Cmd02) | Available (staged in SGM507_Course_Search folder) |
| SWS561 | School Web Course Enquiry (Cmd03) | Available (staged in SWS561CL_School_Web_Course_Enquiry folder) |
| SWS557 | Hand-off target after a valid code or a search/enquiry pick (Cmd07, Cmd02, Cmd03 paths) | **Not found** -- not staged; internals Unable to determine from source code. |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| MENUCTL | Read (CHAIN) | Screen text; fail indicator untested |
| SGMWCH | Read (READ / SETLL / SETGT / READP) | Web course table browse for the roll keys |
| SGMCCTL1 | Read (CHAIN) | Course-code validation and show-back |
| SWS556FM | Workstation (EXFMT) | SCRN1 entry screen |

---

## 9. Security and Authorization

Entry: SWS556CL -> SGM580 with function group 'SCH', minimum level 1, program name
'SWS556'; a non-'OK' cancel code ends the program before any screen. The program name
matches the module name (no mismatch quirk). The controller passes only the user's internal
number to SWS556. There is no further in-program authority check in SWS556 itself; the
hand-off program SWS557's own checks are unknown (not staged). SWS561 (Cmd03 path) and
SGM507 (Cmd02 path) perform their own menu-control handling as staged.

---

## 10. Error Messages

Compile-time error table ERR (declared by the error-spec line; 2 messages), moved into the
red 60-character ERROR field on SCRN1 and shown with the course-code field highlighted.

| ID | Message Text (verbatim) | When Shown |
|---|---|---|
| ERR,1 | "Course Code must not be blank !" | Course Code For Web is blank when validation runs |
| ERR,2 | "Course Code not exist !" | Entered code not found in the course control file |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SWS557 not staged | The actual web-course maintenance performed after a valid code or a search/enquiry pick is "Unable to determine from source code." This is where the data actually changes. | BR-004, BR-005, BR-009 |
| SGMWCH layout not staged | The web course table's full field layout is "Unable to determine from source code."; only the three fields this program reads are known. | BR-006 |
| MENUCTL chain untested | The screen-text chain sets a fail indicator that is never tested; if the control record were ever missing the program would continue with blank screen text instead of failing clearly. | BR-002 |
| Indicator reuse | The same fail indicator (99) is used both for the startup screen-text chain and for the course-code validation chain; the startup result is overwritten before it could be tested. | BR-002, BR-008 |
| Unused work areas | Two work areas commented "Class End Date - YYYYMM" (a message area and a 6-character end field) are declared but never used anywhere in the program -- template residue from another module in the family. | -- |
| Key-indicator naming | The command keys are tested as named key indicators (KA/KB/KC/KG) set by the display manager when the user presses the corresponding function key; the mapping to Cmd01/Cmd02/Cmd03/Cmd07 follows the screen's own key labels and each branch's behaviour. | BR-003, BR-004, BR-005, BR-009 |
| No capacity/scope logic | The screen has no school or location scoping of its own; per the header the table controls which courses location users may key in -- that enforcement happens downstream (SWS557, not staged). | BR-009 |
| Validation checks existence only | The course-code validation confirms the code exists in the course control file; it does not test the course-master record status, so an inactive course code would also pass validation and be handed off. | BR-008 |
| Cmd03 blank-return asymmetry | Backing out of the web course enquiry (Cmd03) clears the shared course-code field; the blank return then falls through to validation and the screen shows "Course Code must not be blank !". The Cmd02 search path instead handles a blank return silently (plain re-display), so the two hand-off paths behave differently. | BR-004, BR-005 |
| Search/enquiry hand-offs skip validation | When a code comes back from the search (Cmd02) or the enquiry (Cmd03), the flow calls the hand-off program directly -- the blank/exist validations run only on the typed-entry/Accept path. Codes coming from the shared programs are assumed valid. | BR-004, BR-005, BR-008 |

---

## 12. Considerations for Modernisation

1. **Obtain SWS557 source** -- the hand-off target is the module's only write path; without
   it the end-to-end behaviour of web-course entry is incomplete.
2. **Obtain the SGMWCH physical definition** before any migration of the web course table.
3. **Fix the MENUCTL chain** (test the fail indicator or remove the chain) so a missing
   control record fails clearly.
4. **Remove the unused date work areas** (the "Class End Date" residue) to reduce confusion.
5. **Replace the named-key-indicator idiom** with explicit command-key handling in any
   rewrite; the current mechanism is an OPM display-manager convention that is hard to see
   from the source alone.
6. **Separate the validation indicator from the screen-text indicator** so chain failures
   are distinguishable.

---

*End of SWS556 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\SWS556CL_School_Web_Courses_Entry\SWS556FM.DSPF*
*Business rules traced to local staged source: SWS556.RPG, SWS556CL.CLP, plus staged references MENUCTL.pf, SGMCCTL1.lf, SGM507 (Course Search), SWS561 (School Web Course Enquiry), SGM580, DAT507, DAT508*
*Document standard: Business View v2 | December 2026*
## 9. User Stories

# School Web Courses Entry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the School Web Courses Entry module (S705, SWS556), written in plain
business language. Acceptance criteria are traceable to the staged source
(SWS556.RPG, SWS556CL.CLP, SWS556FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S705 -- School Web Courses Entry |
| Primary Program | SWS556 |
| Controller | SWS556CL (SGM580 gate: function 'SCH', minimum level 1, program 'SWS556') |
| Menu | Music School Administration -- menu option "School Web Courses Entry" |
| Access Level | SGM580-gated entry (no further in-program authority check in SWS556) |
| Source Files | 01_SOURCE_FILE\SWS556CL_School_Web_Courses_Entry\ (SWS556.RPG, SWS556CL.CLP, SWS556FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and validation | US-001, US-005 |
| Epic 2: Finding and browsing courses | US-002, US-003, US-004 |
| Epic 3: Access control and exit | US-006, US-007 |

## How to Access This Module

From the Music School Administration menu, select the option "School Web Courses Entry".
The controller SWS556CL authorises the user through SGM580 (function 'SCH', minimum level
1); an unauthorised user sees no screen. The screen title reads "SWS556" with the subtitle
"School Web Courses Entry".

---

## Epic 1: Entry and validation

### US-001 | Choose the course code that will be published to the web for a new class opening

**As a** school administration user,
**I want** to enter a Course Code For Web and have the course number and description shown
back,
**so that** I can confirm I have picked the right course before accepting.

#### Acceptance Criteria

- The course code field accepts my entry; the course number and course description are
  output-only and filled by the program.
- On a valid code the course control file supplies the course number and description,
  which appear on the screen.
- On Accept (Cmd07) the flow calls the hand-off program SWS557 with my user number and the
  course code (its internals: Unable to determine from source code -- not staged).
- Source: SWS556.RPG lines 112-130 (validation), lines 132-139 (hand-off); SWS556FM.DSPF
  lines 48-58 (field layout).

### US-005 | Be blocked with clear reasons when the course code is blank or unknown

**As a** school administration user,
**I want** a specific message for each rejection reason,
**so that** I know what to fix.

#### Acceptance Criteria

- A blank course code shows "Course Code must not be blank !" in the red error line and
  highlights the course-code field for re-entry.
- A code that does not exist in the course control file shows "Course Code not exist !",
  clears the number/description, and highlights the course-code field.
- In both cases the screen re-displays; nothing is passed to the hand-off program.
- Source: SWS556.RPG lines 112-130; message table lines 148-149; SWS556FM.DSPF lines 45,
  52-55.

---

## Epic 2: Finding and browsing courses

### US-002 | Find a course code through the shared course search

**As a** school administration user,
**I want** Cmd02 to open the shared course search,
**so that** I can pick a course I cannot remember the code of.

#### Acceptance Criteria

- Cmd02 calls the shared course search SGM507 with the course-code and course-number fields
  by reference.
- When a course is selected there, the search returns the code and number, and the flow
  calls SWS557 with my user number and the selected code.
- When the search is abandoned without a pick (blank code), the screen simply re-displays.
- Source: SWS556.RPG lines 64-73.

### US-003 | View and pick from the published web courses enquiry

**As a** school administration user,
**I want** Cmd03 to open the web course enquiry,
**so that** I can see what is already published and pick from it.

#### Acceptance Criteria

- Cmd03 calls the web course enquiry SWS561 with my user number and the course-code field.
- When the enquiry returns a non-blank course code, the flow calls SWS557 with my user
  number and that code.
- When the code comes back blank, the screen re-displays with the current field values.
- Source: SWS556.RPG lines 79-86.

### US-004 | Browse the web course table one record at a time

**As a** school administration user,
**I want** the roll-up and roll-down keys to step through the web course table,
**so that** I can inspect each published course without typing codes.

#### Acceptance Criteria

- Each roll key reaches one record of the web course table (SGMWCH) and fills the course
  code, course number, and course description from it.
- The roll-up path wraps from the end of the file to the first record; the roll-down path
  wraps from the start to the last record.
- After each step the screen re-displays with the new record's values; no data is written.
- Source: SWS556.RPG lines 88-98 (roll-up with wrap), lines 100-110 (roll-down with wrap);
  SWS556FM.DSPF lines 9-10 (roll key indicators).

---

## Epic 3: Access control and exit

### US-006 | Be admitted only when authorised for the function

**As a** system owner,
**I want** entry gated by authorisation,
**so that** only users entitled to the function can choose web courses.

#### Acceptance Criteria

- The controller calls SGM580 with function 'SCH', minimum level 1, and program name
  'SWS556'; a non-'OK' cancel code ends the program before any screen.
- The program name passed matches the module's own name (no mismatch quirk).
- The hand-off program SWS557's own checks: Unable to determine from source code.
- Source: SWS556CL.CLP lines 20-29.

### US-007 | Return to the menu without choosing a course

**As a** school administration user,
**I want** Cmd01 to leave immediately,
**so that** I can back out before accepting.

#### Acceptance Criteria

- Cmd01 exits the program; no hand-off call is made and no data is written.
- Source: SWS556.RPG line 59 (Cmd01 to END), END tag lines 141-142.

---

## Known Gaps and Business Risks

- SWS557 (the hand-off target that performs the actual web-course maintenance) is NOT
  staged: its behaviour is "Unable to determine from source code."
- The web course table's physical file definition (SGMWCH) is not staged; only the three
  fields this program reads are known.
- The screen-text chain's fail indicator is set but never tested.
- The same fail indicator (99) serves both the screen-text chain and the course-code
  validation chain; the startup result is overwritten before it could be tested.
- Two work areas commented "Class End Date - YYYYMM" are declared but never used (template
  residue).

## Considerations for Modernisation

- Source SWS557 and the SGMWCH definition before migration; fix the untested screen-text
  chain and the reused validation indicator; remove the unused date work areas.

---

*End of SWS556 User Stories (Business View v2.0)*
## 9A. Embedded ERD (Business View)

# School Web Courses Entry
## Entity Relationship Diagram (Business View)

> **Module:** School Web Courses Entry (SWS556CL / SWS556)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMCCT (via logical SGMCCTL1), SGMWCH, MENUCTL, SWS556FM
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Course Master (web code view) | SGMCCTL1 (unique logical over SGMCCT) | Course code (Course Short Name) | Validation of the entered code; show-back of number + description |
| Web Course | SGMWCH | Course code (layout not staged) | Browse source for the roll keys; holds the published web courses |
| Course Search Result | (returned by SGM507; no file of its own) | Selected course code | Cmd02 path: supplies the code passed to the hand-off program |
| Web Course Enquiry Result | (returned by SWS561; no file of its own) | Picked course code | Cmd03 path: supplies the code passed to the hand-off program |
| Hand-off Target Data | (SWS557; not staged) | Unable to determine from source code | Receives the user number + course code after Accept |
| Screen Control | MENUCTL | Control record | System name / screen name text at the top of SCRN1 |
| Entry Screen | SWS556FM | -- | Display file (SCRN1 course-code entry) |

## 2. ERD Diagrams

### Figure 4 -- School Web Courses Entry (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_MASTER ||--o{ WEB_COURSE : "code shared with control"
    COURSE_SEARCH_RESULT }o--|| COURSE_MASTER : "lists active codes"
    WEB_COURSE_ENQUIRY_RESULT }o--|| WEB_COURSE : "lists published courses"
    HANDOFF_TARGET_DATA ||--o{ COURSE_MASTER : "receives accepted code"
    COURSE_MASTER {
        string CourseCode
        number CourseNumber
        string CourseDescription
    }
    WEB_COURSE {
        string WebCourseCode
        number CourseNumber
        string CourseDescription
    }
    COURSE_SEARCH_RESULT {
        string SelectedCourseCode
        number CourseNumber
    }
    WEB_COURSE_ENQUIRY_RESULT {
        string PickedCourseCode
    }
    HANDOFF_TARGET_DATA {
        string Layout unknown, SWS557 not staged
    }
```

## 3. Entity Definitions

### 3.1 Course Master -- web code view (SGMCCTL1 over SGMCCT)

The logical file SGMCCTL1 (staged in _SUBPROGRAMS as SGMCCTL1.lf) is a UNIQUE view over the
physical Course Master File SGMCCT (staged in _SUBPROGRAMS as SGMCCT.pf, text "Course Master
File"), keyed on the course code. Fields referenced by this module:

| Field | Type | Business meaning |
|---|---|---|
| SGCSNM | char(8) | Course Short Name -- the course code; CHAIN key for validation |
| SGCNUM | packed(6,0) | Course Number -- shown back on SCRN1 after a valid code |
| SGCDSC | char(40) | Course Description -- shown back on SCRN1 after a valid code |

Other Course Master fields (base number, category, fee term, royalty vendor, record status,
audit stamps) exist in the physical file but are not touched by this module.

### 3.2 Web Course (SGMWCH)

The table of courses published to the Yamaha Music School web site. This module only reads
it: the roll keys step through its records and fill the screen with each record's web course
code, course number, and course description. The physical file definition is NOT staged;
fields used in source:

| Field | Type | Business meaning |
|---|---|---|
| SGHCDE | char (length per usage) | Web course code -- moved to the Course Code For Web field |
| SGHCD# | numeric | Course number -- moved (zero-suppressed) to the course-number field |
| SGHCDS | char | Course description -- moved to the description field |

Full layout, key structure, and record count: Unable to determine from source code.

### 3.3 Course Search Result (via SGM507)

SGM507 (staged, Course Search folder) displays the active course codes; on selection it
returns the course code (from the course master) and the course number to the caller by
reference. No file of its own -- a program-to-program result.

### 3.4 Web Course Enquiry Result (via SWS561)

SWS561 (staged, School Web Course Enquiry folder, module S709) lists the school's web
courses from the web course table; when the user picks one it returns the picked course
code to the caller. No file of its own -- a program-to-program result.

### 3.5 Hand-off Target Data (SWS557)

The program that receives the user's internal number and the accepted course code (Accept
path), or the searched/picked code (Cmd02/Cmd03 paths). SWS557 is NOT staged; file names,
layout, and behaviour: Unable to determine from source code.

### 3.6 Screen Control (MENUCTL) and Entry Screen (SWS556FM)

MENUCTL (staged in _SUBPROGRAMS, record RMENUCTL) supplies the centered system name
(CTLCTR) and screen name (CTLSCR) shown at the top of SCRN1; its chain fail indicator is
set but never tested in SWS556. SWS556FM (staged in this folder) defines SCRN1: a 24x80
workstation record with KEEP, command keys F01/F02/F03/F07, the red ERROR line, and the
Course Code For Web (input), Course Number (output, zero-suppressed), and Course
Description (output) fields; indicator 21 highlights the course-code field on a validation
failure.

## 4. Relationship Descriptions

- The **Course Master** (web code view) is the authority for which course codes exist; the
  **Web Course** table reuses the same course code for each published course (the module
  validates entered codes against the Course Master and browses the Web Course table).
- The **Course Search Result** lists active Course Master codes and supplies the selected
  code to the hand-off.
- The **Web Course Enquiry Result** lists the **Web Course** records and supplies the picked
  code to the hand-off.
- The **Hand-off Target Data** receives the accepted/searched/picked course code together
  with the user's internal number; what it then writes is Unable to determine from source
  code (SWS557 not staged).
- The **Screen Control** record supplies the screen text for the entry screen; it carries no
  business data.

## 5. Key Design Notes

1. SWS556 itself never writes to any file: validation reads the Course Master (chain) and
   the roll keys read the Web Course table (set/relative and backward reads); all data
   maintenance is delegated to SWS557.
2. The course code is the join point of the whole module: it is the validation key, the
   search result, the enquiry pick, and the hand-off parameter.
3. The roll-up/roll-down browse implements wrap-around at both ends of the Web Course table
   (blank-key reposition for forward wrap; highest-value key plus backward read for
   backward wrap).
4. The screen-text chain and the validation chain share one fail indicator (99); the
   startup result is overwritten before it could be tested.

## 6. Known Gaps and Migration Notes

- SWS557 (hand-off target / only write path) is not staged; the Hand-off Target Data entity
  is therefore undefined.
- SGMWCH (web course table) physical definition is not staged; only the three fields this
  module reads are known.
- SGMCCTL1.lf and SGMCCT.pf, MENUCTL.pf, and the utility programs (SGM580, DAT507, DAT508)
  are staged in _SUBPROGRAMS; SGM507 and SWS561 are staged in their own folders.
- The SWS556.RPG staged member carries 23 non-ASCII staging bytes in the sequence/change
  marker area (cols 1-5); they are staging artefacts and carry no business meaning (same
  pattern as other staged members in this batch).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SWS556 (S705) from staged source |
## 10. Validation Rules

| ID | Where | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | (CLP) | SGM580 cancel code | Equals 'OK' | Program ends before any screen |
| V-002 | SCRN1 | Course Code For Web | Not blank | "Course Code must not be blank !" + field highlighted |
| V-003 | SCRN1 | Course Code For Web vs course control file | Code exists (chain on SGMCCTL1) | "Course Code not exist !" + field highlighted; number/description cleared |

The validations run on the typed-entry screen cycle only; the Cmd02/Cmd03 hand-off paths
reach SWS557 without them (codes from the shared programs are assumed valid).

---

## 11. Business Objects

| Business object | Screen/source role | Notes |
|---|---|---|
| Course Code For Web | The 8-character input field -- the course to publish to the web | Validated against the course control file; the key passed to SWS557 |
| Course Number | 6-digit output (zero-suppressed) | Shown back from the course control file (typed path) or the web course table (browse) |
| Course Description | 40-character output | Shown back from the course control file or the web course table |
| Error line | Red 60-character output field | Carries ERR,1 / ERR,2 message text |
| User internal number | Passed from the controller; forwarded to SWS557 | Identifies the acting user downstream |
| System date/time | Display fields (Date:/Time:) | Fetched via DAT508/DAT507/TIME at startup |
| Current year/month | Derived from the YMD date | Computed but never consumed later (template residue) |

---

## 12. Database Analysis

### 12.1 SGMCCTL1 (unique logical over SGMCCT) -- course control

Unique logical file keyed on the course code (SGCSNM, "Course Short Name", char 8) over the
physical Course Master File SGMCCT ("Course Master File", keyed on course number SGCNUM).
SWS556 chains it once per validated screen cycle on the entered course code and reads:

| Field | Type | Use in SWS556 |
|---|---|---|
| SGCSNM | char(8) | Course code -- chain key |
| SGCNUM | packed(6,0) | Course number -- shown back (CRSNUM) |
| SGCDSC | char(40) | Course description -- shown back (CRSDSC) |

Record status (SGCSTS, A = Active / I = Inactive) exists in the physical file but is NOT
tested by SWS556. Both members are staged in _SUBPROGRAMS.

### 12.2 SGMWCH -- web course table

The table of courses published to the Yamaha Music School web site; read-only here. Fields
used (definition NOT staged -- full layout Unable to determine from source code):

| Field | Use in SWS556 |
|---|---|
| SGHCDE | Web course code -- moved to CCODE on a browse step |
| SGHCD# | Course number -- moved (zero-suppressed) to CRSNUM |
| SGHCDS | Course description -- moved to CRSDSC |

Access: sequential/b keyed reads (READ/READP) with SETLL/SETGT repositioning for the
wrap-around browse.

### 12.3 MENUCTL -- screen control

Record RMENUCTL supplies CTLCTR (centered system name) and CTLSCR (screen name) to the
screen via REFFLD. Chained once at startup; the fail indicator is never tested. Staged in
_SUBPROGRAMS.

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_MASTER ||--o{ WEB_COURSE : "code shared with control"
    COURSE_SEARCH_RESULT }o--|| COURSE_MASTER : "lists active codes"
    WEB_COURSE_ENQUIRY_RESULT }o--|| WEB_COURSE : "lists published courses"
    HANDOFF_TARGET_DATA ||--o{ COURSE_MASTER : "receives accepted code"
    COURSE_MASTER {
        string CourseCode
        number CourseNumber
        string CourseDescription
    }
    WEB_COURSE {
        string WebCourseCode
        number CourseNumber
        string CourseDescription
    }
    COURSE_SEARCH_RESULT {
        string SelectedCourseCode
        number CourseNumber
    }
    WEB_COURSE_ENQUIRY_RESULT {
        string PickedCourseCode
    }
    HANDOFF_TARGET_DATA {
        string Layout unknown, SWS557 not staged
    }
```

---

## 13. Data Flow

1. Menu -> SWS556CL: user profile; SGM580 -> user internal number -> SWS556 parameter.
2. SWS556 -> MENUCTL: chain for screen text; SWS556 -> DAT508/DAT507: date setup; result
   displayed on SCRN1 (date/time fields). The derived year/month is not consumed.
3. SCRN1 -> SWS556: Course Code For Web entry. SWS556 -> SGMCCTL1: chain on the code;
   course number + description flow back to SCRN1 (show-back).
4. SCRN1 -> SWS556 -> SGMWCH: roll keys step records; web course code, number, and
   description flow back to SCRN1.
5. Cmd02: SWS556 <-> SGM507 (course-code and course-number fields by reference); selected
   code -> NXTSCR.
6. Cmd03: SWS556 <-> SWS561 (user number + course-code field); picked code -> NXTSCR.
7. NXTSCR: SWS556 -> SWS557 (user internal number + course code). Downstream behaviour:
   Unable to determine from source code (not staged).

---

## 14. User Interface Analysis

Screen: School Web Courses Entry (green-screen title: 'School Web Courses Entry'), record
SCRN1, Key Entry mode, 24x80, KEEP, PRINT allowed (ad-hoc screen print).

| Field / area | Position | Type | Business meaning |
|---|---|---|---|
| "SWS556" | row 1, col 1 | constant | Program identifier |
| Centered system name (CTLCTR) | row 1, col 18 | display (from MENUCTL) | System name, centered |
| "School Web Courses Entry" | row 2, col 18 | constant | Screen subtitle |
| Screen name (CTLSCR) | row 21, col 2 | display (from MENUCTL), underlined | Screen name |
| "Date:" / date (SCDATE) | row 1, col 65 / col 71 | display, highlighted | Current system date (edit word with slash separators) |
| "Time:" / TIME | row 2, col 65 / col 71 | display, yellow | Current system time |
| ERROR | row 20, col 12 | output, red, 60 chars | Validation message line |
| "Course Code For Web:" | row 8, col 18 | constant | Input label |
| Course Code For Web (CCODE) | row 8, col 39 | input/output, 8 chars | The course to publish; highlighted (reverse image, pen contrast, turquoise) on validation failure |
| Course Number (CRSNUM) | row 8, col 48 | output, 6-digit zero-suppressed | Shown-back course number |
| Course Description (CRSDSC) | row 9, col 39 | output, 40 chars, pink | Shown-back description |
| "Cmd 01 = Return" | row 22, col 2 | constant | Exit help |
| "Cmd 02 = Search Course" | row 22, col 27 | constant | Search help |
| "Cmd 03 = View Web Courses" | row 22, col 55 | constant | Enquiry help |
| "Cmd 07 = Accept" | row 23, col 65 | constant | Accept help |

Action keys: Cmd01 (Return/exit), Cmd02 (Search Course), Cmd03 (View Web Courses), Cmd07
(Accept), roll-up/roll-down (browse the web course table), Enter (validate/show back).

---

## 15. Reports

None. The module produces no report and writes no print file; the DSPF PRINT keyword only
allows the user to print the screen ad hoc.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SGM580 | SWS556CL | School-user authority check ('SCH', level 1, PRGNM 'SWS556') | Available (staged in _SUBPROGRAMS) |
| SWS556 | SWS556CL | Main program (PARM: user internal number) | Available (staged in this folder) |
| DAT508 | SWS556 | System date with century | Available (CTLSRC) |
| DAT507 | SWS556 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| SGM507 | SWS556 (Cmd02) | Shared Course Search | Available (staged in SGM507_Course_Search) |
| SWS561 | SWS556 (Cmd03) | School Web Course Enquiry | Available (staged in SWS561CL_School_Web_Course_Enquiry) |
| SWS557 | SWS556 (NXTSCR hand-off) | Post-accept web-course maintenance | **Not found** -- not staged; Unable to determine from source code. |

(SWS561 itself calls SWS584 for 'I'-status enquiry records -- outside this module's scope;
SWS584 is not staged.)

### 16.2 Display Files

| File | Record | Use |
|---|---|---|
| SWS556FM | SCRN1 | The module's entry screen (staged in this folder) |

---

## 17. Error Handling

- Compile-time error table ERR ("ERR 1 15 60"): ERR,1 "Course Code must not be blank !"
  (blank code on validation) and ERR,2 "Course Code not exist !" (chain miss on SGMCCTL1).
  Both messages are used.
- Failure display: the message is moved into the red ERROR field and indicator 21 highlights
  the Course Code For Web field (reverse image + pen contrast, turquoise); the screen
  re-displays for correction.
- The MENUCTL chain's fail indicator (99) is set but never tested; a missing control record
  would leave the screen text blank without a clear failure.
- Indicator 99 is reused for both the MENUCTL chain and the SGMCCTL1 chain (reset with
  SETOF before the validation chain), so the startup chain result cannot be tested after the
  fact.
- Empty-file edge case in the browse blocks: if SGMWCH is empty the second read also reaches
  end of file, but the field copies are unconditional and stale record-area values would be
  shown.
- Downstream errors inside SGM507, SWS561, or SWS557 are governed by those programs (SWS557
  unknown -- not staged).

---

## 18. Security

- Entry gate: SWS556CL -> SGM580 with function group 'SCH', minimum level 1, program name
  'SWS556' (matches the module's own name -- no mismatch quirk); non-'OK' cancel code ends
  the program before any screen.
- The controller passes only the user's internal number to SWS556; no password or secret is
  handled by this module.
- No further in-program authority check exists in SWS556; SWS557's own checks are unknown
  (not staged).
- The module is read-only, so its authority exposure is limited to viewing the course
  control and web course tables.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SWS556CL controller]
    CLP --> AUTH[SGM580 authority gate]
    CLP --> MAIN[SWS556 main program]
    MAIN --> D1[DAT508 system date with century]
    MAIN --> D2[DAT507 date conversion]
    MAIN --> S507[SGM507 course search]
    MAIN --> S561[SWS561 web course enquiry]
    MAIN --> S557[SWS557 hand-off target -- Not found]
```

| Level | Program | Calls |
|---|---|---|
| 0 | Menu | SWS556CL |
| 1 | SWS556CL | SGM580, SWS556 |
| 2 | SWS556 | DAT508, DAT507, SGM507, SWS561, SWS557 |
| 3 | SGM507 / SWS561 | (their own callees -- out of scope; SWS561 calls SWS584 for 'I'-status records) |
| 3 | SWS557 | Unknown -- not staged |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SWS556CL controller] --> RPG[SWS556 main program]
    RPG --> DSPF[SWS556FM display file SCRN1]
    RPG --> CTL[MENUCTL screen control]
    RPG --> WCH[SGMWCH web course table]
    RPG --> CCT[SGMCCTL1 course control logical]
    CCT --> CTPH[SGMCCT course master physical]
    RPG --> UTIL[DAT507 and DAT508 date utilities]
    RPG --> SRCH[SGM507 course search]
    RPG --> ENQ[SWS561 web course enquiry]
    RPG --> HANDOFF[SWS557 hand-off target not staged]
```

---

## 21. Logical Architecture

| Layer | Component | Responsibility |
|---|---|---|
| Controller | SWS556CL | Profile retrieval, SGM580 gate, parameter hand-off |
| Presentation | SWS556FM / SCRN1 | Course-code entry, show-back, error line, key labels |
| Application | SWS556 | Key dispatch, date setup, validation, browse, hand-off |
| Shared services | DAT508, DAT507, SGM507, SWS561, SWS557 | Date utilities, search, enquiry, downstream maintenance |
| Data | MENUCTL, SGMCCTL1/SGMCCT, SGMWCH | Screen text, course control, web course table (all read-only here) |

The design is a classic single-screen OPM menu program: one EXFMT loop, GOTO-driven control
flow, read-only data access, and all writes delegated downstream.

---

## 22. Diagram Index

| Figure | Title | Location in this document | Rendered file (to be created separately) |
|---|---|---|---|
| fig1 | Process Flow | Section 5.2 (also in the embedded Business Rules Wiki, section 5) | diagrams/fig1_process_flow.jpg |
| fig2 | Component Dependency | Section 20 | diagrams/fig2_component_graph.jpg |
| fig3 | Call Hierarchy | Section 19 | diagrams/fig3_call_hierarchy.jpg |
| fig4 | ERD | Section 12.4 (full ERD embedded at section 9A) | diagrams/fig4_erd.jpg |

---

## 23. Technical Observations

### 23.1 Code Complexity

Small, single-loop program: 149 source lines, 45 comment lines (column 7 = '*'), 0 dash
lines, one EXFMT loop, no subroutines beyond inline blocks. Control flow is entirely
GOTO-driven (OPM style). Complexity is low; the main hazards are the reused indicator, the
untested screen-text chain, and the undocumented hand-off target.

### 23.2 Notable Patterns

- Named command-key indicators (KA/KB/KC/KG) set by the OPM display manager for F01/F02/
  F03/F07; the mapping to the screen's Cmd labels follows the screen's own key captions and
  each branch's behaviour.
- DO/ENDDO blocks controlled by indicators (88/89/99) -- the OPM idiom for "execute this
  block only when the indicator is on".
- Wrap-around browse idiom: SETOF + READ/READP with an end-of-file indicator, then
  SETLL-with-blank-key (forward wrap) or SETGT-with-highest-value-key plus READP (backward
  wrap).
- Message-table idiom: MOVEL ERR,n ERROR moves a compile-time message into the red error
  field; SETON 21 highlights the failed field; MOVEA '0000000' into the indicator area at
  position 21 clears indicators 21-27 at the top of each cycle.
- REFFLD(CTLCTR/CTLSCR MENUCTL) pulls the screen text from the shared screen-control record.
- SDS-based access to the job name and user name (QJOBN/QUSER areas).

### 23.3 Missing Documentation

- SWS557 (the hand-off target and the module's only write path) is NOT staged -- "Not
  found". Its behaviour is "Unable to determine from source code."
- The SGMWCH physical file definition is NOT staged -- "Not found"; only the three fields
  this program reads are known.
- The staged SWS556.RPG member carries no D-specs: work-field definitions (INNUMB, CCODE,
  CRSNUM, CRSDSC, ERROR, SCDATE, TTIME, CURDTE, CURYM, OTDATE, and the TEMDAT/ENDMSG area
  sub-fields) are not visible except through their I-spec declarations and display-file
  references; the exact definitions are Unable to determine from source code.
- SWS584 (called by SWS561 for 'I'-status records) is not staged; it is outside this
  module's scope.
- The staged RPG member contains 23 non-ASCII staging bytes in the sequence/change-marker
  area (cols 1-5) -- staging artefacts with no business meaning (same pattern as other
  staged members in this batch); they are not reproduced in this ASCII-only document.

### 23.4 Commented-out / removed code

- 45 comment lines carry '*' in column 7 (header banner, section banners, the "PROGRAM DATA
  STRUCTURE" I-spec comment block, and inline notes). 0 lines carry '-' in column 7: there
  is no commented-out (removed) code in this member.
- Active-but-unused residue: the ENDMSG/ERREND work area (commented "Class End Date -
  YYYYMM") is declared and never referenced; the TEMDAT/TEMMM/TEMDD date area is likewise
  never referenced after declaration; the YMD conversion outputs CURDTE/CURYM are computed
  but never consumed. All three look like template residue from sibling modules in the
  family.
- The validation indicator (99) reuse means the startup MENUCTL chain result is
  overwritten and untestable -- noted under Error Handling.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Purpose | Availability mark |
|---|---|---|
| MENUCTL | Screen control text (RMENUCTL) | Available (CTLSRC) |
| SGMCCTL1 | Course control -- unique logical keyed on course code | Available (staged in _SUBPROGRAMS as SGMCCTL1.lf) |
| SGMCCT | Course Master File physical (behind SGMCCTL1) | Available (staged in _SUBPROGRAMS as SGMCCT.pf) |
| SGMWCH | Web course table (browse source) | **Not found** |
| SWS556FM | This module's display file | Available (staged in this folder) |

### A.2 Programs

| Program | Purpose | Availability mark |
|---|---|---|
| SWS556CL | Controller (SGM580 gate) | Available (staged in this folder) |
| SGM580 | School-user authority check | Available (staged in _SUBPROGRAMS) |
| DAT508 | System date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| SGM507 | Shared Course Search (Cmd02) | Available (staged in SGM507_Course_Search) |
| SWS561 | School Web Course Enquiry (Cmd03) | Available (staged in SWS561CL_School_Web_Course_Enquiry) |
| SWS557 | Hand-off target after accept/search/enquiry | **Not found** |

### A.3 Display Files

| File | Purpose | Availability mark |
|---|---|---|
| SWS556FM | SCRN1 entry screen | Available (staged in this folder) |

### A.4 Printer Files

None. No PRTF is referenced by this module (the DSPF PRINT keyword permits ad-hoc screen
printing only).

### A.5 Summary

| Category | Available | Not found |
|---|---|---|
| Database files | 4 (MENUCTL, SGMCCTL1, SGMCCT, SWS556FM) | 1 (SGMWCH) |
| Programs | 6 (SWS556CL, SGM580, DAT508, DAT507, SGM507, SWS561) | 1 (SWS557) |
| Display files | 1 (SWS556FM) | 0 |
| Printer files | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SWS556.RPG | 149 (45 col-7 comment lines, 0 dash lines) | 01_SOURCE_FILE\SWS556CL_School_Web_Courses_Entry\SWS556.RPG |
| SWS556CL.CLP | 31 | 01_SOURCE_FILE\SWS556CL_School_Web_Courses_Entry\SWS556CL.CLP |
| SWS556FM.DSPF | 58 | 01_SOURCE_FILE\SWS556CL_School_Web_Courses_Entry\SWS556FM.DSPF |

Full text is kept in the staged source folder (not reproduced here -- ASCII-only document
rule; the staged RPG member additionally carries 23 non-ASCII staging bytes in the
sequence/change-marker area).

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build under the S601-S765 batch standard (S601_S765_DOC_BUILD_INSTRUCTIONS.md + S401_S450_DOC_BUILD_INSTRUCTIONS.md sections 1-8 + Business View v2 standard); takeover build 21-Dec-2026 after the original agent was interrupted before writing any file |

---

## Appendix D: Program Call Matrix

### SWS556CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Authority gate: PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM('SWS556') &CANCOD &STRNUM &SPELVL) | _SUBPROGRAMS |
| SWS556 | Main program: PARM(&INNBR) (user internal number) | This folder |

### SWS556.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date with century (PARM SCDATE) | CTLSRC (utility; not staged as a member) |
| DAT507 | Date conversion DMY -> YMD (PARM SCDATE/INDATE/INFORM/OTFORM/OTDATE) | CTLSRC (utility; not staged as a member) |
| SGM507 | Course search (PARM CCODE, CRSNUM -- by reference) | 01_SOURCE_FILE\SGM507_Course_Search |
| SWS561 | Web course enquiry (PARM INNUMB, CCODE) | 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry |
| SWS557 | Hand-off after accept/search/enquiry (PARM INNUMB, CCODE) | **Not found** |

---

*End of SWS556 Complete Functional Specification (Business View v2.0)*