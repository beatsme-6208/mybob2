# School Web Courses Entry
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