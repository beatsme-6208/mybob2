# Teacher Teaching School/Course Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki captures the business rules enforced by the Teacher Teaching School/Course Enquiry
module (program STC556, launched by controller STC556CL). It is written in plain business
language for business analysts, testers and future developers. RPG technical names appear
only in the source-evidence lines.

The module shows the list of schools and courses a teacher is (or was) deployed to teach,
and -- when called internally from a maintenance program -- lets the operator select one
record and have the details returned to that program.

Primary program: STC556 (STC556CL controller, STC556FM screen).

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

Teacher Teaching School/Course Enquiry is an enquiry screen in the Music School
Administration system. It searches the teacher deployment records (the records that link a
teacher to a course at a school, with an effective date and an optional end date) and lists
them on a paging subfile.

The module has two operating modes:

- **Enquiry mode** -- launched from the menu. The user searches, browses and pages through
  deployment records. The select column on the list is displayed but not enterable, and
  the "X - Select rec" prompt is hidden.
- **Caller mode** -- launched internally by a maintenance program, which passes in a
  school number, teacher number, course number and an "in/out" flag. The select column
  becomes active, the "X - Select rec" prompt is shown, and marking a record with X returns
  the teacher number, course number, school number and effective date of that record to the
  calling program and ends the module.

The list is filtered by record status (Active / Inactive / All). A record is *Active* when
it has no end date, or its end date is after the current day. A record is *Inactive* when
its end date is on or before the current day, and it must have an end date (open-ended
records are never shown as Inactive).

## 2. How to Access This Module

- Menu: Music School Administration -- Teacher enquiry area (menu definition not staged;
  the menu path is taken from the controller's authentication setup).
- The user must be a school user with minimum access level 1 for program STC556. The
  controller authenticates the user through the school authority check (SGM580) before the
  enquiry screen is displayed.
- The module is also callable internally by maintenance programs (caller mode); such calls
  are not available from the menu.

## 3. User Stories

Full user stories with acceptance criteria are in `STC556-User-Stories.md`.

1. US-001 -- Access the enquiry as an authorised school user
2. US-002 -- Search deployments by school, course and teacher
3. US-003 -- Search deployments by teacher and course
4. US-004 -- Filter the list to Active, Inactive or All records
5. US-005 -- Use the search aids for school, course and teacher number
6. US-006 -- Page through the list of deployment records
7. US-007 -- Select a record so the calling maintenance program receives the details
8. US-008 -- Receive caller-supplied school, teacher and course pre-filled

## 4. Business Rules

### BR-001: Access requires school-user authorisation at minimum level 1
Before the enquiry screen is shown, the controller retrieves the signed-on user ID and
passes it, with minimum level 1 and program name STC556, to the school authority check.
If the check does not return an OK cancel code, the module ends without displaying any
screen.
Source: STC556CL.CLP (RTVUSRPRF + CALL SGM580 with 'SCH', &MINLVL=1, &PRGNM='STC556').

### BR-002: Two operating modes -- enquiry and caller
The module receives an in/out flag from the caller. A flag of 'I' (enquiry, the value the
menu controller always passes) hides the select column and the "X - Select rec" prompt.
Any other flag (used by maintenance programs) activates the select column and shows the
prompt, so a record can be selected and returned to the caller.
Source: STC556.RPG *ENTRY parameter 5 (I-Enq, M-Mtd) + STC556FM SCRN2/SCRN1 indicator
attributes on the select field.

### BR-003: Selection returns the deployment details to the caller
When a record on the list is marked with X (caller mode), the module returns that record's
teacher number, course number, school number and effective date to the calling program and
ends immediately. No other record can be returned in the same session.
Source: STC556.RPG SEL = 'X' block (copy of subfile record to the four output parameters,
then program end).

### BR-004: Two search key layouts
The search screen offers two layouts. Layout 1 searches by School + Course + Teacher
number. Layout 2 searches by Teacher number + Course. Layout 1 is the initial layout. The
layout in force determines which screen fields are shown and which database key is used
for the search.
Source: STC556.RPG TOGGLE/SETSRC subroutines and the two KLIST key definitions (STCTSCL1
logical for layout 1, STCTSC base key for layout 2).

### BR-005: The active search key description is displayed
The description text of the active search layout ("School/Course/Teacher#" or
"Teacher#/Course") is displayed in the header area of the list screen so the user knows
which fields apply.
Source: STC556.RPG SETSRC subroutine (KEY text 1 or 2 copied to the description field) +
STC556FM KEY01/KEY02 display fields.

### BR-006: Record status defaults from the system setting
The Active/Inactive/All filter defaults to the value configured in the system business
table (partition SZSTSF). If the user leaves the field as the default marker, that setting
is applied before validation.
Source: STC556.RPG initial CHAIN of TBLFLD (SZSTSF) and the status default block at each
search.

### BR-007: Active records are current deployments
A deployment record appears in the Active list only when it has no end date, or its end
date is after the current day. Records whose end date has passed or arrived are excluded
from the Active list.
Source: STC556.RPG LDSFLE subroutine -- Active branch skips records whose end date is
non-zero and on or before the system date.

### BR-008: Inactive records must be ended deployments
A deployment record appears in the Inactive list only when it has an end date on or before
the current day. Records with no end date are never shown as Inactive, and records whose
effective date has not yet arrived are excluded.
Source: STC556.RPG LDSFLE subroutine -- Inactive branch skips records whose effective date
is on or after the system date, or whose end date is zero or after the system date.

### BR-009: The list shows teacher name, school short name, course name and dates
Each list row shows the teacher's full name (derived from the teacher master through the
name-formatting utility), the school short name, the course name, the effective date and
the end date, all dates in day-month-year display format.
Source: STC556.RPG LDSFLE subroutine (SST508 name call, TBLSTR and SGMCCT chains, DAT507
YMD to DMY conversions).

### BR-010: The list pages in blocks of 8 with a 9-row buffer
Each screen page holds 8 rows of results; the subfile buffer is 9 rows. The roll key loads
the next page without re-running the search.
Source: STC556.RPG SCRNSZ=8 and roll-key block; STC556FM SFLSIZ(0009) SFLPAG(0008).

### BR-011: School search aid (layout 1 only)
Command key 02 on the search screen opens the school table search; if a school is found,
its number is placed in the school field and a new search is started. This aid is only
available in layout 1, where the school field exists.
Source: STC556.RPG Cmd 02 block (CALL TBL009, valid number sets the field and re-searches).

### BR-012: Course search aid
Command key 03 opens the course search (by course short name). If a course is found, its
short name and number are placed in the course field of the active layout and a new search
is started.
Source: STC556.RPG Cmd 03 block (CALL SGM507 with the short name of the active layout).

### BR-013: Teacher number search aid
Command key 06 opens the teacher number search. If a teacher is found, the teacher number
is placed in the teacher field of the active layout and a new search is started.
Source: STC556.RPG Cmd 06 block (CALL STC501, valid number sets the field and re-searches).

### BR-014: Caller values are pre-filled and translated
When the caller passes a school number, teacher number or course number, they are
pre-filled into the corresponding search fields. A course number is translated to the
course short name through the course master; if the course number is not found, the
course field is left blank and zeroed.
Source: STC556.RPG *ENTRY initialisation of the three search parameters, course chain to
SGMCCT.

### BR-015: Changing any search field re-runs the search
A search is re-executed automatically when the user activates a search aid (school, course
or teacher), or presses the roll key after a previous search. The search screen is
re-displayed with a freshly loaded first page.
Source: STC556.RPG NEWOPT subroutine and the "change on screen" re-search block.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP: authenticate school user via SGM580] --> B[Initialise: system date, default status, caller values pre-filled]
    B --> C[Display search screen and first page of list]
    C --> D{User action}
    D -->|Cmd 01 Return| Z[End module]
    D -->|Cmd 02| E[School search aid] --> C
    D -->|Cmd 03| F[Course search aid] --> C
    D -->|Cmd 06| G[Teacher number search aid] --> C
    D -->|Roll key| H[Load next page] --> C
    D -->|Enter| I[Validate school, course, teacher, status]
    I -->|Error message| C
    I -->|OK| J[Rebuild list applying Active/Inactive filter] --> C
    J --> K{Record marked with X in caller mode}
    K -->|Yes| L[Return teacher, course, school and effective date to caller] --> Z
    K -->|No| C
```

## 6. Validation Rules

| Rule | Condition | Error shown |
|---|---|---|
| V-01 | Layout 1: school number entered but not a valid school | ERR 1 -- "Please eneter a valid school number." |
| V-02 | Course short name entered (either layout) but not a valid course | ERR 2 -- "Please enter valid course short name." |
| V-03 | Layout 2: teacher number entered but not a valid teacher | ERR 3 -- "Please enter valid teacher number." |
| V-04 | Record status entered (other than the default marker or blank) but not a valid status value in the system table | ERR 4 -- "Please eneter a valid record status or blank." |

Notes:

- The error messages are shown in the red message line of the search screen; the screen
  redispays with the invalid entry still present.
- Blank/zero fields are optional search criteria -- they are not validated and simply
  widen the search.
- The status default marker is replaced with the system default (BR-006) before V-04
  applies.
- Two of the four messages contain the source-code typo "eneter" for "enter"; this is
  carried through to the screen as written in the source.

## 7. Data Entities

- **Teacher deployment record** (STCTSC) -- links a teacher to a course at a school with an
  effective date and an optional end date. The searched entity of this module.
- **Teacher master** (STCMST) -- teacher number and names; used to validate layout-2
  teacher numbers and to derive the teacher name on the list.
- **School/store** (TBLSTR) -- store (school) number and short name; validates the school
  field and supplies the short name on the list.
- **Course master** (SGMCCT) -- course number and short name; translates caller course
  numbers and supplies the course name on the list.
- **Business table** (TBLFLD) -- system settings, including the default record status
  (partition SZSTSF) and the valid status values.
- **Menu control** (MENUCTL) -- screen control values read once at start-up.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check (called by the CLP) | Available (CTLSRC) |
| DATE10 | Current date with century (called by the RPG) | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| TBL009 | School table search aid (Cmd 02) | Available (MMSRC) |
| SGM507 | Course search by short name (Cmd 03) | Available |
| STC501 | Teacher number search aid (Cmd 06) | Available |
| SST508 | Teacher name formatting for the list | Available (SCSRC, staged as placeholder) |
| TBLF03 | Look up default value in business table | Available (MMSRC) |
| TBLF04 | Validate a value against the business table | Available (MMSRC) |

### Database Files Used

| File | Business entity | Role |
|---|---|---|
| STCTSC (+ logicals STCTSCL1, STCTSC1) | Teacher deployment record | Searched and listed |
| STCMST | Teacher master | Name derivation, layout-2 validation |
| TBLSTR | School/store | School validation, short name |
| SGMCCT (+ logical SGMCCTL1) | Course master | Course translation and name |
| TBLFLD (logical TBLFLDL1) | Business table | Default status and status validation |
| MENUCTL | Menu control | Start-up control values |

## 9. Security and Authorization

- The CLP retrieves the signed-on user profile and calls SGM580 with type 'SCH', minimum
  level 1, program name 'STC556'. The user must therefore hold a school (SCH) user record
  with level at least 1 for this program.
- If authorisation fails, the CLP ends the job before the RPG program runs.
- The module itself performs no further per-record security check; all deployment records
  are visible to an authorised user.
- No data is written by this module.

## 10. Error Messages

| # | Message (as in source) | Trigger |
|---|---|---|
| 1 | Please eneter a valid school number. | Layout-1 school number not found (note: source typo "eneter") |
| 2 | Please enter valid course short name. | Course short name not found |
| 3 | Please enter valid teacher number. | Layout-2 teacher number not found |
| 4 | Please eneter a valid record status or blank. | Status value not in the business table (note: source typo "eneter") |

## 11. Known Gaps and Business Risks

1. **Search-key toggle is active (corrected).** The Cmd 04 (search key fields) and Cmd 05
   (toggle search key) command blocks, the key-selection loop and the toggle wrap logic
   are all executable in the staged source. In this family of staged sources the
   `-`/`|`/digit characters in columns 1-5 are sequence-area markers on executable lines;
   only a `*` immediately after the C op-char marks a comment. Both layouts are therefore
   selectable via Cmd 04/Cmd 05. (An earlier revision of this wiki described these blocks
   as commented out -- that misread the sequence-area markers; corrected in revision 2.1.)
2. **Select-field edit check.** In caller mode the select field carries a DDS edit check
   (CHECK(ER)) as well as the enterable attribute; the exact keying behaviour of the X
   selection in caller mode cannot be fully determined from source code.
3. **Staged placeholders.** SST508 and TBL009 are staged as placeholders only (source
   library noted in their headers: SCSRC and MMSRC respectively); their internal behaviour
   is documented from the call interface only.
4. **Menu definition not staged.** The exact menu node that launches this module is not in
   the staged source; access is documented from the CLP authentication only.
5. **Message typos.** Two user-facing messages contain the typo "eneter"; these are
   visible to end users.

## 12. Considerations for Modernisation

- Replace the two fixed key layouts (and the toggle machinery) with a single
  search form that has optional school, course and teacher fields; the database search can
  then key on whichever fields are supplied.
- Move the Active/Inactive filter into the search form with an explicit dropdown
  (All / Active / Inactive) instead of a free-text status validated against the business
  table.
- Correct the "eneter" typos in the error messages.
- Consolidate the DATE10 + DAT507 date handling into the platform date facilities.
- In caller mode, return the selected record via a structured return (record ID or full
  record) instead of four separate positional parameters.
- Make the module read-only by design and state this in the UI (it already writes nothing).
